#!/usr/bin/env python3
"""Synthesize gentle, unobtrusive fairytale felt-piano & celesta ambient loops for Popuhovo."""

from __future__ import annotations

import array
import math
import struct
import wave
from pathlib import Path

SR = 22050
OUT_DIR = Path("/Users/anakizilova/Downloads/Development/puff_pixel/assets/original/audio")


def midi_to_hz(midi: float) -> float:
    return 440.0 * (2.0 ** ((midi - 69.0) / 12.0))


def add_felt_piano_note(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midi: float,
    dur_s: float,
    vel: float = 0.28,
    pan: float = 0.0,
) -> None:
    """Warm felt-piano tone with gentle hammer attack, muted highs & smooth tail."""
    freq = midi_to_hz(midi)
    i0 = int(start_s * SR)
    n_len = int(dur_s * SR)
    total = len(buf_l)
    pan_l = math.cos((pan + 1.0) * math.pi * 0.25)
    pan_r = math.sin((pan + 1.0) * math.pi * 0.25)
    w1 = math.tau * freq / SR
    w2 = w1 * 2.001  # tiny warm detune
    w3 = w1 * 3.002
    atk_n = max(1, int(0.032 * SR))
    inv_sr = 1.0 / SR

    for k in range(n_len):
        idx = (i0 + k) % total
        t = k * inv_sr
        env_atk = (k / atk_n) if k < atk_n else 1.0
        env = env_atk * math.exp(-t * (2.6 / max(0.8, dur_s * 0.55))) * (1.0 - (k / n_len) ** 3)
        if env < 1e-4:
            continue
        # Soft felt timbre: strong fundamental, gentle 2nd harmonic, tiny 3rd on attack
        h3 = 0.06 * math.exp(-t * 4.5) * math.sin(w3 * k)
        val = vel * env * (0.78 * math.sin(w1 * k) + 0.17 * math.sin(w2 * k) + h3)
        buf_l[idx] += val * pan_l
        buf_r[idx] += val * pan_r


def add_harp_note(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midi: float,
    dur_s: float,
    vel: float = 0.16,
    pan: float = 0.0,
) -> None:
    freq = midi_to_hz(midi)
    i0 = int(start_s * SR)
    n_len = int(dur_s * SR)
    total = len(buf_l)
    pan_l = math.cos((pan + 1.0) * math.pi * 0.25)
    pan_r = math.sin((pan + 1.0) * math.pi * 0.25)
    w1 = math.tau * freq / SR
    w2 = w1 * 2.0
    atk_n = max(1, int(0.018 * SR))
    inv_sr = 1.0 / SR

    for k in range(n_len):
        idx = (i0 + k) % total
        t = k * inv_sr
        env = ((k / atk_n) if k < atk_n else 1.0) * math.exp(-t * 2.4) * (1.0 - (k / n_len) ** 2)
        val = vel * env * (0.86 * math.sin(w1 * k) + 0.14 * math.exp(-t * 5.0) * math.sin(w2 * k))
        buf_l[idx] += val * pan_l
        buf_r[idx] += val * pan_r


def add_musicbox_note(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midi: float,
    dur_s: float,
    vel: float = 0.18,
    pan: float = 0.0,
) -> None:
    """Delicate soft celesta / glass-bell chime with zero harsh metallic partials."""
    freq = midi_to_hz(midi)
    i0 = int(start_s * SR)
    n_len = int(dur_s * SR)
    total = len(buf_l)
    pan_l = math.cos((pan + 1.0) * math.pi * 0.25)
    pan_r = math.sin((pan + 1.0) * math.pi * 0.25)
    w1 = math.tau * freq / SR
    w2 = w1 * 2.0
    atk_n = max(1, int(0.012 * SR))
    inv_sr = 1.0 / SR

    for k in range(n_len):
        idx = (i0 + k) % total
        t = k * inv_sr
        env = ((k / atk_n) if k < atk_n else 1.0) * math.exp(-t * 2.1) * (1.0 - (k / n_len) ** 2)
        val = vel * env * (0.90 * math.sin(w1 * k) + 0.10 * math.exp(-t * 6.0) * math.sin(w2 * k))
        buf_l[idx] += val * pan_l
        buf_r[idx] += val * pan_r


def add_warm_pad(
    buf_l: array.array,
    buf_r: array.array,
    start_s: float,
    midis: list[float],
    dur_s: float,
    amp: float = 0.055,
) -> None:
    i0 = int(start_s * SR)
    n_len = int(dur_s * SR)
    total = len(buf_l)
    ws = [math.tau * midi_to_hz(m) / SR for m in midis]
    det = [1.0, 1.0012, 0.9989, 1.0007]
    for k in range(n_len):
        idx = (i0 + k) % total
        # Smooth half-sine swell so chords breathe gently
        p = k / max(1, n_len - 1)
        env = math.sin(p * math.pi) ** 1.6
        if env < 1e-4:
            continue
        s_l = 0.0
        s_r = 0.0
        for m_i, w in enumerate(ws):
            d = det[m_i % len(det)]
            s_l += math.sin(w * k)
            s_r += math.sin(w * d * k)
        norm = amp * env / max(1, len(ws))
        buf_l[idx] += s_l * norm
        buf_r[idx] += s_r * norm


def apply_gentle_reverb_and_normalize(buf_l: array.array, buf_r: array.array, target_peak: float = 0.48) -> tuple[array.array, array.array]:
    n = len(buf_l)
    out_l = array.array("d", buf_l)
    out_r = array.array("d", buf_r)
    # Multi-tap circular stereo reverb (seamless across loop!)
    taps = [
        (int(0.083 * SR), 0.18, 0.10),
        (int(0.167 * SR), 0.12, 0.16),
        (int(0.281 * SR), 0.10, 0.11),
        (int(0.413 * SR), 0.07, 0.09),
    ]
    for d_samples, g_same, g_cross in taps:
        for i in range(n):
            src_i = (i - d_samples) % n
            out_l[i] += buf_l[src_i] * g_same + buf_r[src_i] * g_cross
            out_r[i] += buf_r[src_i] * g_same + buf_l[src_i] * g_cross

    # Soft one-pole warm lowpass (smooths out any digital brightness)
    alpha = 0.55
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


def build_day_track() -> None:
    # 8 bars in 3/4 waltz-pastoral at 64 BPM (~22.5s doubled into 45.0s variation)
    beat = 60.0 / 64.0  # ~0.9375s per beat
    bar = beat * 3.0    # 2.8125s per bar
    bars = 16
    total_s = bars * bar  # 45.0s seamless loop
    n = int(total_s * SR)
    bl = array.array("d", [0.0]) * n
    br = array.array("d", [0.0]) * n

    # Warm F-major pastoral progression (Fmaj7 - Dm7 - Bbmaj7 - C7sus4)
    chords = [
        [53, 60, 64, 69],  # Fmaj7
        [50, 57, 60, 65],  # Dm7
        [46, 53, 57, 62],  # Bbmaj7
        [48, 55, 60, 65],  # F/C -> C6
        [53, 60, 64, 69],  # Fmaj7
        [55, 62, 65, 69],  # Gm9
        [46, 53, 57, 62],  # Bbmaj7
        [48, 55, 60, 64],  # C6
    ]
    for b in range(bars):
        ch = chords[b % len(chords)]
        t0 = b * bar
        add_warm_pad(bl, br, t0, ch, bar * 1.15, amp=0.085)
        # Gentle waltz-harp arpeggio
        add_harp_note(bl, br, t0 + 0.0 * beat, ch[0] - 12, 3.2, vel=0.14, pan=-0.18)
        add_harp_note(bl, br, t0 + 1.0 * beat, ch[1], 2.4, vel=0.11, pan=0.15)
        add_harp_note(bl, br, t0 + 2.0 * beat, ch[2], 2.2, vel=0.10, pan=-0.10)

    # Airy felt-piano melody with generous rests between phrases
    melody = [
        # Phrase 1 (bars 0..3)
        (0.0, 72, 2.8, 0.24), (1.5, 74, 2.2, 0.21), (2.5, 76, 2.6, 0.23),
        (3.0, 77, 3.4, 0.25), (5.0, 74, 2.5, 0.20),
        (6.0, 72, 2.8, 0.23), (7.5, 69, 2.5, 0.19),
        (9.0, 67, 4.2, 0.21),  # bar 3: breathe!
        # Phrase 2 (bars 4..7)
        (12.0, 72, 2.6, 0.23), (13.5, 76, 2.2, 0.21), (14.5, 79, 2.6, 0.24),
        (15.0, 77, 3.2, 0.23), (17.0, 74, 2.5, 0.19),
        (18.0, 72, 2.8, 0.22), (19.5, 69, 2.4, 0.19), (20.5, 67, 2.4, 0.18),
        (21.0, 65, 4.5, 0.22),
        # Phrase 3 (bars 8..11 - gentler upper octave echo)
        (24.0, 81, 3.0, 0.19), (25.5, 79, 2.5, 0.17),
        (27.0, 77, 3.4, 0.20), (29.0, 74, 2.6, 0.17),
        (30.0, 72, 3.0, 0.18), (32.0, 74, 2.4, 0.17),
        (33.0, 72, 4.5, 0.18),
        # Phrase 4 (bars 12..15 - peaceful cadence home)
        (36.0, 76, 2.8, 0.21), (37.5, 74, 2.4, 0.19),
        (39.0, 72, 3.2, 0.21), (41.0, 69, 2.6, 0.18),
        (42.0, 67, 3.2, 0.19), (44.0, 69, 2.8, 0.18),
        (45.0, 65, 4.8, 0.21),
    ]
    for b_pos, midi, d_b, vel in melody:
        add_felt_piano_note(bl, br, b_pos * beat, midi, d_b * beat, vel=vel, pan=0.08 * math.sin(b_pos))

    bl, br = apply_gentle_reverb_and_normalize(bl, br, target_peak=0.45)
    save_stereo_wav(OUT_DIR / "popuhovo_day_gentle.wav", bl, br)


def build_night_track() -> None:
    # Very quiet dreamy celesta & pad night lullaby (50 BPM, 4/4, 8 bars = 38.4s)
    beat = 60.0 / 50.0  # 1.2s per beat
    bar = beat * 4.0    # 4.8s per bar
    bars = 8
    n = int(bars * bar * SR)
    bl = array.array("d", [0.0]) * n
    br = array.array("d", [0.0]) * n

    chords = [
        [50, 57, 60, 64],  # Dm9
        [46, 53, 57, 60],  # Bbmaj7
        [53, 57, 60, 64],  # Fmaj7
        [48, 55, 57, 62],  # C6
        [50, 57, 60, 65],  # Dm7
        [46, 53, 58, 62],  # Bb6
        [45, 52, 57, 60],  # Am7
        [48, 55, 60, 64],  # Cadd9
    ]
    for b in range(bars):
        ch = chords[b]
        t0 = b * bar
        add_warm_pad(bl, br, t0, ch, bar * 1.25, amp=0.075)
        add_felt_piano_note(bl, br, t0, ch[0] - 12, bar * 0.9, vel=0.14, pan=-0.15)
        add_felt_piano_note(bl, br, t0 + 2.0 * beat, ch[2], bar * 0.7, vel=0.11, pan=0.16)

    # Sparse lullaby music-box drops
    lullaby = [
        (0.5, 76, 3.0, 0.16, -0.20), (2.0, 74, 3.0, 0.14, 0.15),
        (4.5, 72, 3.5, 0.15, -0.10), (6.5, 69, 3.5, 0.13, 0.22),
        (8.5, 72, 3.2, 0.15, -0.15), (10.5, 76, 3.2, 0.14, 0.18),
        (12.5, 74, 4.0, 0.15, 0.0),
        (16.5, 79, 3.0, 0.14, 0.20), (18.5, 76, 3.0, 0.13, -0.18),
        (20.5, 74, 3.4, 0.14, 0.10), (22.5, 72, 3.4, 0.13, -0.14),
        (24.5, 76, 3.2, 0.14, 0.15), (26.5, 72, 3.6, 0.13, -0.12),
        (28.5, 69, 4.5, 0.14, 0.05),
    ]
    for b_pos, midi, d_b, vel, pan in lullaby:
        add_musicbox_note(bl, br, b_pos * beat, midi, d_b * beat, vel=vel, pan=pan)

    bl, br = apply_gentle_reverb_and_normalize(bl, br, target_peak=0.38)
    save_stereo_wav(OUT_DIR / "popuhovo_night_lullaby.wav", bl, br)


def main() -> None:
    build_day_track()
    build_night_track()


if __name__ == "__main__":
    main()
