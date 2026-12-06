#!/usr/bin/env python3
"""Validate all 17 rooms in data/interiors.json for bounds, overlaps, doorways, stairs, and render 2x preview."""

from __future__ import annotations

import json
import math
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
INT_DIR = PROJECT_ROOT / "assets/original/interior"
INTERIORS_JSON = PROJECT_ROOT / "data/interiors.json"
PREVIEW_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/all_nests_unique_preview.png"
)

WALL_RECTS = [
    (36, 48, 248, 34),
    (36, 78, 16, 94),
    (268, 78, 16, 94),
    (44, 74, 24, 18),
    (252, 74, 24, 18),
    (44, 154, 30, 18),
    (246, 154, 30, 18),
    (52, 166, 90, 22),
    (178, 166, 90, 22),
    (138, 188, 44, 16),
]


def rect_overlaps(a: tuple[float, float, float, float], b: tuple[float, float, float, float], pad: float = 0.0) -> bool:
    ax0, ay0, aw, ah = a
    bx0, by0, bw, bh = b
    return not (
        ax0 + aw + pad <= bx0
        or bx0 + bw + pad <= ax0
        or ay0 + ah + pad <= by0
        or by0 + bh + pad <= ay0
    )


def prop_rect(p: dict) -> tuple[float, float, float, float]:
    w = float(p.get("col_w", 30))
    h = float(p.get("col_h", 14))
    x = float(p["x"])
    y = float(p["y"])
    return (x - w * 0.5, y - h, w, h)


def floor_max_y(x: float, is_cellar: bool = False, room_shape: str = "round") -> float:
    if room_shape == "rect":
        return 164.0
    if room_shape == "octagon":
        return min(164.0, 164.0 - max(0.0, abs(x - 160.0) - 70.0) * 0.65)
    cx, cy, rx, ry = (160.0, 127.0, 104.0, 45.0) if is_cellar else (157.0, 116.0, 100.0, 44.0)
    dx = (x - cx) / rx
    if abs(dx) >= 1.0:
        return cy
    return cy + ry * math.sqrt(1.0 - dx * dx)


def arch_min_y(x: float) -> float:
    if x < 133.0 or x > 183.0:
        return 999.0
    dx = (x - 158.0) / 25.0
    return 144.0 + 14.0 * (dx * dx)


def prop_visual_rect(p: dict, tex: Image.Image) -> tuple[float, float, float, float]:
    sc = float(p.get("scale", 1.0))
    w = tex.width * sc
    h = tex.height * sc
    x = float(p["x"])
    y = float(p["y"])
    return (x - w * 0.5, y - h * 0.96, w, h)


def validate_all() -> tuple[dict, list[str]]:
    data = json.loads(INTERIORS_JSON.read_text(encoding="utf-8"))
    errors: list[str] = []

    for nest_id, ncfg in data.items():
        floors = ncfg.get("floors", {})
        for fkey, fcfg in floors.items():
            is_f1 = fkey == "1"
            is_cellar = fkey == "0"
            room_shape = str(fcfg.get("room_shape", ncfg.get("room_shape", "round")))
            if room_shape == "rect":
                min_floor_x, max_floor_x = (50, 270)
            elif room_shape == "octagon":
                min_floor_x, max_floor_x = (52, 268)
            else:
                min_floor_x, max_floor_x = (57, 263) if is_cellar else (58, 256)
            rug_opaque_coords: set[tuple[int, int]] = set()
            if fcfg.get("rug_sprite"):
                rsp = str(fcfg["rug_sprite"])
                rsp_path = INT_DIR / rsp
                if not rsp_path.exists():
                    errors.append(f"[{nest_id} floor {fkey}] Missing rug_sprite: {rsp}")
                else:
                    rtex = Image.open(rsp_path).convert("RGBA")
                    if fcfg.get("rug_flip_h"):
                        rtex = rtex.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                    rx0 = int(round(float(fcfg.get("rug_x", 160.0)) - rtex.width * 0.5))
                    ry0 = int(round(float(fcfg.get("rug_y", 124.0)) - rtex.height * 0.5))
                    rpx = rtex.load()
                    rug_hit = None
                    for ly in range(rtex.height):
                        for lx in range(rtex.width):
                            if rpx[lx, ly][3] <= 20:
                                continue
                            gx, gy = rx0 + lx, ry0 + ly
                            rug_opaque_coords.add((gx, gy))
                            if rug_hit is None:
                                if gx < min_floor_x or gx > max_floor_x:
                                    rug_hit = f"hits side wall at ({gx},{gy})"
                                elif gy > floor_max_y(gx, is_cellar, room_shape) - 2:
                                    rug_hit = f"hits front wall at ({gx},{gy} > {floor_max_y(gx, is_cellar, room_shape)-2:.1f})"
                                elif is_f1 and gy >= arch_min_y(gx) - 2:
                                    rug_hit = f"hits doorway arch at ({gx},{gy} >= {arch_min_y(gx)-2:.1f})"
                    if rug_hit:
                        errors.append(f"[{nest_id} floor {fkey}] Rug {rsp} {rug_hit}")
            solids: list[tuple[str, tuple[float, float, float, float]]] = []
            visuals: list[tuple[str, tuple[float, float, float, float]]] = []
            for p in fcfg.get("props", []):
                sp = p.get("sprite", "")
                sp_path = INT_DIR / sp
                if not sp_path.exists():
                    errors.append(f"[{nest_id} floor {fkey}] Missing sprite: {sp}")
                    continue
                if p.get("decor_only"):
                    continue
                tex = Image.open(sp_path).convert("RGBA")
                if p.get("flip_h"):
                    tex = tex.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                sc = float(p.get("scale", 1.0))
                if abs(sc - 1.0) > 1e-3:
                    tex = tex.resize((round(tex.width * sc), round(tex.height * sc)), Image.Resampling.NEAREST)
                visuals.append((sp, prop_visual_rect(p, tex)))

                # Pixel-exact boundary & arch & stair-rug overlap checks
                px0 = int(round(float(p["x"]) - tex.width * 0.5))
                py0 = int(round(float(p["y"]) - tex.height * 0.96))
                pix = tex.load()
                must_off_rug = sp in ("prop_stairs_down.png", "prop_stairs_up.png")
                prop_hit = None
                for ly in range(tex.height):
                    if prop_hit:
                        break
                    for lx in range(tex.width):
                        if pix[lx, ly][3] <= 20:
                            continue
                        gx, gy = px0 + lx, py0 + ly
                        if gy >= 100 and (gx < min_floor_x or gx > max_floor_x):
                            prop_hit = f"hits side wall at ({gx},{gy})"
                            break
                        if gy > floor_max_y(gx, is_cellar, room_shape) - 1:
                            prop_hit = f"hits front wall at ({gx},{gy} > {floor_max_y(gx, is_cellar, room_shape)-1:.1f})"
                            break
                        if is_f1 and gy >= arch_min_y(gx) - 1:
                            prop_hit = f"hits doorway arch at ({gx},{gy} >= {arch_min_y(gx)-1:.1f})"
                            break
                        if must_off_rug and (gx, gy) in rug_opaque_coords:
                            prop_hit = f"overlaps rug at ({gx},{gy})"
                            break
                if prop_hit:
                    errors.append(f"[{nest_id} floor {fkey}] Prop {sp} ({p['x']},{p['y']}) {prop_hit}")

                if p.get("no_collision"):
                    continue
                r = prop_rect(p)
                solids.append((sp, r))

            # Check prop-prop physics collider collisions
            for i in range(len(solids)):
                for j in range(i + 1, len(solids)):
                    sp_a, ra = solids[i]
                    sp_b, rb = solids[j]
                    if rect_overlaps(ra, rb, pad=2.0):
                        errors.append(f"[{nest_id} floor {fkey}] Prop collider overlap: {sp_a} {ra} <-> {sp_b} {rb}")

            # Check STRICT visual sprite overlap (shrink 2px each side -> pad=-2.0)
            for i in range(len(visuals)):
                for j in range(i + 1, len(visuals)):
                    sp_a, va = visuals[i]
                    sp_b, vb = visuals[j]
                    if rect_overlaps(va, vb, pad=-2.0):
                        errors.append(f"[{nest_id} floor {fkey}] VISUAL overlap: {sp_a} {va} <-> {sp_b} {vb}")

            # Check Floor 1 doorway clear
            if fkey == "1":
                door_zone = (142.0, 142.0, 36.0, 36.0)
                for sp, r in solids:
                    if rect_overlaps(r, door_zone):
                        errors.append(f"[{nest_id} floor 1] Doorway blocked by {sp} {r}")

            # Check Kindergarten NPCs clear
            if nest_id == "kindergarten" and fkey == "1":
                npc_spots = [
                    ("gnezdyuh", (142.0, 138.0)),
                    ("snezhinka_settled", (120.0, 142.0)),
                    ("snezhinka_arrival", (176.0, 152.0)),
                    ("player_spawn", (174.0, 140.0)),
                ]
                for label, (nx, ny) in npc_spots:
                    nrect = (nx - 8.0, ny - 10.0, 16.0, 12.0)
                    for sp, r in solids:
                        if rect_overlaps(r, nrect):
                            errors.append(f"[kindergarten floor 1] {label} blocked by {sp} {r}")

            # Check stair landing spots on target floors
            for p in fcfg.get("props", []):
                if p.get("action") == "change_floor":
                    tf = str(p.get("target_floor", "1"))
                    sx, sy = float(p.get("spawn_x", 160)), float(p.get("spawn_y", 152))
                    prect = (sx - 6.0, sy - 8.0, 12.0, 10.0)
                    for wr in WALL_RECTS:
                        if rect_overlaps(prect, wr):
                            errors.append(f"[{nest_id} f{fkey}->f{tf}] Stair spawn ({sx},{sy}) hits wall {wr}")
                    tf_props = floors.get(tf, {}).get("props", [])
                    for tp in tf_props:
                        if tp.get("decor_only") or tp.get("no_collision"):
                            continue
                        if rect_overlaps(prect, prop_rect(tp)):
                            errors.append(f"[{nest_id} f{fkey}->f{tf}] Stair spawn ({sx},{sy}) hits {tp.get('sprite')}")

    return data, errors


def draw_preview_rug(im: Image.Image, rcfg: dict) -> None:
    d = ImageDraw.Draw(im)
    cx, cy = int(rcfg.get("x", 160)), int(rcfg.get("y", 122))
    rx, ry = int(rcfg.get("rx", 46)), int(rcfg.get("ry", 26))
    style = rcfg.get("style", "royal_carpet")
    c1 = ImageColor_rgba(rcfg.get("primary", "#2B3E78"))
    c2 = ImageColor_rgba(rcfg.get("secondary", "#41579A"))
    cb = ImageColor_rgba(rcfg.get("border", "#E5B94C"))
    if style in ("royal_carpet", "patchwork_quilt", "gingham_mat", "post_runner"):
        d.rectangle((cx - rx, cy - ry, cx + rx, cy + ry), fill=c1, outline=cb, width=2)
        d.rectangle((cx - rx + 6, cy - ry + 5, cx + rx - 6, cy + ry - 5), fill=c2, outline=cb, width=1)
    else:
        d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=c1, outline=cb, width=2)
        d.ellipse((cx - rx + 8, cy - ry + 5, cx + rx - 8, cy + ry - 5), fill=c2)


def ImageColor_rgba(hx: str) -> tuple[int, int, int, int]:
    hx = hx.lstrip("#")
    return (int(hx[0:2], 16), int(hx[2:4], 16), int(hx[4:6], 16), 255)


def render_room(ncfg: dict, fcfg: dict) -> Image.Image:
    room_file = fcfg.get("room_sprite", "nest_interior_base.png")
    base = Image.open(INT_DIR / room_file).convert("RGBA")
    tint_hex = fcfg.get("room_tint", ncfg.get("room_tint", "#FFFFFF"))
    tr, tg, tb, _ = ImageColor_rgba(tint_hex)
    tint_im = Image.new("RGBA", base.size, (tr, tg, tb, 255))
    room = ImageChops.multiply(base, tint_im)

    if fcfg.get("rug_sprite"):
        rtex = Image.open(INT_DIR / fcfg["rug_sprite"]).convert("RGBA")
        if fcfg.get("rug_flip_h"):
            rtex = rtex.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        if fcfg.get("rug_tint"):
            cr, cg, cb, _ = ImageColor_rgba(fcfg["rug_tint"])
            rtex = ImageChops.multiply(rtex, Image.new("RGBA", rtex.size, (cr, cg, cb, 255)))
        rx_pos = int(round(float(fcfg.get("rug_x", 160.0)) - rtex.width * 0.5))
        ry_pos = int(round(float(fcfg.get("rug_y", 124.0)) - rtex.height * 0.5))
        room.alpha_composite(rtex, (rx_pos, ry_pos))
    elif "rug" in fcfg:
        draw_preview_rug(room, fcfg["rug"])

    def _sort_key(p: dict) -> float:
        if p.get("decor_only"):
            return -2000.0
        if p.get("sprite") == "prop_stairs_down.png":
            return -1000.0 + float(p["y"]) * 0.01
        return float(p["y"])

    props = sorted(fcfg.get("props", []), key=_sort_key)
    for p in props:
        tex = Image.open(INT_DIR / p["sprite"]).convert("RGBA")
        if p.get("flip_h"):
            tex = tex.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        sc = float(p.get("scale", 1.0))
        if abs(sc - 1.0) > 1e-3:
            tex = tex.resize((round(tex.width * sc), round(tex.height * sc)), Image.Resampling.NEAREST)
        if p.get("tint"):
            cr, cg, cb, _ = ImageColor_rgba(p["tint"])
            tex = ImageChops.multiply(tex, Image.new("RGBA", tex.size, (cr, cg, cb, 255)))
        px = int(round(float(p["x"]) - tex.width * 0.5))
        py = int(round(float(p["y"]) - tex.height * 0.96))
        room.alpha_composite(tex, (px, py))
    return room


def main() -> None:
    data, errors = validate_all()
    if errors:
        print("VALIDATION ERRORS:")
        for e in errors:
            print(" -", e)
        raise SystemExit(1)
    total_rooms = sum(len(v.get("floors", {})) for v in data.values())
    print(f"Validation PASSED: all {total_rooms} rooms clean, zero overlaps/blockages!")

    order = [
        "royal", "kindergarten", "stump_bakery", "herbalist", "post", "pumpkin", "burrow",
        "greenhouse", "school", "salon", "wigwam",
    ]
    rw, rh = 320, 224
    sheet = Image.new("RGBA", (rw * 3 + 16, rh * len(order) + 12), (24, 16, 12, 255))
    for row_i, nid in enumerate(order):
        ncfg = data[nid]
        for col_i, fkey in enumerate(("1", "2", "0")):
            if fkey not in ncfg["floors"]:
                continue
            rim = render_room(ncfg, ncfg["floors"][fkey])
            sheet.alpha_composite(rim, (4 + col_i * (rw + 4), 4 + row_i * rh))
    PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST).save(PREVIEW_OUT)
    print("Saved preview:", PREVIEW_OUT)


if __name__ == "__main__":
    main()
