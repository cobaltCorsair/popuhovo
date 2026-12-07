#!/usr/bin/env python3
"""Generate 16-bit Magic Marshes ground/paths/bog-channels overlay + full scene preview."""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ASSETS_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
VILLAGE_DIR = ASSETS_DIR / "village"
OVERLAY_OUT = ASSETS_DIR / "magic_marshes_overlay.png"
PREVIEW_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/marsh_overlay_preview.png"
)

W, H = 640, 440

BAYER_4X4 = (
    (0, 8, 2, 10),
    (12, 4, 14, 6),
    (3, 11, 1, 9),
    (15, 7, 13, 5),
)


def _bayer(x: int, y: int) -> float:
    return (BAYER_4X4[y & 3][x & 3] + 0.5) / 16.0


def _hash2(ix: int, iy: int, seed: int = 0) -> float:
    n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    n = n ^ (n >> 16)
    return (n & 0xFFFF) / 65535.0


def _vnoise(x: float, y: float, scale: float, seed: int = 0) -> float:
    fx = x / scale
    fy = y / scale
    ix = math.floor(fx)
    iy = math.floor(fy)
    tx = fx - ix
    ty = fy - iy
    sx = tx * tx * (3.0 - 2.0 * tx)
    sy = ty * ty * (3.0 - 2.0 * ty)
    v00 = _hash2(ix, iy, seed)
    v10 = _hash2(ix + 1, iy, seed)
    v01 = _hash2(ix, iy + 1, seed)
    v11 = _hash2(ix + 1, iy + 1, seed)
    nx0 = v00 + (v10 - v00) * sx
    nx1 = v01 + (v11 - v01) * sx
    return (nx0 + (nx1 - nx0) * sy) * 2.0 - 1.0


def _fbm(x: float, y: float, seed: int = 0) -> float:
    return (
        0.58 * _vnoise(x, y, 18.0, seed + 11)
        + 0.30 * _vnoise(x, y, 8.0, seed + 37)
        + 0.12 * _vnoise(x, y, 3.5, seed + 73)
    )


def _smooth(edge0: float, edge1: float, val: float) -> float:
    t = max(0.0, min(1.0, (val - edge0) / (edge1 - edge0)))
    return t * t * (3.0 - 2.0 * t)


def _smin(a: float, b: float, k: float = 0.25) -> float:
    if a > 50.0:
        return b
    h = max(k - abs(a - b), 0.0) / k
    return min(a, b) - h * h * k * 0.25


def _lerp_rgb(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        int(round(a[0] + (b[0] - a[0]) * t)),
        int(round(a[1] + (b[1] - a[1]) * t)),
        int(round(a[2] + (b[2] - a[2]) * t)),
    )


def _blend_px(buf: list[int], x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if x < 0 or y < 0 or x >= W or y >= H:
        return
    idx = (y * W + x) * 4
    sr, sg, sb, sa = col
    if sa <= 0:
        return
    da = buf[idx + 3]
    if da == 0 or sa == 255:
        buf[idx] = sr
        buf[idx + 1] = sg
        buf[idx + 2] = sb
        buf[idx + 3] = sa
        return
    a = sa / 255.0
    oa = da / 255.0
    out_a = a + oa * (1.0 - a)
    if out_a <= 0.001:
        return
    buf[idx] = int((sr * a + buf[idx] * oa * (1.0 - a)) / out_a)
    buf[idx + 1] = int((sg * a + buf[idx + 1] * oa * (1.0 - a)) / out_a)
    buf[idx + 2] = int((sb * a + buf[idx + 2] * oa * (1.0 - a)) / out_a)
    buf[idx + 3] = int(out_a * 255.0)


def channel_center_x(y: float) -> float:
    # Smooth luminous bog channel passing under boardwalk at y=232, x=392
    return 392.0 + 18.0 * math.sin((y - 232.0) * 0.017) + 6.0 * math.cos((y - 232.0) * 0.036)


def channel_half_width(y: float) -> float:
    return 24.0 + 5.0 * math.sin(y * 0.024)


def _catmull_rom(pts: list[tuple[float, float]], steps: int = 22) -> list[tuple[float, float]]:
    ext = [pts[0]] + pts + [pts[-1]]
    out: list[tuple[float, float]] = []
    segs = len(pts) - 1
    for i in range(segs):
        p0, p1, p2, p3 = ext[i], ext[i + 1], ext[i + 2], ext[i + 3]
        for s in range(steps + (1 if i == segs - 1 else 0)):
            t = s / float(steps)
            t2, t3 = t * t, t * t * t
            x = 0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    return out


def _paint_biome_washes(buf: list[int]) -> None:
    for y in range(H):
        for x in range(W):
            wx = _vnoise(x, y, 42.0, 149) * 26.0
            wy = _vnoise(x, y, 42.0, 263) * 24.0
            n_patch = _fbm(x, y, 331)
            n_fine = _hash2(x, y, 947)

            w_north = 1.0 - _smooth(48.0, 114.0, y + wy * 0.6)
            w_south = _smooth(342.0, 412.0, y + wy * 0.6)
            w_west = 1.0 - _smooth(34.0, 94.0, x + wx * 0.5)
            w_east = _smooth(550.0, 616.0, x + wx * 0.5)
            edge_fade = (
                _smooth(2.0, 28.0, float(x))
                * _smooth(2.0, 28.0, float(W - 1 - x))
                * _smooth(2.0, 24.0, float(y))
                * _smooth(2.0, 24.0, float(H - 1 - y))
            )

            d_island = math.hypot((x - 522.0) / 86.0, (y - 226.0) / 108.0) + n_patch * 0.14
            d_west_moss = math.hypot((x - 216.0) / 118.0, (y - 238.0) / 104.0) + n_patch * 0.14
            w_tussock = max(1.0 - _smooth(0.54, 1.04, d_island), 1.0 - _smooth(0.56, 1.06, d_west_moss))

            rim_w = max(w_north, w_south, w_west, w_east)
            if rim_w > 0.25:
                if n_fine > 0.986 and n_patch < -0.05:
                    col = (64, 118, 92, int(205 * rim_w))
                elif n_patch < -0.14:
                    col = (24, 52, 48, int(190 * rim_w))
                else:
                    col = (36, 70, 56, int(160 * rim_w))
            elif w_tussock > 0.25:
                if n_fine > 0.992:
                    col = (128, 232, 198, int(210 * w_tussock)) if (x + y) % 2 == 0 else (246, 194, 88, int(210 * w_tussock))
                elif n_patch > 0.15:
                    col = (68, 132, 76, int(125 * w_tussock))
                else:
                    col = (44, 92, 64, int(115 * w_tussock))
            else:
                if n_fine > 0.993:
                    col = (146, 212, 168, 165)
                elif n_patch < -0.18:
                    col = (30, 62, 54, 150)
                else:
                    col = (44, 82, 62, 120)

            if edge_fade < 1.0:
                col = (col[0], col[1], col[2], int(round(col[3] * edge_fade)))
            _blend_px(buf, x, y, col)

    # Luminous mossy circle & runes around Ancient Marsh Willow-Heart (526, 224)
    for y in range(180, 270):
        for x in range(474, 578):
            d = math.hypot((x - 526.0) / 42.0, (y - 224.0) / 28.0) + _fbm(x, y, 751) * 0.12
            if 0.85 < d <= 1.05:
                _blend_px(buf, x, y, (72, 162, 118, 210))
            elif d <= 0.85:
                g = _hash2(x, y, 757)
                if g > 0.972:
                    _blend_px(buf, x, y, (134, 248, 212, 235))
                elif g > 0.958:
                    _blend_px(buf, x, y, (248, 204, 98, 230))
                elif g > 0.35:
                    _blend_px(buf, x, y, (88, 124, 102, 175))

    # Warm campfire apron at (268, 246)
    for y in range(218, 276):
        for x in range(230, 306):
            d = math.hypot((x - 268.0) / 30.0, (y - 246.0) / 20.0) + _fbm(x, y, 819) * 0.14
            if d < 1.0:
                col = (138, 118, 78, 200) if _hash2(x, y, 821) > 0.45 else (112, 96, 66, 190)
                _blend_px(buf, x, y, col)


def _paint_paths(buf: list[int]) -> None:
    u_field = [99.0] * (W * H)

    def paint_ribbon(pts: list[tuple[float, float]], half_w: float, seed: int) -> None:
        samples = _catmull_rom(pts, steps=20)
        for k in range(len(samples) - 1):
            ax, ay = samples[k]
            bx, by = samples[k + 1]
            abx, aby = bx - ax, by - ay
            ab2 = abx * abx + aby * aby + 1e-6
            pad = int(half_w + 10)
            for y in range(max(0, int(min(ay, by) - pad)), min(H, int(max(ay, by) + pad + 1))):
                row = y * W
                for x in range(max(0, int(min(ax, bx) - pad)), min(W, int(max(ax, bx) + pad + 1))):
                    t = max(0.0, min(1.0, ((x - ax) * abx + (y - ay) * aby) / ab2))
                    px, py = ax + abx * t, ay + aby * t
                    dist = math.hypot(x - px, y - py)
                    n = _fbm(x, y, seed) * 0.20 + _vnoise(x, y, 7.0, seed + 5) * 0.08
                    u = (dist / half_w) + n
                    if u < 1.32:
                        u_field[row + x] = _smin(u_field[row + x], u, 0.24)

    # Western Marsh Arch (68, 232) -> Campfire -> Boardwalk west end (332, 232)
    paint_ribbon([(68.0, 232.0), (146.0, 234.0), (242.0, 238.0), (334.0, 232.0)], 10.5, 403)
    # Boardwalk east end (452, 232) -> Marsh Heart Glade (526, 224) & Marsh Keeper (476, 272)
    paint_ribbon([(450.0, 232.0), (492.0, 228.0), (526.0, 224.0)], 10.0, 419)
    paint_ribbon([(478.0, 232.0), (476.0, 272.0), (512.0, 314.0)], 8.5, 433)
    # North & south bog loops for cloudberries & WashTub
    paint_ribbon([(166.0, 234.0), (176.0, 174.0), (216.0, 174.0), (268.0, 146.0)], 8.5, 449)
    paint_ribbon([(168.0, 238.0), (168.0, 286.0), (238.0, 318.0), (294.0, 336.0)], 8.5, 463)

    for y in range(H):
        cx = channel_center_x(float(y))
        hw = channel_half_width(float(y))
        row = y * W
        for x in range(W):
            if abs(x - cx) < hw + 8:
                continue
            u = u_field[row + x]
            if u > 1.15:
                continue
            g = _fbm(x, y, 521)
            fine = _hash2(x, y, 593)
            if u > 0.94:
                if fine > 0.32:
                    _blend_px(buf, x, y, (52, 98, 62, 195))
            elif u > 0.78:
                _blend_px(buf, x, y, (88, 92, 64, 215) if g < 0.0 else (104, 102, 74, 215))
            else:
                if fine > 0.966:
                    _blend_px(buf, x, y, (132, 146, 134, 235))
                elif fine > 0.950:
                    _blend_px(buf, x, y, (68, 66, 48, 215))
                else:
                    c = _lerp_rgb((138, 128, 94), (112, 104, 74), max(0.0, min(1.0, (u / 0.78) * 0.7 + g * 0.25)))
                    _blend_px(buf, x, y, (c[0], c[1], c[2], 230))


def _paint_bog_waters(buf: list[int]) -> None:
    # Small scenic bog pools in NW & NE corners plus main N-S bog channel around x ~ 392
    pools = [
        (106.0, 92.0, 44.0, 24.0),
        (548.0, 368.0, 46.0, 24.0),
    ]
    for y in range(H):
        cx = channel_center_x(float(y))
        hw = channel_half_width(float(y))
        y_fade = _smooth(0.0, 14.0, float(y)) * _smooth(0.0, 14.0, float(H - 1 - y))
        for x in range(W):
            n_edge = _fbm(x, y, 613) * 4.2 + _vnoise(x, y, 8.0, 641) * 1.8
            d_chan = abs(x - cx) - hw + n_edge
            if 216 <= y <= 250 and (x < cx - hw + 2 or x > cx + hw - 2):
                if d_chan < 8.0:
                    _blend_px(buf, x, y, (124, 120, 82, int(200 * y_fade)))
                continue

            d = d_chan
            for px_c, py_c, prx, pry in pools:
                pd = (math.hypot((x - px_c) / prx, (y - py_c) / pry) - 1.0) * 24.0 + n_edge * 0.7
                d = min(d, pd)

            if d > 11.0:
                continue
            elif d > 4.2:
                fade = 1.0 - (d - 4.2) / 6.8
                if fade > _bayer(x, y):
                    col = (68, 98, 62, int(210 * y_fade)) if _hash2(x, y, 653) > 0.45 else (54, 84, 62, int(205 * y_fade))
                    _blend_px(buf, x, y, col)
            elif d > 1.5:
                col = (94, 126, 98, 240) if _hash2(x, y, 659) > 0.84 else (52, 74, 56, 240)
                _blend_px(buf, x, y, (col[0], col[1], col[2], int(col[3] * y_fade)))
            elif d > 0.0:
                _blend_px(buf, x, y, (20, 56, 60, int(255 * y_fade)))
            elif d > -2.8:
                rgb = (128, 224, 198) if _bayer(x, y) < 0.7 else (78, 174, 158)
                _blend_px(buf, x, y, (rgb[0], rgb[1], rgb[2], int(255 * y_fade)))
            else:
                depth = min(1.0, (-d - 2.8) / 15.0)
                q = math.floor(depth * 4.0 + (1.0 if (depth * 4.0 % 1.0) > _bayer(x, y) else 0.0)) / 4.0
                rgb = _lerp_rgb((42, 134, 128), (18, 68, 76), q)
                if depth > 0.35 and _hash2(x // 3, y // 3, 719) > 0.94:
                    rgb = _lerp_rgb(rgb, (132, 246, 212), 0.42)
                if y % 11 == 0 and ((x + y * 3) % 21 < 4) and _hash2(x // 5, y, 743) > 0.55:
                    rgb = _lerp_rgb(rgb, (148, 236, 216), 0.42)
                _blend_px(buf, x, y, (rgb[0], rgb[1], rgb[2], int(255 * y_fade)))


def _draw_details(img: Image.Image) -> None:
    d = ImageDraw.Draw(img)
    for ry in (56, 118, 176, 286, 344, 396):
        cx = channel_center_x(float(ry))
        hw = channel_half_width(float(ry))
        rx = int(round(cx - hw - 1 if (ry % 2 == 0) else cx + hw + 1))
        for dx, h_stalk, puff in [(-3, 14, True), (0, 17, True), (3, 12, False)]:
            sx = rx + dx
            d.line((sx, ry + 2, sx + (1 if dx > 0 else -1), ry - h_stalk), fill=(44, 96, 54, 255), width=2)
            if puff:
                d.ellipse((sx - 2, ry - h_stalk - 2, sx + 2, ry - h_stalk + 2), fill=(238, 250, 234, 255))

    # Shadow and shimmer ripples under horizontal boardwalk (placed at (328, 208), 128x48)
    d.rectangle((364, 248, 420, 258), fill=(18, 62, 68, 165))
    d.line((364, 259, 420, 259), fill=(142, 238, 212, 185))

    for lx, ly in [(int(channel_center_x(142)) + 3, 142), (int(channel_center_x(320)) - 4, 320), (104, 92), (546, 368)]:
        d.ellipse((lx - 7, ly - 4 + 2, lx + 7, ly + 4 + 2), fill=(18, 64, 70, 175))
        d.ellipse((lx - 7, ly - 4, lx + 7, ly + 4), fill=(52, 132, 72, 255), outline=(28, 72, 42, 255))
        d.ellipse((lx - 4, ly - 3, lx + 3, ly + 1), fill=(92, 176, 98, 255))
        if lx > 120:
            d.rectangle((lx - 1, ly - 2, lx + 1, ly), fill=(250, 212, 134, 255))


def render_preview(overlay: Image.Image) -> None:
    meadow = Image.open(ASSETS_DIR / "glade_meadow_tiles.png").convert("RGBA")
    mw, mh = meadow.size
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for ty in range(0, H, mh):
        for tx in range(0, W, mw):
            canvas.alpha_composite(meadow, (tx, ty))
    canvas.alpha_composite(overlay, (0, 0))

    boardwalk_p = VILLAGE_DIR / "prop_marsh_boardwalk.png"
    if boardwalk_p.exists():
        bw_img = Image.open(boardwalk_p).convert("RGBA")
        canvas.alpha_composite(bw_img, (328, 208))

    def stamp(rel_path: str, x: float, y: float, scale: float = 1.0, ay: float = 0.88) -> tuple[float, Image.Image, int, int]:
        p = ASSETS_DIR / rel_path
        if not p.exists():
            return (y, Image.new("RGBA", (1, 1), (0, 0, 0, 0)), int(x), int(y))
        im = Image.open(p).convert("RGBA")
        if abs(scale - 1.0) > 0.01:
            nw = max(1, int(round(im.width * scale)))
            nh = max(1, int(round(im.height * scale)))
            im = im.resize((nw, nh), Image.Resampling.BOX)
            px = im.load()
            for py in range(nh):
                for pxx in range(nw):
                    r, g, b, a = px[pxx, py]
                    px[pxx, py] = (r, g, b, 255 if a >= 118 else 0)
        return (y, im, int(round(x - im.width * 0.5)), int(round(y - im.height * ay)))

    items = [
        stamp("village/landmark_marsh_arch.png", 68, 232, 1.0, 0.90),
        stamp("village/prop_marsh_heart.png", 526, 224, 1.0, 0.86),
        stamp("village/lantern_post.png", 112, 204, 1.0, 0.90),
        stamp("village/lantern_post.png", 322, 204, 1.0, 0.90),
        stamp("village/lantern_post.png", 464, 204, 1.0, 0.90),
        stamp("village/village_wash_tub.png", 168, 286, 1.0, 0.85),
        stamp("village/village_campfire.png", 268, 246, 1.0, 0.85),
        stamp("bushes/bush_cloudberry_full.png", 272, 146, 1.0, 0.85),
        stamp("bushes/bush_cloudberry_full.png", 522, 152, 1.0, 0.85),
        stamp("bushes/bush_cranberry_full.png", 294, 336, 1.0, 0.85),
        stamp("bushes/bush_cranberry_full.png", 514, 314, 1.0, 0.85),
        stamp("bushes/bush_blueberry_full.png", 184, 154, 1.0, 0.85),
        stamp("bushes/bush_bog_cotton_reeds.png", 136, 134, 1.0, 0.85),
        stamp("bushes/bush_bog_cotton_reeds.png", 336, 132, 1.0, 0.85),
        stamp("bushes/bush_bog_cotton_reeds.png", 448, 304, 1.0, 0.85),
        stamp("bushes/bush_bog_mushrooms.png", 224, 198, 1.0, 0.85),
        stamp("bushes/bush_bog_mushrooms.png", 488, 256, 1.0, 0.85),
        stamp("tree_willow_mossy.png", 84, 72, 0.58, 0.90),
        stamp("tree_pine_ancient.png", 224, 68, 0.56, 0.90),
        stamp("tree_willow_mossy.png", 486, 74, 0.60, 0.90),
        stamp("tree_pine_ancient.png", 588, 76, 0.58, 0.90),
        stamp("tree_willow_mossy.png", 34, 358, 0.58, 0.90),
        stamp("tree_pine_ancient.png", 132, 434, 0.56, 0.90),
        stamp("tree_willow_mossy.png", 582, 312, 0.58, 0.90),
    ]
    items.sort(key=lambda t: t[0])
    for _y, im, ox, oy in items:
        canvas.alpha_composite(im, (ox, oy))

    PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(PREVIEW_OUT)
    print(f"Saved preview {PREVIEW_OUT} ({canvas.size})")


def main() -> None:
    buf = [0] * (W * H * 4)
    _paint_biome_washes(buf)
    _paint_paths(buf)
    _paint_bog_waters(buf)
    img = Image.frombytes("RGBA", (W, H), bytes(buf))
    _draw_details(img)
    OVERLAY_OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OVERLAY_OUT)
    print(f"Saved {OVERLAY_OUT} ({img.size})")
    render_preview(img)


if __name__ == "__main__":
    main()
