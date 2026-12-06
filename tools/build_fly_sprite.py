#!/usr/bin/env python3
"""Generate 4-frame flying Popushok sprite (popushok_fly_32x32.png) using semantic shader keys."""

from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from build_sprites import KEY_PALETTE, mirror_32

ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
SPRITE_OUT = ROOT / "assets/original/sprites/popushok_fly_32x32.png"
CROWN_GREY = ROOT / "assets/original/sprites/accessories/crown_grey_32x32.png"
CROWN_GOLD = ROOT / "assets/original/sprites/accessories/crown_gold_32x32.png"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/popushok_fly_check.png"
)

# Streaming fluffy tail while flying (slightly lifted & airy)
TAIL_PATCH_FLY_A = [
    (24, 18, "O"), (25, 18, "O"), (26, 18, "O"),
    (23, 19, "H"), (24, 19, "H"), (25, 19, "H"), (26, 19, "M"), (27, 19, "O"),
    (23, 20, "M"), (24, 20, "M"), (25, 20, "S"), (26, 20, "S"), (27, 20, "O"),
    (22, 21, "S"), (23, 21, "S"), (24, 21, "S"), (25, 21, "O"), (26, 21, "O"),
    (22, 22, "O"), (23, 22, "O"), (24, 22, "O"),
]
TAIL_PATCH_FLY_B = [(x, y - 1, ch) for (x, y, ch) in TAIL_PATCH_FLY_A]

# Frame 0: wings swept HIGH above shoulders
FLY_0_UP = mirror_32(
    [
        "................",  # 00
        "................",  # 01
        "................",  # 02
        "................",  # 03
        "................",  # 04
        "................",  # 05
        ".uu.....OO......",  # 06
        "uwwu...OIHO.....",  # 07
        "uwwwu..OIIHO....",  # 08
        "uwvwwuOHIHHMOOOO",  # 09
        ".uvvvuOHHHHHHHHH",  # 10
        ".uvvuuOHHHHHHHHH",  # 11
        "..uuuOHHHHDDDHHH",  # 12
        ".....OHHHHDDDHHH",  # 13
        ".....OHHHHEEEHHH",  # 14
        ".....OHHHHLLLHHN",  # 15
        ".....OHHCCMMMMUM",  # 16
        ".....OHCMMMMMMMM",  # 17
        ".....OHMMMMMMMMM",  # 18
        "......OMMMMMMMMM",  # 19
        "......OMMMMMMMMM",  # 20
        ".......OMMMMMMMM",  # 21
        ".......OSSSSSSSS",  # 22
        "........OSSCMMOS",  # 23  <- tucked cute paws under belly
        ".........OOOOOOO",  # 24  <- clean floating round belly!
        "................",  # 25
        "................",  # 26
        "................",  # 27
        "................",  # 28
        "................",  # 29
        "................",  # 30
        "................",  # 31
    ],
    patches=[(10, 13, "W"), (18, 13, "W"), (3, 5, "1"), (27, 5, "2"), *TAIL_PATCH_FLY_B],
)

# Frame 1: wings spread WIDE mid-stroke
FLY_1_WIDE = mirror_32(
    [
        "................",  # 00
        "................",  # 01
        "................",  # 02
        "................",  # 03
        "................",  # 04
        "................",  # 05
        "........OO......",  # 06
        ".......OIHO.....",  # 07
        ".......OIIHO....",  # 08
        "......OHIHHMOOOO",  # 09
        "......OHHHHHHHHH",  # 10
        ".uuu.OHHHHHHHHHH",  # 11
        "uwwwuOHHHHDDDHHH",  # 12
        ".uwwvOHHHHDDDHHH",  # 13
        "uwwvuOHHHHEEEHHH",  # 14
        ".uvv.OHHHHLLLHHN",  # 15
        "..uu.OHHCCMMMMUM",  # 16
        ".....OHCMMMMMMMM",  # 17
        ".....OHMMMMMMMMM",  # 18
        "......OMMMMMMMMM",  # 19
        "......OMMMMMMMMM",  # 20
        ".......OMMMMMMMM",  # 21
        ".......OSSSSSSSS",  # 22
        "........OSSCMMOS",  # 23
        ".........OOOOOOO",  # 24
        "................",  # 25
        "................",  # 26
        "................",  # 27
        "................",  # 28
        "................",  # 29
        "................",  # 30
        "................",  # 31
    ],
    patches=[(10, 13, "W"), (18, 13, "W"), *TAIL_PATCH_FLY_A],
)

# Frame 2: wings swept DOWN in joyous downstroke
FLY_2_DOWN = mirror_32(
    [
        "................",  # 00
        "................",  # 01
        "................",  # 02
        "................",  # 03
        "................",  # 04
        "................",  # 05
        "........OO......",  # 06
        ".......OIHO.....",  # 07
        ".......OIIHO....",  # 08
        "......OHIHHMOOOO",  # 09
        "......OHHHHHHHHH",  # 10
        ".....OHHHHHHHHHH",  # 11
        ".....OHHHHDDDHHH",  # 12
        ".....OHHHHDDDHHH",  # 13
        "...uuOHHHHEEEHHH",  # 14
        "..uwwOHHHHLLLHHN",  # 15
        ".uwwvOHHCCMMMMUM",  # 16
        ".uwvvOHCMMMMMMMM",  # 17
        ".uvvvOHMMMMMMMMM",  # 18
        "..uvv.OMMMMMMMMM",  # 19
        "...uu.OMMMMMMMMM",  # 20
        ".......OMMMMMMMM",  # 21
        ".......OSSSSSSSS",  # 22
        "........OSSCMMOS",  # 23
        ".........OOOOOOO",  # 24
        "................",  # 25
        "................",  # 26
        "................",  # 27
        "................",  # 28
        "................",  # 29
        "................",  # 30
        "................",  # 31
    ],
    patches=[(10, 13, "W"), (18, 13, "W"), (4, 21, "2"), (26, 21, "1"), *TAIL_PATCH_FLY_A],
)

# Frame 3: wings recovering horizontally (slightly higher tilt)
FLY_3_RECOVER = mirror_32(
    [
        "................",  # 00
        "................",  # 01
        "................",  # 02
        "................",  # 03
        "................",  # 04
        "................",  # 05
        "........OO......",  # 06
        ".......OIHO.....",  # 07
        ".......OIIHO....",  # 08
        "......OHIHHMOOOO",  # 09
        "......OHHHHHHHHH",  # 10
        ".uu..OHHHHHHHHHH",  # 11
        "uwwu.OHHHHDDDHHH",  # 12
        ".uvvuOHHHHDDDHHH",  # 13
        "uwvvuOHHHHEEEHHH",  # 14
        ".uuu.OHHHHLLLHHN",  # 15
        ".....OHHCCMMMMUM",  # 16
        ".....OHCMMMMMMMM",  # 17
        ".....OHMMMMMMMMM",  # 18
        "......OMMMMMMMMM",  # 19
        "......OMMMMMMMMM",  # 20
        ".......OMMMMMMMM",  # 21
        ".......OSSSSSSSS",  # 22
        "........OSSCMMOS",  # 23
        ".........OOOOOOO",  # 24
        "................",  # 25
        "................",  # 26
        "................",  # 27
        "................",  # 28
        "................",  # 29
        "................",  # 30
        "................",  # 31
    ],
    patches=[(10, 13, "W"), (18, 13, "W"), *TAIL_PATCH_FLY_B],
)


def render_frame(rows: list[str]) -> Image.Image:
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = im.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            px[x, y] = KEY_PALETTE[ch]
    return im


def swap_palette_baby(im: Image.Image) -> Image.Image:
    pal_map = {
        (40, 40, 60): (94, 92, 120),
        (250, 250, 250): (255, 250, 240),
        (220, 220, 230): (248, 238, 220),
        (175, 185, 210): (223, 210, 190),
        (245, 175, 175): (245, 192, 190),
        (255, 150, 170): (250, 196, 200),
        (25, 35, 70): (40, 56, 88),
        (50, 130, 210): (92, 136, 184),
        (130, 215, 255): (162, 208, 244),
        (235, 115, 135): (235, 150, 160),
        (125, 95, 120): (134, 112, 130),
        (200, 240, 255): (255, 246, 230),
        (140, 195, 240): (230, 216, 192),
        (80, 130, 185): (140, 127, 114),
        (255, 255, 120): (255, 255, 255),
        (120, 245, 255): (255, 232, 158),
    }
    out = im.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if (r, g, b) in pal_map:
                nr, ng, nb = pal_map[(r, g, b)]
                px[x, y] = (nr, ng, nb, a)
    return out


def main() -> None:
    frames = [FLY_0_UP, FLY_1_WIDE, FLY_2_DOWN, FLY_3_RECOVER]
    sheet = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    for i, f_rows in enumerate(frames):
        fim = render_frame(f_rows)
        sheet.alpha_composite(fim, (i * 32, 0))
    SPRITE_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(SPRITE_OUT)
    print("Saved flying sprite sheet:", SPRITE_OUT, sheet.size)

    # Preview with gold crown & ground shadow on Popuhovo grass green
    crown = Image.open(CROWN_GOLD).convert("RGBA").crop((0, 0, 32, 32))
    preview = Image.new("RGBA", (160, 48), (94, 150, 62, 255))
    pd = ImageDraw.Draw(preview)
    for i in range(4):
        cx = 8 + i * 38
        # ground shadow oval below hovering baby
        pd.ellipse((cx + 9, 36, cx + 23, 41), fill=(26, 48, 22, 95))
        b = swap_palette_baby(sheet.crop((i * 32, 0, (i + 1) * 32, 32)))
        dy = [2, 3, 4, 3][i]
        preview.alpha_composite(b, (cx, dy))
        preview.alpha_composite(crown, (cx, dy))
    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    preview.resize((preview.width * 4, preview.height * 4), Image.Resampling.NEAREST).save(CHECK_OUT)
    print("Saved 4x flying sprite preview:", CHECK_OUT)


if __name__ == "__main__":
    main()
