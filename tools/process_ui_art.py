#!/usr/bin/env python3
"""Process ornate UI frames, big frameless Popushok portraits, sleek pill buttons, and render UI v3 preview."""

from __future__ import annotations

import sys
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from pixelize_asset import downscale_pixel_art, strip_white_bg_and_holes

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
FONT_ALAGARD = PROJECT_ROOT / "assets/original/fonts/Alagard.ttf"
FONT_KURALE = PROJECT_ROOT / "assets/original/fonts/Kurale-Regular.ttf"
MEADOW_TILE = PROJECT_ROOT / "assets/placeholder/glade_nest/glade_meadow_tiles.png"
SNEZHIK_CONCEPT = PROJECT_ROOT / "docs/references/snezhik_concept.png"
PREVIEW_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/ui_v3_preview.png"
)

DIALOGUE_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/ui_dialogue_frame_v2_1796414561973.jpg"
)
HUD_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/ui_hud_frame_1796414574978.jpg"
)
WREATH_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/ui_portrait_wreath_v3_1796414574622.jpg"
)
BUTTON_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/ui_button_pill_v2_1796415031963.jpg"
)
SLOT_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/ui_basket_slot_1796414574539.jpg"
)

BABY_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/portrait_player_baby_1796415020333.jpg"
)
GOLD_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/portrait_player_gold_1796415023788.jpg"
)
ROYAL_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/portrait_royal_popuh_v2_1796415051514.jpg"
)
TREPUH_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/portrait_trepuh_final_1796415052053.jpg"
)

VELLUM = (248, 236, 206, 255)


def _extract_white_bg(src_path: Path, target_h: int, colors: int = 50) -> Image.Image:
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    padded = Image.new("RGBA", (w + 16, h + 16), (255, 255, 255, 255))
    padded.paste(im, (8, 8))
    clean = strip_white_bg_and_holes(padded, inner_min=248, inner_diff=7, min_hole_area=260)
    return downscale_pixel_art(clean, target_height=target_h, num_colors=colors)


def _extract_snezhik_concept() -> Image.Image:
    """Extract the top-left adorable sitting Snezhik directly from snezhik_concept.png."""
    sheet = Image.open(SNEZHIK_CONCEPT).convert("RGBA")
    w, h = sheet.size
    quad = sheet.crop((0, 0, w // 2, h // 2))
    qw, qh = quad.size
    px = quad.load()

    # Background in top-left quadrant is flat sage green (~178,195,148) + bottom darker shadow (~138,158,128) + grass tufts.
    # Flood fill from perimeter through any greenish/neutral ground pixels without crossing dark navy outline (max(r,g,b)<95)
    # or bright cream/cyan fur/wings.
    def is_bg_pixel(r: int, g: int, b: int) -> bool:
        mx = max(r, g, b)
        mn = min(r, g, b)
        if mx < 100:
            return False  # dark outline
        # Sage grass background & shadow ellipse: g >= r and g >= b, medium brightness
        if g >= r and g >= b + 6 and 95 <= g <= 212 and (mx - mn) >= 10:
            return True
        return False

    bg = bytearray(qw * qh)
    q: deque[tuple[int, int]] = deque()
    for x in range(qw):
        for y in (0, qh - 1):
            r, g, b, _ = px[x, y]
            if is_bg_pixel(r, g, b):
                bg[y * qw + x] = 1
                q.append((x, y))
    for y in range(qh):
        for x in (0, qw - 1):
            r, g, b, _ = px[x, y]
            if is_bg_pixel(r, g, b) and not bg[y * qw + x]:
                bg[y * qw + x] = 1
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < qw and 0 <= ny < qh:
                idx = ny * qw + nx
                if not bg[idx]:
                    r, g, b, _ = px[nx, ny]
                    if is_bg_pixel(r, g, b):
                        bg[idx] = 1
                        q.append((nx, ny))

    # Also remove interior grass tuft islands disconnected from Snezhik (small components touching edges or not touching white fur)
    for y in range(qh):
        for x in range(qw):
            if bg[y * qw + x]:
                px[x, y] = (0, 0, 0, 0)

    # Keep only the largest connected opaque component (Snezhik + snowflake/wings/tail)
    seen = bytearray(qw * qh)
    comps: list[list[tuple[int, int]]] = []
    for y in range(qh):
        for x in range(qw):
            idx = y * qw + x
            if px[x, y][3] == 0 or seen[idx]:
                continue
            comp = []
            cq: deque[tuple[int, int]] = deque([(x, y)])
            seen[idx] = 1
            while cq:
                cx, cy = cq.popleft()
                comp.append((cx, cy))
                for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                    if 0 <= nx < qw and 0 <= ny < qh:
                        nidx = ny * qw + nx
                        if not seen[nidx] and px[nx, ny][3] > 0:
                            seen[nidx] = 1
                            cq.append((nx, ny))
            comps.append(comp)
    comps.sort(key=len, reverse=True)
    for extra_comp in comps[1:]:
        for ex, ey in extra_comp:
            px[ex, ey] = (0, 0, 0, 0)

    bbox = quad.getbbox()
    cropped = quad.crop(bbox) if bbox else quad
    return downscale_pixel_art(cropped, target_height=112, num_colors=48)


def _derive_mint_portrait(baby_im: Image.Image) -> Image.Image:
    """Create a pastel-mint Popushok portrait from baby_im by shifting cream fur to soft mint."""
    out = baby_im.copy()
    w, h = out.size
    px = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # Warm cream fur -> fresh pastel mint fur (keep dark outline, pink cheeks/ears, blue eyes untouched)
            if r >= 200 and g >= 190 and b >= 165 and (r - b) <= 60 and not (r > g + 22):
                nr = max(0, int(r * 0.86))
                ng = min(255, int(g * 1.01 + 4))
                nb = min(255, int(b * 0.94 + 12))
                px[x, y] = (nr, ng, nb, a)
    return out


def _flatten_vellum_center(im: Image.Image, pad_x: int, pad_y: int) -> Image.Image:
    out = im.copy()
    w, h = out.size
    px = out.load()
    for y in range(pad_y, h - pad_y):
        for x in range(pad_x, w - pad_x):
            r, g, b, a = px[x, y]
            if a > 0 and min(r, g, b) >= 188 and r >= b + 12:
                px[x, y] = VELLUM
    return out


def _clean_hud_vertical_moss(im: Image.Image) -> Image.Image:
    """Ensure the vertical wood band (y = 32..h-32) has zero green moss lumps so 9-slice tiles cleanly."""
    out = im.copy()
    w, h = out.size
    px = out.load()
    for y in range(32, h - 32):
        # Reference clean oak cross-section from row 52? Sample non-green wood columns near border
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if g > r + 4 and g > b + 10:  # mossy green stray pixel in middle band
                # Replace with warm oak wood color matching border depth
                edge = min(x, w - 1 - x)
                if edge <= 2:
                    px[x, y] = (58, 34, 18, 255)
                elif edge <= 10:
                    px[x, y] = (142, 88, 44, 255)
                else:
                    px[x, y] = (116, 70, 34, 255)
    return out


def _derive_button_variants(base: Image.Image) -> dict[str, Image.Image]:
    w, h = base.size
    variants: dict[str, Image.Image] = {"ui_btn_normal.png": base.copy()}
    for name, mul_rgb, warm_gold in [
        ("ui_btn_hover.png", (1.14, 1.12, 1.04), (24, 18, 2)),
        ("ui_btn_pressed.png", (0.82, 0.80, 0.78), (0, 0, 0)),
        ("ui_btn_disabled.png", (0.76, 0.78, 0.80), (0, 0, 0)),
    ]:
        v = base.copy()
        px = v.load()
        for y in range(h):
            for x in range(w):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                if name == "ui_btn_disabled.png":
                    lum = int(0.32 * r + 0.50 * g + 0.18 * b)
                    px[x, y] = (min(255, int(lum * 0.88 + 18)), min(255, int(lum * 0.86 + 16)), min(255, int(lum * 0.82 + 14)), 228)
                else:
                    px[x, y] = (
                        max(0, min(255, int(r * mul_rgb[0] + warm_gold[0]))),
                        max(0, min(255, int(g * mul_rgb[1] + warm_gold[1]))),
                        max(0, min(255, int(b * mul_rgb[2] + warm_gold[2]))),
                        a,
                    )
        variants[name] = v
    return variants


def _nine_slice(tex: Image.Image, target_w: int, target_h: int, ml: int, mr: int, mt: int, mb: int) -> Image.Image:
    sw, sh = tex.size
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


def main() -> None:
    UI_DIR.mkdir(parents=True, exist_ok=True)

    # 1. Re-clean ui_hud_frame.png so vertical moss never repeats
    hud_raw = _extract_white_bg(HUD_SRC, target_h=104, colors=54)
    hud_raw = _flatten_vellum_center(hud_raw, pad_x=32, pad_y=20)
    hud_raw = _clean_hud_vertical_moss(hud_raw)
    hud_raw.save(UI_DIR / "ui_hud_frame.png")
    hud_raw.save(UI_DIR / "ui_panel_birch.png")
    hud_raw.save(UI_DIR / "ui_journal_spread.png")
    print("Cleaned ui_hud_frame:", hud_raw.size)

    # 2. Extract sleek graceful pill button
    pill = _extract_white_bg(BUTTON_SRC, target_h=38, colors=44)
    pill.save(UI_DIR / "ui_wood_button.png")
    for bname, bim in _derive_button_variants(pill).items():
        bim.save(UI_DIR / bname)
    px_p = pill.load()
    pw, ph = pill.size
    green_xs = [x for x in range(pw) if any(px_p[x, y][3] > 0 and px_p[x, y][1] > px_p[x, y][0] + 15 for y in range(ph))]
    ml_btn = max([x for x in green_xs if x < pw // 2], default=16) + 4
    mr_btn = pw - min([x for x in green_xs if x >= pw // 2], default=pw - 16) + 4
    print(f"Pill button {pill.size} safe 9-slice margins L={ml_btn} R={mr_btn}")

    # 3. Extract big frameless Popushok portraits
    print("Extracting Snezhik from snezhik_concept.png...")
    p_snezhik = _extract_snezhik_concept()
    p_snezhik.save(UI_DIR / "portrait_snezhik.png")
    print("  portrait_snezhik:", p_snezhik.size)

    for pname, src in [
        ("portrait_player_baby.png", BABY_SRC),
        ("portrait_player_gold.png", GOLD_SRC),
        ("portrait_royal_popuh.png", ROYAL_SRC),
        ("portrait_trepuh.png", TREPUH_SRC),
    ]:
        print(f"Extracting {pname}...")
        pim = _extract_white_bg(src, target_h=112, colors=48)
        pim.save(UI_DIR / pname)
        print(f"  {pname}: {pim.size}")

    p_baby = Image.open(UI_DIR / "portrait_player_baby.png").convert("RGBA")
    p_mint = _derive_mint_portrait(p_baby)
    p_mint.save(UI_DIR / "portrait_mint_popuh.png")
    print("  portrait_mint_popuh:", p_mint.size)

    # 4. Render UI v3 Preview over meadow grass
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    cw, ch = 980, 560
    comp = Image.new("RGBA", (cw, ch), (103, 168, 56, 255))
    for gy in range(0, ch, meadow.height):
        for gx in range(0, cw, meadow.width):
            comp.paste(meadow, (gx, gy))

    # Top row: frameless portraits lineup
    lx = 28
    for pname in [
        "portrait_player_baby.png",
        "portrait_player_gold.png",
        "portrait_snezhik.png",
        "portrait_royal_popuh.png",
        "portrait_trepuh.png",
        "portrait_mint_popuh.png",
    ]:
        pim = Image.open(UI_DIR / pname).convert("RGBA")
        comp.alpha_composite(pim, (lx, 24))
        lx += pim.width + 18

    # Lower Left: Hero HUD Card with big frameless baby overlapping left side!
    hud_card = _nine_slice(hud_raw, 340, 128, 54, 54, 34, 34)
    comp.alpha_composite(hud_card, (76, 178))
    comp.alpha_composite(p_baby, (16, 170))

    # Pill buttons preview on top-right
    btn_im = _nine_slice(pill, 176, 42, ml_btn, mr_btn, 12, 12)
    comp.alpha_composite(btn_im, (470, 190))
    comp.alpha_composite(_nine_slice(Image.open(UI_DIR / "ui_btn_hover.png"), 176, 42, ml_btn, mr_btn, 12, 12), (664, 190))

    # Bottom: Ornate Dialogue Box with big frameless Snezhik peeking on the left!
    dlg_raw = Image.open(UI_DIR / "ui_dialogue_frame.png").convert("RGBA")
    dlg_card = _nine_slice(dlg_raw, 880, 190, 80, 68, 32, 32)
    comp.alpha_composite(dlg_card, (68, 346))
    p_sn_big = p_snezhik.resize((132, int(p_snezhik.height * 132 / p_snezhik.width)), Image.Resampling.NEAREST)
    comp.alpha_composite(p_sn_big, (22, 336))
    comp.alpha_composite(btn_im, (720, 474))

    draw = ImageDraw.Draw(comp)
    f_disp = ImageFont.truetype(str(FONT_ALAGARD), 26)
    f_body = ImageFont.truetype(str(FONT_KURALE), 22)
    f_small = ImageFont.truetype(str(FONT_KURALE), 18)

    draw.text((146, 204), "Пушёность: 85%", font=f_small, fill=(44, 24, 12, 255))
    draw.text((146, 238), "Корона: 10%", font=f_small, fill=(44, 24, 12, 255))

    draw.text((512, 196), "Дневник", font=f_small, fill=(255, 248, 226, 255))
    draw.text((714, 196), "Играть!", font=f_small, fill=(255, 246, 176, 255))

    draw.text((196, 378), "Снежинка", font=f_disp, fill=(92, 46, 18, 255))
    draw.text((196, 418), "Приветик! Ты только выбрался из гнезда Гнездюха?", font=f_body, fill=(42, 23, 12, 255))
    draw.text((754, 481), "Дальше [E]", font=f_small, fill=(255, 248, 226, 255))

    PREVIEW_PATH.parent.mkdir(parents=True, exist_ok=True)
    comp.save(PREVIEW_PATH)
    print("Saved UI v3 preview:", PREVIEW_PATH)


if __name__ == "__main__":
    main()
