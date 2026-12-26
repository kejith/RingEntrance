"""Synthesizes the twenty entrance tunes and encodes them with ffmpeg: python3 scripts/make_intros.py sounds [NUMBER ...]"""

import array
import math
import random
import subprocess
import sys
import wave
from pathlib import Path

RATE = 44100
SECONDS = 12.0


def add(buf, start, length, fn, volume):
    first = int(start * RATE)
    for i in range(int(length * RATE)):
        if first + i >= len(buf):
            break
        buf[first + i] += fn(i / RATE) * volume


def tone(freq, length, shape):
    def fn(t):
        phase = (freq * t) % 1.0
        if shape == "square":
            value = 1.0 if phase < 0.5 else -1.0
        elif shape == "saw":
            value = 2.0 * phase - 1.0
        else:
            value = 4.0 * abs(phase - 0.5) - 1.0
        return value * min(t * 80, 1.0) * max(0.0, 1.0 - t / length)

    return fn


def kick(t):
    return math.sin(2 * math.pi * (50 + 90 * math.exp(-t * 30)) * t) * math.exp(-t * 9)


def noise(rng, decay):
    return lambda t: rng.uniform(-1, 1) * math.exp(-t * decay)


def tune(number):
    rng = random.Random(1000 + number)
    buf = [0.0] * int(SECONDS * RATE)
    beat = 60.0 / rng.randint(100, 165)
    root = 55.0 * 2 ** (rng.randint(0, 11) / 12)
    scale = rng.choice([[0, 3, 5, 7, 10], [0, 2, 4, 7, 9], [0, 1, 5, 7, 8], [0, 3, 5, 6, 7, 10]])
    lead = rng.choice(["square", "saw", "triangle"])
    riff = [rng.choice(scale) for _ in range(8)]
    bass = [0] + [rng.choice(scale[:3]) for _ in range(3)]

    def pitch(step, octave):
        return root * 2 ** (octave + step / 12)

    # Opening hit, then drums, bass and riff.
    add(buf, 0, 1.2, noise(rng, 3), 0.35)
    for step in (0, 7, 12):
        add(buf, 0, 1.2, tone(pitch(step, 1), 1.2, "saw"), 0.14)

    t, n = 1.0, 0
    while t < SECONDS - 0.8:
        add(buf, t, 0.35, kick, 0.6)
        if n % 2:
            add(buf, t, 0.2, noise(rng, 22), 0.25)
        for half in (0, 1):
            add(buf, t + half * beat / 2, 0.05, noise(rng, 90), 0.1)
            add(buf, t + half * beat / 2, beat / 2, tone(pitch(bass[(n // 4) % 4], 0), beat / 2, "saw"), 0.22)
            note = riff[(n * 2 + half) % len(riff)]
            add(buf, t + half * beat / 2, beat * 0.6, tone(pitch(note, 2), beat * 0.6, lead), 0.13)
        t += beat
        n += 1

    for step in (0, 7, 12, 19):
        add(buf, SECONDS - 0.8, 0.8, tone(pitch(step, 1), 0.8, lead), 0.12)

    peak = max(abs(v) for v in buf) or 1.0
    return array.array("h", (int(v / peak * 29000) for v in buf))


def main(out_dir):
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    numbers = [int(n) for n in sys.argv[2:]] or range(1, 21)
    for number in numbers:
        wav = out / f"intro{number:02d}.wav"
        with wave.open(str(wav), "wb") as handle:
            handle.setnchannels(1)
            handle.setsampwidth(2)
            handle.setframerate(RATE)
            handle.writeframes(tune(number).tobytes())
        subprocess.run(
            ["ffmpeg", "-loglevel", "error", "-y", "-i", str(wav), "-c:a", "libvorbis", "-q:a", "3", str(wav.with_suffix(".ogg"))],
            check=True,
        )
        wav.unlink()


if __name__ == "__main__":
    main(sys.argv[1])
