"""Writes coverage.json for `./art godot-waikthrough --check` from build/features.json.

Each capture is a 4K take (captures/ai/takes4k/, ignored by git), hard-linked into capture/ so the
reel holds it without a second copy on disk; its run's log (capture/logs/<take>.log, its INPUT
lines the input log) stays beside it. build_id is the SHA-256 of `git ls-tree -r <REV> game
teach` (the source snapshot every take was recorded from). Adapted from
youtube/blackridge-pitch/build/coverage.py. Run: python3 build/coverage.py
"""
import hashlib
import json
import os
import subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
TAKES = REPO / "captures" / "ai" / "takes4k"
REV = "849bcea"


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


tree = subprocess.run(["git", "-C", str(REPO), "ls-tree", "-r", REV, "game", "teach"],
                      capture_output=True, check=True).stdout
build_id = hashlib.sha256(tree).hexdigest()
plan = json.loads((REEL / "build" / "features.json").read_text())
captures = {}
for cid, cap in plan["captures"].items():
    src = TAKES / f"{cid}.mp4"
    dst = REEL / "capture" / f"{cid}.mp4"
    if not dst.exists() or os.stat(dst).st_ino != os.stat(src).st_ino:
        dst.unlink(missing_ok=True)
        os.link(src, dst)
    captures[cid] = {"path": f"capture/{cid}.mp4", "sha256": sha(dst), "build_id": build_id,
                     "method": "scripted-input", "input_log": f"capture/logs/{cid}.log",
                     "player": cap["player"],
                     "recorded": "2026-12-12, Godot 4.7.2 Movie Maker, 3840x2160, 30 fps, "
                                 + cap.get("how", "scripted input through the real controls "
                                                  "(film_kit.gd)")}
coverage = {"schema_version": 1,
            "game": {"name": "Blackridge: No Way Back", "build_id": build_id,
                     "build_id_is": f"SHA-256 of `git ls-tree -r {REV} game teach`",
                     "revision": REV},
            "observations_by": plan["observations_by"],
            "scope": plan["scope"],
            "captures": captures, "features": plan["features"]}
(REEL / "coverage.json").write_text(json.dumps(coverage, indent=1, ensure_ascii=False) + "\n")
print(f"coverage.json: {len(captures)} captures, {len(plan['features'])} features")
