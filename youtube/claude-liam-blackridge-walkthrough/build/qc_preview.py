#!/usr/bin/env python3
"""Runs Brutalist's final frame check on the cut beats before the long 4K encode.

`./art final` runs runtime/qc/final_frame_check.py only after the whole film is encoded, so a beat
it would refuse costs the encode. This samples each beat's media/<beat>.mp4 at the same points the
check samples the finished film (50% and 85% of the beat), names the frames as it does
(<beat>_50.png, <beat>_85.png), and runs the check on them with the beat sheet, so each beat's
declarations (qc.full_bleed, qc.contrast_regions) apply as they will in the final. The frames are
deleted afterwards; the check's report is kept as _qc/PREVIEW.md.
Run from the repository root:
  python3 youtube/claude-liam-blackridge-walkthrough/build/qc_preview.py [beat ...]
"""
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
BRUTALIST = Path.home() / "Desktop" / "brutalist.art"
GATE = BRUTALIST / "runtime" / "qc" / "final_frame_check.py"
PYTHON = BRUTALIST / ".venv" / "bin" / "python3"
FRACS = (0.5, 0.85)


def main() -> int:
	wanted = set(sys.argv[1:])
	sheet = json.loads((REEL / "beat_sheet.json").read_text())
	(REEL / "_qc").mkdir(exist_ok=True)
	with tempfile.TemporaryDirectory(prefix="preview-", dir=REEL / "_qc") as scratch:
		frames = Path(scratch)
		sampled = []
		for beat in sheet["beats"]:
			bid = beat["beat_id"]
			media = REEL / "media" / f"{bid}.mp4"
			if (wanted and bid not in wanted) or not media.exists():
				continue
			dur = float(beat.get("render_duration_s") or beat.get("actual_duration_s"))
			for fr in FRACS:
				out = frames / f"{bid}_{int(fr * 100)}.png"
				subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-ss", f"{dur * fr:.6f}",
					"-i", str(media), "-frames:v", "1", str(out)], check=True)
			sampled.append(bid)
		result = subprocess.run([str(PYTHON), str(GATE), str(REEL), "--frames-dir", str(frames),
			"--sheet", str(REEL / "beat_sheet.json"), "--quiet"])
		report = frames / "REPORT.md"
		if report.exists():
			shutil.copyfile(report, REEL / "_qc" / "PREVIEW.md")
	print(f"frame check on {len(sampled)} beats ({' '.join(sampled)}): exit {result.returncode}; "
		f"report _qc/PREVIEW.md")
	return result.returncode


if __name__ == "__main__":
	sys.exit(main())
