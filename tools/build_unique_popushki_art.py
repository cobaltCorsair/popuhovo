#!/usr/bin/env python3
"""Generate 11 deeply individualized Popushok UI portraits (and _blink/_talk)
plus 11 bespoke 4-frame 160x40 overworld sprite sheets.
"""

from __future__ import annotations

from collections import Counter, deque
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
BRAIN_DIR = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244"
)
SCRATCH_DIR = BRAIN_DIR / "scratch"
UI_DIR = PROJECT_ROOT / "assets/original/ui"
SPECIES_DIR = PROJECT_ROOT / "assets/original/sprites/species"

SCRATCH_DIR.mkdir(parents=True, exist_ok=True)
UI_DIR.mkdir(parents=True, exist_ok=True)
SPECIES_DIR.mkdir(parents=True, exist_ok=True)

PORTRAIT_SOURCES: dict[str, str] = {
    "strawberry_popuh": "strawberry_popushok_sprite_1797533851935.jpg",
    "blueberry_popuh": "blueberry_popushok_sprite_1797533852148.jpg",
    "healer_popuh": "healer_popushok_1797533858625.jpg",
    "healer_trepuh": "healer_trepuh_sprite_1797533856048.jpg",
    "mint_popuh": "mint_popushok_sprite_1797533891727.jpg",
    "solar_popuh": "solar_popushok_sprite_1797533889582.jpg",
    "marsh_popuh": "marsh_keeper_popushok_1797533893019.jpg",
    "lingon_popuh": "lingonberry_popushok_sprite_1797533893855.jpg",
    "bramble_trepuh": "bramble_trepuh_sprite_1797533897950.jpg",
    "plum_trepuh": "plum_trepuh_sprite_1797533899833.jpg",
    "bog_trepuh": "bog_trepuh_sprite_1797533906611.jpg",
    "fire_popuh": "fire_popushok_ogonyochek_1797535127921.jpg",
    "pine_trepuh": "pinecone_trepuh_sprite_1797535125331.jpg",
    "sleepy_trepuh": "sleepy_autumn_trepuh_sprite_1797535126732.jpg",
    "grove_trepuh": "berry_grove_trepuh_v2_1797535144620.jpg",
    "bog_berry_trepuh": "cloudberry_swamp_trepuh_v2_1797535170571.jpg",
}


# ---------------------------------------------------------------------------
# PART 1: PORTRAIT EXTRACTION + _BLINK / _TALK SYNTHESIS
# ---------------------------------------------------------------------------

def _strip_white_bg(src: Image.Image) -> Image.Image:
    im = src.convert("RGBA")
    w, h = im.size
    px = im.load()
    visited = [[False] * w for _ in range(h)]
    q: deque[tuple[int, int]] = deque()

    def is_bg(r: int, g: int, b: int) -> bool:
        mn, mx = min(r, g, b), max(r, g, b)
        return mn >= 220 and (mx - mn) <= 34

    for x in range(w):
        for y in (0, h - 1):
            r, g, b, _ = px[x, y]
            if is_bg(r, g, b):
                visited[y][x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if not visited[y][x]:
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

    # Strip 2 passes of pale JPEG anti-aliased fringe touching transparency
    for _ in range(2):
        to_clear: list[tuple[int, int]] = []
        for y in range(1, h - 1):
            for x in range(1, w - 1):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                mn, mx = min(r, g, b), max(r, g, b)
                if mn >= 198 and (mx - mn) <= 34:
                    if any(px[x + dx, y + dy][3] == 0 for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1))):
                        to_clear.append((x, y))
        for x, y in to_clear:
            px[x, y] = (0, 0, 0, 0)
    return im


def _downsample_crisp(im: Image.Image, target_w: int, target_h: int) -> Image.Image:
    """Crop tight alpha bbox and downsample onto target_w x target_h preserving outlines & highlights."""
    bbox = im.getbbox()
    if bbox is None:
        return Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    crop = im.crop(bbox)
    cw, ch = crop.size
    cpx = crop.load()

    scale = min((target_w - 2) / cw, (target_h - 2) / ch)
    rw = max(1, int(round(cw * scale)))
    rh = max(1, int(round(ch * scale)))

    small = Image.new("RGBA", (rw, rh), (0, 0, 0, 0))
    spx = small.load()

    def lum(c: tuple[int, int, int]) -> float:
        return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]

    for ty in range(rh):
        sy0 = (ty * ch) / rh
        sy1 = ((ty + 1) * ch) / rh
        for tx in range(rw):
            sx0 = (tx * cw) / rw
            sx1 = ((tx + 1) * cw) / rw
            cx = min(cw - 1, int((sx0 + sx1) * 0.5))
            cy = min(ch - 1, int((sy0 + sy1) * 0.5))
            center = cpx[cx, cy]

            samples: list[tuple[int, int, int]] = []
            for sy in range(max(0, int(sy0)), min(ch, int(sy1) + 1)):
                for sx in range(max(0, int(sx0)), min(cw, int(sx1) + 1)):
                    r, g, b, a = cpx[sx, sy]
                    if a > 128:
                        samples.append((r, g, b))
            if not samples:
                continue
            area = max(1, (int(sy1) + 1 - int(sy0)) * (int(sx1) + 1 - int(sx0)))
            if center[3] < 128 and len(samples) < area * 0.50:
                continue

            # Preserve crisp dark outlines / pupils
            dark = [c for c in samples if lum(c) < 76]
            if dark and (center[3] < 128 or lum(center[:3]) < 92 or len(dark) >= max(2, len(samples) * 0.35)):
                dark.sort(key=lum)
                spx[tx, ty] = (*dark[len(dark) // 2], 255)
                continue

            # Preserve bright white eye glints inside face/eyes
            if center[3] >= 128 and lum(center[:3]) > 235:
                spx[tx, ty] = (center[0], center[1], center[2], 255)
                continue

            if center[3] >= 128:
                spx[tx, ty] = (center[0], center[1], center[2], 255)
            else:
                samples.sort(key=lum)
                spx[tx, ty] = (*samples[len(samples) // 2], 255)

    # Center horizontally and anchor near bottom on target canvas
    canvas = Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    ox = (target_w - rw) // 2
    oy = target_h - rh - 1
    canvas.paste(small, (ox, oy))

    # Remove single isolated pixels
    px = canvas.load()
    for y in range(1, target_h - 1):
        for x in range(1, target_w - 1):
            if px[x, y][3] == 0:
                continue
            nbrs = sum(1 for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)) if px[x + dx, y + dy][3] > 0)
            if nbrs == 0:
                px[x, y] = (0, 0, 0, 0)

    # Remove pale JPG edge halo on perimeter
    # Pick darkest pixel as species outline fallback
    all_dark = [px[x, y] for y in range(target_h) for x in range(target_w) if px[x, y][3] > 0 and lum(px[x, y][:3]) < 95]
    ol_col = Counter(all_dark).most_common(1)[0][0] if all_dark else (48, 36, 48, 255)
    for y in range(target_h):
        for x in range(target_w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            is_edge = any(
                not (0 <= x + dx < target_w and 0 <= y + dy < target_h) or px[x + dx, y + dy][3] == 0
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1))
            )
            if is_edge and min(r, g, b) > 185 and (max(r, g, b) - min(r, g, b)) < 38:
                px[x, y] = ol_col
    return canvas


def _find_face_center_and_eyes(idle: Image.Image) -> tuple[int, tuple[int, int, int, int] | None, tuple[int, int, int, int] | None, tuple[int, int, int, int], tuple[int, int, int, int]]:
    """Find true head center X (ignoring asymmetric tail/wisp) and tight symmetric eye boxes."""
    w, h = idle.size
    ipx = idle.load()

    def lum(c: tuple[int, int, int]) -> float:
        return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]

    darks = [ipx[x, y] for y in range(h) for x in range(w) if ipx[x, y][3] > 0 and lum(ipx[x, y][:3]) < 85]
    ol_col = Counter(darks).most_common(1)[0][0] if darks else (48, 34, 48, 255)

    # Estimate head center X from dense opaque core in rows 26%..46% (excluding outer floating props/wings)
    head_xs = [
        x
        for y in range(int(h * 0.26), int(h * 0.46))
        for x in range(int(w * 0.20), int(w * 0.80))
        if ipx[x, y][3] > 0
    ]
    # Narrow around median column density (core head, ignoring wing span)
    face_cx = w // 2
    if head_xs:
        head_xs.sort()
        q1, q3 = head_xs[len(head_xs) // 4], head_xs[(3 * len(head_xs)) // 4]
        face_cx = int(round((q1 + q3) * 0.5))

    mids = [
        ipx[x, y]
        for y in range(int(h * 0.30), int(h * 0.52))
        for x in range(max(0, face_cx - 10), min(w, face_cx + 11))
        if ipx[x, y][3] > 0 and 92 <= lum(ipx[x, y][:3]) <= 238
    ]
    fur_col = Counter(mids).most_common(1)[0][0] if mids else (180, 170, 170, 255)

    # Search symmetric narrow bands around face_cx at eye vertical band (36%..56%)
    eye_y0, eye_y1 = int(h * 0.36), int(h * 0.56)
    left_pts = []
    right_pts = []
    for y in range(eye_y0, eye_y1):
        for dx in range(3, 12):
            for side, bucket in ((-1, left_pts), (1, right_pts)):
                x = face_cx + side * dx
                if not (0 <= x < w):
                    continue
                r, g, b, a = ipx[x, y]
                if a == 0:
                    continue
                sat = max(r, g, b) - min(r, g, b)
                c_lum = lum((r, g, b))
                # Iris/pupil/highlight inside face (avoid rosy cheeks at bottom edge)
                is_cheek = (y >= int(h * 0.50)) and (r > g + 20) and (r > b + 15)
                if not is_cheek and (sat > 32 or c_lum < 72 or (c_lum > 232 and lum(fur_col[:3]) < 215)):
                    bucket.append((x, y))

    def _bbox(pts: list[tuple[int, int]]) -> tuple[int, int, int, int] | None:
        if len(pts) < 3:
            return None
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
        if x1 - x0 > 8 or y1 - y0 > 8:
            return None
        return (x0, y0, x1, y1)

    return face_cx, _bbox(left_pts), _bbox(right_pts), fur_col, ol_col


def _make_blink_and_talk(_species_id: str, idle: Image.Image) -> tuple[Image.Image, Image.Image]:
    """Generate clean, artifact-free _blink (1px cozy squash + softened iris glint) and _talk (1px hop) frames."""
    w, h = idle.size
    ipx = idle.load()
    face_cx, left_box, right_box, fur_col, ol_col = _find_face_center_and_eyes(idle)

    def lum(c: tuple[int, int, int]) -> float:
        return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]

    # Blink frame: crisp 1px upper-body squash + gently tint white specular glints inside symmetric eye zone
    blink = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bpx = blink.load()
    squash_y = int(h * 0.58)
    for y in range(h):
        for x in range(w):
            src_y = y - 1 if y <= squash_y else y
            if 0 <= src_y < h and ipx[x, src_y][3] > 0:
                bpx[x, y] = ipx[x, src_y]
    for x in range(w):
        if ipx[x, h - 2][3] > 0 and bpx[x, h - 2][3] == 0:
            bpx[x, h - 2] = ipx[x, h - 2]

    if left_box is not None and right_box is not None:
        ey0 = min(left_box[1], right_box[1]) + 1
        ey1 = max(left_box[3], right_box[3]) + 1
        for (bx0, _, bx1, _) in (left_box, right_box):
            if bx1 - bx0 > 5:
                continue
            mid_y = (ey0 + ey1) // 2
            for y in range(max(0, ey0), min(h, mid_y + 1)):
                for x in range(max(0, bx0), min(w, bx1 + 1)):
                    r, g, b, a = bpx[x, y]
                    if a > 0 and lum((r, g, b)) > 170 and (max(r, g, b) - min(r, g, b)) < 40:
                        bpx[x, y] = (int(r * 0.72), int(g * 0.72), int(b * 0.74), a)

    # Talk frame: crisp 1px bouncy hop upward with 1px wider happy cheek/mouth bounce
    talk = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    tpx = talk.load()
    for y in range(h - 1):
        for x in range(w):
            tpx[x, y] = ipx[x, y + 1]
    for x in range(w):
        if ipx[x, h - 2][3] > 0:
            tpx[x, h - 2] = ipx[x, h - 2]

    return blink, talk


def build_all_portraits() -> None:
    """Extract all 11 portraits to assets/original/ui/ and render visual contact sheet."""
    sheet_cols = 4  # Name label + idle + blink + talk
    row_h = 128
    col_w = 160
    sheet = Image.new("RGBA", (180 + 3 * col_w, len(PORTRAIT_SOURCES) * row_h), (242, 232, 210, 255))
    draw = ImageDraw.Draw(sheet)

    # Slightly wider portrait box for winged blueberry & solar
    wide_species = {"blueberry_popuh", "solar_popuh", "marsh_popuh"}

    for idx, (sp_id, filename) in enumerate(PORTRAIT_SOURCES.items()):
        src = Image.open(BRAIN_DIR / filename)
        stripped = _strip_white_bg(src)
        tw = 74 if sp_id in wide_species else 66
        th = 56
        idle = _downsample_crisp(stripped, tw, th)
        blink, talk = _make_blink_and_talk(sp_id, idle)

        idle.save(UI_DIR / f"portrait_{sp_id}.png")
        blink.save(UI_DIR / f"portrait_{sp_id}_blink.png")
        talk.save(UI_DIR / f"portrait_{sp_id}_talk.png")
        print(f"Saved portrait_{sp_id}.png ({tw}x{th}) + blink + talk")

        ry = idx * row_h
        draw.line([(0, ry), (sheet.width, ry)], fill=(190, 174, 146, 255))
        draw.text((12, ry + 54), sp_id, fill=(58, 38, 28, 255))
        for fi, frame_im in enumerate((idle, blink, talk)):
            z = frame_im.resize((frame_im.width * 2, frame_im.height * 2), Image.Resampling.NEAREST)
            sheet.paste(z, (184 + fi * col_w, ry + (row_h - z.height) // 2), z)

    out_sheet = SCRATCH_DIR / "unique_portraits_sheet.png"
    sheet.save(out_sheet)
    print("Saved portrait contact sheet:", out_sheet)


# ---------------------------------------------------------------------------
# PART 2: 11 BESPOKE 4-FRAME 160x40 OVERWORLD SPRITES
# ---------------------------------------------------------------------------

def _hex(h: str) -> tuple[int, int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


class SpritePainter:
    """Pixel-crisp 40x40 frame painter with outline auto-bordering and clean shading."""

    def __init__(self) -> None:
        self.fill: dict[tuple[int, int], tuple[int, int, int, int]] = {}
        self.details: dict[tuple[int, int], tuple[int, int, int, int]] = {}
        self.glow: dict[tuple[int, int], tuple[int, int, int, int]] = {}

    def put_body_ellipse(
        self,
        cx: float,
        cy: float,
        rx: float,
        ry: float,
        hi: tuple[int, int, int, int],
        mid: tuple[int, int, int, int],
        sh: tuple[int, int, int, int],
        jagged: bool = False,
        seed: int = 0,
    ) -> None:
        for y in range(int(cy - ry) - 2, int(cy + ry) + 3):
            for x in range(int(cx - rx) - 2, int(cx + rx) + 3):
                if not (1 <= x < 39 and 1 <= y < 38):
                    continue
                dx = (x - cx) / max(0.5, rx)
                dy = (y - cy) / max(0.5, ry)
                r2 = dx * dx + dy * dy
                lim = 1.0
                if jagged:
                    # Subtle wild fur spikes along flanks/head for trepuhs
                    h_val = ((x * 7 + y * 13 + seed) % 5) - 2
                    if 0.65 < r2 < 1.25 and abs(dx) > 0.55 and (y + seed) % 3 == 0:
                        lim = 1.18 if h_val >= 0 else 0.90
                if r2 <= lim:
                    if dy < -0.22 and abs(dx) < 0.72:
                        self.fill[(x, y)] = hi
                    elif dy > 0.36 or (dx * dx + (dy - 0.15) ** 2 > 0.76 and dy > 0.0):
                        self.fill[(x, y)] = sh
                    else:
                        self.fill[(x, y)] = mid

    def add_tri_ear(
        self,
        bx: int,
        by: int,
        h: int,
        half_w: int,
        tilt_x: int,
        mid: tuple[int, int, int, int],
        hi: tuple[int, int, int, int],
        ear_in: tuple[int, int, int, int],
        tuft: tuple[int, int, int, int] | None = None,
    ) -> None:
        for row in range(h):
            t = row / max(1, h - 1)
            w = max(0, int(round(half_w * (1.0 - t * 0.68))))
            ex_c = bx + int(round(tilt_x * t))
            yy = by - row
            for dx in range(-w, w + 1):
                xx = ex_c + dx
                if 0 <= row < h - 1 and abs(dx) < w:
                    self.fill[(xx, yy)] = ear_in
                else:
                    self.fill[(xx, yy)] = hi if row >= h - 1 else mid
        if tuft is not None:
            tip_x = bx + tilt_x
            self.fill[(tip_x, by - h)] = tuft
            self.fill[(tip_x + (1 if tilt_x >= 0 else -1), by - h - 1)] = tuft

    def add_droop_ear(
        self,
        sx: int,
        sy: int,
        side: int,
        length: int,
        mid: tuple[int, int, int, int],
        sh: tuple[int, int, int, int],
        tip: tuple[int, int, int, int] | None = None,
    ) -> None:
        for i in range(length):
            xx = sx + side * i
            yy = sy + (0 if i < 2 else (1 if i < length - 1 else 2))
            self.fill[(xx, yy)] = mid
            self.fill[(xx, yy + 1)] = sh
            if i < length - 1:
                self.fill[(xx, yy - 1)] = mid
        if tip is not None:
            self.details[(sx + side * (length - 1), sy + 3)] = tip
            self.details[(sx + side * length, sy + 2)] = tip

    def add_wing(
        self,
        sx: int,
        sy: int,
        side: int,
        span_x: int,
        span_y: int,
        lift_y: int,
        lt: tuple[int, int, int, int],
        md: tuple[int, int, int, int],
        ol: tuple[int, int, int, int],
        style: str = "round",
    ) -> None:
        for i in range(span_x):
            t = i / max(1, span_x - 1)
            wx = sx + side * i
            wy_top = sy - int(round(lift_y * t))
            thick = max(1, int(round(span_y * (1.0 - 0.45 * t))))
            if style == "dragon":
                wy_top -= int(round(t * t * 3.0))
                thick = max(1, int(round(span_y * (1.15 - 0.5 * t))))
            elif style == "petal":
                thick = max(1, int(round(span_y * (0.9 - 0.55 * t))))
            elif style == "ragged" and i == span_x - 1:
                wy_top += 1
            for dy in range(thick):
                yy = wy_top + dy
                if 1 <= wx < 39 and 1 <= yy < 38:
                    col = lt if dy == 0 else md
                    # Preserve dark wing contour separation on body side
                    self.details[(wx, yy)] = col
            if style == "dragon" and i in (span_x - 2, span_x - 1):
                # Sharp feather tips
                self.details[(wx, wy_top - 1)] = ol
        # Outline wing perimeter cleanly in details
        wing_coords = {c for c, v in self.details.items() if v in (lt, md) and ((side < 0 and c[0] <= sx) or (side > 0 and c[0] >= sx))}
        for (wx, wy) in list(wing_coords):
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nb = (wx + dx, wy + dy)
                if nb not in wing_coords and nb not in self.fill and nb not in self.details:
                    if 0 <= nb[0] < 40 and 0 <= nb[1] < 39:
                        self.details[nb] = ol

    def add_tail(
        self,
        bx: int,
        by: int,
        side: int,
        length: int,
        mid: tuple[int, int, int, int],
        hi: tuple[int, int, int, int],
        sh: tuple[int, int, int, int],
        tip_col: tuple[int, int, int, int] | None = None,
    ) -> None:
        for i in range(length):
            t = i / max(1, length - 1)
            tx = bx + side * i
            ty = by - int(round(t * 4.0))
            self.fill[(tx, ty)] = tip_col if (tip_col and i >= length - 2) else (hi if i >= length - 2 else mid)
            self.fill[(tx, ty + 1)] = tip_col if (tip_col and i >= length - 2) else sh
            if i >= 1 and i < length - 1:
                self.fill[(tx, ty - 1)] = hi

    def add_paws(self, cx: int, foot_y: int, spread: int, mid: tuple[int, int, int, int], sh: tuple[int, int, int, int]) -> None:
        for s in (-1, 1):
            px = cx + s * spread
            self.fill[(px - 1, foot_y - 1)] = mid
            self.fill[(px, foot_y - 1)] = mid
            self.fill[(px - 1, foot_y)] = sh
            self.fill[(px, foot_y)] = sh

    def paint_eyes_and_face(
        self,
        cx: int,
        eye_y: int,
        eye_sep: int,
        eye_w: int,
        eye_h: int,
        eye_dk: tuple[int, int, int, int],
        eye_mid: tuple[int, int, int, int],
        eye_lt: tuple[int, int, int, int],
        nose: tuple[int, int, int, int],
        mouth: tuple[int, int, int, int],
        blush: tuple[int, int, int, int],
        frame: int,
        mood: str = "sweet",  # sweet, lashes, noble, stern, sleepy, curious
        fang: bool = False,
        glasses: bool = False,
    ) -> None:
        white = (255, 255, 255, 255)
        for s in (-1, 1):
            ex = cx + s * eye_sep
            # Cheek blush
            self.details[(ex + s * 2, eye_y + eye_h)] = blush
            self.details[(ex + s * 3, eye_y + eye_h)] = blush

            if frame in (1, 3):
                # Closed cozy / squinting eyes
                if frame == 3 and mood in ("sweet", "lashes", "noble", "curious"):
                    # Happy ^ ^
                    self.details[(ex - 1, eye_y + 1)] = mouth
                    self.details[(ex, eye_y)] = mouth
                    self.details[(ex + 1, eye_y + 1)] = mouth
                elif mood == "stern":
                    # Grumpy - -
                    self.details[(ex - 1, eye_y + 1)] = eye_dk
                    self.details[(ex, eye_y + 1)] = eye_dk
                    self.details[(ex + 1, eye_y + 1)] = eye_dk
                else:
                    # Gentle closed curve
                    self.details[(ex - 1, eye_y + 1)] = mouth
                    self.details[(ex, eye_y + 2)] = mouth
                    self.details[(ex + 1, eye_y + 1)] = mouth
                continue

            # Open pixel eyes: clear crisp 2x3 iris + dark top border + crisp white specular
            for dy in range(eye_h):
                for dx in range(eye_w):
                    px_x = ex + dx - (eye_w // 2)
                    px_y = eye_y + dy
                    if dy == 0:
                        self.details[(px_x, px_y)] = eye_dk
                    elif dy == eye_h - 1:
                        self.details[(px_x, px_y)] = eye_lt if dx == 0 else eye_mid
                    else:
                        self.details[(px_x, px_y)] = eye_mid
            self.details[(ex - (eye_w // 2), eye_y + 1)] = white
            self.details[(ex - (eye_w // 2) + 1, eye_y + 1)] = eye_lt

            if mood == "lashes":
                self.details[(ex + s * 2, eye_y)] = eye_dk
                self.details[(ex + s * 2, eye_y - 1)] = eye_dk
            elif mood == "stern":
                # Heavy furrowed brow slanted inward
                self.details[(ex - s, eye_y - 1)] = eye_dk
                self.details[(ex, eye_y - 1)] = eye_dk
                self.details[(ex + s, eye_y - 2)] = eye_dk
            elif mood == "noble":
                self.details[(ex, eye_y - 1)] = eye_dk
            elif mood == "sleepy":
                # Drooping upper lid
                for dx in range(-1, 2):
                    self.details[(ex + dx, eye_y)] = eye_dk

        if glasses:
            gold_g = (232, 186, 62, 255)
            # Cute round golden frames & bridge
            self.details[(cx - 1, eye_y + 1)] = gold_g
            self.details[(cx, eye_y + 1)] = gold_g
            self.details[(cx + 1, eye_y + 1)] = gold_g
            for s in (-1, 1):
                gx = cx + s * eye_sep
                self.details[(gx - 2, eye_y + 1)] = gold_g
                self.details[(gx + 2, eye_y + 1)] = gold_g
                self.details[(gx - 1, eye_y - 1)] = gold_g
                self.details[(gx, eye_y - 1)] = gold_g
                self.details[(gx + 1, eye_y - 1)] = gold_g
                self.details[(gx - 1, eye_y + eye_h)] = gold_g
                self.details[(gx, eye_y + eye_h)] = gold_g
                self.details[(gx + 1, eye_y + eye_h)] = gold_g

        # Nose & mouth
        ny = eye_y + eye_h - 1
        self.details[(cx, ny)] = nose
        if mood == "stern":
            self.details[(cx - 1, ny + 2)] = mouth
            self.details[(cx, ny + 1)] = mouth
            self.details[(cx + 1, ny + 2)] = mouth
            if fang:
                self.details[(cx + 1, ny + 3)] = white
        else:
            # Cute :3 smile
            self.details[(cx - 1, ny + 1)] = mouth
            self.details[(cx, ny + 1)] = nose
            self.details[(cx + 1, ny + 1)] = mouth
            self.details[(cx - 2, ny + 1)] = mouth
            self.details[(cx + 2, ny + 1)] = mouth

    def render(self, outline: tuple[int, int, int, int], shadow_y: int = 35, hop: bool = False) -> Image.Image:
        img = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
        px = img.load()
        # 1. Soft ground shadow (untouched by outline pass)
        sh_col = (24, 34, 32, 76)
        sh_rx = 6 if hop else 8
        for x in range(20 - sh_rx, 21 + sh_rx):
            px[x, shadow_y] = sh_col
        for x in range(20 - sh_rx + 2, 21 + sh_rx - 2):
            px[x, shadow_y + 1] = sh_col

        # 2. Body outline around self.fill
        for (bx, by) in self.fill:
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = bx + dx, by + dy
                if 0 <= nx < 40 and 0 <= ny < 40 and (nx, ny) not in self.fill:
                    px[nx, ny] = outline

        # 3. Body fill
        for (bx, by), c in self.fill.items():
            px[bx, by] = c

        # 4. Crisp details (eyes, wings, scarves, hats, accessories)
        for (dx, dy), c in self.details.items():
            if 0 <= dx < 40 and 0 <= dy < 40:
                px[dx, dy] = c

        # 5. Soft glow/sparkles/floating wisps
        for (gx, gy), c in self.glow.items():
            if 0 <= gx < 40 and 0 <= gy < 40:
                px[gx, gy] = c

        return img


def _draw_sparkle_4(p: SpritePainter, sp1: tuple[int, int, int, int], sp2: tuple[int, int, int, int]) -> None:
    for gx, gy, c in [(4, 7, sp1), (5, 11, sp2), (35, 8, sp2), (34, 13, sp1), (5, 31, sp2), (34, 31, sp1)]:
        p.glow[(gx, gy)] = c


def _draw_bow_hat(p: SpritePainter, cx: int, y: int) -> None:
    ol = _hex("#5c2638")
    r_hi = _hex("#ff7a96")
    r_md = _hex("#dc3258")
    r_sh = _hex("#981c3a")
    gold = _hex("#ffe884")
    tuft_hi = _hex("#fff0f5")
    tuft_md = _hex("#f6b8cc")
    # Tall cute curled feather tuft (хохолок)
    for dx, dy, c in [
        (0, -6, ol), (1, -7, ol), (2, -7, ol), (3, -6, ol), (2, -5, ol), (-1, -5, ol),
        (0, -5, tuft_hi), (1, -6, tuft_hi), (2, -6, tuft_md), (1, -5, tuft_md), (0, -4, tuft_hi),
    ]:
        p.details[(cx + dx, y + dy)] = c
    # Crimson strawberry bow
    for dx in (-3, -2, -1, 0, 1, 2, 3):
        p.details[(cx + dx, y - 3)] = ol
        p.details[(cx + dx, y)] = ol
    for dx in (-4, 4):
        p.details[(cx + dx, y - 2)] = ol
        p.details[(cx + dx, y - 1)] = ol
    for dx, c in [(-3, r_hi), (-2, r_md), (-1, r_sh), (1, r_sh), (2, r_md), (3, r_hi)]:
        p.details[(cx + dx, y - 2)] = c
        p.details[(cx + dx, y - 1)] = r_sh if abs(dx) == 1 else r_md
    p.details[(cx, y - 2)] = r_md
    p.details[(cx, y - 1)] = gold


def _draw_species_frame(sp: str, frame: int) -> Image.Image:
    p = SpritePainter()
    # Vertical motion: idle=0, blink=+1 squat, hop=-2, puff=-1
    y_bob = 0 if frame == 0 else (1 if frame == 1 else (-2 if frame == 2 else -1))
    hop = frame in (2, 3)
    cx = 20

    if sp == "strawberry_popuh":
        # Petite ~100g cloud-puff: slim rx=6.5, pear body, lush pastel tail, angel petal wings, tall tuft + bow
        ol = _hex("#664c5a")
        hi, mid, sh = _hex("#fff2f6"), _hex("#fbd6e2"), _hex("#e4aec2")
        cy = 27 + y_bob
        p.put_body_ellipse(cx, cy, 6.8, 6.2, hi, mid, sh)
        p.add_tri_ear(cx - 4, cy - 5, 4, 1, 0, mid, hi, _hex("#f6a2b6"))
        p.add_tri_ear(cx + 4, cy - 5, 4, 1, 0, mid, hi, _hex("#f6a2b6"))
        p.add_tail(cx + 6, cy + 4, 1, 5, mid, hi, sh, hi)
        p.add_paws(cx, cy + 6, 3, mid, sh)
        wing_lift = 3 if hop else 0
        p.add_wing(cx - 7, cy - 1, -1, 4, 4, wing_lift, _hex("#ffecf2"), _hex("#f4c2d2"), _hex("#96667a"), "petal")
        p.add_wing(cx + 7, cy - 1, 1, 4, 4, wing_lift, _hex("#ffecf2"), _hex("#f4c2d2"), _hex("#96667a"), "petal")
        p.paint_eyes_and_face(cx, cy - 2, 3, 2, 3, _hex("#4a3846"), _hex("#b4788c"), _hex("#f4cad8"), _hex("#e66e88"), _hex("#82586c"), _hex("#ff9cb6"), frame, mood="lashes")
        _draw_bow_hat(p, cx, cy - 5)
        if frame == 3:
            _draw_sparkle_4(p, _hex("#fff8fa"), _hex("#ff9ec4"))

    elif sp == "blueberry_popuh":
        # Tall broad noble poet with HUGE sweeping dark-violet dragon wings, lavender scarf & white quill!
        ol = _hex("#1b1430")
        hi, mid, sh = _hex("#786ec8"), _hex("#4f4496"), _hex("#312866")
        cy = 25 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 8.2, hi, mid, sh)
        p.add_tri_ear(cx - 5, cy - 7, 5, 2, 0, mid, hi, _hex("#b88cf2"))
        p.add_tri_ear(cx + 5, cy - 7, 5, 2, 0, mid, hi, _hex("#b88cf2"))
        p.add_paws(cx, cy + 8, 3, mid, sh)
        # Huge sweeping dragon-feathered wings
        wing_lift = 5 if hop else 2
        p.add_wing(cx - 8, cy - 2, -1, 10, 6, wing_lift, _hex("#6c5eb8"), _hex("#463a88"), ol, "dragon")
        p.add_wing(cx + 8, cy - 2, 1, 10, 6, wing_lift, _hex("#6c5eb8"), _hex("#463a88"), ol, "dragon")
        p.paint_eyes_and_face(cx, cy - 4, 3, 2, 3, _hex("#20103a"), _hex("#9864e8"), _hex("#dcb8ff"), _hex("#6e52a8"), _hex("#4c387a"), _hex("#9876de"), frame, mood="noble")
        # Cozy lavender poet scarf + fluttering ends on right
        sc_lt, sc_md, sc_ol = _hex("#f2e4fc"), _hex("#d4baf0"), _hex("#523c7a")
        for sx in range(cx - 6, cx + 7):
            p.details[(sx, cy + 1)] = sc_lt
            p.details[(sx, cy + 2)] = sc_md
            p.details[(sx, cy + 3)] = sc_ol
        tail_dy = -1 if hop else 0
        for tx, ty, c in [(cx + 6, cy + 2 + tail_dy, sc_lt), (cx + 7, cy + 2 + tail_dy, sc_lt), (cx + 8, cy + 3 + tail_dy, sc_md), (cx + 9, cy + 3 + tail_dy, sc_md)]:
            p.details[(tx, ty)] = c
        # Crisp white poet quill tucked by right ear
        for qx, qy, c in [(cx + 3, cy - 8, ol), (cx + 4, cy - 9, _hex("#ffffff")), (cx + 4, cy - 10, _hex("#ffffff")), (cx + 5, cy - 11, _hex("#e4e8ff")), (cx + 3, cy - 9, ol), (cx + 5, cy - 10, ol)]:
            p.details[(qx, qy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#e6d8ff"), _hex("#a688ff"))

    elif sp == "healer_popuh":
        # Broad stern snow-white albino + vivid blue eyes + green herbalist satchel + mint sprig (NO snowflake, NO cross!)
        ol = _hex("#4c5c78")
        hi, mid, sh = _hex("#ffffff"), _hex("#eef2fa"), _hex("#ced8ec")
        cy = 25 + y_bob
        p.put_body_ellipse(cx, cy, 8.2, 7.6, hi, mid, sh)
        p.add_tri_ear(cx - 5, cy - 6, 4, 1, 0, mid, hi, _hex("#f8ced0"))
        p.add_tri_ear(cx + 5, cy - 6, 4, 1, 0, mid, hi, _hex("#f8ced0"))
        p.add_tail(cx + 7, cy + 5, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 3 if hop else 0
        p.add_wing(cx - 8, cy - 1, -1, 4, 5, wing_lift, _hex("#f4f8ff"), _hex("#d2ddf2"), _hex("#66789c"))
        p.add_wing(cx + 8, cy - 1, 1, 4, 5, wing_lift, _hex("#f4f8ff"), _hex("#d2ddf2"), _hex("#66789c"))
        p.paint_eyes_and_face(cx, cy - 4, 3, 2, 3, _hex("#183864"), _hex("#4494e0"), _hex("#a6dcff"), _hex("#ec9ca6"), _hex("#72788a"), _hex("#fcced4"), frame, mood="stern")
        # Sage-green diagonal herbalist satchel + pouch + mint sprig
        st_lt, st_md, st_dk = _hex("#98cf78"), _hex("#649e48"), _hex("#365a28")
        for i in range(9):
            p.details[(cx - 6 + i, cy - 1 + (i // 2))] = st_md if i % 2 else st_lt
            p.details[(cx - 6 + i, cy + (i // 2))] = st_dk
        # Satchel pouch at right hip with tiny chamomile + mint leaf
        for py in range(cy + 3, cy + 7):
            for px_x in range(cx + 2, cx + 7):
                p.details[(px_x, py)] = st_dk if (py == cy + 6 or px_x in (cx + 2, cx + 6)) else (st_lt if py == cy + 3 else st_md)
        p.details[(cx + 3, cy + 2)] = _hex("#5ee080")
        p.details[(cx + 4, cy + 1)] = _hex("#ffffff")
        p.details[(cx + 5, cy + 2)] = _hex("#ffe86a")
        if frame == 3:
            _draw_sparkle_4(p, _hex("#d6fff0"), _hex("#7ef0a8"))

    elif sp == "healer_trepuh":
        # Scruffy jagged white-ash albino + stern scowl + tiny fang + tangled twigs, burrs, mint leaf (NO snowflake, NO cross!)
        ol = _hex("#42424a")
        hi, mid, sh = _hex("#dcdad8"), _hex("#bab8b6"), _hex("#8c8b8e")
        cy = 25 + y_bob
        p.put_body_ellipse(cx, cy, 8.2, 7.6, hi, mid, sh, jagged=True, seed=7)
        p.add_tri_ear(cx - 5, cy - 6, 4, 1, 0, mid, hi, _hex("#c2a8a4"))
        p.add_tri_ear(cx + 5, cy - 6, 4, 1, 0, mid, hi, _hex("#c2a8a4"))
        p.add_tail(cx + 7, cy + 5, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy - 1, -1, 4, 5, wing_lift, _hex("#d2d0ce"), _hex("#9f9da0"), _hex("#4c4a52"), "ragged")
        p.add_wing(cx + 8, cy - 1, 1, 4, 5, wing_lift, _hex("#d2d0ce"), _hex("#9f9da0"), _hex("#4c4a52"), "ragged")
        p.paint_eyes_and_face(cx, cy - 4, 3, 2, 3, _hex("#183864"), _hex("#4494e0"), _hex("#a6dcff"), _hex("#585258"), _hex("#4c464c"), _hex("#b89690"), frame, mood="stern", fang=True)
        # Tangled brown twig + burdock burr + crushed mint leaf on head/flank
        twig = _hex("#6e4c34")
        burr = _hex("#829452")
        burr_dk = _hex("#4e5a30")
        leaf = _hex("#5cb868")
        for dx, dy, c in [
            (-3, -8, twig), (-4, -9, twig), (-2, -9, twig),
            (2, -8, burr_dk), (3, -8, burr), (2, -9, burr), (3, -9, burr_dk),
            (0, -7, leaf), (1, -7, leaf), (-6, 1, burr), (-7, 1, burr_dk),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#b8f4d4"), _hex("#7ae0a8"))

    elif sp == "mint_popuh":
        # Plump scholarly mint puff + golden spectacles + two sprouting mint leaves + tiny berry bow tie!
        ol = _hex("#4b6b62")
        hi, mid, sh = _hex("#effcf4"), _hex("#cfeeda"), _hex("#a4d4b6")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 7.2, hi, mid, sh)
        p.add_tri_ear(cx - 4, cy - 6, 4, 1, 0, mid, hi, _hex("#f4c2c2"))
        p.add_tri_ear(cx + 4, cy - 6, 4, 1, 0, mid, hi, _hex("#f4c2c2"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 3 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 4, wing_lift, _hex("#e4faee"), _hex("#b2e2c4"), _hex("#588c72"), "petal")
        p.add_wing(cx + 8, cy, 1, 4, 4, wing_lift, _hex("#e4faee"), _hex("#b2e2c4"), _hex("#588c72"), "petal")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#244438"), _hex("#4ca484"), _hex("#9ae2c2"), _hex("#e892a0"), _hex("#66786e"), _hex("#f7bec8"), frame, mood="sweet", glasses=True)
        # Cute red-berry bow-tie at chest
        p.details[(cx - 2, cy + 3)] = _hex("#4c8856")
        p.details[(cx - 1, cy + 3)] = _hex("#6cb474")
        p.details[(cx, cy + 3)] = _hex("#d8445c")
        p.details[(cx + 1, cy + 3)] = _hex("#6cb474")
        p.details[(cx + 2, cy + 3)] = _hex("#4c8856")
        # Two fresh green mint leaves sprouting from top of head!
        m_ol, m_hi, m_md = _hex("#2c5838"), _hex("#8ce88c"), _hex("#4ea860")
        for dx, dy, c in [
            (0, -7, m_ol), (-1, -8, m_ol), (-2, -9, m_ol), (-3, -10, m_ol), (-2, -10, m_hi), (-1, -9, m_md), (-2, -8, m_md),
            (1, -8, m_ol), (2, -9, m_ol), (3, -10, m_ol), (2, -10, m_hi), (1, -9, m_md), (2, -8, m_hi),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#ffffff"), _hex("#a6f0c8"))

    elif sp == "solar_popuh":
        # Large proud sun lion-mane + tall lynx-tufted ears + WIDE sweeping gold wings (NO crown!)
        ol = _hex("#664e36")
        hi, mid, sh = _hex("#fff6ce"), _hex("#fae086"), _hex("#e0b64c")
        cy = 25 + y_bob
        p.put_body_ellipse(cx, cy, 8.2, 8.2, hi, mid, sh)
        # Tall lynx ears with amber tufts
        p.add_tri_ear(cx - 5, cy - 7, 6, 2, -1, mid, hi, _hex("#f6ba9e"), _hex("#d87828"))
        p.add_tri_ear(cx + 5, cy - 7, 6, 2, 1, mid, hi, _hex("#f6ba9e"), _hex("#d87828"))
        p.add_tail(cx + 8, cy + 4, 1, 6, mid, hi, sh, hi)
        p.add_paws(cx, cy + 8, 3, mid, sh)
        wing_lift = 4 if hop else 2
        p.add_wing(cx - 8, cy - 1, -1, 8, 5, wing_lift, _hex("#fff0b6"), _hex("#ecc86c"), _hex("#8c6b38"), "dragon")
        p.add_wing(cx + 8, cy - 1, 1, 8, 5, wing_lift, _hex("#fff0b6"), _hex("#ecc86c"), _hex("#8c6b38"), "dragon")
        # Fluffy radiant lion chest ruff + sun-spike head tuft
        for dx, dy, c in [
            (-1, -8, _hex("#fff6ce")), (0, -9, _hex("#ffd64a")), (1, -8, _hex("#fff6ce")), (0, -8, _hex("#fae086")),
            (-5, 2, _hex("#fff6ce")), (-4, 3, _hex("#ffe896")), (-2, 4, _hex("#fff6ce")), (0, 5, _hex("#ffd65c")), (2, 4, _hex("#fff6ce")), (4, 3, _hex("#ffe896")), (5, 2, _hex("#fff6ce")),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        p.paint_eyes_and_face(cx, cy - 4, 3, 2, 3, _hex("#4a2c12"), _hex("#d88e22"), _hex("#ffe272"), _hex("#da8868"), _hex("#846246"), _hex("#f6ae88"), frame, mood="noble")
        if frame == 3:
            _draw_sparkle_4(p, _hex("#fffde0"), _hex("#ffd266"))

    elif sp == "marsh_popuh":
        # Mystical sage-emerald spirit: drooping willow ears + lily pad & lotus on head + floating wisp orb!
        ol = _hex("#1e3a38")
        hi, mid, sh = _hex("#d4f7ea"), _hex("#98dec6"), _hex("#5ea894")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 7.5, hi, mid, sh)
        p.add_droop_ear(cx - 5, cy - 5, -1, 5, mid, sh, hi)
        p.add_droop_ear(cx + 5, cy - 5, 1, 5, mid, sh, hi)
        p.add_tail(cx + 7, cy + 4, 1, 6, mid, hi, sh, hi)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 3 if hop else 0
        p.add_wing(cx - 8, cy, -1, 5, 5, wing_lift, _hex("#c6f5e6"), _hex("#82ceb6"), _hex("#2e5e56"))
        p.add_wing(cx + 8, cy, 1, 5, 5, wing_lift, _hex("#c6f5e6"), _hex("#82ceb6"), _hex("#2e5e56"))
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#183834"), _hex("#4cd8a8"), _hex("#b8ffe4"), _hex("#5e8f86"), _hex("#467068"), _hex("#9be8d8"), frame, mood="sleepy")
        # Green lily-pad & pink lotus blossom on head
        pad_dk, pad_lt = _hex("#367848"), _hex("#6cc474")
        lot_lt, lot_md = _hex("#ffdce6"), _hex("#f49cb8")
        for dx in range(-4, 5):
            p.details[(cx + dx, cy - 7)] = pad_dk if abs(dx) == 4 else pad_lt
        for dx, dy, c in [(-2, -8, lot_md), (2, -8, lot_md), (-1, -9, lot_lt), (0, -9, lot_lt), (1, -9, lot_lt), (0, -10, _hex("#fff8fa")), (0, -8, _hex("#ffe882"))]:
            p.details[(cx + dx, cy + dy)] = c
        # Floating emerald will-o'-the-wisp beside left wing
        wy = cy - 5 + (-2 if hop else (1 if frame == 1 else 0))
        wx = cx - 12
        for dx, dy, c in [(0, -2, _hex("#d4fff0")), (0, -1, _hex("#7ef5ca")), (-1, 0, _hex("#4cd8a8")), (0, 0, _hex("#ffffff")), (1, 0, _hex("#4cd8a8")), (0, 1, _hex("#7ef5ca"))]:
            p.glow[(wx + dx, wy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#e4fff4"), _hex("#7ef5ca"))

    elif sp == "lingon_popuh":
        # Nimble coral-crimson scout: tilted green leaf beret with two ruby berries + green eyes + cream-tipped tail!
        ol = _hex("#4a1c28")
        hi, mid, sh = _hex("#ffd2cc"), _hex("#e66e72"), _hex("#ad3c4c")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.0, 6.8, hi, mid, sh)
        p.add_tri_ear(cx - 4, cy - 5, 4, 1, 0, mid, hi, _hex("#ffbcc0"))
        p.add_tri_ear(cx + 4, cy - 5, 4, 1, 0, mid, hi, _hex("#ffbcc0"))
        p.add_tail(cx + 6, cy + 4, 1, 6, mid, hi, sh, _hex("#ffe8e0"))
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 3 if hop else 0
        p.add_wing(cx - 7, cy, -1, 4, 4, wing_lift, _hex("#f8a6a4"), _hex("#cc525c"), _hex("#582030"))
        p.add_wing(cx + 7, cy, 1, 4, 4, wing_lift, _hex("#f8a6a4"), _hex("#cc525c"), _hex("#582030"))
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#283820"), _hex("#68b858"), _hex("#d4ff9c"), _hex("#7c2a3a"), _hex("#622432"), _hex("#ff9ca6"), frame, mood="curious")
        # Tilted forest-green leaf beret + two glossy ruby berries on top right
        l_ol, l_lt, l_md = _hex("#264826"), _hex("#76c860"), _hex("#468e42")
        for dx, dy, c in [
            (-3, -7, l_ol), (-2, -8, l_ol), (-1, -8, l_lt), (0, -8, l_lt), (1, -8, l_md), (2, -7, l_ol),
            (-2, -7, l_lt), (-1, -7, l_md), (0, -7, l_md), (1, -7, l_ol),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        # Two glossy red lingonberries
        for dx, dy, c in [(2, -8, _hex("#e82442")), (3, -8, _hex("#ff8896")), (2, -6, _hex("#d41c38")), (3, -6, _hex("#841022"))]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#ffe8d4"), _hex("#ff9e8a"))

    elif sp == "bramble_trepuh":
        # Fierce shaggy umber trepuh: jagged fur, blackthorn twigs & dark purple sloe berries on head, amber glare + fang!
        ol = _hex("#322b26")
        hi, mid, sh = _hex("#6b6254"), _hex("#544c40"), _hex("#3c362e")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 7.0, hi, mid, sh, jagged=True, seed=3)
        p.add_tri_ear(cx - 4, cy - 6, 4, 1, 0, mid, hi, _hex("#8c6d66"))
        p.add_tri_ear(cx + 4, cy - 6, 4, 1, 0, mid, hi, _hex("#8c6d66"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 4, wing_lift, _hex("#625a4c"), _hex("#4a4338"), _hex("#2d2620"), "ragged")
        p.add_wing(cx + 8, cy, 1, 4, 4, wing_lift, _hex("#625a4c"), _hex("#4a4338"), _hex("#2d2620"), "ragged")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#24180e"), _hex("#e8a832"), _hex("#ffe588"), _hex("#3c302c"), _hex("#362b27"), _hex("#82625b"), frame, mood="stern", fang=True)
        # Thorny blackthorn branches & purple sloe berries on head
        th = _hex("#4e3422")
        sloe = _hex("#6a3c9e")
        sloe_hi = _hex("#b286ea")
        for dx, dy, c in [
            (-3, -7, th), (-4, -8, th), (-2, -8, sloe), (-2, -9, sloe_hi),
            (2, -7, th), (3, -8, th), (4, -9, th), (1, -8, sloe), (2, -8, sloe_hi),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#b8aa88"), _hex("#84785e"))

    elif sp == "plum_trepuh":
        # Shy hunched dark-plum puffball: pale lilac chest, wide turquoise eyes, blackberry vine & berries over right ear!
        ol = _hex("#322938")
        hi, mid, sh = _hex("#76667c"), _hex("#5e5064"), _hex("#423748")
        cy = 27 + y_bob
        p.put_body_ellipse(cx, cy, 7.2, 6.6, hi, mid, sh, jagged=True, seed=11)
        # Pale lilac belly patch
        for py in range(cy + 1, cy + 6):
            for px_x in range(cx - 3, cx + 4):
                p.fill[(px_x, py)] = _hex("#cbb4d8")
        p.add_tri_ear(cx - 4, cy - 5, 4, 1, 0, mid, hi, _hex("#9e7c8c"))
        p.add_tri_ear(cx + 4, cy - 5, 4, 1, 0, mid, hi, _hex("#9e7c8c"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 6, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 7, cy, -1, 4, 4, wing_lift, _hex("#6c5e72"), _hex("#524658"), _hex("#2c2432"), "ragged")
        p.add_wing(cx + 7, cy, 1, 4, 4, wing_lift, _hex("#6c5e72"), _hex("#524658"), _hex("#2c2432"), "ragged")
        p.paint_eyes_and_face(cx, cy - 2, 3, 2, 3, _hex("#183632"), _hex("#7cd2c4"), _hex("#c2f7ee"), _hex("#423446"), _hex("#3b2e3f"), _hex("#c484a2"), frame, mood="curious")
        # Blackberry vine & dark berry cluster draped over right ear
        vine = _hex("#52a44c")
        berry = _hex("#421e56")
        b_hi = _hex("#9c5cc4")
        for dx, dy, c in [
            (1, -7, vine), (2, -7, vine), (3, -6, vine), (4, -5, vine),
            (5, -4, berry), (6, -4, b_hi), (5, -3, berry), (6, -3, berry),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#cbb4d8"), _hex("#7cd2c4"))

    elif sp == "bog_trepuh":
        # Chunky moss-olive swamp puff: drooping mossy ears, bright moss cap + glowing cyan swamp mushroom, mint eyes!
        ol = _hex("#23322a")
        hi, mid, sh = _hex("#68826e"), _hex("#4f6856"), _hex("#364a3d")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 8.0, 7.2, hi, mid, sh, jagged=True, seed=19)
        p.add_droop_ear(cx - 5, cy - 5, -1, 5, mid, sh, _hex("#76bc54"))
        p.add_droop_ear(cx + 5, cy - 5, 1, 5, mid, sh, _hex("#76bc54"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh, _hex("#76bc54"))
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 5, wing_lift, _hex("#5c7662"), _hex("#425848"), _hex("#223026"), "ragged")
        p.add_wing(cx + 8, cy, 1, 4, 5, wing_lift, _hex("#5c7662"), _hex("#425848"), _hex("#223026"), "ragged")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#142c24"), _hex("#5ee2a8"), _hex("#b8ffe0"), _hex("#38483c"), _hex("#2e3c32"), _hex("#708474"), frame, mood="curious")
        # Lush bog-moss cap & glowing cyan swamp mushroom on head
        moss_hi, moss_md, moss_dk = _hex("#94e264"), _hex("#62aa44"), _hex("#36682c")
        for dx in range(-4, 5):
            p.details[(cx + dx, cy - 7)] = moss_hi if abs(dx) <= 2 else moss_md
            p.details[(cx + dx, cy - 6)] = moss_dk if dx % 2 else moss_md
        # Glowing pale-cyan swamp mushroom
        sh_ol, sh_hi, sh_md = _hex("#286862"), _hex("#d4fff8"), _hex("#76ebd8")
        for dx, dy, c in [
            (2, -8, sh_hi), (2, -9, sh_hi), (1, -10, sh_ol), (2, -10, sh_md), (3, -10, sh_ol),
            (1, -11, sh_md), (2, -11, sh_hi), (3, -11, sh_md), (2, -12, sh_hi),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#98e8c0"), _hex("#5ee2a8"))

    elif sp == "fire_popuh":
        # Bright grapefruit orange-red body, DARK charcoal ears & DARK tail tip, ruby eyes, LIVING flickering flame!
        ol = _hex("#4a1c18")
        hi, mid, sh = _hex("#ffb874"), _hex("#ff6c3e"), _hex("#cc3824")
        dark_e = _hex("#3a2224")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 7.2, hi, mid, sh)
        p.add_tri_ear(cx - 5, cy - 6, 4, 1, 0, dark_e, dark_e, _hex("#5c3436"))
        p.add_tri_ear(cx + 5, cy - 6, 4, 1, 0, dark_e, dark_e, _hex("#5c3436"))
        p.add_tail(cx + 7, cy + 4, 1, 6, mid, hi, sh, dark_e)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 4 if hop else 1
        p.add_wing(cx - 8, cy, -1, 5, 5, wing_lift, _hex("#ff9a52"), _hex("#e0482c"), ol)
        p.add_wing(cx + 8, cy, 1, 5, 5, wing_lift, _hex("#ff9a52"), _hex("#e0482c"), ol)
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#52101c"), _hex("#dc2640"), _hex("#ff9aa4"), _hex("#a22c2c"), ol, _hex("#ff9e82"), frame, mood="curious")
        # Animated living flame between dark ears
        f_tip = -1 if frame % 2 == 0 else 1
        fl_w, fl_y, fl_o, fl_r = _hex("#fff8c0"), _hex("#ffe048"), _hex("#ff7a1c"), _hex("#e03418")
        for dx, dy, c in [
            (-1, -7, fl_o), (0, -7, fl_w), (1, -7, fl_o),
            (-1, -8, fl_y), (0, -8, fl_w), (1, -8, fl_y),
            (-1, -9, fl_r), (0, -9, fl_y), (1, -9, fl_o),
            (0, -10, fl_o), (f_tip, -11, fl_r),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame in (2, 3):
            p.glow[(cx - 2, cy - 12)] = fl_y
            p.glow[(cx + 2, cy - 11)] = fl_o
        if frame == 3:
            _draw_sparkle_4(p, _hex("#fff492"), _hex("#ff6e24"))

    elif sp == "trepuh_state":
        # Matted grey-brown player: jagged fur, crooked dull-silver crown, twigs/burrs, mud smudges, amber eyes!
        ol = _hex("#423c38")
        hi, mid, sh = _hex("#9c9488"), _hex("#7e766b"), _hex("#5c554c")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.8, 7.2, hi, mid, sh, jagged=True, seed=5)
        p.add_tri_ear(cx - 5, cy - 6, 4, 1, 0, mid, hi, _hex("#a2827c"))
        p.add_tri_ear(cx + 5, cy - 6, 4, 1, 0, mid, hi, _hex("#a2827c"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 4, wing_lift, _hex("#8c8478"), _hex("#6b645a"), ol, "ragged")
        p.add_wing(cx + 8, cy, 1, 4, 4, wing_lift, _hex("#8c8478"), _hex("#6b645a"), ol, "ragged")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#221812"), _hex("#e8a226"), _hex("#ffe472"), _hex("#4c403c"), _hex("#463a36"), _hex("#96746e"), frame, mood="curious")
        # Crooked tarnished crown + dry twig + burdock burr + mud smudge
        cr_lt, cr_md, cr_dk = _hex("#c8ced6"), _hex("#8e96a2"), _hex("#545b66")
        twig, burr, mud = _hex("#6e4c34"), _hex("#889852"), _hex("#4a403a")
        for dx, dy, c in [
            (-3, -7, cr_dk), (-2, -7, cr_md), (-1, -7, cr_md), (0, -7, cr_lt), (1, -7, cr_md), (2, -7, cr_dk),
            (-3, -8, cr_lt), (-1, -8, cr_lt), (1, -8, cr_md), (-3, -9, cr_dk), (-1, -9, cr_lt),
            (3, -8, twig), (4, -9, twig), (-5, 0, burr), (-6, 0, mud), (5, 3, mud), (4, 3, burr),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#c4b898"), _hex("#928872"))

    elif sp == "wild_trepuh":
        # Petite wild grey-taupe Snezhinka in brambles: bright icy sky-blue eyes peeking out from twigs & burrs!
        ol = _hex("#423c38")
        hi, mid, sh = _hex("#9c9488"), _hex("#7e766b"), _hex("#5c554c")
        cy = 27 + y_bob
        p.put_body_ellipse(cx, cy, 7.0, 6.6, hi, mid, sh, jagged=True, seed=13)
        p.add_tri_ear(cx - 4, cy - 5, 4, 1, 0, mid, hi, _hex("#a2827c"))
        p.add_tri_ear(cx + 4, cy - 5, 4, 1, 0, mid, hi, _hex("#a2827c"))
        p.add_tail(cx + 6, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 6, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 7, cy, -1, 4, 4, wing_lift, _hex("#8c8478"), _hex("#6b645a"), ol, "ragged")
        p.add_wing(cx + 7, cy, 1, 4, 4, wing_lift, _hex("#8c8478"), _hex("#6b645a"), ol, "ragged")
        p.paint_eyes_and_face(cx, cy - 2, 3, 2, 3, _hex("#1c3254"), _hex("#3a86cc"), _hex("#92d6fc"), _hex("#4c403c"), _hex("#463a36"), _hex("#96746e"), frame, mood="curious")
        twig, burr, burr_dk = _hex("#6e4c34"), _hex("#90a058"), _hex("#4e5a30")
        for dx, dy, c in [
            (-2, -7, twig), (-3, -8, twig), (-1, -8, twig),
            (2, -7, burr_dk), (3, -7, burr), (2, -8, burr),
            (-5, 2, burr), (5, -1, burr_dk), (6, -1, burr),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#a2e2ff"), _hex("#c4b898"))

    elif sp == "pine_trepuh":
        # Sooty dark bark-brown campfire trepuh: pine needles & tiny pinecone, ember-orange glare, ashy cheeks!
        ol = _hex("#1e1916")
        hi, mid, sh = _hex("#5e524a"), _hex("#443b35"), _hex("#2b2420")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.8, 7.2, hi, mid, sh, jagged=True, seed=21)
        p.add_tri_ear(cx - 5, cy - 6, 4, 1, 0, mid, hi, _hex("#6e564e"))
        p.add_tri_ear(cx + 5, cy - 6, 4, 1, 0, mid, hi, _hex("#6e564e"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 4, wing_lift, _hex("#564a42"), _hex("#38302a"), ol, "ragged")
        p.add_wing(cx + 8, cy, 1, 4, 4, wing_lift, _hex("#564a42"), _hex("#38302a"), ol, "ragged")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#3a1608"), _hex("#f07c20"), _hex("#ffd66a"), _hex("#2b2420"), ol, _hex("#6e5850"), frame, mood="stern")
        need, cone_hi, cone_dk = _hex("#4c8248"), _hex("#98683c"), _hex("#54321c")
        for dx, dy, c in [
            (-3, -7, need), (-4, -8, need), (-2, -8, need), (0, -7, need),
            (1, -8, cone_dk), (2, -8, cone_hi), (3, -8, cone_dk), (2, -9, cone_dk), (1, -7, cone_hi), (2, -7, cone_dk),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#ffcf6e"), _hex("#ff7a28"))

    elif sp == "sleepy_trepuh":
        # Plump dusty-taupe sleepyhead: half-closed drowsy eyes + big russet autumn maple leaf over one ear!
        ol = _hex("#332c28")
        hi, mid, sh = _hex("#a89c92"), _hex("#85786e"), _hex("#5c514a")
        cy = 27 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 6.8, hi, mid, sh, jagged=True, seed=29)
        p.add_tri_ear(cx - 4, cy - 5, 4, 1, 0, mid, hi, _hex("#9e867c"))
        p.add_tri_ear(cx + 4, cy - 5, 4, 1, 0, mid, hi, _hex("#9e867c"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh, hi)
        p.add_paws(cx, cy + 6, 3, mid, sh)
        wing_lift = 1 if hop else 0
        p.add_wing(cx - 7, cy, -1, 4, 4, wing_lift, _hex("#988c82"), _hex("#6e6258"), ol, "ragged")
        p.add_wing(cx + 7, cy, 1, 4, 4, wing_lift, _hex("#988c82"), _hex("#6e6258"), ol, "ragged")
        p.paint_eyes_and_face(cx, cy - 2, 3, 2, 3, _hex("#2c2214"), _hex("#b48236"), _hex("#e6c47c"), _hex("#4a3e38"), ol, _hex("#b0847c"), frame, mood="sleepy")
        # Big warm orange autumn maple leaf draped over left/top ear
        leaf_hi, leaf_md, leaf_dk = _hex("#ff923c"), _hex("#d85c22"), _hex("#8a3214")
        for dx, dy, c in [
            (-5, -6, leaf_dk), (-4, -7, leaf_hi), (-3, -7, leaf_hi), (-2, -7, leaf_md),
            (-4, -8, leaf_md), (-3, -8, leaf_hi), (-2, -8, leaf_dk), (-2, -9, leaf_dk),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#f6c88a"), _hex("#d48646"))

    elif sp == "grove_trepuh":
        # Russet-olive woodland forager: green oak leaves + bright red wild berries + lichen-green chest!
        ol = _hex("#2b261a")
        hi, mid, sh = _hex("#8a7e5c"), _hex("#695e42"), _hex("#48402c")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 7.0, hi, mid, sh, jagged=True, seed=31)
        for py in range(cy + 1, cy + 6):
            for px_x in range(cx - 3, cx + 4):
                p.fill[(px_x, py)] = _hex("#9cb478")
        p.add_tri_ear(cx - 4, cy - 6, 4, 1, 0, mid, hi, _hex("#8e7e5e"))
        p.add_tri_ear(cx + 4, cy - 6, 4, 1, 0, mid, hi, _hex("#8e7e5e"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 4, wing_lift, _hex("#7c7050"), _hex("#584e36"), ol, "ragged")
        p.add_wing(cx + 8, cy, 1, 4, 4, wing_lift, _hex("#7c7050"), _hex("#584e36"), ol, "ragged")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#36240c"), _hex("#d6a028"), _hex("#ffe47c"), _hex("#3c3422"), ol, _hex("#987c58"), frame, mood="curious")
        oak_lt, oak_dk, b_red, b_hi = _hex("#72c056"), _hex("#366c2c"), _hex("#d82840"), _hex("#ff929a")
        for dx, dy, c in [
            (-3, -8, oak_dk), (-2, -8, oak_lt), (-3, -9, oak_lt), (-2, -7, b_red), (-2, -6, b_hi),
            (2, -8, oak_dk), (3, -8, oak_lt), (3, -9, oak_lt), (2, -7, b_red), (3, -7, b_hi),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#bce08c"), _hex("#e65c6c"))

    elif sp == "bog_berry_trepuh":
        # Peat-teal swamp berry trepuh: drooping mossy ears, moss chest, golden cloudberry + cattail reed plume!
        ol = _hex("#1b2c2c")
        hi, mid, sh = _hex("#5c8280"), _hex("#446664"), _hex("#2c4646")
        cy = 26 + y_bob
        p.put_body_ellipse(cx, cy, 7.6, 7.0, hi, mid, sh, jagged=True, seed=37)
        for py in range(cy + 1, cy + 6):
            for px_x in range(cx - 3, cx + 4):
                p.fill[(px_x, py)] = _hex("#96b298")
        p.add_droop_ear(cx - 5, cy - 5, -1, 5, mid, sh, _hex("#729486"))
        p.add_droop_ear(cx + 5, cy - 5, 1, 5, mid, sh, _hex("#729486"))
        p.add_tail(cx + 7, cy + 4, 1, 5, mid, hi, sh)
        p.add_paws(cx, cy + 7, 3, mid, sh)
        wing_lift = 2 if hop else 0
        p.add_wing(cx - 8, cy, -1, 4, 5, wing_lift, _hex("#527876"), _hex("#365654"), ol, "ragged")
        p.add_wing(cx + 8, cy, 1, 4, 5, wing_lift, _hex("#527876"), _hex("#365654"), ol, "ragged")
        p.paint_eyes_and_face(cx, cy - 3, 3, 2, 3, _hex("#18362e"), _hex("#6ae0a2"), _hex("#d6ffbe"), _hex("#243c3c"), ol, _hex("#688c82"), frame, mood="curious")
        # Golden cloudberry & brown cattail reed behind right ear
        reed_stem, reed_head = _hex("#548844"), _hex("#7e4c2a")
        cb_hi, cb_md = _hex("#ffde5c"), _hex("#ec8c22")
        for dx, dy, c in [
            (2, -7, reed_stem), (3, -8, reed_stem), (4, -9, reed_head), (5, -10, reed_head), (4, -10, _hex("#a46a42")),
            (1, -6, reed_stem), (2, -6, cb_md), (3, -6, cb_hi), (2, -5, cb_hi), (3, -5, cb_md),
        ]:
            p.details[(cx + dx, cy + dy)] = c
        if frame == 3:
            _draw_sparkle_4(p, _hex("#ffd45c"), _hex("#7ef5c4"))

    return p.render(ol, shadow_y=35, hop=hop)


def build_all_overworld_sprites() -> None:
    """Render all 18 bespoke 160x40 RGBA sprite sheets and save 3x visual contact sheet."""
    species_list = list(PORTRAIT_SOURCES.keys()) + ["trepuh_state", "wild_trepuh"]
    row_h = 136
    cell_w = 136
    sheet = Image.new("RGBA", (180 + 4 * cell_w, len(species_list) * row_h), (82, 134, 62, 255))
    draw = ImageDraw.Draw(sheet)

    for idx, sp_id in enumerate(species_list):
        strip = Image.new("RGBA", (160, 40), (0, 0, 0, 0))
        ry = idx * row_h
        is_dark_biome = sp_id in ("bramble_trepuh", "plum_trepuh", "bog_trepuh", "pine_trepuh", "sleepy_trepuh", "grove_trepuh", "bog_berry_trepuh", "marsh_popuh")
        bg = (42, 54, 48, 255) if is_dark_biome else (96, 148, 70, 255)
        draw.rectangle([(0, ry), (sheet.width, ry + row_h)], fill=bg)
        draw.line([(0, ry), (sheet.width, ry)], fill=(230, 220, 195, 255))
        draw.text((10, ry + 58), sp_id, fill=(255, 248, 228, 255))

        for fi in range(4):
            fr = _draw_species_frame(sp_id, fi)
            strip.paste(fr, (fi * 40, 0))
            z = fr.resize((120, 120), Image.Resampling.NEAREST)
            sheet.paste(z, (184 + fi * cell_w, ry + 8), z)

        out_path = SPECIES_DIR / f"{sp_id}_40x40.png"
        strip.save(out_path)
        print("Saved", out_path)

    out_sheet = SCRATCH_DIR / "unique_sprites_sheet.png"
    sheet.save(out_sheet)
    print("Saved sprite contact sheet:", out_sheet)


if __name__ == "__main__":
    build_all_portraits()
    build_all_overworld_sprites()
