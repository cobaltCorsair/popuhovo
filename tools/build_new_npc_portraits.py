#!/usr/bin/env python3
"""Repair crownless ear/forehead silhouette on mint_popuh and rebuild gnezdyuh, solar_popuh & strawberry_popuh."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/ear_fix_check.png"
)


def _repair_mint_head_and_ears(im: Image.Image) -> Image.Image:
    """Fix cropped ear tips, missing inner ear outlines, and harsh flat bar between ears."""
    # Ensure 68x53 canvas with 1px breathing space at y=0 for closed ear-tip outlines.
    if im.height == 52:
        canvas = Image.new("RGBA", (68, 53), (0, 0, 0, 0))
        canvas.paste(im, (0, 1))
    else:
        canvas = im.copy()

    px = canvas.load()
    # Exact mint portrait colors matching the rest of the head
    ol = (48, 52, 76, 255)      # crisp dark outline
    ol_soft = (88, 96, 122, 255) # gentle AA outline on diagonal/tips
    fur_hi = (220, 255, 234, 255)
    fur_mid = (210, 248, 224, 255)
    fur_sh = (182, 226, 198, 255)
    ear_p1 = (248, 192, 186, 255)
    ear_p2 = (238, 162, 156, 255)

    # Erase the entire top ear & forehead area cleanly so ZERO old pink/fur scraps remain behind outlines
    for yy in range(0, 12):
        for xx in range(13, 60):
            px[xx, yy] = (0, 0, 0, 0)

    # Clear old pink/ear interior pixels cleanly on y=11..15 before repainting smooth base
    for yy in range(11, 16):
        for xx in range(15, 57):
            px[xx, yy] = (0, 0, 0, 0) if xx in (15, 56) and yy <= 12 else fur_hi

    # Repaint smooth outer contour for upper cheeks (y=11..16)
    left_cheek_ol = {11: 15, 12: 15, 13: 15, 14: 15, 15: 15, 16: 16}
    right_cheek_ol = {11: 55, 12: 55, 13: 55, 14: 55, 15: 55, 16: 54}
    for yy in range(11, 17):
        lx_o = left_cheek_ol[yy]
        rx_o = right_cheek_ol[yy]
        px[lx_o, yy] = ol
        px[rx_o, yy] = ol
        if yy <= 14:
            for xx in range(lx_o + 1, rx_o):
                px[xx, yy] = fur_hi
        else:
            # y=15, 16 keep face interior intact while closing border
            px[lx_o + 1, yy] = fur_hi
            px[rx_o - 1, yy] = fur_hi
        # Clean stray outside pixels to transparent
        for xx in range(12, lx_o):
            px[xx, yy] = (0, 0, 0, 0)
        for xx in range(rx_o + 1, 59):
            px[xx, yy] = (0, 0, 0, 0)

    # Smooth symmetric lower inner pink ear triangles (y=11..15) so both ears taper cleanly
    lower_pink = [
        (11, 18, 24),
        (12, 18, 23),
        (13, 18, 22),
        (14, 19, 21),
        (15, 19, 20),
    ]
    for yy, p0, p1 in lower_pink:
        for xx in range(p0, p1 + 1):
            px[xx, yy] = ear_p2 if (xx == p0 + 1 and yy <= 12) else ear_p1
        # Symmetric right ear (center x=35.5 -> 71 - x)
        rp0, rp1 = 71 - p1, 71 - p0
        for xx in range(rp0, rp1 + 1):
            px[xx, yy] = ear_p2 if (xx == rp1 - 1 and yy <= 12) else ear_p1

    # Paint symmetric, cleanly outlined pointed-fluffy ears + gently arched forehead dome (68x53)
    dome_y_by_x = {
        26: 10, 27: 9,
        28: 9, 29: 9,
        30: 8, 31: 8, 32: 8, 33: 8, 34: 8, 35: 8, 36: 8, 37: 8, 38: 8, 39: 8, 40: 8,
        41: 9, 42: 9, 43: 9,
        44: 9, 45: 10,
    }
    for xx, dy in dome_y_by_x.items():
        px[xx, dy] = ol if 27 <= xx <= 44 else ol_soft
        px[xx, dy + 1] = fur_mid
        for yy in range(dy + 2, 14):
            px[xx, yy] = fur_hi

    # Row spec: (y, outer_x, inner_x, inner_pink_start, inner_pink_end) for left ear (y=0..10)
    left_ear = [
        (0, 19, 21, -1, -1),
        (1, 18, 22, -1, -1),
        (2, 17, 23, 19, 20),
        (3, 17, 24, 19, 21),
        (4, 16, 25, 18, 22),
        (5, 16, 25, 18, 22),
        (6, 16, 26, 18, 23),
        (7, 16, 26, 18, 23),
        (8, 16, 27, 18, 24),
        (9, 16, 27, 18, 24),
        (10, 15, 26, 18, 24),
    ]
    for yy, lx, rx, p0, p1 in left_ear:
        if yy == 0:
            for xx in range(lx, rx + 1):
                px[xx, yy] = ol_soft if xx in (lx, rx) else ol
            continue
        px[lx, yy] = ol if yy >= 2 else ol_soft
        if yy <= 8:
            px[rx, yy] = ol if yy >= 2 else ol_soft
        for xx in range(lx + 1, rx):
            if p0 <= xx <= p1 and p0 != -1:
                px[xx, yy] = ear_p2 if xx == (p0 + p1) // 2 and yy >= 4 else ear_p1
            else:
                px[xx, yy] = fur_sh if (yy == 1 and xx in (lx + 1, rx - 1)) else fur_hi
        if yy in (9, 10):
            px[rx, yy] = fur_hi

    # Mirror around x=35.5 -> mirror(x) = 71 - x so right ear joins right_cheek_ol (x=55) seamlessly
    for yy, lx, rx, p0, p1 in left_ear:
        mr_out = 71 - lx
        mr_in = 71 - rx
        if yy == 0:
            for xx in range(mr_in, mr_out + 1):
                px[xx, yy] = ol_soft if xx in (mr_in, mr_out) else ol
            continue
        px[mr_out, yy] = ol if yy >= 2 else ol_soft
        if yy <= 8:
            px[mr_in, yy] = ol if yy >= 2 else ol_soft
        mp0 = (71 - p1) if p0 != -1 else -1
        mp1 = (71 - p0) if p0 != -1 else -1
        for xx in range(mr_in + 1, mr_out):
            if mp0 <= xx <= mp1 and mp0 != -1:
                px[xx, yy] = ear_p2 if xx == (mp0 + mp1) // 2 and yy >= 4 else ear_p1
            else:
                px[xx, yy] = fur_sh if (yy == 1 and xx in (mr_in + 1, mr_out - 1)) else fur_hi
        if yy in (9, 10):
            px[mr_in, yy] = fur_hi

    # Final continuous dome line pass so zero gaps exist at x=26..45
    for xx, dy in dome_y_by_x.items():
        px[xx, dy] = ol

    return canvas


def _shift_species_frame(im: Image.Image, species: str, is_blink: bool = False) -> Image.Image:
    out = im.copy()
    px = out.load()
    w, h = out.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # Dark structural outlines & closed-eyelid / mouth line pixels (lum < ~0.34)
            is_dark = max(r, g, b) < 96
            # True pink inner-ear & cheek blush (exclude body brown-grey shadow)
            is_pink = (r > g + 16) and (r > b + 8) and not is_dark
            # Strict iris bounding boxes (never touch mouth, nose, wings, or paws!)
            in_left_iris = (26 <= x <= 33) and (21 <= y <= 27)
            in_right_iris = (43 <= x <= 50) and (21 <= y <= 27)
            is_eye = (not is_blink) and (in_left_iris or in_right_iris) and (b > r + 14) and (max(r, g, b) < 238) and not is_dark

            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0

            if species == "gnezdyuh":
                if is_eye:
                    continue
                if is_pink:
                    px[x, y] = (min(255, r + 4), g, max(0, b - 4), a)
                elif is_dark:
                    px[x, y] = (min(255, r + 24), min(255, g + 12), max(0, b - 4), a)
                else:
                    # Smooth cream/peach fur & warm taupe shadow, zero mint residue
                    px[x, y] = (
                        min(255, int(74 + 181 * lum)),
                        min(255, int(58 + 186 * lum)),
                        min(255, int(44 + 170 * lum)),
                        a,
                    )
            elif species == "solar_popuh":
                if is_pink:
                    px[x, y] = (min(255, r + 4), max(0, int(g * 0.94)), max(0, int(b * 0.72)), a)
                elif is_eye:
                    px[x, y] = (
                        min(255, int(b * 1.05 + 24)),
                        min(255, int(g * 0.92 + 12)),
                        max(18, int(r * 0.48)),
                        a,
                    )
                elif is_dark:
                    px[x, y] = (min(255, r + 26), min(255, g + 10), max(0, b - 10), a)
                else:
                    px[x, y] = (
                        min(255, int(76 + 179 * lum)),
                        min(255, int(52 + 174 * lum)),
                        min(255, int(20 + 116 * lum)),
                        a,
                    )
            elif species == "strawberry_popuh":
                if is_eye:
                    px[x, y] = (
                        max(24, int(r * 0.72)),
                        min(255, int(b * 0.96 + 18)),
                        max(36, int(g * 0.72)),
                        a,
                    )
                elif is_pink:
                    px[x, y] = (min(255, r + 8), max(0, int(g * 0.88)), max(0, int(b * 0.90)), a)
                elif is_dark:
                    px[x, y] = (min(255, r + 24), max(0, g - 2), min(255, b + 8), a)
                else:
                    # Remap all fur highlights & shadows cleanly into rosy strawberry palette, zero green!
                    px[x, y] = (
                        min(255, int(82 + 173 * lum)),
                        min(255, int(48 + 168 * lum)),
                        min(255, int(58 + 168 * lum)),
                        a,
                    )
    return out


def main() -> None:
    # 1. Repair all 3 frames of mint_popuh first
    for suf in ("", "_blink", "_talk"):
        p = UI_DIR / f"portrait_mint_popuh{suf}.png"
        src = Image.open(p).convert("RGBA")
        fixed = _repair_mint_head_and_ears(src)
        fixed.save(p)

    # 2. Rebuild derived species cleanly from fixed mint frames (gnezdyuh has its own bespoke builder)
    species_list = ["solar_popuh", "strawberry_popuh"]
    for sp in species_list:
        for suf in ("", "_blink", "_talk"):
            src = Image.open(UI_DIR / f"portrait_mint_popuh{suf}.png").convert("RGBA")
            shifted = _shift_species_frame(src, sp, is_blink=(suf == "_blink"))
            shifted.save(UI_DIR / f"portrait_{sp}{suf}.png")

    # 3. 4x inspection sheet over grass green + parchment cream (all frames of strawberry + all species idle)
    all_sp = ["mint_popuh"] + species_list
    cell_w, cell_h = 84, 68
    sheet = Image.new("RGBA", (cell_w * 4 + 16, cell_h * 3 + 16), (48, 36, 28, 255))
    d = ImageDraw.Draw(sheet)
    for col_i, sp in enumerate(all_sp):
        im = Image.open(UI_DIR / f"portrait_{sp}.png").convert("RGBA")
        for row_i, bg in enumerate(((88, 142, 62, 255), (248, 238, 212, 255))):
            x0 = 8 + col_i * cell_w
            y0 = 8 + row_i * cell_h
            d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=bg)
            sheet.alpha_composite(im, (x0 + (cell_w - im.width) // 2, y0 + (cell_h - im.height) // 2))
    # Row 2: strawberry_popuh idle, blink, talk + solar talk
    row2_items = [
        ("strawberry_popuh", ""),
        ("strawberry_popuh", "_blink"),
        ("strawberry_popuh", "_talk"),
        ("solar_popuh", "_talk"),
    ]
    for col_i, (sp, suf) in enumerate(row2_items):
        im = Image.open(UI_DIR / f"portrait_{sp}{suf}.png").convert("RGBA")
        x0 = 8 + col_i * cell_w
        y0 = 8 + 2 * cell_h
        d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=(248, 238, 212, 255))
        sheet.alpha_composite(im, (x0 + (cell_w - im.width) // 2, y0 + (cell_h - im.height) // 2))
    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.Resampling.NEAREST).save(CHECK_OUT)
    print("Saved 4x ear + artifact fix check:", CHECK_OUT)


if __name__ == "__main__":
    main()
