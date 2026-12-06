#!/usr/bin/env python3
"""Modular asset generator for Popuhovo (Godot 4 project).

Generates:
1. assets/original/sprites/popushok_base_32x32.png (128x32 RGBA, semantic key colors)
2. assets/original/sprites/accessories/*.png (128x32 RGBA overlays):
   - none_32x32.png
   - snowflake_32x32.png
   - crown_gold_32x32.png
   - crown_grey_32x32.png
   - trepuh_burrs_32x32.png
3. assets/original/icons/*.png (16x16 berries/pea + 32x32 wash tub)
4. assets/placeholder/tiles/meadow_16x16.png (128x64 starter tileset)
"""

from __future__ import annotations

from pathlib import Path
from typing import Dict, List, Tuple
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SPRITES_DIR = ROOT / "assets" / "original" / "sprites"
ACC_DIR = SPRITES_DIR / "accessories"
ICONS_DIR = ROOT / "assets" / "original" / "icons"
TILES_DIR = ROOT / "assets" / "placeholder" / "tiles"

for d in (SPRITES_DIR, ACC_DIR, ICONS_DIR, TILES_DIR):
    d.mkdir(parents=True, exist_ok=True)

RGBA = Tuple[int, int, int, int]

# Exact semantic key colors matched by shaders/palette_swap.gdshader
KEY_PALETTE: Dict[str, RGBA] = {
    ".": (0, 0, 0, 0),
    "O": (40, 40, 60, 255),        # outline
    "H": (250, 250, 250, 255),     # fur_hi
    "M": (220, 220, 230, 255),     # fur_mid
    "S": (175, 185, 210, 255),     # fur_sh
    "I": (245, 175, 175, 255),     # ear_in
    "C": (255, 150, 170, 255),     # blush
    "D": (25, 35, 70, 255),        # eye_dk
    "E": (50, 130, 210, 255),      # eye_mid
    "L": (130, 215, 255, 255),     # eye_lt
    "W": (255, 255, 255, 255),     # eye specular (untouched by shader)
    "N": (235, 115, 135, 255),     # nose
    "U": (125, 95, 120, 255),      # mouth / closed eyes
    "w": (200, 240, 255, 255),     # wing_lt
    "v": (140, 195, 240, 255),     # wing_md
    "u": (80, 130, 185, 255),      # wing_ol
    "Z": (24, 34, 32, 76),         # ground shadow (untouched by shader)
    "1": (255, 255, 120, 255),     # sparkle_1
    "2": (120, 245, 255, 255),     # sparkle_2
}

ACCESSORY_PALETTES: Dict[str, Dict[str, RGBA]] = {
    "snowflake": {
        ".": (0, 0, 0, 0),
        "A": (255, 255, 255, 255),
        "B": (152, 218, 255, 255),
        "C": (76, 144, 206, 255),
    },
    "crown_gold": {
        ".": (0, 0, 0, 0),
        "A": (255, 244, 158, 255),
        "B": (238, 178, 42, 255),
        "C": (152, 94, 22, 255),
        "G": (224, 58, 72, 255),
    },
    "crown_grey": {
        ".": (0, 0, 0, 0),
        "A": (226, 232, 240, 255),
        "B": (164, 174, 188, 255),
        "C": (96, 106, 122, 255),
        "G": (146, 168, 196, 255),
    },
    "trepuh_burrs": {
        ".": (0, 0, 0, 0),
        "T": (108, 78, 56, 255),    # little twig
        "B": (132, 102, 72, 255),   # burr / leaf
        "D": (76, 66, 62, 255),     # mud smudge
        "K": (176, 188, 134, 255),  # dry moss/burr tip
    },
}


def mirror_32(
    left_16: List[str], patches: List[Tuple[int, int, str]] | None = None
) -> List[str]:
    assert len(left_16) == 32
    grid: List[List[str]] = []
    for row in left_16:
        assert len(row) == 16, f"Expected 16 cols, got {len(row)}: {row}"
        full = row + row[:-1][::-1] + "."
        grid.append(list(full))
    if patches:
        for x, y, ch in patches:
            grid[y][x] = ch
    return ["".join(r) for r in grid]


TAIL_PATCH_IDLE = [
    (24, 19, "O"), (25, 19, "O"),
    (23, 20, "H"), (24, 20, "H"), (25, 20, "H"), (26, 20, "O"),
    (23, 21, "M"), (24, 21, "M"), (25, 21, "S"), (26, 21, "O"),
    (22, 22, "S"), (23, 22, "S"), (24, 22, "S"), (25, 22, "O"),
    (22, 23, "O"), (23, 23, "O"), (24, 23, "O"),
]
TAIL_PATCH_HOP = [(x, y - 2, ch) for (x, y, ch) in TAIL_PATCH_IDLE]

FRAMES: Dict[str, List[str]] = {
    "idle_1": mirror_32(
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
            "..uu.OHHHHDDDHHH",  # 13
            ".uwwuOHHHHEEEHHH",  # 14
            ".uwvvOHHHHLLLHHN",  # 15
            ".uvv.OHHCCMMMMUM",  # 16
            "..uu.OHCMMMMMMMM",  # 17
            ".....OHMMMMMMMMM",  # 18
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
        patches=[(10, 13, "W"), (18, 13, "W"), *TAIL_PATCH_IDLE],
    ),
    "idle_2": mirror_32(
        [
            "................",  # 00
            "................",  # 01
            "................",  # 02
            "................",  # 03
            "................",  # 04
            "................",  # 05
            "................",  # 06
            "........OO......",  # 07
            ".......OIHO.....",  # 08
            ".......OIIHO....",  # 09
            "......OHIHHMOOOO",  # 10
            ".....OHHHHHHHHHH",  # 11
            ".....OHHHHHHHHHH",  # 12
            ".....OHHHHUUUHHH",  # 13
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
            "................",  # 00
            "................",  # 01
            "................",  # 02
            "................",  # 03
            "........OO......",  # 04
            ".......OIHO.....",  # 05
            ".......OIIHO....",  # 06
            "......OHIHHMOOOO",  # 07
            "......OHHHHHHHHH",  # 08
            ".uu..OHHHHHHHHHH",  # 09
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
            "...........ZZZZZ",  # 26
            "............ZZZZ",  # 27
            "................",  # 28
            "................",  # 29
            "................",  # 30
            "................",  # 31
        ],
        patches=[(10, 11, "W"), (18, 11, "W"), *TAIL_PATCH_HOP],
    ),
    "puff": mirror_32(
        [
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
            "...OHHHHHHUUUHHH",  # 10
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

FRAME_ORDER = ["idle_1", "idle_2", "hop", "puff"]
FRAME_HEAD_Y = {"idle_1": 9, "idle_2": 10, "hop": 7, "puff": 7}


def overlay_pattern(pattern: List[str], start_x: int, start_y: int) -> List[str]:
    grid = [["."] * 32 for _ in range(32)]
    for dy, row in enumerate(pattern):
        y = start_y + dy
        if 0 <= y < 32:
            for dx, ch in enumerate(row):
                if ch != "." and 0 <= start_x + dx < 32:
                    grid[y][start_x + dx] = ch
    return ["".join(r) for r in grid]


def make_accessory_frame(acc_name: str, frame_name: str) -> Image.Image:
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    if acc_name == "none":
        return img

    head_y = FRAME_HEAD_Y[frame_name]
    pal = ACCESSORY_PALETTES[acc_name]

    if acc_name == "snowflake":
        rows = overlay_pattern(
            [
                "...C...",
                ".C.A.C.",
                "..BAB..",
                "CBAAABC",
                "..BAB..",
                ".C.B.C.",
                "...C...",
            ],
            12,
            head_y - 5,
        )
    elif acc_name in ("crown_gold", "crown_grey"):
        rows = overlay_pattern(
            [
                "C..C..C",
                "CB.A.BC",
                "CABBBAC",
                "CCBGCCC",
                ".CCCCC.",
            ],
            12,
            head_y - 4,
        )
    elif acc_name == "trepuh_burrs":
        # Twigs, burrs & messy smudges sticking to head/fur
        rows = overlay_pattern(
            [
                "....T..........",
                "..T.B.K........",
                "...T...........B",
                "...............T",
                "................",
                "D...............",
                ".D...........K..",
                ".............B.T",
                "...D......D.....",
                "....K...........",
                "....B.T.........",
            ],
            7,
            head_y - 2,
        )
    else:
        return img

    px = img.load()
    for y in range(32):
        for x in range(32):
            ch = rows[y][x]
            if ch != ".":
                px[x, y] = pal[ch]
    return img


def build_base_sheet() -> Image.Image:
    sheet = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    for i, fname in enumerate(FRAME_ORDER):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        px = img.load()
        rows = FRAMES[fname]
        for y in range(32):
            for x in range(32):
                ch = rows[y][x]
                if ch != ".":
                    px[x, y] = KEY_PALETTE[ch]
        sheet.paste(img, (i * 32, 0))
    return sheet


def build_accessory_sheet(acc_name: str) -> Image.Image:
    sheet = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    for i, fname in enumerate(FRAME_ORDER):
        frame = make_accessory_frame(acc_name, fname)
        sheet.paste(frame, (i * 32, 0))
    return sheet


def draw_icon_16(rows: List[str], pal: Dict[str, RGBA]) -> Image.Image:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    px = img.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                px[x, y] = pal[ch]
    return img


def build_icons() -> None:
    berry_pal = {
        "O": (72, 48, 56, 255),
        "G": (106, 174, 86, 255),
        "g": (152, 214, 118, 255),
        "A": (255, 224, 112, 255),  # cloudberry highlight
        "B": (244, 178, 56, 255),   # cloudberry mid
        "C": (206, 124, 34, 255),   # cloudberry shade
        "R": (244, 96, 118, 255),   # strawberry
        "r": (196, 54, 78, 255),
        "S": (255, 228, 164, 255),  # seeds
        "P": (118, 128, 224, 255),  # blueberry
        "p": (74, 82, 168, 255),
        "W": (255, 255, 255, 255),
        "L": (146, 218, 102, 255),  # pea
        "l": (96, 168, 62, 255),
    }

    cloudberry = [
        "................",
        "......OOOO......",
        ".....OgggGO.....",
        "....OOgGGOO.....",
        "...OAAOBBOO.....",
        "..OABBOABBOO....",
        "..OBCCOBBCCO....",
        "..OABCCOBBCO....",
        "..OBCCCOCCO.....",
        "...OCCCCCO......",
        "....OOOOO.......",
        "................",
        "................",
        "................",
        "................",
        "................",
    ]
    # Ensure exact 16-char rows
    cloudberry = [r.ljust(16, ".")[:16] for r in cloudberry]
    draw_icon_16(cloudberry, berry_pal).save(ICONS_DIR / "berry_cloudberry.png")

    strawberry = [
        "................",
        "......OOOO......",
        "....OOgGGgOO....",
        "....OGgGGgGO....",
        "...OORRRRRROO...",
        "..ORWRSWRRSRRO..",
        "..ORRRRRSRRRrO..",
        "..ORRSRRRRrrRO..",
        "...ORRRrRrrRO...",
        "....ORRrrrRO....",
        ".....ORrrRO.....",
        "......OOOO......",
        "................",
        "................",
        "................",
        "................",
    ]
    draw_icon_16(strawberry, berry_pal).save(ICONS_DIR / "berry_strawberry.png")

    blueberry = [
        "................",
        "................",
        ".....OOOOOO.....",
        "....OggggggO....",
        "...OOPPPPPPOO...",
        "..OPWWPPPPPPpO..",
        "..OPWPPPPPPPpO..",
        "..OPPPPPPPpppO..",
        "..OPPPPPPppppO..",
        "...OppppppppO...",
        "....OppppppO....",
        ".....OOOOOO.....",
        "................",
        "................",
        "................",
        "................",
    ]
    draw_icon_16(blueberry, berry_pal).save(ICONS_DIR / "berry_blueberry.png")

    pea = [
        "................",
        "................",
        "........OOOO....",
        "......OOLllO....",
        ".....OLLllO.....",
        "....OLWllO......",
        "...OLWllO.......",
        "...OLLlO........",
        "....OOO.........",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
    ]
    draw_icon_16(pea, berry_pal).save(ICONS_DIR / "pea.png")

    # Cozy 32x32 wooden hot-spring wash tub with frothy bubbles
    tub = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = tub.load()
    wood_ol = (76, 52, 38, 255)
    wood_hi = (196, 144, 96, 255)
    wood_md = (158, 108, 68, 255)
    wood_sh = (118, 78, 48, 255)
    hoop = (122, 134, 148, 255)
    water = (122, 206, 232, 255)
    water_hi = (182, 236, 252, 255)
    foam = (250, 253, 255, 255)

    for y in range(10, 27):
        for x in range(4, 28):
            dx = (x - 15.5) / 11.5
            dy = (y - 14.5) / 4.8
            # Outer rim ellipse at y=10..18, sides down to 25
            in_top = (dx * dx + dy * dy) <= 1.0
            in_inner = (dx * dx * 1.35 + ((y - 14.5) / 3.4) ** 2) <= 1.0 and y <= 18
            if y <= 18 and in_top:
                if in_inner:
                    px[x, y] = water_hi if (x + y) % 5 == 0 else water
                else:
                    px[x, y] = wood_hi if y < 14 else wood_md
            elif 15 <= y <= 25 and abs(dx) <= 0.96 - max(0, (y - 22) * 0.05):
                if y in (19, 23):
                    px[x, y] = hoop
                else:
                    px[x, y] = wood_hi if x < 12 else (wood_md if x < 21 else wood_sh)

    # Clean outline around tub
    copy = tub.copy()
    cpx = copy.load()
    for y in range(9, 28):
        for x in range(3, 29):
            if cpx[x, y][3] == 0:
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if 0 <= nx < 32 and 0 <= ny < 32 and cpx[nx, ny][3] > 0:
                        px[x, y] = wood_ol
                        break
    # Cute soap bubbles floating above water
    for bx, by in ((10, 12), (11, 12), (10, 11), (15, 13), (16, 13), (20, 11), (21, 11), (20, 10), (13, 9), (18, 8)):
        px[bx, by] = foam
    tub.save(ICONS_DIR / "wash_tub_32x32.png")


def build_starter_tileset() -> None:
    """Create a cohesive hue-shifted 128x96 (8x6 tiles of 16x16) cluster-crafted tileset."""
    img = Image.new("RGBA", (128, 96), (0, 0, 0, 0))
    px = img.load()

    # Hue-shifted meadow moss ramp (warm yellow-green highlights -> cool pine-teal shadows)
    g_hi = (202, 228, 152, 255)
    g_base = (158, 200, 128, 255)
    g_mid = (138, 184, 118, 255)
    g_sh = (114, 162, 108, 255)
    g_deep = (84, 134, 96, 255)

    # Hue-shifted dirt ramp (warm cream -> caramel -> cool umber -> damp shoreline)
    d_hi = (232, 208, 166, 255)
    d_base = (206, 178, 138, 255)
    d_mid = (182, 152, 118, 255)
    d_sh = (150, 124, 98, 255)
    d_damp = (114, 98, 84, 255)

    # Hue-shifted bog water ramp (foam -> turquoise shallow -> teal mid -> indigo-teal deep)
    w_foam = (224, 248, 242, 255)
    w_shal = (146, 210, 212, 255)
    w_base = (98, 168, 184, 255)
    w_deep = (66, 122, 148, 255)

    def paint_cluster_tile(
        tx: int,
        ty: int,
        c_base: RGBA,
        clusters: List[Tuple[int, int, int, int, RGBA]],
    ) -> None:
        ox, oy = tx * 16, ty * 16
        for y in range(16):
            for x in range(16):
                px[ox + x, oy + y] = c_base
        for cx, cy, rx, ry, col in clusters:
            for y in range(max(0, cy - ry), min(16, cy + ry + 1)):
                for x in range(max(0, cx - rx), min(16, cx + rx + 1)):
                    if ((x - cx) / max(0.8, rx)) ** 2 + ((y - cy) / max(0.8, ry)) ** 2 <= 1.0:
                        px[ox + x, oy + y] = col

    # Row 0: Ground tiles (clean organic clusters, zero 1px static noise)
    paint_cluster_tile(0, 0, g_base, [
        (3, 4, 2, 1, g_mid), (11, 11, 3, 2, g_mid), (12, 10, 2, 1, g_sh),
        (5, 13, 2, 1, g_hi), (13, 3, 2, 1, g_hi),
    ])
    paint_cluster_tile(1, 0, g_base, [
        (4, 11, 3, 2, g_mid), (11, 4, 2, 2, g_mid), (8, 8, 2, 1, g_hi),
    ])
    # Cozy clover/grass blades on (1,0)
    for bx, by in ((5, 6), (6, 5), (11, 12), (12, 11), (13, 12)):
        px[16 + bx, by] = g_deep
        px[16 + bx, by - 1] = g_hi

    # (2,0) Buttercups on clustered moss
    paint_cluster_tile(2, 0, g_base, [(4, 5, 3, 2, g_mid), (11, 11, 3, 2, g_hi)])
    for fx, fy in ((4, 5), (11, 10), (7, 13)):
        px[32 + fx, fy] = (248, 224, 116, 255)
        px[32 + fx + 1, fy] = (255, 248, 198, 255)
        px[32 + fx, fy + 1] = g_deep

    # (3,0) Forget-me-nots
    paint_cluster_tile(3, 0, g_base, [(10, 5, 3, 2, g_mid), (4, 12, 3, 2, g_hi)])
    for fx, fy in ((5, 4), (10, 11)):
        px[48 + fx, fy] = (146, 206, 252, 255)
        px[48 + fx + 1, fy] = (255, 244, 178, 255)
        px[48 + fx, fy + 1] = g_deep

    # (4,0) Warm clustered dirt path
    paint_cluster_tile(4, 0, d_base, [
        (4, 4, 3, 2, d_hi), (11, 11, 3, 2, d_mid), (5, 12, 2, 1, d_mid), (12, 3, 2, 1, d_hi),
    ])
    # (5,0) Path with cozy stepping stones
    paint_cluster_tile(5, 0, d_base, [
        (3, 11, 2, 1, d_mid), (12, 4, 2, 1, d_hi),
    ])
    for sx, sy in ((4, 4), (10, 10)):
        for dy in range(3):
            for dx in range(4):
                c = d_hi if dy == 0 else (d_sh if dy == 2 else (178, 168, 158, 255))
                px[80 + sx + dx, sy + dy] = c

    # (6,0) Deep bog water with clustered ripples
    paint_cluster_tile(6, 0, w_base, [
        (5, 5, 3, 2, w_deep), (12, 11, 3, 2, w_deep), (8, 9, 2, 1, w_shal),
    ])
    for rx, ry in ((3, 4), (4, 4), (10, 11), (11, 11)):
        px[96 + rx, ry] = w_foam

    # (7,0) Bog water with blooming pink lotus / lilypad
    paint_cluster_tile(7, 0, w_base, [(4, 12, 3, 2, w_deep), (12, 4, 2, 2, w_shal)])
    for y in range(4, 12):
        for x in range(4, 12):
            if (x - 8) ** 2 + (y - 8) ** 2 <= 11 and not (x >= 9 and y == 8):
                px[112 + x, y] = (76, 138, 86, 255) if y > 9 else (112, 184, 102, 255)
    px[112 + 7, 6] = (246, 152, 178, 255)
    px[112 + 8, 6] = (255, 214, 224, 255)
    px[112 + 7, 5] = (255, 228, 236, 255)

    # Row 1 (y=16): Props & Shoreline
    # (0,1) Signpost with tiny hanging warm lantern!
    for y in range(8, 15):
        px[7, 16 + y] = (128, 88, 56, 255)
        px[8, 16 + y] = (96, 64, 44, 255)
    for y in range(2, 9):
        for x in range(2, 13):
            if y in (2, 8) or x in (2, 12):
                px[x, 16 + y] = (78, 52, 36, 255)
            else:
                px[x, 16 + y] = (214, 170, 118, 255) if y < 5 else (188, 144, 96, 255)
    px[4, 20] = px[5, 20] = px[7, 20] = px[8, 20] = px[9, 20] = (104, 72, 48, 255)
    # Tiny lantern hanging on right corner of signpost
    px[13, 21] = (86, 74, 72, 255)
    px[13, 22] = (255, 232, 132, 255)
    px[14, 22] = (255, 198, 86, 255)
    px[13, 23] = (246, 168, 64, 255)
    px[14, 23] = (86, 74, 72, 255)

    # (1,1) Fence H, (2,1) Fence post
    for x in range(16):
        px[16 + x, 22] = (176, 128, 84, 255)
        px[16 + x, 23] = (128, 88, 56, 255)
        px[16 + x, 27] = (176, 128, 84, 255)
    for px_ in (2, 13):
        for y in range(19, 31):
            px[16 + px_, y] = (192, 144, 96, 255)
            px[16 + px_ + 1, y] = (120, 82, 54, 255)
    for y in range(19, 31):
        px[32 + 7, y] = (192, 144, 96, 255)
        px[32 + 8, y] = (120, 82, 54, 255)

    # (3,1) Barter stump / penek with cozy wood rings
    for y in range(21, 31):
        for x in range(4, 12):
            px[48 + x, y] = (146, 102, 66, 255) if x < 9 else (106, 72, 48, 255)
        px[48 + 3, y] = (74, 50, 36, 255)
        px[48 + 12, y] = (74, 50, 36, 255)
    for x in range(4, 12):
        px[48 + x, 19] = (224, 186, 136, 255)
        px[48 + x, 20] = (198, 158, 110, 255)
        px[48 + x, 21] = (174, 136, 92, 255)
    px[48 + 7, 20] = px[48 + 8, 20] = (152, 114, 76, 255)

    # (4,1) Thorny bramble bush (trepuh corner)
    for y in range(18, 31):
        for x in range(2, 14):
            d2 = (x - 7.5) ** 2 / 34.0 + (y - 24.5) ** 2 / 28.0
            if d2 <= 1.0:
                if d2 > 0.78:
                    px[64 + x, y] = (54, 68, 48, 255)
                elif y < 23:
                    px[64 + x, y] = (108, 128, 86, 255)
                else:
                    px[64 + x, y] = (78, 96, 66, 255)
    for tx, ty in ((4, 20), (11, 21), (6, 27), (10, 26)):
        px[64 + tx, ty] = (138, 92, 78, 255)

    # (5,1) Bog shoreline transition (left=mossy grass -> damp soil -> shallow water -> foam dashes)
    for y in range(16, 32):
        wave = (y // 3) % 2
        for x in range(16):
            if x < 4 + wave:
                px[80 + x, y] = g_mid if (x + y) % 5 == 0 else g_base
            elif x < 6 + wave:
                px[80 + x, y] = d_damp
            elif x < 8 + wave:
                px[80 + x, y] = d_sh
            elif x < 12 + wave:
                px[80 + x, y] = w_shal
            else:
                px[80 + x, y] = w_base
        # Crisp white lapping dash on water edge
        if y % 4 in (0, 1):
            px[80 + 9 + wave, y] = w_foam

    # (6,1) Empty berry bush & (7,1) Full berry bush (clustered leaves)
    for bx_off, has_berries in ((96, False), (112, True)):
        puffs = [(7.5, 25.0, 5.5, 4.5), (5.0, 24.0, 3.5, 3.5), (10.0, 24.0, 3.5, 3.5), (7.5, 22.0, 4.0, 3.0)]
        for y in range(18, 31):
            for x in range(1, 15):
                inside = any(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0 for cx, cy, rx, ry in puffs)
                if inside:
                    edge = not all(
                        any(((nx - cx) / rx) ** 2 + ((ny - cy) / ry) ** 2 <= 1.0 for cx, cy, rx, ry in puffs)
                        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                    )
                    if edge:
                        px[bx_off + x, y] = (52, 86, 62, 255)
                    elif y < 22:
                        px[bx_off + x, y] = g_hi
                    elif y < 26:
                        px[bx_off + x, y] = (106, 174, 94, 255)
                    else:
                        px[bx_off + x, y] = (74, 132, 76, 255)
        if has_berries:
            for rx, ry in ((4, 23), (10, 22), (7, 25), (11, 26), (5, 27)):
                px[bx_off + rx, ry] = (232, 78, 108, 255)
                px[bx_off + rx + 1, ry] = (255, 198, 204, 255)

    # Rows 2..3 (y=32..63): Multi-cluster lush trees (32x32 each)
    def draw_cluster_tree(
        ox: int,
        oy: int,
        c_ol: RGBA,
        c_hi: RGBA,
        c_md: RGBA,
        c_sh: RGBA,
        c_deep: RGBA,
    ) -> None:
        # Ground shadow
        for y in range(26, 31):
            for x in range(7, 25):
                if ((x - 15.5) / 8.5) ** 2 + ((y - 28.5) / 2.2) ** 2 <= 1.0:
                    px[ox + x, oy + y] = (46, 68, 62, 86)
        # Bark trunk with warm highlight & root flare
        for y in range(18, 29):
            w_half = 4 if y >= 27 else 3
            for x in range(15 - w_half, 16 + w_half):
                px[ox + x, oy + y] = (158, 112, 74, 255) if x < 15 else ((124, 84, 56, 255) if x < 17 else (92, 62, 44, 255))
            px[ox + 15 - w_half - 1, oy + y] = (68, 46, 34, 255)
            px[ox + 16 + w_half, oy + y] = (68, 46, 34, 255)

        # 5 overlapping leaf clusters for rich silhouette
        blobs = [
            (15.5, 13.0, 10.5, 8.0),
            (9.5, 15.0, 6.2, 5.2),
            (21.5, 15.0, 6.2, 5.2),
            (11.5, 8.5, 6.0, 5.0),
            (19.5, 8.5, 6.0, 5.0),
            (15.5, 6.5, 6.5, 5.0),
        ]
        for y in range(1, 23):
            for x in range(2, 30):
                inside = any(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0 for cx, cy, rx, ry in blobs)
                if inside:
                    edge = not all(
                        any(((nx - cx) / rx) ** 2 + ((ny - cy) / ry) ** 2 <= 1.0 for cx, cy, rx, ry in blobs)
                        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                    )
                    if edge:
                        px[ox + x, oy + y] = c_ol
                    elif y < 7 or (y < 11 and (x < 13 or (17 <= x <= 21))):
                        px[ox + x, oy + y] = c_hi
                    elif y < 15:
                        px[ox + x, oy + y] = c_md
                    elif y < 19:
                        px[ox + x, oy + y] = c_sh
                    else:
                        px[ox + x, oy + y] = c_deep

    # Lush mossy emerald tree (0,2)..(1,3)
    draw_cluster_tree(
        0, 32,
        (51, 82, 67, 255),
        (194, 224, 136, 255),
        (144, 194, 114, 255),
        (104, 158, 92, 255),
        (74, 122, 78, 255),
    )
    # Warm golden-birch tree (2,2)..(3,3)
    draw_cluster_tree(
        32, 32,
        (76, 78, 54, 255),
        (242, 212, 126, 255),
        (214, 174, 92, 255),
        (174, 132, 72, 255),
        (134, 98, 60, 255),
    )

    # (4,2) Cattail reeds (16x32 at x=64..79, y=32..63)
    for rx, top_y in ((4, 37), (8, 34), (12, 39)):
        for y in range(top_y, 61):
            px[64 + rx, y] = (84, 136, 82, 255)
        # Cattail head
        for y in range(top_y + 1, top_y + 6):
            px[64 + rx, y] = (118, 74, 48, 255)
            px[64 + rx + 1, y] = (146, 94, 62, 255)
        # Reed leaf blade
        px[64 + rx - 1, 52] = (118, 172, 98, 255)
        px[64 + rx - 2, 50] = (144, 196, 114, 255)

    # (5,2) Mossy boulder + cute red mushrooms (16x16 at x=80..95, y=32..47)
    for y in range(36, 46):
        for x in range(82, 94):
            d2 = (x - 87.5) ** 2 / 28.0 + (y - 41.5) ** 2 / 18.0
            if d2 <= 1.0:
                if d2 > 0.76:
                    px[x, y] = (72, 82, 92, 255)
                elif y < 39:
                    px[x, y] = (138, 184, 114, 255)  # mossy cap!
                elif y < 42:
                    px[x, y] = (164, 172, 180, 255)
                else:
                    px[x, y] = (118, 126, 138, 255)
    # Little red-cap mushroom beside rock
    px[93, 45] = (242, 232, 212, 255)
    px[92, 44] = px[93, 44] = px[94, 44] = (224, 84, 96, 255)
    px[93, 43] = (255, 242, 236, 255)

    img.save(TILES_DIR / "meadow_16x16.png")


def main() -> None:
    base_sheet = build_base_sheet()
    base_sheet.save(SPRITES_DIR / "popushok_base_32x32.png")

    for acc in ("none", "snowflake", "crown_gold", "crown_grey", "trepuh_burrs"):
        build_accessory_sheet(acc).save(ACC_DIR / f"{acc}_32x32.png")

    build_icons()
    build_starter_tileset()
    print("Built all modular sprites, accessories, icons, and starter tileset.")


if __name__ == "__main__":
    main()
