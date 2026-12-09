#!/usr/bin/env python3
"""Membuat suara rana PLACEHOLDER untuk 4 kamera gratis (K-030, K-034).

Disintesis sendiri (klik dari derau berfilter + nada pendek), bukan rekaman
dan bukan unduhan. Mengisi slot `shutterSound` di data/cameras.json sampai
rekaman sendiri tersedia (kartu Rekam suara). Pustaka standar saja, seed
tetap, jadi hasilnya sama setiap dijalankan.

Pakai (dari app/): python3 tool/make_shutter_sounds.py
Hasil: assets/cameras/<id>/shutter.wav (mono, 22.050 Hz, 16-bit).
"""

import math
import os
import random
import struct
import wave

SR = 22050
APP = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def click(rng, length_s, cutoff_hz, decay, gain=1.0, tone_hz=0.0, tone_mix=0.0):
    """Satu klik: derau low-pass dengan peluruhan eksponensial, bisa ditambah
    nada pendek (badan plastik/logam)."""
    n = int(SR * length_s)
    out = []
    lp = 0.0
    alpha = 1.0 - math.exp(-2.0 * math.pi * cutoff_hz / SR)
    for i in range(n):
        t = i / SR
        lp += alpha * (rng.uniform(-1, 1) - lp)
        env = math.exp(-t * decay)
        tone = math.sin(2 * math.pi * tone_hz * t) if tone_hz else 0.0
        out.append(gain * env * ((1 - tone_mix) * lp * 3.0 + tone_mix * tone))
    return out


def ratchet(rng, length_s, teeth, cutoff_hz):
    """Gulungan film: deretan klik kecil berjarak sama."""
    n = int(SR * length_s)
    out = [0.0] * n
    step = n // teeth
    for k in range(teeth):
        c = click(rng, 0.012, cutoff_hz, 380, gain=0.35)
        for i, v in enumerate(c):
            if k * step + i < n:
                out[k * step + i] += v
    return out


def mix(total_s, parts):
    buf = [0.0] * int(SR * total_s)
    for start_s, samples in parts:
        s0 = int(SR * start_s)
        for i, v in enumerate(samples):
            if s0 + i < len(buf):
                buf[s0 + i] += v
    return buf


def sounds():
    rng = random.Random(20261209)
    return {
        # Kamera saku digital: "klik-klak" ringan dan cepat.
        "saku-35": mix(0.20, [
            (0.000, click(rng, 0.05, 6500, 140, tone_hz=2400, tone_mix=0.15)),
            (0.065, click(rng, 0.06, 5200, 120, gain=0.8)),
        ]),
        # Kamera plastik pop: "cebok" bulat bernada rendah.
        "kotak-pos": mix(0.22, [
            (0.000, click(rng, 0.10, 2600, 55, tone_hz=420, tone_mix=0.45)),
            (0.050, click(rng, 0.05, 3800, 110, gain=0.5)),
        ]),
        # Kamera tua mekanis: "ka-cek" berat lalu gulung film.
        "koran": mix(0.55, [
            (0.000, click(rng, 0.07, 4200, 70, gain=1.0, tone_hz=900, tone_mix=0.2)),
            (0.080, click(rng, 0.08, 3000, 60, gain=0.9)),
            (0.230, ratchet(rng, 0.28, 9, 5000)),
        ]),
        # Kamera pastel: "tik" lembut dengan dering kecil.
        "pagi": mix(0.30, [
            (0.000, click(rng, 0.04, 4800, 160, gain=0.7)),
            (0.010, click(rng, 0.25, 9000, 18, gain=0.25, tone_hz=1760, tone_mix=0.9)),
        ]),
    }


def write(path, samples):
    fade = int(0.008 * SR)
    for k in range(fade):
        samples[len(samples) - fade + k] *= 1.0 - (k + 1) / fade
    peak = max(abs(s) for s in samples) or 1.0
    gain = 0.7 / peak
    frames = b"".join(
        struct.pack("<h", int(max(-1.0, min(1.0, s * gain)) * 32767)) for s in samples
    )
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(frames)


def main():
    for cam, samples in sounds().items():
        path = os.path.join(APP, "assets", "cameras", cam, "shutter.wav")
        write(path, samples)
        print(f"assets/cameras/{cam}/shutter.wav  {os.path.getsize(path)} B")


if __name__ == "__main__":
    main()
