#!/usr/bin/env python3
"""Build 7 bespoke signature nest furniture sprites (3 extracted JPEGs + 4 crafted pixel props)."""

from __future__ import annotations

import math
import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from fix_portraits_and_buttons import _clean_box_downsample, _extract_white_clean
from pixelize_asset import strip_white_bg_and_holes

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
INT_DIR = PROJECT_ROOT / "assets/original/interior"
BRAIN_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244")
CHECK_PATH = BRAIN_DIR / "scratch/unique_furniture_check.png"

DOUGH_SRC = BRAIN_DIR / "bakers_kneading_table_sprite_1796570112088.jpg"
PARCEL_SRC = BRAIN_DIR / "mail_cabinet_sprite_v2_1796570117094.jpg"
HERB_SRC = BRAIN_DIR / "apothecary_drying_rack_stardew_1796570129170.jpg"


def _extract_open_furniture(src_path: Path, target_h: int) -> Image.Image:
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    padded = Image.new("RGBA", (w + 16, h + 16), (255, 255, 255, 255))
    padded.paste(im, (8, 8))
    clean = strip_white_bg_and_holes(padded, inner_min=242, inner_diff=12, min_hole_area=900)
    return _clean_box_downsample(clean, target_height=target_h)


def _crop_and_downsample(canvas: Image.Image, target_h: int) -> Image.Image:
    bbox = canvas.getbbox()
    cropped = canvas.crop(bbox) if bbox else canvas
    return _clean_box_downsample(cropped, target_height=target_h)


def _craft_royal_cushion_throne() -> Image.Image:
    """Cozy carved birchwood armchair with royal crown crest & plush indigo velvet cushion (2x -> 44h)."""
    im = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (54, 29, 16, 255)
    wood_dk = (128, 72, 34, 255)
    wood_md = (184, 114, 52, 255)
    wood_lt = (224, 162, 86, 255)
    gold_dk = (182, 124, 26, 255)
    gold_md = (238, 186, 56, 255)
    gold_lt = (255, 236, 134, 255)
    vel_dk = (34, 46, 98, 255)
    vel_md = (58, 78, 152, 255)
    vel_lt = (92, 120, 206, 255)
    cream_dk = (212, 198, 174, 255)
    cream_md = (248, 239, 218, 255)
    cream_lt = (255, 252, 242, 255)

    # Crown crest atop backrest
    d.polygon([(34, 22), (38, 10), (43, 16), (48, 6), (53, 16), (58, 10), (62, 22)], fill=gold_md, outline=ol)
    d.rectangle((36, 18, 60, 22), fill=gold_dk)
    d.rectangle((46, 10, 50, 18), fill=gold_lt)
    d.rectangle((37, 13, 39, 16), fill=gold_lt)
    d.rectangle((57, 13, 59, 16), fill=gold_lt)
    # Ruby jewel center
    d.rectangle((46, 18, 50, 20), fill=(214, 58, 78, 255))

    # Arched wooden backrest frame
    d.rounded_rectangle((22, 20, 74, 62), radius=10, fill=wood_md, outline=ol, width=2)
    d.rounded_rectangle((25, 22, 71, 56), radius=8, fill=wood_lt)
    d.rounded_rectangle((28, 25, 68, 56), radius=6, fill=wood_md)

    # Tufted royal-indigo backrest cushion
    d.rounded_rectangle((29, 27, 67, 56), radius=5, fill=vel_md, outline=ol, width=2)
    d.rounded_rectangle((31, 29, 65, 51), radius=4, fill=vel_lt)
    d.rectangle((32, 31, 64, 48), fill=vel_md)
    # Tuft buttons (gold)
    for tx, ty in [(38, 36), (56, 36), (47, 43)]:
        d.rectangle((tx, ty, tx + 2, ty + 2), fill=gold_md)

    # Cozy cream throw pillow leaning on backrest
    d.rounded_rectangle((36, 39, 60, 56), radius=5, fill=cream_md, outline=ol, width=2)
    d.rounded_rectangle((39, 41, 57, 52), radius=3, fill=cream_lt)
    d.line((40, 52, 56, 52), fill=cream_dk, width=2)

    # Front base apron & carved legs
    d.rectangle((22, 66, 74, 78), fill=wood_dk, outline=ol, width=2)
    d.rectangle((24, 68, 72, 74), fill=wood_md)
    for lx in (20, 66):
        d.rounded_rectangle((lx, 74, lx + 10, 86), radius=2, fill=wood_dk, outline=ol, width=2)
        d.rectangle((lx + 2, 76, lx + 7, 83), fill=wood_md)

    # Plush indigo seat cushion with gold trim & corner tassels
    d.rounded_rectangle((18, 50, 78, 70), radius=6, fill=vel_dk, outline=ol, width=2)
    d.rounded_rectangle((20, 51, 76, 65), radius=5, fill=vel_md)
    d.rounded_rectangle((23, 52, 73, 60), radius=4, fill=vel_lt)
    d.line((20, 64, 76, 64), fill=gold_md, width=2)
    # Gold corner tassels
    for tx in (21, 73):
        d.rectangle((tx - 1, 63, tx + 3, 71), fill=gold_md, outline=ol)
        d.rectangle((tx, 65, tx + 2, 70), fill=gold_lt)

    # Carved wooden armrests left & right
    for ax0, ax1 in ((14, 28), (68, 82)):
        d.rounded_rectangle((ax0, 42, ax1, 64), radius=4, fill=wood_md, outline=ol, width=2)
        d.rounded_rectangle((ax0 + 2, 44, ax1 - 2, 50), radius=2, fill=wood_lt)
        d.rectangle((ax0 + 3, 52, ax1 - 3, 62), fill=wood_dk)

    return _crop_and_downsample(im, 44)


def _craft_nursery_cradle_nest() -> Image.Image:
    """Wide wicker nursery cradle filled with pastel blankets & curved wooden mobile (2x -> 40h)."""
    im = Image.new("RGBA", (112, 92), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (54, 29, 16, 255)
    wick_dk = (146, 94, 44, 255)
    wick_md = (196, 138, 68, 255)
    wick_lt = (228, 182, 102, 255)
    pink_dk = (212, 136, 168, 255)
    pink_lt = (248, 192, 214, 255)
    sky_dk = (128, 178, 224, 255)
    sky_lt = (176, 222, 250, 255)
    cream = (255, 249, 232, 255)
    gold = (248, 206, 78, 255)

    # Rocking wooden skids underneath
    d.rounded_rectangle((20, 74, 92, 82), radius=4, fill=wick_dk, outline=ol, width=2)
    d.rectangle((26, 75, 86, 78), fill=wick_md)

    # Outer woven cradle rim & body
    d.ellipse((10, 38, 102, 78), fill=wick_dk, outline=ol, width=2)
    d.ellipse((12, 39, 100, 74), fill=wick_md)
    # Woven wicker stripes
    for wx in range(18, 96, 8):
        d.line((wx, 56, wx + 4, 70), fill=wick_dk, width=2)
        d.line((wx + 2, 54, wx + 6, 68), fill=wick_lt, width=1)

    # Inner cradle rim + soft pastel bedding
    d.ellipse((16, 42, 96, 66), fill=wick_lt, outline=ol, width=2)
    d.ellipse((20, 44, 92, 64), fill=cream)
    # Left sky-blue quilt + right blush-pink blanket
    d.pieslice((20, 44, 92, 66), 160, 340, fill=sky_lt, outline=sky_dk)
    d.pieslice((22, 46, 90, 66), 20, 175, fill=pink_lt, outline=pink_dk)
    # Cozy ruffled pillow with star badge
    d.rounded_rectangle((36, 44, 62, 58), radius=5, fill=cream, outline=ol, width=2)
    d.rectangle((47, 48, 51, 52), fill=gold)

    # Curved wooden mobile arch rising cleanly over cradle
    d.arc((36, 8, 102, 60), 205, 345, fill=ol, width=7)
    d.arc((36, 8, 102, 60), 205, 345, fill=wick_md, width=4)
    # Hanging strings + cloud, golden moon, tiny star
    # Left: tiny cream cloud
    d.line((42, 18, 42, 32), fill=ol, width=1)
    d.ellipse((35, 29, 45, 37), fill=cream, outline=ol, width=1)
    d.ellipse((41, 28, 50, 36), fill=cream, outline=ol, width=1)
    d.rectangle((38, 31, 47, 35), fill=cream)
    # Middle: golden crescent moon
    d.line((56, 12, 56, 26), fill=ol, width=1)
    d.ellipse((51, 24, 62, 35), fill=gold, outline=ol, width=1)
    # Right: pastel star charm
    d.line((70, 16, 70, 30), fill=ol, width=1)
    d.polygon([(70, 26), (72, 30), (76, 30), (73, 33), (74, 37), (70, 34), (66, 37), (67, 33), (64, 30), (68, 30)], fill=gold, outline=ol)

    return _crop_and_downsample(im, 40)


def _craft_pumpkin_tea_table() -> Image.Image:
    """Cozy carved autumn-wood round tea table with pumpkin teapot, candle & spiced muffins (2x -> 38h)."""
    im = Image.new("RGBA", (96, 84), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (54, 29, 16, 255)
    wood_dk = (122, 64, 30, 255)
    wood_md = (176, 102, 46, 255)
    wood_lt = (218, 148, 76, 255)
    doily = (250, 242, 222, 255)
    doily_sh = (224, 208, 178, 255)
    pump_dk = (176, 72, 20, 255)
    pump_md = (232, 114, 36, 255)
    pump_lt = (255, 168, 72, 255)
    vine = (78, 128, 46, 255)
    leaf_g = (236, 168, 44, 255)
    leaf_r = (206, 86, 40, 255)

    # Carved wooden table legs
    for lx in (22, 64):
        d.rounded_rectangle((lx, 56, lx + 10, 74), radius=2, fill=wood_dk, outline=ol, width=2)
        d.rectangle((lx + 2, 58, lx + 6, 70), fill=wood_md)
    d.rectangle((32, 58, 64, 64), fill=wood_dk, outline=ol, width=2)

    # Round table rim & top surface
    d.ellipse((12, 26, 84, 64), fill=wood_dk, outline=ol, width=2)
    d.ellipse((14, 26, 82, 58), fill=wood_md, outline=ol, width=2)
    d.ellipse((18, 29, 78, 54), fill=wood_lt)

    # Scalloped lace doily in center
    d.ellipse((24, 32, 72, 52), fill=doily_sh, outline=ol, width=1)
    d.ellipse((26, 33, 70, 50), fill=doily)

    # Scattered autumn leaves
    d.polygon([(23, 44), (27, 41), (30, 46), (25, 48)], fill=leaf_r, outline=ol)
    d.polygon([(64, 46), (69, 43), (72, 48), (66, 50)], fill=leaf_g, outline=ol)

    # Steaming orange pumpkin teapot on left-center
    # Vine spout & handle
    d.line((25, 36, 31, 40), fill=ol, width=5)
    d.line((26, 36, 31, 40), fill=vine, width=2)
    d.arc((43, 30, 53, 44), 270, 90, fill=ol, width=5)
    d.arc((43, 30, 53, 44), 270, 90, fill=vine, width=2)
    # Teapot belly
    d.ellipse((29, 26, 48, 45), fill=pump_md, outline=ol, width=2)
    d.arc((32, 28, 45, 43), 100, 260, fill=pump_lt, width=2)
    d.line((39, 27, 39, 44), fill=pump_dk, width=2)
    # Pumpkin lid & stem
    d.rectangle((37, 21, 41, 27), fill=vine, outline=ol, width=1)

    # Plate with 2 spiced berry muffins on right-front
    d.ellipse((48, 37, 68, 49), fill=(244, 244, 240, 255), outline=ol, width=1)
    for mx, my in ((52, 34), (59, 36)):
        d.rounded_rectangle((mx, my + 4, mx + 7, my + 10), radius=2, fill=(166, 108, 56, 255), outline=ol, width=1)
        d.ellipse((mx - 1, my, mx + 8, my + 7), fill=(214, 148, 72, 255), outline=ol, width=1)
        d.rectangle((mx + 2, my + 2, mx + 4, my + 4), fill=(178, 46, 68, 255))

    # Tiny glowing honey candle back-right
    d.rectangle((54, 22, 60, 32), fill=(252, 238, 198, 255), outline=ol, width=1)
    d.ellipse((55, 15, 59, 22), fill=(255, 224, 96, 255), outline=(228, 124, 34, 255))

    return _crop_and_downsample(im, 38)


def _craft_burrow_root_study() -> Image.Image:
    """Mossy twisted-tree-root woodland desk with open herbarium map, firefly jar & scrolls (2x -> 44h)."""
    im = Image.new("RGBA", (104, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (48, 28, 16, 255)
    bark_dk = (96, 60, 34, 255)
    bark_md = (142, 92, 50, 255)
    bark_lt = (182, 126, 70, 255)
    moss_dk = (56, 108, 44, 255)
    moss_md = (92, 154, 62, 255)
    moss_lt = (146, 206, 86, 255)
    parch = (250, 240, 210, 255)
    parch_sh = (220, 200, 162, 255)
    glow = (232, 255, 118, 255)
    brass = (228, 184, 64, 255)

    # Gnarled twisted root legs
    d.polygon([(18, 56), (32, 56), (26, 82), (14, 82)], fill=bark_dk, outline=ol)
    d.polygon([(72, 56), (86, 56), (90, 82), (76, 82)], fill=bark_dk, outline=ol)
    d.line((22, 58, 19, 80), fill=bark_md, width=4)
    d.line((78, 58, 82, 80), fill=bark_md, width=4)
    d.rectangle((28, 56, 76, 68), fill=bark_dk, outline=ol, width=2)

    # Organic live-edge tree-slab desktop
    d.rounded_rectangle((12, 34, 92, 60), radius=8, fill=bark_md, outline=ol, width=2)
    d.rounded_rectangle((15, 36, 89, 54), radius=6, fill=bark_lt)
    # Raised back root rim
    d.rounded_rectangle((16, 26, 88, 38), radius=6, fill=bark_dk, outline=ol, width=2)
    d.rounded_rectangle((18, 28, 86, 35), radius=4, fill=bark_md)

    # Lush emerald & chartreuse moss drapes on corners
    for mx, my, mr in [(14, 28, 9), (22, 34, 7), (78, 28, 9), (86, 38, 7), (16, 54, 6), (82, 60, 6)]:
        d.ellipse((mx - mr, my - mr + 2, mx + mr, my + mr), fill=moss_dk, outline=ol, width=1)
        d.ellipse((mx - mr + 2, my - mr + 3, mx + mr - 2, my + mr - 2), fill=moss_md)
        d.ellipse((mx - 3, my - 3, mx + 3, my + 2), fill=moss_lt)

    # Open woodland herbarium map in center of desk
    d.polygon([(30, 38), (62, 38), (64, 53), (28, 53)], fill=parch, outline=ol)
    d.line((32, 51, 61, 51), fill=parch_sh, width=2)
    # Green map path & compass squiggle
    d.line((35, 44, 44, 42, 52, 46, 58, 43), fill=moss_dk, width=2)
    d.rectangle((48, 41, 52, 45), fill=(196, 84, 58, 255))

    # Rolled forest scrolls on left
    for sy in (39, 44):
        d.rounded_rectangle((17, sy, 29, sy + 5), radius=2, fill=parch_sh, outline=ol, width=1)
        d.rectangle((22, sy, 24, sy + 5), fill=(154, 64, 48, 255))

    # Glowing firefly glass jar back-right
    d.rounded_rectangle((66, 20, 78, 38), radius=3, fill=(176, 232, 238, 255), outline=ol, width=2)
    d.rectangle((67, 17, 77, 21), fill=bark_dk, outline=ol, width=1)
    d.rectangle((68, 23, 76, 36), fill=(122, 188, 172, 255))
    # Tiny glowing fireflies
    for fx, fy in ((70, 26), (73, 30), (69, 32)):
        d.ellipse((fx - 1, fy - 1, fx + 2, fy + 2), fill=glow)

    # Brass magnifying glass resting right-front
    d.line((76, 48, 84, 54), fill=ol, width=5)
    d.line((76, 48, 84, 54), fill=bark_dk, width=3)
    d.ellipse((68, 40, 78, 50), fill=(214, 246, 255, 255), outline=brass, width=2)

    return _crop_and_downsample(im, 44)


def main() -> None:
    specs = [
        ("prop_bakery_dough_table.png", _extract_open_furniture(DOUGH_SRC, 38)),
        ("prop_post_parcel_shelves.png", _extract_white_clean(PARCEL_SRC, 46)),
        ("prop_herbalist_drying_rack.png", _extract_open_furniture(HERB_SRC, 46)),
        ("prop_royal_cushion_throne.png", _craft_royal_cushion_throne()),
        ("prop_nursery_cradle_nest.png", _craft_nursery_cradle_nest()),
        ("prop_pumpkin_tea_table.png", _craft_pumpkin_tea_table()),
        ("prop_burrow_root_study.png", _craft_burrow_root_study()),
    ]

    saved: list[tuple[str, Image.Image]] = []
    for fname, im in specs:
        out_path = INT_DIR / fname
        im.save(out_path)
        saved.append((fname, im))
        print(f"Saved {fname}: {im.size}")

    cell_w, cell_h = 64, 58
    sheet = Image.new("RGBA", (cell_w * len(saved) + 16, cell_h + 16), (62, 38, 24, 255))
    sd = ImageDraw.Draw(sheet)
    for idx, (_fname, im) in enumerate(saved):
        x0 = 8 + idx * cell_w
        y0 = 8
        sd.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=(196, 134, 62, 255), outline=(120, 74, 32, 255))
        px = x0 + (cell_w - 4 - im.width) // 2
        py = y0 + (cell_h - 4 - im.height) // 2
        sheet.alpha_composite(im, (px, py))

    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.Resampling.NEAREST).save(CHECK_PATH)
    print("Saved check sheet:", CHECK_PATH)


if __name__ == "__main__":
    main()
