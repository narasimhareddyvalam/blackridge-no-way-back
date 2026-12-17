#!/usr/bin/env python3
"""Checks that Mission 4's looping intercept sounds join their loops without a jump (rework Plan C
part 4; C4's final review heard the PC-12's whine click and step every 2 s at its loop).

Each loop's last sample to its first must step no more than twice the loop's own 95th-percentile
sample-to-sample step. The bell and the rumble loop whole; the whine from 6.0 s to its end (as
airfield.gd plays it). The places' loops (rework Plan E part 3, game/features/audio/life) loop
whole. Run from the repository root: python3 tools/tests/check_sound_loops.py
"""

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


def samples(path):
    with wave.open(path, "rb") as source:
        rate = source.getframerate()
        data = source.readframes(source.getnframes())
    return rate, [value[0] for value in struct.iter_unpack("<h", data)]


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
    print("SOUND LOOPS RESULT: %d failures" % failures)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
