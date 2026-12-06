#!/usr/bin/env python3
"""Generate organic, non-uniform pixel-art village paths & flagstones overlay for Popuhovo."""

from __future__ import annotations

import json
import math
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
MAP_JSON = PROJECT_ROOT / "data/maps/popuhovo_village.json"
MEADOW_TILE = PROJECT_ROOT / "assets/placeholder/glade_nest/glade_meadow_tiles.png"
OUT_PATH = PROJECT_ROOT / "assets/placeholder/glade_nest/popuhovo_paths_overlay.png"
PREVIEW_PATH = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/paths_preview.png"
)


def _hash2(ix: int, iy: int, seed: int = 0) -> float:
    n = (ix * 374761393 + iy * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    n = n ^ (n >> 16)
    return (n & 0xFFFF) / 65535.0


def _vnoise(x: float, y: float, scale: float, seed: int = 0) -> float:
    fx = x / scale
    fy = y / scale
    ix = math.floor(fx)
    iy = math.floor(fy)
    tx = fx - ix
    ty = fy - iy
    sx = tx * tx * (3.0 - 2.0 * tx)
    sy = ty * ty * (3.0 - 2.0 * ty)
    v00 = _hash2(ix, iy, seed)
    v10 = _hash2(ix + 1, iy, seed)
    v01 = _hash2(ix, iy + 1, seed)
    v11 = _hash2(ix + 1, iy + 1, seed)
    nx0 = v00 + (v10 - v00) * sx
    nx1 = v01 + (v11 - v01) * sx
    return (nx0 + (nx1 - nx0) * sy) * 2.0 - 1.0


def _fbm(x: float, y: float, seed: int = 0) -> float:
    return (
        0.58 * _vnoise(x, y, 16.0, seed + 11)
        + 0.30 * _vnoise(x, y, 7.0, seed + 37)
        + 0.12 * _vnoise(x, y, 3.2, seed + 73)
    )


def _catmull_rom_samples(
    pts: list[list[float]], steps_per_seg: int = 24
) -> list[tuple[float, float, float]]:
    """Return dense (x, y, t_global) points along a Catmull-Rom spline."""
    if len(pts) < 2:
        return []
    ext = [pts[0]] + pts + [pts[-1]]
    out: list[tuple[float, float, float]] = []
    segs = len(pts) - 1
    for i in range(segs):
        p0, p1, p2, p3 = ext[i], ext[i + 1], ext[i + 2], ext[i + 3]
        for s in range(steps_per_seg + (1 if i == segs - 1 else 0)):
            t = s / steps_per_seg
            t2 = t * t
            t3 = t2 * t
            x = 0.5 * (
                (2.0 * p1[0])
                + (-p0[0] + p2[0]) * t
                + (2.0 * p0[0] - 5.0 * p1[0] + 4.0 * p2[0] - p3[0]) * t2
                + (-p0[0] + 3.0 * p1[0] - 3.0 * p2[0] + p3[0]) * t3
            )
            y = 0.5 * (
                (2.0 * p1[1])
                + (-p0[1] + p2[1]) * t
                + (2.0 * p0[1] - 5.0 * p1[1] + 4.0 * p2[1] - p3[1]) * t2
                + (-p0[1] + 3.0 * p1[1] - 3.0 * p2[1] + p3[1]) * t3
            )
            tg = (i + t) / segs
            out.append((x, y, tg))
    return out


def _blend_px(buf: list[int], w: int, h: int, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if x < 0 or y < 0 or x >= w or y >= h:
        return
    idx = (y * w + x) * 4
    sr, sg, sb, sa = col
    if sa <= 0:
        return
    da = buf[idx + 3]
    if da == 0 or sa == 255:
        buf[idx] = sr
        buf[idx + 1] = sg
        buf[idx + 2] = sb
        buf[idx + 3] = sa
        return
    a = sa / 255.0
    oa = da / 255.0
    out_a = a + oa * (1.0 - a)
    if out_a <= 0.001:
        return
    buf[idx] = int((sr * a + buf[idx] * oa * (1.0 - a)) / out_a)
    buf[idx + 1] = int((sg * a + buf[idx + 1] * oa * (1.0 - a)) / out_a)
    buf[idx + 2] = int((sb * a + buf[idx + 2] * oa * (1.0 - a)) / out_a)
    buf[idx + 3] = int(out_a * 255.0)


def _smin(a: float, b: float, k: float = 0.25) -> float:
    if a > 50.0:
        return b
    h = max(k - abs(a - b), 0.0) / k
    return min(a, b) - h * h * k * 0.25


def _paint_biome_grounds(buf: list[int], w: int, h: int, map_data: dict) -> None:
    """Paint rich organic biome-specific ground washes, moss tussocks, petals, sand, and muddy puddles."""
    def _smooth(edge0: float, edge1: float, val: float) -> float:
        t = max(0.0, min(1.0, (val - edge0) / (edge1 - edge0)))
        return t * t * (3.0 - 2.0 * t)

    # First pass: soft biome washes & natural micro-details
    for y in range(h):
        for x in range(w):
            warp_x = _vnoise(x, y, 64.0, 303) * 54.0 + _vnoise(x, y, 22.0, 505) * 18.0
            warp_y = _vnoise(x, y, 64.0, 409) * 52.0 + _vnoise(x, y, 22.0, 607) * 18.0
            n_patch = _fbm(x, y, 611)
            n_fine = _hash2(x, y, 919)

            w_north = 1.0 - _smooth(220.0, 355.0, y + warp_y)
            w_bog = _smooth(1135.0, 1285.0, x + warp_x) * (1.0 - _smooth(700.0, 845.0, y + warp_y))
            # Organic diagonal corner for Trepuhovo Brambles (SE biome)
            bramble_dist = math.hypot(max(0.0, 1480.0 - (x + warp_x * 0.7)) / 410.0, max(0.0, 1060.0 - (y + warp_y * 0.7)) / 300.0)
            w_bramble = 1.0 - _smooth(0.68, 1.12, bramble_dist)
            w_theater = (1.0 - _smooth(360.0, 495.0, x + warp_x)) * _smooth(260.0, 385.0, y + warp_y)
            w_south = (
                _smooth(380.0, 520.0, x + warp_x)
                * (1.0 - _smooth(1000.0, 1150.0, x + warp_x))
                * _smooth(775.0, 905.0, y + warp_y)
            )

            col = None
            if w_bramble > 0.25:
                a = int(w_bramble * (115 if n_patch > 0.1 else 155))
                if n_fine > 0.985 and n_patch < -0.1:
                    col = (84, 60, 42, int(205 * w_bramble))  # fallen dark twig/bark speck
                elif n_patch < -0.22:
                    col = (46, 56, 36, min(175, a + 30))     # damp deep moss shadow
                else:
                    col = (68, 72, 48, min(145, a))          # olive-umber bramble loam
            elif w_bog > 0.25:
                if n_patch > 0.34 and n_fine > 0.65:
                    col = (72, 132, 82, int(195 * w_bog))    # sunlit moss tussock
                elif n_patch < -0.30:
                    col = (42, 92, 86, int(165 * w_bog))     # moist teal-peat depression
                else:
                    col = (54, 108, 74, int(120 * w_bog))    # rich emerald bog peat
            elif w_north > 0.25:
                if n_fine > 0.982 and n_patch > 0.05:
                    col = (144, 112, 68, int(190 * w_north)) # pine needle scatter
                elif n_patch < -0.18:
                    col = (52, 96, 48, int(145 * w_north))   # cool canopy moss shade
                else:
                    col = (64, 114, 54, int(92 * w_north))   # sunlit woodland floor
            elif w_theater > 0.25:
                if n_fine > 0.992:
                    col = (242, 168, 186, int(230 * w_theater)) if (x + y) % 2 == 0 else (246, 224, 134, int(230 * w_theater))
                elif n_patch > 0.22:
                    col = (128, 188, 74, int(110 * w_theater))
                else:
                    col = (94, 158, 62, int(68 * w_theater))
            elif w_south > 0.25:
                if n_fine > 0.991:
                    col = (232, 142, 172, int(235 * w_south)) if (x % 3 == 0) else (190, 158, 228, int(235 * w_south))
                elif n_patch > 0.20:
                    col = (134, 192, 76, int(95 * w_south))
                else:
                    col = (108, 174, 68, int(58 * w_south))
            else:
                if n_fine > 0.995:
                    col = (244, 232, 172, 190)  # tiny sunlit clover blossom in central village
                elif n_patch < -0.38:
                    col = (78, 138, 52, 68)

            if col is not None:
                _blend_px(buf, w, h, x, y, col)

    # Landmark aprons (strictly localized circles/ellipses around canonical landmarks)
    # 1. Golden sand scatter apron around Sandbox «Пухдюна» (216, 892)
    for y in range(852, 938):
        for x in range(160, 276):
            d = math.hypot((x - 216.0) / 48.0, (y - 902.0) / 26.0) + _fbm(x, y, 712) * 0.18
            if d < 1.0:
                g = _hash2(x, y, 713)
                col = (224, 198, 134, 215) if g > 0.45 else (204, 174, 110, 195)
                _blend_px(buf, w, h, x, y, col)

    # 2. Blossom petal audience arc before Stage «Театральная» (228, 638)
    for y in range(622, 678):
        for x in range(180, 286):
            d = math.hypot((x - 232.0) / 42.0, (y - 648.0) / 20.0) + _fbm(x, y, 722) * 0.16
            if d < 0.95 and _hash2(x, y, 723) > 0.88:
                petal = (232, 118, 146, 225) if (x + y) % 2 == 0 else (246, 214, 128, 220)
                _blend_px(buf, w, h, x, y, petal)

    # 3. Carved mossy stone plaza circle around Puhaltar (760, 186) & Hot Spring terrace (1244, 226)
    for cx, cy, rx, ry, col_main, col_rim in [
        (760.0, 188.0, 44.0, 22.0, (148, 152, 138, 175), (86, 122, 62, 190)),
        (1244.0, 226.0, 52.0, 26.0, (162, 168, 154, 180), (96, 152, 142, 165)),
    ]:
        for y in range(int(cy - ry - 8), int(cy + ry + 9)):
            for x in range(int(cx - rx - 8), int(cx + rx + 9)):
                d = math.hypot((x - cx) / rx, (y - cy) / ry) + _fbm(x, y, 740) * 0.12
                if 0.82 < d <= 1.04:
                    _blend_px(buf, w, h, x, y, col_rim)
                elif d <= 0.82 and _hash2(x, y, 741) > 0.35:
                    _blend_px(buf, w, h, x, y, col_main)

    # 4. Damp muddy bramble puddles in Trephovo Brambles edge
    for px_c, py_c, prx, pry in [(1310.0, 916.0, 26.0, 13.0), (1416.0, 1020.0, 32.0, 16.0), (1222.0, 996.0, 24.0, 12.0)]:
        for y in range(max(0, int(py_c - pry - 6)), min(h, int(py_c + pry + 7))):
            for x in range(max(0, int(px_c - prx - 6)), min(w, int(px_c + prx + 7))):
                d = math.hypot((x - px_c) / prx, (y - py_c) / pry) + _fbm(x, y, 755) * 0.16
                if d > 1.05:
                    continue
                if d > 0.84:
                    _blend_px(buf, w, h, x, y, (68, 50, 34, 215))
                else:
                    shimmer = ((x + y) % 7 == 0) and _hash2(x, y, 756) > 0.65
                    _blend_px(buf, w, h, x, y, (98, 114, 104, 210) if shimmer else (74, 84, 72, 200))

    # 5. Flowering pebble-bordered herb patches flanking Magic Greenhouse (690, 960)
    for hcx, hcy, bloom in [(628.0, 960.0, (176, 134, 218, 240)), (752.0, 960.0, (226, 98, 124, 240))]:
        for y in range(int(hcy - 16), int(hcy + 17)):
            for x in range(int(hcx - 22), int(hcx + 23)):
                d = math.hypot((x - hcx) / 18.0, (y - hcy) / 11.0) + _fbm(x, y, 770) * 0.14
                if d > 1.04:
                    continue
                if d > 0.84:
                    _blend_px(buf, w, h, x, y, (148, 152, 138, 225) if (x + y) % 3 != 0 else (88, 126, 62, 225))
                else:
                    g = _hash2(x, y, 771)
                    if g > 0.86:
                        _blend_px(buf, w, h, x, y, bloom)
                    elif g > 0.45:
                        _blend_px(buf, w, h, x, y, (84, 146, 60, 220))
                    else:
                        _blend_px(buf, w, h, x, y, (108, 76, 48, 200))


def _paint_plaza_lobes(
    u_field: list[float],
    kind_field: list[int],
    w: int,
    h: int,
    lobes: list[dict],
) -> None:
    for l_idx, lobe in enumerate(lobes):
        cx = float(lobe["x"])
        cy = float(lobe["y"])
        rx = float(lobe["rx"])
        ry = float(lobe["ry"])
        ang = float(lobe.get("angle", 0.0))
        ca = math.cos(-ang)
        sa = math.sin(-ang)
        pad = 12
        x0 = max(0, int(cx - max(rx, ry) - pad))
        x1 = min(w - 1, int(cx + max(rx, ry) + pad))
        y0 = max(0, int(cy - max(rx, ry) - pad))
        y1 = min(h - 1, int(cy + max(rx, ry) + pad))
        for y in range(y0, y1 + 1):
            dy = y - cy
            row = y * w
            for x in range(x0, x1 + 1):
                dx = x - cx
                lx = dx * ca - dy * sa
                ly = dx * sa + dy * ca
                n = _fbm(x, y, 200 + l_idx * 19)
                d = math.hypot(lx / rx, ly / ry) + n * 0.16
                # Subtle tuft island poking near inner edge of plaza
                tuft = _vnoise(x, y, 18.0, 991)
                if tuft > 0.68 and d > 0.62:
                    d += 0.34
                pidx = row + x
                u_new = _smin(u_field[pidx], d, 0.28)
                if u_new < u_field[pidx]:
                    u_field[pidx] = u_new
                    kind_field[pidx] = 1  # main dirt style


def _paint_ribbon_path(
    u_field: list[float],
    kind_field: list[int],
    w: int,
    h: int,
    path_idx: int,
    spec: dict,
) -> None:
    style = str(spec.get("style", "dirt_main"))
    kind_code = 1 if style == "dirt_main" else 2  # 2 = footpath
    w_min = float(spec.get("width_min", 6.5))
    w_max = float(spec.get("width_max", 11.5))
    pts = _catmull_rom_samples(spec.get("points", []), steps_per_seg=22)
    if len(pts) < 2:
        return

    seed = 400 + path_idx * 53
    for k in range(len(pts) - 1):
        ax, ay, ta = pts[k]
        bx, by, tb = pts[k + 1]
        tm = 0.5 * (ta + tb)
        width_mod = 0.5 + 0.5 * math.sin(tm * math.pi * 3.4 + path_idx * 1.7)
        r_mid = w_min + (w_max - w_min) * width_mod + 1.1 * math.sin(tm * math.pi * 8.5 + path_idx)
        r_mid = max(3.2, r_mid)
        reach = r_mid + 6.5

        x0 = max(0, int(min(ax, bx) - reach))
        x1 = min(w - 1, int(max(ax, bx) + reach))
        y0 = max(0, int(min(ay, by) - reach))
        y1 = min(h - 1, int(max(ay, by) + reach))

        vx = bx - ax
        vy = by - ay
        seg_len2 = vx * vx + vy * vy
        if seg_len2 <= 1e-6:
            continue

        for y in range(y0, y1 + 1):
            row = y * w
            for x in range(x0, x1 + 1):
                proj = ((x - ax) * vx + (y - ay) * vy) / seg_len2
                if proj < 0.0:
                    proj = 0.0
                elif proj > 1.0:
                    proj = 1.0
                cx = ax + vx * proj
                cy = ay + vy * proj
                dist = math.hypot(x - cx, y - cy)
                edge_noise = _fbm(x, y, seed)
                if kind_code == 1:
                    eff = dist + edge_noise * 3.6
                    u = eff / r_mid
                else:
                    # Narrow footpath with natural grassy breaks where meadow shows through
                    gap = _vnoise(x, y, 13.0, seed + 9)
                    eff = dist + edge_noise * 2.8 + (2.4 if gap < -0.24 else 0.0)
                    u = eff / r_mid
                pidx = row + x
                if u < u_field[pidx]:
                    u_field[pidx] = u
                    kind_field[pidx] = kind_code


def _shade_fields_to_rgba(
    u_field: list[float], kind_field: list[int], w: int, h: int
) -> list[int]:
    buf = [0] * (w * h * 4)
    for y in range(h):
        row = y * w
        for x in range(w):
            pidx = row + x
            u = u_field[pidx]
            kind = kind_field[pidx]
            if kind == 0 or u > 1.26:
                continue

            patch = _fbm(x, y, 777)
            grain = _hash2(x, y, 888)
            grain_adj = _hash2(x >> 1, y >> 1, 912)

            if kind == 1:  # main dirt road & plaza clearing
                if u < 0.56:
                    if patch > 0.24:
                        col = (206, 179, 125, 240)
                    elif patch < -0.28:
                        col = (172, 144, 92, 236)
                    else:
                        col = (188, 160, 106, 238)
                    if grain > 0.988:
                        col = (224, 206, 166, 248)
                    elif grain < 0.012:
                        col = (128, 114, 90, 244)
                elif u < 0.88:
                    if patch > 0.20:
                        col = (176, 148, 96, 230)
                    else:
                        col = (156, 128, 82, 224)
                    if grain > 0.985:
                        col = (198, 180, 142, 236)
                    elif grain < 0.025 and patch < -0.15:
                        col = (102, 134, 58, 160)  # creeping grass blade
                elif u < 1.04:
                    if grain > 0.62:
                        col = (124, 118, 66, 165)
                    elif grain > 0.28:
                        col = (102, 124, 58, 125)
                    else:
                        continue
                else:
                    # Loose scattered dirt crumbles into meadow grass
                    if grain > 0.87 and grain_adj > 0.45:
                        col = (138, 124, 76, 135)
                    else:
                        continue
            else:  # narrow trodden woodland footpath
                if u < 0.48:
                    col = (176, 152, 98, 212) if patch > 0.1 else (158, 136, 84, 204)
                    if grain > 0.990:
                        col = (204, 188, 146, 225)
                elif u < 0.82:
                    if patch < -0.18 and grain < 0.42:
                        col = (108, 138, 60, 140)
                    else:
                        col = (142, 126, 74, 175)
                elif u < 1.02:
                    if grain > 0.56:
                        col = (116, 124, 64, 125)
                    else:
                        continue
                else:
                    continue

            o = pidx * 4
            buf[o], buf[o + 1], buf[o + 2], buf[o + 3] = col
    return buf


def _draw_single_stone(
    buf: list[int],
    w: int,
    h: int,
    cx: float,
    cy: float,
    rx: float,
    ry: float,
    ang: float,
    seed: int,
) -> None:
    ca = math.cos(-ang)
    sa = math.sin(-ang)
    # Soft worn earth pad right beneath the stone
    pad = int(max(rx, ry)) + 5
    for y in range(max(0, int(cy - pad)), min(h, int(cy + pad + 1))):
        for x in range(max(0, int(cx - pad)), min(w, int(cx + pad + 1))):
            dx = x - cx
            dy = y - cy
            lx = dx * ca - dy * sa
            ly = dx * sa + dy * ca
            theta = math.atan2(ly, lx)
            wobble = 1.0 + 0.14 * math.sin(theta * 3.0 + seed) + 0.08 * math.cos(theta * 2.0 - seed)
            d = math.hypot(lx / (rx * wobble), ly / (ry * wobble))

            if 1.02 < d <= 1.38:
                if _hash2(x, y, seed) > 0.48:
                    _blend_px(buf, w, h, x, y, (148, 130, 84, 115))
                continue
            if d > 1.02:
                continue

            if d > 0.80:
                col = (56, 66, 54, 245)  # crisp pixel stone outline
            else:
                light = (-lx * 0.55 - ly * 0.85) / max(rx, ry)
                moss = _vnoise(x, y, 3.5, seed + 5)
                if moss > 0.44 and d > 0.46 and ly > -0.2:
                    col = (94, 136, 58, 250)  # tiny moss clump on stone edge
                elif light > 0.24:
                    col = (182, 188, 172, 255)  # sunlit top bevel
                elif light < -0.18:
                    col = (112, 120, 110, 252)  # shaded underside
                else:
                    col = (148, 154, 142, 254)  # flat stone face
            _blend_px(buf, w, h, x, y, col)


def _paint_stone_trails(
    buf: list[int], w: int, h: int, paths: list[dict]
) -> None:
    for p_idx, spec in enumerate(paths):
        if spec.get("style") != "stones":
            continue
        pts = _catmull_rom_samples(spec.get("points", []), steps_per_seg=28)
        if len(pts) < 2:
            continue
        spacing_base = float(spec.get("step", 13.5))
        seed_base = 1200 + p_idx * 97
        acc = 0.0
        next_at = 2.0 if len(pts) < 20 else 6.0
        stone_i = 0

        for k in range(len(pts) - 1):
            ax, ay, _ = pts[k]
            bx, by, _ = pts[k + 1]
            seg = math.hypot(bx - ax, by - ay)
            if seg <= 1e-4:
                continue
            nx = -(by - ay) / seg
            ny = (bx - ax) / seg
            while acc + seg >= next_at:
                frac = (next_at - acc) / seg
                sx = ax + (bx - ax) * frac
                sy = ay + (by - ay) * frac
                h1 = _hash2(stone_i, p_idx, seed_base)
                h2 = _hash2(stone_i + 17, p_idx, seed_base + 5)
                h3 = _hash2(stone_i + 41, p_idx, seed_base + 11)
                lat = ((1.0 if stone_i % 2 == 0 else -1.0) * (1.2 + h1 * 1.8))
                rx = 4.2 + h2 * 2.5
                ry = 2.8 + h3 * 1.6
                ang = (h1 - 0.5) * 0.7
                _draw_single_stone(
                    buf, w, h, sx + nx * lat, sy + ny * lat, rx, ry, ang, seed_base + stone_i * 13
                )
                stone_i += 1
                next_at += spacing_base * (0.85 + 0.34 * h2)
            acc += seg


def _paint_ponds(buf: list[int], w: int, h: int, ponds: list[dict]) -> None:
    """Paint organic sunlit/shaded pixel-art woodland ponds with notched lily-pads & blossoms."""
    for p_idx, pond in enumerate(ponds):
        cx = float(pond["x"])
        cy = float(pond["y"])
        rx = float(pond["rx"])
        ry = float(pond["ry"])
        ang = float(pond.get("angle", 0.0))
        ca = math.cos(-ang)
        sa = math.sin(-ang)
        pad = 14
        x0 = max(0, int(cx - max(rx, ry) - pad))
        x1 = min(w - 1, int(cx + max(rx, ry) + pad))
        y0 = max(0, int(cy - max(rx, ry) - pad))
        y1 = min(h - 1, int(cy + max(rx, ry) + pad))

        for y in range(y0, y1 + 1):
            dy = y - cy
            for x in range(x0, x1 + 1):
                dx = x - cx
                lx = dx * ca - dy * sa
                ly = dx * sa + dy * ca
                n = _fbm(x, y, 1600 + p_idx * 31)
                d = math.hypot(lx / rx, ly / ry) + n * 0.14
                if d > 1.15:
                    continue
                g = _hash2(x, y, 1777 + p_idx)
                if d > 1.04:
                    # Mossy dark mud rim & overhanging grass tufts
                    if g > 0.35:
                        col = (72, 108, 44, 210)
                    else:
                        col = (94, 82, 56, 180)
                elif d > 0.96:
                    # Crisp dark teal-moss bank outline
                    col = (44, 72, 68, 250)
                elif d > 0.80:
                    # Translucent turquoise shallow edge
                    col = (84, 164, 168, 245) if n > -0.1 else (68, 148, 158, 245)
                elif d > 0.42:
                    # Mid pond teal-blue with horizontal ripple glints
                    ripple = ((y % 4) == 0) and (_vnoise(x, y * 2.0, 9.0, 1888) > 0.52)
                    if ripple:
                        col = (126, 206, 214, 252)
                    elif n > 0.12:
                        col = (56, 134, 152, 252)
                    else:
                        col = (46, 118, 140, 252)
                else:
                    # Deep sapphire pond heart with subtle shimmer
                    ripple = ((y % 5) == 0) and (_vnoise(x, y * 2.0, 11.0, 1911) > 0.60)
                    col = (98, 182, 198, 255) if ripple else (38, 100, 128, 255)
                _blend_px(buf, w, h, x, y, col)

        # Crisp notched green lily-pads & occasional tiny lotus blossoms
        for l_idx, lily in enumerate(pond.get("lilies", [])):
            lx = cx + float(lily[0])
            ly = cy + float(lily[1])
            has_flower = len(lily) >= 3 and bool(lily[2])
            pad_r = 5.2 + (l_idx % 2) * 1.2
            notch_ang = (l_idx * 1.9) % (2.0 * math.pi)
            for py in range(max(0, int(ly - pad_r - 2)), min(h, int(ly + pad_r + 3))):
                for px_i in range(max(0, int(lx - pad_r - 2)), min(w, int(lx + pad_r + 3))):
                    ddx = px_i - lx
                    ddy = (py - ly) * 1.28
                    rr = math.hypot(ddx, ddy)
                    if rr > pad_r:
                        continue
                    ang_diff = abs(((math.atan2(ddy, ddx) - notch_ang + math.pi) % (2.0 * math.pi)) - math.pi)
                    if ang_diff < 0.34 and rr > 1.0:
                        continue
                    if rr > pad_r - 1.1:
                        _blend_px(buf, w, h, px_i, py, (36, 74, 34, 255))
                    elif ddy < -1.0:
                        _blend_px(buf, w, h, px_i, py, (112, 184, 68, 255))
                    else:
                        _blend_px(buf, w, h, px_i, py, (78, 148, 52, 255))
            if has_flower:
                # Cute tiny pink/white water-lily blossom
                fx, fy = int(round(lx)), int(round(ly - 1))
                for ox, oy, c in [
                    (-1, 0, (248, 182, 204, 255)),
                    (1, 0, (248, 182, 204, 255)),
                    (0, -1, (255, 224, 236, 255)),
                    (0, 1, (242, 148, 182, 255)),
                    (0, 0, (255, 230, 112, 255)),
                ]:
                    _blend_px(buf, w, h, fx + ox, fy + oy, c)


def main() -> None:
    map_data = json.loads(MAP_JSON.read_text(encoding="utf-8"))
    w = int(map_data.get("width", 52)) * int(map_data.get("tile_size", 16))
    h = int(map_data.get("height", 36)) * int(map_data.get("tile_size", 16))

    u_field = [99.0] * (w * h)
    kind_field = [0] * (w * h)

    _paint_plaza_lobes(u_field, kind_field, w, h, map_data.get("plaza_lobes", []))
    for idx, spec in enumerate(map_data.get("paths", [])):
        if spec.get("style") in ("dirt_main", "footpath"):
            _paint_ribbon_path(u_field, kind_field, w, h, idx, spec)

    buf = _shade_fields_to_rgba(u_field, kind_field, w, h)
    # Paint biome grounds underneath paths/ponds by compositing biome base beneath buf
    biome_buf = [0] * (w * h * 4)
    _paint_biome_grounds(biome_buf, w, h, map_data)
    biome_im = Image.frombytes("RGBA", (w, h), bytes(biome_buf))
    _paint_ponds(buf, w, h, map_data.get("ponds", []))
    _paint_stone_trails(buf, w, h, map_data.get("paths", []))

    paths_im = Image.frombytes("RGBA", (w, h), bytes(buf))
    overlay = Image.alpha_composite(biome_im, paths_im)
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    overlay.save(OUT_PATH)
    print(f"Saved paths overlay: {OUT_PATH} {overlay.size}")

    # Render preview over meadow grass + markers for nests & outer landmarks
    meadow = Image.open(MEADOW_TILE).convert("RGBA")
    prev = Image.new("RGBA", (w, h), (103, 168, 56, 255))
    for gy in range(0, h, meadow.height):
        for gx in range(0, w, meadow.width):
            prev.paste(meadow, (gx, gy))
    prev = Image.alpha_composite(prev, overlay)

    draw = ImageDraw.Draw(prev)
    for nd in map_data.get("nests", []):
        nx, ny = int(nd["x"]), int(nd["y"])
        draw.ellipse((nx - 6, ny - 6, nx + 6, ny + 6), fill=(240, 120, 60, 230), outline=(40, 20, 10, 255))
    for lm in map_data.get("landmarks", []):
        lx, ly = int(lm["x"]), int(lm["y"])
        draw.ellipse((lx - 6, ly - 6, lx + 6, ly + 6), fill=(96, 206, 255, 235), outline=(24, 44, 68, 255))
    PREVIEW_PATH.parent.mkdir(parents=True, exist_ok=True)
    prev.save(PREVIEW_PATH)
    print(f"Saved paths preview: {PREVIEW_PATH} {prev.size}")


if __name__ == "__main__":
    main()
