#!/usr/bin/env python3
"""Slice and pixelize 6 fairytale Popuhovo village props from the 3x2 AI sheet."""

from __future__ import annotations
import sys
from pathlib import Path
from PIL import Image

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from build_bushes import slice_grid_3x2  # noqa: E402
from pixelize_asset import (  # noqa: E402
    OUT_DIR,
    downscale_pixel_art,
    recolor_popushok_preview,
    strip_white_bg_and_holes,
)

VILLAGE_DIR = OUT_DIR / "village"
PROPS_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/woodland_village_props_sheet_v3_1796408730569.jpg"
)
PREVIEW_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/village_props_check.png"
)


def extract_village_props() -> dict[str, Image.Image]:
    VILLAGE_DIR.mkdir(parents=True, exist_ok=True)
    grid = slice_grid_3x2(PROPS_SRC)

    specs = [
        ("village_wash_tub", grid[0][0], 38, 36),
        ("barter_stump_pie", grid[0][1], 30, 36),
        ("lantern_post", grid[0][2], 48, 32),
        ("street_signpost", grid[1][0], 34, 30),
        ("wicker_fence", grid[1][1], 22, 30),
        ("village_campfire", grid[1][2], 34, 36),
    ]

    extracted: dict[str, Image.Image] = {}
    for stem, cell, target_h, ncol in specs:
        cleaned = strip_white_bg_and_holes(
            cell, inner_min=244, inner_diff=10, min_hole_area=20
        )
        spr = downscale_pixel_art(cleaned, target_height=target_h, num_colors=ncol)
        out_path = VILLAGE_DIR / f"{stem}.png"
        spr.save(out_path)
        extracted[stem] = spr
        print(f"  -> {out_path} {spr.size}")
    return extracted


def render_preview(extracted: dict[str, Image.Image]) -> None:
    meadow = Image.open(OUT_DIR / "glade_meadow_tiles.png").convert("RGBA")
    order = [
        "village_wash_tub",
        "barter_stump_pie",
        "lantern_post",
        "street_signpost",
        "wicker_fence",
        "village_campfire",
    ]
    w = 340
    h = 96
    canvas = Image.new("RGBA", (w, h), (103, 168, 56, 255))
    for gy in range(0, h, meadow.height):
        for gx in range(0, w, meadow.width):
            canvas.paste(meadow, (gx, gy))

    base_y = 66
    cx = 32
    for key in order:
        spr = extracted[key]
        canvas.alpha_composite(spr, (cx - spr.width // 2, base_y - spr.height))
        cx += 50

    royal_pal = {
        (255, 255, 255): (42, 43, 51),
        (216, 224, 240): (28, 29, 37),
        (168, 200, 248): (92, 95, 110),
        (64, 168, 248): (245, 185, 58),
    }
    royal = recolor_popushok_preview(royal_pal, "crown_gold")
    canvas.alpha_composite(royal, (w // 2 - 16, h - 32))

    PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
    canvas.resize((w * 2, h * 2), Image.Resampling.NEAREST).save(PREVIEW_OUT)
    print(f"Saved 2x village props preview: {PREVIEW_OUT}")


def main() -> None:
    print("Extracting 6 fairytale Popuhovo village props...")
    extracted = extract_village_props()
    render_preview(extracted)


if __name__ == "__main__":
    main()
