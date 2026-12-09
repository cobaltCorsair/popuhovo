#!/usr/bin/env python3
"""Generate Lorebook-accurate sprites, portraits, accessories, and clue icons for Story Side-Quests."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
ORIG_DIR = PROJECT_ROOT / "assets/original"
UI_DIR = ORIG_DIR / "ui"
ACC_DIR = ORIG_DIR / "sprites/accessories"
ICONS_DIR = ORIG_DIR / "icons"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/quest_npcs_check.png"
)


def _build_strawberry_bow_accessory() -> None:
    """128x32 (4 frames) sprite accessory: delicate pink хохолок (tuft) + tiny crimson berry bow."""
    im = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    px = im.load()
    # Align head-anchor directly matching snowflake_32x32.png (frames 0/1 slightly lower, frames 2/3 higher)
    anchors = [(15, 10), (15, 11), (15, 8), (15, 8)]

    ol = (92, 48, 64, 255)
    tuft_hi = (255, 224, 236, 255)
    tuft_md = (244, 174, 200, 255)
    bow_hi = (255, 128, 152, 255)
    bow_md = (224, 64, 96, 255)
    bow_sh = (162, 32, 62, 255)
    dot_gold = (255, 234, 132, 255)

    for f_idx, (ax, ay) in enumerate(anchors):
        bx = f_idx * 32 + ax
        # Soft little pink feather tuft rising between ears
        for dx, dy, c in [
            (-1, -4, ol), (0, -5, ol), (1, -4, ol),
            (-1, -3, tuft_hi), (0, -4, tuft_hi), (1, -3, tuft_md),
            (0, -3, tuft_hi), (0, -2, tuft_md),
        ]:
            px[bx + dx, ay + dy] = c
        # Tiny symmetrical crimson strawberry bow
        for dx, dy, c in [
            (-3, -2, ol), (-3, -1, ol), (-2, -3, ol), (-2, 0, ol),
            (3, -2, ol), (3, -1, ol), (2, -3, ol), (2, 0, ol),
            (-1, -1, bow_sh), (1, -1, bow_sh),
            (-2, -2, bow_hi), (-2, -1, bow_md),
            (2, -2, bow_hi), (2, -1, bow_md),
            (0, -1, dot_gold), (0, -2, bow_hi),
        ]:
            px[bx + dx, ay + dy] = c

    out_path = ACC_DIR / "strawberry_bow_32x32.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    im.save(out_path)
    print("Saved", out_path)


def _decorate_strawberry_portraits() -> None:
    """Add delicate pink tuft + tiny berry bow onto portrait_strawberry_popuh frames."""
    # First re-generate clean pink frames from mint_popuh base so repeated runs never double-paint!
    ol = (92, 54, 70, 255)
    tuft_hi = (255, 232, 242, 255)
    tuft_md = (244, 178, 202, 255)
    bow_hi = (255, 134, 158, 255)
    bow_md = (228, 66, 98, 255)
    bow_sh = (164, 34, 62, 255)
    center_gold = (255, 236, 146, 255)

    for suf in ("", "_blink", "_talk"):
        src = Image.open(UI_DIR / f"portrait_mint_popuh{suf}.png").convert("RGBA")
        out = src.copy()
        px = out.load()
        for y in range(out.height):
            for x in range(out.width):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                is_dark = max(r, g, b) < 96
                is_pink = (r > g + 14) and (r > b + 8) and not is_dark and (y <= 15 or (21 <= x <= 26 and 27 <= y <= 31) or (46 <= x <= 52 and 27 <= y <= 31))
                in_left_iris = (26 <= x <= 33) and (21 <= y <= 27)
                in_right_iris = (43 <= x <= 50) and (21 <= y <= 27)
                is_eye_glint = (in_left_iris or in_right_iris) and (r >= 220 and g >= 220 and b >= 220)
                is_eye = (suf != "_blink") and (in_left_iris or in_right_iris) and (b > r + 14) and (max(r, g, b) < 238) and not is_dark and not is_eye_glint
                lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0

                if is_eye_glint:
                    px[x, y] = (255, 250, 255, a)
                elif is_eye:
                    # Soft rosy-grey / emerald-petal tint per Lorebook & cozy harmony
                    px[x, y] = (min(255, int(r * 0.92 + 24)), max(36, int(g * 0.74)), min(255, int(b * 0.86 + 18)), a)
                elif is_pink:
                    px[x, y] = (min(255, r + 8), max(0, int(g * 0.86)), max(0, int(b * 0.88)), a)
                elif is_dark:
                    px[x, y] = (min(255, r + 26), max(0, g - 2), min(255, b + 8), a)
                else:
                    px[x, y] = (
                        min(255, int(84 + 171 * lum)),
                        min(255, int(52 + 166 * lum)),
                        min(255, int(62 + 166 * lum)),
                        a,
                    )

        # Paint fluffy tuft (хохолок) & tiny crimson bow at center forehead dome (cx=35, y=3..11)
        cx, cy = 35, 9
        for dx, dy in [(-2, -4), (-1, -5), (0, -6), (1, -5), (2, -4), (2, -3)]:
            px[cx + dx, cy + dy] = ol
        for dx, dy, c in [
            (-1, -4, tuft_hi), (0, -5, tuft_hi), (1, -4, tuft_hi),
            (-1, -3, tuft_hi), (0, -4, tuft_hi), (1, -3, tuft_md),
            (0, -3, tuft_hi), (1, -2, tuft_md),
        ]:
            px[cx + dx, cy + dy] = c
        # Bow ribbon loops & knot sitting cleanly across x=30..40, y=7..11
        bow_pixels = [
            (-5, -1, ol), (-5, 0, ol), (-5, 1, ol),
            (-4, -2, ol), (-3, -2, ol), (-2, -1, ol), (-4, 2, ol), (-3, 2, ol), (-2, 1, ol),
            (5, -1, ol), (5, 0, ol), (5, 1, ol),
            (4, -2, ol), (3, -2, ol), (2, -1, ol), (4, 2, ol), (3, 2, ol), (2, 1, ol),
            (-1, -1, ol), (0, -1, ol), (1, -1, ol), (-1, 1, ol), (0, 1, ol), (1, 1, ol),
            (-4, -1, bow_hi), (-3, -1, bow_hi), (-4, 0, bow_md), (-3, 0, bow_md), (-4, 1, bow_sh), (-3, 1, bow_sh), (-2, 0, bow_sh),
            (4, -1, bow_hi), (3, -1, bow_hi), (4, 0, bow_md), (3, 0, bow_md), (4, 1, bow_sh), (3, 1, bow_sh), (2, 0, bow_sh),
            (-1, 0, bow_md), (1, 0, bow_md), (0, 0, center_gold),
        ]
        for dx, dy, c in bow_pixels:
            px[cx + dx, cy + dy] = c

        dst = UI_DIR / f"portrait_strawberry_popuh{suf}.png"
        out.save(dst)
        print("Saved", dst)


def _build_recolored_portraits() -> None:
    """Generate blueberry_popuh, healer_popuh, and lingon_popuh portraits from mint_popuh base."""
    for sp in ("blueberry_popuh", "healer_popuh", "lingon_popuh"):
        for suf in ("", "_blink", "_talk"):
            src = Image.open(UI_DIR / f"portrait_mint_popuh{suf}.png").convert("RGBA")
            px = src.load()
            for y in range(src.height):
                for x in range(src.width):
                    r, g, b, a = px[x, y]
                    if a == 0:
                        continue
                    is_dark = max(r, g, b) < 96
                    is_pink = (r > g + 14) and (r > b + 8) and not is_dark and (y <= 15 or (21 <= x <= 26 and 27 <= y <= 31) or (46 <= x <= 52 and 27 <= y <= 31))
                    in_left_iris = (26 <= x <= 33) and (21 <= y <= 27)
                    in_right_iris = (43 <= x <= 50) and (21 <= y <= 27)
                    is_eye_glint = (in_left_iris or in_right_iris) and (r >= 218 and g >= 218 and b >= 218)
                    is_eye = (suf != "_blink") and (in_left_iris or in_right_iris) and (b > r + 14) and (max(r, g, b) < 238) and not is_dark and not is_eye_glint
                    lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0

                    if sp == "blueberry_popuh":
                        if is_eye_glint:
                            px[x, y] = (250, 240, 255, a)
                        elif is_eye:
                            px[x, y] = (
                                min(255, int(86 + 135 * lum)),
                                min(255, int(48 + 90 * lum)),
                                min(255, int(172 + 83 * lum)),
                                a,
                            )
                        elif is_pink:
                            # Violet inner ears & lavender-berry cheek blush per Lorebook
                            px[x, y] = (
                                min(255, int(92 + 96 * lum)),
                                max(36, int(52 + 64 * lum)),
                                min(255, int(138 + 96 * lum)),
                                a,
                            )
                        elif is_dark:
                            px[x, y] = (24, 18, 42, a)
                        else:
                            # Rich deep blueberry-violet / lavender fur shading
                            px[x, y] = (
                                max(28, min(215, int(24 + 132 * (lum ** 1.15)))),
                                max(24, min(204, int(20 + 112 * (lum ** 1.2)))),
                                max(58, min(255, int(58 + 178 * lum))),
                                a,
                            )
                    elif sp == "healer_popuh":
                        if is_eye_glint:
                            px[x, y] = (252, 255, 255, a)
                        elif is_eye:
                            # Vivid sky-blue albino eyes
                            px[x, y] = (
                                max(24, int(r * 0.45)),
                                min(255, int(104 + 105 * lum)),
                                min(255, int(172 + 83 * lum)),
                                a,
                            )
                        elif is_pink:
                            px[x, y] = (min(255, r + 6), min(255, int(g * 0.94 + 8)), min(255, int(b * 0.96 + 12)), a)
                        elif is_dark:
                            px[x, y] = (72, 86, 114, a)
                        else:
                            # Pure crisp snow-white albino fur with cool slate-blue shadows
                            px[x, y] = (
                                min(255, int(156 + 99 * lum)),
                                min(255, int(166 + 89 * lum)),
                                min(255, int(186 + 69 * lum)),
                                a,
                            )
                    elif sp == "lingon_popuh":
                        is_bright_glint = (in_left_iris or in_right_iris) and (min(r, g, b) >= 200 or lum >= 0.84)
                        is_iris_core = (suf != "_blink") and (in_left_iris or in_right_iris) and (b > r + 24) and (max(r, g, b) < 238) and not is_dark and not is_bright_glint
                        if is_bright_glint:
                            px[x, y] = (252, 255, 248, a)
                        elif is_iris_core:
                            px[x, y] = (
                                min(255, int(44 + 86 * lum)),
                                min(255, int(116 + 124 * lum)),
                                min(255, int(42 + 68 * lum)),
                                a,
                            )
                        elif is_pink:
                            px[x, y] = (
                                min(255, int(198 + 57 * lum)),
                                min(255, int(102 + 86 * lum)),
                                min(255, int(108 + 84 * lum)),
                                a,
                            )
                        elif is_dark:
                            px[x, y] = (74, 28, 40, a)
                        else:
                            px[x, y] = (
                                min(255, int(134 + 121 * lum)),
                                max(36, min(192, int(28 + 138 * (lum ** 1.35)))),
                                max(44, min(186, int(36 + 126 * (lum ** 1.4)))),
                                a,
                            )

            dst = UI_DIR / f"portrait_{sp}{suf}.png"
            src.save(dst)
            print("Saved", dst)


def _build_healer_trepuh_portraits() -> None:
    """Create dusty white-grey albino trepuh portrait frames (Healer Trepuh in bramble/mud state)."""
    for suf in ("", "_blink", "_talk"):
        src = Image.open(UI_DIR / f"portrait_wild_trepuh{suf}.png").convert("RGBA")
        px = src.load()
        for y in range(src.height):
            for x in range(src.width):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                is_dark = max(r, g, b) < 86
                is_eye = (suf != "_blink") and (19 <= y <= 31) and (b > r + 14) and not is_dark
                if is_eye:
                    # Bright clear sky-blue eyes
                    px[x, y] = (max(24, int(r * 0.7)), min(255, g + 16), min(255, b + 24), a)
                elif is_dark:
                    px[x, y] = (62, 60, 68, a)
                else:
                    # Dusty albino white-grey (preserving green/brown twig burrs cleanly)
                    is_twig = (g > r + 8 and g > b + 6) or (r > b + 28)
                    if not is_twig:
                        lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
                        px[x, y] = (
                            min(242, int(112 + 128 * lum)),
                            min(244, int(114 + 128 * lum)),
                            min(248, int(122 + 126 * lum)),
                            a,
                        )
        dst = UI_DIR / f"portrait_healer_trepuh{suf}.png"
        src.save(dst)
        print("Saved", dst)


def _build_snezhik_nostar_portraits() -> None:
    """Remove the floating filigree snowflake between ears on portrait_snezhik for the stolen-snowflake quest."""
    ol = (91, 105, 130, 255)
    fur_hi = (255, 253, 248, 255)
    fur_mid = (241, 244, 250, 255)
    dome_y = {
        30: 15, 31: 15,
        32: 14, 33: 14, 34: 13, 35: 13, 36: 13, 37: 13, 38: 13, 39: 13, 40: 13, 41: 13,
        42: 14, 43: 14, 44: 15, 45: 15, 46: 15,
    }
    for suf in ("", "_blink", "_talk"):
        src = Image.open(UI_DIR / f"portrait_snezhik{suf}.png").convert("RGBA")
        px = src.load()
        # Clear floating snowflake between ears (x=29..47, y=0..16)
        for y in range(0, 17):
            for x in range(29, 48):
                r, g, b, a = px[x, y]
                if a > 0 and (b > r + 8 or y <= 14):
                    px[x, y] = (0, 0, 0, 0)
        # Paint clean continuous rounded snowy forehead contour between ears
        for x, dy in dome_y.items():
            px[x, dy] = ol
            px[x, dy + 1] = fur_mid
            for yy in range(dy + 2, 20):
                px[x, yy] = fur_hi
        dst = UI_DIR / f"portrait_snezhik_nostar{suf}.png"
        src.save(dst)
        print("Saved", dst)


def _build_clue_icons() -> None:
    """Create 24x24 clue icons: clue_poem.png and clue_snowflake.png."""
    ICONS_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Rolled berry-ink parchment with tiny paw smudge
    poem = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(poem)
    d.rounded_rectangle((4, 3, 19, 20), radius=3, fill=(248, 234, 198, 255), outline=(66, 38, 22, 255), width=2)
    d.rectangle((6, 5, 17, 6), fill=(255, 248, 226, 255))
    for ly in (8, 11, 14):
        d.line((7, ly, 16 if ly < 14 else 13, ly), fill=(116, 62, 128, 255), width=1)
    # Tiny muddy green herb/paw print at bottom-right
    d.rectangle((14, 15, 16, 17), fill=(68, 134, 72, 255))
    d.point((13, 14), fill=(68, 134, 72, 255))
    d.point((15, 13), fill=(68, 134, 72, 255))
    d.point((17, 14), fill=(68, 134, 72, 255))
    poem.save(ICONS_DIR / "clue_poem.png")

    # 2. Filigree ice snowflake
    sf = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    ds = ImageDraw.Draw(sf)
    glow = (146, 218, 255, 255)
    core = (242, 252, 255, 255)
    ol = (64, 112, 168, 255)
    ds.line((12, 3, 12, 20), fill=ol, width=3)
    ds.line((3, 12, 20, 12), fill=ol, width=3)
    ds.line((5, 5, 18, 18), fill=ol, width=2)
    ds.line((18, 5, 5, 18), fill=ol, width=2)
    ds.line((12, 4, 12, 19), fill=glow, width=2)
    ds.line((4, 12, 19, 12), fill=glow, width=2)
    ds.line((6, 6, 17, 17), fill=glow, width=1)
    ds.line((17, 6, 6, 17), fill=glow, width=1)
    for cx, cy in [(12, 12), (12, 5), (12, 18), (5, 12), (18, 12)]:
        ds.point((cx, cy), fill=core)
    sf.save(ICONS_DIR / "clue_snowflake.png")
    print("Saved clue icons")


def _build_preview() -> None:
    cell = 84
    sheet = Image.new("RGBA", (cell * 5 + 24, cell * 2 + 24), (42, 34, 30, 255))
    d = ImageDraw.Draw(sheet)
    items = [
        ("strawberry_popuh", ""),
        ("blueberry_popuh", ""),
        ("healer_trepuh", ""),
        ("healer_popuh", ""),
        ("snezhik_nostar", ""),
        ("strawberry_popuh", "_talk"),
        ("blueberry_popuh", "_talk"),
        ("healer_trepuh", "_talk"),
        ("healer_popuh", "_blink"),
        ("snezhik_nostar", "_talk"),
    ]
    for i, (sp, suf) in enumerate(items):
        cx = 12 + (i % 5) * cell
        cy = 12 + (i // 5) * cell
        d.rectangle((cx, cy, cx + cell - 6, cy + cell - 6), fill=(246, 236, 210, 255) if i < 5 else (82, 128, 66, 255))
        im = Image.open(UI_DIR / f"portrait_{sp}{suf}.png").convert("RGBA")
        sheet.alpha_composite(im, (cx + (cell - 6 - im.width) // 2, cy + (cell - 6 - im.height) // 2))

    # Stamp strawberry_bow accessory zoomed + clue icons in corner
    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    big = sheet.resize((sheet.width * 3, sheet.height * 3), Image.Resampling.NEAREST)
    big.save(CHECK_OUT)
    print("Saved contact sheet", CHECK_OUT)


def main() -> None:
    _build_strawberry_bow_accessory()
    _decorate_strawberry_portraits()
    _build_recolored_portraits()
    _build_healer_trepuh_portraits()
    _build_snezhik_nostar_portraits()
    _build_clue_icons()
    _build_preview()


if __name__ == "__main__":
    main()
