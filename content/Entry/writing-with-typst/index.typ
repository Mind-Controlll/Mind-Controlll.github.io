#import "../../index.typ": template, tufted
#show: template.with(
  title: "Typst 插件与建站语法速查",
  description: "记录本博客搭建所用到的 Typst 编译器、编辑器插件、第三方包与实际使用过的全部语法。",
)

= Typst 插件与建站语法速查

本博客采用 *Typst 负责内容与结构、CSS/JS 负责网页视觉与交互* 的分工模式。下面汇总建站与日常写作中实际用到的工具、插件、Typst 包以及全部高频语法，方便后续随时查阅与复用。

== 本站用到的工具、插件与 Typst 包

#table(
  columns: 3,
  table.header([组件 / 插件], [版本 / 来源], [在本站中的用途]),
  [*Typst CLI*], [`0.14.1`], [开启实验性 HTML 导出（`--features html --format html`），将 `content/**/index.typ` 编译为静态网页；CI 中由 `typst-community/setup-typst@v4` 自动安装。],
  [*Tinymist Typst*], [VS Code 扩展], [日常写作环境：提供 Typst 语法高亮、代码补全、定义跳转、实时预览与格式化。],
  [*Tufted 本地模板库*], [`tufted-lib/`], [基于 Tufted Blog Template 定制的本地模块，封装页面骨架、元数据/OG、数学 SVG、图注、旁注、脚注、外链与目录条目。],
  [*`@preview/theorion`*], [`0.6.0`（Typst Universe）], [提供语义化提示框与标注块，本站 C++ 笔记中使用了 `#note-block[...]` 与 `#tip-block[...]`。],
  [*`build.py` + `uv`*], [本地 / GitHub Actions], [自动扫描文章元数据生成 `recent-posts.typ`、调用 Typst 全量编译、拷贝静态资源并生成 `sitemap.xml` 与 `feed.xml`。],
  [*`preview.py` / `preview.bat`*], [本地预览脚本], [一键构建并启动本地静态预览服务器，关闭全部预览标签页后自动退出并释放端口。],
)

== 页面头部：模板导入与元信息

每个 `content/**/index.typ` 开头通过 `#import` 引入上级模板，并用 `#show: template.with(...)` 声明页面元信息。`build.py` 会自动抓取 `title`、`description`、`date`、`tags` 来更新首页「最近更新」、筛选标签和 RSS：

```typst
#import "../../index.typ": template, tufted
#show: template.with(
  title: "文章标题",
  description: "简洁的纯文本摘要（勿放 Markdown 反引号，会直接用于 SEO 与列表预览）。",
  date: datetime(year: 2026, month: 7, day: 30),
  category: "CS Courses", // 首页大类：CS Courses / Math & Science / Self-Study / Graphics & Sim / Tooling & Site / Projects & Notes
  tags: ("CS50x",),       // 单篇具体标签，仍展示在文章行右侧
  js-scripts: ("/assets/custom-script.js",), // 可选：仅当前页面额外加载的脚本
)
```

目录层级决定相对导入路径：根目录 `content/index.typ` 用 `"../config.typ"`，一级子目录（如 `content/Blog/index.typ`）用 `"../index.typ"`，文章页按深度使用 `"../../index.typ"` 或 `"../../../index.typ"`。

== 基础文本、标题、列表与链接

```typst
= 一级标题（页面主标题）
== 二级标题（自动进入文章页左侧目录 TOC）
=== 三级标题

普通段落由空行分隔。支持 *加粗*、_斜体_ 以及行内代码 `int *p = &n;`。
若需要保留字面符号（避免触发语法），使用反斜杠转义，例如 \+、\-、\*、\/。
行尾加单个反斜杠 \ 可强制换行。

- 无序列表第一项
- 无序列表第二项
+ 有序列表项

站内链接：#link("/Blog/")[查看博客]
站外链接：#link("https://typst.app/docs/")[Typst 官方文档]（模板会自动附加新标签页打开）
```

在 `/Blog/` 归档目录页中，使用模板内置的条目组件列出专题入口：

```typst
#tufted.blog-entry(
  date: datetime(year: 2026, month: 6, day: 16),
  path: "2026-06-16-CS50/",
  title: "Harvard CS50X 公开课",
)
```

== 代码块与数学公式

=== 代码块

用三个反引号加语言标识（如 `c`、`cpp`、`bash`、`powershell`、`typst`、`text`）即可触发 Typst 语法高亮；前端 `code-blocks.js` 会自动补齐行号和右上角 `Copy` 按钮，`custom.css` 已适配深色模式 WCAG AA 高对比度配色：

````typst
```c
#include <stdio.h>

int main(void)
{
    printf("hello, world\n");
    return 0;
}
```
````

=== 数学公式

数学公式由 `tufted-lib/math.typ` 经 `html.frame(it)` 渲染为矢量 SVG，深色模式下自动反色适配：

- 行内公式用紧贴内容的美元符号包裹，例如 `$O(log n)$`、`$Theta(n^2)$`、`$Omega(n)$`。
- 块级公式在美元符号内侧保留空格，例如：

```typst
$ c_i = (p_i + k) mod 26 $
```

== 图片、旁注与破栏排版（Tufte 能力）

页面专用图片直接放在当前文章目录下，通过相对文件名引用：

```typst
// 1. 普通插图
#image("johnny.PNG", width: 90%)

// 2. 带自动边栏图注的 figure
#figure(caption: "ASCII 码表")[
  #image("ASCII表.png")
]

// 3. 右侧纯文字旁注（桌面端悬停在右栏，移动端内联展开）
#tufted.margin-note[
  这里写补充说明，不会打断主栏阅读节奏。
]

// 4. 自动编号脚注（正文显示上标编号，内容自动排入右侧旁注）
正文中的某个概念#footnote[脚注内容会在桌面端显示在右侧栏。]。

// 5. 破栏宽内容轨道（适合超宽表格、大图或 100+ 列 C++/CUDA 代码块）
#tufted.full-width[
  // 宽内容放在这里
]
```

=== 右侧旁注配图（CS50 讲义同款）

为了把原理图与文字说明整齐地排在右侧 `34%` 旁注轨道（与对应段落首行齐平、带细框与暗色柔和降亮），CS50 笔记统一采用以下写法，放在对应小节首段之前：

```typst
#html.div(class: "marginnote margin-figure")[
  #image("binary_search_tree.png", width: 100%, alt: "Balanced binary search tree")
  #par[A balanced binary search tree preserves $O(log n)$ search.]
]
```

== 学术三线表（Booktabs）

本站表格样式已统一为无竖线的 Booktabs 学术表风格。写表格时务必使用 `table.header(...)` 包裹首行，这样 Typst 会输出语义化的 `<thead>` 与 `<th>`，兼顾表头横线样式与无障碍可读性：

```typst
#table(
  columns: 4,
  table.header([Algorithm], [Worst Case], [Best Case], [Extra Space]),
  [Selection Sort], [$Theta(n^2)$], [$Theta(n^2)$], [$O(1)$],
  [Bubble Sort], [$O(n^2)$], [$Omega(n)$], [$O(1)$],
  [Merge Sort], [$Theta(n log n)$], [$Theta(n log n)$], [$O(n)$],
)
```

== 提示框与标注块（`@preview/theorion`）

需要在笔记中强调易错点或概念总结时，在文件顶部引入 `@preview/theorion:0.6.0`：

```typst
#import "@preview/theorion:0.6.0": *

#note-block[
  整型、浮点与双精度变量均支持算术运算。
]

#tip-block[
  在 C++ 中优先使用 `static_cast<T>(expr)` 替代 C 风格强制类型转换。
]
```

== 建站进阶：Typst HTML 导出原语

除了普通文章写作，本站的首页与模板层还直接用到了 Typst `0.14` 的原生 HTML 模块：

- `html.div` / `html.span` / `html.a` / `html.nav` / `html.header` / `html.footer`：构建站点顶栏、文章流列表行和页脚骨架。
- `html.elem("tag", attrs: (...), body)`：生成通用标签与自定义属性，例如首页 3D Hero 的 `<canvas id="hero3d">`、筛选按钮的 `data-filter-tag` / `aria-pressed`，以及 `metadata.typ` 中的 `<link rel="apple-touch-icon">` 与 Open Graph `<meta>` 标签。
- `sys.inputs.at("page-path", default: "")` 与 `asset-version`：接收 `build.py` 传入的当前页面路径与静态资源版本号，实现导航高亮与防缓存查询串。
- *避坑经验*：Typst 导出 HTML 时会自动把裸内联元素包进 `<p>`；在构建 Flex 导航栏或复合 `<a>` 链接（例如图标 + 站名）时，应用 `html.div` 显式包裹块结构，避免浏览器因非法嵌套 `<p>` 拆裂 DOM。
