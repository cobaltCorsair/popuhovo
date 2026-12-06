#!/usr/bin/env python3
"""Generate lush 16-bit Crystal Shore lakeside ground/water/pier overlay + scene preview."""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ASSETS_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
VILLAGE_DIR = ASSETS_DIR / "village"
OVERLAY_OUT = ASSETS_DIR / "crystal_shore_overlay.png"
PREVIEW_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/crystal_shore_preview.png"
)

W, H = 640, 440
SHORE_X = 424.0
OUTLINE = (42, 22, 14, 255)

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


def shore_x_at(y: float) -> float:
    # Organic bend aligning cleanly with pier entrance around y=234 (x≈422) and colliders at x≈430
    return (
        SHORE_X
        + 10.0 * math.sin(y * 0.019 + 0.55)
        + 6.0 * math.cos(y * 0.043 - 0.8)
        - 8.0 * _smooth(200.0, 260.0, abs(y - 234.0)) * 0.0
    )


def _catmull_rom(pts: list[tuple[float, float]], steps: int = 24) -> list[tuple[float, float]]:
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
            sx = shore_x_at(float(y))
            if x > sx + 4:
                continue
            wx = _vnoise(x, y, 42.0, 101) * 26.0
            wy = _vnoise(x, y, 42.0, 202) * 24.0
            n_patch = _fbm(x, y, 311)
            n_fine = _hash2(x, y, 919)

            w_north = 1.0 - _smooth(58.0, 118.0, y + wy * 0.6)
            w_south = _smooth(348.0, 412.0, y + wy * 0.6)
            w_west = 1.0 - _smooth(40.0, 95.0, x + wx * 0.5)
            d_clear = math.hypot((x - 246.0) / 138.0, (y - 224.0) / 108.0) + n_patch * 0.14
            w_clear = 1.0 - _smooth(0.55, 1.05, d_clear)

            col = None
            shade_w = max(w_north, w_south, w_west)
            if shade_w > 0.25:
                if n_fine > 0.985 and w_north > 0.45:
                    col = (132, 104, 62, int(170 * w_north))  # Fallen pine needles
                elif n_patch < -0.15:
                    col = (44, 88, 46, int(130 * shade_w))   # Deep canopy moss shadow
                else:
                    col = (58, 108, 52, int(85 * shade_w))
            elif w_clear > 0.25:
                if n_fine > 0.993:
                    col = (248, 228, 146, int(225 * w_clear)) if (x + y) % 2 == 0 else (238, 168, 198, int(220 * w_clear))
                elif n_patch > 0.18:
                    col = (132, 196, 74, int(92 * w_clear))
            elif n_fine > 0.995:
                col = (240, 232, 180, 180)
            if col is not None:
                _blend_px(buf, x, y, col)

    # 1. Carved mossy stone & glowing crystal-shard plaza around Singing Crystals (318, 134)
    for y in range(106, 168):
        for x in range(274, 362):
            d = math.hypot((x - 318.0) / 36.0, (y - 138.0) / 21.0) + _fbm(x, y, 740) * 0.14
            if 0.84 < d <= 1.04:
                _blend_px(buf, x, y, (82, 128, 66, 200))
            elif d <= 0.84:
                g = _hash2(x, y, 741)
                if g > 0.968:
                    _blend_px(buf, x, y, (118, 238, 248, 240))  # Crystal glint chips
                elif g > 0.955:
                    _blend_px(buf, x, y, (188, 152, 238, 230))  # Amethyst fleck
                elif g > 0.40:
                    _blend_px(buf, x, y, (148, 156, 150, 175))

    # 2. Hearth dirt apron under lakeside campfire (316, 304)
    for y in range(276, 336):
        for x in range(278, 354):
            d = math.hypot((x - 314.0) / 30.0, (y - 304.0) / 20.0) + _fbm(x, y, 811) * 0.14
            if d < 1.0:
                col = (176, 140, 88, 205) if _hash2(x, y, 812) > 0.45 else (154, 118, 72, 195)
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
                    px = ax + abx * t
                    py = ay + aby * t
                    dist = math.hypot(x - px, y - py)
                    n = _fbm(x, y, seed) * 0.20 + _vnoise(x, y, 7.0, seed + 5) * 0.08
                    u = (dist / half_w) + n
                    if u < 1.32:
                        u_field[row + x] = _smin(u_field[row + x], u, 0.24)

    # Organic branching footpath network
    paint_ribbon([(74.0, 240.0), (146.0, 236.0), (226.0, 236.0), (316.0, 234.0), (394.0, 234.0)], 11.5, 401)
    paint_ribbon([(166.0, 232.0), (196.0, 178.0), (218.0, 146.0), (274.0, 144.0), (316.0, 142.0)], 9.5, 419)
    paint_ribbon([(226.0, 244.0), (256.0, 290.0), (308.0, 304.0)], 9.0, 437)
    paint_ribbon([(252.0, 286.0), (232.0, 332.0), (176.0, 336.0)], 8.0, 455)

    for y in range(H):
        sx = shore_x_at(float(y))
        row = y * W
        for x in range(W):
            if x > sx - 10:
                continue
            u = u_field[row + x]
            if u > 1.15:
                continue
            g = _fbm(x, y, 503)
            fine = _hash2(x, y, 577)
            if u > 0.94:
                # Lush mossy dark-olive grass rim framing path
                if fine > 0.30:
                    _blend_px(buf, x, y, (68, 122, 48, 195))
            elif u > 0.78:
                _blend_px(buf, x, y, (148, 114, 72, 225) if g < 0.0 else (166, 130, 82, 220))
            else:
                # Warm golden-ochre footpath with scattered pebbles
                if fine > 0.968:
                    _blend_px(buf, x, y, (148, 146, 138, 245))
                elif fine > 0.952:
                    _blend_px(buf, x, y, (108, 76, 46, 220))
                else:
                    c = _lerp_rgb((198, 160, 104), (176, 138, 86), max(0.0, min(1.0, (u / 0.78) * 0.7 + g * 0.25)))
                    _blend_px(buf, x, y, (c[0], c[1], c[2], 235))


def _paint_shore_and_lake(buf: list[int]) -> None:
    # Subtle submerged crystal glow sources in lake
    submerged = [
        (468.0, 122.0, 18.0, (112, 242, 246)),
        (548.0, 264.0, 22.0, (132, 232, 250)),
        (482.0, 344.0, 16.0, (148, 206, 252)),
    ]

    for y in range(H):
        base_sx = shore_x_at(float(y))
        for x in range(max(0, int(base_sx - 46)), W):
            n_edge = _fbm(x, y, 601) * 4.5 + _vnoise(x, y, 9.0, 619) * 2.2
            dist = (x - base_sx) + n_edge  # <0: land, >=0: water

            # Near-pier transition cleanly blends shore to pier deck
            if 216 <= y <= 252 and 386 <= x <= 426 and dist < 2.0:
                if dist > -12.0:
                    _blend_px(buf, x, y, (206, 180, 122, 235))
                continue

            if dist < -26.0:
                continue
            elif dist < -13.0:
                # Grassy lip transitioning to soft beach sand
                fade = 1.0 - (-13.0 - dist) / 13.0
                if fade > _bayer(x, y):
                    col = (224, 200, 138, 215) if _hash2(x, y, 640) > 0.4 else (206, 180, 120, 200)
                    _blend_px(buf, x, y, col)
            elif dist < -3.5:
                # Dry sunlit golden beach sand + river pebbles
                g = _hash2(x, y, 641)
                if g > 0.962:
                    _blend_px(buf, x, y, (144, 142, 136, 255))
                elif g > 0.946:
                    _blend_px(buf, x, y, (244, 234, 210, 255))  # Tiny shell speck
                elif g > 0.55:
                    _blend_px(buf, x, y, (232, 210, 148, 245))
                else:
                    _blend_px(buf, x, y, (214, 188, 128, 245))
            elif dist < 0.0:
                # Damp warm shoreline sand edge
                _blend_px(buf, x, y, (176, 144, 92, 250) if dist > -2.0 else (196, 166, 108, 250))
            elif dist < 1.8:
                # Crisp dark shoreline water border
                _blend_px(buf, x, y, (38, 92, 114, 255))
            elif dist < 5.0:
                # Pale aqua frothy seafoam ribbon
                foam = (224, 252, 255, 255) if _bayer(x, y) < 0.7 else (178, 240, 248, 255)
                _blend_px(buf, x, y, foam)
            else:
                # Layered Bayer-dithered turquoise -> cerulean -> sapphire crystal lake
                water_d = dist - 5.0
                if water_d < 22.0:
                    t = water_d / 22.0
                    rgb = _lerp_rgb((82, 198, 214), (56, 158, 194), math.floor(t * 4.0 + (1.0 if (t * 4.0 % 1.0) > _bayer(x, y) else 0.0)) / 4.0)
                    # Subtle underwater stones in clear shallows
                    if water_d < 12.0 and _hash2(x // 2, y // 2, 701) > 0.93:
                        rgb = _lerp_rgb(rgb, (132, 154, 148), 0.45)
                elif water_d < 78.0:
                    t = (water_d - 22.0) / 56.0
                    q = math.floor(t * 5.0 + (1.0 if (t * 5.0 % 1.0) > _bayer(x, y) else 0.0)) / 5.0
                    rgb = _lerp_rgb((56, 158, 194), (36, 114, 162), q)
                else:
                    t = min(1.0, (water_d - 78.0) / 96.0)
                    q = math.floor(t * 4.0 + (1.0 if (t * 4.0 % 1.0) > _bayer(x, y) else 0.0)) / 4.0
                    rgb = _lerp_rgb((36, 114, 162), (28, 90, 138), q)

                # Submerged crystal glow veins visible beneath water surface
                for scx, scy, srad, scol in submerged:
                    sd = math.hypot(x - scx, (y - scy) * 1.2)
                    if sd < srad:
                        glow = (1.0 - sd / srad) ** 1.5
                        if abs(x - scx) < 4 and abs(y - scy) < 7:
                            glow = max(glow, 0.72)
                        rgb = _lerp_rgb(rgb, scol, glow * 0.52)

                # Subtle pixel wave glint lines
                if y % 11 == 0 and ((x + y * 5) % 29 < 5) and _hash2(x // 6, y, 733) > 0.65:
                    rgb = _lerp_rgb(rgb, (186, 242, 252), 0.42)

                _blend_px(buf, x, y, (rgb[0], rgb[1], rgb[2], 255))


def _draw_pixel_details(img: Image.Image) -> None:
    d = ImageDraw.Draw(img)

    # 1. Shoreline green cattail reeds tucked along curved shore edges
    reed_spots = [
        (int(shore_x_at(72)) - 2, 72),
        (int(shore_x_at(92)) + 2, 92),
        (int(shore_x_at(166)) + 1, 166),
        (int(shore_x_at(292)) + 1, 292),
        (int(shore_x_at(388)) - 1, 388),
    ]
    for rx, ry in reed_spots:
        for dx, h_stalk, has_head in [(-4, 14, True), (0, 17, True), (4, 12, False)]:
            sx = rx + dx
            d.line((sx, ry + 2, sx + (1 if dx > 0 else -1), ry - h_stalk), fill=(52, 108, 46, 255), width=2)
            d.line((sx, ry + 1, sx, ry - h_stalk + 2), fill=(94, 162, 66, 255), width=1)
            if has_head:
                d.rectangle((sx - 1, ry - h_stalk + 1, sx + 1, ry - h_stalk + 5), fill=(116, 70, 38, 255))
                d.point((sx, ry - h_stalk + 2), fill=(156, 102, 58, 255))

    # 2. Pixel lily pads & pink/cream water-lilies in the quiet coves
    lily_specs = [
        (488, 118, 9, True),
        (514, 142, 8, False),
        (536, 128, 7, True),
        (494, 314, 9, True),
        (526, 342, 8, False),
        (554, 322, 8, True),
        (480, 376, 7, False),
    ]
    for lx, ly, r, has_flower in lily_specs:
        # Cool dark-teal shadow beneath pad
        d.ellipse((lx - r, ly - int(r * 0.62) + 2, lx + r, ly + int(r * 0.62) + 2), fill=(26, 76, 108, 190))
        d.ellipse((lx - r, ly - int(r * 0.62), lx + r, ly + int(r * 0.62)), fill=(58, 134, 62, 255), outline=(34, 78, 38, 255))
        d.ellipse((lx - r + 2, ly - int(r * 0.62) + 1, lx + r - 3, ly + int(r * 0.62) - 2), fill=(92, 174, 78, 255))
        # Characteristic V-notch
        d.polygon([(lx, ly), (lx + r, ly - 2), (lx + r, ly + 2)], fill=(44, 138, 178, 255))
        if has_flower:
            d.rectangle((lx - 3, ly - 3, lx + 2, ly + 1), fill=(246, 172, 198, 255))
            d.rectangle((lx - 2, ly - 2, lx + 1, ly), fill=(255, 242, 210, 255))
            d.point((lx - 1, ly - 1), fill=(252, 214, 92, 255))

    # 3. Weathered oak wooden pier with pilings, planks, nails & water shadow (x=390..498, y=216..252)
    px0, py0, px1, py1 = 390, 216, 498, 252
    # Shadow cast below pier onto crystal water
    d.rectangle((422, py1, px1 + 2, py1 + 7), fill=(22, 66, 98, 165))
    d.line((422, py1 + 8, px1 + 3, py1 + 8), fill=(174, 238, 248, 170))

    # Support pilings below pier front edge
    for post_x in (416, 456, 492):
        d.rectangle((post_x - 3, py1 - 1, post_x + 3, py1 + 9), fill=(96, 62, 34, 255), outline=OUTLINE)
        d.rectangle((post_x - 2, py1, post_x, py1 + 8), fill=(124, 82, 46, 255))
        # Foam ring around submerged piling
        d.line((post_x - 4, py1 + 9, post_x + 4, py1 + 9), fill=(208, 248, 254, 230))

    # Main wooden deck body with outer outline
    d.rectangle((px0, py0, px1, py1), fill=(134, 88, 46, 255), outline=OUTLINE)
    # Individual planks
    plank_w = 8
    for idx, x in enumerate(range(px0 + 2, px1 - 2, plank_w)):
        x_end = min(px1 - 2, x + plank_w - 2)
        c_main = (168, 114, 62, 255) if (idx % 2 == 0) else (154, 102, 54, 255)
        c_hi = (192, 138, 82, 255) if (idx % 2 == 0) else (178, 124, 72, 255)
        d.rectangle((x, py0 + 2, x_end, py1 - 2), fill=c_main)
        d.line((x, py0 + 3, x_end, py0 + 3), fill=c_hi)
        # Subtle vertical plank woodgrain & nail heads
        d.line((x_end + 1, py0 + 2, x_end + 1, py1 - 2), fill=(68, 40, 20, 255))
        d.point((x + 2, py0 + 5), fill=(72, 46, 28, 255))
        d.point((x + 2, py1 - 5), fill=(72, 46, 28, 255))

    # Beveled top/bottom oak stringer rails
    d.rectangle((px0 + 1, py0 + 1, px1 - 1, py0 + 3), fill=(184, 130, 74, 255))
    d.rectangle((px0 + 1, py1 - 3, px1 - 1, py1 - 1), fill=(104, 66, 34, 255))

    # Corner mooring posts sitting on deck
    for post_x in (406, 456, 492):
        for post_y in (py0 - 1, py1 - 4):
            d.rectangle((post_x - 3, post_y - 4, post_x + 3, post_y + 3), fill=(122, 78, 42, 255), outline=OUTLINE)
            d.rectangle((post_x - 2, post_y - 3, post_x + 1, post_y), fill=(166, 114, 64, 255))

    # Coiled mooring rope on upper-right pier corner
    d.ellipse((476, 222, 486, 230), fill=(198, 172, 114, 255), outline=OUTLINE)
    d.ellipse((479, 224, 483, 228), fill=(142, 114, 68, 255))

    # 4. Tiny mossy crystal boulders / islets jutting out of the eastern crystal lake
    for ix, iy in [(566, 98), (586, 378)]:
        # Water foam halo & ripple around islet
        d.ellipse((ix - 17, iy - 5, ix + 17, iy + 11), fill=(26, 76, 108, 175))
        d.ellipse((ix - 15, iy - 3, ix + 15, iy + 9), fill=(168, 238, 248, 215))
        d.ellipse((ix - 12, iy - 6, ix + 12, iy + 6), fill=(118, 126, 124, 255), outline=OUTLINE)
        d.ellipse((ix - 9, iy - 7, ix + 9, iy + 2), fill=(86, 148, 62, 255))
        # Twin glowing faceted aqua crystal spires perched on islet
        d.polygon([(ix - 3, iy - 2), (ix - 7, iy - 16), (ix - 1, iy - 19), (ix + 2, iy - 2)], fill=(96, 226, 240, 255), outline=OUTLINE)
        d.line((ix - 3, iy - 16, ix - 3, iy - 5), fill=(228, 254, 255, 255))
        d.polygon([(ix + 2, iy - 1), (ix + 5, iy - 13), (ix + 9, iy - 1), (ix + 5, iy + 2)], fill=(168, 138, 228, 255), outline=OUTLINE)


def render_preview(overlay: Image.Image) -> None:
    meadow = Image.open(ASSETS_DIR / "glade_meadow_tiles.png").convert("RGBA")
    mw, mh = meadow.size
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for ty in range(0, H, mh):
        for tx in range(0, W, mw):
            canvas.alpha_composite(meadow, (tx, ty))
    canvas.alpha_composite(overlay, (0, 0))

    def stamp(rel_path: str, x: float, y: float, scale: float = 1.0, ay: float = 0.90) -> tuple[float, Image.Image, int, int]:
        im = Image.open(ASSETS_DIR / rel_path).convert("RGBA")
        if abs(scale - 1.0) > 0.01:
            nw = max(1, int(round(im.width * scale)))
            nh = max(1, int(round(im.height * scale)))
            im = im.resize((nw, nh), Image.Resampling.BOX)
            px = im.load()
            for py in range(nh):
                for pxx in range(nw):
                    r, g, b, a = px[pxx, py]
                    px[pxx, py] = (r, g, b, 255 if a >= 120 else 0)
        return (y, im, int(round(x - im.width * 0.5)), int(round(y - im.height * ay)))

    items = [
        stamp("village/landmark_crystal_arch.png", 72, 238, 1.0, 0.90),
        stamp("village/street_signpost.png", 110, 260, 1.0, 0.88),
        stamp("village/lantern_post.png", 106, 212, 1.0, 0.90),
        stamp("village/lantern_post.png", 384, 208, 1.0, 0.90),
        stamp("village/prop_singing_crystals.png", 318, 134, 1.0, 0.85),
        stamp("village/village_wash_tub.png", 214, 138, 1.0, 0.85),
        stamp("village/village_campfire.png", 316, 304, 1.0, 0.85),
        stamp("village/barter_stump_pie.png", 282, 308, 1.0, 0.85),
        stamp("village/wicker_fence.png", 136, 108, 1.0, 0.85),
        stamp("village/wicker_fence.png", 174, 108, 1.0, 0.85),
        stamp("mossy_boulder.png", 286, 136, 1.0, 0.85),
        stamp("mossy_rock_small.png", 354, 144, 1.0, 0.85),
        stamp("mossy_boulder.png", 394, 168, 1.0, 0.85),
        stamp("mossy_rock_small.png", 396, 286, 1.0, 0.85),
        stamp("mossy_boulder.png", 388, 356, 1.0, 0.85),
        stamp("mossy_rock_small.png", 62, 168, 1.0, 0.85),
        stamp("forest_shrub.png", 126, 294, 1.0, 0.85),
        stamp("forest_shrub.png", 268, 114, 1.0, 0.85),
        stamp("fern.png", 134, 216, 1.0, 0.85),
        stamp("fern.png", 358, 256, 1.0, 0.85),
        stamp("wildflowers.png", 174, 272, 1.0, 0.85),
        stamp("wildflowers.png", 256, 198, 1.0, 0.85),
        stamp("stepping_stones.png", 162, 224, 0.85, 0.50),
        stamp("stepping_stones.png", 362, 232, 0.85, 0.50),
        # Scaled perimeter Stardew trees positioned cleanly clear of arch, shrine & pier
        stamp("tree_blossom_elder.png", 86, 76, 0.62, 0.90),
        stamp("tree_pine_ancient.png", 184, 68, 0.58, 0.90),
        stamp("tree_birch_tall.png", 284, 72, 0.60, 0.90),
        stamp("tree_willow_mossy.png", 392, 82, 0.64, 0.90),
        stamp("tree_maple_amber.png", 28, 162, 0.58, 0.90),
        stamp("tree_rowan_berries.png", 28, 344, 0.60, 0.90),
        stamp("tree_pine_ancient.png", 116, 434, 0.58, 0.90),
        stamp("tree_blossom_elder.png", 256, 436, 0.58, 0.90),
        stamp("tree_willow_mossy.png", 384, 432, 0.64, 0.90),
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
    _paint_shore_and_lake(buf)
    img = Image.frombytes("RGBA", (W, H), bytes(buf))
    _draw_pixel_details(img)
    OVERLAY_OUT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OVERLAY_OUT)
    print(f"Saved {OVERLAY_OUT} ({img.size})")
    render_preview(img)


if __name__ == "__main__":
    main()
