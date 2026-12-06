#!/usr/bin/env python3
"""Procedural pixel-art generator for multi-story woven Popushki nest-houses.

Generates two original canon-accurate buildings in assets/original/buildings/:
- nest_tower_3story.png (56x78): 3-story mossy wicker nest tower with ladders,
  balcony blossoms, glowing pearlescent windows, and hanging firefly lantern.
- nest_frost_2story.png (48x66): 2-story frosted-moss nest-house for Snezhik
  with icy-blue pearlescent window, little ladder, and crystal snowflake crest.
"""

from __future__ import annotations

import math
from pathlib import Path
from typing import Tuple
from PIL import Image


def sqrt_curve(t: float) -> float:
    return math.sqrt(max(0.0, 1.0 - (1.0 - t) ** 2.0))

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets" / "original" / "buildings"
OUT_DIR.mkdir(parents=True, exist_ok=True)

RGBA = Tuple[int, int, int, int]

# Shared warm Serene-Village-compatible palette
OL: RGBA = (69, 49, 39, 255)         # soft warm dark-brown outline
SHADOW: RGBA = (46, 62, 54, 82)      # soft ground shadow

TWIG_HI: RGBA = (196, 146, 94, 255)
TWIG_MD: RGBA = (164, 114, 68, 255)
TWIG_SH: RGBA = (128, 84, 50, 255)
TWIG_DK: RGBA = (96, 60, 38, 255)

MOSS_OL: RGBA = (48, 82, 54, 255)
MOSS_HI: RGBA = (154, 206, 108, 255)
MOSS_MD: RGBA = (114, 174, 84, 255)
MOSS_SH: RGBA = (78, 134, 68, 255)

FROST_OL: RGBA = (72, 102, 134, 255)
FROST_HI: RGBA = (242, 250, 255, 255)
FROST_MD: RGBA = (196, 228, 250, 255)
FROST_SH: RGBA = (138, 184, 222, 255)

DOOR_DK: RGBA = (54, 36, 30, 255)
DOOR_IN: RGBA = (82, 54, 44, 255)
STEP_WD: RGBA = (188, 148, 102, 255)

WARM_GLOW: RGBA = (255, 244, 198, 255)
WARM_MID: RGBA = (255, 210, 118, 255)
WARM_RIM: RGBA = (212, 152, 86, 255)

ICE_GLOW: RGBA = (232, 250, 255, 255)
ICE_MID: RGBA = (152, 220, 250, 255)
ICE_RIM: RGBA = (96, 156, 204, 255)

BLOSSOM_PK: RGBA = (246, 154, 178, 255)
BLOSSOM_YL: RGBA = (252, 228, 126, 255)
BLOSSOM_BL: RGBA = (146, 206, 252, 255)


def add_outline(img: Image.Image, ol_color: RGBA = OL) -> None:
    src = img.copy()
    spx = src.load()
    dpx = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if spx[x, y][3] == 0:
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if 0 <= nx < w and 0 <= ny < h and spx[nx, ny][3] > 200:
                        dpx[x, y] = ol_color
                        break


def paint_wicker_ellipse(
    img: Image.Image,
    cx: float,
    cy: float,
    rx: float,
    ry: float,
    y_min: int,
    y_max: int,
    trim_moss: bool = True,
) -> None:
    px = img.load()
    w, h = img.size
    for y in range(max(0, y_min), min(h, y_max)):
        for x in range(max(0, int(cx - rx - 1)), min(w, int(cx + rx + 2))):
            # Taper slightly inward toward top of each story
            t = (y - y_min) / max(1.0, float(y_max - y_min))
            cur_rx = rx * (0.94 + 0.06 * (1.0 - abs(t - 0.5) * 2.0))
            dx = (x - cx) / cur_rx
            if abs(dx) <= 1.0:
                # Curved lower belly or flat top rim
                dy_check = (y - cy) / ry
                if dy_check <= 1.0 and (y <= cy or (dx * dx + dy_check * dy_check) <= 1.15):
                    # Horizontal interlaced woven twig strands
                    row_group = y // 2
                    strand_pos = (x + (row_group % 2) * 3) % 6
                    is_seam = (y % 2 == 1) and strand_pos == 0
                    if y <= y_min + 1:
                        px[x, y] = TWIG_HI if strand_pos != 5 else TWIG_MD
                    elif abs(dx) > 0.74 or y >= y_max - 2:
                        px[x, y] = TWIG_DK if (is_seam or strand_pos == 5) else TWIG_SH
                    else:
                        if is_seam or strand_pos == 5:
                            px[x, y] = TWIG_SH
                        elif (x - cx) < -cur_rx * 0.15 and strand_pos in (1, 2):
                            px[x, y] = TWIG_HI
                        else:
                            px[x, y] = TWIG_MD
                    if trim_moss and y == y_min + 2 and ((x * 7 + y) % 5 == 0):
                        px[x, y] = MOSS_MD


def paint_dome_roof(
    img: Image.Image,
    cx: float,
    base_y: int,
    rx: float,
    height: int,
    c_hi: RGBA,
    c_md: RGBA,
    c_sh: RGBA,
    c_ol: RGBA,
) -> None:
    px = img.load()
    w, h = img.size
    top_y = base_y - height
    for y in range(max(1, top_y), min(h, base_y + 3)):
        t = min(1.0, max(0.0, (y - top_y) / max(1.0, float(height))))
        # Round mushroom/thatch dome curve (sqrt profile = plush rounded top!)
        half_w = rx * sqrt_curve(t) + (1.0 if t > 0.82 else 0.0)
        for x in range(max(1, int(cx - half_w - 1)), min(w - 1, int(cx + half_w + 2))):
            dist = abs(x - cx) / max(1.0, half_w)
            if dist <= 1.0:
                if y >= base_y and (x % 4 == 0):
                    continue
                if dist > 0.78 or y >= base_y - 1:
                    px[x, y] = c_sh
                elif (x - cx) < -half_w * 0.1 and t < 0.62:
                    px[x, y] = c_hi
                elif ((x // 4 + y // 3) % 4 == 0) and t < 0.6:
                    px[x, y] = c_hi
                else:
                    px[x, y] = c_md

    # Crisp roof outline pass (colored roof outline, never pure black)
    src = img.copy()
    spx = src.load()
    for y in range(max(0, top_y - 1), min(h, base_y + 4)):
        for x in range(max(0, int(cx - rx - 4)), min(w, int(cx + rx + 5))):
            if spx[x, y][3] == 0:
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if 0 <= nx < w and 0 <= ny < h and spx[nx, ny] in (c_hi, c_md, c_sh):
                        px[x, y] = c_ol
                        break


def paint_round_window(
    img: Image.Image, cx: int, cy: int, r: int, glow: RGBA, mid: RGBA, rim: RGBA
) -> None:
    px = img.load()
    for y in range(cy - r - 1, cy + r + 2):
        for x in range(cx - r - 1, cx + r + 2):
            d2 = (x - cx) ** 2 + (y - cy) ** 2
            if d2 <= r * r:
                px[x, y] = glow if (x <= cx and y <= cy) else mid
            elif d2 <= (r + 1.1) ** 2:
                px[x, y] = rim


def paint_arched_door(img: Image.Image, cx: int, bottom_y: int, half_w: int, height: int) -> None:
    px = img.load()
    top_y = bottom_y - height
    for y in range(top_y, bottom_y + 1):
        for x in range(cx - half_w - 1, cx + half_w + 2):
            dx = abs(x - cx) / max(1.0, float(half_w))
            is_arch = y < top_y + half_w
            inside = (dx * dx + ((y - (top_y + half_w)) / float(half_w)) ** 2 <= 1.0) if is_arch else (abs(x - cx) <= half_w)
            if inside:
                px[x, y] = DOOR_DK if (x < cx - 1 or y < top_y + 3) else DOOR_IN
    # Wooden twig frame around arch
    for y in range(top_y - 1, bottom_y + 1):
        px[cx - half_w - 1, y] = TWIG_HI
        px[cx + half_w + 1, y] = TWIG_DK
    # Cozy wooden doorstep
    for x in range(cx - half_w - 1, cx + half_w + 2):
        px[x, bottom_y + 1] = STEP_WD
        px[x, bottom_y + 2] = TWIG_SH


def paint_ladder(img: Image.Image, x_left: int, y_top: int, y_bot: int) -> None:
    px = img.load()
    for y in range(y_top, y_bot + 1):
        px[x_left, y] = OL
        px[x_left + 1, y] = STEP_WD
        px[x_left + 5, y] = OL
        px[x_left + 6, y] = STEP_WD
        if (y - y_top) % 3 == 1:
            for rx in range(x_left + 1, x_left + 6):
                px[rx, y] = TWIG_HI


def build_3story_tower() -> Image.Image:
    w, h = 56, 78
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    cx = 28

    # Ground shadow
    for y in range(69, 76):
        for x in range(6, 50):
            if ((x - cx) / 22.0) ** 2 + ((y - 72.5) / 3.2) ** 2 <= 1.0:
                px[x, y] = SHADOW

    # Floor 1 (y=52..72, wide woven pantry tier)
    paint_wicker_ellipse(img, cx, 62, 20.0, 11.0, 52, 72)
    paint_arched_door(img, cx - 3, 71, 4, 11)
    # Cozy little hanging lantern on right of porch
    px[cx + 5, 58] = OL
    px[cx + 5, 59] = WARM_RIM
    px[cx + 5, 60] = WARM_GLOW
    px[cx + 6, 60] = WARM_MID
    px[cx + 5, 61] = WARM_MID
    px[cx + 6, 61] = WARM_RIM

    # Floor 2 (y=35..53, mid living tier + balcony rail)
    paint_wicker_ellipse(img, cx, 44, 16.5, 9.0, 35, 53)
    paint_round_window(img, cx + 4, 43, 3, WARM_GLOW, WARM_MID, WARM_RIM)
    # Balcony twig railing + tiny blossoms
    for x in range(11, 46):
        px[x, 51] = TWIG_HI if x % 2 == 0 else TWIG_MD
        px[x, 52] = TWIG_DK
    for bx, col in ((14, BLOSSOM_PK), (20, BLOSSOM_YL), (37, BLOSSOM_PK), (42, BLOSSOM_YL)):
        px[bx, 50] = col
        px[bx + 1, 50] = col

    # Tiny wooden ladder connecting Floor 1 -> Floor 2 on the right
    paint_ladder(img, cx + 9, 51, 70)

    # Floor 3 (y=21..36, cozy upper bedroom turret)
    paint_wicker_ellipse(img, cx, 29, 12.5, 7.0, 22, 36)
    paint_round_window(img, cx + 2, 29, 2, WARM_GLOW, WARM_MID, WARM_RIM)
    paint_ladder(img, cx - 10, 34, 50)

    # Outlining wicker body cleanly before roof eaves sit over top
    add_outline(img, OL)

    # Lush overhanging emerald moss dome roof (crowning Floor 3)
    paint_dome_roof(img, cx, 23, 16.0, 15, MOSS_HI, MOSS_MD, MOSS_SH, MOSS_OL)

    # Cute twig finial + flowers on roof crest
    for y in range(3, 8):
        px[cx, y] = TWIG_MD
        px[cx - 1, y + 1] = TWIG_HI if y < 6 else MOSS_HI
    px[cx - 3, 14] = BLOSSOM_YL
    px[cx + 4, 17] = BLOSSOM_PK
    px[cx - 6, 21] = BLOSSOM_PK

    # Tiny moss eaves skirt over Floor 1->2 seam for extra charm
    for x in range(10, 46, 3):
        px[x, 53] = MOSS_MD
        px[x + 1, 53] = MOSS_SH

    return img


def build_2story_frost_nest() -> Image.Image:
    w, h = 48, 66
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    cx = 24

    # Ground shadow
    for y in range(57, 64):
        for x in range(6, 42):
            if ((x - cx) / 18.0) ** 2 + ((y - 60.5) / 3.0) ** 2 <= 1.0:
                px[x, y] = SHADOW

    # Floor 1 (y=40..60)
    paint_wicker_ellipse(img, cx, 50, 16.5, 10.0, 40, 60, trim_moss=False)
    paint_arched_door(img, cx - 2, 59, 3, 9)

    # Floor 2 (y=25..41)
    paint_wicker_ellipse(img, cx, 33, 13.5, 8.0, 25, 41, trim_moss=False)
    paint_round_window(img, cx - 2, 32, 3, ICE_GLOW, ICE_MID, ICE_RIM)

    # Balcony trim + wooden ladder
    for x in range(10, 39):
        px[x, 39] = TWIG_HI if x % 2 == 0 else TWIG_MD
        px[x, 40] = TWIG_DK
    for bx in (13, 18, 33):
        px[bx, 38] = BLOSSOM_BL
        px[bx + 1, 38] = FROST_HI

    paint_ladder(img, cx + 6, 39, 58)
    add_outline(img, OL)

    # Frosted-snow dome roof with icy-blue rim
    paint_dome_roof(img, cx, 26, 16.0, 14, FROST_HI, FROST_MD, FROST_SH, FROST_OL)

    # Tiny glowing crystal snowflake crest on roof peak!
    for dx, dy, c in [
        (0, -3, ICE_MID), (0, -2, ICE_GLOW), (0, -1, ICE_GLOW), (0, 0, ICE_MID),
        (-2, -2, ICE_MID), (2, -2, ICE_MID), (-1, -2, ICE_GLOW), (1, -2, ICE_GLOW),
    ]:
        px[cx + dx, 10 + dy] = c

    return img


def main() -> None:
    t3 = build_3story_tower()
    t2 = build_2story_frost_nest()
    t3.save(OUT_DIR / "nest_tower_3story.png")
    t2.save(OUT_DIR / "nest_frost_2story.png")

    # Save 4x inspection sheet to scratch
    scratch = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch")
    scratch.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (500, 360), (144, 198, 118, 255))
    sheet.paste(t3.resize((t3.width * 4, t3.height * 4), Image.NEAREST), (20, 20), t3.resize((t3.width * 4, t3.height * 4), Image.NEAREST))
    sheet.paste(t2.resize((t2.width * 4, t2.height * 4), Image.NEAREST), (275, 48), t2.resize((t2.width * 4, t2.height * 4), Image.NEAREST))
    sheet.save(scratch / "nests_preview_4x.png")
    print("Built multi-story nests:", t3.size, t2.size)


if __name__ == "__main__":
    main()
