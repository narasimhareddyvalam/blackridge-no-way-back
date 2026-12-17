#!/usr/bin/env python3
"""Synthesizes Mission 4's intercept sounds (rework Plan C part 4), the project's own work.

Writes 22 050 Hz, 16-bit mono WAV files into game/features/audio/intercept/:
- crossing_bell.wav: a 2 s loop, three strikes a second, each strike's partials at 1.0, 2.76,
  5.40 and 8.93 times 880 Hz decaying (a level crossing's bell);
- train_horn.wav: a five-chime air horn (D#4 F#4 G#4 B4 D#5) sounding long, long, short, long,
  the crossing signal;
- train_rumble.wav: a 4 s loop, a 16-cylinder two-stroke diesel at 600 rpm (its firing at 160 Hz
  and its harmonics) over rolling noise, every part repeating on the loop;
- prop_whine.wav: a turboprop's start, its turbine whining up from 300 Hz to 3.6 kHz, the
  propeller's blade beat coming in after it.

Deterministic (seeded noise); run from the repository root: python3 tools/make_intercept_sounds.py
"""

import math
import os
import random
import struct
import wave

RATE = 22050
OUT = os.path.join("game", "features", "audio", "intercept")


def write(name, samples, peak=0.89):
    top = max(abs(value) for value in samples) or 1.0
    scale = peak / top
    frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, value * scale)) * 32767))
                      for value in samples)
    path = os.path.join(OUT, name)
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(frames)
    print("wrote", path, "%.2f s" % (len(samples) / RATE))


def bell():
    length = 2.0
    count = int(length * RATE)
    strikes = [index / 3.0 for index in range(6)]
    partials = [(1.0, 1.0, 0.32), (2.76, 0.55, 0.16), (5.40, 0.30, 0.08), (8.93, 0.15, 0.045)]
    noise = random.Random(4101)
    click = [noise.uniform(-1.0, 1.0) for _ in range(int(0.004 * RATE))]
    samples = [0.0] * count
    for n in range(count):
        t = n / RATE
        value = 0.0
        for strike in strikes:
            age = (t - strike) % length
            for ratio, amplitude, decay in partials:
                value += amplitude * math.exp(-age / decay) * math.sin(
                    2.0 * math.pi * 880.0 * ratio * age)
            hit = int(age * RATE)
            if hit < len(click):
                value += 0.4 * click[hit] * (1.0 - hit / len(click))
        samples[n] = value
    write("crossing_bell.wav", samples)


def table(harmonics, size=4096):
    cycle = [0.0] * size
    for k, amplitude in harmonics:
        for n in range(size):
            cycle[n] += amplitude * math.sin(2.0 * math.pi * k * n / size)
    return cycle


def horn():
    notes = [311.13, 369.99, 415.30, 493.88, 622.25]
    pattern = [(0.0, 2.0), (2.6, 2.0), (5.2, 0.8), (6.5, 3.0)]
    length = 9.8
    count = int(length * RATE)
    rng = random.Random(4102)
    tables = []
    for note in notes:
        top = int(9000.0 / note)
        tables.append(table([(k, 1.0 / (k ** 1.05) * (0.8 if k % 2 == 0 else 1.0))
                             for k in range(1, top + 1)]))
    detune = [1.0 + rng.uniform(-0.0015, 0.0015) for _ in notes]
    wobble = [rng.uniform(0.0, 2.0 * math.pi) for _ in notes]
    phases = [0.0] * len(notes)
    breath = 0.0
    samples = [0.0] * count
    size = len(tables[0])
    for n in range(count):
        t = n / RATE
        level = 0.0
        bloom = 1.0
        for start, span in pattern:
            if start <= t < start + span + 0.15:
                age = t - start
                rise = min(age / 0.08, 1.0)
                fall = 1.0 if age < span else max(0.0, 1.0 - (age - span) / 0.15)
                level = max(level, rise * fall)
                bloom = 1.0 - 0.03 * max(0.0, 1.0 - age / 0.12)
        value = 0.0
        if level > 0.0:
            for index, note in enumerate(notes):
                vibrato = 1.0 + 0.0025 * math.sin(2.0 * math.pi * 5.5 * t + wobble[index])
                phases[index] = (phases[index] + note * detune[index] * vibrato * bloom
                                 * size / RATE) % size
                value += tables[index][int(phases[index])]
            breath += 0.2 * (rng.uniform(-1.0, 1.0) - breath)
            value = level * (value / len(notes) + 0.25 * breath)
        samples[n] = value
    write("train_horn.wav", samples)


def rumble():
    length = 4.0
    count = int(length * RATE)
    rng = random.Random(4103)
    engine = [(10.0, 0.30), (20.0, 0.45), (40.0, 0.55), (80.0, 0.60), (160.0, 1.0),
              (320.0, 0.45), (480.0, 0.25), (640.0, 0.14), (2800.0, 0.03)]
    phase = [rng.uniform(0.0, 2.0 * math.pi) for _ in engine]
    white = [rng.uniform(-1.0, 1.0) for _ in range(count)]
    low = [0.0] * count
    state = 0.0
    for lap in range(2):
        for n in range(count):
            state += 0.06 * (white[n] - state)
            if lap == 1:
                low[n] = state
    band = [0.0] * count
    slow = 0.0
    fast = 0.0
    for lap in range(2):
        for n in range(count):
            fast += 0.45 * (white[(n * 7) % count] - fast)
            slow += 0.08 * (fast - slow)
            if lap == 1:
                band[n] = fast - slow
    samples = [0.0] * count
    for n in range(count):
        t = n / RATE
        value = 0.0
        for (frequency, amplitude), offset in zip(engine, phase):
            value += amplitude * math.sin(2.0 * math.pi * frequency * t + offset)
        pulse = 0.5 + 0.5 * math.sin(2.0 * math.pi * 160.0 * t + phase[4])
        value += 2.2 * low[n] * (0.6 + 0.4 * pulse) + 0.5 * band[n]
        samples[n] = value
    write("train_rumble.wav", samples)


def whine():
    """The turbine whines up to PITCH (3380 Hz) by 6.0 s and holds it; the propeller's beat comes
    in after 1.5 s and holds 70 Hz from 6.0 s. From 6.0 s to the end (the loop airfield.gd plays)
    every tone runs a whole number of cycles and the hiss is circular, so the loop has no seam."""
    length = 8.0
    loop_from = 6.0
    pitch_end = 3380.0
    beat_end = 70.0
    count = int(length * RATE)
    loop_start = int(loop_from * RATE)
    loop_count = count - loop_start
    rng = random.Random(4104)
    white = [rng.uniform(-1.0, 1.0) for _ in range(loop_count)]
    loop_hiss = [0.0] * loop_count
    state = 0.0
    for lap in range(2):
        for n in range(loop_count):
            state += 0.3 * (white[n] - state)
            if lap == 1:
                loop_hiss[n] = state
    turbine = 0.0
    blade = 0.0
    hiss = 0.0
    samples = [0.0] * count
    for n in range(count):
        t = n / RATE
        if t < loop_from:
            pitch = 300.0 + (pitch_end - 300.0) * (1.0 - math.exp(-t / 2.2)) \
                / (1.0 - math.exp(-loop_from / 2.2))
            share = min(max((t - 1.5) / (loop_from - 1.5), 0.0), 1.0)
            beat = beat_end * share * share * (3.0 - 2.0 * share)
            hiss += 0.3 * (rng.uniform(-1.0, 1.0) - hiss)
            air = hiss
        else:
            pitch = pitch_end
            beat = beat_end
            air = loop_hiss[n - loop_start]
        if n == loop_start:
            turbine = 0.0
            blade = 0.0
        turbine = (turbine + pitch / RATE) % 1.0
        blade = (blade + beat / RATE) % 1.0
        swell = min(t / 3.0, 1.0)
        value = swell * (math.sin(2.0 * math.pi * turbine)
                         + 0.3 * math.sin(4.0 * math.pi * turbine)
                         + 0.12 * math.sin(6.0 * math.pi * turbine)) * 0.35
        prop = sum(math.sin(2.0 * math.pi * k * blade) / k for k in range(1, 9))
        value += min(max(t - 1.5, 0.0) / 3.0, 1.0) * 0.5 * prop
        value += swell * 0.18 * air
        samples[n] = value
    write("prop_whine.wav", samples)


def main():
    os.makedirs(OUT, exist_ok=True)
    bell()
    horn()
    rumble()
    whine()


if __name__ == "__main__":
    main()
