"""Visual QC frames: for each beat given (or every rendered beat), frames at 15, 50 and 85% of its
media, tiled 3 across at 1280 px each, written to _qc/frames/<BID>.png for reading.
Run: python3 build/qcframes.py [B03 B04 ...]
"""
import subprocess
import sys
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
out = REEL / "_qc" / "frames"
out.mkdir(parents=True, exist_ok=True)
beats = sys.argv[1:] or sorted(p.stem for p in (REEL / "media").glob("B*.mp4"))
for bid in beats:
    media = REEL / "media" / f"{bid}.mp4"
    if not media.exists():
        print(f"{bid}: no media")
        continue
    n = int(subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-count_packets",
                            "-show_entries", "stream=nb_read_packets", "-of", "csv=p=0", str(media)],
                           capture_output=True, text=True).stdout.strip())
    picks = "+".join(f"eq(n\\,{int(n * f)})" for f in (0.15, 0.5, 0.85))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(media), "-vf",
                    f"select='{picks}',scale=1280:-1,tile=3x1", "-frames:v", "1",
                    str(out / f"{bid}.png")], check=True)
    print(f"{bid}: {n} frames -> _qc/frames/{bid}.png")
