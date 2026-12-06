#!/usr/bin/env python3
"""Pixelize cozy nest interior room (320x224) and 6 canonical interactive furniture props."""

from __future__ import annotations

import sys
from collections import deque
from pathlib import Path
from PIL import Image

sys.path.insert(0, "/Users/anakizilova/Downloads/Development/puff_pixel/tools")
from fix_portraits_and_buttons import _clean_box_downsample, _extract_white_clean
from pixelize_asset import strip_white_bg_and_holes

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
INT_DIR = PROJECT_ROOT / "assets/original/interior"
BRAIN_DIR = Path("/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244")
CHECK_PATH = BRAIN_DIR / "scratch/nest_interior_check.png"

ROOM_SRC = BRAIN_DIR / "popushok_nest_interior_empty_v2_1796496159442.jpg"
CELLAR_ROOM_SRC = BRAIN_DIR / "nest_cellar_base_1796497692913.jpg"
CELLAR_CHECK_PATH = BRAIN_DIR / "scratch/cellar_interior_check.png"
RICH_CHECK_PATH = BRAIN_DIR / "scratch/rich_interior_check.png"
PROPS_SRC = [
    ("prop_poduhi_bed.png", BRAIN_DIR / "popushok_pillows_bed_final_1796496174179.jpg", 40, False),
    ("prop_hearth_kettle.png", BRAIN_DIR / "warm_stone_hearth_kettle_v2_1796496150499.jpg", 46, True),
    ("prop_wicker_groom_basket.png", BRAIN_DIR / "prop_wicker_grooming_basket_1796496726125.jpg", 34, False),
    ("prop_puhflix_mirror.png", BRAIN_DIR / "magic_mirror_puhflix_v2_1796496150254.jpg", 46, False),
    ("prop_bookshelf_diary.png", BRAIN_DIR / "woodland_bookshelf_notebook_front34_1796496157136.jpg", 44, False),
    ("prop_berry_table.png", BRAIN_DIR / "berry_feast_low_table_1796496134093.jpg", 38, False),
    ("prop_stairs_up.png", BRAIN_DIR / "prop_wooden_stairs_up_v2_1796496740787.jpg", 50, True),
    ("prop_stairs_down.png", BRAIN_DIR / "prop_wooden_floor_hatch_final_1796496766214.jpg", 32, False),
    ("prop_pantry_jars_shelf.png", BRAIN_DIR / "prop_pantry_jars_shelf_1796497690233.jpg", 46, False),
    ("prop_fruit_berry_crates.png", BRAIN_DIR / "prop_fruit_berry_crates_1796497691617.jpg", 38, False),
    ("prop_cellar_barrels_sacks.png", BRAIN_DIR / "prop_cellar_barrels_sacks_1796497690943.jpg", 38, False),
    ("prop_glow_stone_lamp.png", BRAIN_DIR / "prop_glow_stone_lamp_1796498465630.jpg", 26, False),
    ("prop_treasure_chest.png", BRAIN_DIR / "prop_treasure_chest_1796498467516.jpg", 28, False),
    ("prop_music_box_bells.png", BRAIN_DIR / "prop_music_box_bells_1796498468600.jpg", 30, False),
    ("prop_paw_slippers_rack.png", BRAIN_DIR / "prop_paw_slippers_rack_1796498473754.jpg", 22, False),
    ("prop_lavender_pots.png", BRAIN_DIR / "prop_lavender_pots_1796498464855.jpg", 28, False),
    ("prop_wall_wreath.png", BRAIN_DIR / "prop_wall_wreath_1796498466043.jpg", 24, True),
    ("prop_nursery_toys.png", BRAIN_DIR / "prop_nursery_toys_1796501494357.jpg", 34, False),
    ("prop_bakery_oven.png", BRAIN_DIR / "prop_bakery_oven_1796501513297.jpg", 48, True),
    ("prop_bakery_counter.png", BRAIN_DIR / "prop_bakery_counter_1796501509414.jpg", 36, True),
    ("prop_herbalist_alchemy.png", BRAIN_DIR / "prop_herbalist_alchemy_1796501498066.jpg", 40, True),
    ("prop_post_sorting_desk.png", BRAIN_DIR / "prop_post_sorting_desk_1796501526647.jpg", 44, True),
    ("prop_pumpkin_harvest.png", BRAIN_DIR / "prop_pumpkin_harvest_1796501509249.jpg", 36, False),
    ("prop_school_chalkboard.png", BRAIN_DIR / "prop_school_chalkboard_1796501493915.jpg", 42, True),
]


def _extract_with_holes(src_path: Path, target_h: int, inner_min: int = 228, inner_diff: int = 24) -> Image.Image:
    im = Image.open(src_path).convert("RGBA")
    w, h = im.size
    padded = Image.new("RGBA", (w + 16, h + 16), (255, 255, 255, 255))
    padded.paste(im, (8, 8))
    clean = strip_white_bg_and_holes(padded, inner_min=inner_min, inner_diff=inner_diff, min_hole_area=6)
    return _clean_box_downsample(clean, target_height=target_h)


def _clean_kettle_white_pixels(im: Image.Image) -> Image.Image:
    """Remove any remaining enclosed neutral white inside kettle handle or static spout steam."""
    out = im.copy()
    px = out.load()
    w, h = out.size
    for y in range(min(h, 14)):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            is_neutral_light = (min(r, g, b) >= 170) and ((max(r, g, b) - min(r, g, b)) <= 34)
            in_handle = (11 <= x <= 23) and (2 <= y <= 9) and is_neutral_light
            in_steam = (x >= 23) and (y <= 11) and is_neutral_light
            if in_handle or in_steam:
                px[x, y] = (0, 0, 0, 0)
    return out


def _extract_dark_void_room(src: Path, target_w: int = 320, target_h: int = 224) -> Image.Image:
    im = Image.open(src).convert("RGBA")
    w, h = im.size
    px = im.load()

    def is_void(r: int, g: int, b: int) -> bool:
        return r <= 34 and g <= 26 and b <= 20

    visited = bytearray(w * h)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_void(*px[x, y][:3]):
                visited[y * w + x] = 1
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            idx = y * w + x
            if not visited[idx] and is_void(*px[x, y][:3]):
                visited[idx] = 1
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h:
                idx = ny * w + nx
                if not visited[idx] and is_void(*px[nx, ny][:3]):
                    visited[idx] = 1
                    q.append((nx, ny))

    for y in range(h):
        for x in range(w):
            if visited[y * w + x]:
                px[x, y] = (0, 0, 0, 0)

    bbox = im.getbbox()
    cropped = im.crop(bbox) if bbox else im
    room_scaled = _clean_box_downsample(cropped, target_height=212)
    out = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    ox = (target_w - room_scaled.width) // 2
    oy = (target_h - room_scaled.height) // 2
    out.alpha_composite(room_scaled, (ox, oy))
    return out


def _build_doorless_upper_room(room: Image.Image) -> Image.Image:
    """Clone curved woven straw front wall over the bottom center doorway arch."""
    out = room.copy()
    px = out.load()
    src_px = room.load()

    def bottom_opaque_y(col_x: int) -> int:
        for yy in range(room.height - 1, 140, -1):
            if src_px[col_x, yy][3] > 200:
                return yy
        return 198

    y_edge = bottom_opaque_y(131)
    center_drop = 2

    for x in range(132, 189):
        t = (x - 160.0) / 28.5
        y_fit = int(round(y_edge + center_drop * (1.0 - t * t)))
        step = (x - 132) % 20
        off = step if step <= 10 else 20 - step
        x_ref = (130 - off) if x <= 160 else (190 + off)
        y_ref_bot = bottom_opaque_y(x_ref)
        dy = y_fit - y_ref_bot

        for y in range(142, room.height):
            px[x, y] = (0, 0, 0, 0)

        # Fill behind the old arch peak cleanly with existing neighbor wood planks (vary x horizontally, no ruler stripe)
        x_floor = 114 + ((x - 132) % 14) if x <= 160 else 192 + ((x - 161) % 14)
        for yy in range(142, 160):
            r, g, b, a = src_px[x_floor, min(yy, 152)]
            if a > 0:
                px[x, yy] = (r, g, b, a)

        # Copy continuous rim + curved front wall (38px height up from bottom outline)
        for src_y in range(y_ref_bot - 39, y_ref_bot + 1):
            dst_y = src_y + dy
            if 0 <= dst_y < room.height:
                px[x, dst_y] = src_px[x_ref, src_y]

    return out


def main() -> None:
    INT_DIR.mkdir(parents=True, exist_ok=True)
    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)

    room = _extract_dark_void_room(ROOM_SRC, 320, 224)
    room.save(INT_DIR / "nest_interior_base.png")
    print("Saved nest_interior_base.png:", room.size)

    upper_room = _build_doorless_upper_room(room)
    upper_room.save(INT_DIR / "nest_upper_base.png")
    print("Saved nest_upper_base.png:", upper_room.size)

    cellar_room = _extract_dark_void_room(CELLAR_ROOM_SRC, 320, 224)
    cellar_room.save(INT_DIR / "nest_cellar_base.png")
    print("Saved nest_cellar_base.png:", cellar_room.size)

    loaded_props: dict[str, Image.Image] = {}
    for fname, src, th, punch_holes in PROPS_SRC:
        if fname == "prop_wall_wreath.png":
            pim = _extract_with_holes(src, target_h=th, inner_min=238, inner_diff=16)
        else:
            pim = _extract_with_holes(src, target_h=th) if punch_holes else _extract_white_clean(src, target_h=th)
        if fname == "prop_hearth_kettle.png":
            pim = _clean_kettle_white_pixels(pim)
        pim.save(INT_DIR / fname)
        loaded_props[fname] = pim
        print(f"  {fname}: {pim.size}")

    # Visual 2x check: Floor 1 (top), Floor 2 (middle), Floor 0 cellar (bottom)
    baby_world = PROJECT_ROOT / "assets/placeholder/popushki/player_baby.png"
    b_im = None
    if baby_world.exists():
        b_im = Image.open(baby_world).convert("RGBA")
        if b_im.width > 32:
            b_im = b_im.crop((0, 0, b_im.width // 4, b_im.height))

    rich = Image.new("RGBA", (320, 672), (20, 13, 10, 255))
    # Row 0: Floor 1 living room
    rich.alpha_composite(room, (0, 0))
    floor1_placements = [
        ("prop_wall_wreath.png", 160, 56),
        ("prop_bookshelf_diary.png", 110, 96),
        ("prop_hearth_kettle.png", 160, 92),
        ("prop_lavender_pots.png", 70, 126),
        ("prop_berry_table.png", 104, 152),
        ("prop_paw_slippers_rack.png", 192, 162),
        ("prop_stairs_up.png", 228, 108),
        ("prop_glow_stone_lamp.png", 246, 132),
        ("prop_stairs_down.png", 224, 154),
    ]
    for nm, ax, ay in floor1_placements:
        p = loaded_props[nm]
        rich.alpha_composite(p, (ax - p.width // 2, ay - p.height))
    if b_im is not None:
        rich.alpha_composite(b_im, (160 - b_im.width // 2, 132 - b_im.height))

    # Row 1: Floor 2 bedroom
    rich.alpha_composite(upper_room, (0, 224))
    floor2_placements = [
        ("prop_wall_wreath.png", 160, 224 + 56),
        ("prop_bookshelf_diary.png", 110, 224 + 96),
        ("prop_puhflix_mirror.png", 164, 224 + 104),
        ("prop_glow_stone_lamp.png", 194, 224 + 98),
        ("prop_poduhi_bed.png", 90, 224 + 128),
        ("prop_treasure_chest.png", 104, 224 + 158),
        ("prop_lavender_pots.png", 142, 224 + 162),
        ("prop_music_box_bells.png", 184, 224 + 158),
        ("prop_wicker_groom_basket.png", 226, 224 + 150),
        ("prop_stairs_down.png", 228, 224 + 112),
    ]
    for nm, ax, ay in floor2_placements:
        p = loaded_props[nm]
        rich.alpha_composite(p, (ax - p.width // 2, ay - p.height))
    if b_im is not None:
        rich.alpha_composite(b_im, (160 - b_im.width // 2, 224 + 132 - b_im.height))

    # Row 2: Floor 0 cellar
    rich.alpha_composite(cellar_room, (0, 448))
    floor0_placements = [
        ("prop_pantry_jars_shelf.png", 110, 448 + 96),
        ("prop_pantry_jars_shelf.png", 162, 448 + 92),
        ("prop_cellar_barrels_sacks.png", 216, 448 + 102),
        ("prop_glow_stone_lamp.png", 70, 448 + 124),
        ("prop_lavender_pots.png", 246, 448 + 118),
        ("prop_fruit_berry_crates.png", 98, 448 + 146),
        ("prop_fruit_berry_crates.png", 158, 448 + 152),
        ("prop_treasure_chest.png", 194, 448 + 162),
        ("prop_stairs_up.png", 226, 448 + 146),
    ]
    for nm, ax, ay in floor0_placements:
        p = loaded_props[nm]
        rich.alpha_composite(p, (ax - p.width // 2, ay - p.height))
    if b_im is not None:
        rich.alpha_composite(b_im, (160 - b_im.width // 2, 448 + 128 - b_im.height))

    rich2x = rich.resize((640, 1344), Image.Resampling.NEAREST)
    rich2x.save(RICH_CHECK_PATH)
    print("Saved 2x rich 3-floor interior check:", RICH_CHECK_PATH)


if __name__ == "__main__":
    main()
