#!/usr/bin/env python3
"""Build Variant #4 woven-straw buttons and idle/blink/talk animation frames for all 6 Popushok portraits."""

from __future__ import annotations

import sys
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from pixelize_asset import downscale_pixel_art

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
SNEZHIK_CONCEPT = PROJECT_ROOT / "docs/references/snezhik_concept.png"
STRAW_BTN = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/btn_proto_4_straw.png"
)
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/portrait_anim_check.png"
)


def _derive_straw_buttons() -> None:
    base = Image.open(STRAW_BTN).convert("RGBA")
    w, h = base.size  # (140, 48)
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
                    px[x, y] = (
                        min(255, int(r * 1.09 + 14)),
                        min(255, int(g * 1.09 + 12)),
                        min(255, int(b * 1.05 + 6)),
                        a,
                    )
                elif kind == "pressed":
                    px[x, y] = (
                        max(0, int(r * 0.86)),
                        max(0, int(g * 0.84)),
                        max(0, int(b * 0.80)),
                        a,
                    )
                elif kind == "disabled":
                    lum = int(0.32 * r + 0.50 * g + 0.18 * b)
                    px[x, y] = (
                        min(255, int(lum * 0.90 + 18)),
                        min(255, int(lum * 0.86 + 15)),
                        min(255, int(lum * 0.80 + 10)),
                        215,
                    )
        return out

    make_variant("hover", base).save(UI_DIR / "ui_btn_hover.png")
    make_variant("pressed", base).save(UI_DIR / "ui_btn_pressed.png")
    make_variant("disabled", base).save(UI_DIR / "ui_btn_disabled.png")

    # Compact square-friendly button (48x48) from left 24px + right 24px ends
    compact = Image.new("RGBA", (48, h), (0, 0, 0, 0))
    compact.alpha_composite(base.crop((0, 0, 24, h)), (0, 0))
    compact.alpha_composite(base.crop((w - 24, 0, w, h)), (24, 0))
    compact.save(UI_DIR / "ui_btn_compact_normal.png")
    make_variant("hover", compact).save(UI_DIR / "ui_btn_compact_hover.png")
    make_variant("pressed", compact).save(UI_DIR / "ui_btn_compact_pressed.png")
    make_variant("disabled", compact).save(UI_DIR / "ui_btn_compact_disabled.png")
    print(f"Saved straw buttons: full {base.size}, compact {compact.size}")


def _extract_snezhik_quad(qx0: int, qy0: int, qx1: int, qy1: int, trim_bottom_shadow: bool) -> Image.Image:
    sheet = Image.open(SNEZHIK_CONCEPT).convert("RGBA")
    quad = sheet.crop((qx0, qy0, qx1, qy1))
    qw, qh = quad.size
    px = quad.load()

    def is_cream_or_sage_bg(r: int, g: int, b: int) -> bool:
        mx = max(r, g, b)
        mn = min(r, g, b)
        if mx < 100:
            return False  # dark outline
        # Top-right/bottom-left cream card bg (#F2EED2..#EAE4C2) + sage grass flecks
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
            if is_cream_or_sage_bg(r, g, b):
                bg[y * qw + x] = 1
                q.append((x, y))
    for y in range(qh):
        for x in (0, qw - 1):
            r, g, b, _ = px[x, y]
            if is_cream_or_sage_bg(r, g, b) and not bg[y * qw + x]:
                bg[y * qw + x] = 1
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < qw and 0 <= ny < qh:
                idx = ny * qw + nx
                if not bg[idx]:
                    r, g, b, _ = px[nx, ny]
                    if is_cream_or_sage_bg(r, g, b):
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

    # Keep only the largest connected opaque component (drops stray tufts or detached jumping shadow)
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
    cropped = quad.crop(bbox) if bbox else quad
    return downscale_pixel_art(cropped, target_height=112, num_colors=48)


def _median_color(cols: list[tuple[int, int, int, int]]) -> tuple[int, int, int, int]:
    rs = sorted(c[0] for c in cols)
    gs = sorted(c[1] for c in cols)
    bs = sorted(c[2] for c in cols)
    n = len(cols) // 2
    return (rs[n], gs[n], bs[n], 255)


def _detect_eyes_and_nose(im: Image.Image, kind: str) -> tuple[list[tuple[int, int, int, int]], tuple[int, int]]:
    w, h = im.size
    px = im.load()

    def is_eye_px(r: int, g: int, b: int) -> bool:
        if kind in ("player_baby", "player_gold", "mint_popuh"):
            if b > r + 10 and b > 100 and max(r, g, b) < 245:
                return True
            if max(r, g, b) < 105:
                return True
            return False
        else:  # royal_popuh or trepuh (amber/hazel glossy eyes)
            if r > b + 38 and r >= 145:
                return True
            return False

    x0_band, x1_band = int(w * 0.36), int(w * 0.84)
    y0_band = int(h * 0.42)
    y1_band = int(h * 0.62) if kind == "trepuh" else int(h * 0.67)

    seen = set()
    eye_boxes: list[tuple[int, int, int, int, int]] = []
    for y in range(y0_band, y1_band):
        for x in range(x0_band, x1_band):
            if (x, y) in seen:
                continue
            r, g, b, a = px[x, y]
            if a == 0 or not is_eye_px(r, g, b):
                continue
            comp = []
            q: deque[tuple[int, int]] = deque([(x, y)])
            seen.add((x, y))
            while q:
                cx, cy = q.popleft()
                comp.append((cx, cy))
                for nx in range(cx - 1, cx + 2):
                    for ny in range(cy - 1, cy + 2):
                        if x0_band <= nx < x1_band and y0_band <= ny < y1_band and (nx, ny) not in seen:
                            nr, ng, nb, na = px[nx, ny]
                            if na > 0 and is_eye_px(nr, ng, nb):
                                seen.add((nx, ny))
                                q.append((nx, ny))
            xs = [p[0] for p in comp]
            ys = [p[1] for p in comp]
            bw = max(xs) - min(xs) + 1
            bh = max(ys) - min(ys) + 1
            if 5 <= bw <= 22 and 5 <= bh <= 22 and len(comp) >= 18:
                eye_boxes.append((min(xs), min(ys), max(xs), max(ys), len(comp)))

    # Pick the two best eye clusters with similar y and horizontal separation >= 14px
    eye_boxes.sort(key=lambda b: b[4], reverse=True)
    chosen: list[tuple[int, int, int, int]] = []
    for b in eye_boxes:
        bx0, by0, bx1, by1, _ = b
        bcx = (bx0 + bx1) / 2.0
        bcy = (by0 + by1) / 2.0
        if all(abs(bcx - (c[0] + c[2]) / 2.0) >= 14.0 and abs(bcy - (c[1] + c[3]) / 2.0) <= 8.0 for c in chosen):
            chosen.append((bx0, by0, bx1, by1))
        if len(chosen) == 2:
            break
    chosen.sort(key=lambda c: c[0])

    # Estimate nose/mouth center between the two eyes
    if len(chosen) == 2:
        lx0, ly0, lx1, ly1 = chosen[0]
        rx0, ry0, rx1, ry1 = chosen[1]
        cx = round(((lx0 + lx1) * 0.5 + (rx0 + rx1) * 0.5) * 0.5)
        cy = round(max(ly1, ry1) - 1)
    else:
        cx, cy = int(w * 0.58), int(h * 0.62)

    # Pad eye boxes cleanly so entire dark eye rim & top brow are covered on blink
    chosen = [(max(1, a - 2), max(1, b - 3), min(w - 2, c + 2), min(h - 2, d + 2)) for a, b, c, d in chosen]
    return chosen, (cx, cy)


def _sample_local_fur(im: Image.Image, bx0: int, by0: int, bx1: int, by1: int, kind: str) -> tuple[int, int, int, int]:
    px = im.load()
    w, h = im.size
    samples: list[tuple[int, int, int, int]] = []
    for sx in range(max(0, bx0), min(w, bx1 + 1)):
        for sy in (max(0, by0 - 3), max(0, by0 - 2), min(h - 1, by1 + 2), min(h - 1, by1 + 3)):
            r, g, b, a = px[sx, sy]
            if a == 255:
                if kind == "royal_popuh" and max(r, g, b) <= 95:
                    samples.append((r, g, b, 255))
                elif kind != "royal_popuh" and max(r, g, b) >= 115 and not (r > g + 25 and b < 175):
                    samples.append((r, g, b, 255))
    if samples:
        return _median_color(samples)
    if kind == "royal_popuh":
        return (48, 46, 60, 255)
    if kind == "trepuh":
        return (148, 134, 118, 255)
    if kind == "mint_popuh":
        return (222, 250, 236, 255)
    return (250, 244, 232, 255)


def _build_blink_and_talk(kind: str) -> None:
    im = Image.open(UI_DIR / f"portrait_{kind}.png").convert("RGBA")
    w, h = im.size
    eye_boxes, (mcx, mcy) = _detect_eyes_and_nose(im, kind)
    outline_col = (24, 22, 32, 255) if kind != "royal_popuh" else (18, 16, 22, 255)
    happy_line_col = (255, 222, 128, 255) if kind == "royal_popuh" else outline_col
    print(f"  {kind}: eyes={eye_boxes}, mouth_center=({mcx},{mcy})")

    # 1. BLINK frame: fill eyes with local fur color and draw crisp happy `^ ^` closed eyelids
    blink = im.copy()
    bd = ImageDraw.Draw(blink)
    for (ex0, ey0, ex1, ey1) in eye_boxes:
        fur = _sample_local_fur(im, ex0, ey0, ex1, ey1, kind)
        # Clear eye area slightly rounded
        bd.rectangle((ex0, ey0, ex1, ey1), fill=fur)
        ew = ex1 - ex0
        ey_mid = (ey0 + ey1) // 2 + 1
        pts = [
            (ex0 + 1, ey_mid + 1),
            (ex0 + ew // 3, ey_mid - 1),
            (ex1 - ew // 3, ey_mid - 1),
            (ex1 - 1, ey_mid + 1),
        ]
        bd.line(pts, fill=happy_line_col, width=2)
    blink.save(UI_DIR / f"portrait_{kind}_blink.png")

    # 2. TALK frame: open happy chirp mouth below nose (or cheerful happy eyes for player_gold which already has open mouth)
    talk = im.copy()
    td = ImageDraw.Draw(talk)
    if kind == "player_gold":
        # player_gold already has big open smile -> make talk frame a cheerful joyful wink/laugh!
        if len(eye_boxes) == 2:
            for (ex0, ey0, ex1, ey1) in eye_boxes:
                fur = _sample_local_fur(im, ex0, ey0, ex1, ey1, kind)
                td.rectangle((ex0, ey0, ex1, ey1), fill=fur)
                ew = ex1 - ex0
                ey_mid = (ey0 + ey1) // 2 + 1
                td.line([(ex0 + 1, ey_mid + 1), (ex0 + ew // 2, ey_mid - 2), (ex1 - 1, ey_mid + 1)], fill=outline_col, width=2)
    else:
        # Locate small :3 mouth cluster slightly below (mcx, mcy) and draw cute open chirp mouth!
        m_fur = _sample_local_fur(im, mcx - 6, mcy - 2, mcx + 6, mcy + 6, kind)
        tpx = talk.load()
        for yy in range(max(0, mcy - 1), min(h, mcy + 7)):
            for xx in range(max(0, mcx - 7), min(w, mcx + 8)):
                r, g, b, a = tpx[xx, yy]
                if a > 0 and max(r, g, b) < 120:
                    tpx[xx, yy] = m_fur
        # Draw cute little open D-shaped happy chirp mouth
        mx0, mx1 = mcx - 4, mcx + 4
        my0, my1 = mcy + 1, mcy + 6
        td.line((mx0, my0, mx1, my0), fill=outline_col, width=1)
        td.rectangle((mx0 + 1, my0 + 1, mx1 - 1, my1 - 1), fill=(166, 52, 68, 255))
        td.rectangle((mx0 + 2, my1 - 2, mx1 - 2, my1 - 1), fill=(244, 134, 146, 255))
        td.arc((mx0, my0 - 2, mx1, my1 + 1), 0, 180, fill=outline_col, width=1)
    talk.save(UI_DIR / f"portrait_{kind}_talk.png")


def main() -> None:
    _derive_straw_buttons()

    sheet = Image.open(SNEZHIK_CONCEPT)
    sw, sh = sheet.size
    print("Building Snezhik blink & talk frames from snezhik_concept.png...")
    _extract_snezhik_quad(sw // 2, 0, sw, sh // 2, trim_bottom_shadow=True).save(UI_DIR / "portrait_snezhik_blink.png")
    _extract_snezhik_quad(0, sh // 2, sw // 2, sh, trim_bottom_shadow=False).save(UI_DIR / "portrait_snezhik_talk.png")

    for kind in ["player_baby", "player_gold", "royal_popuh", "trepuh", "mint_popuh"]:
        _build_blink_and_talk(kind)

    # Render contact sheet checking all 6 portraits × (idle | blink | talk)
    names = ["player_baby", "player_gold", "snezhik", "royal_popuh", "trepuh", "mint_popuh"]
    cell_w, cell_h = 156, 126
    check = Image.new("RGBA", (cell_w * 3 + 32, cell_h * len(names) + 42), (96, 152, 62, 255))
    cd = ImageDraw.Draw(check)
    for r_i, nm in enumerate(names):
        y = 16 + r_i * cell_h
        for c_i, suf in enumerate(["", "_blink", "_talk"]):
            x = 16 + c_i * cell_w
            fim = Image.open(UI_DIR / f"portrait_{nm}{suf}.png").convert("RGBA")
            check.alpha_composite(fim, (x + (cell_w - fim.width) // 2, y + (cell_h - fim.height) // 2))
            cd.rectangle((x, y, x + cell_w - 4, y + cell_h - 4), outline=(54, 92, 34, 120), width=1)
    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    check.save(CHECK_OUT)
    print("Saved portrait animation check:", CHECK_OUT)


if __name__ == "__main__":
    main()
