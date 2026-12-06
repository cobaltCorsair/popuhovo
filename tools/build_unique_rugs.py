#!/usr/bin/env python3
"""Build 9 richly patterned floor rugs in warm, natural plant-dyed wool & linen storybook palettes."""

from __future__ import annotations

import math
import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from fix_portraits_and_buttons import _clean_box_downsample

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
INT_DIR = PROJECT_ROOT / "assets/original/interior"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/unique_rugs_check.png"
)

EDGE = (102, 64, 34, 255)
STITCH = (124, 82, 46, 255)


def _apply_woven_wool_texture(im: Image.Image) -> Image.Image:
    """Blend toward warm candlelight linen and add subtle organic warp/weft yarn grain."""
    out = im.copy()
    px = out.load()
    w, h = out.size
    warm_r, warm_g, warm_b = 218, 186, 134
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # 14% warm linen blend so no hue jars against golden-oak planks
            r2 = r * 0.86 + warm_r * 0.14
            g2 = g * 0.86 + warm_g * 0.14
            b2 = b * 0.86 + warm_b * 0.14
            # Subtle woven warp/weft grain (±7)
            weave = ((x * 3 + y * 5) % 4)
            grain = 6.0 if weave == 0 else (-6.0 if weave == 2 else (2.5 if (x + y) % 2 == 0 else -2.5))
            px[x, y] = (
                max(0, min(255, int(round(r2 + grain)))),
                max(0, min(255, int(round(g2 + grain * 0.9)))),
                max(0, min(255, int(round(b2 + grain * 0.75)))),
                a,
            )
    return out


def _finalize(canvas: Image.Image, target_h: int) -> Image.Image:
    bbox = canvas.getbbox()
    assert bbox is not None, "Generated rug canvas is empty"
    assert (
        bbox[0] >= 2
        and bbox[1] >= 2
        and bbox[2] <= canvas.width - 2
        and bbox[3] <= canvas.height - 2
    ), f"Rug silhouette clipped at canvas boundary: bbox={bbox}, size={canvas.size}"
    cropped = canvas.crop(bbox)
    textured = _apply_woven_wool_texture(cropped)
    return _clean_box_downsample(textured, target_height=target_h)


def _draw_pixel_star(
    d: ImageDraw.ImageDraw,
    cx: int,
    cy: int,
    r: int,
    col: tuple[int, int, int, int],
    core: tuple[int, int, int, int],
) -> None:
    d.line((cx - r, cy, cx + r, cy), fill=col, width=2)
    d.line((cx, cy - r, cx, cy + r), fill=col, width=2)
    d.rectangle((cx - 1, cy - 1, cx + 1, cy + 1), fill=core)


def _build_royal_palace() -> Image.Image:
    w, h = 224, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    claret = (144, 72, 66, 255)
    claret_lt = (168, 92, 82, 255)
    slate = (74, 88, 118, 255)
    slate_lt = (94, 108, 140, 255)
    ochre = (198, 158, 86, 255)
    ochre_hi = (224, 194, 126, 255)
    fringe = (214, 194, 154, 255)

    for y in range(10, h - 10, 6):
        d.rectangle((2, y, 10, y + 3), fill=fringe, outline=EDGE)
        d.rectangle((w - 11, y, w - 3, y + 3), fill=fringe, outline=EDGE)

    d.rounded_rectangle((8, 4, w - 9, h - 5), radius=8, fill=claret, outline=EDGE, width=3)
    d.rounded_rectangle((14, 10, w - 15, h - 11), radius=6, fill=claret_lt, outline=ochre, width=3)
    d.rounded_rectangle((26, 20, w - 27, h - 21), radius=4, fill=slate, outline=ochre, width=3)

    px = im.load()
    for y in range(23, h - 23):
        for x in range(29, w - 29):
            if ((x + y) % 14 < 2) or ((x - y) % 14 < 2):
                px[x, y] = slate_lt
            if (x % 14 == 0) and (y % 14 == 0):
                px[x, y] = ochre

    for cx, cy in [(20, 16), (w - 21, 16), (20, h - 17), (w - 21, h - 17)]:
        d.ellipse((cx - 4, cy - 4, cx + 4, cy + 4), fill=ochre, outline=STITCH, width=1)
        d.rectangle((cx - 1, cy - 1, cx + 1, cy + 1), fill=ochre_hi)

    cx, cy = w // 2, h // 2
    d.ellipse((cx - 32, cy - 22, cx + 32, cy + 22), fill=claret, outline=ochre, width=3)
    d.ellipse((cx - 24, cy - 16, cx + 24, cy + 16), fill=slate, outline=ochre_hi, width=2)
    d.polygon(
        [(cx - 12, cy + 7), (cx - 14, cy - 4), (cx - 6, cy + 1), (cx, cy - 8), (cx + 6, cy + 1), (cx + 14, cy - 4), (cx + 12, cy + 7)],
        fill=ochre,
        outline=EDGE,
    )
    d.rectangle((cx - 10, cy + 5, cx + 10, cy + 8), fill=ochre_hi)
    return _finalize(im, 44)


def _build_nursery_cloud() -> Image.Image:
    w, h = 324, 156
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    lobes = [
        (cx - 110, cy, 26), (cx - 90, cy - 22, 26), (cx - 50, cy - 36, 29),
        (cx, cy - 37, 30), (cx + 50, cy - 36, 29), (cx + 90, cy - 22, 26),
        (cx + 110, cy, 26), (cx + 90, cy + 22, 26), (cx + 50, cy + 36, 29),
        (cx, cy + 37, 30), (cx - 50, cy + 36, 29), (cx - 90, cy + 22, 26),
    ]
    border_col = (154, 114, 84, 255)
    linen = (228, 212, 182, 255)

    for lx, ly, r in lobes:
        d.ellipse((lx - r - 3, ly - r - 3, lx + r + 3, ly + r + 3), fill=EDGE)
    d.ellipse((cx - 126, cy - 66, cx + 126, cy + 66), fill=EDGE)
    for lx, ly, r in lobes:
        d.ellipse((lx - r, ly - r, lx + r, ly + r), fill=border_col)
    d.ellipse((cx - 123, cy - 63, cx + 123, cy + 63), fill=border_col)
    for lx, ly, r in lobes:
        d.ellipse((lx - r + 5, ly - r + 5, lx + r - 5, ly + r - 5), fill=linen)
    d.ellipse((cx - 118, cy - 58, cx + 118, cy + 58), fill=linen)

    colors = [
        (206, 152, 156, 255),  # dusty rose
        (156, 182, 198, 255),  # powder sky
        (224, 198, 138, 255),  # warm butter-cream
        (164, 186, 154, 255),  # soft sage
    ]
    px = im.load()
    mask_pts = [(lx, ly, r - 6) for (lx, ly, r) in lobes]
    ox, oy = cx - 120, cy - 56
    for y in range(h):
        for x in range(w):
            in_center = ((x - cx) / 117.0) ** 2 + ((y - cy) / 57.0) ** 2 <= 1.0
            if in_center or any((x - lx) ** 2 + (y - ly) ** 2 <= r ** 2 for lx, ly, r in mask_pts):
                tx = (x - ox) // 28
                ty = (y - oy) // 26
                if (x - ox) % 28 in (0, 1) or (y - oy) % 26 in (0, 1):
                    px[x, y] = linen if ((x + y) % 6 < 3) else border_col
                else:
                    px[x, y] = colors[(tx + ty * 2) % len(colors)]

    gold = (206, 170, 96, 255)
    d.ellipse((cx - 26, cy - 18, cx + 26, cy + 18), fill=linen, outline=border_col, width=3)
    d.ellipse((cx - 10, cy - 11, cx + 10, cy + 9), fill=gold, outline=STITCH, width=2)
    d.ellipse((cx - 3, cy - 11, cx + 11, cy + 6), fill=linen)
    for sx, sy in [(cx - 16, cy - 3), (cx + 15, cy + 4), (cx - 64, cy - 8), (cx + 64, cy + 6)]:
        _draw_pixel_star(d, sx, sy, 4, gold, linen)
    return _finalize(im, 44)


def _build_bakery_braided() -> Image.Image:
    w, h = 216, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    cx, cy = w * 0.5, h * 0.5
    rx, ry = 102.0, 52.0

    rings = [
        (0.95, (148, 82, 84, 255), (166, 98, 98, 255)),     # dusty berry rim
        (0.78, (226, 208, 174, 255), (204, 184, 148, 255)), # unbleached oatmeal
        (0.62, (178, 108, 72, 255), (196, 128, 88, 255)),   # muted cinnamon
        (0.45, (210, 168, 102, 255), (224, 186, 122, 255)), # honey-wheat
        (0.28, (226, 208, 174, 255), (204, 184, 148, 255)), # oatmeal inner ring
        (0.00, (148, 82, 84, 255), (172, 100, 96, 255)),    # dusty berry center
    ]

    for y in range(h):
        for x in range(w):
            dist = math.hypot((x - cx) / rx, (y - cy) / ry)
            if dist > 1.0:
                continue
            if dist >= 0.96:
                px[x, y] = EDGE
                continue
            ang = math.atan2(y - cy, x - cx)
            braid = int((dist * 24.0 + ang * 8.0)) % 2 == 0
            for thresh, c1, c2 in rings:
                if dist >= thresh:
                    if abs(dist - thresh) < 0.025 and thresh > 0.05:
                        px[x, y] = STITCH
                    else:
                        px[x, y] = c1 if braid else c2
                    break
    return _finalize(im, 44)


def _build_herbalist_floral() -> Image.Image:
    w, h = 284, 152
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    sage = (96, 124, 84, 255)
    moss = (128, 152, 108, 255)
    lav_dk = (134, 118, 150, 255)
    lav_lt = (168, 152, 182, 255)
    straw_gold = (202, 174, 108, 255)
    cream = (232, 222, 194, 255)

    petals = []
    for i in range(14):
        a = i * math.tau / 14.0
        px_c = round(cx + math.cos(a) * 96)
        py_c = round(cy + math.sin(a) * 40)
        petals.append((px_c, py_c, 22))
    for px_c, py_c, r in petals:
        d.ellipse((px_c - r - 3, py_c - r - 3, px_c + r + 3, py_c + r + 3), fill=EDGE)
    d.ellipse((cx - 110, cy - 61, cx + 110, cy + 61), fill=EDGE)
    for px_c, py_c, r in petals:
        d.ellipse((px_c - r, py_c - r, px_c + r, py_c + r), fill=sage)
    d.ellipse((cx - 106, cy - 58, cx + 106, cy + 58), fill=sage)
    d.ellipse((cx - 92, cy - 48, cx + 92, cy + 48), fill=moss, outline=straw_gold, width=3)
    d.ellipse((cx - 64, cy - 30, cx + 64, cy + 30), fill=lav_dk, outline=cream, width=2)

    for px_c, py_c, _ in petals:
        d.ellipse((px_c - 5, py_c - 4, px_c + 5, py_c + 4), fill=lav_lt, outline=STITCH, width=1)

    for i in range(8):
        a = i * math.tau / 8.0
        px_p = round(cx + math.cos(a) * 20)
        py_p = round(cy + math.sin(a) * 11)
        d.ellipse((px_p - 8, py_p - 6, px_p + 8, py_p + 6), fill=cream if i % 2 == 0 else lav_lt, outline=STITCH, width=1)
    d.ellipse((cx - 10, cy - 7, cx + 10, cy + 7), fill=straw_gold, outline=EDGE, width=2)
    return _finalize(im, 44)


def _build_post_compass() -> Image.Image:
    w, h = 220, 112
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    navy = (78, 92, 116, 255)
    navy_lt = (96, 110, 136, 255)
    wine_rust = (148, 78, 74, 255)
    parch = (222, 202, 164, 255)
    brass = (196, 158, 88, 255)

    for tx, ty in [(6, 6), (w - 15, 6), (6, h - 15), (w - 15, h - 15)]:
        d.ellipse((tx, ty, tx + 9, ty + 9), fill=parch, outline=EDGE, width=2)

    d.rounded_rectangle((10, 8, w - 11, h - 9), radius=6, fill=wine_rust, outline=EDGE, width=3)
    d.rounded_rectangle((18, 15, w - 19, h - 16), radius=4, fill=parch, outline=brass, width=3)
    d.rounded_rectangle((24, 21, w - 25, h - 22), radius=3, fill=navy, outline=wine_rust, width=2)

    px = im.load()
    for y in range(24, h - 24, 4):
        for x in range(27, w - 27):
            if (x + y) % 6 < 2:
                px[x, y] = navy_lt

    for ex in (48, w - 49):
        d.rectangle((ex - 11, cy - 7, ex + 11, cy + 7), fill=parch, outline=STITCH, width=2)
        d.line((ex - 10, cy - 6, ex, cy + 1, ex + 10, cy - 6), fill=STITCH, width=2)
        d.ellipse((ex - 3, cy - 1, ex + 3, cy + 4), fill=wine_rust)

    d.ellipse((cx - 26, cy - 20, cx + 26, cy + 20), fill=wine_rust, outline=brass, width=3)
    d.polygon(
        [(cx, cy - 16), (cx + 5, cy - 4), (cx + 20, cy), (cx + 5, cy + 4), (cx, cy + 16), (cx - 5, cy + 4), (cx - 20, cy), (cx - 5, cy - 4)],
        fill=brass,
        outline=EDGE,
    )
    d.ellipse((cx - 4, cy - 4, cx + 4, cy + 4), fill=parch, outline=STITCH, width=1)
    return _finalize(im, 44)


def _build_pumpkin_autumn() -> Image.Image:
    w, h = 220, 120
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    russet = (142, 74, 52, 255)
    ochre = (192, 118, 64, 255)
    gold = (212, 168, 92, 255)
    linen = (226, 206, 170, 255)
    olive = (118, 128, 74, 255)

    d.ellipse((6, 6, w - 7, h - 7), fill=EDGE)
    d.ellipse((10, 10, w - 11, h - 11), fill=ochre)

    px = im.load()
    for y in range(12, h - 12):
        for x in range(12, w - 12):
            dist = math.hypot((x - cx) / 96.0, (y - cy) / 48.0)
            if 0.80 <= dist <= 0.97:
                chk = ((x // 8) + (y // 8)) % 2 == 0
                px[x, y] = gold if chk else russet

    d.ellipse((30, 22, w - 31, h - 23), fill=russet, outline=linen, width=3)
    d.ellipse((54, 34, w - 55, h - 35), fill=ochre, outline=gold, width=2)

    for lx, ly, col in [(52, cy, gold), (w - 53, cy, gold), (cx - 28, 30, olive), (cx + 28, h - 31, olive)]:
        d.polygon([(lx, ly - 6), (lx + 6, ly), (lx, ly + 6), (lx - 6, ly)], fill=col, outline=STITCH)
    d.ellipse((cx - 14, cy - 11, cx + 14, cy + 11), fill=gold, outline=EDGE, width=2)
    d.rectangle((cx - 2, cy - 15, cx + 2, cy - 10), fill=olive, outline=STITCH)
    return _finalize(im, 44)


def _build_burrow_moss() -> Image.Image:
    w, h = 324, 156
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    pine = (74, 98, 66, 255)
    olive = (102, 128, 78, 255)
    lichen = (148, 168, 104, 255)
    clay = (166, 86, 72, 255)
    cream = (226, 214, 184, 255)

    tufts = [
        (round(cx + math.cos(i * math.tau / 10.0) * 106), round(cy + math.sin(i * math.tau / 10.0) * 38), 28)
        for i in range(10)
    ]
    for lx, ly, r in tufts:
        d.ellipse((lx - r - 3, ly - r - 3, lx + r + 3, ly + r + 3), fill=EDGE)
    d.ellipse((cx - 122, cy - 64, cx + 122, cy + 64), fill=EDGE)
    for lx, ly, r in tufts:
        d.ellipse((lx - r, ly - r, lx + r, ly + r), fill=pine)
    d.ellipse((cx - 118, cy - 60, cx + 118, cy + 60), fill=pine)
    d.ellipse((cx - 104, cy - 50, cx + 104, cy + 50), fill=olive, outline=lichen, width=2)
    d.ellipse((cx - 64, cy - 30, cx + 64, cy + 30), fill=(116, 142, 88, 255))

    for i in range(8):
        a = i * math.tau / 8.0 + 0.25
        fx = round(cx + math.cos(a) * 46)
        fy = round(cy + math.sin(a) * 22)
        d.ellipse((fx - 6, fy - 4, fx + 6, fy + 4), fill=lichen, outline=STITCH, width=1)
        d.rectangle((fx - 1, fy - 1, fx + 1, fy + 1), fill=cream)

    for mx, my in [(cx - 18, cy + 2), (cx + 18, cy - 3)]:
        d.rectangle((mx - 3, my + 2, mx + 3, my + 10), fill=cream, outline=STITCH, width=1)
        d.pieslice((mx - 8, my - 7, mx + 8, my + 6), 180, 360, fill=clay, outline=EDGE, width=2)
        d.rectangle((mx - 3, my - 3, mx - 1, my - 1), fill=cream)
        d.rectangle((mx + 2, my - 2, mx + 4, my), fill=cream)
    return _finalize(im, 44)


def _build_starlight_loft() -> Image.Image:
    w, h = 216, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    slate = (74, 82, 112, 255)
    plum = (102, 86, 118, 255)
    brass = (214, 182, 106, 255)
    moon_c = (238, 224, 174, 255)

    d.ellipse((6, 6, w - 7, h - 7), fill=EDGE)
    d.ellipse((10, 10, w - 11, h - 11), fill=plum, outline=brass, width=3)
    d.ellipse((24, 19, w - 25, h - 20), fill=slate, outline=brass, width=2)

    for i in range(16):
        a = i * math.tau / 16.0
        bx = round(cx + math.cos(a) * 86)
        by = round(cy + math.sin(a) * 41)
        d.rectangle((bx - 2, by - 2, bx + 2, by + 2), fill=brass)

    d.ellipse((cx - 18, cy - 16, cx + 14, cy + 16), fill=moon_c, outline=STITCH, width=2)
    d.ellipse((cx - 6, cy - 16, cx + 18, cy + 11), fill=slate)
    for sx, sy, sr in [(60, 42, 5), (156, 46, 5), (70, 74, 4), (150, 76, 4), (cx + 16, cy + 2, 4)]:
        _draw_pixel_star(d, sx, sy, sr, brass, moon_c)
    return _finalize(im, 44)


def _build_cellar_woven() -> Image.Image:
    w, h = 212, 108
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    fringe = (218, 200, 166, 255)
    for y in range(12, h - 12, 6):
        d.rectangle((2, y, 10, y + 3), fill=fringe, outline=EDGE)
        d.rectangle((w - 11, y, w - 3, y + 3), fill=fringe, outline=EDGE)

    d.rounded_rectangle((8, 6, w - 9, h - 7), radius=5, fill=(132, 92, 60, 255), outline=EDGE, width=3)
    stripes = [
        (154, 86, 72, 255),
        (192, 148, 84, 255),
        (98, 122, 84, 255),
        (218, 200, 166, 255),
        (132, 92, 60, 255),
    ]
    px = im.load()
    for y in range(12, h - 12):
        for x in range(14, w - 14):
            band = (x - 14) // 12
            c = stripes[band % len(stripes)]
            if (x + y) % 5 == 0:
                px[x, y] = (max(0, c[0] - 18), max(0, c[1] - 16), max(0, c[2] - 14), 255)
            else:
                px[x, y] = c
    d.rounded_rectangle((12, 10, w - 13, h - 11), radius=3, outline=STITCH, width=2)
    return _finalize(im, 46)


def _build_greenhouse_botanical() -> Image.Image:
    w, h = 224, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    sage = (96, 128, 86, 255)
    moss = (134, 162, 106, 255)
    cream = (228, 220, 190, 255)
    berry = (176, 86, 82, 255)
    gold = (206, 174, 96, 255)

    d.ellipse((6, 6, w - 7, h - 7), fill=EDGE)
    d.ellipse((10, 10, w - 11, h - 11), fill=sage, outline=moss, width=3)
    d.ellipse((24, 18, w - 25, h - 19), fill=moss, outline=cream, width=2)
    d.ellipse((38, 26, w - 39, h - 27), fill=cream, outline=STITCH, width=2)

    px = im.load()
    for y in range(28, h - 28):
        for x in range(40, w - 40):
            if ((x - 40) / 72.0) ** 2 + ((y - 28) / 30.0) ** 2 <= 1.0:
                pass
            if math.hypot((x - cx) / 70.0, (y - cy) / 28.0) <= 0.96:
                if (x + y) % 16 < 2 or (x - y) % 16 < 2:
                    px[x, y] = moss

    for i in range(8):
        a = i * math.tau / 8.0
        bx = round(cx + math.cos(a) * 86)
        by = round(cy + math.sin(a) * 37)
        d.ellipse((bx - 5, by - 4, bx + 5, by + 4), fill=berry if i % 2 == 0 else gold, outline=EDGE, width=1)
    d.ellipse((cx - 16, cy - 11, cx + 16, cy + 11), fill=moss, outline=STITCH, width=2)
    d.ellipse((cx - 7, cy - 5, cx + 7, cy + 5), fill=gold, outline=EDGE, width=1)
    return _finalize(im, 44)


def _build_salon_ribbon() -> Image.Image:
    w, h = 224, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    rose_dk = (164, 98, 106, 255)
    rose_lt = (204, 148, 154, 255)
    cream = (234, 222, 198, 255)
    gold = (208, 174, 102, 255)

    d.ellipse((6, 6, w - 7, h - 7), fill=EDGE)
    d.ellipse((10, 10, w - 11, h - 11), fill=rose_dk, outline=cream, width=3)
    d.ellipse((24, 18, w - 25, h - 19), fill=cream, outline=gold, width=2)
    d.ellipse((34, 24, w - 35, h - 25), fill=rose_lt, outline=rose_dk, width=2)

    for i in range(16):
        a = i * math.tau / 16.0
        px_s = round(cx + math.cos(a) * 88)
        py_s = round(cy + math.sin(a) * 38)
        d.ellipse((px_s - 3, py_s - 3, px_s + 3, py_s + 3), fill=cream if i % 2 == 0 else gold, outline=STITCH, width=1)

    # Ribbon bow medallion at center
    d.polygon([(cx - 22, cy - 9), (cx - 4, cy), (cx - 22, cy + 9)], fill=cream, outline=STITCH)
    d.polygon([(cx + 22, cy - 9), (cx + 4, cy), (cx + 22, cy + 9)], fill=cream, outline=STITCH)
    d.ellipse((cx - 7, cy - 6, cx + 7, cy + 6), fill=gold, outline=EDGE, width=2)
    return _finalize(im, 44)


def _build_wigwam_spirit() -> Image.Image:
    w, h = 220, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    terra = (158, 86, 64, 255)
    ochre = (214, 176, 112, 255)
    cream = (230, 214, 180, 255)
    indigo = (74, 86, 116, 255)
    teal = (106, 160, 156, 255)

    for y in range(12, h - 12, 6):
        d.rectangle((2, y, 10, y + 3), fill=cream, outline=EDGE)
        d.rectangle((w - 11, y, w - 3, y + 3), fill=cream, outline=EDGE)

    d.rounded_rectangle((8, 5, w - 9, h - 6), radius=10, fill=terra, outline=EDGE, width=3)
    d.rounded_rectangle((16, 12, w - 17, h - 13), radius=8, fill=cream, outline=ochre, width=3)
    d.rounded_rectangle((28, 21, w - 29, h - 22), radius=5, fill=indigo, outline=terra, width=2)

    for dx in (-46, 0, 46):
        col = teal if dx != 0 else ochre
        d.polygon([(cx + dx, cy - 18), (cx + dx + 16, cy), (cx + dx, cy + 18), (cx + dx - 16, cy)], fill=col, outline=EDGE)
        d.polygon([(cx + dx, cy - 8), (cx + dx + 7, cy), (cx + dx, cy + 8), (cx + dx - 7, cy)], fill=cream)
    _draw_pixel_star(d, cx, cy, 4, ochre, cream)
    return _finalize(im, 44)


def _build_school_slate() -> Image.Image:
    w, h = 228, 116
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy = w // 2, h // 2

    forest = (84, 114, 86, 255)
    forest_lt = (102, 134, 102, 255)
    oak = (154, 104, 64, 255)
    parch = (228, 214, 180, 255)
    gold = (212, 174, 92, 255)

    d.rounded_rectangle((8, 5, w - 9, h - 6), radius=8, fill=oak, outline=EDGE, width=3)
    d.rounded_rectangle((16, 12, w - 17, h - 13), radius=6, fill=parch, outline=gold, width=2)
    d.rounded_rectangle((24, 19, w - 25, h - 20), radius=4, fill=forest, outline=STITCH, width=2)

    px = im.load()
    for y in range(22, h - 22):
        for x in range(27, w - 27):
            if (x - 27) % 18 == 0 or (y - 22) % 16 == 0:
                px[x, y] = forest_lt

    for sx, sy in [(21, 16), (w - 22, 16), (21, h - 17), (w - 22, h - 17)]:
        _draw_pixel_star(d, sx, sy, 3, gold, parch)

    # Open book crest at center
    d.rounded_rectangle((cx - 18, cy - 11, cx + 18, cy + 11), radius=3, fill=oak, outline=EDGE, width=2)
    d.rectangle((cx - 14, cy - 8, cx - 2, cy + 7), fill=parch)
    d.rectangle((cx + 2, cy - 8, cx + 14, cy + 7), fill=parch)
    d.line((cx, cy - 8, cx, cy + 8), fill=EDGE, width=2)
    return _finalize(im, 44)


def _check_straw_mat_coverage(fname: str, im: Image.Image) -> None:
    if fname == "rug_cellar_woven.png":
        return
    assert im.height == 44 and im.width <= 92, f"{fname} unexpected size {im.size}"
    px = im.load()
    cx, cy = im.width * 0.5, im.height * 0.5
    missing = []
    for y in range(im.height):
        for x in range(im.width):
            if ((x + 0.5 - cx) / 38.5) ** 2 + ((y + 0.5 - cy) / 20.5) ** 2 <= 1.0:
                if px[x, y][3] < 200:
                    missing.append((x, y, px[x, y][3]))
    assert not missing, f"{fname} exposes straw mat at {len(missing)} pixels, e.g. {missing[:5]}"


def main() -> None:
    specs = [
        ("rug_royal_palace.png", _build_royal_palace()),
        ("rug_nursery_cloud.png", _build_nursery_cloud()),
        ("rug_bakery_braided.png", _build_bakery_braided()),
        ("rug_herbalist_floral.png", _build_herbalist_floral()),
        ("rug_post_compass.png", _build_post_compass()),
        ("rug_pumpkin_autumn.png", _build_pumpkin_autumn()),
        ("rug_burrow_moss.png", _build_burrow_moss()),
        ("rug_starlight_loft.png", _build_starlight_loft()),
        ("rug_cellar_woven.png", _build_cellar_woven()),
        ("rug_greenhouse_botanical.png", _build_greenhouse_botanical()),
        ("rug_salon_ribbon.png", _build_salon_ribbon()),
        ("rug_wigwam_spirit.png", _build_wigwam_spirit()),
        ("rug_school_slate.png", _build_school_slate()),
    ]
    saved = []
    for fname, im in specs:
        _check_straw_mat_coverage(fname, im)
        out_path = INT_DIR / fname
        im.save(out_path)
        saved.append((fname, im))
        print(f"Saved {fname}: {im.size}")

    cell_w, cell_h = 128, 72
    cols = 4
    rows = (len(saved) + cols - 1) // cols
    sheet = Image.new("RGBA", (cell_w * cols + 16, cell_h * rows + 16), (44, 28, 18, 255))
    sd = ImageDraw.Draw(sheet)
    for idx, (_fname, im) in enumerate(saved):
        r, c = divmod(idx, cols)
        x0 = 8 + c * cell_w
        y0 = 8 + r * cell_h
        sd.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=(196, 134, 62, 255), outline=(120, 74, 32, 255))
        sheet.alpha_composite(im, (x0 + (cell_w - 4 - im.width) // 2, y0 + (cell_h - 4 - im.height) // 2))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 3, sheet.height * 3), Image.Resampling.NEAREST).save(CHECK_OUT)
    print("Saved rug check sheet:", CHECK_OUT)


if __name__ == "__main__":
    main()
