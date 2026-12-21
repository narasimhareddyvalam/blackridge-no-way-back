#!/usr/bin/env python3
"""Writes the walkthrough's coverage.json (Brutalist's godot-waikthrough contract) from the takes.

Each take in captures/a10/takes4k (padded to 3840x2160 by capture/scripts/pad_takes.sh) is
hard-linked into the reel's capture/ folder (no second copy on disk, ignored by Git), hashed, and
recorded with its input log (capture/logs/<take>.log), its player and how it was recorded. The
game's build id is the SHA-256 of `git ls-tree -r <revision> game teach`. Every take the film is cut from (build/cuts.json) is listed. The features and their
evidence intervals come from build/features.json. Run from the repository root after the takes
are recorded and padded:  python3 youtube/claude-liam-blackridge-walkthrough/build/coverage.py
"""
import hashlib
import json
import os
import subprocess
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
TAKES = REPO / "captures" / "a10" / "takes4k"
REVISION = "c2b4f3f1"
PLAYERS = {
	"night_freight": "tools/captures/film_a10_night_freight.gd",
	"wrong_cargo": "tools/captures/film_a10_wrong_cargo.gd",
	"last_run": "tools/captures/film_a10_last_run.gd",
}


def sha256(path: Path) -> str:
	digest = hashlib.sha256()
	with path.open("rb") as f:
		for block in iter(lambda: f.read(1 << 20), b""):
			digest.update(block)
	return digest.hexdigest()


def main() -> None:
	tree = subprocess.run(["git", "-C", str(REPO), "ls-tree", "-r", REVISION, "game", "teach"],
		capture_output=True, check=True).stdout
	build_id = hashlib.sha256(tree).hexdigest()
	features = json.loads((REEL / "build" / "features.json").read_text())["features"]
	cut_from = {b["take"] for b in json.loads((REEL / "build" / "cuts.json").read_text())["beats"]}
	takes = sorted({e["capture"] for f in features for e in f.get("evidence", [])} | cut_from)
	(REEL / "capture").mkdir(exist_ok=True)
	captures = {}
	for take in takes:
		src = TAKES / f"{take}.mp4"
		dst = REEL / "capture" / f"{take}.mp4"
		if dst.exists() or dst.is_symlink():
			dst.unlink()
		os.link(src, dst)
		player = take.rsplit("_", 1)[0]
		arg = take.rsplit("_", 1)[1]
		captures[take] = {
			"path": f"capture/{take}.mp4",
			"sha256": sha256(dst),
			"build_id": build_id,
			"method": "scripted-input",
			"input_log": f"capture/logs/{take}.log",
			"player": f"{PLAYERS[player]} -- {arg}",
			"recorded": "2026-12-19/20, Godot 4.7.2 Movie Maker at 30 fps, the game fullscreen at its "
				"native 3420x2148 on this Mac (no 3840x2160 window fits its display), padded "
				"unscaled to 3840x2160 (capture/CAPTURE.md); scripted input through the real controls",
		}
	coverage = {
		"schema_version": 1,
		"game": {"name": "Blackridge: No Way Back", "build_id": build_id,
			"build_id_is": f"SHA-256 of `git ls-tree -r {REVISION} game teach`",
			"revision": REVISION},
		"observations_by": "Claude Code's reading of the takes' frames and log lines (INPUT, FILM, "
			"STATE), 2026-12-20 (not the author's observation)",
		"scope": "The whole game as a player meets it, from launch to Quit: the front door, the four "
			"missions and the ending, the van, the earlier layers in context (Assignment 5's shaders, "
			"Assignment 6's particles, Assignment 7's clips, Assignment 9's guards), persistence "
			"across a restart, a failure and its retry, completion.",
		"captures": captures,
		"features": features,
	}
	(REEL / "coverage.json").write_text(json.dumps(coverage, indent=1, ensure_ascii=False) + "\n")
	print(f"coverage.json: {len(captures)} captures, {len(features)} features, build {build_id[:12]}")


if __name__ == "__main__":
	main()
