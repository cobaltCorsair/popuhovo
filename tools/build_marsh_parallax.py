#!/usr/bin/env python3
"""Generate 8 horizontally seamless 384x216 misty-emerald Magic Marshes parallax layers."""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ASSETS_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
OUT_DIR = PROJECT_ROOT / "assets/original/parallax_marsh"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/marsh_parallax_preview.png"
)

W, H = 384, 216
OUTLINE = (22, 34, 30, 255)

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
        (0.00, (24, 42, 68)),
        (0.35, (38, 76, 88)),
        (0.68, (76, 134, 122)),
        (1.00, (142, 198, 164)),
    ]
    orb_x, orb_y = 276, 44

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
        aurora_band = math.exp(-((y - 54.0) / 22.0) ** 2)
        for x in range(W):
            col = dither_grad(c_a, c_b, lt, x, y, levels=10)
            # Soft emerald-mint bog aurora ribbon
            aur_wave = 0.5 + 0.5 * math.sin(2.0 * math.pi * x * 2 / float(W) + y * 0.06)
            if aurora_band * aur_wave * 0.45 > bayer_t(x, y):
                col = lerp_rgb(col[:3], (98, 224, 186), 0.28) + (255,)

            dx = ((x - orb_x + W // 2) % W) - W // 2
            dy = y - orb_y
            dist = math.hypot(dx, dy)
            cut_dist = math.hypot(dx - 4.5, dy + 2.0)
            if dist <= 11.5 and cut_dist > 9.0:
                col = (236, 252, 232, 255)
            elif dist <= 14.5:
                col = lerp_rgb(col[:3], (182, 240, 212), 0.35) + (255,)
            elif dist <= 26.0:
                halo_t = 1.0 - (dist - 14.5) / 11.5
                if halo_t * 0.55 > bayer_t(x, y):
                    col = lerp_rgb(col[:3], (120, 206, 184), 0.42) + (255,)
            px[x, y] = col

    for sx, sy, bright in [(22, 14, True), (74, 24, False), (132, 11, True), (186, 28, False), (228, 12, True), (336, 22, False), (366, 16, True)]:
        px[sx % W, sy] = (232, 255, 238, 255) if bright else (178, 234, 216, 255)
    return im


def build_peaks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def build_ridge(peaks: list[tuple[int, int, int]], seed: int) -> list[tuple[int, int, int]]:
        cols = []
        for x in range(W):
            best_y = 204.0
            best_cx = x
            best_py = 204
            for pcx, py, half_w in peaks:
                for ox in (-W, 0, W):
                    dx = abs(x - (pcx + ox))
                    if dx > half_w:
                        continue
                    t = dx / float(half_w)
                    y_val = py + (204 - py) * (t ** 1.25)
                    y_val += 2.2 * math.sin(2.0 * math.pi * x * 9 / float(W) + seed)
                    y_val += 1.4 * math.cos(2.0 * math.pi * x * 17 / float(W) + seed * 1.4)
                    if y_val < best_y:
                        best_y = y_val
                        best_cx = pcx + ox
                        best_py = py
            cols.append((int(round(best_y)), best_cx, best_py))
        return cols

    far_cols = build_ridge([(66, 76, 120), (196, 68, 124), (324, 78, 114)], seed=31)
    near_cols = build_ridge([(30, 102, 92), (144, 94, 98), (260, 98, 94), (358, 104, 88)], seed=71)

    for x in range(W):
        top1, cx1, py1 = far_cols[x]
        top2, cx2, py2 = near_cols[x]
        for y in range(max(0, min(top1, top2)), H):
            if y >= top2:
                lit = x <= (cx2 + (y - py2) * 0.14)
                t = max(0.0, min(1.0, (y - top2) / max(1.0, float(H - top2))))
                col_a = (62, 112, 106) if lit else (42, 82, 84)
                col_b = (78, 134, 118) if lit else (52, 96, 94)
                c = dither_grad(col_a, col_b, t, x, y, levels=6)
                if y == top2:
                    c = (38, 72, 74, 255)
                elif y > 134:
                    c = dither_grad(c[:3], (118, 174, 152), (y - 134) / 36.0, x, y, levels=5)
                px[x, y] = c
            elif y >= top1:
                lit = x <= (cx1 + (y - py1) * 0.12)
                t = max(0.0, min(1.0, (y - top1) / max(1.0, float(H - top1))))
                col_a = (84, 136, 126) if lit else (58, 102, 102)
                col_b = (114, 168, 152)
                c = dither_grad(col_a, col_b, t, x, y, levels=6)
                if y == top1:
                    c = (52, 94, 94, 255)
                px[x, y] = c
    return im


def build_clouds() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    clusters = [
        (48, 44, [(0, 0, 24, 7), (-16, 2, 14, 5), (17, 3, 14, 5)]),
        (134, 28, [(0, 0, 18, 5), (-11, 2, 10, 4), (12, 2, 10, 4)]),
        (216, 58, [(0, 0, 22, 7), (-14, 3, 13, 5), (16, 2, 13, 5)]),
        (304, 38, [(0, 0, 24, 7), (-16, 3, 13, 5), (16, 3, 14, 5)]),
        (362, 68, [(0, 0, 17, 5), (-10, 2, 10, 4), (11, 2, 10, 4)]),
    ]
    for y in range(6, 94):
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
            if best_d > 0.90 and ((1.08 - best_d) / 0.18 < bayer_t(x, y)):
                continue
            if norm_y < -0.15 and best_d < 0.72:
                px[x, y] = (196, 244, 220, 215)
            elif norm_y < 0.35:
                px[x, y] = (146, 210, 188, 195)
            else:
                px[x, y] = (96, 158, 146, 175)
    return im


def build_hills() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def hill_back_y(x: int) -> int:
        return int(round(118.0 + periodic_wave(x, [(7.0, 1, 0.5), (5.0, 2, 1.9), (2.5, 4, 0.7)])))

    def hill_front_y(x: int) -> int:
        return int(round(132.0 + periodic_wave(x, [(6.5, 1, 2.3), (4.0, 2, 0.4), (2.0, 5, 1.8)])))

    for x in range(W):
        top = hill_back_y(x)
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (44, 80, 68, 255)
            elif y <= top + 2:
                px[x, y] = (88, 144, 112, 255)
            else:
                px[x, y] = dither_grad((66, 114, 90), (44, 78, 72), t, x, y, levels=5)

    willow = tint_atmospheric(scale_pixel(load_sprite("tree_willow_mossy.png"), 28), (112, 168, 142), 0.38)
    pine = tint_atmospheric(scale_pixel(load_sprite("tree_pine_ancient.png"), 26), (112, 168, 142), 0.38)
    reeds = tint_atmospheric(scale_pixel(load_sprite("bushes/bush_bog_cotton_reeds.png"), 16), (112, 168, 142), 0.34)
    for hx, spr in [(26, willow), (74, reeds), (120, pine), (168, willow), (214, reeds), (264, pine), (312, willow), (356, reeds)]:
        tile_stamp(im, spr, hx, hill_back_y(hx) + 4)

    for x in range(W):
        top = hill_front_y(x)
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (28, 62, 48, 255)
            elif y <= top + 3:
                px[x, y] = (68, 126, 86, 255) if (x % 3 != 0) else (54, 102, 72, 255)
            else:
                col = dither_grad((48, 92, 66), (30, 58, 52), t, x, y, levels=5)
                if hash2(x, y, 47) > 0.994:
                    col = (118, 218, 178, 255)  # Subtle distant wisp glint on bog mist
                px[x, y] = col
    return im


def build_trees() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    for x in range(W):
        top = int(round(148.0 + periodic_wave(x, [(4.0, 2, 0.5), (2.5, 5, 2.1), (1.5, 9, 0.6)])))
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            if y == top:
                px[x, y] = (24, 52, 40, 255)
            elif y <= top + 3:
                px[x, y] = (48, 98, 66, 255) if (x + y) % 2 == 0 else (36, 76, 54, 255)
            else:
                col = dither_grad((38, 76, 54), (24, 48, 44), t, x, y, levels=5)
                if hash2(x, y, 81) > 0.945:
                    col = clamp_c(col[:3], 10)
                px[x, y] = col

    marsh_tint = (68, 126, 108)
    willow = tint_atmospheric(scale_pixel(load_sprite("tree_willow_mossy.png"), 92), marsh_tint, 0.16, darken=0.92)
    pine = tint_atmospheric(scale_pixel(load_sprite("tree_pine_ancient.png"), 88), marsh_tint, 0.18, darken=0.90)
    gnarled = tint_atmospheric(scale_pixel(load_sprite("tree_gnarled_leaning.png"), 80), marsh_tint, 0.16, darken=0.92)
    giant = tint_atmospheric(scale_pixel(load_sprite("giant_tree.png"), 90), marsh_tint, 0.18, darken=0.90)

    lineup = [
        (22, willow, 174),
        (76, pine, 174),
        (128, willow, 175),
        (178, gnarled, 174),
        (232, willow, 175),
        (284, giant, 174),
        (334, pine, 174),
        (372, willow, 175),
    ]
    for tx, spr, by in lineup:
        tile_stamp(im, spr, tx, by)

    reeds = tint_atmospheric(scale_pixel(load_sprite("bushes/bush_bog_cotton_reeds.png"), 26), marsh_tint, 0.10, darken=0.94)
    mush = scale_pixel(load_sprite("bushes/bush_bog_mushrooms.png"), 20)
    fern = tint_atmospheric(scale_pixel(load_sprite("bushes/bush_giant_fern.png"), 20), marsh_tint, 0.12, darken=0.92)
    cloudberry = scale_pixel(load_sprite("bushes/bush_cloudberry_full.png"), 22)

    for bx in (48, 152, 258, 354):
        tile_stamp(im, reeds, bx, 175)
    for rx in (102, 204, 306):
        tile_stamp(im, cloudberry, rx, 175)
    for fx in (12, 62, 114, 166, 220, 272, 324):
        tile_stamp(im, mush if (fx % 4 == 0) else fern, fx, 175)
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
        # Periodic glowing emerald bog puddle spans
        in_pool = (36 <= (x % 128) <= 84)
        for y in range(top, H):
            if y == top:
                px[x, y] = (28, 60, 42, 255)
            elif y <= top + 2:
                px[x, y] = (92, 164, 102, 255) if not in_pool else (66, 154, 134, 255)
            elif y < turf_bot - 1:
                if in_pool and y >= top + 4:
                    px[x, y] = (46, 128, 124, 255) if ((x + y) % 5 != 0) else (126, 232, 204, 255)
                else:
                    mr, mg, mb, _ = mpx[x % mw, (y - 160) % mh]
                    tr, tg, tb = lerp_rgb((int(mr * 0.80), int(mg * 0.88), int(mb * 0.78)), (46, 98, 76), 0.34)
                    px[x, y] = (tr, tg, tb, 255)
            elif y == turf_bot - 1:
                px[x, y] = (34, 72, 48, 255)
            elif y == turf_bot:
                px[x, y] = (36, 42, 34, 255)
            elif y == turf_bot + 1:
                px[x, y] = (52, 62, 44, 255)
            else:
                depth = (y - turf_bot) / max(1.0, float(H - turf_bot))
                col = dither_grad((64, 78, 52), (34, 42, 38), depth, x, y, levels=7)
                n = hash2(x, y, 404)
                if n > 0.976:
                    col = (108, 214, 174, 255)
                elif n < 0.022:
                    col = (30, 38, 30, 255)
                px[x, y] = col

    reeds = scale_pixel(load_sprite("bushes/bush_bog_cotton_reeds.png"), 18)
    mush = scale_pixel(load_sprite("bushes/bush_bog_mushrooms.png"), 14)
    fern = scale_pixel(load_sprite("fern.png"), 14)
    rng = random.Random(108)
    for rx in (42, 136, 224, 316):
        tile_stamp(im, mush, rx, 198 + rng.randint(-5, 8))

    d = ImageDraw.Draw(im)
    for gx in range(12, W, 24):
        gy = int(round(166.0 + periodic_wave(gx, [(2.0, 2, 0.4)])))
        idx = gx // 24
        if idx % 3 == 0:
            tile_stamp(im, reeds, gx + 4, gy + 4)
        elif idx % 3 == 1:
            tile_stamp(im, fern, gx + 4, gy + 4)
        else:
            for ox in (-W, 0, W):
                # Glowing cloudberry & marsh cotton-puff
                d.ellipse((gx + ox - 3, gy - 3, gx + ox + 3, gy + 2), fill=(62, 118, 64, 255))
                d.rectangle((gx + ox - 1, gy - 5, gx + ox + 1, gy - 3), fill=(248, 198, 86, 255))
                d.point((gx + ox + 4, gy - 6), fill=(152, 252, 220, 255))
    return im


def build_hanging_canopy() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    willow = load_sprite("tree_willow_mossy.png")
    pine = load_sprite("tree_pine_ancient.png")
    marsh_tint = (28, 56, 52)

    def crown_bough(src: Image.Image, target_h: int, flip_x: bool = False) -> Image.Image:
        crop = src.crop((0, 0, src.width, int(src.height * 0.50)))
        if flip_x:
            crop = crop.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        crop = crop.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        return tint_atmospheric(scale_pixel(crop, target_h), marsh_tint, 0.36, darken=0.82)

    boughs = [crown_bough(willow, 38, False), crown_bough(pine, 34, True), crown_bough(willow, 40, True), crown_bough(pine, 34, False)]
    for cx, spr, ty in [(26, boughs[0], -2), (84, boughs[1], -3), (144, boughs[2], -3), (202, boughs[3], -2), (262, boughs[0], -4), (322, boughs[2], -2), (368, boughs[1], -2)]:
        tile_stamp_top(im, spr, cx, ty)

    px = im.load()
    for y in range(52, H):
        for x in range(W):
            px[x, y] = (0, 0, 0, 0)

    d = ImageDraw.Draw(im)
    for vx, vlen, orb in [(44, 46, True), (108, 40, False), (168, 48, True), (232, 38, False), (294, 46, True), (346, 38, False)]:
        d.line((vx, 10, vx + 1, vlen), fill=(46, 86, 62, 255), width=1)
        for ly in range(16, vlen - 3, 6):
            d.rectangle((vx - 1, ly, vx + 2, ly + 2), fill=(74, 134, 92, 255))
        if orb:
            d.rectangle((vx - 1, vlen - 3, vx + 1, vlen - 1), fill=(122, 246, 206, 255))
            d.point((vx, vlen - 2), fill=(238, 255, 244, 255))
        else:
            d.rectangle((vx - 1, vlen - 3, vx + 1, vlen - 1), fill=(252, 218, 118, 255))
    return im


def build_trunks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    willow = load_sprite("tree_willow_mossy.png")
    bark_swatch = willow.crop((46, 72, 74, 106))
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
        half_w = 10.0 + flare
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
                br, bg, bb = 68, 56, 42
            if rel < 0.16:
                br, bg, bb = lerp_rgb((br, bg, bb), (112, 168, 128), 0.34)
            elif rel > 0.72:
                br, bg, bb = int(br * 0.56), int(bg * 0.60), int(bb * 0.62)
            else:
                br, bg, bb = int(br * 0.78), int(bg * 0.80), int(bb * 0.78)
            px[x, y] = (br, bg, bb, 255)

    d = ImageDraw.Draw(im)
    for my in range(20, H - 14, 20):
        sway = 3.2 * math.sin(2.0 * math.pi * my / float(H)) + 1.4 * math.cos(4.0 * math.pi * my / float(H))
        mx = int(round(tx + sway)) - 5 + ((my // 20) % 3) * 4
        d.ellipse((mx - 4, my - 3, mx + 3, my + 2), fill=(66, 134, 86, 255))
        d.rectangle((mx, my - 4, mx + 2, my - 2), fill=(132, 248, 206, 255))
        d.point((mx + 1, my - 3), fill=(244, 255, 224, 255))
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
    sheet = Image.new("RGBA", (W * 2 + 12, H * 5 + 24), (18, 28, 26, 255))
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
