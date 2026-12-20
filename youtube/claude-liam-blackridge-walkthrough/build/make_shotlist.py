#!/usr/bin/env python3
"""Writes SHOTLIST.md: every beat of the walkthrough, its picture and its corner labels.

Read from beat_sheet.json (make_sheet.py), build/cuts.json and each cut beat's
media/<beat>.labels.json (edit.py), so the list is what the film shows. Run after edit.py and
make_sheet.py, from the repository root:
  python3 youtube/claude-liam-blackridge-walkthrough/build/make_shotlist.py
"""
import json
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"


def stamp(s: float) -> str:
	return f"{int(s // 60)}:{s % 60:04.1f}"


def main() -> None:
	sheet = json.loads((REEL / "beat_sheet.json").read_text())
	cuts = {b["id"]: b for b in json.loads((REEL / "build" / "cuts.json").read_text())["beats"]}
	rows, t = [], 0.0
	for beat in sheet["beats"]:
		bid = beat["beat_id"]
		dur = float(beat.get("render_duration_s") or beat.get("actual_duration_s") or 0)
		if beat.get("act") == "PLAY":
			cut = cuts[bid]
			picture = f"`{cut['take']}` {cut['in']:.2f}-{cut['out']:.2f} s"
			info = REEL / "media" / f"{bid}.labels.json"
			if info.exists():
				labels = json.loads(info.read_text())["labels"]
				corner = "; ".join(f"{a:.1f}-{b:.1f} s {text}" + (f" ({sub})" if sub else "")
					for a, b, text, sub in labels)
			else:
				corner = "not cut yet"
			sound = "the game's sound" + ("" if beat.get("silent") else ", Liam over it")
		else:
			remotion = beat["shot"]["remotion"]
			picture = f"{remotion['pattern']} (Remotion)"
			corner = "none"
			sound = "Liam"
		rows.append(f"| {bid} | {stamp(t)} | {dur:.1f} | {beat.get('act', '')} | {picture} | {corner} | {sound} |")
		t += dur
	head = [
		"# SHOTLIST: Blackridge: No Way Back, Played",
		"",
		"Every beat in film order: where it starts, how long it lasts, its picture, its corner labels",
		"and its sound. Gameplay beats are cut frame-exactly from the scripted-input takes",
		"(`captures/a10/takes4k/<take>.mp4`, capture/CAPTURE.md), times in take seconds; the corner label",
		"is drawn at the top right while it applies (build/edit.py), its words from the take's STATE",
		"lines unless the beat names them (build/cuts.json). Bookends are Brutalist's walker scenes.",
		f"Written by build/make_shotlist.py; the film runs {stamp(t)}.",
		"",
		"| Beat | Starts | s | Act | Picture | Corner label | Sound |",
		"| --- | --- | --- | --- | --- | --- | --- |",
	]
	(REEL / "SHOTLIST.md").write_text("\n".join(head + rows) + "\n")
	print(f"SHOTLIST.md: {len(rows)} beats, {stamp(t)}")


if __name__ == "__main__":
	main()
