#!/usr/bin/env python3
"""Generate cohesive 'Birch Bark & Carved Wood' pixel-art UI 9-slice textures, HUD icons, and distinct berry icons."""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = PROJECT_ROOT / "assets/original/ui"
ICONS_DIR = PROJECT_ROOT / "assets/original/icons"
PREVIEW_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/ui_kit_preview.png"
)

# Canonical Popuhovo Birch & Carved Wood palette
OUTLINE = (58, 35, 20, 255)
WALNUT = (94, 56, 30, 255)
OAK = (139, 87, 46, 255)
OAK_HI = (182, 124, 72, 255)
OAK_LT = (212, 158, 102, 255)
BIRCH = (244, 234, 210, 255)
BIRCH_HI = (252, 246, 228, 255)
BIRCH_SH = (228, 212, 178, 255)
BIRCH_MARK = (196, 174, 138, 255)
MOSS_DK = (62, 102, 42, 255)
MOSS_MD = (102, 148, 60, 255)
MOSS_LT = (146, 196, 82, 255)
FLOWER_PINK = (238, 138, 166, 255)
FLOWER_BLUE = (128, 186, 238, 255)
FLOWER_GOLD = (248, 204, 74, 255)


def _rounded_rect_mask(w: int, h: int, r: int, x: int, y: int) -> bool:
    if x < 0 or y < 0 or x >= w or y >= h:
        return False
    cx = max(r, min(w - 1 - r, x))
    cy = max(r, min(h - 1 - r, y))
    dx = x - cx
    dy = y - cy
    return (dx * dx + dy * dy) <= (r + 0.35) ** 2


def _add_moss_cluster(im: Image.Image, pts: list[tuple[int, int, int]]) -> None:
    px = im.load()
    w, h = im.size
    for cx, cy, rad in pts:
        for y in range(max(0, cy - rad - 1), min(h, cy + rad + 2)):
            for x in range(max(0, cx - rad - 1), min(w, cx + rad + 2)):
                d = math.hypot(x - cx, y - cy)
                if d <= rad - 0.8:
                    px[x, y] = MOSS_LT if (y < cy and x <= cx) else MOSS_MD
                elif d <= rad + 0.1:
                    px[x, y] = MOSS_DK


def _add_flower(im: Image.Image, cx: int, cy: int, petal_col: tuple[int, int, int, int]) -> None:
    px = im.load()
    w, h = im.size
    for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
        nx, ny = cx + dx, cy + dy
        if 0 <= nx < w and 0 <= ny < h:
            px[nx, ny] = petal_col
    if 0 <= cx < w and 0 <= cy < h:
        px[cx, cy] = FLOWER_GOLD


def build_panel_birch() -> Image.Image:
    w, h = 64, 64
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(h):
        for x in range(w):
            if not _rounded_rect_mask(w, h, 8, x, y):
                continue
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge <= 1:
                px[x, y] = OUTLINE
            elif edge <= 2:
                px[x, y] = OAK_HI if (y < h // 2 or x < w // 2) else WALNUT
            elif edge <= 5:
                px[x, y] = OAK_LT if (x + y) % 11 == 0 and y < 8 else OAK
            elif edge <= 7:
                px[x, y] = WALNUT
            elif edge == 8:
                px[x, y] = BIRCH_SH
            else:
                if (x + y * 3) % 29 == 0 and x % 5 < 3:
                    px[x, y] = BIRCH_MARK
                elif y < 13:
                    px[x, y] = BIRCH_HI
                else:
                    px[x, y] = BIRCH
    # Moss & tiny blossoms tucked strictly inside corner margins (<=14px so center 9-slice stretches cleanly!)
    _add_moss_cluster(im, [(6, 5, 3), (10, 4, 2), (4, 9, 2), (57, 6, 3), (53, 4, 2), (6, 58, 3), (57, 58, 2)])
    _add_flower(im, 8, 5, FLOWER_PINK)
    _add_flower(im, 56, 6, FLOWER_BLUE)
    _add_flower(im, 7, 57, FLOWER_GOLD)
    return im


def build_panel_darkwood() -> Image.Image:
    w, h = 48, 48
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(h):
        for x in range(w):
            if not _rounded_rect_mask(w, h, 6, x, y):
                continue
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge <= 1:
                px[x, y] = (38, 22, 12, 255)
            elif edge <= 3:
                px[x, y] = OAK_HI if y < 6 else (72, 42, 22, 255)
            elif edge <= 5:
                px[x, y] = OAK
            else:
                if (x * 2 + y * 5) % 23 == 0:
                    px[x, y] = (84, 50, 26, 255)
                else:
                    px[x, y] = (104, 64, 34, 255) if y < h - 8 else (88, 52, 28, 255)
    _add_moss_cluster(im, [(5, 5, 2), (42, 5, 2)])
    _add_flower(im, 6, 5, FLOWER_GOLD)
    return im


def build_button(state: str) -> Image.Image:
    w, h = 48, 32
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    pal = {
        "normal": ((58, 35, 20, 255), (212, 158, 102, 255), (144, 92, 48, 255), (242, 230, 202, 255), (222, 204, 168, 255)),
        "hover": ((68, 40, 18, 255), (246, 206, 112, 255), (176, 116, 54, 255), (252, 242, 214, 255), (236, 218, 178, 255)),
        "pressed": ((48, 28, 16, 255), (112, 70, 38, 255), (130, 82, 42, 255), (216, 198, 164, 255), (196, 176, 140, 255)),
        "disabled": ((84, 72, 62, 220), (146, 132, 116, 220), (118, 104, 90, 220), (198, 188, 172, 220), (182, 172, 156, 220)),
    }[state]
    ol, top_hi, wood, face, face_sh = pal
    for y in range(h):
        for x in range(w):
            if not _rounded_rect_mask(w, h, 5, x, y):
                continue
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge <= 1:
                px[x, y] = ol
            elif y == 2 or x == 2:
                px[x, y] = top_hi
            elif edge <= 4:
                px[x, y] = wood
            elif edge == 5:
                px[x, y] = face_sh if y > h // 2 else top_hi
            else:
                px[x, y] = face_sh if y >= h - 8 else face
    return im


def build_slot(active: bool) -> Image.Image:
    w, h = 40, 40
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    ol = (76, 44, 16, 255) if active else OUTLINE
    rim = (244, 198, 76, 255) if active else OAK
    rim_hi = (255, 232, 148, 255) if active else OAK_HI
    inner = (250, 240, 214, 255) if active else (234, 220, 188, 255)
    inner_dk = (232, 214, 172, 255) if active else (214, 196, 160, 255)
    for y in range(h):
        for x in range(w):
            if not _rounded_rect_mask(w, h, 6, x, y):
                continue
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge == 0:
                px[x, y] = ol
            elif edge == 1:
                px[x, y] = rim_hi if (y < h // 2 or x < w // 2) else rim
            elif edge <= 3:
                px[x, y] = rim
            elif edge == 4:
                px[x, y] = WALNUT if not active else (188, 128, 42, 255)
            else:
                # Subtle woven wicker basket hatch
                weave = ((x // 3 + y // 3) % 2 == 0) and (x % 3 == 0 or y % 3 == 0)
                px[x, y] = inner_dk if weave else inner
    return im


def build_medallion_frame() -> Image.Image:
    s = 64
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    px = im.load()
    c = (s - 1) / 2.0
    for y in range(s):
        for x in range(s):
            d = math.hypot(x - c, y - c)
            if d > 31.2:
                continue
            if d > 29.4:
                px[x, y] = OUTLINE
            elif d > 24.4:
                light = (- (x - c) - (y - c)) / 42.0
                if light > 0.25:
                    px[x, y] = OAK_LT
                elif light < -0.25:
                    px[x, y] = WALNUT
                else:
                    px[x, y] = OAK
            elif d > 23.0:
                px[x, y] = OUTLINE
            else:
                px[x, y] = BIRCH_SH if d > 20.5 else BIRCH_HI
    _add_moss_cluster(im, [(13, 11, 3), (17, 8, 2), (50, 52, 3), (46, 55, 2)])
    _add_flower(im, 14, 10, FLOWER_PINK)
    _add_flower(im, 50, 52, FLOWER_BLUE)
    return im


def build_journal_spread() -> Image.Image:
    w, h = 120, 80
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(h):
        for x in range(w):
            if not _rounded_rect_mask(w, h, 7, x, y):
                continue
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge <= 1:
                px[x, y] = OUTLINE
            elif edge <= 4:
                px[x, y] = OAK_HI if y < 6 else WALNUT
            elif edge <= 7:
                px[x, y] = OAK
            elif edge == 8:
                px[x, y] = OUTLINE
            elif edge == 9:
                px[x, y] = BIRCH_SH
            else:
                if (x * 3 + y * 7) % 41 == 0 and x % 4 < 2:
                    px[x, y] = BIRCH_MARK
                else:
                    px[x, y] = BIRCH_HI if y < 14 else BIRCH
    _add_moss_cluster(im, [(7, 6, 3), (112, 6, 3), (7, 73, 3), (112, 73, 3)])
    _add_flower(im, 8, 6, FLOWER_GOLD)
    _add_flower(im, 111, 7, FLOWER_PINK)
    return im


def build_bars() -> dict[str, Image.Image]:
    out: dict[str, Image.Image] = {}
    w, h = 32, 16
    bg = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = bg.load()
    for y in range(h):
        for x in range(w):
            if not _rounded_rect_mask(w, h, 4, x, y):
                continue
            edge = min(x, y, w - 1 - x, h - 1 - y)
            if edge == 0:
                px[x, y] = OUTLINE
            elif edge == 1:
                px[x, y] = OAK
            elif edge == 2:
                px[x, y] = (72, 48, 32, 255)
            else:
                px[x, y] = (92, 66, 46, 255) if y < 6 else (108, 78, 56, 255)
    out["ui_bar_bg.png"] = bg

    specs = {
        "ui_bar_fluff.png": ((254, 246, 224, 255), (242, 212, 166, 255), (214, 174, 122, 255)),
        "ui_bar_warn.png": ((248, 198, 134, 255), (222, 136, 74, 255), (178, 92, 48, 255)),
        "ui_bar_crown.png": ((255, 240, 146, 255), (244, 194, 60, 255), (204, 144, 34, 255)),
    }
    for name, (hi, md, sh) in specs.items():
        bar = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        bpx = bar.load()
        for y in range(2, h - 2):
            for x in range(2, w - 2):
                if y <= 4:
                    bpx[x, y] = hi
                elif y >= h - 4:
                    bpx[x, y] = sh
                else:
                    bpx[x, y] = md
        out[name] = bar
    return out


def _outline_icon(im: Image.Image, ol_col: tuple[int, int, int, int] = (46, 28, 16, 255)) -> Image.Image:
    w, h = im.size
    px = im.load()
    out = im.copy()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 0:
                continue
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] > 0:
                    opx[x, y] = ol_col
                    break
    return out


def build_hud_icons() -> dict[str, Image.Image]:
    icons: dict[str, Image.Image] = {}

    # 1. Sun / Morning / Evening / Moon (24x24)
    def mk_sun(core_col, ray_col, y_shift=0) -> Image.Image:
        im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        cy = 12 + y_shift
        for a in range(0, 360, 45):
            rad = math.radians(a)
            x1 = round(12 + math.cos(rad) * 7.2)
            y1 = round(cy + math.sin(rad) * 7.2)
            x2 = round(12 + math.cos(rad) * 9.6)
            y2 = round(cy + math.sin(rad) * 9.6)
            d.line((x1, y1, x2, y2), fill=ray_col, width=2)
        d.ellipse((7, cy - 5, 17, cy + 5), fill=core_col)
        d.ellipse((9, cy - 3, 13, cy + 1), fill=(255, 250, 210, 255))
        return _outline_icon(im)

    icons["icon_day.png"] = mk_sun((250, 206, 62, 255), (242, 168, 46, 255), 0)
    icons["icon_morning.png"] = mk_sun((254, 184, 108, 255), (246, 136, 98, 255), 1)

    ev = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    ed = ImageDraw.Draw(ev)
    ed.ellipse((6, 7, 18, 17), fill=(242, 126, 78, 255))
    ed.ellipse((9, 8, 15, 13), fill=(254, 198, 104, 255))
    ed.rectangle((4, 16, 19, 18), fill=(116, 86, 134, 255))
    icons["icon_evening.png"] = _outline_icon(ev)

    mo = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    mpx = mo.load()
    for y in range(24):
        for x in range(24):
            if math.hypot(x - 11, y - 12) <= 7.2 and math.hypot(x - 14.8, y - 10.2) >= 5.6:
                mpx[x, y] = (182, 224, 254, 255) if y < 12 else (130, 182, 236, 255)
    for sx, sy in [(17, 6), (18, 14), (7, 5)]:
        mpx[sx, sy] = (254, 240, 152, 255)
    icons["icon_night.png"] = _outline_icon(mo)

    # 2. Sound on / off
    def mk_sound(on: bool) -> Image.Image:
        im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        d.rectangle((4, 9, 8, 15), fill=(214, 174, 122, 255))
        d.polygon([(8, 9), (14, 5), (14, 19), (8, 15)], fill=(182, 124, 72, 255))
        if on:
            d.arc((13, 8, 19, 16), -55, 55, fill=(114, 198, 96, 255), width=2)
            d.arc((15, 5, 22, 19), -55, 55, fill=(146, 216, 122, 255), width=2)
        else:
            d.line((16, 8, 21, 16), fill=(224, 86, 78, 255), width=2)
            d.line((21, 8, 16, 16), fill=(224, 86, 78, 255), width=2)
        return _outline_icon(im)

    icons["icon_sound_on.png"] = mk_sound(True)
    icons["icon_sound_off.png"] = mk_sound(False)

    # 3. Journal (birch book), Menu (3 carved bars), Zoom +/-, Puff cloud, Save/Load
    jb = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    jd = ImageDraw.Draw(jb)
    jd.rectangle((4, 5, 19, 19), fill=(139, 87, 46, 255))
    jd.rectangle((6, 6, 11, 17), fill=(244, 234, 210, 255))
    jd.rectangle((12, 6, 18, 17), fill=(252, 246, 228, 255))
    jd.line((11, 6, 11, 18), fill=(182, 154, 114, 255))
    jd.rectangle((13, 4, 16, 10), fill=(224, 96, 98, 255))  # bookmark ribbon
    icons["icon_journal.png"] = _outline_icon(jb)

    mn = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    mnd = ImageDraw.Draw(mn)
    for ry in (6, 11, 16):
        mnd.rectangle((5, ry, 18, ry + 2), fill=(238, 214, 166, 255))
    icons["icon_menu.png"] = _outline_icon(mn)

    def mk_zoom(plus: bool) -> Image.Image:
        im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        d.ellipse((4, 4, 16, 16), fill=(192, 230, 246, 255), outline=(139, 87, 46, 255), width=2)
        d.line((14, 14, 20, 20), fill=(116, 72, 36, 255), width=3)
        d.line((7, 10, 13, 10), fill=(58, 35, 20, 255), width=2)
        if plus:
            d.line((10, 7, 10, 13), fill=(58, 35, 20, 255), width=2)
        return _outline_icon(im)

    icons["icon_zoom_in.png"] = mk_zoom(True)
    icons["icon_zoom_out.png"] = mk_zoom(False)

    # 4. Fluff heart/cloud & Grey/Gold Crowns & Berry pips
    fl = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fl)
    for cx, cy, r in [(8, 12, 4), (15, 12, 4), (12, 8, 5), (12, 14, 5)]:
        fd.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(254, 246, 228, 255))
    fd.ellipse((8, 9, 11, 11), fill=(246, 174, 182, 255))
    fd.ellipse((14, 9, 17, 11), fill=(246, 174, 182, 255))
    icons["icon_fluff.png"] = _outline_icon(fl)

    def mk_crown(gold: bool) -> Image.Image:
        im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        fill_c = (248, 202, 58, 255) if gold else (164, 172, 184, 255)
        hi_c = (255, 242, 162, 255) if gold else (218, 224, 232, 255)
        gem_c = (232, 84, 98, 255) if gold else (120, 166, 214, 255)
        d.polygon([(4, 17), (4, 8), (8, 12), (12, 6), (16, 12), (20, 8), (20, 17)], fill=fill_c)
        d.rectangle((5, 15, 19, 18), fill=fill_c)
        d.point((12, 7), fill=hi_c)
        d.rectangle((11, 13, 13, 15), fill=gem_c)
        return _outline_icon(im)

    icons["icon_crown_grey.png"] = mk_crown(False)
    icons["icon_crown_gold.png"] = mk_crown(True)

    for pname, body_c, leaf_c in [
        ("icon_berry_pip_empty.png", (156, 138, 118, 170), (112, 124, 88, 170)),
        ("icon_berry_pip_full.png", (234, 106, 126, 255), (114, 184, 72, 255)),
        ("icon_berry_pip_warn.png", (234, 72, 58, 255), (154, 124, 52, 255)),
    ]:
        pm = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
        pd = ImageDraw.Draw(pm)
        pd.ellipse((5, 6, 15, 16), fill=body_c)
        pd.polygon([(7, 6), (10, 3), (13, 6)], fill=leaf_c)
        pd.point((8, 9), fill=(255, 238, 228, 255))
        icons[pname] = _outline_icon(pm)

    pf = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    pfd = ImageDraw.Draw(pf)
    pfd.ellipse((5, 7, 17, 17), fill=(252, 246, 232, 255))
    pfd.polygon([(6, 15), (4, 19), (10, 16)], fill=(252, 246, 232, 255))
    pfd.point((9, 12), fill=(86, 134, 204, 255))
    pfd.point((12, 12), fill=(86, 134, 204, 255))
    pfd.point((15, 12), fill=(86, 134, 204, 255))
    icons["icon_puff.png"] = _outline_icon(pf)

    for sname, arr_y in [("icon_save.png", 1), ("icon_load.png", -1)]:
        si = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        sd = ImageDraw.Draw(si)
        sd.rectangle((5, 5, 18, 19), fill=(182, 124, 72, 255))
        sd.rectangle((8, 6, 15, 11), fill=(244, 234, 210, 255))
        if arr_y > 0:
            sd.polygon([(9, 13), (15, 13), (12, 17)], fill=(122, 196, 86, 255))
        else:
            sd.polygon([(9, 16), (15, 16), (12, 12)], fill=(128, 186, 238, 255))
        icons[sname] = _outline_icon(si)

    return icons


def build_distinct_berries() -> dict[str, Image.Image]:
    out: dict[str, Image.Image] = {}

    # Raspberry: plump pink-crimson berry built from tiny round drupelets + green calyx
    rb = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rb)
    for cx, cy in [(9, 10), (14, 10), (8, 13), (12, 13), (15, 13), (10, 16), (13, 16), (12, 18)]:
        rd.ellipse((cx - 2, cy - 2, cx + 2, cy + 2), fill=(224, 62, 102, 255))
        rd.point((cx - 1, cy - 1), fill=(252, 146, 176, 255))
    rd.polygon([(7, 8), (12, 4), (16, 8)], fill=(96, 164, 62, 255))
    out["berry_raspberry.png"] = _outline_icon(rb)

    # Cranberry: twin glossy deep bog-ruby berries on a thin stem
    cb = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cb)
    cd.line((12, 4, 8, 11), fill=(116, 76, 44, 255), width=2)
    cd.line((12, 4, 16, 13), fill=(116, 76, 44, 255), width=2)
    cd.ellipse((4, 10, 11, 17), fill=(192, 34, 58, 255))
    cd.ellipse((12, 12, 19, 19), fill=(214, 46, 72, 255))
    cd.point((6, 12), fill=(254, 178, 192, 255))
    cd.point((14, 14), fill=(254, 178, 192, 255))
    out["berry_cranberry.png"] = _outline_icon(cb)

    # Currant: dangling strand of glossy dark indigo-purple currants
    cu = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    cud = ImageDraw.Draw(cu)
    cud.line((7, 5, 15, 17), fill=(104, 146, 62, 255), width=2)
    for cx, cy in [(8, 8), (11, 11), (8, 13), (14, 15), (11, 17)]:
        cud.ellipse((cx - 2, cy - 2, cx + 2, cy + 2), fill=(76, 46, 108, 255))
        cud.point((cx - 1, cy - 1), fill=(168, 134, 212, 255))
    cud.ellipse((11, 4, 17, 8), fill=(118, 176, 70, 255))
    out["berry_currant.png"] = _outline_icon(cu)

    # Lingonberry: bright scarlet berry cluster beside dark emerald leaf
    lb = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lb)
    ld.ellipse((11, 6, 19, 12), fill=(72, 138, 58, 255))
    for cx, cy in [(8, 11), (13, 13), (9, 16), (14, 17)]:
        ld.ellipse((cx - 2, cy - 2, cx + 2, cy + 2), fill=(228, 52, 44, 255))
        ld.point((cx - 1, cy - 1), fill=(255, 168, 142, 255))
    out["berry_lingonberry.png"] = _outline_icon(lb)

    # Gooseberry: striped translucent lime-green berries
    gb = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gb)
    gd.line((12, 4, 9, 10), fill=(94, 138, 54, 255), width=2)
    gd.line((12, 4, 16, 12), fill=(94, 138, 54, 255), width=2)
    gd.ellipse((5, 9, 12, 17), fill=(156, 206, 86, 255))
    gd.ellipse((12, 11, 19, 19), fill=(176, 224, 104, 255))
    gd.line((8, 10, 8, 16), fill=(220, 244, 166, 255))
    gd.line((15, 12, 15, 18), fill=(220, 244, 166, 255))
    out["berry_gooseberry.png"] = _outline_icon(gb)

    return out


def main() -> None:
    UI_DIR.mkdir(parents=True, exist_ok=True)
    ICONS_DIR.mkdir(parents=True, exist_ok=True)

    assets: dict[str, Image.Image] = {
        "ui_panel_birch.png": build_panel_birch(),
        "ui_panel_darkwood.png": build_panel_darkwood(),
        "ui_btn_normal.png": build_button("normal"),
        "ui_btn_hover.png": build_button("hover"),
        "ui_btn_pressed.png": build_button("pressed"),
        "ui_btn_disabled.png": build_button("disabled"),
        "ui_slot_normal.png": build_slot(False),
        "ui_slot_active.png": build_slot(True),
        "ui_medallion_frame.png": build_medallion_frame(),
        "ui_journal_spread.png": build_journal_spread(),
    }
    assets.update(build_bars())
    assets.update(build_hud_icons())

    for fname, im in assets.items():
        im.save(UI_DIR / fname)
    berries = build_distinct_berries()
    for fname, im in berries.items():
        im.save(ICONS_DIR / fname)

    print(f"Generated {len(assets)} UI textures in {UI_DIR} and {len(berries)} berry icons in {ICONS_DIR}")

    # Visual kit check sheet (2x nearest)
    sheet = Image.new("RGBA", (540, 250), (54, 72, 48, 255))
    x = 12
    for key in ["ui_panel_birch.png", "ui_panel_darkwood.png", "ui_medallion_frame.png", "ui_journal_spread.png", "ui_slot_normal.png", "ui_slot_active.png"]:
        im = assets[key]
        sheet.alpha_composite(im, (x, 12))
        x += im.width + 10
    bx = 12
    for key in ["ui_btn_normal.png", "ui_btn_hover.png", "ui_btn_pressed.png", "ui_btn_disabled.png", "ui_bar_bg.png", "ui_bar_fluff.png", "ui_bar_warn.png", "ui_bar_crown.png"]:
        im = assets[key]
        sheet.alpha_composite(im, (bx, 110))
        bx += im.width + 8
    ix, iy = 12, 160
    for _key, im in sorted(list(build_hud_icons().items()) + list(berries.items())):
        sheet.alpha_composite(im, (ix, iy))
        ix += 30
        if ix > 500:
            ix = 12
            iy += 32

    PREVIEW_PATH.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST).save(PREVIEW_PATH)
    print(f"Saved UI kit preview: {PREVIEW_PATH}")


if __name__ == "__main__":
    main()
