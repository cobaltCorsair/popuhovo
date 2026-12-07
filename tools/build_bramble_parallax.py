#!/usr/bin/env python3
"""Generate 8 horizontally seamless 384x216 twilight-bramble parallax layers from Popuhovo assets."""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ASSETS_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
OUT_DIR = PROJECT_ROOT / "assets/original/parallax_bramble"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/bramble_parallax_check.png"
)

W, H = 384, 216
OUTLINE = (34, 18, 16, 255)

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


def scale_pixel(img: Image.Image, target_h: int) -> Image.Image:
    s = target_h / max(1, img.height)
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
        (0.00, (66, 56, 108)),
        (0.36, (116, 86, 134)),
        (0.70, (198, 136, 128)),
        (1.00, (244, 198, 136)),
    ]
    orb_x, orb_y = 282, 48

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
            dx = ((x - orb_x + W // 2) % W) - W // 2
            dy = y - orb_y
            dist = math.hypot(dx, dy)
            # Glowing dusk moon crescent + halo
            cut_dist = math.hypot(dx - 5.0, dy + 2.5)
            if dist <= 12.0 and cut_dist > 9.5:
                col = (255, 244, 212, 255)
            elif dist <= 15.0:
                col = lerp_rgb(col[:3], (244, 212, 178), 0.35) + (255,)
            elif dist <= 26.0:
                halo_t = 1.0 - (dist - 15.0) / 11.0
                if halo_t * 0.58 > bayer_t(x, y):
                    col = lerp_rgb(col[:3], (222, 168, 162), 0.45) + (255,)
            px[x, y] = col

    # Subtle twilight evening stars near upper sky
    for sx, sy, bright in [(28, 12, True), (76, 26, False), (138, 15, True), (194, 22, False), (236, 10, True), (344, 19, False), (368, 32, True)]:
        px[sx % W, sy] = (255, 246, 216, 255) if bright else (228, 208, 240, 255)
    return im


def build_peaks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def build_range(peaks: list[tuple[int, int, int]], seed: int) -> list[tuple[int, int, int]]:
        cols = []
        for x in range(W):
            best_y = 200.0
            best_cx = x
            best_py = 200
            for pcx, py, half_w in peaks:
                for ox in (-W, 0, W):
                    dx = abs(x - (pcx + ox))
                    if dx > half_w:
                        continue
                    t = dx / float(half_w)
                    y_val = py + (200 - py) * (t ** 1.15)
                    y_val += 2.4 * math.sin(2.0 * math.pi * x * 11 / float(W) + seed)
                    y_val += 1.4 * math.cos(2.0 * math.pi * x * 19 / float(W) + seed * 1.6)
                    if y_val < best_y:
                        best_y = y_val
                        best_cx = pcx + ox
                        best_py = py
            cols.append((int(round(best_y)), best_cx, best_py))
        return cols

    far_cols = build_range([(58, 66, 110), (186, 56, 120), (312, 68, 106)], seed=21)
    near_cols = build_range([(22, 94, 88), (132, 86, 94), (254, 90, 92), (354, 96, 86)], seed=53)

    for x in range(W):
        top1, cx1, py1 = far_cols[x]
        top2, cx2, py2 = near_cols[x]
        for y in range(max(0, min(top1, top2)), H):
            if y >= top2:
                ridge_x = cx2 + math.sin((y - py2) * 0.11 + cx2 * 0.05) * 7.0 + (y - py2) * 0.16
                lit = x <= ridge_x
                strata = 0.07 * math.sin((x + y * 0.6) * 0.23)
                t = max(0.0, min(1.0, (y - top2) / max(1.0, float(H - top2)) + strata))
                rock_a = (128, 104, 146) if lit else (76, 62, 104)
                rock_b = (104, 88, 124) if lit else (64, 54, 90)
                c = dither_grad(rock_a, rock_b, t, x, y, levels=6)
                if y == top2:
                    c = (62, 48, 86, 255)
                elif y <= py2 + 12:
                    c = (198, 174, 206, 255) if lit else (128, 112, 152, 255)
                elif y > 136:
                    c = dither_grad(c[:3], (164, 124, 144), (y - 136) / 36.0, x, y, levels=5)
                px[x, y] = c
            elif y >= top1:
                ridge_x = cx1 + math.sin((y - py1) * 0.09 + cx1 * 0.04) * 8.0 + (y - py1) * 0.14
                lit = x <= ridge_x
                t = max(0.0, min(1.0, (y - top1) / max(1.0, float(H - top1))))
                rock_a = (158, 124, 156) if lit else (106, 86, 128)
                rock_b = (176, 138, 156)
                c = dither_grad(rock_a, rock_b, t, x, y, levels=6)
                if y == top1:
                    c = (94, 74, 116, 255)
                elif y <= py1 + 14:
                    c = (224, 198, 210, 255) if lit else (154, 132, 166, 255)
                px[x, y] = c
    return im


def build_clouds() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    clusters = [
        (42, 42, [(0, 0, 22, 8), (-15, 3, 13, 6), (16, 4, 14, 6), (5, -5, 12, 6)]),
        (124, 24, [(0, 0, 17, 6), (-11, 2, 10, 5), (12, 2, 10, 5)]),
        (206, 56, [(0, 0, 22, 8), (-15, 3, 13, 6), (15, 2, 13, 6)]),
        (292, 34, [(0, 0, 25, 9), (-17, 4, 14, 7), (18, 4, 14, 7), (4, -5, 12, 6)]),
        (356, 66, [(0, 0, 16, 6), (-10, 2, 9, 5), (11, 2, 10, 5)]),
    ]
    for y in range(6, 90):
        for x in range(W):
            best_d = 99.0
            norm_y = 0.0
            for bx, by, puffs in clusters:
                for ox in (-W, 0, W):
                    cx_base = bx + ox
                    if abs(x - cx_base) > 46:
                        continue
                    for px_o, py_o, rx, ry in puffs:
                        d = math.hypot((x - (cx_base + px_o)) / float(rx), (y - (by + py_o)) / float(ry))
                        if d < best_d:
                            best_d = d
                            norm_y = (y - by) / max(1.0, float(ry))
            if best_d > 1.08:
                continue
            if best_d > 0.94 and ((1.08 - best_d) / 0.14 < bayer_t(x, y)):
                continue
            if norm_y < -0.22 and best_d < 0.72:
                px[x, y] = (248, 218, 192, 255)
            elif norm_y < 0.25:
                px[x, y] = (224, 180, 174, 255)
            elif norm_y < 0.62:
                px[x, y] = (176, 134, 152, 255)
            else:
                px[x, y] = (128, 98, 132, 255)
    return im


def build_hills() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def hill_back_y(x: int) -> int:
        return int(round(112.0 + periodic_wave(x, [(9.0, 1, 0.4), (6.0, 2, 1.7), (3.0, 4, 0.9)])))

    def hill_front_y(x: int) -> int:
        return int(round(126.0 + periodic_wave(x, [(8.0, 1, 2.5), (5.0, 2, 0.6), (2.5, 5, 2.1)])))

    for x in range(W):
        top = hill_back_y(x)
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (54, 72, 66, 255)
            elif y <= top + 2:
                px[x, y] = (98, 124, 92, 255)
            else:
                px[x, y] = dither_grad((78, 102, 82), (54, 70, 74), t, x, y, levels=5)

    pine = tint_atmospheric(scale_pixel(load_sprite("tree_pine_ancient.png"), 30), (144, 118, 146), 0.34)
    gnarled = tint_atmospheric(scale_pixel(load_sprite("tree_gnarled_leaning.png"), 25), (144, 118, 146), 0.34)
    burrow = tint_atmospheric(scale_pixel(load_sprite("nest_burrow_low.png"), 20), (146, 120, 142), 0.30)
    herbalist = tint_atmospheric(scale_pixel(load_sprite("nest_herbalist_healer.png"), 24), (146, 120, 142), 0.30)

    for hx, spr in [(24, pine), (68, burrow), (112, gnarled), (160, pine), (206, herbalist), (252, pine), (298, gnarled), (348, pine)]:
        tile_stamp(im, spr, hx, hill_back_y(hx) + 4)

    for x in range(W):
        top = hill_front_y(x)
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (38, 62, 42, 255)
            elif y <= top + 3:
                px[x, y] = (86, 118, 62, 255) if (x % 3 != 0) else (68, 96, 52, 255)
            else:
                col = dither_grad((64, 96, 54), (42, 64, 48), t, x, y, levels=5)
                if hash2(x, y, 27) > 0.965:
                    col = clamp_c(col[:3], 12)
                px[x, y] = col
    return im


def build_trees() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    for x in range(W):
        top = int(round(145.0 + periodic_wave(x, [(5.0, 2, 0.7), (3.0, 5, 2.0), (2.0, 9, 0.5)])))
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (28, 46, 28, 255)
            elif y <= top + 3:
                px[x, y] = (52, 86, 44, 255) if (x + y) % 2 == 0 else (38, 66, 36, 255)
            else:
                col = dither_grad((42, 72, 38), (28, 46, 34), t, x, y, levels=5)
                if hash2(x, y, 65) > 0.94:
                    col = clamp_c(col[:3], -8)
                px[x, y] = col

    dusk_tint = (88, 68, 108)
    pine = tint_atmospheric(scale_pixel(load_sprite("tree_pine_ancient.png"), 96), dusk_tint, 0.16, darken=0.92)
    leaning = tint_atmospheric(scale_pixel(load_sprite("tree_gnarled_leaning.png"), 82), dusk_tint, 0.16, darken=0.92)
    willow = tint_atmospheric(scale_pixel(load_sprite("tree_willow_mossy.png"), 88), dusk_tint, 0.14, darken=0.92)
    maple = tint_atmospheric(scale_pixel(load_sprite("tree_maple_amber.png"), 84), dusk_tint, 0.12, darken=0.94)
    rowan = tint_atmospheric(scale_pixel(load_sprite("tree_rowan_berries.png"), 82), dusk_tint, 0.14, darken=0.94)
    oak = tint_atmospheric(scale_pixel(load_sprite("giant_tree.png"), 92), dusk_tint, 0.16, darken=0.90)

    lineup = [
        (20, pine, 174),
        (70, leaning, 174),
        (120, willow, 175),
        (170, maple, 174),
        (220, oak, 175),
        (272, pine, 174),
        (320, rowan, 174),
        (362, leaning, 175),
    ]
    for tx, spr, by in lineup:
        tile_stamp(im, spr, tx, by)

    bramble = tint_atmospheric(scale_pixel(load_sprite("bushes/bush_bramble.png"), 26), dusk_tint, 0.12, darken=0.92)
    rosehip = tint_atmospheric(scale_pixel(load_sprite("bushes/bush_rosehip.png"), 24), dusk_tint, 0.10, darken=0.94)
    mush = scale_pixel(load_sprite("bushes/bush_bog_mushrooms.png"), 18)
    fern = tint_atmospheric(scale_pixel(load_sprite("bushes/bush_giant_fern.png"), 20), dusk_tint, 0.10, darken=0.90)

    for bx in (42, 144, 246, 342):
        tile_stamp(im, bramble, bx, 175)
    for rx in (92, 196, 296, 374):
        tile_stamp(im, rosehip, rx, 175)
    for fx in (12, 62, 114, 168, 224, 276, 326):
        tile_stamp(im, fern if (fx % 4 == 0) else mush, fx, 175)
    return im


def build_ground() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    meadow_tile = Image.open(ASSETS_DIR / "glade_meadow_tiles.png").convert("RGBA")
    mpx = meadow_tile.load()
    mw, mh = meadow_tile.size

    for x in range(W):
        top = int(round(166.0 + periodic_wave(x, [(2.0, 2, 0.4), (1.0, 6, 1.4)])))
        turf_bot = top + 12 + int(round(periodic_wave(x, [(1.5, 4, 0.7), (1.0, 9, 2.2)])))
        for y in range(top, H):
            if y == top:
                px[x, y] = (34, 58, 28, 255)
            elif y <= top + 2:
                px[x, y] = (102, 148, 62, 255) if (x % 4 != 0) else (84, 128, 52, 255)
            elif y < turf_bot - 1:
                mr, mg, mb, _ = mpx[x % mw, (y - 160) % mh]
                tr, tg, tb = lerp_rgb((int(mr * 0.84), int(mg * 0.86), int(mb * 0.80)), (68, 86, 52), 0.28)
                px[x, y] = (tr, tg, tb, 255)
            elif y == turf_bot - 1:
                px[x, y] = (44, 72, 32, 255)
            elif y == turf_bot:
                px[x, y] = (48, 30, 22, 255)
            elif y == turf_bot + 1:
                px[x, y] = (68, 42, 30, 255)
            else:
                depth = (y - turf_bot) / max(1.0, float(H - turf_bot))
                col = dither_grad((110, 72, 50), (62, 38, 30), depth, x, y, levels=7)
                n = hash2(x, y, 303)
                if n > 0.978:
                    col = (142, 122, 108, 255)
                elif n < 0.022:
                    col = (52, 30, 24, 255)
                px[x, y] = col

    rock = scale_pixel(load_sprite("mossy_rock_small.png"), 12)
    mush = scale_pixel(load_sprite("bushes/bush_bog_mushrooms.png"), 14)
    fern = scale_pixel(load_sprite("fern.png"), 14)
    rng = random.Random(91)
    for rx in (44, 124, 212, 298, 356):
        tile_stamp(im, rock, rx, 196 + rng.randint(-6, 10))

    d = ImageDraw.Draw(im)
    for gx in range(12, W, 24):
        gy = int(round(166.0 + periodic_wave(gx, [(2.0, 2, 0.4)])))
        idx = gx // 24
        if idx % 3 == 0:
            tile_stamp(im, fern, gx + 4, gy + 4)
        elif idx % 3 == 1:
            tile_stamp(im, mush, gx + 4, gy + 3)
        else:
            # Tiny thorny vine coil with purple sloe berry & pink blossom
            for ox in (-W, 0, W):
                d.arc((gx + ox - 5, gy - 4, gx + ox + 5, gy + 3), 180, 360, fill=(58, 96, 44, 255), width=2)
                d.rectangle((gx + ox - 1, gy - 4, gx + ox + 1, gy - 2), fill=(96, 68, 152, 255))
                d.point((gx + ox, gy - 4), fill=(182, 166, 236, 255))
                d.rectangle((gx + ox + 3, gy - 3, gx + ox + 4, gy - 2), fill=(242, 178, 202, 255))
    return im


def build_hanging_canopy() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    willow = load_sprite("tree_willow_mossy.png")
    giant = load_sprite("giant_tree.png")
    dusk_tint = (34, 42, 54)

    def crown_bough(src: Image.Image, target_h: int, flip_x: bool = False) -> Image.Image:
        crop = src.crop((0, 0, src.width, int(src.height * 0.50)))
        if flip_x:
            crop = crop.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        crop = crop.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        return tint_atmospheric(scale_pixel(crop, target_h), dusk_tint, 0.34, darken=0.78)

    boughs = [crown_bough(willow, 36, False), crown_bough(giant, 42, True), crown_bough(willow, 40, True), crown_bough(giant, 36, False)]
    for cx, spr, ty in [(24, boughs[0], -2), (82, boughs[1], -4), (142, boughs[2], -3), (200, boughs[3], -2), (260, boughs[1], -4), (318, boughs[2], -3), (366, boughs[0], -2)]:
        tile_stamp_top(im, spr, cx, ty)

    px = im.load()
    for y in range(50, H):
        for x in range(W):
            px[x, y] = (0, 0, 0, 0)

    d = ImageDraw.Draw(im)
    for vx, vlen, berry in [(48, 44, True), (110, 38, False), (168, 48, True), (234, 40, False), (294, 46, True), (348, 36, False)]:
        d.line((vx, 12, vx + 1, vlen), fill=(48, 72, 34, 255), width=1)
        for ly in range(18, vlen - 3, 7):
            d.rectangle((vx - 1, ly, vx + 2, ly + 2), fill=(68, 114, 52, 255))
        if berry:
            d.rectangle((vx - 1, vlen - 4, vx + 1, vlen - 2), fill=(116, 84, 178, 255))
            d.point((vx, vlen - 4), fill=(214, 194, 246, 255))
        else:
            d.rectangle((vx - 1, vlen - 4, vx + 1, vlen - 2), fill=(246, 188, 206, 255))
    return im


def build_trunks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    giant = load_sprite("giant_tree.png")
    bark_swatch = giant.crop((78, 156, 112, 198))
    bs_px = bark_swatch.load()
    bw, bh = bark_swatch.size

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
                br, bg, bb = 90, 56, 36
            if rel < 0.16:
                br, bg, bb = lerp_rgb((br, bg, bb), (176, 120, 86), 0.30)
            elif rel > 0.72:
                br, bg, bb = int(br * 0.56), int(bg * 0.54), int(bb * 0.62)
            else:
                br, bg, bb = int(br * 0.76), int(bg * 0.72), int(bb * 0.78)
            px[x, y] = (br, bg, bb, 255)

    # Thorny bramble vine spiraling cleanly up the foreground trunk with purple berries & pink blossoms
    d = ImageDraw.Draw(im)
    for my in range(18, H - 14, 18):
        sway = 3.2 * math.sin(2.0 * math.pi * my / float(H)) + 1.4 * math.cos(4.0 * math.pi * my / float(H))
        mx = int(round(tx + sway)) - 6 + ((my // 18) % 3) * 5
        d.line((mx - 3, my + 5, mx + 4, my - 4), fill=(46, 82, 36, 255), width=2)
        d.ellipse((mx - 3, my - 2, mx + 2, my + 2), fill=(66, 114, 48, 255))
        if (my // 18) % 2 == 0:
            d.rectangle((mx + 1, my - 3, mx + 3, my - 1), fill=(104, 72, 168, 255))
            d.point((mx + 2, my - 3), fill=(214, 194, 248, 255))
        else:
            d.rectangle((mx - 2, my - 3, mx, my - 1), fill=(246, 188, 206, 255))
    return im


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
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
    sheet = Image.new("RGBA", (W * 2 + 12, H * 5 + 24), (24, 18, 20, 255))
    for i, (fname, img) in enumerate(layers):
        p = OUT_DIR / fname
        img.save(p)
        print(f"Saved {p} ({img.size})")
        comp.alpha_composite(img, (0, 0))
        sheet.alpha_composite(img, (4 + (i % 2) * (W + 4), 4 + (i // 2) * (H + 4)))

    sheet.alpha_composite(comp, (4, 4 + 4 * (H + 4)))
    seam = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    seam.alpha_composite(comp.crop((W // 2, 0, W, H)), (0, 0))
    seam.alpha_composite(comp.crop((0, 0, W // 2, H)), (W // 2, 0))
    sheet.alpha_composite(seam, (4 + W + 4, 4 + 4 * (H + 4)))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(CHECK_OUT)
    print(f"Saved preview {CHECK_OUT}")


if __name__ == "__main__":
    main()
