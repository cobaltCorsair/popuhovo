#!/usr/bin/env python3
"""Build bespoke interior room bases (greenhouse, wigwam) and 3 signature interior props."""

from __future__ import annotations

import math
import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from fix_portraits_and_buttons import _clean_box_downsample

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
INT_DIR = PROJECT_ROOT / "assets/original/interior"
CHECK_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/new_interiors_art_check.png"
)


def _crop_downsample(im: Image.Image, target_h: int) -> Image.Image:
    bbox = im.getbbox()
    cropped = im.crop(bbox) if bbox else im
    return _clean_box_downsample(cropped, target_height=target_h)


def _build_greenhouse_interior_base() -> Image.Image:
    """Derive glass-domed botanical interior from nest_interior_base preserving exact silhouette & bounds."""
    base = Image.open(INT_DIR / "nest_interior_base.png").convert("RGBA")
    w, h = base.size
    out = base.copy()
    px = out.load()

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 10 or (r + g + b < 175):
                continue

            in_floor = ((x - 157.0) / 100.0) ** 2 + ((y - 116.0) / 44.0) ** 2 <= 1.0
            in_win_l = ((x - 103.0) / 15.0) ** 2 + ((y - 44.0) / 17.0) ** 2 <= 1.0
            in_win_r = ((x - 213.0) / 15.0) ** 2 + ((y - 44.0) / 17.0) ** 2 <= 1.0
            is_bright_pane = (r > 195 and g > 175 and b > 155)

            if (in_win_l or in_win_r) and is_bright_pane:
                # Turquoise sunlit conservatory glass with slim timber mullions strictly inside arched window opening
                if x % 10 == 0 or y % 11 == 0:
                    px[x, y] = (146, 98, 54, a)
                else:
                    sky_r = min(255, int(r * 0.56 + 78))
                    sky_g = min(255, int(g * 0.80 + 72))
                    sky_b = min(255, int(b * 0.96 + 68))
                    px[x, y] = (sky_r, sky_g, sky_b, a)
            elif in_floor and y >= 72:
                # Soft warm sandstone-and-timber botanical floor wash
                px[x, y] = (min(255, int(r * 0.96 + 8)), min(255, int(g * 1.02 + 4)), min(255, int(b * 1.04)), a)
            elif g > r * 0.92:
                # Lusher emerald-moss greenery along rim and vines
                px[x, y] = (min(255, int(r * 0.78)), min(255, int(g * 1.12)), min(255, int(b * 0.84)), a)

    out.save(INT_DIR / "greenhouse_interior_base.png")
    return out


def _build_wigwam_interior_base() -> Image.Image:
    """Derive warm stitched birch-and-canvas spirit lodge interior preserving exact silhouette & bounds."""
    base = Image.open(INT_DIR / "nest_interior_base.png").convert("RGBA")
    w, h = base.size
    out = base.copy()
    px = out.load()

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 10 or (r + g + b < 175):
                continue

            in_floor = ((x - 157.0) / 100.0) ** 2 + ((y - 116.0) / 44.0) ** 2 <= 1.0
            in_inner_bowl = ((x - 159.0) / 106.0) ** 2 + ((y - 78.0) / 56.0) ** 2 <= 1.0
            in_win_l = ((x - 103.0) / 15.0) ** 2 + ((y - 44.0) / 17.0) ** 2 <= 1.0
            in_win_r = ((x - 213.0) / 15.0) ** 2 + ((y - 44.0) / 17.0) ** 2 <= 1.0
            is_bright_pane = (r > 195 and g > 175 and b > 155)

            if (in_win_l or in_win_r) and is_bright_pane:
                px[x, y] = (min(255, int(r * 0.86 + 34)), min(255, int(g * 0.78 + 30)), min(255, int(b * 0.90 + 42)), a)
            elif in_inner_bowl and not in_floor and y >= 28:
                # Curved diamond trim following the lodge wall arc
                arc_y = 66.0 - 0.0014 * ((x - 160.0) ** 2)
                dy = y - arc_y
                band = abs((x % 16) - 8) + abs(int(round(dy)))
                if abs(dy) <= 4.2 and band in (6, 7):
                    px[x, y] = (164, 82, 58, a)  # terracotta spirit motif
                elif abs(dy) <= 4.2 and band in (3, 4):
                    px[x, y] = (74, 92, 132, a)  # indigo spirit thread
                else:
                    px[x, y] = (min(255, int(r * 1.04)), min(255, int(g * 0.95)), min(255, int(b * 0.86)), a)
            elif in_floor and y >= 72:
                px[x, y] = (min(255, int(r * 0.95)), min(255, int(g * 0.87)), min(255, int(b * 0.77)), a)
            elif g > r * 0.92:
                if (x + y) % 19 == 0:
                    px[x, y] = (122, 198, 206, a)
                else:
                    px[x, y] = (min(255, int(r * 1.08)), min(255, int(g * 0.90)), min(255, int(b * 0.68)), a)

    out.save(INT_DIR / "wigwam_interior_base.png")
    return out


def _craft_greenhouse_berry_beds() -> Image.Image:
    """Raised wooden planter bed full of strawberries, cloudberries, herbs & cloche bell (2x -> 38h)."""
    im = Image.new("RGBA", (112, 88), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (54, 30, 16, 255)
    wood_dk = (118, 68, 34, 255)
    wood_md = (168, 104, 52, 255)
    wood_lt = (210, 146, 78, 255)
    soil = (88, 56, 36, 255)
    leaf_dk = (58, 114, 48, 255)
    leaf_md = (94, 158, 68, 255)
    leaf_lt = (138, 196, 94, 255)

    # Raised wooden planter box base
    d.rounded_rectangle((8, 36, 104, 78), radius=4, fill=wood_md, outline=ol, width=2)
    d.rectangle((12, 46, 100, 74), fill=wood_dk)
    for px_x in range(20, 100, 18):
        d.line((px_x, 46, px_x, 74), fill=ol, width=2)
    d.rounded_rectangle((6, 32, 106, 46), radius=3, fill=wood_lt, outline=ol, width=2)
    d.rectangle((12, 35, 100, 42), fill=soil)

    # Lush berry foliage bushes across bed
    for bx, by, r in [(24, 32, 14), (44, 28, 16), (66, 28, 16), (86, 32, 14)]:
        d.ellipse((bx - r, by - r, bx + r, by + r), fill=leaf_dk, outline=ol, width=2)
        d.ellipse((bx - r + 3, by - r + 2, bx + r - 3, by + r - 4), fill=leaf_md)
        d.ellipse((bx - r + 6, by - r + 4, bx + r - 6, by + r - 9), fill=leaf_lt)

    # Ripe strawberries (left), amber cloudberries (center), purple lavender sprigs (right)
    for sx, sy in [(20, 30), (30, 24), (38, 33)]:
        d.ellipse((sx - 4, sy - 4, sx + 4, sy + 5), fill=(214, 56, 62, 255), outline=ol, width=1)
        d.rectangle((sx - 1, sy - 2, sx, sy - 1), fill=(255, 188, 178, 255))
    for cx, cy in [(52, 22), (62, 31), (70, 24)]:
        d.ellipse((cx - 4, cy - 4, cx + 4, cy + 4), fill=(242, 172, 48, 255), outline=ol, width=1)
        d.rectangle((cx - 1, cy - 2, cx, cy - 1), fill=(255, 238, 148, 255))
    for lx in (82, 90, 96):
        d.line((lx, 36, lx, 16), fill=leaf_dk, width=2)
        for ly in (16, 21, 26):
            d.ellipse((lx - 3, ly - 2, lx + 3, ly + 2), fill=(166, 128, 206, 255), outline=ol, width=1)

    # Shimmering glass cloche dome over golden sprout on center-right
    d.pieslice((48, 8, 72, 36), 180, 360, fill=(196, 238, 246, 175), outline=(72, 118, 134, 255), width=2)
    d.ellipse((58, 5, 62, 9), fill=(238, 198, 92, 255), outline=ol, width=1)
    d.line((53, 18, 56, 14), fill=(255, 255, 255, 220), width=2)

    out = _crop_downsample(im, target_h=38)
    out.save(INT_DIR / "prop_greenhouse_berry_beds.png")
    return out


def _craft_salon_vanity() -> Image.Image:
    """Carved birchwood grooming vanity with gilt oval mirror, brush, ribbons & pearl compact (2x -> 44h)."""
    im = Image.new("RGBA", (98, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (54, 29, 16, 255)
    wood_dk = (128, 72, 34, 255)
    wood_md = (186, 116, 56, 255)
    wood_lt = (228, 166, 94, 255)
    gold_md = (232, 182, 62, 255)
    gold_lt = (255, 236, 148, 255)
    glass = (196, 228, 244, 255)
    glass_hi = (236, 250, 255, 255)
    rose = (212, 112, 128, 255)
    rose_lt = (242, 172, 184, 255)

    # Oval gilt mirror atop vanity
    d.ellipse((27, 8, 71, 52), fill=gold_md, outline=ol, width=2)
    d.ellipse((31, 12, 67, 48), fill=glass, outline=wood_dk, width=2)
    d.line((36, 24, 48, 16), fill=glass_hi, width=3)
    d.line((38, 32, 54, 20), fill=glass_hi, width=2)
    # Top pearl crest on mirror
    d.ellipse((45, 5, 53, 12), fill=gold_lt, outline=ol, width=1)

    # Vanity wooden stand & tabletop
    d.rounded_rectangle((12, 46, 86, 62), radius=4, fill=wood_lt, outline=ol, width=2)
    d.rectangle((16, 56, 82, 74), fill=wood_md, outline=ol, width=2)
    # Carved drawers & dusty-rose drape
    d.rectangle((22, 60, 44, 70), fill=wood_dk, outline=ol, width=1)
    d.rectangle((54, 60, 76, 70), fill=wood_dk, outline=ol, width=1)
    d.rectangle((31, 63, 35, 67), fill=gold_lt)
    d.rectangle((63, 63, 67, 67), fill=gold_lt)
    # Turned legs
    d.rectangle((16, 74, 24, 88), fill=wood_dk, outline=ol, width=2)
    d.rectangle((74, 74, 82, 88), fill=wood_dk, outline=ol, width=2)

    # Tabletop props: rose ribbon runner, wooden comb, Snezhik's pearl powder compact, perfume bottle
    d.rectangle((20, 48, 78, 54), fill=rose, outline=ol, width=1)
    d.rectangle((22, 49, 76, 51), fill=rose_lt)
    # Pearl compact left
    d.ellipse((22, 41, 34, 49), fill=(238, 234, 224, 255), outline=ol, width=1)
    d.ellipse((25, 42, 31, 46), fill=rose_lt)
    # Comb & ribbon spool center-right
    d.rectangle((42, 43, 56, 48), fill=gold_md, outline=ol, width=1)
    for tx in range(43, 55, 3):
        d.line((tx, 48, tx, 51), fill=ol, width=1)
    d.rounded_rectangle((64, 37, 74, 49), radius=3, fill=(172, 220, 232, 255), outline=ol, width=1)
    d.rectangle((67, 33, 71, 37), fill=gold_lt, outline=ol, width=1)

    out = _crop_downsample(im, target_h=44)
    out.save(INT_DIR / "prop_salon_vanity.png")
    return out


def _craft_spirit_totem_hearth() -> Image.Image:
    """Mossy spirit stone brazier with willow arches, feather charms & glowing turquoise flame (2x -> 46h)."""
    im = Image.new("RGBA", (92, 98), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    ol = (48, 28, 18, 255)
    stone_dk = (92, 98, 96, 255)
    stone_md = (134, 140, 134, 255)
    stone_lt = (174, 180, 168, 255)
    moss = (94, 146, 68, 255)
    wood_dk = (112, 66, 36, 255)
    wood_md = (162, 102, 54, 255)
    cyan_glow = (128, 234, 224, 255)
    gold_flame = (255, 222, 114, 255)

    # Flanking curved birch/willow posts
    d.rounded_rectangle((12, 14, 24, 78), radius=4, fill=wood_md, outline=ol, width=2)
    d.rounded_rectangle((68, 14, 80, 78), radius=4, fill=wood_md, outline=ol, width=2)
    d.arc((16, 6, 76, 36), 180, 360, fill=wood_dk, width=5)
    d.arc((18, 8, 74, 34), 180, 360, fill=wood_md, width=2)

    # Hanging feather charms from the arch
    for fx, fc in [(28, (226, 212, 178, 255)), (64, (158, 214, 218, 255))]:
        d.line((fx, 20, fx, 30), fill=ol, width=1)
        d.ellipse((fx - 3, 28, fx + 3, 40), fill=fc, outline=ol, width=1)

    # Central mossy stone brazier base & bowl
    d.rounded_rectangle((24, 52, 68, 86), radius=6, fill=stone_md, outline=ol, width=2)
    d.rectangle((28, 66, 64, 82), fill=stone_dk)
    d.ellipse((20, 44, 72, 60), fill=stone_lt, outline=ol, width=2)
    d.ellipse((26, 47, 66, 57), fill=(66, 48, 34, 255))

    # Glowing spirit flame (turquoise aura + golden core)
    d.polygon([(46, 24), (58, 42), (52, 53), (40, 53), (34, 42)], fill=cyan_glow, outline=ol)
    d.polygon([(46, 32), (52, 44), (46, 52), (40, 44)], fill=gold_flame)

    # Moss clumps on base corners
    for mx, my in [(25, 76), (60, 78), (22, 52)]:
        d.ellipse((mx - 4, my - 3, mx + 5, my + 4), fill=moss, outline=ol, width=1)

    out = _crop_downsample(im, target_h=46)
    out.save(INT_DIR / "prop_spirit_totem_hearth.png")
    return out


def main() -> None:
    INT_DIR.mkdir(parents=True, exist_ok=True)
    gh_base = _build_greenhouse_interior_base()
    wg_base = _build_wigwam_interior_base()
    beds = _craft_greenhouse_berry_beds()
    vanity = _craft_salon_vanity()
    totem = _craft_spirit_totem_hearth()
    print("Saved greenhouse_interior_base.png:", gh_base.size)
    print("Saved wigwam_interior_base.png:", wg_base.size)
    print("Saved prop_greenhouse_berry_beds.png:", beds.size)
    print("Saved prop_salon_vanity.png:", vanity.size)
    print("Saved prop_spirit_totem_hearth.png:", totem.size)

    # Composite 2x check sheet
    sheet = Image.new("RGBA", (660, 320), (32, 22, 16, 255))
    sheet.alpha_composite(gh_base, (8, 8))
    sheet.alpha_composite(wg_base, (336, 8))
    d = ImageDraw.Draw(sheet)
    d.rectangle((8, 240, 650, 312), fill=(194, 134, 62, 255), outline=(88, 52, 24, 255))
    px = 36
    for sp in (beds, vanity, totem):
        sheet.alpha_composite(sp, (px, 252))
        px += sp.width + 44
    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST).save(CHECK_PATH)
    print("Saved interiors art check sheet:", CHECK_PATH)


if __name__ == "__main__":
    main()
