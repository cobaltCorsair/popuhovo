#!/usr/bin/env python3
"""Generate 8 horizontally seamless 384x216 Stardew-style parallax layers from Popuhovo assets."""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ASSETS_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
PARALLAX_DIR = PROJECT_ROOT / "assets/original/parallax"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/parallax_layers_check.png"
)

W, H = 384, 216
OUTLINE = (42, 22, 14, 255)

BAYER_4X4 = (
    (0, 8, 2, 10),
    (12, 4, 14, 6),
    (3, 11, 1, 9),
    (15, 7, 13, 5),
)


def bayer_t(x: int, y: int) -> float:
    return (BAYER_4X4[y & 3][x & 3] + 0.5) / 16.0


def clamp_c(c: tuple[int, int, int], d: int = 0, a: int = 255) -> tuple[int, int, int, int]:
    return (
        max(0, min(255, c[0] + d)),
        max(0, min(255, c[1] + d)),
        max(0, min(255, c[2] + d)),
        a,
    )


def lerp_rgb(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        int(round(a[0] + (b[0] - a[0]) * t)),
        int(round(a[1] + (b[1] - a[1]) * t)),
        int(round(a[2] + (b[2] - a[2]) * t)),
    )


def dither_grad(a: tuple[int, int, int], b: tuple[int, int, int], t: float, x: int, y: int, levels: int = 8) -> tuple[int, int, int, int]:
    t = max(0.0, min(1.0, t))
    scaled = t * (levels - 1)
    idx = int(math.floor(scaled))
    frac = scaled - idx
    if frac > bayer_t(x, y) and idx + 1 < levels:
        idx += 1
    qt = idx / max(1.0, float(levels - 1))
    rgb = lerp_rgb(a, b, qt)
    return (rgb[0], rgb[1], rgb[2], 255)


def hash2(ix: int, iy: int, seed: int = 0) -> float:
    n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    n = n ^ (n >> 16)
    return (n & 0xFFFF) / 65535.0


def periodic_wave(x: int, terms: list[tuple[float, int, float]]) -> float:
    ang_base = 2.0 * math.pi * x / float(W)
    return sum(amp * math.sin(freq * ang_base + phase) for amp, freq, phase in terms)


def load_sprite(name: str) -> Image.Image:
    im = Image.open(ASSETS_DIR / name).convert("RGBA")
    bbox = im.getchannel(3).point(lambda a: 255 if a > 16 else 0).getbbox()
    return im.crop(bbox) if bbox else im


def scale_pixel(img: Image.Image, target_h: int | None = None, scale: float | None = None) -> Image.Image:
    if target_h is not None:
        s = target_h / max(1, img.height)
    elif scale is not None:
        s = scale
    else:
        return img.copy()
    nw = max(1, int(round(img.width * s)))
    nh = max(1, int(round(img.height * s)))
    res = img.resize((nw, nh), Image.Resampling.BOX)
    px = res.load()
    for y in range(nh):
        for x in range(nw):
            r, g, b, a = px[x, y]
            px[x, y] = (r, g, b, 255 if a >= 118 else 0)
    return res


def tint_atmospheric(img: Image.Image, haze_rgb: tuple[int, int, int], strength: float, darken: float = 1.0) -> Image.Image:
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            r = int(r * darken)
            g = int(g * darken)
            b = int(b * darken)
            nr, ng, nb = lerp_rgb((r, g, b), haze_rgb, strength)
            px[x, y] = (max(0, min(255, nr)), max(0, min(255, ng)), max(0, min(255, nb)), a)
    return out


def tile_stamp(canvas: Image.Image, sprite: Image.Image, cx: int, bottom_y: int) -> None:
    x0 = cx - sprite.width // 2
    y0 = bottom_y - sprite.height
    for ox in (-W, 0, W):
        tx = x0 + ox
        if tx + sprite.width <= 0 or tx >= W:
            continue
        canvas.alpha_composite(sprite, (tx, y0))


def tile_stamp_top(canvas: Image.Image, sprite: Image.Image, cx: int, top_y: int) -> None:
    x0 = cx - sprite.width // 2
    for ox in (-W, 0, W):
        tx = x0 + ox
        if tx + sprite.width <= 0 or tx >= W:
            continue
        canvas.alpha_composite(sprite, (tx, top_y))


def build_sky() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    px = im.load()
    stops = [
        (0.00, (92, 158, 218)),
        (0.38, (138, 198, 232)),
        (0.72, (202, 232, 224)),
        (1.00, (252, 236, 188)),
    ]
    sun_x, sun_y = 294, 52

    for y in range(H):
        t = y / float(H - 1)
        c_a, c_b, lt = stops[0][1], stops[-1][1], 0.0
        for i in range(len(stops) - 1):
            t0, col0 = stops[i]
            t1, col1 = stops[i + 1]
            if t0 <= t <= t1:
                c_a, c_b = col0, col1
                lt = (t - t0) / max(1e-5, t1 - t0)
                break
        for x in range(W):
            col = dither_grad(c_a, c_b, lt, x, y, levels=10)
            # Periodic sun radial distance
            dx = ((x - sun_x + W // 2) % W) - W // 2
            dy = y - sun_y
            dist = math.hypot(dx, dy)
            if dist <= 10.5:
                col = (255, 253, 236, 255)
            elif dist <= 15.5:
                col = (255, 248, 210, 255)
            elif dist <= 26.0:
                halo_t = 1.0 - (dist - 15.5) / 10.5
                if halo_t * 0.65 > bayer_t(x, y):
                    rgb = lerp_rgb(col[:3], (255, 244, 198), 0.55)
                    col = (rgb[0], rgb[1], rgb[2], 255)
            px[x, y] = col

    # Subtle sunlit sky sparkles near zenith
    for sx, sy in [(38, 14), (112, 22), (186, 11), (240, 26), (356, 18)]:
        px[sx % W, sy] = (255, 252, 234, 255)
    return im


def build_peaks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def build_range(peaks: list[tuple[int, int, int]], seed: int) -> list[tuple[int, int, int, int]]:
        """Return per-x (top_y, peak_cx, peak_y, slope_sign) seamlessly wrapped across W."""
        cols = []
        for x in range(W):
            best_y = 200.0
            best_cx = x
            best_py = 200
            best_sign = 1
            for pcx, py, half_w in peaks:
                for ox in (-W, 0, W):
                    dx = x - (pcx + ox)
                    adx = abs(dx)
                    if adx > half_w:
                        continue
                    t = adx / float(half_w)
                    # Concave alpine ridge profile with subtle periodic crags
                    y_val = py + (200 - py) * (t ** 1.18)
                    y_val += 2.6 * math.sin(2.0 * math.pi * x * 11 / float(W) + seed)
                    y_val += 1.4 * math.cos(2.0 * math.pi * x * 19 / float(W) + seed * 1.7)
                    if y_val < best_y:
                        best_y = y_val
                        best_cx = pcx + ox
                        best_py = py
                        best_sign = -1 if dx < 0 else 1
            cols.append((int(round(best_y)), best_cx, best_py, best_sign))
        return cols

    far_cols = build_range([(66, 62, 108), (192, 54, 118), (308, 66, 104)], seed=13)
    near_cols = build_range([(24, 92, 86), (128, 84, 96), (252, 88, 92), (356, 94, 88)], seed=41)

    for x in range(W):
        top1, cx1, py1, _ = far_cols[x]
        top2, cx2, py2, _ = near_cols[x]
        snow_jit1 = int(round(3.0 * math.sin(2.0 * math.pi * x * 9 / float(W))))
        snow_jit2 = int(round(2.5 * math.cos(2.0 * math.pi * x * 11 / float(W) + 0.8)))

        for y in range(max(0, min(top1, top2)), H):
            if y >= top2:
                # Diagonal ridge crease flowing down from peak center (sun from left!)
                ridge_x = cx2 + math.sin((y - py2) * 0.11 + cx2 * 0.05) * 7.0 + (y - py2) * 0.18
                lit = x <= ridge_x
                # Sub-gully rock strata
                strata = 0.08 * math.sin((x + y * 0.6) * 0.24)
                t = max(0.0, min(1.0, (y - top2) / max(1.0, float(H - top2)) + strata))
                rock_a = (146, 166, 204) if lit else (92, 110, 152)
                rock_b = (122, 148, 178) if lit else (84, 104, 138)
                c = dither_grad(rock_a, rock_b, t, x, y, levels=6)
                snow_reach = py2 + 22 + snow_jit2 - (0 if lit else 5)
                if y == top2:
                    c = (74, 88, 132, 255)
                elif y <= snow_reach:
                    c = (242, 248, 255, 255) if lit else (196, 208, 236, 255)
                elif y > 138:
                    c = dither_grad(c[:3], (182, 214, 224), (y - 138) / 34.0, x, y, levels=5)
                px[x, y] = c
            elif y >= top1:
                ridge_x = cx1 + math.sin((y - py1) * 0.09 + cx1 * 0.04) * 9.0 + (y - py1) * 0.14
                lit = x <= ridge_x
                t = max(0.0, min(1.0, (y - top1) / max(1.0, float(H - top1))))
                rock_a = (182, 198, 228) if lit else (134, 150, 190)
                rock_b = (196, 214, 234)
                c = dither_grad(rock_a, rock_b, t, x, y, levels=6)
                snow_reach = py1 + 26 + snow_jit1 - (0 if lit else 6)
                if y == top1:
                    c = (114, 130, 170, 255)
                elif y <= snow_reach:
                    c = (250, 253, 255, 255) if lit else (214, 226, 246, 255)
                px[x, y] = c
    return im


def build_clouds() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    clusters = [
        (36, 44, [(0, 0, 24, 9), (-16, 3, 14, 7), (17, 4, 15, 7), (6, -5, 13, 7)]),
        (114, 24, [(0, 0, 16, 6), (-11, 2, 10, 5), (12, 3, 11, 5)]),
        (192, 58, [(0, 0, 22, 8), (-15, 3, 13, 6), (16, 2, 14, 6), (-4, -4, 11, 5)]),
        (276, 36, [(0, 0, 26, 10), (-18, 4, 15, 8), (20, 4, 15, 7), (5, -6, 14, 7)]),
        (348, 68, [(0, 0, 17, 6), (-11, 2, 10, 5), (12, 2, 11, 5)]),
    ]

    # Signed-distance matte for multi-tone Stardew cumulus shading
    for y in range(6, 92):
        for x in range(W):
            best_d = 99.0
            norm_y = 0.0
            for bx, by, puffs in clusters:
                for ox in (-W, 0, W):
                    cx_base = bx + ox
                    if abs(x - cx_base) > 48:
                        continue
                    for px_o, py_o, rx, ry in puffs:
                        pcx = cx_base + px_o
                        pcy = by + py_o
                        d = math.hypot((x - pcx) / float(rx), (y - pcy) / float(ry))
                        if d < best_d:
                            best_d = d
                            norm_y = (y - by) / max(1.0, float(ry))
            if best_d > 1.08:
                continue
            if best_d > 0.94:
                # Wispy Bayer-dithered pixel edge
                if (1.08 - best_d) / 0.14 < bayer_t(x, y):
                    continue
            if norm_y < -0.25 and best_d < 0.72:
                px[x, y] = (255, 253, 246, 255)
            elif norm_y < 0.25:
                px[x, y] = (252, 244, 226, 255)
            elif norm_y < 0.62:
                px[x, y] = (232, 222, 228, 255)
            else:
                px[x, y] = (198, 198, 220, 255)
    return im


def build_hills() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def hill_back_y(x: int) -> int:
        return int(round(112.0 + periodic_wave(x, [(9.0, 1, 0.2), (6.0, 2, 1.4), (3.0, 4, 0.7)])))

    def hill_front_y(x: int) -> int:
        return int(round(126.0 + periodic_wave(x, [(8.0, 1, 2.3), (5.0, 2, 0.4), (2.5, 5, 1.9)])))

    # Far hill ridge
    for x in range(W):
        top = hill_back_y(x)
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (78, 128, 86, 255)
            elif y <= top + 2:
                px[x, y] = (146, 194, 128, 255)
            else:
                px[x, y] = dither_grad((122, 174, 114), (88, 140, 96), t, x, y, levels=5)

    # Miniature misty woodland pines & Popuhovo cottages perched along far hill crest
    pine = tint_atmospheric(scale_pixel(load_sprite("tree_pine_ancient.png"), target_h=30), (168, 204, 192), 0.36)
    blossom = tint_atmospheric(scale_pixel(load_sprite("tree_blossom_elder.png"), target_h=24), (176, 206, 196), 0.34)
    nests = [
        tint_atmospheric(scale_pixel(load_sprite("nest_royal_snezhik.png"), target_h=24), (172, 204, 194), 0.30),
        tint_atmospheric(scale_pixel(load_sprite("nest_pumpkin_autumn.png"), target_h=22), (172, 204, 194), 0.30),
        tint_atmospheric(scale_pixel(load_sprite("nest_mushroom_healer.png"), target_h=22), (172, 204, 194), 0.30),
    ]
    crest_items = [
        (26, pine), (64, nests[0]), (106, blossom), (148, pine),
        (194, nests[1]), (234, pine), (278, nests[2]), (322, blossom), (360, pine),
    ]
    for hx, spr in crest_items:
        tile_stamp(im, spr, hx, hill_back_y(hx) + 4)

    # Foreground rolling emerald meadow hill
    for x in range(W):
        top = hill_front_y(x)
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (54, 106, 52, 255)
            elif y <= top + 3:
                px[x, y] = (128, 190, 90, 255) if (x % 3 != 0) else (106, 168, 76, 255)
            else:
                col = dither_grad((96, 158, 74), (62, 114, 62), t, x, y, levels=5)
                if hash2(x, y, 17) > 0.965:
                    col = clamp_c(col[:3], 14)
                px[x, y] = col
    return im


def build_trees() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    # Lush dappled deep-forest understory backdrop y=144..216
    for x in range(W):
        top = int(round(145.0 + periodic_wave(x, [(5.0, 2, 0.5), (3.0, 5, 1.8), (2.0, 9, 0.3)])))
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (34, 68, 34, 255)
            elif y <= top + 3:
                px[x, y] = (64, 118, 52, 255) if (x + y) % 2 == 0 else (48, 94, 44, 255)
            else:
                col = dither_grad((52, 102, 46), (34, 68, 38), t, x, y, levels=5)
                if hash2(x, y, 55) > 0.94:
                    col = clamp_c(col[:3], -10)
                px[x, y] = col

    # Real Popuhovo Stardew trees cleanly scaled and tiled seamlessly across 384 px
    pine = tint_atmospheric(scale_pixel(load_sprite("tree_pine_ancient.png"), target_h=96), (118, 168, 152), 0.08)
    blossom = tint_atmospheric(scale_pixel(load_sprite("tree_blossom_elder.png"), target_h=82), (118, 168, 152), 0.06)
    birch = tint_atmospheric(scale_pixel(load_sprite("tree_birch_tall.png"), target_h=88), (118, 168, 152), 0.08)
    maple = tint_atmospheric(scale_pixel(load_sprite("tree_maple_amber.png"), target_h=84), (118, 168, 152), 0.06)
    willow = tint_atmospheric(scale_pixel(load_sprite("tree_willow_mossy.png"), target_h=88), (118, 168, 152), 0.07)
    rowan = tint_atmospheric(scale_pixel(load_sprite("tree_rowan_berries.png"), target_h=80), (118, 168, 152), 0.06)
    leaning = tint_atmospheric(scale_pixel(load_sprite("tree_gnarled_leaning.png"), target_h=78), (118, 168, 152), 0.08)

    lineup = [
        (18, pine, 174),
        (68, blossom, 173),
        (114, birch, 175),
        (164, willow, 174),
        (214, maple, 174),
        (264, pine, 175),
        (312, rowan, 174),
        (356, leaning, 175),
    ]
    for tx, spr, by in lineup:
        tile_stamp(im, spr, tx, by)

    # Real forest shrubs, ferns & wildflowers tucked along the treeline base
    shrub = scale_pixel(load_sprite("forest_shrub.png"), target_h=24)
    fern = scale_pixel(load_sprite("fern.png"), target_h=16)
    flowers = scale_pixel(load_sprite("wildflowers.png"), target_h=12)

    for bx in (42, 94, 140, 188, 240, 288, 336, 376):
        tile_stamp(im, shrub, bx, 175)
    for fx in (10, 56, 128, 202, 254, 304, 348):
        tile_stamp(im, fern, fx, 174)
    for wx in (30, 82, 154, 224, 276, 324, 368):
        tile_stamp(im, flowers, wx, 172)

    return im


def build_ground() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    # Load real Popuhovo glade_meadow_tiles.png (96x96 seamless meadow tile sheet)
    meadow_tile = Image.open(ASSETS_DIR / "glade_meadow_tiles.png").convert("RGBA")
    mpx = meadow_tile.load()
    mw, mh = meadow_tile.size  # 96x96 (384 = 4 * 96 -> exact horizontal wrap!)

    for x in range(W):
        top = int(round(166.0 + periodic_wave(x, [(2.0, 2, 0.3), (1.0, 6, 1.2)])))
        turf_bot = top + 12 + int(round(periodic_wave(x, [(1.5, 4, 0.9), (1.0, 9, 2.0)])))
        for y in range(top, H):
            if y == top:
                px[x, y] = (44, 84, 34, 255)
            elif y <= top + 2:
                # Sunlit scalloped meadow rim
                px[x, y] = (146, 206, 78, 255) if (x % 4 != 0) else (120, 180, 64, 255)
            elif y < turf_bot - 1:
                mr, mg, mb, _ma = mpx[x % mw, (y - 160) % mh]
                px[x, y] = (mr, mg, mb, 255)
            elif y == turf_bot - 1:
                px[x, y] = (54, 98, 36, 255)
            elif y == turf_bot:
                # Overhanging dark shadow under turf lip
                px[x, y] = (62, 38, 20, 255)
            elif y == turf_bot + 1:
                px[x, y] = (86, 54, 30, 255)
            else:
                depth = (y - turf_bot) / max(1.0, float(H - turf_bot))
                col = dither_grad((142, 94, 52), (82, 48, 28), depth, x, y, levels=7)
                n = hash2(x, y, 203)
                if n > 0.978:
                    col = (166, 134, 98, 255)  # Tiny ochre pebble fleck
                elif n < 0.022:
                    col = (68, 40, 22, 255)    # Dark earth grain
                px[x, y] = col

    # Embedded mossy rocks in dirt cross-section + real flowers & ferns along turf top
    rock = scale_pixel(load_sprite("mossy_rock_small.png"), target_h=12)
    fern = scale_pixel(load_sprite("fern.png"), target_h=14)
    flowers = scale_pixel(load_sprite("wildflowers.png"), target_h=12)
    rng = random.Random(88)

    for rx in (44, 124, 212, 298, 356):
        ry = 196 + rng.randint(-6, 10)
        tile_stamp(im, rock, rx, ry)

    d = ImageDraw.Draw(im)
    for gx in range(10, W, 24):
        gy = int(round(166.0 + periodic_wave(gx, [(2.0, 2, 0.3)])))
        idx = gx // 24
        if idx % 3 == 0:
            tile_stamp(im, flowers, gx + 4, gy + 3)
        elif idx % 3 == 1:
            tile_stamp(im, fern, gx + 4, gy + 4)
        else:
            # Tiny fairytale woodland red/cream mushroom
            for ox in (-W, 0, W):
                d.rectangle((gx + ox, gy - 2, gx + ox + 1, gy + 1), fill=(238, 226, 202, 255))
                d.ellipse((gx + ox - 2, gy - 5, gx + ox + 3, gy - 1), fill=(214, 72, 68, 255), outline=OUTLINE)
                d.point((gx + ox, gy - 4), fill=(255, 248, 232, 255))
    return im


def build_hanging_canopy() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    # Crop dense lush crown slices from Popuhovo trees & invert them cleanly so foliage hangs from y=0
    willow = load_sprite("tree_willow_mossy.png")
    blossom = load_sprite("tree_blossom_elder.png")
    giant = load_sprite("giant_tree.png")

    def crown_bough(src: Image.Image, target_h: int, tint: tuple[int, int, int], flip_x: bool = False) -> Image.Image:
        # Take upper 52% (leafy crown only, zero trunk), flip upside down so organic crown silhouette hangs downward!
        crop = src.crop((0, 0, src.width, int(src.height * 0.50)))
        if flip_x:
            crop = crop.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        crop = crop.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        # Keep bottom portion that touches y=0 when stamped at top_y
        sc = scale_pixel(crop, target_h=target_h)
        return tint_atmospheric(sc, tint, 0.24, darken=0.86)

    boughs = [
        crown_bough(willow, 36, (22, 54, 28), False),
        crown_bough(giant, 42, (24, 58, 30), True),
        crown_bough(blossom, 34, (34, 58, 36), False),
        crown_bough(giant, 38, (20, 52, 26), False),
        crown_bough(willow, 44, (22, 54, 28), True),
    ]

    placements = [
        (24, boughs[0], -2),
        (76, boughs[1], -4),
        (134, boughs[2], -2),
        (190, boughs[4], -4),
        (252, boughs[3], -3),
        (308, boughs[0], -2),
        (356, boughs[2], -3),
    ]
    for cx, spr, ty in placements:
        tile_stamp_top(im, spr, cx, ty)

    # Clear anything below y=52 and add lacy hanging vine wisps
    px = im.load()
    for y in range(H):
        if y >= 50:
            for x in range(W):
                px[x, y] = (0, 0, 0, 0)
    d = ImageDraw.Draw(im)
    for vx, vlen, fl in [(52, 42, True), (112, 34, False), (168, 46, True), (236, 36, False), (294, 44, True), (344, 34, False)]:
        d.line((vx, 12, vx + 1, vlen), fill=(42, 86, 36, 255), width=1)
        for ly in range(20, vlen - 3, 7):
            d.rectangle((vx - 1, ly, vx + 2, ly + 2), fill=(86, 152, 62, 255))
        if fl:
            d.rectangle((vx - 1, vlen - 4, vx + 1, vlen - 2), fill=(252, 224, 154, 255))
    return im


def build_trunks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    # Extract real richly textured bark swatch from giant_tree.png
    giant = load_sprite("giant_tree.png")
    bark_swatch = giant.crop((78, 156, 112, 198))  # 34x42 solid rich bark column
    bs_px = bark_swatch.load()
    bw, bh = bark_swatch.size

    # Single hero gnarled foreground tree trunk at x=192 spanning top to bottom (y=0..216)
    tx = 192.0
    for y in range(H):
        flare = 0.0
        if y < 34:
            flare = ((34 - y) / 34.0) ** 1.6 * 7.5
        elif y > H - 36:
            flare = ((y - (H - 36)) / 36.0) ** 1.6 * 9.0
        sway = 3.2 * math.sin(2.0 * math.pi * y / float(H)) + 1.4 * math.cos(4.0 * math.pi * y / float(H))
        half_w = 10.5 + flare
        cx = tx + sway
        x0 = int(round(cx - half_w))
        x1 = int(round(cx + half_w))
        span = max(1, x1 - x0)

        for x in range(x0, x1 + 1):
            rel = (x - x0) / float(span)
            if x == x0 or x == x1:
                px[x, y] = OUTLINE
                continue
            sx = int(round(rel * (bw - 1)))
            sy = (y * 2) % bh
            br, bg, bb, ba = bs_px[sx, sy]
            if ba < 128:
                br, bg, bb = 98, 62, 34
            # Foreground depth lighting: warm amber rim on left, deep umber shadow on right
            if rel < 0.16:
                br, bg, bb = lerp_rgb((br, bg, bb), (156, 108, 64), 0.35)
            elif rel > 0.72:
                br = int(br * 0.62)
                bg = int(bg * 0.62)
                bb = int(bb * 0.62)
            else:
                br = int(br * 0.84)
                bg = int(bg * 0.84)
                bb = int(bb * 0.84)
            px[x, y] = (br, bg, bb, 255)

    # Moss & tiny climbing ivy details clipped to the foreground trunk silhouette
    d = ImageDraw.Draw(im)
    for my in range(22, H - 18, 22):
        sway = 3.2 * math.sin(2.0 * math.pi * my / float(H)) + 1.4 * math.cos(4.0 * math.pi * my / float(H))
        mx = int(round(tx + sway)) - 4 + ((my // 22) % 3) * 3
        d.ellipse((mx - 4, my - 2, mx + 4, my + 2), fill=(62, 114, 44, 255), outline=(36, 66, 26, 255))
        d.point((mx - 1, my - 1), fill=(112, 172, 68, 255))
    return im


def main() -> None:
    PARALLAX_DIR.mkdir(parents=True, exist_ok=True)
    layers = [
        ("layer_0_sky.png", build_sky()),
        ("layer_1_peaks.png", build_peaks()),
        ("layer_2_clouds.png", build_clouds()),
        ("layer_3_hills.png", build_hills()),
        ("layer_4_trees.png", build_trees()),
        ("layer_5_ground.png", build_ground()),
        ("layer_6_canopy.png", build_hanging_canopy()),
        ("layer_7_trunks.png", build_trunks()),
    ]
    comp = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    sheet = Image.new("RGBA", (W * 2 + 12, H * 5 + 24), (24, 18, 16, 255))
    for i, (fname, img) in enumerate(layers):
        p = PARALLAX_DIR / fname
        img.save(p)
        print(f"Saved {p} ({img.size})")
        comp.alpha_composite(img, (0, 0))
        col = i % 2
        row = i // 2
        sheet.alpha_composite(img, (4 + col * (W + 4), 4 + row * (H + 4)))

    # Bottom row: full composite + 2-tile seamless horizontal check (64px across seam!)
    sheet.alpha_composite(comp, (4, 4 + 4 * (H + 4)))
    seam_strip = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    seam_strip.alpha_composite(comp.crop((W // 2, 0, W, H)), (0, 0))
    seam_strip.alpha_composite(comp.crop((0, 0, W // 2, H)), (W // 2, 0))
    sheet.alpha_composite(seam_strip, (4 + W + 4, 4 + 4 * (H + 4)))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(CHECK_OUT)
    print(f"Saved preview {CHECK_OUT}")


if __name__ == "__main__":
    main()
