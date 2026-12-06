#!/usr/bin/env python3
"""Render bespoke 320x224 pixel-art interior room bases matching each building's real shape and material."""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
INT_DIR = PROJECT_ROOT / "assets/original/interior"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/shaped_interiors_check.png"
)

W, H = 320, 224
OUTLINE = (44, 22, 10, 255)
OUTLINE_COOL = (38, 34, 44, 255)


def clamp_c(c: tuple[int, int, int], delta: int) -> tuple[int, int, int, int]:
    return (
        max(0, min(255, c[0] + delta)),
        max(0, min(255, c[1] + delta)),
        max(0, min(255, c[2] + delta)),
        255,
    )


def blend_rgb(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        int(round(a[0] + (b[0] - a[0]) * t)),
        int(round(a[1] + (b[1] - a[1]) * t)),
        int(round(a[2] + (b[2] - a[2]) * t)),
        255,
    )


def _rect_poly(x0: int, y0: int, x1: int, y1: int) -> list[tuple[int, int]]:
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def _oct_poly(x0: int, y0: int, x1: int, y1: int, bx: int, by: int) -> list[tuple[int, int]]:
    return [
        (x0 + bx, y0),
        (x1 - bx, y0),
        (x1, y0 + by),
        (x1, y1 - by),
        (x1 - bx, y1),
        (x0 + bx, y1),
        (x0, y1 - by),
        (x0, y0 + by),
    ]


def _ellipse_poly(cx: float, cy: float, rx: float, ry: float, n: int = 56) -> list[tuple[int, int]]:
    pts: list[tuple[int, int]] = []
    for i in range(n):
        ang = 2.0 * math.pi * i / n
        pts.append((int(round(cx + rx * math.cos(ang))), int(round(cy + ry * math.sin(ang)))))
    return pts


def _point_in_poly(x: float, y: float, poly: list[tuple[int, int]]) -> bool:
    inside = False
    n = len(poly)
    j = n - 1
    for i in range(n):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / ((yj - yi) or 1e-9) + xi):
            inside = not inside
        j = i
    return inside


def _draw_pixel_outline(im: Image.Image, outline_col: tuple[int, int, int, int] = OUTLINE) -> Image.Image:
    """Apply crisp 1px dark outline around opaque silhouette pixels."""
    out = im.copy()
    src_px = im.load()
    dst_px = out.load()
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if src_px[x, y][3] == 0:
                if (
                    src_px[x - 1, y][3] > 128
                    or src_px[x + 1, y][3] > 128
                    or src_px[x, y - 1][3] > 128
                    or src_px[x, y + 1][3] > 128
                ):
                    dst_px[x, y] = outline_col
    return out


def _draw_wood_planks(
    im: Image.Image,
    mask_poly: list[tuple[int, int]],
    base_col: tuple[int, int, int],
    seam_col: tuple[int, int, int],
    plank_h: int = 7,
    seed: int = 1,
    vertical: bool = False,
) -> None:
    rng = random.Random(seed)
    px = im.load()
    xs = [p[0] for p in mask_poly]
    ys = [p[1] for p in mask_poly]
    x0, x1 = max(0, min(xs)), min(W - 1, max(xs))
    y0, y1 = max(0, min(ys)), min(H - 1, max(ys))

    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not _point_in_poly(x + 0.5, y + 0.5, mask_poly):
                continue
            if vertical:
                idx = (x - x0) // plank_h
                pos = (x - x0) % plank_h
                offset = (idx * 17) % 34
                joint = ((y + offset) % 36 == 0)
                grain_hit = ((x * 3 + y) % 13 == 0 and rng.random() < 0.25)
            else:
                idx = (y - y0) // plank_h
                pos = (y - y0) % plank_h
                offset = (idx * 23) % 42
                joint = ((x + offset) % 44 == 0)
                grain_hit = ((y * 5 + x) % 15 == 0 and rng.random() < 0.25)

            tone = ((idx * 37 + seed * 11) % 7 - 3) * 3
            if pos == 0 or joint:
                px[x, y] = clamp_c(seam_col, 0)
            elif pos == 1:
                px[x, y] = clamp_c(base_col, tone + 8)
            else:
                d = tone + (-5 if grain_hit else (rng.randint(-2, 2)))
                px[x, y] = clamp_c(base_col, d)


def _draw_stone_tiles(
    im: Image.Image,
    mask_poly: list[tuple[int, int]],
    palettes: list[tuple[int, int, int]],
    mortar_col: tuple[int, int, int],
    tile_w: int = 14,
    tile_h: int = 10,
    seed: int = 7,
) -> None:
    rng = random.Random(seed)
    px = im.load()
    for y in range(20, H - 10):
        for x in range(20, W - 20):
            if not _point_in_poly(x + 0.5, y + 0.5, mask_poly):
                continue
            row = y // tile_h
            off = (row % 2) * (tile_w // 2)
            col = (x + off) // tile_w
            lx = (x + off) % tile_w
            ly = y % tile_h
            c = palettes[(row * 5 + col * 3 + seed) % len(palettes)]
            if lx == 0 or ly == 0:
                px[x, y] = clamp_c(mortar_col, 0)
            elif ly == 1 or lx == 1:
                px[x, y] = clamp_c(c, 12)
            elif ly == tile_h - 1 or lx == tile_w - 1:
                px[x, y] = clamp_c(c, -12)
            else:
                n = ((x * 73 + y * 37 + seed) % 5 - 2) * 2
                px[x, y] = clamp_c(c, n + (rng.randint(-2, 2)))


def _draw_plaster_brick_wall(
    im: Image.Image,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    base_col: tuple[int, int, int],
    line_col: tuple[int, int, int],
    courses: bool = True,
    seed: int = 3,
) -> None:
    rng = random.Random(seed)
    px = im.load()
    for y in range(y0, y1):
        for x in range(x0, x1):
            row = (y - y0) // 6
            off = (row % 2) * 7
            col = (x - x0 + off) // 14
            lx = (x - x0 + off) % 14
            ly = (y - y0) % 6
            shade = ((row * 3 + col * 7) % 3 - 1) * 3
            if courses and (ly == 0 or (lx == 0 and ((col + row) % 2 == 0))):
                px[x, y] = clamp_c(line_col, rng.randint(-3, 3))
            else:
                px[x, y] = clamp_c(base_col, shade + rng.randint(-2, 2))


def _apply_floor_lighting(
    im: Image.Image,
    floor_poly: list[tuple[int, int]],
    sun_centers: list[tuple[float, float, float, float]],
    ao_y_top: int = 82,
    ao_y_bot: int = 165,
    ao_x_left: int = 50,
    ao_x_right: int = 270,
) -> None:
    px = im.load()
    for y in range(ao_y_top, ao_y_bot + 3):
        for x in range(ao_x_left - 2, ao_x_right + 3):
            if not _point_in_poly(x + 0.5, y + 0.5, floor_poly):
                continue
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # Wall base ambient occlusion
            top_d = max(0, y - ao_y_top)
            bot_d = max(0, ao_y_bot - y)
            left_d = max(0, x - ao_x_left)
            right_d = max(0, ao_x_right - x)
            edge_d = min(top_d, bot_d + 2, left_d + 1, right_d + 1)
            ao = 1.0
            if top_d < 7:
                ao = min(ao, 0.78 + 0.22 * (top_d / 7.0))
            if edge_d < 5:
                ao = min(ao, 0.84 + 0.16 * (edge_d / 5.0))
            r = int(r * ao)
            g = int(g * ao)
            b = int(b * ao)
            # Soft warm window sunlight pools
            glow = 0.0
            for sx, sy, rx, ry in sun_centers:
                dd = ((x - sx) / rx) ** 2 + ((y - sy) / ry) ** 2
                if dd < 1.0:
                    glow = max(glow, (1.0 - dd) * 0.28)
            if glow > 0.0:
                r = min(255, int(r + (255 - r) * glow))
                g = min(255, int(g + (248 - g) * glow * 0.92))
                b = min(255, int(b + (205 - b) * glow * 0.65))
            px[x, y] = (r, g, b, a)


def _draw_arched_window(
    im: Image.Image,
    cx: int,
    cy_bot: int,
    w: int,
    h: int,
    frame_col: tuple[int, int, int],
    glass_top: tuple[int, int, int] = (242, 232, 168),
    glass_bot: tuple[int, int, int] = (255, 246, 204),
    curtain_col: tuple[int, int, int] | None = None,
) -> None:
    d = ImageDraw.Draw(im)
    x0, x1 = cx - w // 2, cx + w // 2
    y0 = cy_bot - h
    arch_r = w // 2
    # Outer wood frame
    d.rectangle((x0 - 2, y0 + arch_r - 2, x1 + 2, cy_bot + 2), fill=clamp_c(frame_col, -12), outline=OUTLINE)
    d.pieslice((x0 - 2, y0 - 2, x1 + 2, y0 + w + 2), 180, 360, fill=clamp_c(frame_col, 0), outline=OUTLINE)
    d.rectangle((x0 - 1, y0 + arch_r - 1, x1 + 1, cy_bot + 1), fill=clamp_c(frame_col, 14))
    # Glass interior
    px = im.load()
    for y in range(y0 + 1, cy_bot):
        t = (y - y0) / max(1.0, float(h))
        gc = blend_rgb(glass_top, glass_bot, t)
        for x in range(x0 + 2, x1 - 1):
            if y < y0 + arch_r:
                dx = x - cx
                dy = (y0 + arch_r) - y
                if dx * dx + dy * dy <= (arch_r - 2) * (arch_r - 2):
                    px[x, y] = gc
            else:
                px[x, y] = gc
    # Mullions
    d.line((cx, y0 + 2, cx, cy_bot - 1), fill=clamp_c(frame_col, -8), width=2)
    d.line((x0 + 2, y0 + arch_r + 1, x1 - 2, y0 + arch_r + 1), fill=clamp_c(frame_col, -8), width=2)
    # Optional curtains
    if curtain_col is not None:
        c_hi = clamp_c(curtain_col, 24)
        c_sh = clamp_c(curtain_col, -26)
        for side in (-1, 1):
            bx = x0 + 2 if side == -1 else x1 - 6
            d.rectangle((bx, y0 + 5, bx + 4, cy_bot - 2), fill=curtain_col)
            d.line((bx + (3 if side == -1 else 1), y0 + 5, bx + (3 if side == -1 else 1), cy_bot - 2), fill=c_sh)
            d.line((bx + (1 if side == -1 else 3), y0 + 6, bx + (1 if side == -1 else 3), cy_bot - 3), fill=c_hi)
    # Window sill
    d.rectangle((x0 - 3, cy_bot, x1 + 3, cy_bot + 3), fill=clamp_c(frame_col, 18), outline=OUTLINE)


def _draw_round_window(
    im: Image.Image,
    cx: int,
    cy: int,
    rad: int,
    frame_col: tuple[int, int, int],
    glass_col: tuple[int, int, int] = (252, 238, 178),
) -> None:
    d = ImageDraw.Draw(im)
    d.ellipse((cx - rad - 3, cy - rad - 3, cx + rad + 3, cy + rad + 3), fill=clamp_c(frame_col, 8), outline=OUTLINE)
    d.ellipse((cx - rad, cy - rad, cx + rad, cy + rad), fill=clamp_c(glass_col, 0), outline=clamp_c(frame_col, -16))
    d.ellipse((cx - rad + 3, cy - rad + 2, cx + rad - 4, cy + rad - 4), fill=clamp_c(glass_col, 14))
    d.line((cx, cy - rad + 1, cx, cy + rad - 1), fill=clamp_c(frame_col, -10), width=2)
    d.line((cx - rad + 1, cy, cx + rad - 1, cy), fill=clamp_c(frame_col, -10), width=2)


def _draw_square_window(
    im: Image.Image,
    cx: int,
    cy_bot: int,
    w: int,
    h: int,
    frame_col: tuple[int, int, int],
    glass_col: tuple[int, int, int] = (248, 236, 174),
) -> None:
    d = ImageDraw.Draw(im)
    x0, x1 = cx - w // 2, cx + w // 2
    y0 = cy_bot - h
    d.rectangle((x0 - 2, y0 - 2, x1 + 2, cy_bot + 2), fill=frame_col, outline=OUTLINE)
    d.rectangle((x0 + 1, y0 + 1, x1 - 1, cy_bot - 1), fill=glass_col)
    d.rectangle((x0 + 3, y0 + 3, x1 - 3, cy_bot - 5), fill=clamp_c(glass_col, 14))
    d.line((cx, y0 + 1, cx, cy_bot - 1), fill=clamp_c(frame_col, -12), width=2)
    mid_y = (y0 + cy_bot) // 2
    d.line((x0 + 1, mid_y, x1 - 1, mid_y), fill=clamp_c(frame_col, -12), width=2)
    d.rectangle((x0 - 3, cy_bot, x1 + 3, cy_bot + 3), fill=clamp_c(frame_col, 16), outline=OUTLINE)


def _draw_moss_and_leaves(im: Image.Image, bands: list[tuple[int, int, int]], seed: int = 9, flowers: bool = False) -> None:
    rng = random.Random(seed)
    d = ImageDraw.Draw(im)
    for x0, x1, y in bands:
        x = x0
        while x < x1:
            span = rng.randint(5, 11)
            th = rng.randint(2, 4)
            col = rng.choice([(92, 138, 46, 255), (114, 158, 54, 255), (76, 118, 38, 255)])
            d.ellipse((x, y - 1, min(x1, x + span), y + th), fill=col)
            if flowers and rng.random() < 0.35:
                fc = rng.choice([(242, 198, 212, 255), (250, 224, 126, 255), (174, 206, 245, 255)])
                d.point((x + span // 2, y + 1), fill=fc)
            x += span - 1


def _draw_doorway(
    im: Image.Image,
    arch_col: tuple[int, int, int],
    step_col: tuple[int, int, int],
    mat_col: tuple[int, int, int],
    is_stone_step: bool = False,
    is_curtain_flap: bool = False,
) -> None:
    d = ImageDraw.Draw(im)
    if is_curtain_flap:
        # Parted tipi canvas tent-flap opening (open passage x=145..175, curtains draped left & right)
        _draw_wood_planks(im, _rect_poly(143, 158, 177, 194), step_col, clamp_c(step_col, -26), plank_h=5, seed=35)
        # Left & right draped tent flaps tied back
        d.polygon([(134, 162), (160, 150), (154, 166), (144, 193), (134, 193)], fill=clamp_c(arch_col, 6), outline=OUTLINE)
        d.polygon([(186, 162), (160, 150), (166, 166), (176, 193), (186, 193)], fill=clamp_c(arch_col, -8), outline=OUTLINE)
        # Tied-back leather cord bands on the flaps
        d.rectangle((136, 176, 146, 179), fill=(122, 68, 34, 255), outline=OUTLINE)
        d.rectangle((174, 176, 184, 179), fill=(122, 68, 34, 255), outline=OUTLINE)
        # Outer woven threshold stoop & small Navajo mat
        d.rectangle((140, 192, 180, 213), fill=clamp_c(step_col, -6), outline=OUTLINE)
        d.rectangle((143, 195, 177, 209), fill=mat_col, outline=OUTLINE)
        d.rectangle((146, 197, 174, 207), fill=clamp_c(mat_col, 14))
        d.line((148, 200, 172, 200), fill=(70, 142, 144, 255))
        d.line((148, 204, 172, 204), fill=(188, 92, 52, 255))
        return

    # Outer threshold stoop y=191..214
    d.rectangle((137, 191, 183, 214), fill=clamp_c(step_col, 4 if is_stone_step else -4), outline=OUTLINE)
    if is_stone_step:
        d.rectangle((139, 193, 181, 211), fill=clamp_c(step_col, 14))
        d.line((158, 193, 158, 211), fill=clamp_c(step_col, -18))
    # Doormat
    d.rectangle((143, 195, 177, 209), fill=mat_col, outline=OUTLINE)
    d.rectangle((146, 197, 174, 207), fill=clamp_c(mat_col, 16))
    d.rectangle((149, 199, 171, 205), fill=clamp_c(mat_col, -10))

    # Arched wooden doorway top & jambs, then paint seamless walkable planks through arch
    d.pieslice((138, 148, 182, 184), 180, 360, fill=clamp_c(arch_col, 10), outline=OUTLINE)
    d.pieslice((143, 153, 177, 183), 180, 360, fill=clamp_c(step_col, 0), outline=OUTLINE)
    _draw_wood_planks(im, _rect_poly(144, 161, 176, 192), step_col, clamp_c(step_col, -26), plank_h=5, seed=33)
    d.rectangle((138, 166, 143, 192), fill=arch_col, outline=OUTLINE)
    d.rectangle((177, 166, 182, 192), fill=arch_col, outline=OUTLINE)
    # 1px warm bevel inside arch top
    d.arc((142, 152, 178, 182), 195, 345, fill=clamp_c(arch_col, 24))


def _draw_solid_front_wall(
    im: Image.Image,
    x0: int,
    x1: int,
    y0: int,
    y1: int,
    outer_col: tuple[int, int, int],
    trim_col: tuple[int, int, int],
    grain_seed: int = 12,
    is_plank: bool = True,
) -> None:
    d = ImageDraw.Draw(im)
    d.rectangle((x0, y0, x1, y1), fill=trim_col, outline=OUTLINE)
    if is_plank:
        _draw_wood_planks(im, _rect_poly(x0 + 2, y0 + 4, x1 - 2, y1 - 2), outer_col, clamp_c(outer_col, -28), plank_h=6, seed=grain_seed)
    else:
        _draw_plaster_brick_wall(im, x0 + 2, y0 + 4, x1 - 2, y1 - 2, outer_col, clamp_c(outer_col, -22), courses=True, seed=grain_seed)
    # Top wall coping & dark baseboard shadow
    d.rectangle((x0 + 1, y0 + 1, x1 - 1, y0 + 4), fill=clamp_c(trim_col, 16))
    d.line((x0 + 1, y0 + 5, x1 - 1, y0 + 5), fill=OUTLINE)
    d.line((x0 + 1, y1 - 1, x1 - 1, y1 - 1), fill=OUTLINE)


def _draw_rect_shell(
    wall_rim: tuple[int, int, int],
    side_wall: tuple[int, int, int],
    front_wall: tuple[int, int, int],
    back_base: tuple[int, int, int],
    back_line: tuple[int, int, int],
    floor_base: tuple[int, int, int],
    floor_seam: tuple[int, int, int],
    beam_col: tuple[int, int, int],
    courses_back: bool = True,
    seed: int = 1,
) -> tuple[Image.Image, list[tuple[int, int]]]:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Main crisp rectangular room exterior block: x=30..290, y=14..196
    d.rectangle((30, 14, 290, 196), fill=wall_rim, outline=OUTLINE)
    # Upper back wall top cap y=15..25
    d.rectangle((32, 16, 288, 25), fill=clamp_c(wall_rim, 14))
    # Back inner plaster/wood wall y=26..82
    _draw_plaster_brick_wall(im, 46, 26, 274, 82, back_base, back_line, courses=courses_back, seed=seed)
    # Wainscot / baseboard along back wall bottom y=75..82
    d.rectangle((46, 75, 274, 82), fill=beam_col, outline=OUTLINE)
    d.rectangle((47, 76, 273, 78), fill=clamp_c(beam_col, 16))

    # Left & right cutaway side walls (x=32..50, x=270..288) with rich timber grain & inner bevel
    _draw_wood_planks(im, _rect_poly(32, 24, 49, 174), side_wall, clamp_c(side_wall, -24), plank_h=5, seed=seed + 21, vertical=True)
    _draw_wood_planks(im, _rect_poly(271, 24, 288, 174), side_wall, clamp_c(side_wall, -24), plank_h=5, seed=seed + 22, vertical=True)
    d.rectangle((32, 24, 49, 174), outline=OUTLINE)
    d.rectangle((271, 24, 288, 174), outline=OUTLINE)
    # Inner bevel trim & wall edge highlight
    d.rectangle((46, 26, 49, 168), fill=clamp_c(beam_col, 10))
    d.rectangle((271, 26, 274, 168), fill=clamp_c(beam_col, 10))
    d.line((34, 24, 34, 168), fill=clamp_c(wall_rim, 22))
    d.line((286, 24, 286, 168), fill=clamp_c(wall_rim, 22))
    # Horizontal timber top cap bevel
    d.line((33, 17, 287, 17), fill=clamp_c(wall_rim, 28))
    # Corner timber posts with cap highlight
    d.rectangle((44, 24, 52, 82), fill=beam_col, outline=OUTLINE)
    d.rectangle((268, 24, 276, 82), fill=beam_col, outline=OUTLINE)
    d.line((46, 26, 46, 80), fill=clamp_c(beam_col, 18))
    d.line((270, 26, 270, 80), fill=clamp_c(beam_col, 18))

    # Front cutaway wall y=166..196
    d.rectangle((32, 166, 288, 195), fill=front_wall, outline=OUTLINE)
    d.rectangle((33, 167, 287, 171), fill=clamp_c(wall_rim, 16))
    d.line((32, 172, 288, 172), fill=OUTLINE)

    # Walkable rectangular plank floor x=50..270, y=82..166
    floor_poly = _rect_poly(50, 82, 270, 166)
    _draw_wood_planks(im, floor_poly, floor_base, floor_seam, plank_h=7, seed=seed + 10)
    return im, floor_poly


def build_school() -> Image.Image:
    im, floor_poly = _draw_rect_shell(
        wall_rim=(116, 70, 32),
        side_wall=(104, 62, 28),
        front_wall=(212, 196, 168),
        back_base=(238, 224, 196),
        back_line=(218, 200, 170),
        floor_base=(214, 152, 76),
        floor_seam=(176, 118, 52),
        beam_col=(118, 72, 34),
        courses_back=False,
        seed=101,
    )
    d = ImageDraw.Draw(im)
    # Half-timber framing beams on back plaster wall (like landmark_school_house.png)
    for bx in (72, 144, 172, 246):
        d.rectangle((bx, 26, bx + 4, 75), fill=(112, 66, 30, 255), outline=OUTLINE)
    d.rectangle((48, 26, 272, 31), fill=(112, 66, 30, 255), outline=OUTLINE)
    # Cross braces in center timber bay
    d.line((148, 31, 172, 74), fill=(102, 58, 26, 255), width=3)
    d.line((172, 31, 148, 74), fill=(102, 58, 26, 255), width=3)
    # Front cutaway timber posts matching exterior cottage
    _draw_solid_front_wall(im, 32, 288, 166, 195, (218, 204, 176), (112, 66, 30), grain_seed=102, is_plank=False)
    for bx in (52, 92, 224, 264):
        d.rectangle((bx, 171, bx + 5, 194), fill=(112, 66, 30, 255), outline=OUTLINE)
    # Left square leaded window + Right round timber window (matching exterior schoolhouse!)
    _draw_square_window(im, 108, 66, 34, 28, (112, 66, 30))
    _draw_round_window(im, 212, 52, 15, (112, 66, 30))
    # Grey cobblestone bottom plinth hint on front wall
    d.rectangle((32, 189, 288, 195), fill=(134, 132, 130, 255), outline=OUTLINE)
    # Sunlit floor glow + AO
    _apply_floor_lighting(im, floor_poly, [(108, 96, 30, 16), (212, 96, 30, 16)])
    # Doorway with grey stone step & cozy amber wood mat
    _draw_doorway(im, (124, 74, 34), (194, 140, 74), (168, 136, 98), is_stone_step=True)
    # Lush mossy rim along top roof beam
    _draw_moss_and_leaves(im, [(38, 128, 15), (188, 282, 15), (42, 74, 167), (242, 278, 167)], seed=105)
    return _draw_pixel_outline(im)


def build_salon() -> Image.Image:
    im, floor_poly = _draw_rect_shell(
        wall_rim=(156, 98, 48),
        side_wall=(144, 90, 44),
        front_wall=(236, 220, 198),
        back_base=(244, 232, 214),
        back_line=(224, 206, 184),
        floor_base=(228, 182, 122),
        floor_seam=(188, 144, 88),
        beam_col=(154, 98, 50),
        courses_back=True,
        seed=201,
    )
    d = ImageDraw.Draw(im)
    # Honey-oak pilasters + wainscoting detail
    for bx in (138, 178):
        d.rectangle((bx, 26, bx + 4, 75), fill=(154, 98, 50, 255), outline=OUTLINE)
    _draw_solid_front_wall(im, 32, 288, 166, 195, (238, 224, 204), (154, 98, 50), grain_seed=202, is_plank=False)
    for bx in (48, 94, 222, 268):
        d.rectangle((bx, 171, bx + 4, 194), fill=(154, 98, 50, 255))
    # Dusty-rose boutique windows on flat back wall
    _draw_arched_window(im, 102, 68, 32, 30, (150, 94, 48), curtain_col=(198, 124, 132))
    _draw_arched_window(im, 218, 68, 32, 30, (150, 94, 48), curtain_col=(198, 124, 132))
    _apply_floor_lighting(im, floor_poly, [(102, 98, 30, 18), (218, 98, 30, 18)])
    _draw_doorway(im, (154, 98, 50), (212, 168, 112), (192, 132, 138), is_stone_step=True)
    _draw_moss_and_leaves(im, [(40, 110, 15), (210, 280, 15)], seed=205, flowers=True)
    return _draw_pixel_outline(im)


def build_bakery(upper: bool = False) -> Image.Image:
    im, floor_poly = _draw_rect_shell(
        wall_rim=(112, 66, 30),
        side_wall=(94, 54, 24),
        front_wall=(122, 74, 34),
        back_base=(164, 104, 52),
        back_line=(124, 72, 32),
        floor_base=(210, 146, 68),
        floor_seam=(168, 108, 42),
        beam_col=(104, 60, 26),
        courses_back=False,
        seed=301,
    )
    # Replace back wall with vertical chestnut timber planks (carved stump log cabin feel)
    _draw_wood_planks(im, _rect_poly(48, 26, 272, 75), (168, 108, 54), (122, 72, 32), plank_h=8, seed=302, vertical=True)
    d = ImageDraw.Draw(im)
    d.rectangle((46, 75, 274, 82), fill=(104, 60, 26, 255), outline=OUTLINE)
    for bx in (44, 142, 174, 268):
        d.rectangle((bx, 24, bx + 6, 82), fill=(96, 54, 22, 255), outline=OUTLINE)
    _draw_solid_front_wall(im, 32, 288, 166, 195, (132, 80, 38), (94, 54, 24), grain_seed=304, is_plank=True)
    _draw_arched_window(im, 104, 67, 30, 30, (98, 56, 24))
    _draw_arched_window(im, 216, 67, 30, 30, (98, 56, 24))
    _apply_floor_lighting(im, floor_poly, [(104, 96, 28, 16), (216, 96, 28, 16)])
    if not upper:
        _draw_doorway(im, (112, 66, 30), (192, 134, 64), (186, 136, 68), is_stone_step=False)
    else:
        for bx in (96, 160, 224):
            d.rectangle((bx - 2, 171, bx + 2, 194), fill=(96, 54, 22, 255))
    _draw_moss_and_leaves(im, [(36, 106, 15), (206, 282, 15), (42, 76, 167)], seed=309)
    return _draw_pixel_outline(im)


def build_burrow(upper: bool = False) -> Image.Image:
    im, floor_poly = _draw_rect_shell(
        wall_rim=(102, 62, 28),
        side_wall=(94, 56, 24),
        front_wall=(186, 158, 118),
        back_base=(226, 204, 164),
        back_line=(194, 168, 126),
        floor_base=(198, 142, 78),
        floor_seam=(154, 106, 50),
        beam_col=(106, 64, 28),
        courses_back=False,
        seed=401,
    )
    _draw_wood_planks(im, _rect_poly(48, 26, 272, 75), (226, 204, 164), (190, 164, 120), plank_h=7, seed=402)
    d = ImageDraw.Draw(im)
    d.rectangle((46, 75, 274, 82), fill=(106, 64, 28, 255), outline=OUTLINE)
    for bx in (44, 144, 172, 268):
        d.rectangle((bx, 24, bx + 6, 82), fill=(98, 56, 24, 255), outline=OUTLINE)
    _draw_solid_front_wall(im, 32, 288, 166, 195, (212, 186, 144), (102, 62, 28), grain_seed=405, is_plank=True)
    # Round hobbit windows matching nest_burrow_low.png
    _draw_round_window(im, 104, 52, 15, (108, 64, 28))
    _draw_round_window(im, 216, 52, 15, (108, 64, 28))
    _apply_floor_lighting(im, floor_poly, [(104, 96, 30, 16), (216, 96, 30, 16)])
    if not upper:
        _draw_doorway(im, (112, 66, 30), (186, 132, 72), (126, 146, 74), is_stone_step=False)
    else:
        for bx in (92, 224):
            d.rectangle((bx - 2, 171, bx + 2, 194), fill=(98, 56, 24, 255))
    # Lush grassy roof-moss & tiny wildflowers along top of burrow cutaway
    _draw_moss_and_leaves(im, [(34, 286, 14), (40, 88, 167), (232, 280, 167)], seed=409, flowers=True)
    return _draw_pixel_outline(im)


def build_greenhouse() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    outer_poly = _oct_poly(32, 16, 288, 196, 44, 26)
    inner_poly = _oct_poly(50, 80, 270, 166, 24, 18)

    # 1. Outer stone masonry shell
    d.polygon(outer_poly, fill=(116, 118, 124, 255), outline=OUTLINE_COOL)
    _draw_stone_tiles(
        im,
        outer_poly,
        [(136, 138, 144), (118, 120, 128), (150, 152, 158)],
        (82, 84, 90),
        tile_w=12,
        tile_h=7,
        seed=501,
    )

    # 2. Inner upper glass conservatory walls & leaded oak ribs
    glass_wall_poly = [
        (76, 24), (244, 24), (274, 46), (274, 82), (46, 82), (46, 46)
    ]
    d.polygon(glass_wall_poly, fill=(194, 236, 238, 255), outline=OUTLINE_COOL)
    px = im.load()
    for y in range(25, 76):
        t = (y - 25) / 51.0
        for x in range(47, 273):
            if not _point_in_poly(x + 0.5, y + 0.5, glass_wall_poly):
                continue
            c = blend_rgb((228, 250, 250), (168, 224, 228), t)
            if ((x + y) % 19) in (0, 1):
                c = blend_rgb((252, 255, 255), (218, 248, 248), t * 0.5)
            px[x, y] = c
    # Glass mullions & arched conservatory ribs (central pier preserved cleanly behind wreath at x=142..178)
    for mx in (76, 108, 140, 180, 212, 244):
        d.line((mx, 25, mx, 74), fill=(96, 58, 30, 255), width=3)
    d.line((47, 45, 273, 45), fill=(96, 58, 30, 255), width=2)
    # Delicate gothic conservatory arches inside glass bays
    for bx in (76, 108, 180, 212):
        d.arc((bx + 2, 27, bx + 30, 56), 180, 360, fill=(108, 66, 34, 255), width=2)
    d.arc((48, 33, 74, 58), 190, 355, fill=(108, 66, 34, 255), width=2)
    d.arc((246, 33, 272, 58), 185, 350, fill=(108, 66, 34, 255), width=2)
    # Stone dado knee-wall below the glass panes y=72..82
    _draw_stone_tiles(
        im,
        [(46, 70), (274, 70), (274, 82), (46, 82)],
        [(142, 146, 150), (124, 128, 134), (156, 160, 164)],
        (84, 88, 94),
        tile_w=11,
        tile_h=5,
        seed=502,
    )

    # 3. Walkable octagonal limestone & soft terracotta conservatory tile floor
    _draw_stone_tiles(
        im,
        inner_poly,
        [(232, 222, 202), (222, 212, 192), (216, 192, 168), (236, 228, 208)],
        (166, 152, 134),
        tile_w=16,
        tile_h=11,
        seed=503,
    )

    # 4. Crisp top oak cornice & beveled conservatory mullions on octagonal rim
    d.line(outer_poly + [outer_poly[0]], fill=(104, 62, 30, 255), width=4)
    d.line(
        [(74, 24), (246, 24), (274, 46), (274, 148), (242, 168), (78, 168), (46, 148), (46, 46), (74, 24)],
        fill=(94, 56, 26, 255),
        width=2,
    )

    _apply_floor_lighting(im, inner_poly, [(106, 102, 34, 20), (214, 102, 34, 20)], ao_y_top=80, ao_y_bot=165, ao_x_left=52, ao_x_right=268)
    _draw_doorway(im, (112, 68, 32), (208, 198, 180), (124, 148, 86), is_stone_step=True)
    _draw_moss_and_leaves(im, [(68, 132, 19), (188, 252, 19), (38, 70, 40), (250, 282, 40)], seed=509, flowers=True)
    return _draw_pixel_outline(im, OUTLINE_COOL)


def build_wigwam() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    outer_ell = _ellipse_poly(160, 108, 130, 88)
    mid_wall = _ellipse_poly(160, 104, 122, 76)
    inner_ell = _ellipse_poly(160, 118, 104, 46)

    # 1. Cream-ochre canvas exterior ring
    d.polygon(outer_ell, fill=(212, 174, 114, 255), outline=OUTLINE)
    d.polygon(mid_wall, fill=(236, 202, 144, 255))

    # 2. Inner cream-ochre canvas wall shading + stitched seam ribs
    px = im.load()
    for y in range(22, 196):
        for x in range(32, 288):
            if not _point_in_poly(x + 0.5, y + 0.5, outer_ell):
                continue
            if _point_in_poly(x + 0.5, y + 0.5, inner_ell):
                continue
            t = max(0.0, min(1.0, (y - 26) / 70.0))
            base = (232, 196, 138) if y < 120 else (196, 152, 94)
            c = clamp_c(base, int((0.5 - t) * 14) + ((x * 13 + y * 7) % 5 - 2))
            px[x, y] = c

    # Woven turquoise-and-terracotta geometric diamond band across back inner canvas wall (y=46..55)
    for x in range(54, 266):
        dx = (x - 160) / 106.0
        if abs(dx) >= 1.0:
            continue
        band_y = int(round(52 - 12 * math.sqrt(max(0.0, 1.0 - dx * dx)) * 0.45))
        if band_y > 26:
            for dy in range(8):
                yy = band_y + dy
                if dy in (0, 7):
                    px[x, yy] = (146, 72, 42, 255)
                elif ((x + dy) % 6 == 0) or ((x - dy) % 6 == 0):
                    px[x, yy] = (64, 142, 142, 255)
                else:
                    px[x, yy] = (204, 98, 56, 255)

    # Birch wood tipi poles slanted neatly around the circular wall rim
    pole_angles = [math.pi * a / 180.0 for a in (192, 216, 240, 270, 300, 324, 348)]
    for ang in pole_angles:
        ox = int(round(160 + 131 * math.cos(ang)))
        oy = int(round(108 + 89 * math.sin(ang)))
        ix = int(round(160 + 102 * math.cos(ang)))
        iy = int(round(118 + 44 * math.sin(ang)))
        d.line((ox, oy, ix, iy), fill=(138, 92, 50, 255), width=4)
        d.line((ox, oy, ix, iy), fill=(224, 198, 156, 255), width=2)
        d.ellipse((ox - 2, oy - 2, ox + 2, oy + 2), fill=(114, 68, 34, 255), outline=OUTLINE)

    # Smooth warm packed-earth & smooth wood floor inside ellipse
    _draw_wood_planks(im, inner_ell, (206, 160, 104), (174, 128, 76), plank_h=8, seed=604)
    # Soft woven floor border outline inside floor perimeter
    d.arc((57, 73, 263, 163), 0, 360, fill=(144, 96, 52, 255), width=2)

    _apply_floor_lighting(im, inner_ell, [(126, 98, 28, 16), (194, 98, 28, 16)], ao_y_top=74, ao_y_bot=163, ao_x_left=56, ao_x_right=264)
    # Two small dreamcatcher/feather charms hanging at top poles
    for cx in (118, 202):
        d.line((cx, 24, cx, 36), fill=(112, 66, 30, 255))
        d.ellipse((cx - 4, 34, cx + 4, 42), fill=(76, 152, 154, 255), outline=OUTLINE)
    _draw_doorway(im, (218, 180, 120), (196, 150, 96), (176, 124, 78), is_curtain_flap=True)
    return _draw_pixel_outline(im)


def main() -> None:
    INT_DIR.mkdir(parents=True, exist_ok=True)
    specs = [
        ("cottage_rect_interior_base.png", build_school()),
        ("salon_rect_interior_base.png", build_salon()),
        ("bakery_rect_interior_base.png", build_bakery(upper=False)),
        ("bakery_rect_upper_base.png", build_bakery(upper=True)),
        ("burrow_rect_interior_base.png", build_burrow(upper=False)),
        ("burrow_rect_upper_base.png", build_burrow(upper=True)),
        ("greenhouse_interior_base.png", build_greenhouse()),
        ("wigwam_interior_base.png", build_wigwam()),
    ]
    sheet = Image.new("RGBA", (W * 2 + 12, H * 4 + 20), (22, 14, 10, 255))
    for i, (fname, img) in enumerate(specs):
        out_path = INT_DIR / fname
        img.save(out_path)
        print(f"Saved {out_path} ({img.size})")
        col = i % 2
        row = i // 2
        sheet.alpha_composite(img, (4 + col * (W + 4), 4 + row * (H + 4)))
    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST).save(CHECK_OUT)
    print(f"Saved contact sheet: {CHECK_OUT}")


if __name__ == "__main__":
    main()
