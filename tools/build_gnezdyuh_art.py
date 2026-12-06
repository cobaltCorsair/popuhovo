#!/usr/bin/env python3
"""Build canonical Gnezdyuh animated UI portrait (70x56) and 4-frame overworld huge-tail accessory (128x32)."""

from __future__ import annotations

from collections import Counter, deque
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
SRC_IMG = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/gnezdyuh_popushok_sprite_v2_1796566234810.jpg"
)
UI_DIR = PROJECT_ROOT / "assets/original/ui"
ACC_PATH = PROJECT_ROOT / "assets/original/sprites/accessories/gnezdyuh_tail_32x32.png"
BASE_SPRITE = PROJECT_ROOT / "assets/original/sprites/popushok_base_32x32.png"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/gnezdyuh_check.png"
)

# Canonical coconut-brown Gnezdyuh palette (matches data/popushki.json)
C_OL = (59, 33, 19, 255)      # #3b2113
C_HI = (214, 160, 110, 255)   # #d6a06e
C_MID = (165, 107, 62, 255)   # #a56b3e
C_SH = (116, 69, 36, 255)     # #744524
C_BLUSH = (240, 150, 138, 255)


def _strip_white_bg(src: Image.Image) -> Image.Image:
    im = src.convert("RGBA")
    w, h = im.size
    px = im.load()
    visited = [[False] * w for _ in range(h)]
    q: deque[tuple[int, int]] = deque()

    def is_bg(r: int, g: int, b: int) -> bool:
        mn = min(r, g, b)
        mx = max(r, g, b)
        return mn >= 224 and (mx - mn) <= 32

    for x in range(w):
        for y in (0, h - 1):
            r, g, b, _ = px[x, y]
            if is_bg(r, g, b):
                visited[y][x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if visited[y][x]:
                continue
            r, g, b, _ = px[x, y]
            if is_bg(r, g, b):
                visited[y][x] = True
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        px[cx, cy] = (0, 0, 0, 0)
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                r, g, b, _ = px[nx, ny]
                if is_bg(r, g, b):
                    visited[ny][nx] = True
                    q.append((nx, ny))

    # Strip remaining 1px light neutral halo touching transparent pixels
    for _ in range(2):
        to_clear: list[tuple[int, int]] = []
        for y in range(1, h - 1):
            for x in range(1, w - 1):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                mn, mx = min(r, g, b), max(r, g, b)
                if mn >= 200 and (mx - mn) <= 34:
                    if any(px[x + dx, y + dy][3] == 0 for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1))):
                        to_clear.append((x, y))
        for x, y in to_clear:
            px[x, y] = (0, 0, 0, 0)
    return im


def _extract_native_grid(im: Image.Image) -> Image.Image:
    """Recover the crisp 96x72 pixel-art grid from the 1024x1024 sprite."""
    px = im.load()
    w, h = im.size
    pts = [(x, y) for y in range(h) for x in range(w) if px[x, y][3] > 0]
    x0 = min(p[0] for p in pts)
    y0 = min(p[1] for p in pts)
    x1 = max(p[0] for p in pts)
    y1 = max(p[1] for p in pts)

    pitch = 10.24
    gw = max(1, int(round((x1 - x0 + 1) / pitch)))
    gh = max(1, int(round((y1 - y0 + 1) / pitch)))
    out = Image.new("RGBA", (gw, gh), (0, 0, 0, 0))
    opx = out.load()

    for gy in range(gh):
        sy_start = int(round(y0 + gy * pitch + pitch * 0.25))
        sy_end = min(h, int(round(y0 + gy * pitch + pitch * 0.75)))
        for gx in range(gw):
            sx_start = int(round(x0 + gx * pitch + pitch * 0.25))
            sx_end = min(w, int(round(x0 + gx * pitch + pitch * 0.75)))
            samples: list[tuple[int, int, int]] = []
            for sy in range(max(0, sy_start), max(sy_start + 1, sy_end)):
                for sx in range(max(0, sx_start), max(sx_start + 1, sx_end)):
                    r, g, b, a = px[sx, sy]
                    if a > 0:
                        samples.append((r, g, b))
            if len(samples) >= max(1, ((sy_end - sy_start) * (sx_end - sx_start)) // 2):
                samples.sort(key=lambda c: c[0] + c[1] + c[2])
                r, g, b = samples[len(samples) // 2]
                opx[gx, gy] = (r, g, b, 255)
    return out


def _downsample_preserve_features(native: Image.Image, target_w: int, target_h: int) -> Image.Image:
    """Downsample native ~96x72 pixel art onto 68x52 preserving 1px dark outlines, eyes, and blush."""
    nw, nh = native.size
    npx = native.load()
    out = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    opx = out.load()

    def is_eye_px(c: tuple[int, int, int]) -> bool:
        r, g, b = c
        return (b > r + 14 and g > 95) or (r > 210 and g > 210 and b > 210)

    def is_outline_px(c: tuple[int, int, int]) -> bool:
        return max(c) < 78

    def is_blush_px(c: tuple[int, int, int]) -> bool:
        r, g, b = c
        return r > 205 and g > 110 and b < 145

    for ty in range(target_h):
        sy0 = (ty * nh) / target_h
        sy1 = ((ty + 1) * nh) / target_h
        for tx in range(target_w):
            sx0 = (tx * nw) / target_w
            sx1 = ((tx + 1) * nw) / target_w
            # Exact center sample + neighborhood inside cell
            cx = min(nw - 1, int((sx0 + sx1) * 0.5))
            cy = min(nh - 1, int((sy0 + sy1) * 0.5))
            center = npx[cx, cy]
            cells: list[tuple[int, int, int]] = []
            for sy in range(max(0, int(sy0)), min(nh, int(sy1) + 1)):
                for sx in range(max(0, int(sx0)), min(nw, int(sx1) + 1)):
                    r, g, b, a = npx[sx, sy]
                    if a > 0:
                        cells.append((r, g, b))
            if not cells:
                continue
            # Require majority opacity unless near center opaque
            total_area = max(1, (int(sy1) + 1 - int(sy0)) * (int(sx1) + 1 - int(sx0)))
            if center[3] == 0 and len(cells) < total_area * 0.55:
                continue

            # Preserve crisp sky-blue eyes, white glints, rosy cheeks, and dark outlines/mouth
            eye_hits = [c for c in cells if is_eye_px(c)]
            if eye_hits:
                opx[tx, ty] = (*eye_hits[0], 255)
                continue
            ol_hits = [c for c in cells if is_outline_px(c)]
            if ol_hits and (center[3] == 0 or is_outline_px(center[:3]) or len(ol_hits) >= 2):
                opx[tx, ty] = (*ol_hits[0], 255)
                continue
            blush_hits = [c for c in cells if is_blush_px(c)]
            if blush_hits and (is_blush_px(center[:3]) or len(blush_hits) >= 2):
                opx[tx, ty] = (*blush_hits[0], 255)
                continue

            if center[3] > 0:
                opx[tx, ty] = center
            else:
                cells.sort(key=lambda c: c[0] + c[1] + c[2])
                opx[tx, ty] = (*cells[len(cells) // 2], 255)
    return out


def _clean_portrait_and_canvas(small: Image.Image) -> Image.Image:
    """Place onto 70x56 canvas and close outer dark chocolate contour cleanly."""
    canvas = Image.new("RGBA", (70, 56), (0, 0, 0, 0))
    px_off_x = (70 - small.width) // 2
    px_off_y = 56 - small.height - 1
    canvas.paste(small, (px_off_x, px_off_y))
    px = canvas.load()

    # Remove any isolated 1px speckles not cardinally connected
    w, h = canvas.size
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if px[x, y][3] == 0:
                continue
            nbrs = sum(1 for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)) if px[x + dx, y + dy][3] > 0)
            if nbrs == 0:
                px[x, y] = (0, 0, 0, 0)

    # Ensure outer perimeter pixels are dark chocolate outline (zero pale fringe)
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            edge = False
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < w and 0 <= ny < h) or px[nx, ny][3] == 0:
                    edge = True
                    break
            if edge and max(r, g, b) > 92:
                px[x, y] = C_OL
    return canvas


def _make_blink_and_talk(idle: Image.Image) -> tuple[Image.Image, Image.Image]:
    """Create cozy closed-eye blink frame and open smiling talk frame for Gnezdyuh 70x56 portrait."""
    w, h = idle.size
    ipx = idle.load()

    # Locate sky-blue eye pixels in upper face region
    eye_pts = [
        (x, y)
        for y in range(14, 34)
        for x in range(30, 62)
        if ipx[x, y][3] > 0 and (
            (ipx[x, y][2] > ipx[x, y][0] + 15 and ipx[x, y][1] > 90)
            or (min(ipx[x, y][:3]) > 205)
        )
    ]
    # Split left & right eye clusters around vertical split
    if eye_pts:
        mid_x = (min(x for x, _ in eye_pts) + max(x for x, _ in eye_pts)) * 0.5
        left_eye = [p for p in eye_pts if p[0] < mid_x]
        right_eye = [p for p in eye_pts if p[0] >= mid_x]
    else:
        left_eye, right_eye = [], []

    # Sample local forehead fur color right above eyes
    fur_samples = [
        ipx[x, y]
        for y in range(16, 22)
        for x in range(38, 52)
        if ipx[x, y][3] > 0 and max(ipx[x, y][:3]) >= 100 and ipx[x, y][0] > ipx[x, y][2] + 20
    ]
    fur_col = Counter(fur_samples).most_common(1)[0][0] if fur_samples else C_MID

    blink = idle.copy()
    bpx = blink.load()
    for cluster in (left_eye, right_eye):
        if not cluster:
            continue
        ex0 = min(p[0] for p in cluster)
        ex1 = max(p[0] for p in cluster)
        ey0 = min(p[1] for p in cluster)
        ey1 = max(p[1] for p in cluster)
        # Clear eye area + 1px dark top lash band with fur color
        for y in range(max(0, ey0 - 1), min(h, ey1 + 1)):
            for x in range(max(0, ex0 - 1), min(w, ex1 + 2)):
                r, g, b, a = bpx[x, y]
                if a > 0 and ((x, y) in cluster or max(r, g, b) < 80):
                    bpx[x, y] = fur_col
        # Draw happy curved closed eyelid line (cozy downward arc)
        arc_y = ey1 - 1
        for x in range(ex0, ex1 + 1):
            is_corner = x in (ex0, ex1)
            bpx[x, arc_y - (1 if is_corner else 0)] = C_OL

    # Build talk frame: detect dark mouth cluster between left_eye and right_eye below nose
    talk = idle.copy()
    tpx = talk.load()
    if left_eye and right_eye:
        mx0 = max(p[0] for p in left_eye) - 1
        mx1 = min(p[0] for p in right_eye) + 1
        my0 = max(p[1] for p in left_eye + right_eye)
        mouth_pts = [
            (x, y)
            for y in range(my0, min(h, my0 + 8))
            for x in range(mx0, mx1 + 1)
            if tpx[x, y][3] > 0 and max(tpx[x, y][:3]) < 78
        ]
        if mouth_pts:
            cx = int(round(sum(p[0] for p in mouth_pts) / len(mouth_pts)))
            cy = int(round(sum(p[1] for p in mouth_pts) / len(mouth_pts)))
            # Cozy open mouth right below upper smile line
            tpx[cx - 1, cy + 1] = C_OL
            tpx[cx + 1, cy + 1] = C_OL
            tpx[cx, cy + 1] = (232, 128, 126, 255)
            tpx[cx, cy + 2] = C_OL

    return blink, talk


def _build_gnezdyuh_tail_accessory() -> Image.Image:
    """Build 128x32 (4 frames synced to popushok_base_32x32) oversized plush coconut-brown tail curling behind the wing."""
    base = Image.open(BASE_SPRITE).convert("RGBA")
    bpx = base.load()
    sheet = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    px = sheet.load()

    # Plush oversized tail silhouette extending along the left/back side (drawn strictly behind opaque body/wing pixels)
    tail_rows: dict[int, tuple[int, int]] = {
        11: (2, 5),
        12: (1, 6),
        13: (0, 6),
        14: (0, 6),
        15: (0, 6),
        16: (1, 7),
        17: (0, 7),
        18: (0, 7),
        19: (0, 7),
        20: (1, 8),
        21: (0, 8),
        22: (1, 9),
        23: (2, 9),
        24: (3, 10),
        25: (4, 10),
    }
    dy_by_frame = [0, 1, -2, -2]

    for f in range(4):
        ox = f * 32
        dy = dy_by_frame[f]
        # 1. Fill tail interior strictly where base sprite is transparent (so left wing stays cleanly on top!)
        mask: set[tuple[int, int]] = set()
        for ty, (x_start, x_end) in tail_rows.items():
            yy = ty + dy
            if not (0 <= yy < 32):
                continue
            for tx in range(x_start, x_end + 1):
                if bpx[ox + tx, yy][3] == 0:
                    mask.add((tx, yy))
        # 2. Shade interior vs outer 1px outline cleanly around transparent edges
        for (tx, yy) in mask:
            is_outer = any((tx + dx, yy + dy2) not in mask and (not (0 <= tx + dx < 32 and 0 <= yy + dy2 < 32) or bpx[ox + tx + dx, yy + dy2][3] == 0)
                           for dx, dy2 in ((-1, 0), (1, 0), (0, -1), (0, 1)))
            if is_outer:
                px[ox + tx, yy] = C_OL
            elif yy - dy <= 15 and tx <= 3:
                px[ox + tx, yy] = C_HI
            elif yy - dy >= 22 or tx >= 6:
                px[ox + tx, yy] = C_SH
            else:
                px[ox + tx, yy] = C_MID

    return sheet


def _apply_exact_godot_palette_preview(base: Image.Image) -> Image.Image:
    """Mirror shaders/palette_swap.gdshader exactly for honest 4x verification."""
    key_map = [
        ((40, 40, 60), C_OL),
        ((250, 250, 250), C_HI),
        ((220, 220, 230), C_MID),
        ((175, 185, 210), C_SH),
        ((245, 175, 175), (228, 162, 142, 255)),
        ((255, 150, 170), C_BLUSH),
        ((25, 35, 70), (34, 59, 98, 255)),
        ((50, 130, 210), (82, 146, 212, 255)),
        ((130, 215, 255), (168, 224, 255, 255)),
        ((235, 115, 135), (216, 132, 122, 255)),
        ((125, 95, 120), (92, 52, 32, 255)),
        ((200, 240, 255), (200, 144, 96, 255)),
        ((140, 195, 240), (143, 91, 53, 255)),
        ((80, 130, 185), (75, 42, 24, 255)),
    ]
    out = base.copy()
    pbx = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = pbx[x, y]
            if a == 0:
                continue
            for (kr, kg, kb), target in key_map:
                if abs(r - kr) <= 6 and abs(g - kg) <= 6 and abs(b - kb) <= 6:
                    pbx[x, y] = (*target[:3], a)
                    break
    return out


def main() -> None:
    src = Image.open(SRC_IMG)
    stripped = _strip_white_bg(src)
    native = _extract_native_grid(stripped)
    small = _downsample_preserve_features(native, 68, 52)
    idle = _clean_portrait_and_canvas(small)
    blink, talk = _make_blink_and_talk(idle)

    UI_DIR.mkdir(parents=True, exist_ok=True)
    idle.save(UI_DIR / "portrait_gnezdyuh.png")
    blink.save(UI_DIR / "portrait_gnezdyuh_blink.png")
    talk.save(UI_DIR / "portrait_gnezdyuh_talk.png")

    tail_sheet = _build_gnezdyuh_tail_accessory()
    ACC_PATH.parent.mkdir(parents=True, exist_ok=True)
    tail_sheet.save(ACC_PATH)

    # Create 4x visual verification sheet: portrait frames over grass & parchment + composited overworld frames
    base = Image.open(BASE_SPRITE).convert("RGBA")
    preview_body = _apply_exact_godot_palette_preview(base)
    preview_body.alpha_composite(tail_sheet)

    cell_w, cell_h = 84, 72
    sheet = Image.new("RGBA", (cell_w * 3 + 16, cell_h * 3 + 16), (48, 36, 28, 255))
    d = ImageDraw.Draw(sheet)
    frames = [idle, blink, talk]
    for col_i, fr in enumerate(frames):
        for row_i, bg in enumerate(((88, 142, 62, 255), (248, 238, 212, 255))):
            x0 = 8 + col_i * cell_w
            y0 = 8 + row_i * cell_h
            d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=bg)
            sheet.alpha_composite(fr, (x0 + (cell_w - fr.width) // 2, y0 + (cell_h - fr.height) // 2))

    # Row 2: 3 composited overworld frames (0, 1, 2) at 2x on grass
    for col_i in range(3):
        x0 = 8 + col_i * cell_w
        y0 = 8 + 2 * cell_h
        d.rectangle((x0, y0, x0 + cell_w - 4, y0 + cell_h - 4), fill=(88, 142, 62, 255))
        f_crop = preview_body.crop((col_i * 32, 0, (col_i + 1) * 32, 32)).resize((64, 64), Image.Resampling.NEAREST)
        sheet.alpha_composite(f_crop, (x0 + (cell_w - 64) // 2, y0 + 2))

    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.Resampling.NEAREST).save(CHECK_OUT)
    print("Saved Gnezdyuh portrait (70x56), tail (128x32), and check sheet:", CHECK_OUT)


if __name__ == "__main__":
    main()
