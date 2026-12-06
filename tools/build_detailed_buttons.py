#!/usr/bin/env python3
"""Build Variant #4 (Birch-Bark Scroll & Sage Clasp) buttons and matching round medallion."""

from __future__ import annotations

import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from fix_portraits_and_buttons import _extract_white_clean

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
NEST_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
FONT_BOLD = PROJECT_ROOT / "assets/original/fonts/Philosopher-Bold.ttf"
MEADOW_TILE = NEST_DIR / "glade_meadow_tiles.png"
BRAIN_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244")
SCRATCH_DIR = BRAIN_DIR / "scratch"

SRC_BTN_V4 = BRAIN_DIR / "btn_v2_4_scroll_1796417558133.jpg"
SRC_MEDALLION_V4 = BRAIN_DIR / "portrait_medallion_frame_v2_1796494650597.jpg"
CHECK_OUT = SCRATCH_DIR / "v4_buttons_and_medallion_check.png"


def _make_variant(kind: str, im: Image.Image) -> Image.Image:
    out = im.copy()
    px = out.load()
    w, h = out.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if kind == "hover":
                px[x, y] = (
                    min(255, int(r * 1.06 + 12)),
                    min(255, int(g * 1.05 + 10)),
                    min(255, int(b * 1.02 + 5)),
                    a,
                )
            elif kind == "pressed":
                px[x, y] = (
                    max(0, int(r * 0.88)),
                    max(0, int(g * 0.86)),
                    max(0, int(b * 0.82)),
                    a,
                )
            elif kind == "disabled":
                lum = int(0.32 * r + 0.50 * g + 0.18 * b)
                px[x, y] = (
                    min(255, int(lum * 0.90 + 22)),
                    min(255, int(lum * 0.87 + 19)),
                    min(255, int(lum * 0.80 + 14)),
                    224,
                )
    return out


def _find_contiguous_parchment_y(im: Image.Image) -> tuple[int, int]:
    w, h = im.size
    px = im.load()
    mx, cy = w // 2, h // 2

    def is_parch(y: int) -> bool:
        r, g, b, a = px[mx, y]
        return a > 0 and r >= 210 and g >= 180 and b >= 120

    y0, y1 = cy, cy
    while y0 > 0 and is_parch(y0 - 1):
        y0 -= 1
    while y1 < h - 1 and is_parch(y1 + 1):
        y1 += 1
    return (y0, y1) if (y1 - y0 >= 12) else (10, h - 11)


def _smooth_central_stretch_band(im: Image.Image, ml: int, mr: int, iy0: int, iy1: int) -> None:
    w, _h = im.size
    px = im.load()
    sx0, sx1 = ml, w - mr
    if sx1 <= sx0 + 4:
        return
    for y in range(iy0 + 1, max(iy0 + 1, iy1)):
        rs = sorted(px[x, y][0] for x in range(sx0, sx1))
        gs = sorted(px[x, y][1] for x in range(sx0, sx1))
        bs = sorted(px[x, y][2] for x in range(sx0, sx1))
        mid = len(rs) // 2
        med = (rs[mid], gs[mid], bs[mid], 255)
        for x in range(sx0, sx1):
            px[x, y] = med


def _nine_slice_h(base: Image.Image, target_w: int, ml: int, mr: int) -> Image.Image:
    w, h = base.size
    out = Image.new("RGBA", (target_w, h), (0, 0, 0, 0))
    out.alpha_composite(base.crop((0, 0, ml, h)), (0, 0))
    out.alpha_composite(base.crop((w - mr, 0, w, h)), (target_w - mr, 0))
    mid_src = base.crop((ml, 0, w - mr, h))
    mw = mid_src.width
    x = ml
    end_x = target_w - mr
    while x < end_x:
        chunk_w = min(mw, end_x - x)
        piece = mid_src if chunk_w == mw else mid_src.crop((0, 0, chunk_w, h))
        out.alpha_composite(piece, (x, 0))
        x += chunk_w
    return out


def _make_birch_card(w: int, h: int) -> Image.Image:
    hud_frame = Image.open(UI_DIR / "ui_hud_frame.png").convert("RGBA")
    card = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    fw, fh = hud_frame.size
    l, r, t, b = 54, 54, 34, 34
    card.alpha_composite(hud_frame.crop((0, 0, l, t)), (0, 0))
    card.alpha_composite(hud_frame.crop((fw - r, 0, fw, t)), (w - r, 0))
    card.alpha_composite(hud_frame.crop((0, fh - b, l, fh)), (0, h - b))
    card.alpha_composite(hud_frame.crop((fw - r, fh - b, fw, fh)), (w - r, h - b))
    tm = hud_frame.crop((l, 0, fw - r, t))
    bm = hud_frame.crop((l, fh - b, fw - r, fh))
    for x in range(l, w - r, tm.width):
        wc = min(tm.width, w - r - x)
        card.alpha_composite(tm.crop((0, 0, wc, t)), (x, 0))
        card.alpha_composite(bm.crop((0, 0, wc, b)), (x, h - b))
    lm = hud_frame.crop((0, t, l, fh - b))
    rm = hud_frame.crop((fw - r, t, fw, fh - b))
    for y in range(t, h - b, lm.height):
        hc = min(lm.height, h - b - y)
        card.alpha_composite(lm.crop((0, 0, l, hc)), (0, y))
        card.alpha_composite(rm.crop((0, 0, r, hc)), (w - r, y))
    d = ImageDraw.Draw(card)
    d.rectangle((l, t, w - r - 1, h - b - 1), fill=(248, 236, 206, 255))
    return card


def _measure_medallion_inset(medallion: Image.Image) -> float:
    w, h = medallion.size
    px = medallion.load()
    my = h // 2
    cx = w // 2

    def is_ivory(x: int) -> bool:
        r, g, b, a = px[x, my]
        return a > 0 and r >= 220 and g >= 205 and b >= 165

    x0, x1 = cx, cx
    while x0 > 0 and is_ivory(x0 - 1):
        x0 -= 1
    while x1 < w - 1 and is_ivory(x1 + 1):
        x1 += 1
    ivory_span = x1 - x0 + 1
    left_pad = x0
    right_pad = w - 1 - x1
    avg_pad = (left_pad + right_pad) * 0.5
    # Leave ~3px breathing inset inside the circular gold/ivory bevel
    ratio = (avg_pad + 3.0) / float(w)
    print(f"Medallion {medallion.size}: ivory_x=[{x0}..{x1}] ({ivory_span}px), inset_ratio={ratio:.3f}")
    return ratio


def _paste_framed_prop(canvas: Image.Image, medallion: Image.Image, prop_path: Path, x: int, y: int, size_px: int, inset_ratio: float) -> None:
    m_scaled = medallion.resize((size_px, size_px), Image.Resampling.NEAREST)
    canvas.alpha_composite(m_scaled, (x, y))
    inset = round(size_px * inset_ratio)
    inner_box = size_px - inset * 2
    prop = Image.open(prop_path).convert("RGBA")
    scale = min(inner_box / prop.width, inner_box / prop.height)
    pw = max(1, round(prop.width * scale))
    ph = max(1, round(prop.height * scale))
    p_scaled = prop.resize((pw, ph), Image.Resampling.NEAREST)
    canvas.alpha_composite(p_scaled, (x + (size_px - pw) // 2, y + (size_px - ph) // 2))


def _render_check(base: Image.Image, hover: Image.Image, pressed: Image.Image, disabled: Image.Image, compact: Image.Image, medallion: Image.Image, inset_ratio: float) -> None:
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    cw, ch = 820, 470
    canvas = Image.new("RGBA", (cw, ch), (103, 168, 56, 255))
    for gy in range(0, ch, meadow.height):
        for gx in range(0, cw, meadow.width):
            canvas.paste(meadow, (gx, gy))

    # Left: Title Menu birch card with 5 stacked Variant 4 buttons
    card_w, card_h = 312, 392
    card = _make_birch_card(card_w, card_h)
    canvas.alpha_composite(card, (24, 24))

    ml, mr = 34, 34
    btn_242 = _nine_slice_h(base, 242, ml, mr)
    btn_dis_242 = _nine_slice_h(disabled, 242, ml, mr)
    f23 = ImageFont.truetype(str(FONT_BOLD), 23)
    f22 = ImageFont.truetype(str(FONT_BOLD), 22)
    f19 = ImageFont.truetype(str(FONT_BOLD), 19)

    entries = [
        ("Играть", False, f23, "icon_fluff.png"),
        ("Продолжить", True, f22, "icon_load.png"),
        ("Дневник", False, f22, "icon_journal.png"),
        ("Звук: Вкл", False, f22, "icon_sound_on.png"),
        ("Выход", False, f22, ""),
    ]

    d = ImageDraw.Draw(canvas)
    bx = 24 + (card_w - 242) // 2
    by = 24 + 40
    for label, dis, fnt, ico_name in entries:
        bimg = btn_dis_242 if dis else btn_242
        canvas.alpha_composite(bimg, (bx, by))
        if ico_name and (UI_DIR / ico_name).exists():
            ico = Image.open(UI_DIR / ico_name).convert("RGBA")
            if dis:
                ipx = ico.load()
                for yy in range(ico.height):
                    for xx in range(ico.width):
                        rr, gg, bb, aa = ipx[xx, yy]
                        ipx[xx, yy] = (rr, gg, bb, int(aa * 0.55))
            canvas.alpha_composite(ico, (bx + 28, by + (bimg.height - ico.height) // 2))
        col = (76, 52, 34, 215) if dis else (30, 14, 5, 255)
        tb = d.textbbox((0, 0), label, font=fnt)
        tw, th = tb[2] - tb[0], tb[3] - tb[1]
        d.text((bx + (bimg.width - tw) // 2 - tb[0], by + (bimg.height - th) // 2 - tb[1]), label, font=fnt, fill=col)
        by += 66

    # Top-right: Hover, Pressed, and 3 Compact 56x56 icon buttons
    rx = 368
    hov_200 = _nine_slice_h(hover, 200, ml, mr)
    prs_200 = _nine_slice_h(pressed, 200, ml, mr)
    canvas.alpha_composite(hov_200, (rx, 28))
    canvas.alpha_composite(prs_200, (rx + 216, 28))
    for pos_x, txt in [(rx, "Наведение"), (rx + 216, "Нажатие")]:
        tb = d.textbbox((0, 0), txt, font=f19)
        d.text((pos_x + (200 - (tb[2] - tb[0])) // 2 - tb[0], 28 + (56 - (tb[3] - tb[1])) // 2 - tb[1]), txt, font=f19, fill=(30, 14, 5, 255))

    cx = rx
    for ico_nm in ("icon_zoom_out.png", "icon_zoom_in.png", "icon_menu.png"):
        canvas.alpha_composite(compact, (cx, 104))
        ico = Image.open(UI_DIR / ico_nm).convert("RGBA")
        canvas.alpha_composite(ico, (cx + (compact.width - ico.width) // 2, 104 + (compact.height - ico.height) // 2))
        cx += 68

    # Bottom-right: Matching Round Birch-Scroll Medallions (180px Dialogue size + 108px Journal size)
    _paste_framed_prop(canvas, medallion, NEST_DIR / "nest_pumpkin_autumn.png", rx + 10, 194, 180, inset_ratio)
    _paste_framed_prop(canvas, medallion, NEST_DIR / "nest_mushroom_healer.png", rx + 216, 232, 108, inset_ratio)

    canvas.save(CHECK_OUT)
    print("Saved Variant #4 + Medallion check:", CHECK_OUT)


def main() -> None:
    SCRATCH_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Variant 4 native 56px horizontal button
    base = _extract_white_clean(SRC_BTN_V4, target_h=56)
    iy0, iy1 = _find_contiguous_parchment_y(base)
    _smooth_central_stretch_band(base, 34, 34, iy0, iy1)

    hover = _make_variant("hover", base)
    pressed = _make_variant("pressed", base)
    disabled = _make_variant("disabled", base)

    base.save(UI_DIR / "ui_btn_normal.png")
    hover.save(UI_DIR / "ui_btn_hover.png")
    pressed.save(UI_DIR / "ui_btn_pressed.png")
    disabled.save(UI_DIR / "ui_btn_disabled.png")

    # 2. Compact 56x56 square button stitched cleanly from outer walnut caps + clean central scroll bar
    w, h = base.size
    cap_w = 12
    mid_w = 56 - cap_w * 2  # 32 px spacious ivory center inside dark-walnut + gold trim!
    compact = Image.new("RGBA", (56, h), (0, 0, 0, 0))
    compact.alpha_composite(base.crop((0, 0, cap_w, h)), (0, 0))
    mx0 = w // 2 - mid_w // 2
    compact.alpha_composite(base.crop((mx0, 0, mx0 + mid_w, h)), (cap_w, 0))
    compact.alpha_composite(base.crop((w - cap_w, 0, w, h)), (cap_w + mid_w, 0))

    compact.save(UI_DIR / "ui_btn_compact_normal.png")
    _make_variant("hover", compact).save(UI_DIR / "ui_btn_compact_hover.png")
    _make_variant("pressed", compact).save(UI_DIR / "ui_btn_compact_pressed.png")
    _make_variant("disabled", compact).save(UI_DIR / "ui_btn_compact_disabled.png")

    # 3. Round Birch-Scroll Medallion (native 112px crisp pixel art)
    medallion = _extract_white_clean(SRC_MEDALLION_V4, target_h=112)
    inset_ratio = _measure_medallion_inset(medallion)
    medallion.save(UI_DIR / "ui_portrait_wreath.png")
    medallion.save(UI_DIR / "ui_medallion_frame.png")

    print(
        f"Variant #4 UI built: btn={base.size}, compact={compact.size}, "
        f"medallion={medallion.size}, inner_y=[{iy0}..{iy1}], inset_ratio={inset_ratio:.3f}"
    )
    _render_check(base, hover, pressed, disabled, compact, medallion, inset_ratio)


if __name__ == "__main__":
    main()
