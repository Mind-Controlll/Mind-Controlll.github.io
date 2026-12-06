#!/usr/bin/env python3
"""
本地一键预览脚本。

功能：
1. 自动调用 build.py 构建站点到 _site/
2. 自动选择空闲端口并启动本地 HTTP 预览服务器
3. 自动打开系统默认浏览器预览首页
4. 在内存中为 HTML 页面注入轻量心跳连接（不修改 _site/ 文件），
   当所有预览标签页关闭后自动停止服务器、释放端口并退出脚本
"""

from __future__ import annotations

import argparse
import os
import re
import socket
import subprocess
import sys
import threading
import time
import urllib.parse
import webbrowser
from http import HTTPStatus
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent
BUILD_SCRIPT = ROOT_DIR / "build.py"
SITE_DIR = ROOT_DIR / "_site"

DEFAULT_PORT = 8000
MAX_PORT_ATTEMPTS = 50
DISCONNECT_GRACE_SECONDS = 2.5
SSE_KEEPALIVE_INTERVAL = 0.5
STARTUP_CONNECT_TIMEOUT = 120.0

PREVIEW_CLIENT_SCRIPT = """
<script>
(() => {
  if (window.__localPreviewHeartbeatInstalled) return;
  window.__localPreviewHeartbeatInstalled = true;

  const makeConnId = () =>
    `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
  let connId = null;
  let source = null;
  let closed = false;

  const connect = () => {
    if (source) return;
    closed = false;
    connId = makeConnId();
    try {
      source = new EventSource(`/__preview/events?id=${encodeURIComponent(connId)}`);
    } catch (_) {
      // Ignore EventSource errors on unsupported environments.
    }
  };

  const disconnect = () => {
    if (closed) return;
    closed = true;
    const activeId = connId;
    connId = null;
    if (source) {
      source.close();
      source = null;
    }
    if (activeId && navigator.sendBeacon) {
      navigator.sendBeacon(`/__preview/bye?id=${encodeURIComponent(activeId)}`);
    }
  };

  connect();
  window.addEventListener("pageshow", (event) => {
    if (event.persisted || closed) {
      connect();
    }
  });
  window.addEventListener("pagehide", disconnect);
  window.addEventListener("beforeunload", disconnect);
})();
</script>
""".strip()


def run_build() -> bool:
    """运行 build.py 构建静态站点。"""
    print("正在构建博客站点...")
    result = subprocess.run(
        [sys.executable, str(BUILD_SCRIPT), "build"],
        cwd=str(ROOT_DIR),
        check=False,
    )
    if result.returncode != 0:
        print(f"\n❌ 构建失败（退出码 {result.returncode}），已取消预览。")
        return False
    if not SITE_DIR.exists():
        print(f"\n❌ 未找到构建输出目录：{SITE_DIR}")
        return False
    return True


def find_available_port(preferred_port: int = DEFAULT_PORT) -> int:
    """从 preferred_port 起查找一个空闲端口。"""
    for port in range(preferred_port, preferred_port + MAX_PORT_ATTEMPTS):
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            try:
                sock.bind(("127.0.0.1", port))
                return port
            except OSError:
                continue

    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.bind(("127.0.0.1", 0))
        return int(sock.getsockname()[1])


def inject_preview_script(html_text: str) -> str:
    """仅在内存中注入心跳脚本，不改动 _site/ 磁盘文件。"""
    body_close = re.compile(r"</body>", re.IGNORECASE)
    if body_close.search(html_text):
        return body_close.sub(f"{PREVIEW_CLIENT_SCRIPT}\n</body>", html_text, count=1)
    return f"{html_text}\n{PREVIEW_CLIENT_SCRIPT}\n"


class PreviewServer(ThreadingHTTPServer):
    allow_reuse_address = True
    daemon_threads = True

    def __init__(
        self,
        server_address: tuple[str, int],
        handler_class: type[SimpleHTTPRequestHandler],
        grace_seconds: float = DISCONNECT_GRACE_SECONDS,
    ) -> None:
        super().__init__(server_address, handler_class)
        self.stop_event = threading.Event()
        self.grace_seconds = grace_seconds
        self._lock = threading.Lock()
        self._active_tabs: set[str] = set()
        self._has_connected = False
        self._last_disconnect_at: float | None = None
        self._started_at = time.monotonic()

    def client_connected(self, tab_id: str) -> None:
        with self._lock:
            self._active_tabs.add(tab_id)
            self._has_connected = True
            self._last_disconnect_at = None

    def client_disconnected(self, tab_id: str) -> None:
        with self._lock:
            self._active_tabs.discard(tab_id)
            if not self._active_tabs and self._has_connected and self._last_disconnect_at is None:
                self._last_disconnect_at = time.monotonic()

    def should_auto_shutdown(self) -> tuple[bool, str]:
        now = time.monotonic()
        with self._lock:
            if self._has_connected:
                if (
                    not self._active_tabs
                    and self._last_disconnect_at is not None
                    and (now - self._last_disconnect_at) >= self.grace_seconds
                ):
                    return True, "预览页面已全部关闭"
                return False, ""

            if (now - self._started_at) >= STARTUP_CONNECT_TIMEOUT:
                return True, "等待预览页面连接超时"
            return False, ""


class PreviewRequestHandler(SimpleHTTPRequestHandler):
    server: PreviewServer

    def __init__(self, *args, **kwargs) -> None:
        super().__init__(*args, directory=str(SITE_DIR), **kwargs)

    def log_message(self, format: str, *args) -> None:
        # 屏蔽心跳接口的刷屏日志，仅保留页面访问日志
        if args and isinstance(args[0], str) and "/__preview/" in args[0]:
            return
        super().log_message(format, *args)

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        super().end_headers()

    def _resolve_html_target(self) -> Path | None:
        parsed = urllib.parse.urlsplit(self.path)
        clean_path = parsed.path

        fs_path = Path(self.translate_path(clean_path))
        if fs_path.is_dir():
            # 无尾部斜杠的目录交给父类做 301 跳转，保持相对链接正确
            if not clean_path.endswith("/"):
                return None
            for index_name in ("index.html", "index.htm"):
                candidate = fs_path / index_name
                if candidate.is_file():
                    return candidate
            return None

        if fs_path.is_file() and fs_path.suffix.lower() in {".html", ".htm"}:
            return fs_path
        return None

    def _serve_injected_html(self, html_path: Path, send_body: bool) -> None:
        raw_bytes = html_path.read_bytes()
        try:
            html_text = raw_bytes.decode("utf-8")
            payload = inject_preview_script(html_text).encode("utf-8")
        except UnicodeDecodeError:
            payload = raw_bytes

        self.send_response(HTTPStatus.OK)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        if send_body:
            try:
                self.wfile.write(payload)
            except (BrokenPipeError, ConnectionResetError, ConnectionAbortedError, OSError):
                pass

    def _extract_tab_id(self) -> str:
        query = urllib.parse.parse_qs(urllib.parse.urlsplit(self.path).query)
        tab_id = (query.get("id") or [""])[0].strip()
        return tab_id or f"anon-{threading.get_ident()}"

    def _handle_sse(self) -> None:
        tab_id = self._extract_tab_id()
        self.send_response(HTTPStatus.OK)
        self.send_header("Content-Type", "text/event-stream; charset=utf-8")
        self.send_header("Connection", "keep-alive")
        self.end_headers()

        self.server.client_connected(tab_id)
        try:
            self.wfile.write(b": connected\n\n")
            self.wfile.flush()

            while not self.server.stop_event.wait(SSE_KEEPALIVE_INTERVAL):
                self.wfile.write(b": ping\n\n")
                self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError, ConnectionAbortedError, OSError):
            pass
        finally:
            self.server.client_disconnected(tab_id)

    def do_GET(self) -> None:
        parsed_path = urllib.parse.urlsplit(self.path).path
        if parsed_path == "/__preview/events":
            self._handle_sse()
            return

        html_path = self._resolve_html_target()
        if html_path is not None:
            self._serve_injected_html(html_path, send_body=True)
            return

        super().do_GET()

    def do_HEAD(self) -> None:
        html_path = self._resolve_html_target()
        if html_path is not None:
            self._serve_injected_html(html_path, send_body=False)
            return

        super().do_HEAD()

    def do_POST(self) -> None:
        parsed_path = urllib.parse.urlsplit(self.path).path
        if parsed_path == "/__preview/bye":
            tab_id = self._extract_tab_id()
            content_length = int(self.headers.get("Content-Length", "0") or "0")
            if content_length > 0:
                try:
                    self.rfile.read(content_length)
                except OSError:
                    pass
            self.server.client_disconnected(tab_id)
            self.send_response(HTTPStatus.NO_CONTENT)
            self.end_headers()
            return

        self.send_error(HTTPStatus.METHOD_NOT_ALLOWED)


def start_preview(
    port: int | None = None,
    skip_build: bool = False,
    open_browser: bool = True,
    grace_seconds: float = DISCONNECT_GRACE_SECONDS,
) -> int:
    if not skip_build and not run_build():
        return 1

    if not SITE_DIR.exists():
        print(f"❌ 预览目录不存在：{SITE_DIR}")
        return 1

    listen_port = find_available_port(port or DEFAULT_PORT)
    url = f"http://127.0.0.1:{listen_port}/"

    server = PreviewServer(
        ("127.0.0.1", listen_port),
        PreviewRequestHandler,
        grace_seconds=grace_seconds,
    )

    shutdown_reason: list[str] = []

    def monitor_clients() -> None:
        while not server.stop_event.wait(0.25):
            should_stop, reason = server.should_auto_shutdown()
            if should_stop:
                shutdown_reason.append(reason)
                server.stop_event.set()
                server.shutdown()
                return

    monitor_thread = threading.Thread(target=monitor_clients, daemon=True)
    monitor_thread.start()

    print()
    print("=" * 60)
    print(f"本地预览已启动：{url}")
    print("提示：关闭浏览器中的所有预览标签页，将自动停止端口并退出脚本。")
    print("      也可随时按 Ctrl+C 手动停止。")
    print("=" * 60)
    print()

    if open_browser:
        def open_tab() -> None:
            time.sleep(0.35)
            if not server.stop_event.is_set():
                webbrowser.open(url)

        threading.Thread(target=open_tab, daemon=True).start()

    try:
        server.serve_forever(poll_interval=0.25)
    except KeyboardInterrupt:
        shutdown_reason.append("收到手动中断信号")
        server.stop_event.set()
    finally:
        server.stop_event.set()
        server.server_close()

    reason_text = shutdown_reason[0] if shutdown_reason else "预览已结束"
    print(f"\n✅ {reason_text}，端口 {listen_port} 已释放，脚本退出。")
    return 0


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="构建并启动可自动退出的本地博客预览服务器")
    parser.add_argument("-p", "--port", type=int, default=DEFAULT_PORT, help="优先监听端口（默认 8000）")
    parser.add_argument("--no-build", action="store_true", help="跳过构建，直接预览现有 _site/")
    parser.add_argument("--no-open", action="store_true", help="不自动打开浏览器")
    parser.add_argument(
        "--grace",
        type=float,
        default=DISCONNECT_GRACE_SECONDS,
        help=f"全部页面断开后的等待秒数（默认 {DISCONNECT_GRACE_SECONDS}s，防止站内跳转误关）",
    )
    return parser.parse_args()


def main() -> int:
    os.chdir(ROOT_DIR)
    args = parse_args()
    return start_preview(
        port=args.port,
        skip_build=args.no_build,
        open_browser=not args.no_open,
        grace_seconds=max(0.5, args.grace),
    )


if __name__ == "__main__":
    raise SystemExit(main())
