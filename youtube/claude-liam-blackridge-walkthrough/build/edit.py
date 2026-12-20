#!/usr/bin/env python3
"""Cuts the walkthrough's gameplay beats from the takes and puts the corner label on them.

Each gameplay beat in `build/cuts.json` names a take (`captures/a10/takes4k/<take>.mp4`, the game's
native 3420x2148 picture, recorded by `capture/scripts/run_captures.sh`), its in and out points in
the take (seconds of take time), and how it is labelled. The beat is cut frame-exactly (never
retimed) from the take as padded by `capture/scripts/pad_takes.sh` (the game's native frame,
unscaled, in 3840x2160; an unpadded take is placed at full height instead); the corner label is drawn as a chip at the top right while it applies, above
the game's own weapon card; and it is written to `media/<beat>.mp4`, with the game's own sound for
the same frames as `media/<beat>.game.wav` for the master mix (Brutalist's compositor strips clip
audio, so the game's sound reaches the film only through the master track).

Labels: by default they come from the take's log, its STATE lines (written by
`tools/captures/film_labels.gd`) turned into CUTSCENE, ANIMATION, AI or GAMEPLAY · SCRIPTED INPUT
(the author: "if theres a cut scene top right corner it should say cut scene. if its animation it
should say animation"); a beat's `labels` list overrides them, and its `extra` list adds windows the
log cannot know (the shaders, the particles, a sound), each [from, to, label, subline] in beat time.
Its `notes` list, each [from, to, subline], sets the subline beside whatever label shows in that
window: the cutscene shots seen through glass, which could read as a fault (the author, of the
opening's view from the cab: "this looks like a bug, maybe make it clear that we are looking things
from van interior").

Usage, from the repository root: python3 youtube/claude-liam-blackridge-walkthrough/build/edit.py [beat ...]
"""
import json
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
TAKES = REPO / "captures" / "a10" / "takes4k"
LOGS = REEL / "capture" / "logs"
MEDIA = REEL / "media"
CHIPS = REEL / "build" / "chips"
FPS = 30
PHYSICS = 60
W, H = 3840, 2160
PICTURE_W = 3440
# The chip: the Claude brand's ink and cream with the terracotta spark (runtime tokens/claude.ts).
FONT = "/System/Library/Fonts/SFNS.ttf"
LABEL_PX = 44
SUB_PX = 42
CHIP_H = 60
MARGIN_R = 24
MARGIN_T = 12
GAP = 12
INK = (24, 22, 18, 214)
CREAM = (250, 249, 245, 255)
SPARK = (217, 119, 87, 255)
MIN_LABEL = 1.2
ANIMATION_CLIPS = {
	"EnterVan": ("ANIMATION · A7", "Getting in the van: Mixamo's Entering Car on Ethan's rig"),
	"Shock": ("ANIMATION · A7", "Ethan's shock after the hit"),
	"ExitVan": ("ANIMATION", "Getting out of the van"),
	"PushStop": ("ANIMATION", "A takedown from behind: his push at the man's back"),
}
## Cutscene shots that frame an authored animation, labelled as the animation they show.
ANIMATION_SHOTS = {
	"shock": ("ANIMATION · A7", "Ethan's shock after the hit"),
	"takedown": ("ANIMATION", "A takedown from behind"),
}


def font(px: int, weight: str) -> ImageFont.FreeTypeFont:
	f = ImageFont.truetype(FONT, px)
	try:
		f.set_variation_by_name(weight)
	except (OSError, ValueError):
		pass
	return f


def chip(text: str, accent: bool, px: int, weight: str) -> Path:
	"""One chip (PNG with alpha): the words in cream on ink, a terracotta bar at its left if `accent`."""
	CHIPS.mkdir(parents=True, exist_ok=True)
	name = "".join(c if c.isalnum() else "_" for c in text)[:80] + ("_a" if accent else "") + ".png"
	path = CHIPS / name
	if path.exists():
		return path
	f = font(px, weight)
	box = f.getbbox(text)
	text_w, text_h = box[2] - box[0], box[3] - box[1]
	bar = 8 if accent else 0
	w = bar + 22 + text_w + 22
	im = Image.new("RGBA", (w, CHIP_H), (0, 0, 0, 0))
	d = ImageDraw.Draw(im)
	d.rounded_rectangle((0, 0, w - 1, CHIP_H - 1), radius=10, fill=INK)
	if accent:
		d.rounded_rectangle((0, 0, bar + 6, CHIP_H - 1), radius=10, fill=SPARK)
		d.rectangle((bar, 0, bar + 6, CHIP_H - 1), fill=INK)
	d.text((bar + 22 - box[0], (CHIP_H - text_h) / 2 - box[1]), text, font=f, fill=CREAM)
	im.save(path)
	return path


def states(take: str) -> list[tuple[float, str]]:
	"""The take's STATE lines as (take seconds, words)."""
	out = []
	for line in (LOGS / f"{take}.log").read_text(errors="replace").splitlines():
		if line.startswith("STATE "):
			parts = line.split(None, 2)
			out.append((int(parts[1]) / PHYSICS, parts[2] if len(parts) > 2 else "foot"))
	return out


def label_for(words: str) -> tuple[str, str]:
	tokens = words.split()
	for t in tokens:
		if t.startswith("cutscene:"):
			shot = t.split(":", 1)[1]
			return ANIMATION_SHOTS.get(shot, ("CUTSCENE", ""))
	if "ending" in tokens:
		return ("CUTSCENE", "")
	for t in tokens:
		if t.startswith("clip:"):
			return ANIMATION_CLIPS.get(t.split(":", 1)[1], ("ANIMATION", ""))
	## The meters show for guards only while Ethan is on foot; in the van they are Mission 2's chase
	## health (first_drive.gd `_show_meters`), and the SUVs are scripted, not guards.
	if "guards" in tokens and not any(t.startswith("van:") for t in tokens):
		return ("AI · A9", "The guards decide by their behaviour tree and suspicion meter")
	if "title" in tokens:
		return ("FRONT DOOR · KEYBOARD", "")
	if "document" in tokens:
		return ("GAMEPLAY · SCRIPTED INPUT", "An in-game document")
	return ("GAMEPLAY · SCRIPTED INPUT", "")


def auto_labels(take: str, t_in: float, t_out: float) -> list[list]:
	"""Label windows in beat time from the take's STATE lines, short flickers merged away."""
	marks = states(take)
	windows = []
	current = label_for("foot")
	for t, words in marks:
		if t <= t_in:
			current = label_for(words)
	start = 0.0
	for t, words in marks:
		if t_in < t < t_out:
			lab = label_for(words)
			if lab != current:
				windows.append([start, t - t_in, current[0], current[1]])
				start, current = t - t_in, lab
	windows.append([start, t_out - t_in, current[0], current[1]])
	merged: list[list] = []
	for w in windows:
		if merged and (w[1] - w[0] < MIN_LABEL or (merged[-1][2], merged[-1][3]) == (w[2], w[3])):
			merged[-1][1] = w[1]
		else:
			merged.append(w)
	if len(merged) > 1 and merged[0][1] - merged[0][0] < MIN_LABEL:
		merged[1][0] = merged[0][0]
		merged.pop(0)
	return merged


def with_note(w: list, a: float, b: float, note: str) -> list[list]:
	"""The label window w, split so the part inside [a, b] carries the note as its subline."""
	if w[1] <= a or w[0] >= b:
		return [w]
	parts = [[w[0], a, w[2], w[3]]] if w[0] < a else []
	parts.append([max(w[0], a), min(w[1], b), w[2], note])
	if w[1] > b:
		parts.append([b, w[1], w[2], w[3]])
	return parts


def cut(beat: dict) -> None:
	take, t_in, t_out = beat["take"], float(beat["in"]), float(beat["out"])
	first, frames = round(t_in * FPS), round((t_out - t_in) * FPS)
	labels = beat.get("labels")
	if labels is None:
		labels = auto_labels(take, t_in, t_out)
	elif "auto_after" in beat:
		after = float(beat["auto_after"])
		labels = labels + [[w[0] + after, w[1] + after, w[2], w[3]]
			for w in auto_labels(take, t_in + after, t_out)]
	labels = labels + beat.get("extra", [])
	for a, b, note in beat.get("notes", []):
		labels = [part for w in labels for part in with_note(w, a, b, note)]
	src = TAKES / f"{take}.mp4"
	MEDIA.mkdir(parents=True, exist_ok=True)
	inputs = ["-i", str(src)]
	size = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
		"stream=width,height", "-of", "csv=p=0", str(src)], capture_output=True, text=True,
		check=True).stdout.strip()
	place = "" if size == f"{W},{H}" else (f",scale={PICTURE_W}:{H}:flags=lanczos,"
		f"pad={W}:{H}:(ow-iw)/2:0:black")
	chain = [f"[0:v]trim=start_frame={first}:end_frame={first + frames},setpts=PTS-STARTPTS"
		f"{place}[v0]"]
	last = "v0"
	index = 1
	for a, b, text, sub in labels:
		main = chip(text, True, LABEL_PX, "Semibold")
		inputs += ["-i", str(main)]
		mw = Image.open(main).size[0]
		x = W - MARGIN_R - mw
		chain.append(f"[{last}][{index}:v]overlay={x}:{MARGIN_T}:enable='between(t,{a:.3f},{b:.3f})'[v{index}]")
		last, index = f"v{index}", index + 1
		if sub:
			s = chip(sub, False, SUB_PX, "Medium")
			inputs += ["-i", str(s)]
			sw = Image.open(s).size[0]
			chain.append(f"[{last}][{index}:v]overlay={x - GAP - sw}:{MARGIN_T}:"
				f"enable='between(t,{a:.3f},{b:.3f})'[v{index}]")
			last, index = f"v{index}", index + 1
	out = MEDIA / f"{beat['id']}.mp4"
	cmd = ["ffmpeg", "-v", "error", "-y"] + inputs + ["-filter_complex", ";".join(chain), "-map",
		f"[{last}]", "-frames:v", str(frames), "-r", str(FPS), "-c:v", "libx264", "-preset", "medium",
		"-crf", "16", "-pix_fmt", "yuv420p", "-an", str(out)]
	subprocess.run(cmd, check=True)
	subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(src), "-af",
		f"atrim=start={first / FPS:.6f}:end={(first + frames) / FPS:.6f},asetpts=PTS-STARTPTS",
		"-vn", "-ac", "2", "-ar", "48000", "-c:a", "pcm_s16le", str(MEDIA / f"{beat['id']}.game.wav")],
		check=True)
	(MEDIA / f"{beat['id']}.labels.json").write_text(json.dumps({"take": take, "in": t_in,
		"out": t_out, "frames": frames, "labels": labels}, indent=1))
	print(f"{beat['id']}: {take} {t_in:.2f}-{t_out:.2f} s, {frames} frames, {len(labels)} labels")


def main() -> None:
	cuts = json.loads((REEL / "build" / "cuts.json").read_text())
	wanted = set(sys.argv[1:])
	for beat in cuts["beats"]:
		if not wanted or beat["id"] in wanted:
			cut(beat)


if __name__ == "__main__":
	main()
