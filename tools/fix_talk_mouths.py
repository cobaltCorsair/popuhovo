#!/usr/bin/env python3
"""Rebuild *_talk.png portraits and puhflix talk frames with centered open mouths beneath :3 lips."""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
PUHFLIX_DIR = PROJECT_ROOT / "assets/original/puhflix"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/talk_mouth_fix_check.png"
)


def _set_pixels(im: Image.Image, edits: list[tuple[int, int, tuple[int, int, int, int]]]) -> Image.Image:
    out = im.copy()
    px = out.load()
    for x, y, rgba in edits:
        px[x, y] = rgba
    return out


def _fix_royal_family() -> list[tuple[str, Image.Image, Image.Image]]:
    edits = [
        (38, 31, (24, 26, 31, 255)),
        (39, 31, (184, 82, 96, 255)),
        (40, 31, (184, 82, 96, 255)),
        (41, 31, (23, 25, 30, 255)),
        (38, 32, (36, 38, 46, 255)),
        (39, 32, (226, 128, 138, 255)),
        (40, 32, (226, 128, 138, 255)),
        (41, 32, (36, 38, 46, 255)),
        (39, 33, (24, 26, 32, 255)),
        (40, 33, (24, 26, 32, 255)),
    ]
    pairs: list[tuple[str, Image.Image, Image.Image]] = []
    for sp in ("royal_popuh", "player_baby", "player_gold"):
        idle_path = UI_DIR / f"portrait_{sp}.png"
        talk_path = UI_DIR / f"portrait_{sp}_talk.png"
        idle = Image.open(idle_path).convert("RGBA")
        assert idle.size == (59, 54), f"Unexpected size for {sp}: {idle.size}"
        talk = _set_pixels(idle, edits)
        talk.save(talk_path)
        pairs.append((sp, idle, talk))
    return pairs


def _fix_trepuh_family() -> list[tuple[str, Image.Image, Image.Image]]:
    edits = [
        (38, 32, (196, 84, 96, 255)),
        (39, 32, (196, 84, 96, 255)),
        (37, 33, (128, 98, 96, 255)),
        (38, 33, (242, 148, 156, 255)),
        (39, 33, (242, 148, 156, 255)),
        (40, 33, (128, 98, 96, 255)),
    ]
    pairs: list[tuple[str, Image.Image, Image.Image]] = []
    for sp in ("trepuh", "wild_trepuh"):
        idle_path = UI_DIR / f"portrait_{sp}.png"
        talk_path = UI_DIR / f"portrait_{sp}_talk.png"
        idle = Image.open(idle_path).convert("RGBA")
        assert idle.size == (65, 54), f"Unexpected size for {sp}: {idle.size}"
        talk = _set_pixels(idle, edits)
        talk.save(talk_path)
        pairs.append((sp, idle, talk))
    return pairs


def _fix_pastel_family() -> list[tuple[str, Image.Image, Image.Image]]:
    palettes = {
        "mint_popuh": (
            (196, 86, 98, 255),
            (118, 66, 72, 255),
            (242, 150, 158, 255),
        ),
        "solar_popuh": (
            (200, 80, 70, 255),
            (122, 62, 51, 255),
            (246, 141, 113, 255),
        ),
        "strawberry_popuh": (
            (204, 75, 88, 255),
            (126, 58, 64, 255),
            (250, 132, 142, 255),
        ),
    }
    pairs: list[tuple[str, Image.Image, Image.Image]] = []
    for sp, (top_col, edge_col, mid_col) in palettes.items():
        idle_path = UI_DIR / f"portrait_{sp}.png"
        talk_path = UI_DIR / f"portrait_{sp}_talk.png"
        idle = Image.open(idle_path).convert("RGBA")
        assert idle.size == (68, 53), f"Unexpected size for {sp}: {idle.size}"
        edits = [
            (38, 31, top_col),
            (39, 31, top_col),
            (40, 31, top_col),
            (38, 32, edge_col),
            (39, 32, mid_col),
            (40, 32, edge_col),
        ]
        talk = _set_pixels(idle, edits)
        talk.save(talk_path)
        pairs.append((sp, idle, talk))
    return pairs


def _fix_puhflix() -> list[tuple[str, Image.Image, Image.Image]]:
    pairs: list[tuple[str, Image.Image, Image.Image]] = []

    for sp in ("royal_popuh", "mint_popuh"):
        anim_idle = Image.open(PUHFLIX_DIR / f"anim_{sp}_idle.png").convert("RGBA")
        assert anim_idle.size == (76, 62), f"Unexpected puhflix size for {sp}: {anim_idle.size}"
        bbox = anim_idle.getbbox()
        assert bbox is not None
        ox, oy = bbox[0], bbox[1]
        portrait_talk = Image.open(UI_DIR / f"portrait_{sp}_talk.png").convert("RGBA")
        canvas = Image.new("RGBA", (76, 62), (0, 0, 0, 0))
        canvas.alpha_composite(portrait_talk, (ox, oy))
        canvas.save(PUHFLIX_DIR / f"anim_{sp}_talk.png")
        pairs.append((f"puhflix_{sp}", anim_idle, canvas))

    # For anim_player_baby_talk.png: copy anim_player_baby_idle.png and shift existing 6-px mouth (+1, +1)
    baby_idle = Image.open(PUHFLIX_DIR / "anim_player_baby_idle.png").convert("RGBA")
    baby_old_talk = Image.open(PUHFLIX_DIR / "anim_player_baby_talk.png").convert("RGBA")
    assert baby_idle.size == (76, 62) and baby_old_talk.size == (76, 62)

    diffs: list[tuple[int, int, tuple[int, int, int, int]]] = []
    for y in range(62):
        for x in range(76):
            p1 = baby_idle.getpixel((x, y))
            p2 = baby_old_talk.getpixel((x, y))
            if p1 != p2:
                diffs.append((x, y, p2))
    assert len(diffs) == 6, f"Expected 6 changed px in anim_player_baby_talk.png, got {len(diffs)}: {diffs}"

    baby_new_talk = baby_idle.copy()
    bpx = baby_new_talk.load()
    for x, y, rgba in diffs:
        bpx[x + 1, y + 1] = rgba
    baby_new_talk.save(PUHFLIX_DIR / "anim_player_baby_talk.png")
    pairs.append(("puhflix_player_baby", baby_idle, baby_new_talk))

    return pairs


def _save_contact_sheet(pairs: list[tuple[str, Image.Image, Image.Image]]) -> None:
    cell_w, cell_h = 80, 66
    sheet = Image.new("RGBA", (cell_w * 2 + 16, cell_h * len(pairs) + 16), (48, 36, 28, 255))
    d = ImageDraw.Draw(sheet)
    for row_i, (name, idle, talk) in enumerate(pairs):
        y0 = 8 + row_i * cell_h
        for col_i, im in enumerate((idle, talk)):
            x0 = 8 + col_i * cell_w
            bg = (248, 238, 212, 255)
            d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=bg)
            px = x0 + (cell_w - 4 - im.width) // 2
            py = y0 + (cell_h - 4 - im.height) // 2
            sheet.alpha_composite(im, (px, py))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 6, sheet.height * 6), Image.Resampling.NEAREST).save(CHECK_OUT)
    print(f"Updated {len(pairs)} talk sprites; contact sheet saved to {CHECK_OUT}")


def main() -> None:
    all_pairs: list[tuple[str, Image.Image, Image.Image]] = []
    all_pairs.extend(_fix_royal_family())
    all_pairs.extend(_fix_trepuh_family())
    all_pairs.extend(_fix_pastel_family())
    all_pairs.extend(_fix_puhflix())
    _save_contact_sheet(all_pairs)


if __name__ == "__main__":
    main()
