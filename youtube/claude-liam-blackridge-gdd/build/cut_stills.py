#!/usr/bin/env python3
"""Cuts this reel's held frames and composites from the walkthrough's 4K takes.

Each still is one frame of a scripted-input take (captures/a10/takes4k/<take>.mp4, padded to
3840x2160 by youtube/claude-liam-blackridge-walkthrough/capture/scripts/pad_takes.sh), cut at the
take time below. Each time was chosen from the take's log (its FILM and STATE lines) and the frame
was read before it was kept. A still is the game's own picture at its native 3420x2148, with the
padding cropped away and nothing scaled or retimed. The two crops are labelled CROP on the image.
The composites (SHOTLIST.md) set stills in a grid, every pixel of each still kept whole, with each
cell's label beneath it: its layer, "held frame", the take and the time. Everything is written to
media/stills/ (ignored by Git), and stills.json records each image's take, time, size and SHA-256
for SHOTLIST.md (make_reel.py). --publish copies them to Brutalist's
runtime/remotion/public/blackridge-gdd/ for the render; it writes inside the toolkit, so it runs
only with the author's OK.
Usage, from the repository root:
  python3 youtube/claude-liam-blackridge-gdd/build/cut_stills.py [--publish] [name ...]
"""
import argparse
import hashlib
import json
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
TAKES = REPO / "captures" / "a10" / "takes4k"
OUT = REEL / "media" / "stills"
PUBLIC = Path.home() / "Desktop" / "brutalist.art" / "runtime" / "remotion" / "public" / "blackridge-gdd"
NATIVE = "crop=3420:2148:210:6"
FONT = "/System/Library/Fonts/SFNS.ttf"
INK = (24, 22, 18)
CREAM = (250, 249, 245)
SPARK = (217, 119, 87)
GROUND = (243, 235, 221)

# name: (take, take seconds, crop in the native picture (x, y, w, h) or None, layer)
STILLS = {
	"g1a_van_rain_night": ("night_freight_t1", 88.0, None, "Mission 1"),
	"a5_dimming": ("night_freight_t1", 112.0, None, "A5 shader"),
	"a5_foggy_windshield": ("night_freight_t1", 114.0, None, "A5 shader"),
	"a6_wiper_flick": ("night_freight_t1", 105.0, None, "A6 particles"),
	"a6_roof_spill": ("night_freight_t1", 152.0, None, "A6 particles"),
	"a6_lamp_rain": ("night_freight_t1", 86.6, None, "A6 particles"),
	"a6_exhaust": ("night_freight_t1", 87.6, None, "A6 particles"),
	"a7_ring": ("night_freight_t1", 118.6, None, "A7 animation"),
	"a7_enter_van": ("night_freight_t1", 82.0, None, "A7 animation"),
	"a7_shock": ("night_freight_t2", 67.0, None, "A7 animation"),
	"a7_reload": ("last_run_t10", 35.0, None, "A7 animation"),
	"a9_patrol_guards_f3": ("wrong_cargo_t6b", 43.6, None, "A9 game AI"),
	"a9_armed_men_f3": ("last_run_t8a", 496.0, None, "A9 game AI"),
	"a10_mission_title": ("last_run_t8b", 379.2, None, "A10"),
	"a10_dial_g": ("wrong_cargo_t5", 6.0, None, "A10"),
	"a10_meters_strip": ("last_run_t8a", 490.0, None, "A10"),
	"a10_made_prop": ("last_run_t8a", 494.5, None, "A10"),
	"a10_derelict_corner": ("last_run_t8a", 450.0, None, "A10"),
	"a10_family_home": ("last_run_t10", 200.0, None, "A10"),
	"g3b_dial_g_crop": ("wrong_cargo_t5", 6.0, (2740, 1470, 640, 650), "A10"),
	"g4_watcher": ("last_run_t10", 299.5, None, "The ending"),
	"g5a_patrol_guard_f3": ("wrong_cargo_t6b", 94.55, (1000, 120, 1600, 1650), "A9 game AI"),
	"g6_continue_after_relaunch": ("night_freight_t4", 4.0, None, "Saving"),
	"g7_title_focus": ("night_freight_t1", 1.0, None, "Front door"),
	"g7_controls_card": ("night_freight_t1", 10.6, None, "Front door"),
}

COMPOSITES = {
	"g2b_a5_a6_grid": (3, ["a5_dimming", "a5_foggy_windshield", "a6_wiper_flick",
		"a6_roof_spill", "a6_lamp_rain", "a6_exhaust"]),
	"g2c_a7_a9_grid": (3, ["a7_ring", "a7_enter_van", "a7_shock", "a7_reload",
		"a9_patrol_guards_f3", "a9_armed_men_f3"]),
	"g2d_a10_grid": (3, ["a10_mission_title", "a10_dial_g", "a10_meters_strip",
		"a10_made_prop", "a10_derelict_corner", "a10_family_home"]),
	"g7_front_door_pair": (2, ["g7_title_focus", "g7_controls_card"]),
}
WIDTH = 3420
GUTTER = 12
LABEL_PX = 46


def sha(path: Path) -> str:
	h = hashlib.sha256()
	with path.open("rb") as f:
		for block in iter(lambda: f.read(1 << 20), b""):
			h.update(block)
	return h.hexdigest()


def font(px: int, weight: str) -> ImageFont.FreeTypeFont:
	f = ImageFont.truetype(FONT, px)
	try:
		f.set_variation_by_name(weight)
	except (OSError, ValueError):
		pass
	return f


def cut(name: str) -> dict | None:
	take, t, box, layer = STILLS[name]
	if t is None:
		print(f"{name}: no time chosen yet ({take})")
		return None
	src = TAKES / f"{take}.mp4"
	out = OUT / f"{name}.png"
	vf = NATIVE + (f",crop={box[2]}:{box[3]}:{box[0]}:{box[1]}" if box else "")
	subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-ss", f"{t:.3f}", "-i", str(src),
		"-frames:v", "1", "-vf", vf, str(out)], check=True)
	if box:
		im = Image.open(out).convert("RGB")
		d = ImageDraw.Draw(im)
		f = font(44, "Semibold")
		w = d.textlength("CROP", font=f)
		d.rounded_rectangle((16, 16, 16 + w + 40, 16 + 64), radius=10, fill=INK)
		d.text((36, 26), "CROP", font=f, fill=CREAM)
		im.save(out)
	size = Image.open(out).size
	print(f"{name}: {take} at {t:.2f} s, {size[0]}x{size[1]}" + (" (crop)" if box else ""))
	return {"take": take, "take_s": t, "crop": box, "layer": layer, "size": list(size),
		"take_sha256": None, "sha256": sha(out)}


def composite(name: str, record: dict) -> dict | None:
	cols, cells = COMPOSITES[name]
	if any(c not in record for c in cells):
		print(f"{name}: waiting for {', '.join(c for c in cells if c not in record)}")
		return None
	rows = (len(cells) + cols - 1) // cols
	cell_w = (WIDTH - GUTTER * (cols - 1)) // cols
	cell_h = round(cell_w * 2148 / 3420)
	label_h = LABEL_PX * 2 + 34
	height = rows * (cell_h + label_h) + GUTTER * (rows - 1)
	im = Image.new("RGB", (WIDTH, height), GROUND)
	d = ImageDraw.Draw(im)
	top_f, sub_f = font(LABEL_PX, "Semibold"), font(LABEL_PX - 4, "Medium")
	for i, cell in enumerate(cells):
		r, c = divmod(i, cols)
		x = c * (cell_w + GUTTER)
		y = r * (cell_h + label_h + GUTTER)
		still = Image.open(OUT / f"{cell}.png").convert("RGB").resize((cell_w, cell_h), Image.LANCZOS)
		im.paste(still, (x, y))
		info = record[cell]
		d.rectangle((x, y + cell_h, x + cell_w - 1, y + cell_h + label_h - 1), fill=INK)
		d.rectangle((x, y + cell_h, x + 7, y + cell_h + label_h - 1), fill=SPARK)
		d.text((x + 26, y + cell_h + 12), f"{info['layer']} · held frame", font=top_f, fill=CREAM)
		d.text((x + 26, y + cell_h + 16 + LABEL_PX), f"{info['take']} at {info['take_s']:.1f} s",
			font=sub_f, fill=CREAM)
	out = OUT / f"{name}.png"
	im.save(out)
	print(f"{name}: {len(cells)} cells, {WIDTH}x{height}")
	return {"cells": cells, "size": [WIDTH, height], "sha256": sha(out)}


def main() -> None:
	ap = argparse.ArgumentParser()
	ap.add_argument("--publish", action="store_true")
	ap.add_argument("names", nargs="*")
	a = ap.parse_args()
	OUT.mkdir(parents=True, exist_ok=True)
	path = OUT / "stills.json"
	record = json.loads(path.read_text()) if path.exists() else {}
	for name in STILLS:
		if a.names and name not in a.names:
			continue
		got = cut(name)
		if got:
			record[name] = got
	take_sha = {}
	for line in (REPO / "youtube" / "claude-liam-blackridge-walkthrough" / "capture" / "logs" /
			"pad_takes.log").read_text().splitlines():
		if ": " in line and "after " in line:
			take_sha[line.split(":", 1)[0]] = line.rsplit("after ", 1)[1].strip()
	for name, info in record.items():
		if "take" in info:
			info["take_sha256"] = take_sha.get(info["take"])
	for name in COMPOSITES:
		got = composite(name, record)
		if got:
			record[name] = got
	path.write_text(json.dumps(record, indent=1) + "\n")
	if a.publish:
		PUBLIC.mkdir(parents=True, exist_ok=True)
		for name in record:
			shutil.copyfile(OUT / f"{name}.png", PUBLIC / f"{name}.png")
		print(f"published {len(record)} images to {PUBLIC}")


if __name__ == "__main__":
	main()
