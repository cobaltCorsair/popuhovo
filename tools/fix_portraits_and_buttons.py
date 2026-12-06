#!/usr/bin/env python3
"""Rebuild lossless-color 54px Popushok portraits (idle/blink/talk) and bold 2x Variant #4 buttons."""

from __future__ import annotations

import sys
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from pixelize_asset import strip_white_bg_and_holes

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
SNEZHIK_CONCEPT = PROJECT_ROOT / "docs/references/snezhik_concept.png"
FONT_KURALE = PROJECT_ROOT / "assets/original/fonts/Kurale-Regular.ttf"
MEADOW_TILE = PROJECT_ROOT / "assets/placeholder/glade_nest/glade_meadow_tiles.png"
SCRATCH_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch")

PORTRAIT_CHECK = SCRATCH_DIR / "portraits_clean_check.png"
BUTTON_CHECK = SCRATCH_DIR / "buttons_v4_check.png"

BUTTON_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/btn_proto_4_straw_1796415346578.jpg"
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


def _clean_box_downsample(rgba_im: Image.Image, target_height: int) -> Image.Image:
    """Lossless premultiplied-alpha BOX downsample WITHOUT MEDIANCUT color distortion."""
    rgba = rgba_im.convert("RGBA")
    w, h = rgba.size
    target_width = max(1, round(w * (target_height / h)))

    # Premultiply RGB by alpha before BOX average so transparent halos never bleed!
    px = rgba.load()
    pre = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ppx = pre.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            af = a / 255.0
            ppx[x, y] = (int(r * af), int(g * af), int(b * af), a)

    r, g, b, a = pre.split()
    rs = r.resize((target_width, target_height), Image.Resampling.BOX)
    gs = g.resize((target_width, target_height), Image.Resampling.BOX)
    bs = b.resize((target_width, target_height), Image.Resampling.BOX)
    as_im = a.resize((target_width, target_height), Image.Resampling.BOX)

    out = Image.new("RGBA", (target_width, target_height), (0, 0, 0, 0))
    rpx, gpx, bpx, apx = rs.load(), gs.load(), bs.load(), as_im.load()
    opx = out.load()
    for y in range(target_height):
        for x in range(target_width):
            al = apx[x, y]
            if al >= 136:
                af = al / 255.0
                opx[x, y] = (
                    min(255, int(rpx[x, y] / af)),
                    min(255, int(gpx[x, y] / af)),
                    min(255, int(bpx[x, y] / af)),
                    255,
                )
    return out


def _extract_white_clean(src_path: Path, target_h: int) -> Image.Image:
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    padded = Image.new("RGBA", (w + 16, h + 16), (255, 255, 255, 255))
    padded.paste(im, (8, 8))
    # Only flood-fill outer white perimeter; NEVER punch holes inside white fur/eyes/wings!
    clean = strip_white_bg_and_holes(padded, inner_min=255, inner_diff=0, min_hole_area=99999999)
    return _clean_box_downsample(clean, target_height=target_h)


def _extract_snezhik_raw_quad(qx0: int, qy0: int, qx1: int, qy1: int, trim_bottom_shadow: bool) -> Image.Image:
    sheet = Image.open(SNEZHIK_CONCEPT).convert("RGBA")
    quad = sheet.crop((qx0, qy0, qx1, qy1))
    qw, qh = quad.size
    px = quad.load()

    def is_bg(r: int, g: int, b: int) -> bool:
        mx = max(r, g, b)
        mn = min(r, g, b)
        if mx < 100:
            return False
        if min(r, g, b) >= 195 and r >= 220 and g >= 218 and b <= 228 and (r - b) >= 10:
            return True
        if g >= r and g >= b + 4 and 95 <= g <= 212 and (mx - mn) >= 10:
            return True
        return False

    bg = bytearray(qw * qh)
    q: deque[tuple[int, int]] = deque()
    for x in range(qw):
        for y in (0, qh - 1):
            r, g, b, _ = px[x, y]
            if is_bg(r, g, b):
                bg[y * qw + x] = 1
                q.append((x, y))
    for y in range(qh):
        for x in (0, qw - 1):
            r, g, b, _ = px[x, y]
            if is_bg(r, g, b) and not bg[y * qw + x]:
                bg[y * qw + x] = 1
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < qw and 0 <= ny < qh:
                idx = ny * qw + nx
                if not bg[idx]:
                    r, g, b, _ = px[nx, ny]
                    if is_bg(r, g, b):
                        bg[idx] = 1
                        q.append((nx, ny))

    for y in range(qh):
        for x in range(qw):
            if bg[y * qw + x]:
                px[x, y] = (0, 0, 0, 0)
            elif trim_bottom_shadow and y > int(qh * 0.80):
                r, g, b, a = px[x, y]
                if a > 0 and g >= r and r >= 110 and max(r, g, b) < 205:
                    px[x, y] = (0, 0, 0, 0)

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
    for extra in comps[1:]:
        for ex, ey in extra:
            px[ex, ey] = (0, 0, 0, 0)

    bbox = quad.getbbox()
    return quad.crop(bbox) if bbox else quad


def _measure_snowflake_centroid(im: Image.Image) -> tuple[int, int]:
    w, h = im.size
    px = im.load()
    pts = []
    for y in range(int(h * 0.42)):
        for x in range(int(w * 0.25), w):
            r, g, b, a = px[x, y]
            if a > 0 and b > r + 15 and b >= 150:
                pts.append((x, y))
    if not pts:
        return (w // 2, int(h * 0.20))
    fx = round(sum(p[0] for p in pts) / len(pts))
    fy = round(sum(p[1] for p in pts) / len(pts))
    return (fx, fy)


def _build_snezhik_calm_frames() -> None:
    sheet = Image.open(SNEZHIK_CONCEPT)
    sw, sh = sheet.size
    idle_raw = _extract_snezhik_raw_quad(0, 0, sw // 2, sh // 2, True)
    idle_54 = _clean_box_downsample(idle_raw, target_height=54)
    idle_54.save(UI_DIR / "portrait_snezhik.png")
    print(f"  54px snezhik calm base saved: {idle_54.size}")


def _derive_mint_portrait_54(baby_im: Image.Image) -> Image.Image:
    out = baby_im.copy()
    w, h = out.size
    px = out.load()
    # 1. Remove grey crown cleanly strictly BETWEEN the ears (x=27..45, y=0..12)
    for y in range(14):
        for x in range(27, 45):
            r, g, b, a = px[x, y]
            if a > 0 and y < 11:
                px[x, y] = (0, 0, 0, 0)
            elif a > 0 and y == 11 and 27 <= x <= 41:
                px[x, y] = (46, 48, 68, 255)
            elif a > 0 and y in (12, 13) and (r < 220 or b > g + 4) and 27 <= x <= 41:
                px[x, y] = (232, 248, 238, 255)
    # 2. Shift warm cream fur to soft pastel mint
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if r >= 198 and g >= 186 and b >= 162 and (r - b) <= 62 and not (r > g + 22):
                px[x, y] = (
                    max(0, int(r * 0.85)),
                    min(255, int(g * 1.01 + 4)),
                    min(255, int(b * 0.94 + 12)),
                    a,
                )
    bbox = out.getbbox()
    return out.crop(bbox) if bbox else out


def _detect_eyes_and_nose_54(im: Image.Image, kind: str) -> tuple[list[tuple[int, int, int, int]], tuple[int, int]]:
    w, h = im.size
    px = im.load()

    def is_eye(r: int, g: int, b: int) -> bool:
        if kind in ("player_baby", "player_gold", "mint_popuh", "snezhik"):
            return (b > r + 10 and b > 100 and max(r, g, b) < 245) or (max(r, g, b) < 108)
        return r > b + 36 and r >= 140

    x0_b, x1_b = int(w * 0.34), int(w * 0.86)
    y0_b = int(h * 0.44) if kind == "snezhik" else int(h * 0.40)
    y1_b = int(h * 0.62) if kind == "trepuh" else int(h * 0.68)

    seen = set()
    boxes = []
    for y in range(y0_b, y1_b):
        for x in range(x0_b, x1_b):
            if (x, y) in seen:
                continue
            r, g, b, a = px[x, y]
            if a == 0 or not is_eye(r, g, b):
                continue
            comp = []
            q: deque[tuple[int, int]] = deque([(x, y)])
            seen.add((x, y))
            while q:
                cx, cy = q.popleft()
                comp.append((cx, cy))
                for nx in range(cx - 1, cx + 2):
                    for ny in range(cy - 1, cy + 2):
                        if x0_b <= nx < x1_b and y0_b <= ny < y1_b and (nx, ny) not in seen:
                            nr, ng, nb, na = px[nx, ny]
                            if na > 0 and is_eye(nr, ng, nb):
                                seen.add((nx, ny))
                                q.append((nx, ny))
            xs = [p[0] for p in comp]
            ys = [p[1] for p in comp]
            bw = max(xs) - min(xs) + 1
            bh = max(ys) - min(ys) + 1
            if 3 <= bw <= 12 and 3 <= bh <= 12 and len(comp) >= 6:
                boxes.append((min(xs), min(ys), max(xs), max(ys), len(comp)))

    boxes.sort(key=lambda b: b[4], reverse=True)
    chosen: list[tuple[int, int, int, int]] = []
    for bx0, by0, bx1, by1, _ in boxes:
        bcx = (bx0 + bx1) / 2.0
        bcy = (by0 + by1) / 2.0
        if all(abs(bcx - (c[0] + c[2]) / 2.0) >= 7.0 and abs(bcy - (c[1] + c[3]) / 2.0) <= 5.0 for c in chosen):
            chosen.append((bx0, by0, bx1, by1))
        if len(chosen) == 2:
            break
    chosen.sort(key=lambda c: c[0])

    if len(chosen) == 2:
        lx0, ly0, lx1, ly1 = chosen[0]
        rx0, ry0, rx1, ry1 = chosen[1]
        cx = round(((lx0 + lx1) * 0.5 + (rx0 + rx1) * 0.5) * 0.5)
        cy = round(max(ly1, ry1))
    else:
        cx, cy = int(w * 0.58), int(h * 0.58)

    pad_x = 2 if kind in ("royal_popuh", "trepuh", "snezhik") else 1
    pad_y_top = 2 if kind in ("royal_popuh", "trepuh") else 1
    pad_y_bot = 2 if kind in ("royal_popuh", "trepuh") else 1
    chosen = [(max(1, a - pad_x), max(1, b - pad_y_top), min(w - 2, c + pad_x), min(h - 2, d + pad_y_bot)) for a, b, c, d in chosen]
    if kind == "snezhik":
        cx += 1
    return chosen, (cx, cy)


def _sample_fur(im: Image.Image, bx0: int, by0: int, bx1: int, by1: int, kind: str) -> tuple[int, int, int, int]:
    px = im.load()
    w, h = im.size
    samples = []
    for sx in range(max(0, bx0), min(w, bx1 + 1)):
        for sy in (max(0, by0 - 2), min(h - 1, by1 + 2)):
            r, g, b, a = px[sx, sy]
            if a == 255:
                if kind == "royal_popuh" and max(r, g, b) <= 95:
                    samples.append((r, g, b))
                elif kind != "royal_popuh" and max(r, g, b) >= 115 and not (r > g + 24 and b < 175):
                    samples.append((r, g, b))
    if samples:
        rs = sorted(c[0] for c in samples)
        gs = sorted(c[1] for c in samples)
        bs = sorted(c[2] for c in samples)
        n = len(samples) // 2
        return (rs[n], gs[n], bs[n], 255)
    if kind == "royal_popuh":
        return (48, 46, 60, 255)
    if kind == "trepuh":
        return (148, 134, 118, 255)
    if kind == "mint_popuh":
        return (222, 250, 236, 255)
    return (252, 245, 232, 255)


def _build_blink_and_talk_54(kind: str) -> None:
    im = Image.open(UI_DIR / f"portrait_{kind}.png").convert("RGBA")
    w, h = im.size
    if kind == "snezhik":
        eye_boxes = [(26, 21, 35, 28), (45, 21, 52, 28)]
        mcx, mcy = 40, 30
    else:
        eye_boxes, (mcx, mcy) = _detect_eyes_and_nose_54(im, kind)
    outline = (30, 28, 44, 255)
    happy_col = (255, 222, 128, 255) if kind == "royal_popuh" else outline
    print(f"  54px {kind} {im.size}: eyes={eye_boxes}, mouth=({mcx},{mcy})")

    blink = im.copy()
    bd = ImageDraw.Draw(blink)
    for (ex0, ey0, ex1, ey1) in eye_boxes:
        fur = _sample_fur(im, ex0, ey0, ex1, ey1, kind)
        bd.rectangle((ex0, ey0, ex1, ey1), fill=fur)
        ew = ex1 - ex0
        ym = (ey0 + ey1) // 2
        bd.line([(ex0 + 1, ym + 1), (ex0 + ew // 2, ym), (ex1 - 1, ym + 1)], fill=happy_col, width=1)
    blink.save(UI_DIR / f"portrait_{kind}_blink.png")

    talk = im.copy()
    td = ImageDraw.Draw(talk)
    if kind == "player_gold":
        for (ex0, ey0, ex1, ey1) in eye_boxes:
            fur = _sample_fur(im, ex0, ey0, ex1, ey1, kind)
            td.rectangle((ex0, ey0, ex1, ey1), fill=fur)
            ew = ex1 - ex0
            ym = (ey0 + ey1) // 2
            td.line([(ex0 + 1, ym + 1), (ex0 + ew // 2, ym), (ex1 - 1, ym + 1)], fill=outline, width=1)
    else:
        # Keep existing pink nose and :3 upper smile completely intact; open a soft tiny rosy u-mouth underneath!
        tpx = talk.load()
        my1 = min(h - 2, mcy + 1)
        my2 = min(h - 1, mcy + 2)
        lip_edge = (72, 42, 48, 255) if kind == "royal_popuh" else (118, 66, 72, 255)
        inner_rose = (210, 102, 114, 255) if kind == "royal_popuh" else (196, 86, 98, 255)
        tongue_pink = (244, 156, 162, 255) if kind == "royal_popuh" else (242, 150, 158, 255)
        for xx in (mcx - 1, mcx, mcx + 1):
            if 0 <= xx < w:
                tpx[xx, my1] = inner_rose
        if 0 <= mcx - 1 < w:
            tpx[mcx - 1, my2] = lip_edge
        if 0 <= mcx < w:
            tpx[mcx, my2] = tongue_pink
        if 0 <= mcx + 1 < w:
            tpx[mcx + 1, my2] = lip_edge
    talk.save(UI_DIR / f"portrait_{kind}_talk.png")


def _build_bold_straw_buttons() -> None:
    raw_small = _extract_white_clean(BUTTON_SRC, target_h=29)
    # 2x integer nearest-neighbor upscale -> ~170x58 with crisp thick 2x straw border & forget-me-not!
    base = raw_small.resize((raw_small.width * 2, raw_small.height * 2), Image.Resampling.NEAREST)
    w, h = base.size
    base.save(UI_DIR / "ui_btn_normal.png")

    def make_variant(kind: str, im: Image.Image) -> Image.Image:
        out = im.copy()
        px = out.load()
        uw, uh = out.size
        for y in range(uh):
            for x in range(uw):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                if kind == "hover":
                    px[x, y] = (min(255, int(r * 1.09 + 14)), min(255, int(g * 1.09 + 12)), min(255, int(b * 1.05 + 6)), a)
                elif kind == "pressed":
                    px[x, y] = (max(0, int(r * 0.86)), max(0, int(g * 0.84)), max(0, int(b * 0.80)), a)
                elif kind == "disabled":
                    lum = int(0.32 * r + 0.50 * g + 0.18 * b)
                    px[x, y] = (min(255, int(lum * 0.90 + 18)), min(255, int(lum * 0.86 + 15)), min(255, int(lum * 0.80 + 10)), 215)
        return out

    make_variant("hover", base).save(UI_DIR / "ui_btn_hover.png")
    make_variant("pressed", base).save(UI_DIR / "ui_btn_pressed.png")
    make_variant("disabled", base).save(UI_DIR / "ui_btn_disabled.png")

    # Compact square button (56x58) keeping bold 2x braided edges cleanly
    compact = Image.new("RGBA", (56, h), (0, 0, 0, 0))
    compact.alpha_composite(base.crop((0, 0, 28, h)), (0, 0))
    compact.alpha_composite(base.crop((w - 28, 0, w, h)), (28, 0))
    compact.save(UI_DIR / "ui_btn_compact_normal.png")
    make_variant("hover", compact).save(UI_DIR / "ui_btn_compact_hover.png")
    make_variant("pressed", compact).save(UI_DIR / "ui_btn_compact_pressed.png")
    make_variant("disabled", compact).save(UI_DIR / "ui_btn_compact_disabled.png")

    # Measure exact blue/green flower safe left/right margins on 2x button
    px = base.load()
    deco_xs = [x for x in range(w) if any(px[x, y][3] > 0 and (px[x, y][1] > px[x, y][0] + 12 or px[x, y][2] > px[x, y][0] + 15) for y in range(h))]
    ml = max([x for x in deco_xs if x < w // 2], default=36) + 8
    mr = w - min([x for x in deco_xs if x >= w // 2], default=w - 36) + 8
    print(f"Bold 2x Straw Buttons: full {base.size}, compact {compact.size}, safe margins L={ml} R={mr}")

    # Visual check of compact buttons
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    chk = Image.new("RGBA", (540, 160), (103, 168, 56, 255))
    for gy in range(0, 160, meadow.height):
        for gx in range(0, 540, meadow.width):
            chk.paste(meadow, (gx, gy))
    # Stamp full + stretched 220x58 + compact 56x58
    chk.alpha_composite(base, (20, 20))
    chk.alpha_composite(compact, (20, 92))
    # Simple horizontal slice test for 230x58
    test230 = Image.new("RGBA", (230, h), (0, 0, 0, 0))
    test230.alpha_composite(base.crop((0, 0, ml, h)), (0, 0))
    mid = base.crop((ml, 0, w - mr, h)).resize((230 - ml - mr, h), Image.Resampling.NEAREST)
    test230.alpha_composite(mid, (ml, 0))
    test230.alpha_composite(base.crop((w - mr, 0, w, h)), (230 - mr, 0))
    chk.alpha_composite(test230, (230, 20))
    d = ImageDraw.Draw(chk)
    f = ImageFont.truetype(str(FONT_KURALE), 20)
    d.text((312, 34), "Играть", font=f, fill=(44, 23, 10, 255))
    chk.save(BUTTON_CHECK)
    print("Saved bold button check:", BUTTON_CHECK)


def main() -> None:
    SCRATCH_DIR.mkdir(parents=True, exist_ok=True)
    # NOTE: ui_btn_*.png are now built natively at 58px by build_detailed_buttons.py; never overwrite here.
    print("Building calm 100% locked 54px Snezhik frames...")
    _build_snezhik_calm_frames()

    for kind, src in [
        ("player_baby", BABY_SRC),
        ("player_gold", GOLD_SRC),
        ("royal_popuh", ROYAL_SRC),
        ("trepuh", TREPUH_SRC),
    ]:
        _extract_white_clean(src, target_h=54).save(UI_DIR / f"portrait_{kind}.png")

    baby_54 = Image.open(UI_DIR / "portrait_player_baby.png").convert("RGBA")
    _derive_mint_portrait_54(baby_54).save(UI_DIR / "portrait_mint_popuh.png")

    for kind in ["player_baby", "player_gold", "snezhik", "royal_popuh", "trepuh", "mint_popuh"]:
        _build_blink_and_talk_54(kind)

    # Render exact 2x nearest-neighbor contact sheet checking all 6 portraits × (idle | blink | talk)
    names = ["player_baby", "player_gold", "snezhik", "royal_popuh", "trepuh", "mint_popuh"]
    cell_w, cell_h = 156, 126
    check = Image.new("RGBA", (cell_w * 3 + 32, cell_h * len(names) + 32), (96, 152, 62, 255))
    cd = ImageDraw.Draw(check)
    for r_i, nm in enumerate(names):
        y = 16 + r_i * cell_h
        for c_i, suf in enumerate(["", "_blink", "_talk"]):
            x = 16 + c_i * cell_w
            fim = Image.open(UI_DIR / f"portrait_{nm}{suf}.png").convert("RGBA")
            fim2x = fim.resize((fim.width * 2, fim.height * 2), Image.Resampling.NEAREST)
            check.alpha_composite(fim2x, (x + (cell_w - fim2x.width) // 2, y + (cell_h - fim2x.height) // 2))
            cd.rectangle((x, y, x + cell_w - 4, y + cell_h - 4), outline=(54, 92, 34, 120), width=1)
    check.save(PORTRAIT_CHECK)
    print("Saved clean 2x portrait check:", PORTRAIT_CHECK)


if __name__ == "__main__":
    main()
