#!/usr/bin/env python3
"""Moves the cut list's in and out points onto takes recorded again (2026-12-20, C94-C101).

A take recorded again plays the same scripted input on a newer build, so its events happen at
nearly the same moments but not exactly (a call now waits for its voice, a scene gained a shot).
The earlier take's log is kept as capture/logs/<take>.v1.log. Each FILM and STATE line of a log is
an event with a physics frame; an event whose words appear once in both logs is an anchor. A
beat's in or out point is carried from the old take to the new by the nearest anchor at or before
it: new = old - anchor_old + anchor_new. Label and note windows (beat seconds) are carried the same
way through their absolute moments. The changes are printed, and written to build/cuts.json only
with --write.

Usage, from the repository root:
    python3 youtube/claude-liam-blackridge-walkthrough/build/retime_cuts.py night_freight_t1 ... [--write]
"""
import bisect
import collections
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
LOGS = REEL / "capture" / "logs"
CUTS = REEL / "build" / "cuts.json"
PHYSICS = 60
EVENT = re.compile(r"^(FILM|STATE)\s+(\d+)\s*(.*)$")
## Words that change between takes for reasons that don't move the action (positions, timers).
NOISY = re.compile(r"\(-?\d|at sample|\d+\.\d+ m\b|\d+\.\d s\b|hint E|pulling:")


def events(path: Path) -> list:
    out = []
    for line in path.read_text(errors="replace").splitlines():
        match = EVENT.match(line.strip())
        if match:
            out.append((int(match.group(2)) / PHYSICS, match.group(1) + " " + match.group(3)))
    return out


def anchors(old: list, new: list) -> list:
    """(old seconds, new seconds) for events whose words occur once in each log, in order."""
    count_old = collections.Counter(w for _, w in old)
    count_new = collections.Counter(w for _, w in new)
    when_new = {w: t for t, w in new}
    pairs = []
    for t, w in old:
        if count_old[w] == 1 and count_new.get(w) == 1 and not NOISY.search(w):
            pairs.append((t, when_new[w]))
    kept, last = [], -1.0
    for t_old, t_new in pairs:
        if t_new > last:
            kept.append((t_old, t_new))
            last = t_new
    return kept


def carry(t: float, pairs: list) -> tuple:
    keys = [p[0] for p in pairs]
    i = bisect.bisect_right(keys, t + 1e-6) - 1
    if i < 0:
        return t, None
    t_old, t_new = pairs[i]
    return round(t - t_old + t_new, 3), t_old


def main() -> None:
    write = "--write" in sys.argv
    takes = [a for a in sys.argv[1:] if not a.startswith("--")]
    cuts = json.loads(CUTS.read_text())
    for take in takes:
        old_log, new_log = LOGS / f"{take}.v1.log", LOGS / f"{take}.log"
        pairs = anchors(events(old_log), events(new_log))
        print(f"{take}: {len(pairs)} anchors")
        for beat in cuts["beats"]:
            if beat["take"] != take:
                continue
            t_in, t_out = float(beat["in"]), float(beat["out"])
            n_in, a_in = carry(t_in, pairs)
            n_out, a_out = carry(t_out, pairs)
            print(f"  {beat['id']}: in {t_in:.3f} -> {n_in:.3f} (anchor {a_in}), "
                  f"out {t_out:.3f} -> {n_out:.3f} (anchor {a_out}), "
                  f"length {t_out - t_in:.2f} -> {n_out - n_in:.2f} s")
            for key in ("labels", "extra", "notes"):
                windows = beat.get(key)
                if not windows:
                    continue
                for w in windows:
                    a = carry(t_in + float(w[0]), pairs)[0] - n_in
                    b = carry(t_in + float(w[1]), pairs)[0] - n_in
                    print(f"    {key} {w[0]}-{w[1]} -> {a:.3f}-{b:.3f} {w[2][:40]}")
                    w[0], w[1] = round(max(0.0, a), 3), round(b, 3)
            if "auto_after" in beat:
                beat["auto_after"] = round(carry(t_in + float(beat["auto_after"]), pairs)[0]
                                           - n_in, 3)
            beat["in"], beat["out"] = n_in, n_out
    if write:
        CUTS.write_text(json.dumps(cuts, indent=1, ensure_ascii=False) + "\n")
        print("written:", CUTS)


if __name__ == "__main__":
    main()
