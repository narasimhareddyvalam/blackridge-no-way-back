#!/usr/bin/env python3
"""Checks that Mission 4's looping intercept sounds join their loops without a jump (rework Plan C
part 4; C4's final review heard the PC-12's whine click and step every 2 s at its loop).

Each loop's last sample to its first must step no more than twice the loop's own 95th-percentile
sample-to-sample step. The bell and the rumble loop whole; the whine from 6.0 s to its end (as
airfield.gd plays it). The places' loops (rework Plan E part 3, game/features/audio/life) loop
whole. The game's own loops in game/features/audio/first_drive, generated with ElevenLabs
(tools/make_sounds_elevenlabs.py, 2026-12-18), loop whole too, and their steady ones must not sag
across the 0.5 s cross-fade the finishing step puts at each loop's end: these sounds vary on their
own (an engine labours, rain gusts), so the cross-fade's mean level is set against the loop's
median 0.5 s stretch, which a linear cross-fade on noise (-1.8 dB) or a faded edge fails, and the
cross-fade's quietest 50 ms may be no more than 3 dB under the loop's own quietest tenth (a hole).
A steady loop also holds its level all the way round: no 50 ms window more than 10 dB under its
median (the first horn ElevenLabs gave was two honks with silence between, so a held horn pulsed).
The second batch's loops (C85, 2026-12-18) are held to the same tests: each joins without a jump,
and its steady ones (an engine on the road, hums, buzzes, a gate's motor, a distant mower) neither
sag nor hole at the cross-fade and hold their level.
Run from the repository root: python3 tools/tests/check_sound_loops.py
"""

import math
import os
import struct
import sys
import wave

ROOT = os.path.join("game", "features", "audio", "intercept")
LIFE = os.path.join("game", "features", "audio", "life")
LOOPS = [("crossing_bell.wav", 0.0), ("train_rumble.wav", 0.0), ("prop_whine.wav", 6.0)] + [
    (os.path.join("..", "life", name), 0.0) for name in ("tin_roof_rain.wav", "canopy_rain.wav",
                                                       "station_radio.wav", "depot_radio.wav",
                                                       "reefer_hum.wav")]
FIRST_DRIVE = ("engine.wav", "rain.wav", "cabin_rain.wav", "tires.wav", "wind.wav", "skid.wav",
               "horn.wav", "phone_ring.wav", "breathing.wav")
LOOPS += [(os.path.join("..", "first_drive", name), 0.0) for name in FIRST_DRIVE]
SECOND = [os.path.join("..", "life", name) for name in (
    "vehicle_wet_road.wav", "water_lapping.wav", "crane_hum.wav", "sodium_buzz.wav",
    "windsock_flutter.wav", "beacon_motor.wav", "airfield_wind.wav", "gutter_drip.wav",
    "drain_gurgle.wav", "forest_night.wav", "power_hum.wav", "fluorescent_buzz.wav",
    "coffee_machine.wav", "birds_afternoon.wav", "mower_distant.wav", "kids_distant.wav")] + [
    os.path.join("..", "scenes", "gate_motor.wav")]
LOOPS += [(name, 0.0) for name in SECOND]
STEADY = tuple(os.path.join("..", "first_drive", name) for name in (
    "engine.wav", "rain.wav", "cabin_rain.wav", "tires.wav", "wind.wav", "skid.wav",
    "horn.wav")) + tuple(os.path.join("..", "life", name) for name in (
        "vehicle_wet_road.wav", "crane_hum.wav", "sodium_buzz.wav", "beacon_motor.wav",
        "power_hum.wav", "fluorescent_buzz.wav", "mower_distant.wav")) + (
    os.path.join("..", "scenes", "gate_motor.wav"),)
CROSSFADE = 0.5


def samples(path):
    with wave.open(path, "rb") as source:
        rate = source.getframerate()
        data = source.readframes(source.getnframes())
    return rate, [value[0] for value in struct.iter_unpack("<h", data)]


def dip(values, rate):
    """The quietest 50 ms window in a loop's first 0.25 s (its cross-fade) against the loop's
    median window, in dB: a seam that sags is heard as a breath every time the loop comes round."""
    size = int(0.05 * rate)
    windows = [values[i:i + size] for i in range(0, len(values) - size, size)]
    levels = [(sum(v * v for v in window) / size) ** 0.5 + 1e-9 for window in windows]
    middle = sorted(levels)[len(levels) // 2]
    return 20 * math.log10(min(levels[:5]) / middle)


def seam_sag(values, rate):
    """The mean level of a loop's last CROSSFADE seconds (its cross-fade) against the median mean
    level of every CROSSFADE-long stretch of the loop, in dB."""
    size = int(0.05 * rate)
    powers = [sum(v * v for v in values[i:i + size]) / size + 1e-9
              for i in range(0, len(values) - size, size)]
    span = int(round(CROSSFADE / 0.05))
    stretches = [sum(powers[i:i + span]) / span for i in range(len(powers) - span + 1)]
    middle = sorted(stretches)[len(stretches) // 2]
    return 10 * math.log10(stretches[-1] / middle)


def steadiness(values, rate):
    """The quietest 50 ms window of a whole loop against its median window, in dB."""
    size = int(0.05 * rate)
    powers = sorted(sum(v * v for v in values[i:i + size]) / size + 1e-9
                    for i in range(0, len(values) - size, size))
    return 10 * math.log10(powers[0] / powers[len(powers) // 2])


def seam_hole(values, rate):
    """The quietest 50 ms window of a loop's cross-fade against the loop's 10th-percentile window,
    in dB: a hole there is a click or a gap every time the loop comes round."""
    size = int(0.05 * rate)
    powers = [sum(v * v for v in values[i:i + size]) / size + 1e-9
              for i in range(0, len(values) - size, size)]
    span = int(round(CROSSFADE / 0.05))
    quiet = sorted(powers)[len(powers) // 10]
    return 10 * math.log10(min(powers[-span:]) / quiet)


def main():
    failures = 0
    for name, start in LOOPS:
        rate, values = samples(os.path.join(ROOT, name))
        loop = values[int(round(start * rate)):]
        steps = sorted(abs(loop[i + 1] - loop[i]) for i in range(len(loop) - 1))
        typical = steps[int(len(steps) * 0.95)]
        seam = abs(loop[0] - loop[-1])
        good = seam <= 2 * typical
        failures += 0 if good else 1
        print("%s: %s seam step %d, the loop's 95th-percentile step %d" % (
            "PASS" if good else "FAIL", name, seam, typical))
    for name in ("tin_roof_rain.wav", "canopy_rain.wav"):
        rate, values = samples(os.path.join(ROOT, "..", "life", name))
        sag = dip(values, rate)
        good = sag >= -1.5
        failures += 0 if good else 1
        print("%s: %s seam level %.1f dB against the loop's median (no lower than -1.5)" % (
            "PASS" if good else "FAIL", name, sag))
    for name in STEADY:
        rate, values = samples(os.path.join(ROOT, name))
        sag = seam_sag(values, rate)
        hole = seam_hole(values, rate)
        held = steadiness(values, rate)
        good = sag >= -1.5 and hole >= -3.0 and held >= -10.0
        failures += 0 if good else 1
        print("%s: %s cross-fade level %.1f dB against the loop's median 0.5 s (no lower than "
              "-1.5), its quietest 50 ms %.1f dB against the loop's quietest tenth (no lower than "
              "-3), the loop's quietest 50 ms %.1f dB against its median (no lower than -10)"
              % ("PASS" if good else "FAIL", name, sag, hole, held))
    print("SOUND LOOPS RESULT: %d failures" % failures)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
