#!/usr/bin/env python3
"""Modular 32x32 pixel-art sprite builder for Popuhovo (Snezhik & Ugolek).

Demonstrates the programmer art pipeline:
- One shared 32x32 semantic pixel grid (no duplicated character art)
- Palette-swap color maps (Snezhik, Ugolek, and future Popushki)
- Separate 32x32 accessory overlay layers (snowflake, crown)
- Exports native 128x32 sheets, 8x nearest-neighbor showcase PNG, animated GIF,
  and injects base64 data URIs into preview.html.
"""

from __future__ import annotations

import base64
from pathlib import Path
from typing import Dict, List, Tuple
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS_DIR = ROOT / "assets"
ASSETS_DIR.mkdir(parents=True, exist_ok=True)

RGBA = Tuple[int, int, int, int]

# Semantic token legend:
# '.' = transparent
# 'O' = soft character outline
# 'H' = fur highlight
# 'M' = fur base / midtone
# 'S' = fur cool shadow
# 'I' = inner ear (peach/pink)
# 'C' = cheek blush
# 'D' = eye dark rim / pupil
# 'E' = eye iris midtone
# 'L' = eye lower highlight crescent
# 'W' = eye crisp white specular highlight
# 'N' = tiny nose
# 'U' = mouth / smile / closed-eye line
# 'w' = wing highlight
# 'v' = wing midtone
# 'u' = wing outline
# 'Z' = ground shadow (semi-transparent)
# '1' = bright sparkle / puff particle
# '2' = soft sparkle / puff particle
#
# Accessory overlay tokens:
# 'A' = accessory bright white / highlight
# 'B' = accessory midtone (ice-blue or gold)
# 'C' = accessory deep / outline (deep ice-blue or bronze)
# 'G' = gem / accent (pale glow or ruby gem)

PALETTES: Dict[str, Dict[str, RGBA]] = {
    "snezhik": {
        ".": (0, 0, 0, 0),
        "O": (91, 105, 130, 255),      # muted slate-blue outline
        "H": (255, 253, 248, 255),    # creamy snow highlight
        "M": (241, 244, 250, 255),    # soft snow-white base
        "S": (205, 220, 238, 255),    # cool periwinkle shadow
        "I": (246, 196, 193, 255),    # peach inner ear
        "C": (252, 206, 212, 255),    # rosy blush
        "D": (28, 50, 84, 255),       # deep navy eye rim
        "E": (58, 134, 204, 255),     # icy-blue iris
        "L": (146, 214, 252, 255),    # bright ice eye crescent
        "W": (255, 255, 255, 255),    # specular glint
        "N": (238, 152, 160, 255),    # pink nose
        "U": (122, 108, 126, 255),    # mauve smile / blink line
        "w": (222, 244, 255, 255),    # light-blue wing highlight
        "v": (156, 208, 244, 255),    # light-blue wing mid
        "u": (96, 146, 194, 255),     # wing outline
        "Z": (62, 86, 82, 72),        # soft ground shadow
        "1": (255, 255, 255, 255),    # crisp white sparkle
        "2": (162, 226, 255, 235),    # icy sparkle
    },
    "ugolek": {
        ".": (0, 0, 0, 0),
        "O": (18, 17, 26, 255),       # deep indigo-charcoal outline
        "H": (82, 80, 102, 255),      # charcoal highlight (readable fluff)
        "M": (54, 52, 70, 255),       # charcoal base
        "S": (34, 33, 46, 255),       # deep fur shadow
        "I": (208, 134, 148, 255),    # muted rose inner ear
        "C": (198, 114, 134, 255),    # subtle blush
        "D": (34, 24, 18, 255),       # warm dark eye rim
        "E": (232, 162, 38, 255),     # amber-gold iris
        "L": (255, 228, 114, 255),    # bright gold crescent
        "W": (255, 255, 246, 255),    # warm white glint
        "N": (28, 24, 34, 255),       # dark cute nose
        "U": (168, 146, 166, 255),    # visible light smile / blink
        "w": (92, 88, 114, 255),      # dark wing highlight
        "v": (58, 56, 76, 255),       # dark wing mid
        "u": (20, 18, 30, 255),       # wing outline
        "Z": (38, 48, 46, 80),        # soft ground shadow
        "1": (255, 236, 140, 255),    # golden sparkle
        "2": (255, 184, 92, 235),     # warm amber sparkle
    },
}

ACCESSORY_PALETTES: Dict[str, Dict[str, RGBA]] = {
    "snowflake": {
        ".": (0, 0, 0, 0),
        "A": (255, 255, 255, 255),
        "B": (152, 218, 255, 255),
        "C": (76, 144, 206, 255),
        "G": (218, 244, 255, 180),
    },
    "crown": {
        ".": (0, 0, 0, 0),
        "A": (255, 244, 158, 255),
        "B": (238, 178, 42, 255),
        "C": (152, 94, 22, 255),
        "G": (224, 58, 72, 255),
    },
}

# 4 base frames (32x32 each). Symmetrical round puffball centered between cols 15-16 (32-wide),
# with a cute 2px nose or 1px centered at col 15? Let's use exact col 15-16 (even 16-col body) or
# exact col 15 center (odd 17-col body: cols 7..23, center=15)!
# Let's verify odd center = col 15 (0..14 left = 15 cols, col 15 = center, 16..30 right = 15 cols, col 31 = pad).
def mirror_32(
    left_16: List[str], patches: List[Tuple[int, int, str]] | None = None
) -> List[str]:
    """Mirror a 16-col half (cols 0..15, col 15 = center) into 32 cols, then apply asymmetric patches."""
    assert len(left_16) == 32, f"Expected 32 rows, got {len(left_16)}"
    grid: List[List[str]] = []
    for i, row in enumerate(left_16):
        assert len(row) == 16, f"Row {i}: expected 16 cols, got {len(row)}: {row}"
        full = row + row[:-1][::-1] + "."
        grid.append(list(full))
    if patches:
        for x, y, ch in patches:
            grid[y][x] = ch
    return ["".join(r) for r in grid]


# Tail patches for lower-right fluffy tail (cols 23..28)
TAIL_PATCH_IDLE = [
    (24, 19, "O"), (25, 19, "O"),
    (23, 20, "H"), (24, 20, "H"), (25, 20, "H"), (26, 20, "O"),
    (23, 21, "M"), (24, 21, "M"), (25, 21, "S"), (26, 21, "O"),
    (22, 22, "S"), (23, 22, "S"), (24, 22, "S"), (25, 22, "O"),
    (22, 23, "O"), (23, 23, "O"), (24, 23, "O"),
]

TAIL_PATCH_HOP = [
    (x, y - 2, ch) for (x, y, ch) in TAIL_PATCH_IDLE
]

FRAMES: Dict[str, List[str]] = {
    "idle_1": mirror_32(
        [
            #0123456789012345  (col 15 = center)
            "................",  # 00
            "................",  # 01
            "................",  # 02
            "................",  # 03
            "................",  # 04
            "................",  # 05
            "........OO......",  # 06 ear tip
            ".......OIHO.....",  # 07
            ".......OIIHO....",  # 08
            "......OHIHHMOOOO",  # 09 crown
            "......OHHHHHHHHH",  # 10
            ".....OHHHHHHHHHH",  # 11
            ".....OHHHHDDDHHH",  # 12 eyes top (10..12)
            "..uu.OHHHHDDDHHH",  # 13 wing tip + eyes
            ".uwwuOHHHHEEEHHH",  # 14 wing + iris
            ".uwvvOHHHHLLLHHN",  # 15 wing + lower iris + nose
            ".uvv.OHHCCMMMMUM",  # 16 wing + blush + smile
            "..uu.OHCMMMMMMMM",  # 17
            ".....OHMMMMMMMMM",  # 18
            "......OMMMMMMMMM",  # 19 round curve in
            "......OMMMMMMMMM",  # 20
            ".......OMMMMMMMM",  # 21
            ".......OSSSSSSSS",  # 22
            "........OSSOHHOS",  # 23 paws top (separated by gap at col 15)
            ".........OOOHMO.",  # 24 paws
            "...........OSSO.",  # 25 paw bottom
            ".........ZZZZZZZ",  # 26 shadow
            "..........ZZZZZZ",  # 27
            "................",  # 28
            "................",  # 29
            "................",  # 30
            "................",  # 31
        ],
        patches=[
            (10, 13, "W"), (18, 13, "W"),  # eye specular highlights
            *TAIL_PATCH_IDLE,
        ],
    ),
    "idle_2": mirror_32(
        [
            #0123456789012345
            "................",  # 00
            "................",  # 01
            "................",  # 02
            "................",  # 03
            "................",  # 04
            "................",  # 05
            "................",  # 06
            "........OO......",  # 07 ear tip (1px squash)
            ".......OIHO.....",  # 08
            ".......OIIHO....",  # 09
            "......OHIHHMOOOO",  # 10
            ".....OHHHHHHHHHH",  # 11
            ".....OHHHHHHHHHH",  # 12
            ".....OHHHHUUUHHH",  # 13 happy closed eyes ^ ^
            "...uuOHHHUHHHUHH",  # 14
            "..uwuOHHHHHHHHHN",  # 15
            ".uwvvOHHCCMMMMUM",  # 16
            ".uvv.OHCMMMMMMMM",  # 17
            "..uu.OHMMMMMMMMM",  # 18
            "......OMMMMMMMMM",  # 19
            "......OMMMMMMMMM",  # 20
            ".......OMMMMMMMM",  # 21
            ".......OSSSSSSSS",  # 22
            "........OSSOHHOS",  # 23
            ".........OOOHMO.",  # 24
            "...........OSSO.",  # 25
            ".........ZZZZZZZ",  # 26
            "..........ZZZZZZ",  # 27
            "................",  # 28
            "................",  # 29
            "................",  # 30
            "................",  # 31
        ],
        patches=TAIL_PATCH_IDLE,
    ),
    "hop": mirror_32(
        [
            #0123456789012345
            "................",  # 00
            "................",  # 01
            "................",  # 02
            "................",  # 03
            "........OO......",  # 04 ear tip (2px higher)
            ".......OIHO.....",  # 05
            ".......OIIHO....",  # 06
            "......OHIHHMOOOO",  # 07
            "......OHHHHHHHHH",  # 08
            ".uu..OHHHHHHHHHH",  # 09 wings raised!
            "uwwu.OHHHHDDDHHH",  # 10
            "uwvvuOHHHHDDDHHH",  # 11
            ".uvvvOHHHHEEEHHH",  # 12
            "..uuuOHHHHLLLHHN",  # 13
            ".....OHHCCMMMMUM",  # 14
            ".....OHCMMMMMMMM",  # 15
            ".....OHMMMMMMMMM",  # 16
            "......OMMMMMMMMM",  # 17
            "......OMMMMMMMMM",  # 18
            ".......OMMMMMMMM",  # 19
            ".......OSSSSSSSS",  # 20
            "........OSSOHHOS",  # 21
            ".........OOOHMO.",  # 22
            "...........OSSO.",  # 23
            "................",  # 24
            "................",  # 25
            "...........ZZZZZ",  # 26 smaller shadow
            "............ZZZZ",  # 27
            "................",  # 28
            "................",  # 29
            "................",  # 30
            "................",  # 31
        ],
        patches=[
            (10, 11, "W"), (18, 11, "W"),
            *TAIL_PATCH_HOP,
        ],
    ),
    "puff": mirror_32(
        [
            #0123456789012345
            "................",  # 00
            "................",  # 01
            "..1.............",  # 02
            "................",  # 03
            "........OO......",  # 04
            ".......OIHO.....",  # 05
            ".2.....OIIHO....",  # 06
            "......OHIHHMOOOO",  # 07
            ".....OHHHHHHHHHH",  # 08
            "....OHHHHHHHHHHH",  # 09
            "...OHHHHHHUUUHHH",  # 10 puffed wider & rounder!
            "..uOHHHHHUHHHUHH",  # 11
            ".uwOHHHHHHHHHHHN",  # 12
            ".uvOHHHCCCMMMMUM",  # 13
            ".uvOHCMMMMMMMMMM",  # 14
            "..uOHMMMMMMMMMMM",  # 15
            "...OHMMMMMMMMMMM",  # 16
            "...OMMMMMMMMMMMM",  # 17
            "....OMMMMMMMMMMM",  # 18
            "....OMMMMMMMMMMM",  # 19
            ".....OMMMMMMMMMM",  # 20
            "......OSSSSSSSSS",  # 21
            ".......OSSSOHHOS",  # 22
            "........OOOOHMO.",  # 23
            "..1........OSSO.",  # 24
            "................",  # 25
            "........ZZZZZZZZ",  # 26
            ".........ZZZZZZZ",  # 27
            "................",  # 28
            "................",  # 29
            "................",  # 30
            "................",  # 31
        ],
        patches=[
            (28, 3, "2"),
            (27, 6, "1"),
            (28, 23, "2"),
            (26, 17, "O"), (27, 17, "O"),
            (26, 18, "H"), (27, 18, "H"), (28, 18, "O"),
            (26, 19, "M"), (27, 19, "S"), (28, 19, "O"),
            (25, 20, "S"), (26, 20, "S"), (27, 20, "O"),
        ],
    ),
}

# Accessory overlays positioned cleanly for each frame's head height.
def make_snowflake_overlay(head_y: int) -> List[str]:
    grid = [["."] * 32 for _ in range(32)]
    # Crisp 7x7 crystal snowflake centered at x=15 (start_x=12)
    pattern = [
        "...C...",
        ".C.A.C.",
        "..BAB..",
        "CBAAABC",
        "..BAB..",
        ".C.B.C.",
        "...C...",
    ]
    start_y = head_y - 5
    start_x = 12
    for dy, row in enumerate(pattern):
        y = start_y + dy
        if 0 <= y < 32:
            for dx, ch in enumerate(row):
                if ch != ".":
                    grid[y][start_x + dx] = ch
    return ["".join(r) for r in grid]


def make_crown_overlay(head_y: int) -> List[str]:
    grid = [["."] * 32 for _ in range(32)]
    pattern = [
        "C..C..C",
        "CB.A.BC",
        "CABBBAC",
        "CCBGCCC",
        ".CCCCC.",
    ]
    start_y = head_y - 4
    start_x = 12
    for dy, row in enumerate(pattern):
        y = start_y + dy
        if 0 <= y < 32:
            for dx, ch in enumerate(row):
                if ch != ".":
                    grid[y][start_x + dx] = ch
    return ["".join(r) for r in grid]


FRAME_HEAD_Y = {
    "idle_1": 9,
    "idle_2": 10,
    "hop": 7,
    "puff": 7,
}


def validate_grids() -> None:
    for name, rows in FRAMES.items():
        assert len(rows) == 32, f"{name}: expected 32 rows, got {len(rows)}"
        for idx, r in enumerate(rows):
            assert len(r) == 32, f"{name} row {idx}: expected 32 cols, got {len(r)}"


def render_frame(
    frame_name: str,
    palette_name: str,
    accessory_name: str,
) -> Image.Image:
    pal = PALETTES[palette_name]
    acc_pal = ACCESSORY_PALETTES[accessory_name]
    rows = FRAMES[frame_name]
    head_y = FRAME_HEAD_Y[frame_name]
    acc_rows = (
        make_snowflake_overlay(head_y)
        if accessory_name == "snowflake"
        else make_crown_overlay(head_y)
    )

    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    for y in range(32):
        for x in range(32):
            ch = rows[y][x]
            if ch != ".":
                px[x, y] = pal[ch]
            ach = acc_rows[y][x]
            if ach != ".":
                px[x, y] = acc_pal[ach]
    return img


def build_sheet(palette_name: str, accessory_name: str) -> Image.Image:
    order = ["idle_1", "idle_2", "hop", "puff"]
    sheet = Image.new("RGBA", (32 * len(order), 32), (0, 0, 0, 0))
    for i, fname in enumerate(order):
        frame = render_frame(fname, palette_name, accessory_name)
        sheet.paste(frame, (i * 32, 0), frame)
    return sheet


def make_meadow_tile(w: int, h: int, night: bool = False) -> Image.Image:
    """Create a cozy pixel-art mossy meadow backdrop tile."""
    img = Image.new("RGBA", (w, h))
    px = img.load()
    base = (44, 62, 74, 255) if night else (178, 214, 152, 255)
    alt1 = (52, 72, 86, 255) if night else (164, 202, 138, 255)
    alt2 = (36, 52, 64, 255) if night else (192, 224, 166, 255)
    flower = (154, 226, 255, 255) if night else (255, 236, 178, 255)

    for y in range(h):
        for x in range(w):
            # Subtle mossy checkerboard / organic speckles
            v = (x * 13 + y * 29 + (x ^ y) * 7) % 19
            if v in (0, 1):
                px[x, y] = alt1
            elif v == 2:
                px[x, y] = alt2
            else:
                px[x, y] = base

    # Little grass blades & tiny corner blossoms
    dots = [(3, 7), (28, 6), (4, 27), (28, 26)]
    for bx, by in dots:
        if 0 <= bx < w and 0 <= by < h:
            px[bx, by] = alt1
            if by - 1 >= 0:
                px[bx, by - 1] = alt2
    px[2, 4] = flower
    px[28, 28] = flower
    return img


def build_showcase_card(
    snezhik_sheet: Image.Image, ugolek_sheet: Image.Image
) -> Image.Image:
    scale = 6
    cell = 32 * scale  # 192
    pad = 24
    cols = 4
    width = pad * 2 + cols * cell + (cols - 1) * 16
    height = 560

    card = Image.new("RGBA", (width, height), (246, 242, 232, 255))
    draw = ImageDraw.Draw(card)
    font = ImageFont.load_default()

    draw.text(
        (pad, 16),
        "POPUHOVO PIXEL PIPELINE (32x32 -> x6): Snezhik + Ugolek Palette Swap",
        fill=(62, 68, 84, 255),
        font=font,
    )

    labels = ["1. Idle (sit)", "2. Cozy blink", "3. Happy hop", "4. Puff! (ball)"]

    # Row 1: Snezhik on pastel meadow & night swatch for frame 4
    y1 = 44
    for i in range(4):
        x = pad + i * (cell + 16)
        bg_tile = make_meadow_tile(32, 32, night=(i == 3)).resize(
            (cell, cell), Image.NEAREST
        )
        card.paste(bg_tile, (x, y1))
        draw.rectangle([x, y1, x + cell - 1, y1 + cell - 1], outline=(188, 182, 168, 255), width=2)
        frame = snezhik_sheet.crop((i * 32, 0, (i + 1) * 32, 32)).resize(
            (cell, cell), Image.NEAREST
        )
        card.paste(frame, (x, y1), frame)
        draw.text((x + 4, y1 + cell + 6), labels[i], fill=(78, 86, 102, 255), font=font)

    # Row 2: Ugolek (exact same pixel grid, swapped palette + crown overlay)
    y2 = y1 + cell + 42
    draw.text(
        (pad, y2 - 18),
        "Same 32x32 base sprites -> Ugolek (palette swap + crown overlay):",
        fill=(78, 86, 102, 255),
        font=font,
    )
    for i in range(4):
        x = pad + i * (cell + 16)
        bg_tile = make_meadow_tile(32, 32, night=False).resize(
            (cell, cell), Image.NEAREST
        )
        card.paste(bg_tile, (x, y2))
        draw.rectangle([x, y2, x + cell - 1, y2 + cell - 1], outline=(188, 182, 168, 255), width=2)
        frame = ugolek_sheet.crop((i * 32, 0, (i + 1) * 32, 32)).resize(
            (cell, cell), Image.NEAREST
        )
        card.paste(frame, (x, y2), frame)

    return card


def build_animated_gif(snezhik_sheet: Image.Image, out_path: Path) -> None:
    scale = 8
    size = 32 * scale
    bg = make_meadow_tile(32, 32, night=False)
    sequence = [
        (0, 650),
        (1, 260),
        (0, 420),
        (2, 240),
        (0, 320),
        (3, 520),
        (1, 240),
    ]
    gif_frames = []
    durations = []
    for idx, dur in sequence:
        tile = bg.copy()
        spr = snezhik_sheet.crop((idx * 32, 0, (idx + 1) * 32, 32))
        tile.paste(spr, (0, 0), spr)
        gif_frames.append(tile.resize((size, size), Image.NEAREST).convert("P", palette=Image.ADAPTIVE))
        durations.append(dur)

    gif_frames[0].save(
        out_path,
        save_all=True,
        append_images=gif_frames[1:],
        duration=durations,
        loop=0,
    )


def main() -> None:
    validate_grids()
    snezhik_sheet = build_sheet("snezhik", "snowflake")
    ugolek_sheet = build_sheet("ugolek", "crown")

    snezhik_path = ASSETS_DIR / "snezhik_32x32_sheet.png"
    ugolek_path = ASSETS_DIR / "ugolek_32x32_sheet.png"
    preview_path = ASSETS_DIR / "snezhik_preview_8x.png"
    gif_path = ASSETS_DIR / "snezhik_anim.gif"

    snezhik_sheet.save(snezhik_path)
    ugolek_sheet.save(ugolek_path)

    card = build_showcase_card(snezhik_sheet, ugolek_sheet)
    card.save(preview_path)
    build_animated_gif(snezhik_sheet, gif_path)

    print("Generated:")
    for p in (snezhik_path, ugolek_path, preview_path, gif_path):
        print(f"  - {p} ({p.stat().st_size} bytes)")

    # Print base64 strings if preview.html exists with placeholders
    html_path = ROOT / "preview.html"
    if html_path.exists():
        b64_sn = base64.b64encode(snezhik_path.read_bytes()).decode("ascii")
        b64_ug = base64.b64encode(ugolek_path.read_bytes()).decode("ascii")
        text = html_path.read_text(encoding="utf-8")
        if "__SNEZHIK_B64__" in text or "data:image/png;base64," in text:
            import re
            text = re.sub(
                r'const SNEZHIK_URI = ".*?";',
                f'const SNEZHIK_URI = "data:image/png;base64,{b64_sn}";',
                text,
            )
            text = re.sub(
                r'const UGOLEK_URI = ".*?";',
                f'const UGOLEK_URI = "data:image/png;base64,{b64_ug}";',
                text,
            )
            html_path.write_text(text, encoding="utf-8")
            print(f"Updated embedded sprites in {html_path}")


if __name__ == "__main__":
    main()
