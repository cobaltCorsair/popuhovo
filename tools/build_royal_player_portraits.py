#!/usr/bin/env python3
"""Build protagonist Royal Popushok UI portraits (grey crown starter + gold crown evolved) from portrait_royal_popuh."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/royal_player_portraits_check.png"
)


def _gold_crown_to_silver_grey(im: Image.Image) -> Image.Image:
    out = im.copy()
    px = out.load()
    for y in range(min(15, out.height)):
        for x in range(26, min(48, out.width)):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # Recolor warm gold/amber crown tones in upper crown box into sleek cool silver-grey
            if r > b + 20 and g > b + 10:
                lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
                if lum >= 0.72:
                    px[x, y] = (220, 226, 236, a)  # #dce2ec
                elif lum >= 0.48:
                    px[x, y] = (164, 176, 194, a)  # #a4b0c2
                else:
                    px[x, y] = (104, 116, 136, a)  # #687488
    return out


def main() -> None:
    suffixes = ("", "_blink", "_talk")
    baby_frames: list[Image.Image] = []
    gold_frames: list[Image.Image] = []

    for suf in suffixes:
        src_path = UI_DIR / f"portrait_royal_popuh{suf}.png"
        src = Image.open(src_path).convert("RGBA")
        # Gold crown protagonist portrait
        gold_path = UI_DIR / f"portrait_player_gold{suf}.png"
        src.save(gold_path)
        gold_frames.append(src)

        # Starter grey crown protagonist portrait
        baby = _gold_crown_to_silver_grey(src)
        baby_path = UI_DIR / f"portrait_player_baby{suf}.png"
        baby.save(baby_path)
        baby_frames.append(baby)

    # 4x visual inspection sheet: row 0 = baby (grass), row 1 = baby (parchment), row 2 = gold (parchment)
    cell_w, cell_h = 76, 68
    sheet = Image.new("RGBA", (cell_w * 3 + 16, cell_h * 3 + 16), (48, 36, 28, 255))
    d = ImageDraw.Draw(sheet)
    rows = [
        (baby_frames, (88, 142, 62, 255)),
        (baby_frames, (248, 238, 212, 255)),
        (gold_frames, (248, 238, 212, 255)),
    ]
    for row_i, (frames, bg) in enumerate(rows):
        for col_i, fr in enumerate(frames):
            x0 = 8 + col_i * cell_w
            y0 = 8 + row_i * cell_h
            d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=bg)
            sheet.alpha_composite(fr, (x0 + (cell_w - fr.width) // 2, y0 + (cell_h - fr.height) // 2))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.Resampling.NEAREST).save(CHECK_OUT)
    print("Saved royal player portraits + check sheet:", CHECK_OUT)


if __name__ == "__main__":
    main()
