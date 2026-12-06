/**
 * 3D Tensor-Octahedron Ray-Traced Hero Engine for Mind_Controlll's Blog.
 * Zero dependencies: pure 3D projection, painter's sort, specular/Fresnel shading,
 * hollowed 3x3x3 Menger GPU Tensor Lattice (20 blocks), floating counter-rotating
 * 3D faceted Octahedron Prism, snappy one-shot ray-tracing flash, and scroll-driven
 * volumetric disassembly.
 */
(() => {
	const canvas = document.getElementById("hero3d");
	const heroSection = document.getElementById("hero-section");
	if (!canvas || !heroSection) return;

	const ctx = canvas.getContext("2d");
	if (!ctx) return;

	const reducedMotionQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
	let reducedMotion = reducedMotionQuery.matches;

	let t0 = performance.now();
	let lastFrameNow = t0;
	let rayT0 = t0 + 780;
	let camYaw = 0.62;
	let camPitch = 0.44;
	let targetYaw = 0.62;
	let targetPitch = 0.44;
	let dragging = false;
	let lastMouse = { x: 0, y: 0 };
	let hover = { x: 0, y: 0 };
	let rafId = null;

	const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
	const lerp = (a, b, t) => a + (b - a) * t;
	const easeOutCubic = (t) => 1 - Math.pow(1 - clamp(t, 0, 1), 3);
	const easeOutQuart = (t) => 1 - Math.pow(1 - clamp(t, 0, 1), 4);
	const easeInOutCubic = (t) =>
		t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2;

	const add3 = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
	const sub3 = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
	const dot3 = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
	const cross3 = (a, b) => [
		a[1] * b[2] - a[2] * b[1],
		a[2] * b[0] - a[0] * b[2],
		a[0] * b[1] - a[1] * b[0],
	];
	const norm3 = (v) => {
		const l = Math.hypot(v[0], v[1], v[2]) || 1;
		return [v[0] / l, v[1] / l, v[2] / l];
	};
	const rotY = (v, a) => {
		const c = Math.cos(a);
		const s = Math.sin(a);
		return [v[0] * c + v[2] * s, v[1], -v[0] * s + v[2] * c];
	};
	const rotX = (v, a) => {
		const c = Math.cos(a);
		const s = Math.sin(a);
		return [v[0], v[1] * c - v[2] * s, v[1] * s + v[2] * c];
	};
	const rotCam = (v, yaw, pitch) => rotX(rotY(v, yaw), pitch);
	const proj3 = (v, cx, cy, focal, dist) => {
		const k = focal / Math.max(dist - v[2], 0.8);
		return [cx + v[0] * k, cy - v[1] * k, v[2], k];
	};
	const shadeRGB = (rgb, inten, spec = 0) =>
		`rgb(${clamp(Math.round(rgb[0] * inten + spec * 255), 0, 255)},${clamp(
			Math.round(rgb[1] * inten + spec * 255),
			0,
			255,
		)},${clamp(Math.round(rgb[2] * inten + spec * 255), 0, 255)})`;

	function isDarkTheme() {
		const attr = document.documentElement.getAttribute("data-theme");
		if (attr === "dark") return true;
		if (attr === "light") return false;
		return window.matchMedia("(prefers-color-scheme: dark)").matches;
	}

	function getPal3D() {
		if (isDarkTheme()) {
			return {
				bg: "#141518",
				layer: "#1b1d22",
				border: "#2e313b",
				fg: "#e4e4de",
				muted: "#8d92a0",
				dots: "rgba(228,228,222,0.14)",
				edge: "rgba(10,11,14,0.85)",
				prismEdge: "rgba(255,235,225,0.55)",
				matDark: [48, 53, 64],
				matMid: [114, 122, 138],
				matLight: [204, 208, 216],
				matRed: [236, 78, 56],
				matPrism: [232, 82, 60],
				matPrismHi: [255, 198, 178],
				rayMain: "#ff6448",
				raySoft: "rgba(228,228,222,0.68)",
				caustic: "rgba(240,95,70,0.22)",
				causticCore: "rgba(255,215,190,0.38)",
				acHex: "#e85a42",
				ambient: 0.4,
			};
		}
		return {
			bg: "#faf9f5",
			layer: "#f2f0e8",
			border: "#d6d2c6",
			fg: "#181818",
			muted: "#696760",
			dots: "rgba(24,24,24,0.17)",
			edge: "rgba(22,22,22,0.72)",
			prismEdge: "rgba(255,245,240,0.65)",
			matDark: [42, 46, 54],
			matMid: [110, 116, 128],
			matLight: [198, 201, 207],
			matRed: [182, 24, 24],
			matPrism: [176, 22, 22],
			matPrismHi: [242, 176, 162],
			rayMain: "#b81818",
			raySoft: "rgba(32,35,42,0.55)",
			caustic: "rgba(176,22,22,0.12)",
			causticCore: "rgba(215,75,45,0.20)",
			acHex: "#a00000",
			ambient: 0.45,
		};
	}

	// 20-block hollowed 3x3x3 Menger Tensor Lattice
	const LATTICE = [];
	for (let x = -1; x <= 1; x++) {
		for (let y = -1; y <= 1; y++) {
			for (let z = -1; z <= 1; z++) {
				if ((x === 0 ? 1 : 0) + (y === 0 ? 1 : 0) + (z === 0 ? 1 : 0) <= 1) {
					LATTICE.push({ x, y, z });
				}
			}
		}
	}

	const BOX_F = [
		[0, 1, 2, 3],
		[5, 4, 7, 6],
		[4, 0, 3, 7],
		[1, 5, 6, 2],
		[3, 2, 6, 7],
		[4, 5, 1, 0],
	];
	const LIGHT_DIR = norm3([0.55, 0.8, 0.62]);
	const RIM_DIR = norm3([-0.72, -0.25, 0.55]);

	function pushBox(list, c, s, rgb, o) {
		const [x, y, z] = c;
		const [hx, hy, hz] = [s[0] / 2, s[1] / 2, s[2] / 2];
		const V = [
			[x - hx, y - hy, z + hz],
			[x + hx, y - hy, z + hz],
			[x + hx, y + hy, z + hz],
			[x - hx, y + hy, z + hz],
			[x - hx, y - hy, z - hz],
			[x + hx, y - hy, z - hz],
			[x + hx, y + hy, z - hz],
			[x - hx, y + hy, z - hz],
		];
		BOX_F.forEach((idx) => list.push({ pts: idx.map((i) => V[i]), rgb, ...o }));
	}

	function pushOct(list, c, rx, ry, rz, sy, sx, pal, o) {
		const B = [
			[0, ry, 0],
			[0, -ry, 0],
			[rx, 0, 0],
			[-rx, 0, 0],
			[0, 0, rz],
			[0, 0, -rz],
		];
		const V = B.map((v) => add3(rotX(rotY(v, sy), sx), c));
		[
			[0, 4, 2],
			[0, 2, 5],
			[0, 5, 3],
			[0, 3, 4],
			[1, 2, 4],
			[1, 5, 2],
			[1, 3, 5],
			[1, 4, 3],
		].forEach((idx, ti) => {
			const rgb =
				ti < 4
					? ti % 2 === 0
						? pal.matPrism
						: [
								lerp(pal.matPrism[0], pal.matPrismHi[0], 0.22),
								lerp(pal.matPrism[1], pal.matPrismHi[1], 0.22),
								lerp(pal.matPrism[2], pal.matPrismHi[2], 0.22),
							]
					: [
							pal.matPrism[0] * 0.82,
							pal.matPrism[1] * 0.82,
							pal.matPrism[2] * 0.82,
						];
			list.push({
				pts: idx.map((i) => V[i]),
				rgb,
				glow: 0.2,
				specPow: 34,
				specAmt: 0.62,
				fresnel: true,
				edgeColor: pal.prismEdge,
				edgeWidth: 1.05,
				...o,
			});
		});
	}

	function resizeHero() {
		const parent = canvas.parentElement;
		if (!parent) return;
		const rect = parent.getBoundingClientRect();
		if (rect.width === 0 || rect.height === 0) return;
		const dpr = Math.min(window.devicePixelRatio || 1, 2.5);
		canvas.width = Math.round(rect.width * dpr);
		canvas.height = Math.round(rect.height * dpr);
		ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
	}

	function renderFrame(now) {
		const parent = canvas.parentElement;
		if (!parent) return;
		const W = parent.clientWidth;
		const H = parent.clientHeight;
		if (W <= 0 || H <= 0) return;

		const dt = clamp((now - lastFrameNow) / 1000, 0, 0.05);
		lastFrameNow = now;
		const tSec = reducedMotion ? 2.4 : (now - t0) / 1000;
		const pal = getPal3D();

		const maxScroll = Math.max(heroSection.offsetHeight * 0.72, 260);
		const scrollP = clamp(window.scrollY / maxScroll, 0, 1);
		const exp = easeInOutCubic(scrollP);
		const fade = 1 - clamp((scrollP - 0.65) / 0.35, 0, 1);

		const introOrbit = reducedMotion
			? 0
			: (1 - easeOutQuart(clamp(tSec / 1.3, 0, 1))) * 0.88;
		if (!reducedMotion && !dragging && tSec > 1.2) {
			targetYaw += 0.216 * dt;
		}
		if (reducedMotion) {
			camYaw = targetYaw;
			camPitch = targetPitch;
		} else {
			const damp = 1 - Math.exp(-5.0 * dt);
			camYaw += (targetYaw + hover.x * 0.22 - camYaw) * damp;
			camPitch +=
				(clamp(targetPitch + hover.y * 0.16, -1.05, 1.05) - camPitch) * damp;
		}
		const yaw = camYaw - introOrbit + scrollP * 0.65;
		const pitch = camPitch + introOrbit * 0.22 - scrollP * 0.22;

		ctx.fillStyle = pal.bg;
		ctx.fillRect(0, 0, W, H);

		const cx = W / 2;
		const cy = H / 2 - scrollP * 48;
		const frameSize = Math.min(W * 0.44, H * 0.68, 320);

		// Subtle hex dot matrix backdrop
		const dotA =
			clamp((tSec - 0.1) / 0.5, 0, 1) * (1 - clamp(scrollP * 1.4, 0, 1));
		if (dotA > 0.01) {
			const step = 28;
			const maxR = Math.min(W, H) * 0.54;
			ctx.save();
			for (let r = -9; r <= 9; r++) {
				for (let c = -16; c <= 16; c++) {
					const x = cx + c * step + (r % 2) * (step / 2);
					const y = cy + r * (step * 0.866);
					const d = Math.hypot(x - cx, y - cy);
					if (d < maxR) {
						ctx.fillStyle = pal.dots;
						ctx.globalAlpha = (1 - d / maxR) * dotA;
						ctx.beginPath();
						ctx.arc(x, y, 1.2, 0, Math.PI * 2);
						ctx.fill();
					}
				}
			}
			ctx.restore();
		}

		// Stepped architectural folder frame + 4 pairs of fanning side cards
		const ft = (tSec - 0.88) / 0.42;
		const flicker =
			ft >= 1
				? 1
				: ft <= 0
					? 0
					: ft < 0.22
						? 0.85
						: ft < 0.36
							? 0.25
							: ft < 0.55
								? 1
								: ft < 0.72
									? 0.45
									: 1;
		const frameA = flicker * (1 - clamp(scrollP * 1.35, 0, 1));
		const fanP =
			easeOutQuart(clamp((tSec - 0.98) / 0.62, 0, 1)) *
			(1 - easeInOutCubic(clamp(scrollP * 1.3, 0, 1)));
		if (frameA > 0.01) {
			[0.45, 0.57, 0.7, 0.84].forEach((sc, idx) => {
				const slot = 3 - idx;
				const w = frameSize * sc;
				const h = frameSize * sc;
				const off = 0.24 * frameSize * (slot + 1) * fanP;
				const a = (1 - slot * 0.21) * frameA * fanP;
				if (a <= 0.01) return;
				[-1, 1].forEach((dir) => {
					ctx.save();
					ctx.globalAlpha = a * 0.9;
					ctx.fillStyle = pal.layer;
					ctx.strokeStyle = pal.border;
					ctx.lineWidth = 1;
					ctx.fillRect(cx + dir * off - w / 2, cy - h / 2, w, h);
					ctx.strokeRect(cx + dir * off - w / 2, cy - h / 2, w, h);
					ctx.restore();
				});
			});

			const fw = frameSize;
			const fh = frameSize;
			const x0 = cx - fw / 2;
			const y0 = cy - fh / 2;
			const tabW = Math.min(fw * 0.56, 152);
			const tabH = 22;
			const bev = 9;
			ctx.save();
			ctx.globalAlpha = frameA;
			ctx.beginPath();
			ctx.moveTo(x0, y0 + fh);
			ctx.lineTo(x0, y0 - tabH + 4);
			ctx.lineTo(x0 + 4, y0 - tabH);
			ctx.lineTo(x0 + tabW - bev, y0 - tabH);
			ctx.lineTo(x0 + tabW, y0);
			ctx.lineTo(x0 + fw, y0);
			ctx.lineTo(x0 + fw, y0 + fh);
			ctx.closePath();
			ctx.fillStyle = pal.layer;
			ctx.fill();
			ctx.strokeStyle = pal.border;
			ctx.lineWidth = 1.2;
			ctx.stroke();
			ctx.fillStyle = pal.muted;
			ctx.font = '600 11px ui-monospace, "JetBrains Mono", monospace';
			ctx.fillText("MIND_CONTROLLL", x0 + 10, y0 - 6);
			ctx.fillStyle = pal.acHex;
			ctx.fillRect(x0 + fw - 8, y0 + fh - 8, 4, 4);
			ctx.restore();
		}

		// Floor optical caustic projection
		const cFade =
			easeOutCubic(clamp((tSec - 0.75) / 0.5, 0, 1)) *
			(1 - clamp(scrollP * 1.4, 0, 1));
		const focal = frameSize * 1.45;
		if (cFade > 0.01) {
			const pF = proj3(rotCam([0, -2.35, 0], yaw, pitch), cx, cy, focal, 9.4);
			const rx = frameSize * (0.27 + Math.sin(tSec * 1.6) * 0.014);
			const ry = rx * (0.28 + Math.abs(Math.sin(pitch)) * 0.22);
			ctx.save();
			ctx.translate(pF[0], pF[1]);
			ctx.scale(1, ry / rx);
			const g = ctx.createRadialGradient(0, 0, 0, 0, 0, rx);
			g.addColorStop(0, pal.causticCore);
			g.addColorStop(0.45, pal.caustic);
			g.addColorStop(1, "rgba(0,0,0,0)");
			ctx.globalAlpha = cFade;
			ctx.fillStyle = g;
			ctx.beginPath();
			ctx.arc(0, 0, rx, 0, Math.PI * 2);
			ctx.fill();
			ctx.strokeStyle = pal.rayMain;
			ctx.globalAlpha = cFade * 0.2;
			ctx.lineWidth = 1.1;
			ctx.beginPath();
			ctx.arc(0, 0, rx * 0.54, 0, Math.PI * 2);
			ctx.stroke();
			ctx.restore();
		}

		// Build 3D geometry queue
		const faces = [];
		const lines = [];
		const dots = [];
		const solidMix = clamp((tSec - 0.72) / 0.36, 0, 1);
		const wavePos = reducedMotion ? -9 : ((tSec * 1.35) % 5.0) - 2.5;

		LATTICE.forEach((cell, idx) => {
			const p = easeOutCubic(
				clamp((tSec - (0.12 + (idx / LATTICE.length) * 0.52)) / 0.4, 0, 1),
			);
			if (p <= 0) return;
			const spread = 1.16 + (1 - p) * 2.1 + exp * 1.75;
			const pos = [cell.x * spread, cell.y * spread, cell.z * spread];
			const pulse =
				!reducedMotion && tSec > 1.3
					? Math.max(
							0,
							1 - Math.abs((cell.x + cell.y + cell.z) * 0.65 - wavePos) * 1.45,
						)
					: 0;
			const sumAbs = Math.abs(cell.x) + Math.abs(cell.y) + Math.abs(cell.z);
			const base =
				sumAbs === 3 ? pal.matDark : cell.y === 1 ? pal.matLight : pal.matMid;
			let mat = base;
			if (pulse > 0.35) {
				const m = clamp((pulse - 0.35) / 0.65, 0, 1) * 0.65;
				mat = [
					lerp(base[0], pal.matRed[0], m),
					lerp(base[1], pal.matRed[1], m),
					lerp(base[2], pal.matRed[2], m),
				];
			}
			pushBox(faces, pos, [0.76, 0.76, 0.76], mat, {
				reveal: p,
				solidMix,
				alpha: fade,
				glow: pulse * 0.16,
			});
		});

		// Floating counter-rotating central 3D Octahedron Prism
		const prismRev = easeOutCubic(clamp((tSec - 0.44) / 0.44, 0, 1));
		const prismY =
			(reducedMotion ? 0 : Math.sin(tSec * 1.8) * 0.055 * (1 - scrollP)) +
			exp * 0.75;
		if (prismRev > 0) {
			const sc = prismRev * (1 + exp * 0.12);
			pushOct(
				faces,
				[0, prismY, 0],
				0.74 * sc,
				1.02 * sc,
				0.74 * sc,
				tSec * 0.65,
				Math.sin(tSec * 0.8) * 0.18,
				pal,
				{ reveal: prismRev, solidMix, alpha: fade },
			);
		}

		// Snappy one-shot 3D ray-tracing flash (0.40s burst + 0.16s hold + 0.65s fast dissolve)
		if (!reducedMotion) {
			const rayAge = (now - rayT0) / 1000;
			const rayFadeOut =
				rayAge <= 0.56
					? 1
					: 1 - easeOutCubic(clamp((rayAge - 0.56) / 0.65, 0, 1));
			const rayProg = easeOutCubic(clamp(rayAge / 0.4, 0, 1));
			const rayEnv = fade * rayFadeOut;
			if (rayAge > 0 && rayEnv > 0.008) {
				const entry = [-3.35 - exp * 0.9, prismY + 0.12, 0.08];
				const hit = [-0.52, prismY + 0.06, 0.04];
				const exit = [0.5, prismY - 0.04, -0.02];
				const pIn = clamp(rayProg * 2.0, 0, 1);
				lines.push({
					a: entry,
					b: [
						lerp(entry[0], hit[0], pIn),
						lerp(entry[1], hit[1], pIn),
						lerp(entry[2], hit[2], pIn),
					],
					color: pal.rayMain,
					glowCol: pal.caustic,
					alpha: 0.92 * rayEnv,
					width: 1.9,
					zBias: 0.15,
				});
				if (rayProg > 0.36) {
					const b = easeOutCubic(clamp((rayProg - 0.36) / 0.25, 0, 1));
					dots.push({
						pos: hit,
						r: 3.0 * b,
						haloR: 16 * b,
						color: "#ffffff",
						haloColor: pal.causticCore,
						alpha: 0.95 * rayEnv,
						zBias: 0.35,
					});
				}
				const pOut = clamp((rayProg - 0.36) * 1.9, 0, 1);
				if (pOut > 0) {
					[
						{
							end: [3.45 + exp * 1.1, prismY + 0.42, -0.14],
							col: pal.rayMain,
							glow: pal.caustic,
							w: 1.85,
							dash: null,
						},
						{
							end: [0.35 + exp * 0.5, prismY + 0.55, 3.35 + exp],
							col: pal.raySoft,
							glow: null,
							w: 1.25,
							dash: [5, 4],
						},
						{
							end: [3.2 + exp * 1.0, prismY - 0.52, -0.58],
							col: pal.raySoft,
							glow: null,
							w: 1.15,
							dash: [3, 5],
						},
					].forEach((r) => {
						lines.push({
							a: exit,
							b: [
								lerp(exit[0], r.end[0], pOut),
								lerp(exit[1], r.end[1], pOut),
								lerp(exit[2], r.end[2], pOut),
							],
							color: r.col,
							glowCol: r.glow,
							alpha: 0.88 * rayEnv,
							width: r.w,
							dash: r.dash,
							zBias: 0.15,
						});
					});
				}
			}
		}

		// Depth-sorted 3D painter's queue
		const q = [];
		for (const f of faces) {
			if (f.reveal <= 0.01 || f.alpha <= 0.01) continue;
			const cp = f.pts.map((p) => rotCam(p, yaw, pitch));
			const n = norm3(cross3(sub3(cp[1], cp[0]), sub3(cp[2], cp[0])));
			let ax = 0;
			let ay = 0;
			let az = 0;
			cp.forEach((p) => {
				ax += p[0];
				ay += p[1];
				az += p[2];
			});
			const cen = [ax / cp.length, ay / cp.length, az / cp.length];
			const view = norm3([-cen[0], -cen[1], 9.4 - cen[2]]);
			const facing = dot3(n, view);
			if (facing < -0.02) continue;
			const diff = Math.max(0, dot3(n, LIGHT_DIR));
			const rim = Math.max(0, dot3(n, RIM_DIR)) * 0.18;
			const spec =
				Math.pow(
					Math.max(0, dot3(n, norm3(add3(LIGHT_DIR, view)))),
					f.specPow || 20,
				) * (f.specAmt || 0.22);
			const fres = f.fresnel
				? Math.pow(1 - clamp(facing, 0, 1), 2.2) * 0.35
				: 0;
			q.push({
				type: "p",
				z: cen[2],
				pts: cp.map((p) => proj3(p, cx, cy, focal, 9.4)),
				fill: shadeRGB(
					f.rgb,
					pal.ambient + diff * 0.72 + rim + (f.glow || 0) + fres,
					spec,
				),
				wc: `rgb(${Math.round(f.rgb[0])},${Math.round(f.rgb[1])},${Math.round(
					f.rgb[2],
				)})`,
				alpha: f.alpha * f.reveal,
				sm: f.solidMix,
				ec: f.edgeColor || pal.edge,
				ew: f.edgeWidth || 0.75,
			});
		}
		for (const ln of lines) {
			if (ln.alpha <= 0.01) continue;
			const aC = rotCam(ln.a, yaw, pitch);
			const bC = rotCam(ln.b, yaw, pitch);
			q.push({
				type: "l",
				z: (aC[2] + bC[2]) * 0.5 + (ln.zBias || 0),
				a: proj3(aC, cx, cy, focal, 9.4),
				b: proj3(bC, cx, cy, focal, 9.4),
				col: ln.color,
				glow: ln.glowCol,
				w: ln.width,
				alpha: ln.alpha,
				dash: ln.dash,
			});
		}
		for (const gd of dots) {
			if (gd.alpha <= 0.01) continue;
			const pC = rotCam(gd.pos, yaw, pitch);
			q.push({
				type: "d",
				z: pC[2] + (gd.zBias || 0.25),
				p: proj3(pC, cx, cy, focal, 9.4),
				r: gd.r,
				hr: gd.haloR,
				col: gd.color,
				hc: gd.haloColor,
				alpha: gd.alpha,
			});
		}
		q.sort((a, b) => a.z - b.z);

		for (const it of q) {
			ctx.save();
			if (it.type === "l") {
				ctx.globalAlpha = it.alpha;
				ctx.lineCap = "round";
				if (it.dash) ctx.setLineDash(it.dash);
				if (it.glow) {
					ctx.strokeStyle = it.glow;
					ctx.lineWidth = it.w * 3.2;
					ctx.beginPath();
					ctx.moveTo(it.a[0], it.a[1]);
					ctx.lineTo(it.b[0], it.b[1]);
					ctx.stroke();
				}
				ctx.strokeStyle = it.col;
				ctx.lineWidth = it.w;
				ctx.beginPath();
				ctx.moveTo(it.a[0], it.a[1]);
				ctx.lineTo(it.b[0], it.b[1]);
				ctx.stroke();
			} else if (it.type === "d") {
				const g = ctx.createRadialGradient(
					it.p[0],
					it.p[1],
					0,
					it.p[0],
					it.p[1],
					it.hr,
				);
				g.addColorStop(0, it.hc);
				g.addColorStop(1, "rgba(0,0,0,0)");
				ctx.globalAlpha = it.alpha;
				ctx.fillStyle = g;
				ctx.beginPath();
				ctx.arc(it.p[0], it.p[1], it.hr, 0, Math.PI * 2);
				ctx.fill();
				ctx.fillStyle = it.col;
				ctx.beginPath();
				ctx.arc(it.p[0], it.p[1], it.r, 0, Math.PI * 2);
				ctx.fill();
			} else {
				ctx.beginPath();
				it.pts.forEach((p, i) =>
					i === 0 ? ctx.moveTo(p[0], p[1]) : ctx.lineTo(p[0], p[1]),
				);
				ctx.closePath();
				if (it.sm < 1) {
					ctx.globalAlpha = it.alpha * 0.2 * (1 - it.sm);
					ctx.fillStyle = it.wc;
					ctx.fill();
					ctx.globalAlpha = it.alpha * (1 - it.sm * 0.7);
					ctx.strokeStyle = it.wc;
					ctx.lineWidth = 1.1;
					ctx.stroke();
				}
				if (it.sm > 0) {
					ctx.globalAlpha = it.alpha * it.sm;
					ctx.fillStyle = it.fill;
					ctx.fill();
					ctx.strokeStyle = it.ec;
					ctx.lineWidth = it.ew;
					ctx.lineJoin = "round";
					ctx.stroke();
				}
			}
			ctx.restore();
		}
	}

	function isHeroVisible() {
		const rect = heroSection.getBoundingClientRect();
		return rect.bottom > -40 && rect.top < window.innerHeight + 40;
	}

	function loop(now) {
		rafId = null;
		if (document.hidden || !isHeroVisible()) return;
		renderFrame(now);
		if (!reducedMotion) {
			rafId = requestAnimationFrame(loop);
		}
	}

	function scheduleFrame() {
		if (reducedMotion) {
			renderFrame(performance.now());
			return;
		}
		if (rafId === null && !document.hidden && isHeroVisible()) {
			lastFrameNow = performance.now();
			rafId = requestAnimationFrame(loop);
		}
	}

	// Pointer interactions (360-degree drag + hover parallax + dblclick ray pulse)
	canvas.addEventListener("pointerdown", (e) => {
		dragging = true;
		lastMouse = { x: e.clientX, y: e.clientY };
		try {
			canvas.setPointerCapture(e.pointerId);
		} catch {}
	});

	canvas.addEventListener("pointermove", (e) => {
		const r = canvas.getBoundingClientRect();
		if (r.width > 0 && r.height > 0) {
			hover.x = ((e.clientX - r.left) / r.width - 0.5) * 2;
			hover.y = ((e.clientY - r.top) / r.height - 0.5) * 2;
		}
		if (dragging) {
			targetYaw += (e.clientX - lastMouse.x) * 0.011;
			targetPitch = clamp(
				targetPitch + (e.clientY - lastMouse.y) * 0.009,
				-1.05,
				1.05,
			);
			lastMouse = { x: e.clientX, y: e.clientY };
			if (reducedMotion) renderFrame(performance.now());
		}
	});

	const endDrag = (e) => {
		dragging = false;
		try {
			canvas.releasePointerCapture(e.pointerId);
		} catch {}
	};
	canvas.addEventListener("pointerup", endDrag);
	canvas.addEventListener("pointercancel", endDrag);
	canvas.addEventListener("pointerleave", () => {
		hover.x = 0;
		hover.y = 0;
	});
	canvas.addEventListener("dblclick", () => {
		if (!reducedMotion) {
			rayT0 = performance.now();
			scheduleFrame();
		}
	});

	// Sync on resize, scroll, theme switch, tab visibility, and reduced motion changes
	if (typeof ResizeObserver !== "undefined") {
		new ResizeObserver(() => {
			resizeHero();
			scheduleFrame();
		}).observe(canvas.parentElement);
	}
	window.addEventListener("resize", () => {
		resizeHero();
		scheduleFrame();
	});
	window.addEventListener(
		"scroll",
		() => {
			if (isHeroVisible()) scheduleFrame();
		},
		{ passive: true },
	);
	document.addEventListener("visibilitychange", () => {
		if (!document.hidden) scheduleFrame();
	});

	new MutationObserver(() => {
		scheduleFrame();
	}).observe(document.documentElement, {
		attributes: true,
		attributeFilter: ["data-theme"],
	});

	reducedMotionQuery.addEventListener("change", (e) => {
		reducedMotion = e.matches;
		if (reducedMotion && rafId !== null) {
			cancelAnimationFrame(rafId);
			rafId = null;
		}
		scheduleFrame();
	});

	resizeHero();
	scheduleFrame();
})();
