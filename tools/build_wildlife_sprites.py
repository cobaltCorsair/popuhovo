#!/usr/bin/env python3
"""Generate crisp pixel-art sprites for Popuhovo butterflies, songbirds, dragonflies, bees, and night moths."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
WILDLIFE_DIR = PROJECT_ROOT / "assets/original/wildlife"
MEADOW_TILE = PROJECT_ROOT / "assets/placeholder/glade_nest/glade_meadow_tiles.png"
CHECK_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/wildlife_sprites_check.png"
)

RGBA = tuple[int, int, int, int]


def draw_grid(grid: list[str], pal: dict[str, RGBA]) -> Image.Image:
    h = len(grid)
    w = len(grid[0])
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y, row in enumerate(grid):
        for x, ch in enumerate(row):
            if ch != "." and ch in pal:
                px[x, y] = pal[ch]
    return im


def build_butterflies() -> list[tuple[str, list[Image.Image]]]:
    o: RGBA = (36, 22, 16, 255)
    b_body: RGBA = (52, 36, 28, 255)

    # 1. Swallowtail (Махаон) 15x11 — tailed wings, yellow cream, dark veins, blue & red tail spots
    swal_0 = [
        "..oooo...oooo..",
        ".oAAAAo.oAAAAo.",
        "oAAoAAoBoAAoAAo",
        "oAAoAAoBoAAoAAo",
        ".ooooo.B.ooooo.",
        "..oAAKoBoKAo...",
        "..oCoo.B.ooCo..",
        "..oAo.....oAo..",
        "...o.......o...",
        "...............",
        "...............",
    ]
    swal_1 = [
        "...ooo...ooo...",
        "..oAAAo.oAAAo..",
        ".oAoAAoBoAAoAo.",
        ".oAAAAoBoAAAAo.",
        "..oooo.B.oooo..",
        "..oCKo.B.oKCo..",
        "...oAo...oAo...",
        "...oo.....oo...",
        "...............",
        "...............",
        "...............",
    ]
    swal_2 = [
        "....oooo.......",
        "...oAAAAo......",
        "...oAoAAo......",
        "....oAAABo.....",
        "....oCCKBo.....",
        ".....oAAo......",
        "......oAo......",
        ".......o.......",
        "...............",
        "...............",
        "...............",
    ]

    # 2. Peacock butterfly (Павлиний глаз) 13x10 — broad burgundy wings with cyan-gold eyespots
    peac_0 = [
        ".oooo...oooo.",
        "oAAYAo.oAYAAo",
        "oACCBoBoBCCAo",
        "oAAAAoBoAAAAo",
        ".oooo.B.oooo.",
        ".oAAKoBoKAAo.",
        ".oACCoooCCAo.",
        "..oooo.oooo..",
        ".............",
        ".............",
    ]
    peac_1 = [
        "..ooo...ooo..",
        ".oAYAo.oAYAo.",
        ".oACBoBoBCAo.",
        ".oAAAoBoAAAo.",
        "..ooo.B.ooo..",
        "..oAKoBoKAo..",
        "..oCCo.oCCo..",
        "...ooo.ooo...",
        ".............",
        ".............",
    ]
    peac_2 = [
        "...oooo......",
        "..oAAYAo.....",
        "..oACCBo.....",
        "...oAAABo....",
        "...oAKBo.....",
        "...oCCo......",
        "....ooo......",
        ".............",
        ".............",
        ".............",
    ]

    # 3. Brimstone (Лимонница) 11x8 — pointed leaf-shaped lemon wings with warm orange center dot
    brim_0 = [
        ".ooo...ooo.",
        "oAAAoooAAAo",
        "oACAoBoACAo",
        "oAAAoBoAAAo",
        ".ooooBoooo.",
        "..oAAoAAo..",
        "...oo.oo...",
        "...........",
    ]
    brim_1 = [
        "..oo...oo..",
        ".oAAo.oAAo.",
        ".oACoBoCAo.",
        ".oAAoBoAAo.",
        "..oooBooo..",
        "...oAoAo...",
        "....o.o....",
        "...........",
    ]
    brim_2 = [
        "...oooo....",
        "..oAAAAo...",
        "..oACAAo...",
        "...oAABo...",
        "...oAABo...",
        "....ooo....",
        "...........",
        "...........",
    ]

    # 4. Meadow white (Белянка) 11x8 — airy ivory oval wings with slate-charcoal tips
    wht_0 = [
        ".ooo...ooo.",
        "oCCAo.oACCo",
        "oAAoBoBoAAo",
        "oAAAoBoAAAo",
        ".ooo.B.ooo.",
        "..oAAoAAo..",
        "...oo.oo...",
        "...........",
    ]
    wht_1 = [
        "..oo...oo..",
        ".oCAo.oACo.",
        ".oAAoBoAAo.",
        ".oAAoBoAAo.",
        "..oo.B.oo..",
        "...oAoAo...",
        "....o.o....",
        "...........",
    ]
    wht_2 = [
        "...ooo.....",
        "..oCCAo....",
        "..oAAAo....",
        "...oAABo...",
        "...oAAo....",
        "....oo.....",
        "...........",
        "...........",
    ]

    # 5. Tiny Azure Blue (Голубянка) 9x7 — dainty miniature sky-blue wings with silver edge
    blue_0 = [
        ".oo...oo.",
        "oAAoBoAAo",
        "oCCoBoCCo",
        ".oo.B.oo.",
        ".oAoBoAo.",
        "..oo.oo..",
        ".........",
    ]
    blue_1 = [
        "..o...o..",
        ".oAoBoAo.",
        ".oCoBoCo.",
        "..o.B.o..",
        "..oAoAo..",
        "...o.o...",
        ".........",
    ]
    blue_2 = [
        "..ooo....",
        ".oAAAo...",
        ".oCCBo...",
        "..oABo...",
        "...oo....",
        ".........",
        ".........",
    ]

    luna_open = [
        ".ooo...ooo.",
        "oAAAo.oAAAo",
        "oABAoBoABAo",
        "oAAAoBoAAAo",
        ".ooo.B.ooo.",
        ".oCCoBoCCo.",
        ".oACo.oCAo.",
        ".oAo...oAo.",
        "..o.....o..",
    ]
    luna_flap = [
        "...ooooo...",
        "..oAABAAo..",
        "..oABABAo..",
        "..oAACAAo..",
        "...oABAo...",
        "...oCCo....",
        "...oAo.....",
        "....o......",
        "...........",
    ]

    butterflies: list[tuple[str, dict[str, RGBA], list[list[str]]]] = [
        (
            "butterfly_swallowtail",
            {"o": o, "B": b_body, "A": (252, 234, 118, 255), "K": (110, 198, 252, 255), "C": (222, 68, 72, 255)},
            [swal_0, swal_1, swal_2],
        ),
        (
            "butterfly_peacock",
            {"o": o, "B": b_body, "A": (178, 58, 52, 255), "Y": (246, 206, 78, 255), "C": (98, 196, 246, 255), "K": (152, 118, 224, 255)},
            [peac_0, peac_1, peac_2],
        ),
        (
            "butterfly_brimstone",
            {"o": o, "B": b_body, "A": (236, 242, 92, 255), "C": (242, 154, 48, 255)},
            [brim_0, brim_1, brim_2],
        ),
        (
            "butterfly_white",
            {"o": o, "B": b_body, "A": (248, 246, 236, 255), "C": (82, 86, 98, 255)},
            [wht_0, wht_1, wht_2],
        ),
        (
            "butterfly_blue",
            {"o": o, "B": b_body, "A": (114, 198, 252, 255), "C": (224, 244, 255, 255)},
            [blue_0, blue_1, blue_2],
        ),
    ]

    res = []
    for name, pal, grids in butterflies:
        frames = []
        for idx, gr in enumerate(grids):
            im = draw_grid(gr, pal)
            im.save(WILDLIFE_DIR / f"{name}_{idx}.png")
            frames.append(im)
        res.append((name, frames))

    luna_pal = {"o": (46, 76, 68, 255), "B": (222, 238, 198, 255), "A": (194, 252, 214, 255), "C": (252, 242, 168, 255)}
    l0 = draw_grid(luna_open, luna_pal)
    l1 = draw_grid(luna_flap, luna_pal)
    l0.save(WILDLIFE_DIR / "moth_luna_0.png")
    l1.save(WILDLIFE_DIR / "moth_luna_1.png")
    res.append(("moth_luna", [l0, l1]))
    return res


def build_birds() -> list[tuple[str, list[Image.Image]]]:
    o: RGBA = (32, 22, 18, 255)
    beak: RGBA = (236, 176, 58, 255)
    eye: RGBA = (24, 18, 16, 255)
    cheek: RGBA = (246, 244, 236, 255)
    leg: RGBA = (128, 86, 56, 255)

    # 12x10 cute plump songbird facing RIGHT (H = head cap, W = wing, B = belly/breast)
    bird_idle = [
        "....oooo....",
        "...oHHHHo...",
        "..oHHKKeeoo.",
        "..oHHKKHHoY.",
        ".oWWWWWBoo..",
        "oWWWWWBBBB..",
        ".oooWWBBBo..",
        "...ooooooo..",
        "....L...L...",
        "............",
    ]
    bird_peck = [
        "............",
        "............",
        ".....oooo...",
        ".oo.oHHHHo..",
        "oWWoHHKKeeoo",
        ".oWWWWWBBoY.",
        "..oWWWBBBo..",
        "...ooooooo..",
        "....L...L...",
        "............",
    ]
    bird_fly0 = [
        "..oooo......",
        ".oWWWWo.....",
        "..oWWWWooo..",
        "...oWWWHHHo.",
        "..oHHHHKKeeo",
        ".ooBBBBHHoY.",
        "oWWoooBBoo..",
        ".oo...ooo...",
        "............",
        "............",
    ]
    bird_fly1 = [
        "....oooo....",
        "...oHHHHo...",
        "..oHHKKeeoo.",
        ".oWWWHHHHoY.",
        "oWWBBBBBo...",
        ".ooWWBBoo...",
        "..oWWWWo....",
        "...oooo.....",
        "............",
        "............",
    ]

    species = [
        (
            "bird_tit",  # Синичка
            {
                "o": o, "Y": beak, "e": eye, "K": cheek, "L": leg,
                "H": (44, 52, 68, 255),
                "W": (118, 146, 108, 255),
                "B": (244, 212, 74, 255),
            },
        ),
        (
            "bird_robin",  # Малиновка
            {
                "o": o, "Y": beak, "e": eye, "K": (238, 134, 72, 255), "L": leg,
                "H": (146, 102, 68, 255),
                "W": (126, 84, 54, 255),
                "B": (236, 114, 58, 255),
            },
        ),
        (
            "bird_bullfinch",  # Снегирь
            {
                "o": o, "Y": beak, "e": eye, "K": (52, 46, 52, 255), "L": leg,
                "H": (44, 42, 48, 255),
                "W": (122, 132, 146, 255),
                "B": (224, 72, 74, 255),
            },
        ),
        (
            "bird_bluetit",  # Лазоревка
            {
                "o": o, "Y": beak, "e": eye, "K": cheek, "L": leg,
                "H": (72, 152, 224, 255),
                "W": (88, 166, 228, 255),
                "B": (244, 218, 96, 255),
            },
        ),
    ]

    res = []
    for name, pal in species:
        frames = []
        for suf, grid in [("idle", bird_idle), ("peck", bird_peck), ("fly0", bird_fly0), ("fly1", bird_fly1)]:
            im = draw_grid(grid, pal)
            im.save(WILDLIFE_DIR / f"{name}_{suf}.png")
            frames.append(im)
        res.append((name, frames))
    return res


def build_misc() -> list[tuple[str, list[Image.Image]]]:
    res = []
    # Dragonfly 13x9
    df_pal = {
        "o": (32, 56, 62, 255),
        "T": (88, 218, 214, 255),
        "W": (224, 248, 255, 255),
        "E": (54, 142, 212, 255),
    }
    df_0 = [
        "...ooo..ooo..",
        "..oWWWo.oWWo.",
        "..oWWo...oWo.",
        "oooTTTTTTTTTo",
        ".oWoooEEEoo..",
        "..oWWo.oWWo..",
        "...ooo..ooo..",
        ".............",
        ".............",
    ]
    df_1 = [
        "....ooo.oo...",
        "...oWWooWWo..",
        "...oWWoWWo...",
        "oooTTTTTTTTTo",
        "....ooEEEoo..",
        "...oWWo.oWo..",
        "....oo...o...",
        ".............",
        ".............",
    ]
    d0 = draw_grid(df_0, df_pal)
    d1 = draw_grid(df_1, df_pal)
    d0.save(WILDLIFE_DIR / "dragonfly_0.png")
    d1.save(WILDLIFE_DIR / "dragonfly_1.png")
    res.append(("dragonfly", [d0, d1]))

    # Fuzzy bumblebee 8x7
    bee_pal = {
        "o": (34, 22, 16, 255),
        "Y": (248, 206, 54, 255),
        "B": (66, 46, 32, 255),
        "W": (240, 248, 255, 255),
    }
    bee_0 = [
        ".oo.oo..",
        "oWWoWWo.",
        ".ooooooo",
        "oYBYBYBo",
        "oYBYBYBo",
        ".oooooo.",
        "........",
    ]
    bee_1 = [
        "..oooo..",
        ".oWWWWo.",
        ".ooooooo",
        "oYBYBYBo",
        "oYBYBYBo",
        ".oooooo.",
        "........",
    ]
    b0 = draw_grid(bee_0, bee_pal)
    b1 = draw_grid(bee_1, bee_pal)
    b0.save(WILDLIFE_DIR / "bumblebee_0.png")
    b1.save(WILDLIFE_DIR / "bumblebee_1.png")
    res.append(("bumblebee", [b0, b1]))

    # Dandelion puff seed 5x5
    seed_pal = {"W": (252, 250, 242, 235), "C": (222, 212, 186, 220)}
    seed_im = draw_grid(["..W..", ".WCW.", "WCWCW", "..C..", "..C.."], seed_pal)
    seed_im.save(WILDLIFE_DIR / "dandelion_seed.png")
    res.append(("dandelion_seed", [seed_im]))
    return res


def main() -> None:
    WILDLIFE_DIR.mkdir(parents=True, exist_ok=True)
    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)

    groups = build_butterflies() + build_birds() + build_misc()

    # Render 4x contact sheet over meadow grass
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    cols = 4
    rows = len(groups)
    cw, ch = 560, rows * 58 + 24
    chk = Image.new("RGBA", (cw, ch), (103, 168, 56, 255))
    for gy in range(0, ch, meadow.height):
        for gx in range(0, cw, meadow.width):
            chk.paste(meadow, (gx, gy))
    d = ImageDraw.Draw(chk)
    for r_i, (name, frames) in enumerate(groups):
        y = 14 + r_i * 58
        d.text((14, y + 14), name, fill=(255, 248, 224, 255))
        x = 180
        for fr in frames:
            z = fr.resize((fr.width * 4, fr.height * 4), Image.Resampling.NEAREST)
            chk.alpha_composite(z, (x, y + (48 - z.height) // 2))
            x += z.width + 18
    chk.save(CHECK_PATH)
    print(f"Generated {len(groups)} wildlife groups into {WILDLIFE_DIR}")
    print("Saved 4x visual check:", CHECK_PATH)


if __name__ == "__main__":
    main()
