#!/usr/bin/env python3
"""Lets Brutalist's compositor use the cut gameplay beats as its clips, by hard link, not a copy.

`./art final` (runtime/scripts/compile.py) first encodes every beat again into clips/<beat>.mp4 at
the timeline's size and rate (libx264 CRF 12, which it calls near-visually-lossless), then joins the
clips and encodes the film (CRF 16). For this film's 22 minutes of 4K night rain that cache is a
second full copy of the pictures, about 10 GB, more than this Mac's disk holds beside the takes.
The cut gameplay beats (build/edit.py) already are what that step makes: 3840x2160, yuv420p,
30 fps, H.264, video only, starting at 0, exactly round(duration x fps) frames. So for each gameplay
beat whose media/<beat>.mp4 is checked to be exactly that, this hard-links clips/<beat>.mp4 to it and
records the cache key compile.py computes for it (from compile.py's own functions), and compile.py
then uses the beat as its clip instead of encoding it again: no second copy, one generation of
encoding fewer. A beat that does not match is left for compile.py to encode as usual, and so are the
bookends. The join, the film's encode and every check after it run unchanged.
Run from the repository root, after make_sheet.py and before `./art final`:
  python3 youtube/claude-liam-blackridge-walkthrough/build/seed_clips.py [--height 2160] [--fps 30]
"""
import argparse
import copy
import json
import os
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
sys.path.insert(0, str(Path.home() / "Desktop" / "brutalist.art" / "runtime" / "scripts"))
import compile as art  # noqa: E402  (Brutalist's runtime/scripts/compile.py)


def probe(path: Path) -> dict:
	out = subprocess.run(["ffprobe", "-v", "error", "-show_entries",
		"stream=codec_type,codec_name,width,height,pix_fmt,r_frame_rate,nb_frames,start_time",
		"-of", "json", str(path)], capture_output=True, text=True, check=True).stdout
	return json.loads(out)


def main() -> int:
	ap = argparse.ArgumentParser()
	ap.add_argument("--height", type=int, default=2160)
	ap.add_argument("--fps", type=int, default=30)
	a = ap.parse_args()
	sheet = copy.deepcopy(json.loads((REEL / "beat_sheet.json").read_text()))
	art.prepare_timeline(REEL, sheet, a.fps)
	num, den = (int(x) for x in sheet.get("metadata", {}).get("aspect_ratio", "16:9").split(":"))
	h = a.height
	w = int(round(h * num / den / 2) * 2)
	fit = sheet.get("metadata", {}).get("fit", "crop")
	clips = REEL / "clips"
	clips.mkdir(exist_ok=True)
	manifest_path = clips / "manifest.json"
	manifest = json.loads(manifest_path.read_text()) if manifest_path.exists() else {}
	linked, left = [], []
	for b in sheet["beats"]:
		bid = b["beat_id"]
		if b.get("act") != "PLAY":
			continue
		src, status = art.resolve_slot(REEL, bid)
		dur = art.beat_duration(b)
		frames = round(dur * a.fps)
		reason = None
		if status != "VIDEO" or src.name != f"{bid}.mp4":
			reason = f"slot is {status}"
		else:
			streams = probe(src)["streams"]
			video = [s for s in streams if s.get("codec_type") == "video"]
			if len(streams) != 1 or len(video) != 1:
				reason = "not a single video stream"
			else:
				v = video[0]
				want = {"codec_name": "h264", "width": w, "height": h, "pix_fmt": "yuv420p",
					"r_frame_rate": f"{a.fps}/1", "nb_frames": str(frames)}
				bad = {k: v.get(k) for k, x in want.items() if v.get(k) != x}
				if bad or float(v.get("start_time", "1")) != 0.0:
					reason = f"differs: {bad or {'start_time': v.get('start_time')}}"
		if reason:
			left.append(f"{bid} ({reason})")
			continue
		shot = b.get("shot", {})
		key = (f"L4|{w}x{h}@{a.fps}|{fit}|report={art.is_source_report(b)}"
			f"|{dur:.3f}|{shot.get('motion', '')}"
			f"|{shot.get('focus', '')}|{shot.get('treatment', '')}|" + art.sha1(src))
		clip = clips / f"{bid}.mp4"
		if not (clip.exists() and os.path.samefile(clip, src)):
			if clip.exists():
				clip.unlink()
			os.link(src, clip)
		manifest[bid] = key
		linked.append(bid)
	tmp = manifest_path.with_suffix(".json.tmp")
	tmp.write_text(json.dumps(manifest, indent=2))
	os.replace(tmp, manifest_path)
	print(f"linked {len(linked)} gameplay beats as clips at {w}x{h}@{a.fps}: {' '.join(linked)}")
	if left:
		print(f"left for compile.py to encode: {'; '.join(left)}")
	return 0


if __name__ == "__main__":
	sys.exit(main())
