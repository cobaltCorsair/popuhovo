#!/usr/bin/env python3
"""Generate 16-bit Bramble Thicket ground/paths/woodland-brook overlay + full scene preview."""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ASSETS_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
VILLAGE_DIR = ASSETS_DIR / "village"
OVERLAY_OUT = ASSETS_DIR / "bramble_thicket_overlay.png"
PREVIEW_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/bramble_thicket_preview.png"
)

W, H = 640, 440
OUTLINE = (38, 22, 16, 255)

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


def brook_center_x(y: float) -> float:
    # Smooth forest stream crossing y=236 near x=406 (dead-center under the 128px footbridge)
    return 406.0 + 18.0 * math.sin((y - 236.0) * 0.017) + 6.0 * math.sin((y - 236.0) * 0.041)


def brook_half_width(y: float) -> float:
    return 19.0 + 4.0 * math.cos(y * 0.025)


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
            wx = _vnoise(x, y, 42.0, 131) * 26.0
            wy = _vnoise(x, y, 42.0, 241) * 24.0
            n_patch = _fbm(x, y, 317)
            n_fine = _hash2(x, y, 929)

            w_north = 1.0 - _smooth(52.0, 118.0, y + wy * 0.6)
            w_south = _smooth(340.0, 410.0, y + wy * 0.6)
            w_west = 1.0 - _smooth(38.0, 96.0, x + wx * 0.5)
            w_east = _smooth(548.0, 614.0, x + wx * 0.5)
            edge_fade = (
                _smooth(2.0, 26.0, float(x))
                * _smooth(2.0, 26.0, float(W - 1 - x))
                * _smooth(2.0, 22.0, float(y))
                * _smooth(2.0, 22.0, float(H - 1 - y))
            )

            d_glade = math.hypot((x - 248.0) / 118.0, (y - 230.0) / 102.0) + n_patch * 0.14
            d_grove = math.hypot((x - 532.0) / 76.0, (y - 238.0) / 106.0) + n_patch * 0.14
            w_glade = max(1.0 - _smooth(0.55, 1.02, d_glade), 1.0 - _smooth(0.58, 1.05, d_grove))

            rim_w = max(w_north, w_south, w_west, w_east)
            col = None
            if rim_w > 0.25:
                if n_fine > 0.984 and n_patch < -0.05:
                    col = (66, 46, 38, int(215 * rim_w))   # Dark twig/oak bark grain
                elif n_patch < -0.15:
                    col = (26, 38, 36, int(195 * rim_w))   # Deep moss-indigo canopy shadow
                else:
                    col = (38, 54, 40, int(165 * rim_w))   # Moody twilight thicket shade
            elif w_glade > 0.25:
                if n_fine > 0.992:
                    col = (204, 134, 174, int(215 * w_glade)) if (x + y) % 2 == 0 else (126, 102, 194, int(210 * w_glade))
                elif n_patch > 0.16:
                    col = (74, 114, 58, int(120 * w_glade))
                else:
                    col = (44, 68, 44, int(115 * w_glade))
            else:
                if n_fine > 0.994:
                    col = (182, 148, 98, 170)
                elif n_patch < -0.18:
                    col = (32, 48, 42, 155)
                else:
                    col = (42, 60, 44, 125)

            if col is not None:
                if edge_fade < 1.0:
                    col = (col[0], col[1], col[2], int(round(col[3] * edge_fade)))
                _blend_px(buf, x, y, col)

    # 1. Carved mossy flagstone & sloe-berry plaza around Bramble Bell Shrine (258, 128)
    for y in range(100, 164):
        for x in range(214, 304):
            d = math.hypot((x - 258.0) / 36.0, (y - 132.0) / 22.0) + _fbm(x, y, 740) * 0.14
            if 0.84 < d <= 1.04:
                _blend_px(buf, x, y, (72, 108, 52, 200))
            elif d <= 0.84:
                g = _hash2(x, y, 741)
                if g > 0.972:
                    _blend_px(buf, x, y, (118, 86, 178, 235))  # Fallen sloe berries
                elif g > 0.960:
                    _blend_px(buf, x, y, (242, 176, 198, 225))  # Wild rose petals
                elif g > 0.36:
                    _blend_px(buf, x, y, (134, 136, 124, 175))

    # 2. Hearth dirt apron under lakeside/thicket campfire (248, 326)
    for y in range(298, 356):
        for x in range(210, 286):
            d = math.hypot((x - 246.0) / 30.0, (y - 326.0) / 20.0) + _fbm(x, y, 811) * 0.14
            if d < 1.0:
                col = (164, 128, 78, 205) if _hash2(x, y, 812) > 0.45 else (142, 108, 66, 195)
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

    # Western main path -> bridge west entry
    paint_ribbon([(74.0, 238.0), (144.0, 236.0), (236.0, 236.0), (344.0, 236.0)], 11.0, 401)
    # Bridge east exit -> Secret Blackthorn Berry Grove loops
    paint_ribbon([(466.0, 236.0), (518.0, 236.0), (546.0, 192.0), (538.0, 152.0)], 9.5, 415)
    paint_ribbon([(512.0, 238.0), (534.0, 286.0), (512.0, 336.0)], 8.5, 429)
    # Northern branch -> WashTub & Bramble Bell Shrine
    paint_ribbon([(162.0, 230.0), (168.0, 168.0), (178.0, 138.0), (256.0, 134.0)], 9.0, 443)
    # Southern branch -> Campfire & western blueberry nook
    paint_ribbon([(198.0, 244.0), (218.0, 294.0), (246.0, 326.0)], 8.5, 457)
    paint_ribbon([(216.0, 290.0), (176.0, 314.0), (138.0, 316.0)], 7.5, 471)

    for y in range(H):
        cx = brook_center_x(float(y))
        hw = brook_half_width(float(y))
        row = y * W
        for x in range(W):
            if abs(x - cx) < hw + 8:
                continue
            u = u_field[row + x]
            if u > 1.15:
                continue
            g = _fbm(x, y, 509)
            fine = _hash2(x, y, 587)
            if u > 0.94:
                if fine > 0.30:
                    _blend_px(buf, x, y, (42, 68, 38, 200))
            elif u > 0.78:
                _blend_px(buf, x, y, (102, 78, 54, 225) if g < 0.0 else (116, 88, 62, 220))
            else:
                if fine > 0.968:
                    _blend_px(buf, x, y, (118, 116, 114, 240))
                elif fine > 0.952:
                    _blend_px(buf, x, y, (72, 52, 38, 220))
                else:
                    c = _lerp_rgb((142, 112, 78), (118, 90, 62), max(0.0, min(1.0, (u / 0.78) * 0.7 + g * 0.25)))
                    _blend_px(buf, x, y, (c[0], c[1], c[2], 235))


def _paint_brook(buf: list[int]) -> None:
    for y in range(H):
        cx = brook_center_x(float(y))
        hw = brook_half_width(float(y))
        y_fade = _smooth(0.0, 14.0, float(y)) * _smooth(0.0, 14.0, float(H - 1 - y))
        for x in range(max(0, int(cx - hw - 18)), min(W, int(cx + hw + 18))):
            n_edge = _fbm(x, y, 607) * 3.8 + _vnoise(x, y, 8.0, 631) * 1.8
            d = abs(x - cx) - hw + n_edge  # <=0: water, >0: bank

            # Leave crisp bridge ends on banks cleanly blended
            if 216 <= y <= 252 and (x < cx - hw + 2 or x > cx + hw - 2):
                if d < 8.0:
                    _blend_px(buf, x, y, (152, 122, 78, int(205 * y_fade)))
                continue

            if d > 12.0:
                continue
            elif d > 4.5:
                # Muddy peat & mossy bank lip
                fade = 1.0 - (d - 4.5) / 7.5
                if fade > _bayer(x, y):
                    col = (94, 78, 52, int(215 * y_fade)) if _hash2(x, y, 644) > 0.45 else (74, 98, 52, int(205 * y_fade))
                    _blend_px(buf, x, y, col)
            elif d > 1.5:
                # Damp river pebbles & dark mud border
                col = (128, 124, 112, 245) if _hash2(x, y, 645) > 0.85 else (78, 62, 46, 245)
                _blend_px(buf, x, y, (col[0], col[1], col[2], int(col[3] * y_fade)))
            elif d > 0.0:
                _blend_px(buf, x, y, (24, 44, 62, int(255 * y_fade)))
            elif d > -2.8:
                # Pale misty brook foam highlight
                rgb = (138, 186, 198) if _bayer(x, y) < 0.7 else (96, 148, 168)
                _blend_px(buf, x, y, (rgb[0], rgb[1], rgb[2], int(255 * y_fade)))
            else:
                depth = min(1.0, (-d - 2.8) / 14.0)
                q = math.floor(depth * 4.0 + (1.0 if (depth * 4.0 % 1.0) > _bayer(x, y) else 0.0)) / 4.0
                rgb = _lerp_rgb((44, 108, 128), (22, 56, 82), q)
                if depth < 0.35 and _hash2(x // 2, y // 2, 711) > 0.92:
                    rgb = _lerp_rgb(rgb, (94, 108, 108), 0.45)
                if y % 11 == 0 and ((x + y * 3) % 21 < 4) and _hash2(x // 5, y, 739) > 0.55:
                    rgb = _lerp_rgb(rgb, (132, 190, 206), 0.40)
                _blend_px(buf, x, y, (rgb[0], rgb[1], rgb[2], int(255 * y_fade)))


def _draw_details(img: Image.Image) -> None:
    d = ImageDraw.Draw(img)

    # 1. Stream bank reeds / cattails along brook bends
    for ry in (54, 114, 174, 286, 338, 392):
        cx = brook_center_x(float(ry))
        hw = brook_half_width(float(ry))
        rx = int(round(cx - hw - 1 if (ry % 2 == 0) else cx + hw + 1))
        for dx, h_stalk, head in [(-3, 13, True), (0, 16, True), (3, 11, False)]:
            sx = rx + dx
            d.line((sx, ry + 2, sx + (1 if dx > 0 else -1), ry - h_stalk), fill=(48, 92, 42, 255), width=2)
            d.line((sx, ry + 1, sx, ry - h_stalk + 2), fill=(86, 146, 62, 255), width=1)
            if head:
                d.rectangle((sx - 1, ry - h_stalk + 1, sx + 1, ry - h_stalk + 5), fill=(104, 62, 34, 255))

    # 2. Pixel lily pads & dark teal stream shadow underneath the new Bramble Footbridge (at (342, 212), 128x47)
    d.rectangle((378, 250, 434, 260), fill=(22, 54, 76, 165))
    d.line((378, 261, 434, 261), fill=(164, 222, 228, 175))
    for rx in (384, 412, 432):
        d.line((rx - 4, 261, rx + 4, 261), fill=(198, 240, 246, 220))

    # Quiet brook lily pads
    for lx, ly in [(int(brook_center_x(138)) + 3, 138), (int(brook_center_x(316)) - 4, 316)]:
        d.ellipse((lx - 7, ly - 4 + 2, lx + 7, ly + 4 + 2), fill=(24, 58, 78, 175))
        d.ellipse((lx - 7, ly - 4, lx + 7, ly + 4), fill=(52, 118, 56, 255), outline=(30, 68, 34, 255))
        d.ellipse((lx - 5, ly - 3, lx + 4, ly + 2), fill=(84, 158, 72, 255))


def render_preview(overlay: Image.Image) -> None:
    meadow = Image.open(ASSETS_DIR / "glade_meadow_tiles.png").convert("RGBA")
    mw, mh = meadow.size
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for ty in range(0, H, mh):
        for tx in range(0, W, mw):
            canvas.alpha_composite(meadow, (tx, ty))
    canvas.alpha_composite(overlay, (0, 0))

    bridge_img = Image.open(VILLAGE_DIR / "prop_bramble_bridge.png").convert("RGBA")
    canvas.alpha_composite(bridge_img, (342, 212))

    def stamp(rel_path: str, x: float, y: float, scale: float = 1.0, ay: float = 0.88) -> tuple[float, Image.Image, int, int]:
        im = Image.open(ASSETS_DIR / rel_path).convert("RGBA")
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
        stamp("village/landmark_bramble_arch.png", 72, 238, 1.0, 0.90),
        stamp("village/street_signpost.png", 110, 260, 1.0, 0.88),
        stamp("village/lantern_post.png", 114, 210, 1.0, 0.90),
        stamp("village/lantern_post.png", 336, 206, 1.0, 0.90),
        stamp("village/lantern_post.png", 478, 210, 1.0, 0.90),
        stamp("village/prop_bramble_shrine.png", 258, 128, 1.0, 0.86),
        stamp("village/village_wash_tub.png", 168, 134, 1.0, 0.85),
        stamp("village/village_campfire.png", 248, 326, 1.0, 0.85),
        stamp("village/barter_stump_pie.png", 214, 330, 1.0, 0.85),
        stamp("mossy_boulder.png", 294, 138, 1.0, 0.85),
        stamp("mossy_rock_small.png", 224, 136, 1.0, 0.85),
        stamp("mossy_boulder.png", 374, 174, 1.0, 0.85),
        stamp("mossy_rock_small.png", 376, 286, 1.0, 0.85),
        stamp("mossy_boulder.png", 448, 172, 1.0, 0.85),
        stamp("stepping_stones.png", 162, 224, 0.85, 0.50),
        stamp("stepping_stones.png", 310, 232, 0.85, 0.50),
        stamp("stepping_stones.png", 494, 234, 0.85, 0.50),
        # Lush bramble thickets & flora
        stamp("bushes/bush_bramble.png", 116, 114, 1.0, 0.85),
        stamp("bushes/bush_bramble.png", 336, 128, 1.0, 0.85),
        stamp("bushes/bush_bramble.png", 358, 336, 1.0, 0.85),
        stamp("bushes/bush_bramble.png", 456, 316, 1.0, 0.85),
        stamp("bushes/bush_bramble.png", 584, 148, 1.0, 0.85),
        stamp("bushes/bush_rosehip.png", 66, 166, 1.0, 0.85),
        stamp("bushes/bush_rosehip.png", 582, 304, 1.0, 0.85),
        stamp("bushes/bush_bog_mushrooms.png", 290, 198, 1.0, 0.85),
        stamp("bushes/bush_bog_mushrooms.png", 482, 284, 1.0, 0.85),
        stamp("bushes/bush_giant_fern.png", 128, 214, 1.0, 0.85),
        stamp("bushes/bush_giant_fern.png", 344, 272, 1.0, 0.85),
        stamp("bushes/bush_burdock_leaves.png", 198, 366, 1.0, 0.85),
        stamp("fern.png", 174, 272, 1.0, 0.85),
        stamp("wildflowers.png", 242, 202, 1.0, 0.85),
        stamp("wildflowers.png", 516, 188, 1.0, 0.85),
        # Harvestable berry bushes preview
        stamp("bushes/bush_currant_full.png", 536, 150, 1.0, 0.85),
        stamp("bushes/bush_gooseberry_full.png", 568, 224, 1.0, 0.85),
        stamp("bushes/bush_cranberry_full.png", 542, 316, 1.0, 0.85),
        stamp("bushes/bush_raspberry_full.png", 494, 344, 1.0, 0.85),
        stamp("bushes/bush_blueberry_full.png", 138, 314, 1.0, 0.85),
        # 10 scaled perimeter Popuhovo trees clearly framing all 4 rims
        stamp("tree_gnarled_leaning.png", 86, 74, 0.60, 0.90),
        stamp("tree_pine_ancient.png", 206, 66, 0.56, 0.90),
        stamp("tree_birch_tall.png", 316, 74, 0.58, 0.90),
        stamp("tree_willow_mossy.png", 476, 76, 0.62, 0.90),
        stamp("tree_pine_ancient.png", 588, 72, 0.58, 0.90),
        stamp("tree_maple_amber.png", 28, 158, 0.56, 0.90),
        stamp("tree_rowan_berries.png", 28, 346, 0.58, 0.90),
        stamp("tree_pine_ancient.png", 112, 434, 0.58, 0.90),
        stamp("tree_gnarled_leaning.png", 284, 436, 0.58, 0.90),
        stamp("tree_willow_mossy.png", 568, 432, 0.62, 0.90),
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
    _paint_brook(buf)
    img = Image.frombytes("RGBA", (W, H), bytes(buf))
    _draw_details(img)
    OVERLAY_OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OVERLAY_OUT)
    print(f"Saved {OVERLAY_OUT} ({img.size})")
    render_preview(img)


if __name__ == "__main__":
    main()
