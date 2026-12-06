#!/usr/bin/env python3
"""Pixelize the 4 new iconic Popuhovo outdoor landmarks and verify on meadow tiles."""

from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from fix_portraits_and_buttons import _clean_box_downsample, _extract_white_clean
from pixelize_asset import strip_white_bg_and_holes

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
VILLAGE_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest/village"
MEADOW_TILE = PROJECT_ROOT / "assets/placeholder/glade_nest/glade_meadow_tiles.png"
BRAIN_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244")
CHECK_PATH = BRAIN_DIR / "scratch/new_landmarks_check.png"

LANDMARKS = [
    ("landmark_school_class.png", BRAIN_DIR / "landmark_school_class_1796501505261.jpg", 76, True),
    ("landmark_puhdyuna_sandbox.png", BRAIN_DIR / "landmark_puhdyuna_sandbox_1796501516890.jpg", 68, True),
    ("landmark_hot_spring.png", BRAIN_DIR / "landmark_hot_spring_1796501521570.jpg", 74, True),
    ("landmark_greenhouse.png", BRAIN_DIR / "landmark_greenhouse_1796501500883.jpg", 88, False),
]


def _extract_with_holes(src_path: Path, target_h: int) -> Image.Image:
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    padded = Image.new("RGBA", (w + 16, h + 16), (255, 255, 255, 255))
    padded.paste(im, (8, 8))
    clean = strip_white_bg_and_holes(padded, inner_min=234, inner_diff=20, min_hole_area=6)
    return _clean_box_downsample(clean, target_height=target_h)


def main() -> None:
    VILLAGE_DIR.mkdir(parents=True, exist_ok=True)
    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)

    loaded: list[tuple[str, Image.Image]] = []
    for fname, src, th, punch_holes in LANDMARKS:
        im = _extract_with_holes(src, th) if punch_holes else _extract_white_clean(src, target_h=th)
        im.save(VILLAGE_DIR / fname)
        loaded.append((fname, im))
        print(f"Saved {fname}: {im.size}")

    # Build 2x check sheet on actual Popuhovo meadow background
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    cols, rows = 2, 2
    cell_w, cell_h = 160, 128
    sheet = Image.new("RGBA", (cols * cell_w, rows * cell_h))
    for ty in range(0, sheet.height, meadow.height):
        for tx in range(0, sheet.width, meadow.width):
            sheet.alpha_composite(meadow, (tx, ty))

    # Also composite a 32x32 player popushok beside each landmark for scale check
    baby_path = PROJECT_ROOT / "assets/placeholder/popushki/player_baby.png"
    baby = None
    if baby_path.exists():
        b_im = Image.open(baby_path).convert("RGBA")
        baby = b_im.crop((0, 0, b_im.width // 4, b_im.height))

    d = ImageDraw.Draw(sheet)
    for idx, (fname, im) in enumerate(loaded):
        cx = (idx % cols) * cell_w
        cy = (idx // cols) * cell_h
        d.rectangle((cx, cy, cx + cell_w - 1, cy + cell_h - 1), outline=(42, 74, 34, 180), width=1)
        px = cx + (cell_w - im.width) // 2
        py = cy + cell_h - 18 - im.height
        sheet.alpha_composite(im, (px, py))
        if baby is not None:
            sheet.alpha_composite(baby, (cx + 10, cy + cell_h - 18 - baby.height))

    sheet2x = sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST)
    sheet2x.save(CHECK_PATH)
    print("Saved 2x landmarks check:", CHECK_PATH)


if __name__ == "__main__":
    main()
