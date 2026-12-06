#!/usr/bin/env python3
"""Crop and pixelize 3 scenic fairytale backgrounds for the Magic Mirror (Пухфликс)."""

from __future__ import annotations

from pathlib import Path
from PIL import Image

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
OUT_DIR = PROJECT_ROOT / "assets/original/puhflix"
BRAIN_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244")
CHECK_PATH = BRAIN_DIR / "scratch/puhflix_bgs_check.png"

TARGET_W = 230
TARGET_H = 120

SOURCES = [
    ("bg_ballet.png", BRAIN_DIR / "puhflix_bg_ballet_1796497323497.jpg"),
    ("bg_pond.png", BRAIN_DIR / "puhflix_bg_pond_v3_1796497356452.jpg"),
    ("bg_puhraoke.png", BRAIN_DIR / "puhflix_bg_puhraoke_1796497324669.jpg"),
]


def center_crop_aspect(im: Image.Image, target_w: int, target_h: int) -> Image.Image:
    """Center-crop image to exact target aspect ratio."""
    w, h = im.size
    target_ratio = target_w / target_h
    cur_ratio = w / h
    if cur_ratio > target_ratio:
        new_w = int(round(h * target_ratio))
        left = (w - new_w) // 2
        return im.crop((left, 0, left + new_w, h))
    new_h = int(round(w / target_ratio))
    top = (h - new_h) // 2
    return im.crop((0, top, w, top + new_h))


def pixelize_scene(src: Path, palette_colors: int = 56) -> Image.Image:
    """Downsample and quantize scenic background to crisp 16-bit pixel art."""
    im = Image.open(src).convert("RGB")
    cropped = center_crop_aspect(im, TARGET_W, TARGET_H)
    small = cropped.resize((TARGET_W, TARGET_H), Image.Resampling.BOX)
    quant = small.quantize(
        colors=palette_colors,
        method=Image.Quantize.MEDIANCUT,
        dither=Image.Dither.NONE,
    )
    return quant.convert("RGBA")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)

    sheet = Image.new("RGBA", (TARGET_W * 2, TARGET_H * 2 * len(SOURCES)), (0, 0, 0, 255))
    for idx, (out_name, src_path) in enumerate(SOURCES):
        px_im = pixelize_scene(src_path)
        out_path = OUT_DIR / out_name
        px_im.save(out_path)
        up = px_im.resize((TARGET_W * 2, TARGET_H * 2), Image.Resampling.NEAREST)
        sheet.paste(up, (0, idx * TARGET_H * 2))
        print(f"Saved {out_path} ({px_im.size[0]}x{px_im.size[1]})")

    sheet.save(CHECK_PATH)
    print(f"Saved visual verification sheet {CHECK_PATH} ({sheet.size[0]}x{sheet.size[1]})")


if __name__ == "__main__":
    main()
