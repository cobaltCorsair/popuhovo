#!/usr/bin/env python3
"""Slice and pixelize 21 Popuhovo macro-scale bush & flora species (30 crisp 1:1 sprites)."""

from __future__ import annotations
import sys
from pathlib import Path
from PIL import Image

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from pixelize_asset import (  # noqa: E402
    OUT_DIR,
    _find_gutter_mid,
    downscale_pixel_art,
    recolor_popushok_preview,
    strip_white_bg_and_holes,
)

BUSHES_DIR = OUT_DIR / "bushes"
LINEUP_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/bushes_lineup_check.png"
)

SHEET_A = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/berry_bushes_sheet_v2_1796407099044.jpg"
)
SHEET_B = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/forage_bushes_sheet_1796407081402.jpg"
)
SHEET_C = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/popuhovo_bushes_sheet_1796407093612.jpg"
)
SHEET_D = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/berry_bushes_sheet_fixed_1796408257849.jpg"
)
SHEET_E = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/macro_flora_sprites_sheet_1796408242267.jpg"
)


def slice_grid_3x2(sheet_path: Path) -> list[list[Image.Image]]:
    """Find white gutters and slice a 3x2 sheet cleanly into rows[2][3]."""
    sheet = Image.open(sheet_path).convert("RGB")
    w, h = sheet.size
    px = sheet.load()

    col_nonwhite = [0] * w
    row_nonwhite = [0] * h
    for y in range(h):
        rn = 0
        for x in range(w):
            r, g, b = px[x, y]
            if min(r, g, b) < 236 or (max(r, g, b) - min(r, g, b)) > 16:
                rn += 1
                col_nonwhite[x] += 1
        row_nonwhite[y] = rn

    x1 = _find_gutter_mid(col_nonwhite, 1.0 / 3.0)
    x2 = _find_gutter_mid(col_nonwhite, 2.0 / 3.0)
    y1 = _find_gutter_mid(row_nonwhite, 0.5)

    xs = [0, x1, x2, w]
    ys = [0, y1, h]
    return [
        [sheet.crop((xs[c], ys[r], xs[c + 1], ys[r + 1])) for c in range(3)]
        for r in range(2)
    ]


def extract_bushes() -> dict[str, Image.Image]:
    BUSHES_DIR.mkdir(parents=True, exist_ok=True)
    grid_a = slice_grid_3x2(SHEET_A)
    grid_b = slice_grid_3x2(SHEET_B)
    grid_c = slice_grid_3x2(SHEET_C)
    grid_d = slice_grid_3x2(SHEET_D)
    grid_e = slice_grid_3x2(SHEET_E)

    # (filename_stem, cell_image, target_height, num_colors, inner_min, inner_diff)
    # Scaled for half-palm Popushki (~22 px body): bushes tower 30..62 px with juicy readable berries.
    specs = [
        ("bush_strawberry_full", grid_a[0][2], 30, 36, 246, 8),
        ("bush_strawberry_empty", grid_a[1][2], 30, 32, 246, 8),
        ("bush_cranberry_full", grid_b[0][1], 32, 34, 246, 8),
        ("bush_cranberry_empty", grid_b[1][1], 32, 30, 246, 8),
        ("bush_lingonberry_full", grid_d[0][1], 36, 36, 246, 8),
        ("bush_lingonberry_empty", grid_d[1][1], 36, 32, 246, 8),
        ("bush_cloudberry_full", grid_a[0][0], 40, 38, 246, 8),
        ("bush_cloudberry_empty", grid_a[1][0], 40, 32, 246, 8),
        ("bush_blueberry_full", grid_a[0][1], 44, 38, 246, 8),
        ("bush_blueberry_empty", grid_a[1][1], 44, 34, 246, 8),
        ("bush_pea_full", grid_b[0][2], 44, 36, 246, 8),
        ("bush_pea_empty", grid_b[1][2], 44, 32, 246, 8),
        ("bush_gooseberry_full", grid_d[0][2], 46, 38, 246, 8),
        ("bush_gooseberry_empty", grid_d[1][2], 46, 34, 246, 8),
        ("bush_currant_full", grid_d[0][0], 48, 38, 246, 8),
        ("bush_currant_empty", grid_d[1][0], 48, 34, 246, 8),
        ("bush_raspberry_full", grid_b[0][0], 56, 38, 246, 8),
        ("bush_raspberry_empty", grid_b[1][0], 56, 34, 246, 8),
        ("bush_herbs_mint", grid_c[0][1], 34, 40, 246, 8),
        ("bush_clover_bluebells", grid_e[1][2], 34, 38, 249, 5),
        ("bush_bog_mushrooms", grid_c[1][2], 38, 40, 246, 8),
        ("bush_burdock_leaves", grid_e[1][0], 44, 36, 249, 5),
        ("bush_giant_fern", grid_e[0][0], 48, 36, 249, 5),
        ("bush_bramble", grid_c[1][1], 50, 38, 246, 8),
        ("bush_rosehip", grid_c[0][2], 52, 42, 246, 8),
        ("bush_hazelnut", grid_c[1][0], 54, 38, 246, 8),
        ("bush_sea_buckthorn", grid_e[1][1], 56, 40, 249, 5),
        ("bush_white_blossom_shrub", grid_e[0][2], 56, 42, 249, 5),
        ("bush_bog_cotton_reeds", grid_e[0][1], 58, 38, 249, 5),
        ("bush_lilac", grid_c[0][0], 62, 40, 246, 8),
    ]

    extracted: dict[str, Image.Image] = {}
    for stem, cell, target_h, ncol, imin, idiff in specs:
        cleaned = strip_white_bg_and_holes(
            cell, inner_min=imin, inner_diff=idiff, min_hole_area=40
        )
        spr = downscale_pixel_art(cleaned, target_height=target_h, num_colors=ncol)
        out_path = BUSHES_DIR / f"{stem}.png"
        spr.save(out_path)
        extracted[stem] = spr
        print(f"  -> {out_path} {spr.size}")
    return extracted


def render_showcase(extracted: dict[str, Image.Image]) -> None:
    meadow = Image.open(OUT_DIR / "glade_meadow_tiles.png").convert("RGBA")

    harvest_keys = [
        "strawberry",
        "cranberry",
        "lingonberry",
        "cloudberry",
        "blueberry",
        "pea",
        "gooseberry",
        "currant",
        "raspberry",
    ]
    row_keys = [
        [f"bush_{k}_full" for k in harvest_keys],
        [f"bush_{k}_empty" for k in harvest_keys],
        [
            "bush_herbs_mint",
            "bush_clover_bluebells",
            "bush_bog_mushrooms",
            "bush_burdock_leaves",
            "bush_giant_fern",
            "bush_bramble",
        ],
        [
            "bush_rosehip",
            "bush_hazelnut",
            "bush_sea_buckthorn",
            "bush_white_blossom_shrub",
            "bush_bog_cotton_reeds",
            "bush_lilac",
        ],
    ]

    col_w_9 = 64
    w = 24 * 2 + col_w_9 * 9
    row_baselines = [78, 148, 214, 290]
    h = 330

    canvas = Image.new("RGBA", (w, h), (103, 168, 56, 255))
    for gy in range(0, h, meadow.height):
        for gx in range(0, w, meadow.width):
            canvas.paste(meadow, (gx, gy))

    for r_idx, keys in enumerate(row_keys):
        base_y = row_baselines[r_idx]
        ncols = len(keys)
        cw = (w - 48) // ncols
        for c_idx, key in enumerate(keys):
            spr = extracted[key]
            cx = 24 + c_idx * cw + cw // 2
            canvas.alpha_composite(spr, (cx - spr.width // 2, base_y - spr.height))

    # Place Royal Popushok beside the macro flora row so half-palm scale pops clearly
    royal_pal = {
        (255, 255, 255): (42, 43, 51),
        (216, 224, 240): (28, 29, 37),
        (168, 200, 248): (92, 95, 110),
        (64, 168, 248): (245, 185, 58),
    }
    royal = recolor_popushok_preview(royal_pal, "crown_gold")
    canvas.alpha_composite(royal, (w // 2 - 16, h - 34))

    showcase = canvas.resize((w * 2, h * 2), Image.Resampling.NEAREST)
    showcase.save(LINEUP_OUT)
    print(f"Saved 2x macro bushes showcase: {LINEUP_OUT} {showcase.size}")


def main() -> None:
    print("Extracting 30 macro-scale Popuhovo bush & flora sprites from 5 AI sheets...")
    extracted = extract_bushes()
    render_showcase(extracted)


if __name__ == "__main__":
    main()
