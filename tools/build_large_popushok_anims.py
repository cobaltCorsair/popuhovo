#!/usr/bin/env python3
"""Build fixed-anchor 76x62 animation frames (idle/blink/talk/sway/fly_0..2) for all 5 large Popushok portraits."""

from __future__ import annotations

from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
UI_DIR = ROOT / "assets/original/ui"
OUT_DIR = ROOT / "assets/original/puhflix"
CHECK_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/large_popushok_anims_check.png"
)

CANVAS_W = 76
CANVAS_H = 62

# Per-species cheek torso boundaries (y -> left_torso_x, right_torso_x) and wing/tail ranges
SPECIES_CFG = {
    "snezhik": {
        "lx": 15, "rx": 56, "cheek_curve": 1,
        "lw_y": (17, 34), "rw_y": None,
        "tail": (18, 35, 54, 18, 42),
    },
    "player_baby": {
        "lx": 15, "rx": 54, "cheek_curve": 1,
        "lw_y": (17, 32), "rw_y": (17, 32),
        "tail": (16, 33, 54, 16, 42),
    },
    "player_gold": {
        "lx": 14, "rx": 51, "cheek_curve": 1,
        "lw_y": (15, 31), "rw_y": (15, 31),
        "tail": (16, 32, 54, 16, 42),
    },
    "royal_popuh": {
        "lx": 15, "rx": 55, "cheek_curve": 1,
        "lw_y": (17, 34), "rw_y": (15, 29),
        "tail": (17, 35, 54, 17, 42),
    },
    "mint_popuh": {
        "lx": 15, "rx": 54, "cheek_curve": 1,
        "lw_y": (15, 30), "rw_y": (15, 30),
        "tail": (16, 31, 52, 16, 40),
    },
}


def place_centered(im: Image.Image) -> tuple[Image.Image, int, int]:
    """Place source portrait centered onto fixed 76x62 anchor canvas (bottom-aligned +4px pad)."""
    ox = (CANVAS_W - im.width) // 2
    oy = CANVAS_H - 4 - im.height
    canvas = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    canvas.alpha_composite(im, (ox, oy))
    return canvas, ox, oy


def is_gold_sparkle(c: tuple[int, int, int, int], y: int) -> bool:
    return y < 20 and c[0] >= 200 and c[1] >= 145 and c[2] <= 120


def prune_small_components(im: Image.Image, min_pixels: int = 8) -> Image.Image:
    """Drop tiny 1-3px disconnected specks introduced by NEAREST rotation."""
    out = im.copy()
    w, h = out.size
    px = out.load()
    seen = bytearray(w * h)
    for y in range(h):
        for x in range(w):
            idx = y * w + x
            if px[x, y][3] == 0 or seen[idx]:
                continue
            comp: list[tuple[int, int]] = []
            q: deque[tuple[int, int]] = deque([(x, y)])
            seen[idx] = 1
            while q:
                cx, cy = q.popleft()
                comp.append((cx, cy))
                for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                    if 0 <= nx < w and 0 <= ny < h:
                        nidx = ny * w + nx
                        if not seen[nidx] and px[nx, ny][3] > 0:
                            seen[nidx] = 1
                            q.append((nx, ny))
            if len(comp) < min_pixels:
                for sx, sy in comp:
                    px[sx, sy] = (0, 0, 0, 0)
    return out


def split_parts(idle_im: Image.Image, sp: str, cfg: dict, ox: int, oy: int) -> dict:
    src_px = idle_im.load()
    w, h = idle_im.size

    body = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    lw_im = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    rw_im = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    tail_im = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))

    b_px = body.load()
    lw_px = lw_im.load()
    rw_px = rw_im.load()
    t_px = tail_im.load()

    lw_y = cfg["lw_y"]
    rw_y = cfg["rw_y"]
    tail = cfg["tail"]
    lx_base = cfg["lx"]
    rx_base = cfg["rx"]

    for y in range(h):
        # Smooth cheek widen near mid-face so zero cheek outline gets captured into wings
        mid_l = (lw_y[0] + lw_y[1]) * 0.5 if lw_y else 24.0
        l_cut = lx_base - (1 if lw_y and abs(y - mid_l) <= 4.0 and sp != "snezhik" else 0)
        mid_r = (rw_y[0] + rw_y[1]) * 0.5 if rw_y else 24.0
        r_cut = rx_base + (1 if rw_y and abs(y - mid_r) <= 4.0 and sp != "royal_popuh" else 0)

        for x in range(w):
            c = src_px[x, y]
            if c[3] == 0:
                continue
            dx, dy = ox + x, oy + y
            if not (0 <= dx < CANVAS_W and 0 <= dy < CANVAS_H):
                continue

            sparkle = (sp == "player_gold") and is_gold_sparkle(c, y)
            in_lw = (not sparkle) and lw_y is not None and x < l_cut and lw_y[0] <= y <= lw_y[1]
            in_rw = (not sparkle) and rw_y is not None and x > r_cut and rw_y[0] <= y <= rw_y[1]
            in_tail = tail is not None and x < tail[0] and tail[1] <= y <= tail[2]

            if in_lw:
                lw_px[dx, dy] = c
            elif in_rw:
                rw_px[dx, dy] = c
            elif in_tail:
                t_px[dx, dy] = c
            else:
                b_px[dx, dy] = c
                if (not sparkle) and lw_y is not None and (l_cut <= x <= l_cut + 2) and (lw_y[0] <= y <= lw_y[1]):
                    lw_px[dx, dy] = c
                if (not sparkle) and rw_y is not None and (r_cut - 2 <= x <= r_cut) and (rw_y[0] <= y <= rw_y[1]):
                    rw_px[dx, dy] = c
                if tail is not None and (tail[0] <= x <= tail[0] + 3) and (tail[1] <= y <= tail[2]):
                    t_px[dx, dy] = c

    # Remove tiny disconnected floating sparkles from wing layers so they stay cleanly on body
    lw_im = prune_small_components(lw_im, min_pixels=10)
    rw_im = prune_small_components(rw_im, min_pixels=10)
    lw_h = (lx_base, lw_y[0] + 4) if lw_y else None
    rw_h = (rx_base, rw_y[0] + 4) if rw_y else None
    tail_h = (tail[3], tail[4]) if tail else None
    return {"body": body, "lw": lw_im, "rw": rw_im, "tail": tail_im, "lw_h": lw_h, "rw_h": rw_h, "tail_h": tail_h}


def compose_pose(parts: dict, ox: int, oy: int, lw_deg: float, rw_deg: float, tail_deg: float) -> Image.Image:
    out = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))

    if parts["tail_h"] is not None:
        hx, hy = ox + parts["tail_h"][0], oy + parts["tail_h"][1]
        t_rot = prune_small_components(parts["tail"].rotate(tail_deg, resample=Image.Resampling.NEAREST, center=(hx, hy)))
        out.alpha_composite(t_rot, (0, 0))

    if parts["lw_h"] is not None:
        hx, hy = ox + parts["lw_h"][0], oy + parts["lw_h"][1]
        lw_rot = prune_small_components(parts["lw"].rotate(lw_deg, resample=Image.Resampling.NEAREST, center=(hx, hy)))
        out.alpha_composite(lw_rot, (0, 0))

    if parts["rw_h"] is not None:
        hx, hy = ox + parts["rw_h"][0], oy + parts["rw_h"][1]
        rw_rot = prune_small_components(parts["rw"].rotate(rw_deg, resample=Image.Resampling.NEAREST, center=(hx, hy)))
        out.alpha_composite(rw_rot, (0, 0))

    out.alpha_composite(parts["body"], (0, 0))
    return out


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    CHECK_PATH.parent.mkdir(parents=True, exist_ok=True)

    species_list = list(SPECIES_CFG.keys())
    poses_preview = ["idle", "sway", "fly_0", "fly_1", "fly_2"]
    sheet = Image.new("RGBA", (CANVAS_W * len(poses_preview), CANVAS_H * len(species_list)), (28, 30, 42, 255))
    draw = ImageDraw.Draw(sheet)

    for row_idx, sp in enumerate(species_list):
        cfg = SPECIES_CFG[sp]
        im_idle = Image.open(UI_DIR / f"portrait_{sp}.png").convert("RGBA")
        im_blink = Image.open(UI_DIR / f"portrait_{sp}_blink.png").convert("RGBA")
        im_talk = Image.open(UI_DIR / f"portrait_{sp}_talk.png").convert("RGBA")

        c_idle, ox, oy = place_centered(im_idle)
        c_blink, _, _ = place_centered(im_blink)
        c_talk, _, _ = place_centered(im_talk)

        c_idle.save(OUT_DIR / f"anim_{sp}_idle.png")
        c_blink.save(OUT_DIR / f"anim_{sp}_blink.png")
        c_talk.save(OUT_DIR / f"anim_{sp}_talk.png")

        parts = split_parts(im_idle, sp, cfg, ox, oy)

        # Clean upward -> mid-level glide -> downward wing stroke
        c_sway = compose_pose(parts, ox, oy, lw_deg=-4.0, rw_deg=4.0, tail_deg=-8.0)
        c_fly0 = compose_pose(parts, ox, oy, lw_deg=-12.0, rw_deg=12.0, tail_deg=6.0)
        c_fly1 = c_idle.copy()
        c_fly2 = compose_pose(parts, ox, oy, lw_deg=24.0, rw_deg=-24.0, tail_deg=-7.0)

        c_sway.save(OUT_DIR / f"anim_{sp}_sway.png")
        c_fly0.save(OUT_DIR / f"anim_{sp}_fly_0.png")
        c_fly1.save(OUT_DIR / f"anim_{sp}_fly_1.png")
        c_fly2.save(OUT_DIR / f"anim_{sp}_fly_2.png")

        pose_map = {
            "idle": c_idle,
            "sway": c_sway,
            "fly_0": c_fly0,
            "fly_1": c_fly1,
            "fly_2": c_fly2,
        }
        for col_idx, p_name in enumerate(poses_preview):
            x0 = col_idx * CANVAS_W
            y0 = row_idx * CANVAS_H
            sheet.alpha_composite(pose_map[p_name], (x0, y0))
            draw.rectangle([x0, y0, x0 + CANVAS_W - 1, y0 + CANVAS_H - 1], outline=(58, 62, 82, 255))

        print(f"Built 7 aligned anim frames (76x62) for {sp}")

    sheet2x = sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST)
    sheet2x.save(CHECK_PATH)
    print(f"Saved 2x anim verification sheet: {CHECK_PATH} ({sheet2x.size[0]}x{sheet2x.size[1]})")


if __name__ == "__main__":
    main()
