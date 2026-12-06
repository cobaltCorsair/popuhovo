#!/usr/bin/env python3
"""Generate 8 horizontally seamless 384x216 parallax layers + 64x64 Crystal Shore archway."""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

PROJECT_ROOT = Path("/Users/anakizilova/Downloads/Development/puff_pixel")
PARALLAX_DIR = PROJECT_ROOT / "assets/original/parallax"
ARCH_OUT = PROJECT_ROOT / "assets/placeholder/glade_nest/village/landmark_crystal_arch.png"
CHECK_OUT = Path(
    "/Users/anakizilova/.gemini/antigravity/brain/14569fa4-d16a-4016-aa68-804b13fb0244/scratch/parallax_layers_check.png"
)

W, H = 384, 216
OUTLINE = (42, 22, 14, 255)


def clamp_c(c: tuple[int, int, int], d: int = 0) -> tuple[int, int, int, int]:
    return (
        max(0, min(255, c[0] + d)),
        max(0, min(255, c[1] + d)),
        max(0, min(255, c[2] + d)),
        255,
    )


def lerp_rgb(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int, int]:
    t = max(0.0, min(1.0, t))
    return (
        int(round(a[0] + (b[0] - a[0]) * t)),
        int(round(a[1] + (b[1] - a[1]) * t)),
        int(round(a[2] + (b[2] - a[2]) * t)),
        255,
    )


def wrap_ellipse(d: ImageDraw.ImageDraw, cx: int, cy: int, rx: int, ry: int, fill, outline=None) -> None:
    for ox in (-W, 0, W):
        d.ellipse((cx + ox - rx, cy - ry, cx + ox + rx, cy + ry), fill=fill, outline=outline)


def wrap_rect(d: ImageDraw.ImageDraw, x0: int, y0: int, x1: int, y1: int, fill, outline=None) -> None:
    for ox in (-W, 0, W):
        d.rectangle((x0 + ox, y0, x1 + ox, y1), fill=fill, outline=outline)


def wrap_polygon(d: ImageDraw.ImageDraw, pts: list[tuple[int, int]], fill, outline=None) -> None:
    for ox in (-W, 0, W):
        d.polygon([(x + ox, y) for x, y in pts], fill=fill, outline=outline)


def periodic_wave(x: int, terms: list[tuple[float, int, float]]) -> float:
    ang_base = 2.0 * math.pi * x / float(W)
    return sum(amp * math.sin(freq * ang_base + phase) for amp, freq, phase in terms)


def build_sky() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    px = im.load()
    for y in range(H):
        t = y / float(H - 1)
        if t < 0.55:
            c = lerp_rgb((118, 178, 224), (176, 224, 232), t / 0.55)
        else:
            c = lerp_rgb((176, 224, 232), (252, 234, 186), (t - 0.55) / 0.45)
        for x in range(W):
            dither = 3 if ((x + y) % 4 == 0 and y % 8 > 5) else 0
            px[x, y] = clamp_c(c[:3], dither)
    # Soft distant glowing sun disk (periodic slow-scroll ornament)
    d = ImageDraw.Draw(im)
    wrap_ellipse(d, 284, 52, 18, 18, (255, 246, 206, 255))
    wrap_ellipse(d, 284, 52, 12, 12, (255, 252, 232, 255))
    # Tiny distant fairytale stars near zenith
    for sx, sy in [(32, 16), (118, 24), (206, 12), (344, 28)]:
        px[sx % W, sy] = (255, 252, 232, 255)
    return im


def build_peaks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    def tri(x: float, cycles: int, shift: float) -> float:
        u = ((x * cycles / float(W)) + shift) % 1.0
        return 1.0 - abs(2.0 * u - 1.0)

    for x in range(W):
        p1 = 108.0 - 44.0 * (0.62 * tri(x, 2, 0.12) + 0.38 * tri(x, 3, 0.57))
        p2 = 126.0 - 32.0 * (0.58 * tri(x, 3, 0.35) + 0.42 * tri(x, 5, 0.81))
        top1 = int(round(p1))
        top2 = int(round(p2))
        slope1 = tri(x + 1.0, 2, 0.12) - tri(x - 1.0, 2, 0.12)
        slope2 = tri(x + 1.0, 3, 0.35) - tri(x - 1.0, 3, 0.35)
        for y in range(max(0, min(top1, top2)), H):
            if y >= top2:
                shaded = slope2 < 0.0
                base_a = (96, 114, 160) if shaded else (128, 148, 192)
                c = lerp_rgb(base_a, (152, 170, 206), (y - top2) / max(1.0, float(H - top2)))
                if y == top2:
                    c = (82, 96, 138, 255)
                elif y <= top2 + 7 and top2 < 108:
                    c = lerp_rgb((236, 244, 252), c[:3], (y - top2) / 7.0)
                px[x, y] = c
            elif y >= top1:
                shaded = slope1 < 0.0
                base_a = (132, 148, 190) if shaded else (162, 178, 214)
                c = lerp_rgb(base_a, (186, 200, 226), (y - top1) / max(1.0, float(H - top1)))
                if y == top1:
                    c = (108, 122, 162, 255)
                elif y <= top1 + 8 and top1 < 92:
                    c = lerp_rgb((244, 248, 255), c[:3], (y - top1) / 8.0)
                px[x, y] = c
    return im


def build_clouds() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    clouds = [
        (46, 44, [(0, 0, 22, 10), (-16, 3, 12, 8), (18, 4, 13, 7)]),
        (164, 30, [(0, 0, 18, 8), (-12, 3, 10, 6), (13, 3, 11, 6)]),
        (268, 56, [(0, 0, 24, 11), (-18, 4, 14, 8), (18, 3, 14, 8)]),
        (348, 36, [(0, 0, 16, 8), (-11, 2, 10, 6), (12, 3, 10, 6)]),
    ]
    for bx, by, puffs in clouds:
        for px_off, py_off, rx, ry in puffs:
            wrap_ellipse(d, bx + px_off, by + py_off + 2, rx, ry, (214, 224, 236, 255))
        for px_off, py_off, rx, ry in puffs:
            wrap_ellipse(d, bx + px_off, by + py_off, rx, ry, (254, 250, 240, 255))
        wrap_ellipse(d, bx, by - 2, puffs[0][2] - 4, puffs[0][3] - 3, (255, 255, 252, 255))
    return im


def build_hills() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    d = ImageDraw.Draw(im)
    for x in range(W):
        top = int(round(132.0 + periodic_wave(x, [(11.0, 1, 0.3), (6.0, 2, 1.7), (3.0, 4, 0.8)])))
        for y in range(top, H):
            t = (y - top) / max(1.0, float(H - top))
            c = lerp_rgb((108, 164, 96), (72, 124, 78), t)
            if y == top:
                c = (68, 114, 58, 255)
            elif y <= top + 2:
                c = (134, 188, 112, 255)
            px[x, y] = c
    # Distant tiny Popuhovo pine silhouettes & woven dome roofs perched on hill crest
    rng = random.Random(42)
    for hx in range(18, W, 38):
        hy = int(round(132.0 + periodic_wave(hx, [(11.0, 1, 0.3), (6.0, 2, 1.7), (3.0, 4, 0.8)])))
        if (hx // 38) % 3 == 1:
            # Tiny fairytale dome hut silhouette on distant hill
            wrap_rect(d, hx - 5, hy - 7, hx + 5, hy + 1, (192, 146, 86, 255), outline=(66, 94, 56, 255))
            wrap_ellipse(d, hx, hy - 8, 7, 5, (108, 148, 64, 255), outline=(66, 94, 56, 255))
            wrap_rect(d, hx - 1, hy - 3, hx + 1, hy, (250, 224, 134, 255))
        else:
            th = rng.randint(10, 15)
            wrap_polygon(d, [(hx, hy - th), (hx - 5, hy + 1), (hx + 5, hy + 1)], (72, 122, 68, 255))
            wrap_polygon(d, [(hx, hy - th - 4), (hx - 4, hy - 5), (hx + 4, hy - 5)], (90, 142, 78, 255))
    return im


def build_trees() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    d = ImageDraw.Draw(im)
    # Continuous lush treeline base y=156..216
    for x in range(W):
        top = int(round(154.0 + periodic_wave(x, [(5.0, 2, 0.9), (3.0, 5, 2.2)])))
        for y in range(top, H):
            px[x, y] = lerp_rgb((66, 128, 62), (46, 92, 52), (y - top) / max(1.0, float(H - top)))
    # Distinct birch, oak & blossom tree silhouettes wrapped seamlessly across width
    specs = [
        (24, "oak", 1.0), (74, "birch", 0.95), (122, "pine", 1.1), (168, "blossom", 0.92),
        (216, "oak", 1.05), (264, "birch", 1.0), (312, "pine", 1.05), (356, "blossom", 0.96),
    ]
    for tx, kind, _sc in specs:
        if kind == "pine":
            wrap_rect(d, tx - 3, 150, tx + 3, 210, (98, 62, 34, 255), outline=OUTLINE)
            for _tier, tw, ty in [(0, 16, 138), (1, 13, 121), (2, 9, 105)]:
                wrap_polygon(d, [(tx, ty), (tx - tw, ty + 20), (tx + tw, ty + 20)], (48, 102, 58, 255), outline=OUTLINE)
                wrap_polygon(d, [(tx, ty + 2), (tx - tw + 4, ty + 16), (tx + tw - 4, ty + 16)], (74, 134, 72, 255))
        elif kind == "birch":
            wrap_rect(d, tx - 3, 126, tx + 3, 210, (226, 216, 200, 255), outline=OUTLINE)
            for by in (138, 152, 166):
                wrap_rect(d, tx - 2, by, tx + 1, by + 2, (98, 86, 76, 255))
            wrap_ellipse(d, tx - 8, 124, 12, 10, (74, 138, 56, 255), outline=OUTLINE)
            wrap_ellipse(d, tx + 8, 122, 12, 10, (74, 138, 56, 255), outline=OUTLINE)
            wrap_ellipse(d, tx, 114, 14, 12, (92, 158, 64, 255), outline=OUTLINE)
            wrap_ellipse(d, tx - 6, 118, 9, 8, (124, 186, 78, 255))
            wrap_ellipse(d, tx + 6, 114, 9, 8, (142, 198, 88, 255))
        elif kind == "blossom":
            wrap_rect(d, tx - 3, 132, tx + 3, 210, (106, 66, 36, 255), outline=OUTLINE)
            wrap_ellipse(d, tx - 8, 126, 11, 9, (218, 136, 166, 255), outline=OUTLINE)
            wrap_ellipse(d, tx + 8, 125, 11, 9, (218, 136, 166, 255), outline=OUTLINE)
            wrap_ellipse(d, tx, 117, 13, 11, (234, 154, 182, 255), outline=OUTLINE)
            wrap_ellipse(d, tx - 5, 118, 8, 7, (248, 186, 206, 255))
            wrap_ellipse(d, tx + 5, 116, 8, 7, (250, 196, 214, 255))
        else:
            wrap_rect(d, tx - 4, 130, tx + 4, 210, (108, 66, 34, 255), outline=OUTLINE)
            wrap_ellipse(d, tx - 10, 123, 13, 11, (54, 110, 48, 255), outline=OUTLINE)
            wrap_ellipse(d, tx + 10, 122, 13, 11, (54, 110, 48, 255), outline=OUTLINE)
            wrap_ellipse(d, tx, 113, 16, 13, (64, 126, 54, 255), outline=OUTLINE)
            wrap_ellipse(d, tx - 8, 117, 10, 8, (92, 156, 66, 255))
            wrap_ellipse(d, tx + 7, 112, 10, 9, (110, 174, 76, 255))
    # Fluffy low berry bushes tucked between trunks along the horizon grass line
    for bx in (46, 98, 146, 194, 240, 290, 334, 376):
        wrap_ellipse(d, bx, 166, 12, 8, (54, 114, 50, 255), outline=OUTLINE)
        wrap_ellipse(d, bx - 4, 163, 7, 5, (84, 148, 64, 255))
        wrap_rect(d, bx - 2, 162, bx - 1, 163, (238, 92, 118, 255))
        wrap_rect(d, bx + 3, 164, bx + 4, 165, (110, 168, 242, 255))
    return im


def build_ground() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    d = ImageDraw.Draw(im)
    rng = random.Random(77)

    for x in range(W):
        top = int(round(166.0 + periodic_wave(x, [(2.0, 2, 0.4), (1.0, 6, 1.1)])))
        dirt_top = top + 11 + int(round(periodic_wave(x, [(1.5, 3, 0.8)])))
        for y in range(top, H):
            if y == top:
                px[x, y] = (46, 86, 34, 255)
            elif y < top + 4:
                px[x, y] = (132, 192, 68, 255) if (x % 5 != 0) else (154, 212, 82, 255)
            elif y < dirt_top:
                px[x, y] = (92, 156, 56, 255) if ((x + y) % 7 != 0) else (76, 134, 48, 255)
            elif y == dirt_top:
                px[x, y] = (72, 46, 26, 255)
            else:
                depth = (y - dirt_top) / max(1.0, float(H - dirt_top))
                c = lerp_rgb((142, 92, 52), (96, 58, 34), depth)
                pebble = ((x * 29 + y * 17) % 37 == 0)
                if pebble:
                    c = clamp_c(c[:3], 18)
                px[x, y] = c

    # Small clover grass blades, tiny trail flowers & mossy stepping stones along grass crest
    for gx in range(8, W, 16):
        gy = int(round(166.0 + periodic_wave(gx, [(2.0, 2, 0.4)])))
        wrap_rect(d, gx, gy - 3, gx + 1, gy, (112, 174, 62, 255))
        wrap_rect(d, gx + 3, gy - 2, gx + 4, gy, (94, 154, 52, 255))
        if (gx // 16) % 3 == 0:
            fc = (248, 226, 118, 255) if (gx % 32 == 8) else (244, 174, 196, 255)
            wrap_rect(d, gx + 6, gy - 3, gx + 8, gy - 1, fc)
        if (gx // 16) % 4 == 2:
            wrap_ellipse(d, gx + 8, gy + 16, 5, 3, (154, 152, 146, 255), outline=(88, 82, 74, 255))
    return im


def build_hanging_canopy() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Irregular clustered oak leaves & hanging ivy garlands attached strictly to top edge (y=0..56)
    clusters = [
        (16, 24, 16), (48, 18, 20), (86, 28, 18), (124, 16, 22),
        (162, 26, 17), (198, 18, 24), (242, 24, 18), (282, 16, 21),
        (322, 28, 17), (358, 19, 22),
    ]
    for cx, drop, rx in clusters:
        wrap_ellipse(d, cx, drop // 2 - 2, rx, drop // 2 + 5, (32, 72, 34, 255), outline=OUTLINE)
        wrap_ellipse(d, cx - 5, drop // 2 - 5, rx - 4, drop // 2 + 2, (48, 102, 46, 255))
        wrap_ellipse(d, cx + 4, drop // 2 - 8, rx - 6, drop // 2, (70, 128, 54, 255))
        if cx in (86, 162, 242, 322):
            vy = drop + 12
            wrap_rect(d, cx + 3, 6, cx + 4, vy, (46, 94, 42, 255))
            wrap_ellipse(d, cx + 4, vy, 3, 2, (112, 172, 68, 255))
            wrap_rect(d, cx + 2, vy - 7, cx + 3, vy - 5, (252, 224, 152, 255))
    return im


def build_trunks() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    d = ImageDraw.Draw(im)
    # Single foreground tree trunk per 384 px strip running off BOTH top & bottom edges (y=0..216)
    tx = 192
    half_w = 11
    for y in range(H):
        wobble = int(round(1.5 * math.sin(2.0 * math.pi * y / float(H))))
        x0 = tx - half_w + wobble
        x1 = tx + half_w + wobble
        for x in range(x0, x1 + 1):
            rel = (x - x0) / float(x1 - x0)
            if x == x0 or x == x1:
                px[x, y] = OUTLINE
            elif rel < 0.25:
                px[x, y] = (128, 82, 46, 255)
            elif rel < 0.72:
                bark = -10 if ((x + y // 3) % 7 == 0) else 0
                px[x, y] = clamp_c((98, 60, 32), bark)
            else:
                px[x, y] = (68, 40, 20, 255)
    # Trailing dark mossy vine touching edge vertically on the trunk
    for y in range(28, 186, 12):
        wrap_ellipse(d, tx - 5, y, 4, 2, (74, 122, 48, 255))
    return im


def build_archway() -> Image.Image:
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Stone plinth & mossy base pads
    d.rectangle((10, 52, 54, 61), fill=(138, 140, 146, 255), outline=OUTLINE)
    d.rectangle((14, 54, 50, 59), fill=(166, 168, 174, 255))
    # Shimmering aqua crystal portal glow inside arch
    d.pieslice((16, 14, 48, 46), 180, 360, fill=(116, 224, 232, 180))
    d.rectangle((18, 28, 46, 54), fill=(128, 234, 240, 170))
    d.ellipse((24, 24, 40, 48), fill=(214, 252, 255, 200))
    # Carved oak arch frame left & right pillars + top arch
    d.rectangle((12, 26, 19, 54), fill=(122, 74, 36, 255), outline=OUTLINE)
    d.rectangle((45, 26, 52, 54), fill=(122, 74, 36, 255), outline=OUTLINE)
    d.arc((12, 8, 52, 48), 180, 360, fill=(138, 86, 42, 255), width=7)
    d.arc((11, 7, 53, 49), 180, 360, fill=OUTLINE, width=2)
    d.arc((18, 14, 46, 42), 180, 360, fill=OUTLINE, width=1)
    # Glowing crystal gem at keystone peak + moss accents
    d.polygon([(32, 3), (37, 10), (32, 16), (27, 10)], fill=(128, 242, 248, 255), outline=OUTLINE)
    d.point((31, 8), fill=(255, 255, 255, 255))
    d.ellipse((12, 18, 20, 24), fill=(92, 148, 54, 255), outline=OUTLINE)
    d.ellipse((44, 18, 52, 24), fill=(92, 148, 54, 255), outline=OUTLINE)
    # Little directional feather/crystal signpost arrow plaque
    d.ellipse((20, 48, 44, 56), fill=(182, 146, 98, 255), outline=OUTLINE)
    return im


def main() -> None:
    PARALLAX_DIR.mkdir(parents=True, exist_ok=True)
    ARCH_OUT.parent.mkdir(parents=True, exist_ok=True)
    layers = [
        ("layer_0_sky.png", build_sky()),
        ("layer_1_peaks.png", build_peaks()),
        ("layer_2_clouds.png", build_clouds()),
        ("layer_3_hills.png", build_hills()),
        ("layer_4_trees.png", build_trees()),
        ("layer_5_ground.png", build_ground()),
        ("layer_6_canopy.png", build_hanging_canopy()),
        ("layer_7_trunks.png", build_trunks()),
    ]
    comp = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    sheet = Image.new("RGBA", (W * 2 + 12, H * 5 + 24), (20, 14, 12, 255))
    for i, (fname, img) in enumerate(layers):
        p = PARALLAX_DIR / fname
        img.save(p)
        print(f"Saved {p} ({img.size})")
        comp.alpha_composite(img, (0, 0))
        col = i % 2
        row = i // 2
        sheet.alpha_composite(img, (4 + col * (W + 4), 4 + row * (H + 4)))

    arch = build_archway()
    arch.save(ARCH_OUT)
    print(f"Saved archway {ARCH_OUT} ({arch.size})")

    # Bottom row of contact sheet: composited full parallax scene + archway zoom
    sheet.alpha_composite(comp, (4, 4 + 4 * (H + 4)))
    arch_2x = arch.resize((128, 128), Image.Resampling.NEAREST)
    sheet.alpha_composite(arch_2x, (4 + W + 24, 4 + 4 * (H + 4) + 20))
    CHECK_OUT.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(CHECK_OUT)
    print(f"Saved preview {CHECK_OUT}")


if __name__ == "__main__":
    main()
