#!/usr/bin/env python3
"""Generate 2-frame curled-up sleeping sprite (popushok_sleep_32x32.png) using semantic keys."""

from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from build_sprites import KEY_PALETTE

ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
SPRITE_OUT = ROOT / "assets/original/sprites/popushok_sleep_32x32.png"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/popushok_sleep_check.png"
)

# 32x32 asymmetrical curled-up sleeping Popushok (head nestled toward center-left,
# wing folded neatly, fluffy tail wrapped along bottom covering tucked paws).
SLEEP_EXHALE = [
    "................................",  # 00
    "................................",  # 01
    "................................",  # 02
    "................................",  # 03
    "................................",  # 04
    "................................",  # 05
    "................................",  # 06
    "................................",  # 07
    "................................",  # 08
    "................................",  # 09
    "................................",  # 10
    "........OO...........OO.........",  # 11
    ".......OIHO.........OIHO........",  # 12
    "......OHIIHOOOOOOOOOHIIHO.......",  # 13
    "......OHHHHHHHHHHHHHHHHHO.......",  # 14
    ".....OHHHHHHHHHHHHHHHHHHHO......",  # 15
    "....OHHHHHHHHHHHHHHHHHHHHMO.....",  # 16
    "...uuOHHHHHHHHHHHHHHHHHMMMO.....",  # 17
    "..uwwOHHUHHHUHHUHHHUHHMMMSO.....",  # 18
    "..uwvOHCCUUUMNMMUUUMCMMSSO......",  # 19
    "..uvvOHMMMMMMMMMMMMMSSSSO.......",  # 20
    "...uuOMMMMMMMMOOOOOOSSSOOO......",  # 21
    ".....OMMMMMMMOHHHHHHOOOMMHO.....",  # 22
    "......OSSSSSSOHMMMMSSSHHMSO.....",  # 23
    ".......OSSSSSOOOSSSSSSMMSSO.....",  # 24
    "........OOOOOOOOOOOOOSSSSO......",  # 25
    ".........ZZZZZZZZZZZZZZOO.......",  # 26
    "..........ZZZZZZZZZZZZ..........",  # 27
    "................................",  # 28
    "................................",  # 29
    "................................",  # 30
    "................................",  # 31
]

# Gentle inhale expansion: upper dome/ears/wing rise +1px and tiny paw twitches at bottom
SLEEP_INHALE = [
    "................................",  # 00
    "................................",  # 01
    "................................",  # 02
    "................................",  # 03
    "................................",  # 04
    "................................",  # 05
    "................................",  # 06
    "................................",  # 07
    "................................",  # 08
    "................................",  # 09
    "........OO...........OO.........",  # 10
    ".......OIHO.........OIHO........",  # 11
    "......OHIIHOOOOOOOOOHIIHO.......",  # 12
    "......OHHHHHHHHHHHHHHHHHO.......",  # 13
    ".....OHHHHHHHHHHHHHHHHHHHO......",  # 14
    "....OHHHHHHHHHHHHHHHHHHHHMO.....",  # 15
    "..uuOHHHHHHHHHHHHHHHHHHHMMO.....",  # 16
    ".uwwuOHHHHHHHHHHHHHHHHHMMMO.....",  # 17
    ".uwvvOHHUHHHUHHUHHHUHHMMMSO.....",  # 18
    "..uvvOHCCUUUMNMMUUUMCMMSSO......",  # 19
    "...uuOHMMMMMMMMMMMMMSSSSO.......",  # 20
    ".....OMMMMMMMMOOOOOOSSSOOO......",  # 21
    "......OMMMMMMOHHHHHHOOOMMHO.....",  # 22
    ".......OSSSSSOHMMMMSSSHHMSO.....",  # 23
    ".......OOMHHHOOOSSSSSSMMSSO.....",  # 24
    "........OOOOOOOOOOOOOSSSSO......",  # 25
    ".........ZZZZZZZZZZZZZZOO.......",  # 26
    "..........ZZZZZZZZZZZZ..........",  # 27
    "................................",  # 28
    "................................",  # 29
    "................................",  # 30
    "................................",  # 31
]

PREVIEW_PALETTE = {
    (40, 40, 60, 255): (91, 105, 130, 255),
    (250, 250, 250, 255): (255, 253, 248, 255),
    (220, 220, 230, 255): (241, 244, 250, 255),
    (175, 185, 210, 255): (205, 220, 238, 255),
    (245, 175, 175, 255): (246, 196, 193, 255),
    (255, 150, 170, 255): (252, 206, 212, 255),
    (235, 115, 135, 255): (238, 152, 160, 255),
    (125, 95, 120, 255): (122, 108, 126, 255),
    (200, 240, 255, 255): (222, 244, 255, 255),
    (140, 195, 240, 255): (156, 208, 244, 255),
    (80, 130, 185, 255): (96, 146, 194, 255),
}


def render_grid(rows: list[str]) -> Image.Image:
    assert len(rows) == 32
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = im.load()
    for y, row in enumerate(rows):
        assert len(row) == 32, f"Row {y} len={len(row)}"
        for x, ch in enumerate(row):
            px[x, y] = KEY_PALETTE[ch]
    return im


def swap_preview(im: Image.Image) -> Image.Image:
    out = im.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            c = px[x, y]
            if c in PREVIEW_PALETTE:
                px[x, y] = PREVIEW_PALETTE[c]
    return out


def main() -> None:
    f0 = render_grid(SLEEP_EXHALE)
    f1 = render_grid(SLEEP_INHALE)

    sheet = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    sheet.paste(f0, (0, 0))
    sheet.paste(f1, (32, 0))
    SPRITE_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(SPRITE_OUT)
    print(f"Saved {SPRITE_OUT} ({sheet.size[0]}x{sheet.size[1]})")

    # Build 4x check sheet: standalone palette-swapped frames + curled on poduhi bed
    bed = Image.open(ROOT / "assets/original/interior/prop_poduhi_bed.png").convert("RGBA")
    crown = Image.open(ROOT / "assets/original/sprites/accessories/crown_grey_32x32.png").convert("RGBA").crop((0, 0, 32, 32))

    canvas = Image.new("RGBA", (148, 86), (34, 24, 18, 255))
    p0 = swap_preview(f0)
    p1 = swap_preview(f1)
    canvas.alpha_composite(p0, (8, 4))
    canvas.alpha_composite(crown, (8, 9))
    canvas.alpha_composite(p1, (48, 4))
    canvas.alpha_composite(crown, (48, 8))

    # Bed placement check: bed centered at (40, 62), Popushok on pillow at (39, 57) -> top-left delta (-1, -5)
    canvas.alpha_composite(bed, (12, 40))
    canvas.alpha_composite(p0, (23, 38))
    canvas.alpha_composite(crown, (23, 43))

    canvas.alpha_composite(bed, (80, 40))
    canvas.alpha_composite(p1, (91, 38))
    canvas.alpha_composite(crown, (91, 42))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    canvas.resize((canvas.width * 4, canvas.height * 4), Image.Resampling.NEAREST).save(CHECK_OUT)
    print(f"Saved {CHECK_OUT}")


if __name__ == "__main__":
    main()
