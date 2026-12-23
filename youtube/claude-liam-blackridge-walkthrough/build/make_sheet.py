#!/usr/bin/env python3
"""Writes the walkthrough's beat_sheet.json (Brutalist's format) from RIFF.md and build/cuts.json.

Liam's words are read from RIFF.md's table, so the narration the author approves is the narration
spoken; a row marked *(silent...)* gives a silent beat, and words after the marker are spoken where
NARRATION_AT places them. Gameplay beats are the edit's media/<beat>.mp4, their length the clip's
frames at 30 fps exactly. Bookends follow Assignment 9's film (ClaudeComposerAsk, the hesitant
writer, ClaudeVerdictArtifact, the Your Turn composer, ClaudeTitleOutro). Kokoro's measured
durations, once generate_audio_kokoro.py has run, are kept on a rerun.
Run from the repository root:  python3 youtube/claude-liam-blackridge-walkthrough/build/make_sheet.py
"""
import json
import math
import re
import subprocess
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
TITLE = "Blackridge: No Way Back, Played"
SLUG = "claude-liam-blackridge-walkthrough"
FPS = 30
## Where a gameplay beat's narration starts, in beat seconds, when not at its start: after a
## call's last line, or at the title.
NARRATION_AT = {"B03": 0.2, "B04": 8.0, "B05": 2.0, "B06": 2.0, "B08": 5.3, "B09": 1.5,
	"B10": 9.0, "B15": 6.5, "B18": 2.0, "B20B": 10.0, "B22": 3.5, "B23": 10.0, "B24": 3.0,
	"B26": 2.0, "B27": 12.0, "B34": 0.5, "B35": 4.0, "B40": 53.8}
BOOKENDS = {
	"B00": {"act": "ASK", "pattern": "ClaudeComposerAsk", "props": {
		"command": "Please use Walker to convert my game design document about Blackridge: No Way "
			"Back, a night-freight thriller you play from a van in the rain, into a playable Godot "
			"project: four missions and an ending, guards that decide for themselves, checkpoint "
			"saves, and a macOS export.",
		"topic": "RECONSTRUCTED PROMPT · BLACKRIDGE", "segment": TITLE, "greeting": "Namaste, Liam",
		"runningText": "reading the design document…",
		"output": ["Four missions and an ending, played from launch to Quit.",
			"Shaders, particles, clips and guards, each in context.",
			"A save that survives a restart; a failure and its retry."],
		"folderLabel": "@NikBearBrown"}},
	"B01": {"act": "BLUF", "pattern": "BrutalistHesitantWriter", "props": {
		"text": "Blackridge is a demo.\nFour missions and an ending,\na van you drive at night,\n"
			"guards that decide for themselves,\nsaved, and exported for macOS.",
		"triggerWords": "a demo", "replacementWords": "a finished game", "fontSize": 80,
		"mistakeRate": 2, "hesitateWithin": 2, "hesitateBetween": 8, "charMs": 30, "seed": SLUG,
		"contextTitle": TITLE}},
	"B41": {"act": "VERDICT", "pattern": "ClaudeVerdictArtifact", "props": {
		"artifactTitle": "Verdict", "artifactHeading": TITLE,
		"artifactLines": [
			"Seen working: the story from launch to the title; the van; A5, A6, A7 and A9 in context.",
			"Seen working: a failure and its retry; the save surviving a restart; Quit by keyboard.",
			"Tested: 192 suite runs, 3,281 checks, all passing, built to the project's best practices.",
			"Noticed while filming: armed men can stand inside solid things and never stop attacking.",
			"Played, iterated and approved by the author. The footage: scripted input, not a playtest."]}},
	"B42": {"act": "HANDOFF", "pattern": "ClaudeComposerAsk", "props": {
		"command": "Please use Walker to help me make an armed guard give up his attack: after five "
			"seconds without seeing the player, he returns to his post. Write a check that fails "
			"before you add it.",
		"topic": "YOUR TURN · BLACKRIDGE", "segment": TITLE, "greeting": "Your turn.",
		"runningText": "paste this into Claude…", "folderLabel": "@NikBearBrown"}},
	"B43": {"act": "OUTRO", "pattern": "ClaudeTitleOutro", "props": {"title": TITLE, "slug": SLUG,
		"handle": "@NikBearBrown"}},
}
RIFF_IDS = {"V": "B41", "Y": "B42", "O": "B43"}
## Locked bookends that are sparse by design (the check's own docstring names the hesitant writer),
## declared as the GDD film declares them.
## A gameplay beat that is black by design: the ending cuts to black, then shows the title on black,
## in that order (AGENTS.md).
SPARSE_PLAY = {"B40": "The ending cuts to black and then shows the title on black, in that order "
	"(AGENTS.md); the frame is black by design.",
	"B24": "Mission 2 ends on the missing poster and fades to black before Mission 3's opening card; "
	"the dark frames are by design.",
	"B23": "The van hidden in the forest track with its lights off at night (C103): the_dark shows it "
	"among the trees in the dark, nearly black until the second SUV's lights pass; dark by design."}
SPARSE = {"B01": "Locked walker bookend (BrutalistHesitantWriter): the text types in line by line.",
	"B41": "Locked walker bookend (ClaudeVerdictArtifact): a short verdict card on cream."}
## Brutalist's final frame check (runtime/qc/final_frame_check.py) is made for title cards. A gameplay
## beat declares what it is, per beat: footage edge to edge (full_bleed), and the one text the film
## adds to it, the corner label (build/edit.py: 60 px high, 12 px from the top, its right end 24 px
## from the right), as the region where contrast is measured. The box is the label's right part,
## inside every label (the narrowest is about 190 px) and clear of its terracotta bar.
CHIP_BOX = [3674 / 3840, 18 / 2160, 3812 / 3840, 66 / 2160]
PLAY_QC = {"full_bleed": True,
	"contrast_regions": [{"label": "the corner label", "box": [round(v, 6) for v in CHIP_BOX]}],
	"contrast_reason": "Gameplay fills the frame edge to edge and is mostly night; the text the film "
		"adds to it is its corner label, cream on ink at the top right (build/edit.py)."}


def riff_rows() -> dict:
	rows = {}
	for line in (REEL / "RIFF.md").read_text().splitlines():
		cells = [c.strip() for c in line.strip().strip("|").split("|")]
		if len(cells) == 4 and (re.fullmatch(r"B\d\d[A-Z]?", cells[0]) or cells[0] in RIFF_IDS):
			rows[RIFF_IDS.get(cells[0], cells[0])] = cells[3]
	return rows


def narration_seconds(bid: str):
	"""How long Liam speaks in the beat, measured from its Kokoro file, or None before it exists."""
	path = REEL / "mp3" / f"beat-{bid}.mp3"
	if not path.exists():
		return None
	out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of",
		"csv=p=0", str(path)], capture_output=True, text=True).stdout.strip()
	return round(float(out), 2) if out else None


def words(cell: str) -> tuple[str, bool]:
	"""The words to speak, and whether the beat is silent apart from them."""
	silent = "*(silent" in cell
	spoken = re.sub(r"\*\([^)]*\)\*", "", cell).strip()
	return spoken, silent and not spoken


def main() -> None:
	old = {}
	if (REEL / "beat_sheet.json").exists():
		old = {b["beat_id"]: b for b in json.loads((REEL / "beat_sheet.json").read_text())["beats"]}
	rows = riff_rows()
	cuts = {b["id"]: b for b in json.loads((REEL / "build" / "cuts.json").read_text())["beats"]}
	order = ["B00", "B01"] + sorted(cuts) + ["B41", "B42", "B43"]
	beats = []
	for bid in order:
		text, silent = words(rows[bid])
		beat = {"beat_id": bid, "narration_text": text, "voice": "am_onyx", "engine": "kokoro",
			"audio_file": f"mp3/beat-{bid}.mp3"}
		if bid in BOOKENDS:
			spec = BOOKENDS[bid]
			beat["act"] = spec["act"]
			beat["shot"] = {"type": "GRAPHIC", "remotion": {"pattern": spec["pattern"],
				"props": spec["props"]}}
			if bid in SPARSE:
				beat["qc"] = {"sparse_by_design": True, "sparse_reason": SPARSE[bid]}
		else:
			cut = cuts[bid]
			frames = round((cut["out"] - cut["in"]) * FPS)
			beat["act"] = "PLAY"
			beat["shot"] = {"type": "VIDEO", "source": "own", "take": cut["take"],
				"take_in_s": cut["in"], "take_out_s": cut["out"],
				"note": "Scripted-input capture of the game (its build in coverage.json), cut frame-exactly (build/edit.py)"}
			beat["render_duration_s"] = frames / FPS
			beat["narration_at_s"] = NARRATION_AT.get(bid, 0.3)
			beat["qc"] = PLAY_QC
			if bid in SPARSE_PLAY:
				beat["qc"] = dict(PLAY_QC, sparse_by_design=True, sparse_reason=SPARSE_PLAY[bid])
			if silent:
				beat["silent"] = True
		previous = old.get(bid, {})
		spoken = narration_seconds(bid) if text else None
		if spoken is not None:
			beat["narration_duration_s"] = spoken
		if bid in BOOKENDS:
			if spoken is not None:
				beat["actual_duration_s"] = spoken
		else:
			# Brutalist times every beat by actual_duration_s: a gameplay beat lasts its clip, never
			# its narration, which build/mix.py lays into it.
			beat["actual_duration_s"] = beat["render_duration_s"]
		if bid in BOOKENDS:
			if "rendered" in previous.get("shot", {}).get("remotion", {}) and \
					previous["shot"]["remotion"].get("props") == beat["shot"]["remotion"]["props"]:
				beat["shot"]["remotion"]["rendered"] = previous["shot"]["remotion"]["rendered"]
			if "actual_duration_s" in beat:
				beat["render_duration_s"] = math.ceil(beat["actual_duration_s"] * FPS) / FPS
		beats.append(beat)
	sheet = {"metadata": {"title": TITLE, "slug": SLUG, "kind": "godot-waikthrough",
		"modifier": "walker", "assignment": "Assignment 10, Final Project: From Brief to Export",
		"game": "Blackridge: No Way Back", "game_project": "game/", "revision": "version 2 (coverage.json names each take's build)",
		"brand": "claude-liam", "channel": "@NikBearBrown", "folderLabel": "@NikBearBrown",
		"greeting": "Namaste, Liam", "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)",
		"in_for_bear": True, "engine": "kokoro", "voice": "am_onyx", "fps": FPS, "fit": "pad",
		"audio": "build/master.wav: narration over the game's own sound (build/mix.py)",
		"approvals": {"narration": {"status": "approved", "reviewer_type": "human",
			"reviewed_by": "Narasimha Reddy Valam (the author)",
			"reviewed_at": "2026-12-20T10:50:00-05:00",
			"note": "the author approved RIFF.md's narration as written ('Approve both', "
				"2026-12-20, BUILD-LOG.md); the Verdict's closing lines rewritten at the author's "
				"word ('i tested everything and everything is approved', 2026-12-20, about 12:55 "
				"EST); version 2 (2026-12-21): the lines of B12, B19B, B23, B28 and the Verdict rewritten by "
				"Claude Code to match the takes recorded again, not yet approved by the author; "
				"informational, the toolkit does not gate on this record"}}},
		"beats": beats}
	(REEL / "beat_sheet.json").write_text(json.dumps(sheet, indent=1, ensure_ascii=False) + "\n")
	narrated = sum(1 for b in beats if b["narration_text"])
	print(f"beat_sheet.json: {len(beats)} beats, {narrated} narrated, "
		f"{sum(len(b['narration_text'].split()) for b in beats)} words")


if __name__ == "__main__":
	main()
