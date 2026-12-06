#!/usr/bin/env python3
"""Create icy sky-blue-eyed wild Trepuh portraits (for shy Snezhinka in brambles) from portrait_trepuh."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/trepuh_eyes_check.png"
)


def _amber_to_ice_blue(r: int, g: int, b: int, a: int) -> tuple[int, int, int, int]:
    """Remap strictly warm amber/gold iris pixels cleanly into icy Snezhinka sky-blue tones."""
    if min(r, g, b) > 218:
        return (r, g, b, a)
    lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
    nr = int(round(24 + 130 * (lum ** 1.25)))
    ng = int(round(52 + 168 * lum))
    nb = int(round(98 + 157 * (lum ** 0.78)))
    return (min(255, nr), min(255, ng), min(255, nb), a)


def _recolor_trepuh_eyes_to_blue(im: Image.Image) -> Image.Image:
    out = im.copy()
    px = out.load()
    w, h = out.size
    for y in range(21, min(h, 30)):
        for x in range(w):
            if not ((25 <= x <= 33) or (43 <= x <= 50)):
                continue
            r, g, b, a = px[x, y]
            if a == 0 or min(r, g, b) > 218:
                continue
            # Strictly recolor amber iris tones (r - b >= 45); leave taupe fur (r - b <= 32) untouched
            if (r - b) >= 45:
                px[x, y] = _amber_to_ice_blue(r, g, b, a)
    return out


def main() -> None:
    suffixes = ("", "_blink", "_talk")
    gold_frames: list[Image.Image] = []
    blue_frames: list[Image.Image] = []

    for suf in suffixes:
        src = Image.open(UI_DIR / f"portrait_trepuh{suf}.png").convert("RGBA")
        gold_frames.append(src)
        if suf == "_blink":
            blue = src.copy()
        else:
            blue = _recolor_trepuh_eyes_to_blue(src)
        blue.save(UI_DIR / f"portrait_wild_trepuh{suf}.png")
        blue_frames.append(blue)

    # 4x visual inspection sheet comparing gold-eyed player trepuh vs sky-blue-eyed wild trepuh Snezhinka
    cell_w, cell_h = 80, 68
    sheet = Image.new("RGBA", (cell_w * 3 + 16, cell_h * 3 + 16), (48, 36, 28, 255))
    d = ImageDraw.Draw(sheet)
    rows = [
        (gold_frames, (248, 238, 212, 255)),
        (blue_frames, (88, 142, 62, 255)),
        (blue_frames, (248, 238, 212, 255)),
    ]
    for row_i, (frames, bg) in enumerate(rows):
        for col_i, fr in enumerate(frames):
            x0 = 8 + col_i * cell_w
            y0 = 8 + row_i * cell_h
            d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=bg)
            sheet.alpha_composite(fr, (x0 + (cell_w - fr.width) // 2, y0 + (cell_h - fr.height) // 2))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.Resampling.NEAREST).save(CHECK_OUT)
    print("Saved sky-blue wild Trepuh portraits + check sheet:", CHECK_OUT)


if __name__ == "__main__":
    main()
