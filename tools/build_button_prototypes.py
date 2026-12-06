#!/usr/bin/env python3
"""Pixelize 5 fairytale button prototypes and render a side-by-side comparison showcase."""

from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from pixelize_asset import downscale_pixel_art, strip_white_bg_and_holes

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
FONT_ALAGARD = PROJECT_ROOT / "assets/original/fonts/Alagard.ttf"
FONT_KURALE = PROJECT_ROOT / "assets/original/fonts/Kurale-Regular.ttf"
MEADOW_TILE = PROJECT_ROOT / "assets/placeholder/glade_nest/glade_meadow_tiles.png"
SCRATCH_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch")
SHOWCASE_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/button_prototypes_showcase.png"
)

SPECS = [
    {"num": "1.", "title": "Лесная лента", "sub": "Матовая ткань, золотая строчка", "src": "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/btn_proto_1_ribbon_final_1796415354959.jpg", "out": "btn_proto_1_ribbon.png", "target_h": 44, "text_col": (255, 250, 232, 255), "shadow_col": (34, 52, 42, 230), "margins": (46, 46, 12, 12)},
    {"num": "2.", "title": "Лесной листок", "sub": "Ботаническая форма, бутон", "src": "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/btn_proto_2_leaf_1796415371642.jpg", "out": "btn_proto_2_leaf.png", "target_h": 54, "text_col": (255, 249, 224, 255), "shadow_col": (36, 50, 24, 230), "margins": (56, 62, 18, 18)},
    {"num": "3.", "title": "Пергамент и печать", "sub": "Бумажная бирка, сургуч", "src": "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/btn_proto_3_parchment_v3_1796415363587.jpg", "out": "btn_proto_3_parchment.png", "target_h": 44, "text_col": (52, 28, 12, 255), "shadow_col": None, "margins": (44, 24, 12, 12)},
    {"num": "4.", "title": "Плетёная веточка", "sub": "Солома гнёзд, завязки, цветок", "src": "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/btn_proto_4_straw_1796415346578.jpg", "out": "btn_proto_4_straw.png", "target_h": 48, "text_col": (56, 30, 12, 255), "shadow_col": None, "margins": (40, 32, 14, 14)},
    {"num": "5.", "title": "Хвойный бархат", "sub": "Глубокий зелёный, золото", "src": "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/btn_proto_5_velvet_1796415358855.jpg", "out": "btn_proto_5_velvet.png", "target_h": 44, "text_col": (254, 236, 174, 255), "shadow_col": (22, 38, 26, 240), "margins": (34, 34, 14, 14)},
]


def _extract(src_path: str, target_h: int) -> Image.Image:
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    padded = Image.new("RGBA", (w + 16, h + 16), (255, 255, 255, 255))
    padded.paste(im, (8, 8))
    clean = strip_white_bg_and_holes(padded, inner_min=248, inner_diff=7, min_hole_area=260)
    return downscale_pixel_art(clean, target_height=target_h, num_colors=46)


def _nine_slice(tex: Image.Image, target_w: int, target_h: int, ml: int, mr: int, mt: int, mb: int) -> Image.Image:
    sw, sh = tex.size
    ml = min(ml, sw // 2 - 2)
    mr = min(mr, sw // 2 - 2)
    mt = min(mt, sh // 2 - 2)
    mb = min(mb, sh // 2 - 2)
    out = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    cw_out = max(1, target_w - ml - mr)
    ch_out = max(1, target_h - mt - mb)
    boxes = [
        ((0, 0, ml, mt), (0, 0, ml, mt)),
        ((ml, 0, sw - mr, mt), (ml, 0, ml + cw_out, mt)),
        ((sw - mr, 0, sw, mt), (ml + cw_out, 0, target_w, mt)),
        ((0, mt, ml, sh - mb), (0, mt, ml, mt + ch_out)),
        ((ml, mt, sw - mr, sh - mb), (ml, mt, ml + cw_out, mt + ch_out)),
        ((sw - mr, mt, sw, sh - mb), (ml + cw_out, mt, target_w, mt + ch_out)),
        ((0, sh - mb, ml, sh), (0, mt + ch_out, ml, target_h)),
        ((ml, sh - mb, sw - mr, sh), (ml, mt + ch_out, ml + cw_out, target_h)),
        ((sw - mr, sh - mb, sw, sh), (ml + cw_out, mt + ch_out, target_w, target_h)),
    ]
    for src_box, dst_box in boxes:
        dw = dst_box[2] - dst_box[0]
        dh = dst_box[3] - dst_box[1]
        if dw <= 0 or dh <= 0:
            continue
        crop = tex.crop(src_box)
        if crop.size != (dw, dh):
            crop = crop.resize((dw, dh), Image.Resampling.NEAREST)
        out.alpha_composite(crop, (dst_box[0], dst_box[1]))
    return out


def _draw_centered_text(draw: ImageDraw.ImageDraw, cx: int, cy: int, text: str, font: ImageFont.FreeTypeFont, col, shadow=None) -> None:
    bbox = font.getbbox(text)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    tx = cx - tw // 2 - bbox[0]
    ty = cy - th // 2 - bbox[1]
    if shadow is not None:
        draw.text((tx + 1, ty + 1), text, font=font, fill=shadow)
    draw.text((tx, ty), text, font=font, fill=col)


def main() -> None:
    SCRATCH_DIR.mkdir(parents=True, exist_ok=True)
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    hud_frame = Image.open(UI_DIR / "ui_hud_frame.png").convert("RGBA")

    w, h = 980, 480
    canvas = Image.new("RGBA", (w, h), (103, 168, 56, 255))
    for gy in range(0, h, meadow.height):
        for gx in range(0, w, meadow.width):
            canvas.paste(meadow, (gx, gy))

    # Left-center parchment column so user sees every button both ON parchment and ON meadow!
    parch_col = _nine_slice(hud_frame, 608, 444, 54, 54, 34, 34)
    canvas.alpha_composite(parch_col, (20, 18))

    # Clean column headers
    draw = ImageDraw.Draw(canvas)
    f_disp = ImageFont.truetype(str(FONT_ALAGARD), 22)
    f_title = ImageFont.truetype(str(FONT_KURALE), 21)
    f_sub = ImageFont.truetype(str(FONT_KURALE), 14)
    f_btn = ImageFont.truetype(str(FONT_KURALE), 19)

    draw.text((48, 34), "Вариант", font=f_disp, fill=(76, 40, 18, 255))
    draw.text((352, 34), "На окне / диалоге", font=f_disp, fill=(76, 40, 18, 255))
    draw.text((696, 34), "На поляне", font=f_disp, fill=(255, 248, 224, 255))

    y_cur = 82
    for sp in SPECS:
        bim = _extract(sp["src"], int(sp["target_h"]))
        bim.save(SCRATCH_DIR / sp["out"])
        print(sp["num"], sp["out"], bim.size)

        ml, mr, mt, mb = sp["margins"]
        btn_parch = _nine_slice(bim, 236, int(sp["target_h"]), ml, mr, mt, mb)
        btn_grass = _nine_slice(bim, 236, int(sp["target_h"]), ml, mr, mt, mb)

        by = y_cur + (56 - btn_parch.height) // 2
        canvas.alpha_composite(btn_parch, (346, by))
        canvas.alpha_composite(btn_grass, (674, by))

        # Labels on left parchment
        draw.text((52, y_cur + 4), f"{sp['num']}  {sp['title']}", font=f_title, fill=(44, 23, 10, 255))
        draw.text((54, y_cur + 32), sp["sub"], font=f_sub, fill=(104, 68, 38, 255))

        # Button labels (centered cleanly inside button)
        cx_shift = 10 if sp["num"] == "3." else 0
        _draw_centered_text(draw, 346 + 118 + cx_shift, by + btn_parch.height // 2, "Дальше [E]", f_btn, sp["text_col"], sp["shadow_col"])
        _draw_centered_text(draw, 674 + 118 + cx_shift, by + btn_grass.height // 2, "Играть", f_btn, sp["text_col"], sp["shadow_col"])

        y_cur += 74

    SHOWCASE_PATH.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(SHOWCASE_PATH)
    print("Saved comparison showcase:", SHOWCASE_PATH)


if __name__ == "__main__":
    main()
