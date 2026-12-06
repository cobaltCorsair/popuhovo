#!/usr/bin/env python3
"""Extract isolated AI pixel-art concepts and generate matching glade tiles & props."""

from __future__ import annotations
import math
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
OUT_DIR = PROJECT_ROOT / "assets/placeholder/glade_nest"
SCRATCH_CHECK = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/glade_scale_check.png"
)

NEST_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/cozy_nest_cottage_sprite_1796329375342.jpg"
)
KINDERGARTEN_NEST_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_gnezdyuh_kindergarten_sprite_v3_1796331038211.jpg"
)
HERBALIST_NEST_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_herbalist_healer_sprite_v2_1796331011923.jpg"
)
POST_NEST_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_post_office_sprite_1796330991801.jpg"
)
PUMPKIN_NEST_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_pumpkin_autumn_1796331002673.jpg"
)
MUSHROOM_NEST_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_mushroom_healer_v2_1796410741269.jpg"
)
TWIN_KINDERGARTEN_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_kindergarten_twin_final_1796410758265.jpg"
)
STUMP_BAKERY_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_stump_bakery_1796410721936.jpg"
)
BURROW_LOW_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nest_burrow_low_1796410721638.jpg"
)
TREE_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/giant_mossy_tree_sprite_1796329377031.jpg"
)
WILLOW_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_willow_mossy_v2_1796330679807.jpg"
)
BIRCH_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_birch_tall_1796409787309.jpg"
)
PINE_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_pine_ancient_1796409785874.jpg"
)
BLOSSOM_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_blossom_elder_1796330669077.jpg"
)
MAPLE_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_maple_amber_1796409784985.jpg"
)
LEANING_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_gnarled_leaning_1796409354972.jpg"
)
ROWAN_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_rowan_berries_1796409782137.jpg"
)
SCOTS_PINE_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/tree_scots_pine_1796409785118.jpg"
)
PROPS_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/forest_glade_props_sheet_1796329756844.jpg"
)
MEADOW_SRC = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/mossy_meadow_grass_tile_1796329967463.jpg"
)
TREES_LINEUP_CHECK = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/trees_lineup_check.png"
)
TREES_9_CHECK = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/trees_9_lineup_check.png"
)
NESTS_LINEUP_CHECK = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/nests_lineup_check.png"
)


def is_outer_bg(r: int, g: int, b: int) -> bool:
    """True for pure white background and soft pale JPG glow outside dark outlines."""
    mn = min(r, g, b)
    mx = max(r, g, b)
    avg = (r + g + b) / 3.0
    # Flood-fill stops cleanly at crisp dark outlines around roof/vines/lantern/snowflake,
    # while stripping the pale cream/cyan halo outside the lantern & snowflake outlines.
    if mn >= 216:
        return True
    if avg >= 212 and (mx - mn) <= 55:
        return True
    return False


def is_inner_hole_white(r: int, g: int, b: int, inner_min: int = 232, inner_diff: int = 18) -> bool:
    """Neutral white trapped in enclosed gaps (strictly tuned for birch bark/blossoms)."""
    mn = min(r, g, b)
    mx = max(r, g, b)
    if inner_min >= 244:
        return mn >= inner_min and (mx - mn) <= inner_diff
    avg = (r + g + b) / 3.0
    return (mn >= inner_min and (mx - mn) <= inner_diff) or (avg >= 220 and (mx - mn) <= 58)


def strip_white_bg_and_holes(
    src_img: Image.Image,
    inner_min: int = 232,
    inner_diff: int = 18,
    min_hole_area: int = 90,
) -> Image.Image:
    im = src_img.convert("RGBA")
    w, h = im.size
    px = im.load()

    bg = bytearray(w * h)
    q: deque[tuple[int, int]] = deque()

    for x in range(w):
        for y in (0, h - 1):
            r, g, b, _ = px[x, y]
            if is_outer_bg(r, g, b):
                idx = y * w + x
                if not bg[idx]:
                    bg[idx] = 1
                    q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            r, g, b, _ = px[x, y]
            if is_outer_bg(r, g, b):
                idx = y * w + x
                if not bg[idx]:
                    bg[idx] = 1
                    q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h:
                idx = ny * w + nx
                if not bg[idx]:
                    r, g, b, _ = px[nx, ny]
                    if is_outer_bg(r, g, b):
                        bg[idx] = 1
                        q.append((nx, ny))

    # Find enclosed interior white holes (gaps between branches, stair balusters, hook)
    visited = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            idx = y * w + x
            if bg[idx] or visited[idx]:
                continue
            r, g, b, _ = px[x, y]
            if not is_inner_hole_white(r, g, b, inner_min, inner_diff):
                continue
            comp = []
            cq: deque[tuple[int, int]] = deque([(x, y)])
            visited[idx] = 1
            while cq:
                cx, cy = cq.popleft()
                comp.append((cx, cy))
                for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                    if 0 <= nx < w and 0 <= ny < h:
                        nidx = ny * w + nx
                        if not bg[nidx] and not visited[nidx]:
                            nr, ng, nb, _ = px[nx, ny]
                            if is_inner_hole_white(nr, ng, nb, inner_min, inner_diff):
                                visited[nidx] = 1
                                cq.append((nx, ny))
            # Larger than tiny sparkle dots -> interior sky hole
            if len(comp) >= min_hole_area:
                for hx, hy in comp:
                    bg[hy * w + hx] = 1

    # Zero alpha on background + remove 1px bright neutral JPG ringing next to bg
    for y in range(h):
        for x in range(w):
            if bg[y * w + x]:
                px[x, y] = (0, 0, 0, 0)

    to_clear = []
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if px[x - 1, y][3] == 0 or px[x + 1, y][3] == 0 or px[x, y - 1][3] == 0 or px[x, y + 1][3] == 0:
                if min(r, g, b) >= 195 and (max(r, g, b) - min(r, g, b)) <= 26:
                    to_clear.append((x, y))
    for x, y in to_clear:
        px[x, y] = (0, 0, 0, 0)

    bbox = im.getbbox()
    return im.crop(bbox) if bbox else im


def downscale_pixel_art(rgba_im: Image.Image, target_height: int, num_colors: int = 44) -> Image.Image:
    w, h = rgba_im.size
    target_width = max(1, round(w * (target_height / h)))

    # Box-downsample color & alpha separately after premultiplying RGB by alpha
    # Wait: premultiplied box downsample prevents dark outlines from bleeding light background
    rgba = rgba_im.convert("RGBA")
    r, g, b, a = rgba.split()
    r_small = r.resize((target_width, target_height), Image.Resampling.BOX)
    g_small = g.resize((target_width, target_height), Image.Resampling.BOX)
    b_small = b.resize((target_width, target_height), Image.Resampling.BOX)
    a_small = a.resize((target_width, target_height), Image.Resampling.BOX)

    small_rgb = Image.merge("RGB", (r_small, g_small, b_small))
    # Quantize RGB subtly so gradients snap to crisp 16-bit SNES pixel clusters
    quant = small_rgb.quantize(colors=num_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")

    out = Image.new("RGBA", (target_width, target_height), (0, 0, 0, 0))
    qpx = quant.load()
    spx = small_rgb.load()
    apx = a_small.load()
    opx = out.load()

    for y in range(target_height):
        for x in range(target_width):
            alpha = apx[x, y]
            if alpha >= 132:
                qr, qg, qb = qpx[x, y]
                sr, sg, sb = spx[x, y]
                # Keep quantized crisp tone, but preserve saturated small glow accents (snowflake/lantern/flowers)
                if max(sr, sg, sb) - min(sr, sg, sb) >= 60:
                    opx[x, y] = (sr, sg, sb, 255)
                else:
                    opx[x, y] = (qr, qg, qb, 255)

    # Final 1px de-fringe on the 1:1 sprite for crisp dark outlines on any grass shade
    fringe = []
    for y in range(target_height):
        for x in range(target_width):
            r0, g0, b0, a0 = opx[x, y]
            if a0 == 0:
                continue
            border = (
                x == 0
                or y == 0
                or x == target_width - 1
                or y == target_height - 1
                or opx[x - 1, y][3] == 0
                or opx[x + 1, y][3] == 0
                or opx[x, y - 1][3] == 0
                or opx[x, y + 1][3] == 0
            )
            if border and min(r0, g0, b0) >= 205 and (max(r0, g0, b0) - min(r0, g0, b0)) <= 24:
                fringe.append((x, y))
    for fx, fy in fringe:
        opx[fx, fy] = (0, 0, 0, 0)

    bbox = out.getbbox()
    return out.crop(bbox) if bbox else out


def build_meadow_tiles() -> Image.Image:
    """Create 128x16 sheet of 8 16x16 seamless mossy-glade tiles in Image-1 palette."""
    # Palette sampled directly from cozy_nest_house_rpg_scene_1796329035265.jpg:
    base = (103, 168, 56, 255)      # #67a838 velvety moss grass
    mid = (96, 160, 51, 255)        # #60a033 subtle moss variation
    dark = (72, 130, 39, 255)       # #488227 crisp blade shadow
    lite = (130, 192, 68, 255)      # #82c044 sunlit grass blade
    sun = (168, 214, 86, 255)       # #a8d656 warm sunlit dappling
    sun_hi = (196, 228, 108, 255)   # #c4e46c dappled spot center

    sheet = Image.new("RGBA", (128, 16), base)
    px = sheet.load()

    # Soft organic noise texture across all 8 tiles (minimal contrast so tiling is invisible)
    for tx in range(8):
        ox = tx * 16
        for y in range(16):
            for x in range(16):
                h = ((x * 11 + y * 17 + tx * 29) % 23)
                if h in (3, 14):
                    px[ox + x, y] = mid
                elif h == 7:
                    px[ox + x, y] = lite

    # Tiles 0..1: ultra-clean velvety moss with gentle single blade V-tufts
    for bx, by in ((4, 5), (12, 13)):
        px[bx, by] = dark
        px[bx - 1, by - 1] = lite
        px[bx + 1, by - 1] = lite
    for bx, by in ((16 + 10, 4), (16 + 3, 12)):
        px[bx, by] = dark
        px[bx, by - 1] = lite

    # Tile 2: lush double-tuft clover moss
    for bx, by in ((32 + 5, 11), (32 + 12, 6)):
        px[bx, by] = dark
        px[bx + 1, by] = dark
        px[bx, by - 1] = lite
        px[bx + 1, by - 1] = lite

    # Tile 3: subtle pebble & moss specks
    px[48 + 7, 9] = (128, 138, 126, 255)
    px[48 + 8, 9] = (156, 166, 154, 255)
    px[48 + 7, 10] = dark

    # Tile 4: soft golden sunlit dapple cluster (large organic patch)
    for dx in range(3, 12):
        for dy in range(4, 11):
            if (dx - 7) ** 2 / 14.0 + (dy - 7) ** 2 / 8.0 <= 1.0:
                px[64 + dx, dy] = sun
    for dx, dy in ((6, 6), (7, 6), (8, 7), (7, 7)):
        px[64 + dx, dy] = sun_hi

    # Tile 5: secondary tiny sunlit dapple spots
    for cx, cy in ((80 + 4, 5), (80 + 11, 11)):
        for ox, oy in ((0, 0), (1, 0), (0, 1), (-1, 0)):
            px[cx + ox, cy + oy] = sun
        px[cx, cy] = sun_hi

    # Tile 6: lush mossy clover cluster (pure grass variation; wildflowers come from wildflowers.png)
    for bx, by in ((96 + 3, 5), (96 + 11, 10), (96 + 6, 13)):
        px[bx, by] = dark
        px[bx + 1, by - 1] = lite
        px[bx - 1, by - 1] = mid

    # Tile 7: soft warm-moss sun-dapple speck
    for dx, dy in ((112 + 7, 7), (112 + 8, 7), (112 + 7, 8), (112 + 8, 8)):
        px[dx, dy] = sun
    px[112 + 7, 7] = sun_hi
    px[112 + 13, 4] = dark
    px[112 + 13, 3] = lite

    return sheet


def _find_gutter_mid(row_or_col_counts: list[int], frac: float, search_radius_frac: float = 0.14) -> int:
    """Find the center index of the widest pure-white empty band near `frac * len`."""
    n = len(row_or_col_counts)
    center = int(n * frac)
    rad = int(n * search_radius_frac)
    lo = max(0, center - rad)
    hi = min(n - 1, center + rad)
    best_idx = center
    best_run = -1
    cur = 0
    for i in range(lo, hi + 1):
        if row_or_col_counts[i] == 0:
            cur += 1
        else:
            if cur > best_run:
                best_run = cur
                best_idx = i - cur // 2 - 1
            cur = 0
    if cur > best_run:
        best_run = cur
        best_idx = hi - cur // 2
    return best_idx


def extract_glade_props(props_path: Path) -> dict[str, Image.Image]:
    """Slice 3x2 AI prop sheet by white gutters and extract crisp 1:1 pixel sprites."""
    sheet = Image.open(props_path).convert("RGB")
    w, h = sheet.size
    px = sheet.load()

    col_nonwhite = [0] * w
    row_nonwhite = [0] * h
    for y in range(h):
        rn = 0
        for x in range(w):
            r, g, b = px[x, y]
            if min(r, g, b) < 236 or (max(r, g, b) - min(r, g, b)) > 16:
                rn += 1
                col_nonwhite[x] += 1
        row_nonwhite[y] = rn

    x1 = _find_gutter_mid(col_nonwhite, 1.0 / 3.0)
    x2 = _find_gutter_mid(col_nonwhite, 2.0 / 3.0)
    y1 = _find_gutter_mid(row_nonwhite, 0.5)

    specs = [
        ("mossy_boulder", (0, 0, x1, y1), 26, 30),
        ("mossy_rock_small", (x1, 0, x2, y1), 18, 26),
        ("fern", (x2, 0, w, y1), 24, 24),
        ("stepping_stones", (0, y1, x1, h), 44, 26),
        ("wildflowers", (x1, y1, x2, h), 16, 28),
        ("forest_shrub", (x2, y1, w, h), 36, 26),
    ]

    extracted: dict[str, Image.Image] = {}
    for name, box, target_h, ncolors in specs:
        cell = sheet.crop(box)
        cleaned = strip_white_bg_and_holes(cell)
        spr = downscale_pixel_art(cleaned, target_height=target_h, num_colors=ncolors)
        out_path = OUT_DIR / f"{name}.png"
        spr.save(out_path)
        extracted[name] = spr
        print(f"  -> {out_path} {spr.size}")
    return extracted


def build_stepping_stones() -> Image.Image:
    """Create 32x48 flat dark-outlined mossy grey river stepping stones."""
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)

    outline = (42, 54, 34, 255)
    stone_hi = (168, 176, 162, 255)
    stone_mid = (138, 146, 134, 255)
    stone_sh = (104, 114, 102, 255)
    moss = (112, 174, 58, 255)

    stones = [
        (4, 3, 18, 11),
        (14, 12, 28, 21),
        (3, 21, 17, 30),
        (13, 30, 27, 39),
        (6, 39, 21, 46),
    ]
    for x0, y0, x1, y1 in stones:
        draw.ellipse((x0, y0, x1, y1), fill=stone_mid, outline=outline)
        draw.ellipse((x0 + 2, y0 + 1, x1 - 3, y1 - 3), fill=stone_hi)
        draw.arc((x0 + 1, y0 + 2, x1 - 1, y1 - 1), start=15, end=165, fill=stone_sh)
        # Dab of moss on edge
        draw.rectangle((x0 + 2, y0 + 2, x0 + 4, y0 + 3), fill=moss)
    return im


def build_mossy_boulder() -> Image.Image:
    """Create 28x22 textured mossy river boulder matching concept boulders."""
    im = Image.new("RGBA", (28, 22), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)

    outline = (36, 44, 30, 255)
    stone_sh = (84, 96, 90, 255)
    stone_mid = (130, 140, 132, 255)
    stone_hi = (166, 174, 164, 255)
    stone_spec = (192, 200, 188, 255)
    moss_dark = (62, 118, 36, 255)
    moss_mid = (108, 174, 54, 255)
    moss_hi = (164, 214, 78, 255)

    # Soft ground contact shadow
    draw.ellipse((2, 15, 26, 21), fill=(46, 84, 30, 130))
    # Main craggy boulder silhouette
    draw.ellipse((2, 4, 25, 19), fill=stone_mid, outline=outline)
    draw.ellipse((4, 6, 22, 16), fill=stone_hi)
    draw.chord((3, 10, 24, 18), start=10, end=175, fill=stone_sh)
    # Stone cracks & specular chips
    px = im.load()
    for sx, sy in ((8, 12), (9, 13), (10, 13), (17, 11), (18, 12)):
        px[sx, sy] = stone_sh
    for sx, sy in ((6, 10), (7, 10), (14, 10)):
        px[sx, sy] = stone_spec

    # Irregular lush moss cap draping over the top of the stone
    draw.ellipse((5, 3, 21, 9), fill=moss_mid, outline=moss_dark)
    draw.ellipse((7, 4, 16, 7), fill=moss_hi)
    for mx, my in ((6, 9), (9, 10), (13, 9), (18, 9), (19, 10)):
        px[mx, my] = moss_dark
        px[mx, my - 1] = moss_mid
    # Crisp upper outline
    draw.arc((2, 4, 25, 19), start=190, end=350, fill=outline)
    # Tiny pink flower tucking by the stone base
    px[23, 16] = moss_dark
    px[23, 15] = (238, 124, 166, 255)
    px[22, 16] = (238, 124, 166, 255)
    px[24, 16] = (255, 220, 110, 255)
    return im


def build_fern() -> Image.Image:
    """Create 24x20 radiating crisp forest fern."""
    im = Image.new("RGBA", (24, 20), (0, 0, 0, 0))
    px = im.load()
    out = (34, 64, 26, 255)
    dark = (58, 114, 34, 255)
    mid = (96, 168, 48, 255)
    hi = (154, 212, 74, 255)

    fronds = [
        (-8, -5), (-5, -8), (0, -9), (5, -8), (8, -5),
        (-9, 1), (-6, 4), (6, 4), (9, 1),
    ]
    cx, cy = 12, 14
    for dx, dy in fronds:
        steps = max(abs(dx), abs(dy))
        for i in range(steps + 1):
            t = i / max(1, steps)
            fx = round(cx + dx * t)
            fy = round(cy + dy * t)
            col = dark if t < 0.35 else (mid if t < 0.75 else hi)
            for ox, oy in ((0, 0), (-1, 0), (1, 0), (0, -1)):
                nx, ny = fx + ox, fy + oy
                if 1 <= nx < 23 and 1 <= ny < 19:
                    if ox == 0 and oy == 0:
                        px[nx, ny] = col
                    elif px[nx, ny][3] == 0:
                        px[nx, ny] = out if i == steps else dark
    px[cx, cy] = out
    return im


def recolor_popushok_preview(palette_map: dict[tuple[int, int, int], tuple[int, int, int]], acc_name: str | None) -> Image.Image:
    base = Image.open(PROJECT_ROOT / "assets/original/sprites/popushok_base_32x32.png").convert("RGBA").crop((0, 0, 32, 32))
    px = base.load()
    for y in range(32):
        for x in range(32):
            r, g, b, a = px[x, y]
            if a > 0 and (r, g, b) in palette_map:
                nr, ng, nb = palette_map[(r, g, b)]
                px[x, y] = (nr, ng, nb, a)
    if acc_name:
        acc = Image.open(PROJECT_ROOT / f"assets/original/sprites/accessories/{acc_name}_32x32.png").convert("RGBA").crop((0, 0, 32, 32))
        base.alpha_composite(acc)
    return base


def build_seamless_meadow_sheet(src_path: Path, size: int = 96, num_colors: int = 12) -> Image.Image:
    """Create a guaranteed-seamless 96x96 (6x6 grid of 16x16 tiles) painterly meadow sheet."""
    im = Image.open(src_path).convert("RGB")
    w, h = im.size
    side = int(min(w, h) * 0.56)
    left = (w - side) // 2
    top = (h - side) // 2
    square = im.crop((left, top, left + side, top + side))
    base = square.resize((size, size), Image.Resampling.BOX)

    half = size // 2
    radius = 14
    bpx = base.load()
    blended = Image.new("RGB", (size, size))
    opx = blended.load()

    for y in range(size):
        sy = (y + half) % size
        dy = abs(y - half)
        wy = 0.5 * (1.0 + math.cos(math.pi * dy / radius)) if dy < radius else 0.0
        for x in range(size):
            sx = (x + half) % size
            dx = abs(x - half)
            wx = 0.5 * (1.0 + math.cos(math.pi * dx / radius)) if dx < radius else 0.0
            wt = max(wx, wy)
            sr, sg, sb = bpx[sx, sy]
            br, bg, bb = bpx[x, y]
            r = round((1.0 - wt) * sr + wt * br)
            g = round((1.0 - wt) * sg + wt * bg)
            b = round((1.0 - wt) * sb + wt * bb)
            if g > 185 and r > 155:
                r = round(r * 0.84 + 105 * 0.16)
                g = round(g * 0.88 + 168 * 0.12)
                b = round(b * 0.88 + 56 * 0.12)
            opx[x, y] = (r, g, b)

    quant = blended.quantize(colors=num_colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    return quant.convert("RGBA")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    SCRATCH_CHECK.parent.mkdir(parents=True, exist_ok=True)

    nest_path = OUT_DIR / "nest_royal_snezhik.png"
    if nest_path.exists():
        nest_1x = Image.open(nest_path).convert("RGBA")
        print(f"Keeping existing nest sprite: {nest_path} {nest_1x.size}")
    else:
        print("Extracting & pixelizing nest sprite...")
        nest_raw = strip_white_bg_and_holes(Image.open(NEST_SRC))
        nest_1x = downscale_pixel_art(nest_raw, target_height=128, num_colors=46)
        nest_1x.save(nest_path)
        print(f"  -> {nest_path} {nest_1x.size}")

    extra_nests_spec = [
        ("nest_gnezdyuh_kindergarten", KINDERGARTEN_NEST_SRC, 136, 48, 244, 10, 80, False),
        ("nest_herbalist_healer", HERBALIST_NEST_SRC, 122, 46, 244, 10, 80, False),
        ("nest_post_office", POST_NEST_SRC, 134, 46, 244, 10, 80, False),
        ("nest_pumpkin_autumn", PUMPKIN_NEST_SRC, 118, 46, 244, 10, 80, False),
        ("nest_mushroom_healer", MUSHROOM_NEST_SRC, 112, 48, 246, 8, 120, True),
        ("nest_kindergarten_twin", TWIN_KINDERGARTEN_SRC, 96, 48, 244, 10, 60, True),
        ("nest_stump_bakery", STUMP_BAKERY_SRC, 108, 48, 246, 8, 120, True),
        ("nest_burrow_low", BURROW_LOW_SRC, 82, 46, 246, 8, 120, True),
    ]
    extracted_nests: dict[str, Image.Image] = {"royal": nest_1x}
    for nname, nsrc, nh, ncol, imin, idiff, marea, rebuild in extra_nests_spec:
        nout = OUT_DIR / f"{nname}.png"
        if nout.exists() and not rebuild:
            n1x = Image.open(nout).convert("RGBA")
            print(f"Keeping existing nest sprite: {nout} {n1x.size}")
        else:
            print(f"Extracting & pixelizing {nname}...")
            src_padded = Image.new("RGBA", (0, 0))
            opened = Image.open(nsrc).convert("RGBA")
            pw, ph = opened.size
            src_padded = Image.new("RGBA", (pw + 4, ph + 4), (255, 255, 255, 255))
            src_padded.paste(opened, (2, 2))
            nraw = strip_white_bg_and_holes(
                src_padded, inner_min=imin, inner_diff=idiff, min_hole_area=marea
            )
            n1x = downscale_pixel_art(nraw, target_height=nh, num_colors=ncol)
            n1x.save(nout)
            print(f"  -> {nout} {n1x.size}")
        extracted_nests[nname] = n1x

    tree_path = OUT_DIR / "giant_tree.png"
    if tree_path.exists():
        tree_1x = Image.open(tree_path).convert("RGBA")
        print(f"Keeping existing tree sprite: {tree_path} {tree_1x.size}")
    else:
        print("Upscaling & pixelizing giant oak tree sprite (242 px)...")
        tree_raw = strip_white_bg_and_holes(Image.open(TREE_SRC))
        tree_1x = downscale_pixel_art(tree_raw, target_height=242, num_colors=42)
        tree_1x.save(tree_path)
        print(f"  -> {tree_path} {tree_1x.size}")

    extra_trees_spec = [
        ("tree_willow_mossy", WILLOW_SRC, 236, 42, 236, 14, 28, False),
        ("tree_birch_tall", BIRCH_SRC, 228, 40, 247, 6, 40, True),
        ("tree_pine_ancient", PINE_SRC, 260, 42, 236, 14, 50, True),
        ("tree_blossom_elder", BLOSSOM_SRC, 216, 46, 247, 6, 40, False),
        ("tree_maple_amber", MAPLE_SRC, 226, 44, 244, 10, 40, True),
        ("tree_gnarled_leaning", LEANING_SRC, 205, 42, 238, 14, 35, False),
        ("tree_rowan_berries", ROWAN_SRC, 210, 44, 244, 10, 35, True),
        ("tree_scots_pine", SCOTS_PINE_SRC, 252, 42, 238, 14, 35, True),
    ]
    extracted_trees: dict[str, Image.Image] = {"oak": tree_1x}
    for tname, tsrc, th, ncol, imin, idiff, marea, rebuild in extra_trees_spec:
        tout = OUT_DIR / f"{tname}.png"
        if tout.exists() and not rebuild:
            t1x = Image.open(tout).convert("RGBA")
            print(f"Keeping existing tree sprite: {tout} {t1x.size}")
        else:
            print(f"Extracting & pixelizing {tname} ({th} px)...")
            traw = strip_white_bg_and_holes(
                Image.open(tsrc), inner_min=imin, inner_diff=idiff, min_hole_area=marea
            )
            t1x = downscale_pixel_art(traw, target_height=th, num_colors=ncol)
            t1x.save(tout)
            print(f"  -> {tout} {t1x.size}")
        extracted_trees[tname] = t1x

    meadow_path = OUT_DIR / "glade_meadow_tiles.png"
    if meadow_path.exists():
        meadow = Image.open(meadow_path).convert("RGBA")
        print(f"Keeping existing meadow tileset: {meadow_path} {meadow.size}")
    else:
        print("Building seamless 96x96 painterly meadow tileset...")
        meadow = build_seamless_meadow_sheet(MEADOW_SRC, size=96, num_colors=12)
        meadow.save(meadow_path)
        print(f"  -> {meadow_path} {meadow.size}")

    prop_names = ["mossy_boulder", "mossy_rock_small", "fern", "stepping_stones", "wildflowers", "forest_shrub"]
    if all((OUT_DIR / f"{p}.png").exists() for p in prop_names):
        props = {p: Image.open(OUT_DIR / f"{p}.png").convert("RGBA") for p in prop_names}
        print("Keeping existing 6 environment prop sprites.")
    else:
        print("Extracting 6 environment props from sheet...")
        props = extract_glade_props(PROPS_SRC)
    boulder = props["mossy_boulder"]
    small_rock = props["mossy_rock_small"]
    fern = props["fern"]
    stones = props["stepping_stones"]
    wildflowers = props["wildflowers"]
    shrub = props["forest_shrub"]

    # Render 426x240 mockup (3x zoom camera framing) with calm grass, tree shade, sunlit puddles, nest & trees
    cw, ch = 426, 240
    comp = Image.new("RGBA", (cw, ch), (118, 179, 60, 255))
    for gy in range(0, ch, 64):
        for gx in range(0, cw, 64):
            comp.paste(meadow, (gx, gy))

    # Overlay gentle wide tree perimeter shade & irregular organic sunlit moss puddles
    depth_ov = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    ov_draw = ImageDraw.Draw(depth_ov)
    for tx, ty in ((52, 114), (374, 114), (126, 62), (300, 62), (24, 212), (402, 212)):
        for step_r, al in ((82, 14), (66, 18), (50, 20), (36, 18)):
            ov_draw.ellipse((tx - step_r, ty - int(step_r * 0.4), tx + step_r, ty + int(step_r * 0.4)), fill=(48, 102, 34, al))

    puddle_clusters = [
        [(138, 166, 16, 7), (150, 169, 12, 6), (130, 171, 9, 4)],
        [(282, 170, 15, 7), (294, 166, 11, 5), (274, 175, 10, 4)],
        [(158, 204, 14, 6), (168, 208, 10, 4)],
        [(272, 206, 16, 7), (284, 210, 11, 5)],
        [(214, 222, 14, 6), (224, 225, 9, 4)],
        [(116, 138, 12, 5), (126, 141, 8, 4)],
    ]
    for cluster in puddle_clusters:
        for px0, py0, rx, ry in cluster:
            ov_draw.ellipse((px0 - rx, py0 - ry, px0 + rx, py0 + ry), fill=(168, 214, 72, 115))
        px0, py0, rx, ry = cluster[0]
        ov_draw.ellipse(
            (px0 - int(rx * 0.55), py0 - int(ry * 0.55), px0 + int(rx * 0.55), py0 + int(ry * 0.55)),
            fill=(206, 232, 98, 135),
        )
    comp = Image.alpha_composite(comp, depth_ov)

    # Stepping stones under the nest door
    comp.alpha_composite(stones, (213 - stones.width // 2, 154))

    # Framing giant trees behind
    tw, th = tree_1x.size
    comp.alpha_composite(tree_1x, (-18, -32))
    comp.alpha_composite(tree_1x, (cw - tw + 18, -32))

    # Props around the clearing
    comp.alpha_composite(shrub, (6, 194))
    comp.alpha_composite(shrub, (376, 194))
    comp.alpha_composite(boulder, (48, 174))
    comp.alpha_composite(boulder, (338, 144))
    comp.alpha_composite(small_rock, (96, 202))
    comp.alpha_composite(fern, (78, 132))
    comp.alpha_composite(fern, (308, 168))
    comp.alpha_composite(wildflowers, (162, 184))
    comp.alpha_composite(wildflowers, (254, 188))

    # Centerpiece nest (2-story solid dome, uncropped top to bottom)
    nw, nh = nest_1x.size
    nx = (cw - nw) // 2
    ny = 156 - nh
    comp.alpha_composite(nest_1x, (nx, ny))

    # Actual 32x32 Popushki standing outside the nest door!
    royal_pal = {
        (255, 255, 255): (42, 43, 51),
        (216, 224, 240): (28, 29, 37),
        (168, 200, 248): (92, 95, 110),
        (64, 168, 248): (245, 185, 58),
    }
    snezhik_pal = {
        (255, 255, 255): (248, 253, 255),
        (216, 224, 240): (210, 232, 250),
        (168, 200, 248): (138, 198, 248),
        (64, 168, 248): (64, 168, 248),
    }
    royal = recolor_popushok_preview(royal_pal, "crown_gold")
    snezhik = recolor_popushok_preview(snezhik_pal, "snowflake")
    comp.alpha_composite(royal, (176, 142))
    comp.alpha_composite(snezhik, (218, 142))

    preview = comp.resize((cw * 2, ch * 2), Image.Resampling.NEAREST)
    preview.save(SCRATCH_CHECK)
    print("Saved 2x preview:", SCRATCH_CHECK)

    # Render side-by-side 5-tree lineup preview with a Popushok for scale verification
    lineup_order = [
        extracted_trees["oak"],
        extracted_trees["tree_willow_mossy"],
        extracted_trees["tree_birch_tall"],
        extracted_trees["tree_pine_ancient"],
        extracted_trees["tree_blossom_elder"],
    ]
    lw = sum(t.width for t in lineup_order) + 24 * (len(lineup_order) + 1)
    lh = max(t.height for t in lineup_order) + 46
    lineup = Image.new("RGBA", (lw, lh), (103, 168, 56, 255))
    for gy in range(0, lh, meadow.height):
        for gx in range(0, lw, meadow.width):
            lineup.paste(meadow, (gx, gy))
    ground_y = lh - 18
    cx = 24
    for spr in lineup_order:
        lineup.alpha_composite(spr, (cx, ground_y - spr.height))
        cx += spr.width + 24
    lineup.alpha_composite(royal, (lw // 2 - 16, ground_y - 24))
    lineup_2x = lineup.resize((lw * 2, lh * 2), Image.Resampling.NEAREST)
    lineup_2x.save(TREES_LINEUP_CHECK)
    print("Saved 5-tree lineup check:", TREES_LINEUP_CHECK)

    # Render side-by-side 7-nest lineup showcase with our 32x32 Popushok in front for scale
    nests_order = [
        extracted_nests["royal"],
        extracted_nests["nest_kindergarten_twin"],
        extracted_nests["nest_stump_bakery"],
        extracted_nests["nest_mushroom_healer"],
        extracted_nests["nest_post_office"],
        extracted_nests["nest_pumpkin_autumn"],
        extracted_nests["nest_burrow_low"],
    ]
    nlw = sum(n.width for n in nests_order) + 22 * (len(nests_order) + 1)
    nlh = max(n.height for n in nests_order) + 46
    nlineup = Image.new("RGBA", (nlw, nlh), (103, 168, 56, 255))
    for gy in range(0, nlh, meadow.height):
        for gx in range(0, nlw, meadow.width):
            nlineup.paste(meadow, (gx, gy))
    nground_y = nlh - 16
    nx_cur = 22
    for nspr in nests_order:
        nlineup.alpha_composite(nspr, (nx_cur, nground_y - nspr.height))
        nx_cur += nspr.width + 22
    nlineup.alpha_composite(royal, (nlw // 2 - 16, nground_y - 22))
    nlineup_2x = nlineup.resize((nlw * 2, nlh * 2), Image.Resampling.NEAREST)
    nlineup_2x.save(NESTS_LINEUP_CHECK)
    print("Saved 5-nest lineup showcase:", NESTS_LINEUP_CHECK)

    # Render 9-tree showcase (Row 1: 5 original species, Row 2: 4 new species + Popushok for scale)
    row1 = [
        extracted_trees["oak"],
        extracted_trees["tree_willow_mossy"],
        extracted_trees["tree_birch_tall"],
        extracted_trees["tree_pine_ancient"],
        extracted_trees["tree_blossom_elder"],
    ]
    row2 = [
        extracted_trees["tree_maple_amber"],
        extracted_trees["tree_gnarled_leaning"],
        extracted_trees["tree_rowan_berries"],
        extracted_trees["tree_scots_pine"],
    ]
    w1 = sum(t.width for t in row1) + 22 * (len(row1) + 1)
    w2 = sum(t.width for t in row2) + 28 * (len(row2) + 1)
    t9w = max(w1, w2)
    h1 = max(t.height for t in row1) + 24
    h2 = max(t.height for t in row2) + 40
    t9h = h1 + h2 + 12
    t9 = Image.new("RGBA", (t9w, t9h), (103, 168, 56, 255))
    for gy in range(0, t9h, meadow.height):
        for gx in range(0, t9w, meadow.width):
            t9.paste(meadow, (gx, gy))
    cx = (t9w - w1) // 2 + 22
    for spr in row1:
        t9.alpha_composite(spr, (cx, h1 - spr.height))
        cx += spr.width + 22
    cx = (t9w - w2) // 2 + 28
    for spr in row2:
        t9.alpha_composite(spr, (cx, t9h - 18 - spr.height))
        cx += spr.width + 28
    t9.alpha_composite(royal, (t9w // 2 - 16, t9h - 24))
    t9.resize((t9w * 2, t9h * 2), Image.Resampling.NEAREST).save(TREES_9_CHECK)
    print("Saved 9-tree lineup check:", TREES_9_CHECK)


if __name__ == "__main__":
    main()
