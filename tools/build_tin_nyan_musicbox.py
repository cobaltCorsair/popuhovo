#!/usr/bin/env python3
"""Synthesize the gentle clockwork 'Tin-Nyan' (Тинь-нянь) music-box waltz loop for Popuhovo."""

from __future__ import annotations

import array
import math
import struct
import wave
from pathlib import Path

SR = 22050
OUT_PATH = Path("/Users/anakizilova/Downloads/Development/puff_pixel/assets/original/audio/music_box_tin_nyan.wav")


def midi_to_hz(midi: float) -> float:
    return 440.0 * (2.0 ** ((midi - 69.0) / 12.0))


def add_tine_note(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midi: float,
    dur_s: float,
    vel: float = 0.24,
    pan: float = 0.0,
) -> None:
    """Delicate plucked brass music-box tine with tiny wooden soundbox warmth."""
    freq = midi_to_hz(midi)
    i0 = int(round(start_s * SR))
    n_len = int(round(dur_s * SR))
    total = len(buf_l)
    pan_l = math.cos((pan + 1.0) * math.pi * 0.25)
    pan_r = math.sin((pan + 1.0) * math.pi * 0.25)
    w1 = math.tau * freq / SR
    w2 = w1 * 2.0008
    w3 = w1 * 3.0035
    w4 = w1 * 4.009
    atk_n = max(1, int(0.004 * SR))
    inv_sr = 1.0 / SR
    decay_rate = 1.85 / max(0.55, dur_s * 0.52)

    for k in range(n_len):
        idx = (i0 + k) % total
        t = k * inv_sr
        env_atk = (k / atk_n) if k < atk_n else 1.0
        tail = 1.0 - (k / n_len) ** 3
        env = env_atk * math.exp(-t * decay_rate) * tail
        if env < 1e-4:
            continue
        # Crisp bell-tine shimmer on the pluck that settles into pure crystal sine
        h2 = 0.20 * math.exp(-t * 3.8) * math.sin(w2 * k)
        h3 = 0.075 * math.exp(-t * 9.5) * math.sin(w3 * k)
        h4 = 0.032 * math.exp(-t * 14.0) * math.sin(w4 * k)
        val = vel * env * (0.76 * math.sin(w1 * k) + h2 + h3 + h4)
        buf_l[idx] += val * pan_l
        buf_r[idx] += val * pan_r


def add_celesta_double(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midi: float,
    dur_s: float,
    vel: float = 0.11,
    pan: float = 0.0,
) -> None:
    """Soft felt-mallet celesta glow reinforcing accents of the lullaby."""
    freq = midi_to_hz(midi)
    i0 = int(round(start_s * SR))
    n_len = int(round(dur_s * SR))
    total = len(buf_l)
    pan_l = math.cos((pan + 1.0) * math.pi * 0.25)
    pan_r = math.sin((pan + 1.0) * math.pi * 0.25)
    w1 = math.tau * freq / SR
    w2 = w1 * 2.0
    atk_n = max(1, int(0.014 * SR))
    inv_sr = 1.0 / SR

    for k in range(n_len):
        idx = (i0 + k) % total
        t = k * inv_sr
        env = ((k / atk_n) if k < atk_n else 1.0) * math.exp(-t * 1.9) * (1.0 - (k / n_len) ** 2)
        if env < 1e-4:
            continue
        val = vel * env * (0.88 * math.sin(w1 * k) + 0.12 * math.exp(-t * 5.0) * math.sin(w2 * k))
        buf_l[idx] += val * pan_l
        buf_r[idx] += val * pan_r


def add_box_bass(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midi: float,
    dur_s: float,
    vel: float = 0.12,
    pan: float = -0.14,
) -> None:
    """Warm lower-comb harp/music-box accompaniment note."""
    freq = midi_to_hz(midi)
    i0 = int(round(start_s * SR))
    n_len = int(round(dur_s * SR))
    total = len(buf_l)
    pan_l = math.cos((pan + 1.0) * math.pi * 0.25)
    pan_r = math.sin((pan + 1.0) * math.pi * 0.25)
    w1 = math.tau * freq / SR
    w2 = w1 * 2.001
    atk_n = max(1, int(0.010 * SR))
    inv_sr = 1.0 / SR

    for k in range(n_len):
        idx = (i0 + k) % total
        t = k * inv_sr
        env = ((k / atk_n) if k < atk_n else 1.0) * math.exp(-t * 2.3) * (1.0 - (k / n_len) ** 2)
        if env < 1e-4:
            continue
        val = vel * env * (0.85 * math.sin(w1 * k) + 0.15 * math.exp(-t * 4.2) * math.sin(w2 * k))
        buf_l[idx] += val * pan_l
        buf_r[idx] += val * pan_r


def add_tiny_tick(buf_l: array.array, buf_r: array.array, start_s: float, vel: float = 0.012) -> None:
    """Subtle antique wooden clockwork whisper on the downbeat."""
    i0 = int(round(start_s * SR))
    n_len = int(0.014 * SR)
    total = len(buf_l)
    for k in range(n_len):
        idx = (i0 + k) % total
        p = k / max(1, n_len - 1)
        env = (1.0 - p) ** 2.6
        val = vel * env * math.sin(math.tau * (1650.0 - 950.0 * p) * k / SR)
        buf_l[idx] += val * 0.72
        buf_r[idx] += val * 0.72


def apply_loop_reverb_and_normalize(
    buf_l: array.array,
    buf_r: array.array,
    target_peak: float = 0.58,
) -> tuple[array.array, array.array]:
    n = len(buf_l)
    out_l = array.array("d", buf_l)
    out_r = array.array("d", buf_r)
    # Circular stereo room reflections so the reverb wraps seamlessly across the loop boundary
    taps = [
        (int(0.071 * SR), 0.19, 0.09),
        (int(0.149 * SR), 0.13, 0.17),
        (int(0.241 * SR), 0.10, 0.12),
        (int(0.367 * SR), 0.07, 0.08),
    ]
    for d_samples, g_same, g_cross in taps:
        for i in range(n):
            src_i = (i - d_samples) % n
            out_l[i] += buf_l[src_i] * g_same + buf_r[src_i] * g_cross
            out_r[i] += buf_r[src_i] * g_same + buf_l[src_i] * g_cross

    # Gentle warm wooden-box lowpass (keeps sparkle while avoiding harshness)
    alpha = 0.62
    prev_l = out_l[-1]
    prev_r = out_r[-1]
    for i in range(n):
        prev_l = prev_l + alpha * (out_l[i] - prev_l)
        prev_r = prev_r + alpha * (out_r[i] - prev_r)
        out_l[i] = prev_l
        out_r[i] = prev_r

    peak = max(max(abs(x) for x in out_l), max(abs(x) for x in out_r), 1e-6)
    scale = target_peak / peak
    for i in range(n):
        out_l[i] *= scale
        out_r[i] *= scale
    return out_l, out_r


def save_stereo_wav(path: Path, buf_l: array.array, buf_r: array.array) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    pcm = bytearray()
    for l_v, r_v in zip(buf_l, buf_r):
        li = max(-32767, min(32767, int(l_v * 32767.0)))
        ri = max(-32767, min(32767, int(r_v * 32767.0)))
        pcm.extend(struct.pack("<hh", li, ri))
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(bytes(pcm))
    print(f"Saved {path.name}: {len(buf_l)/SR:.2f}s stereo WAV ({path.stat().st_size // 1024} KB)")


def build_tin_nyan_musicbox() -> None:
    # 16 bars of gentle 3/4 fairytale waltz at 108 BPM (~26.67s seamless loop)
    beat = 60.0 / 108.0   # ~0.5556s per beat
    bar = beat * 3.0      # ~1.6667s per bar
    bars = 16
    total_s = bars * bar  # 26.6667s
    n = int(round(total_s * SR))
    bl = array.array("d", [0.0]) * n
    br = array.array("d", [0.0]) * n

    # Warm G-major waltz harmony across 16 bars
    # G=55, B=59, D=62 | Em=52, G=55, B=59 | C=48, E=52, G=55 | D7=50, F#=54, A=57, C=60
    chords = [
        [55, 62, 67],  # 0: G
        [55, 62, 67],  # 1: G
        [57, 64, 69],  # 2: Am (soft turn for «тиня-ни-нинь»)
        [50, 57, 62],  # 3: D -> G
        [52, 59, 64],  # 4: Em
        [50, 54, 62],  # 5: D/F#
        [48, 55, 60],  # 6: C
        [50, 57, 60],  # 7: D7
        [55, 62, 67],  # 8: G (high music-box sparkle)
        [52, 59, 64],  # 9: Em
        [48, 55, 60],  # 10: C
        [55, 59, 62],  # 11: G/B
        [48, 55, 60],  # 12: C («Тинь-нянь...»)
        [55, 62, 67],  # 13: G
        [50, 57, 60],  # 14: D7
        [55, 62, 67],  # 15: G home
    ]

    for b in range(bars):
        ch = chords[b]
        t0 = b * bar
        # Soft antique clockwork tick on beat 1 (very quiet)
        add_tiny_tick(bl, br, t0, vel=0.010)
        # Music-box lower-comb waltz: oom - ting - ting
        add_box_bass(bl, br, t0 + 0.0 * beat, ch[0], beat * 2.9, vel=0.14, pan=-0.22)
        add_box_bass(bl, br, t0 + 1.0 * beat, ch[1], beat * 2.0, vel=0.09, pan=0.14)
        add_box_bass(bl, br, t0 + 2.0 * beat, ch[2], beat * 1.8, vel=0.085, pan=0.22)

    # «Тинь, тинь ня-ни-нинь, мух-мух, пух-пух!» melody in bright music-box register
    # Tuple: (beat_pos, midi, dur_beats, vel, accent_celesta)
    melody = [
        # Bars 0..3: «Тинь... тинь ня-ни-нинь...» (G major: D6=86, B5=83, E6=88, A5=81, C6=84, G5=79, D5=74)
        (0.0, 86, 2.6, 0.25, True),   (2.0, 83, 1.8, 0.22, False),
        (3.0, 86, 1.5, 0.24, True),   (4.0, 88, 1.4, 0.23, False), (4.5, 86, 1.4, 0.21, False), (5.0, 83, 2.0, 0.22, False),
        (6.0, 81, 1.5, 0.23, True),   (7.0, 83, 1.3, 0.21, False), (7.5, 84, 1.3, 0.21, False), (8.0, 83, 2.0, 0.22, False),
        (9.0, 79, 2.6, 0.24, True),   (11.0, 74, 2.0, 0.19, False),

        # Bars 4..7: «мух-мух... пух-пух...» (tender swaying answer)
        (12.0, 76, 1.8, 0.22, True),  (13.0, 79, 1.8, 0.21, False), (14.0, 83, 2.2, 0.23, False),
        (15.0, 81, 1.8, 0.22, True),  (16.0, 78, 1.8, 0.20, False), (17.0, 74, 2.2, 0.19, False),
        (18.0, 79, 1.4, 0.21, False), (19.0, 81, 1.4, 0.21, False), (19.5, 83, 1.6, 0.22, False), (20.0, 86, 2.2, 0.24, True),
        (21.0, 81, 3.4, 0.23, True),

        # Bars 8..11: «Динь, тинь нянининь, мухмух, пухпух!» (sparkling upper-octave chimes)
        (24.0, 91, 2.0, 0.22, True),  (25.0, 90, 1.5, 0.20, False), (26.0, 86, 2.0, 0.22, False),
        (27.0, 88, 1.8, 0.22, True),  (28.0, 86, 1.5, 0.20, False), (29.0, 83, 2.0, 0.21, False),
        (30.0, 84, 1.5, 0.22, True),  (31.0, 88, 1.4, 0.21, False), (31.5, 86, 1.4, 0.20, False), (32.0, 84, 1.8, 0.21, False),
        (33.0, 83, 1.8, 0.22, True),  (34.0, 81, 1.5, 0.20, False), (35.0, 79, 2.2, 0.22, False),

        # Bars 12..15: «Тинь-нянь... мух-мух...» (warm lullaby cadence home to G major)
        (36.0, 84, 2.2, 0.23, True),  (37.5, 83, 1.6, 0.20, False), (38.0, 81, 2.0, 0.21, False),
        (39.0, 83, 2.0, 0.23, True),  (40.0, 86, 2.0, 0.23, False), (41.0, 79, 2.0, 0.20, False),
        (42.0, 81, 1.8, 0.22, True),  (43.0, 78, 1.6, 0.19, False), (44.0, 76, 1.8, 0.19, False),
        (45.0, 79, 4.0, 0.24, True),  (46.0, 83, 3.0, 0.17, False), (47.0, 86, 2.4, 0.14, False),
    ]

    for b_pos, midi, d_b, vel, accent in melody:
        pan = 0.24 * math.sin(b_pos * 0.43)
        t_s = b_pos * beat
        d_s = max(0.65, d_b * beat * 1.45)
        add_tine_note(bl, br, t_s, midi, d_s, vel=vel, pan=pan)
        if accent:
            add_celesta_double(bl, br, t_s + 0.008, midi - 12, d_s * 0.9, vel=vel * 0.42, pan=-pan * 0.5)

    # Final tiny fairy bell glint before looping back to bar 0
    add_tine_note(bl, br, 47.5 * beat, 91, 1.2, vel=0.10, pan=0.28)

    bl, br = apply_loop_reverb_and_normalize(bl, br, target_peak=0.58)
    save_stereo_wav(OUT_PATH, bl, br)


if __name__ == "__main__":
    build_tin_nyan_musicbox()
