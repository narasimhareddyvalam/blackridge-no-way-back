#!/usr/bin/env python3
"""Builds the walkthrough's master track, build/master.wav: Liam over the game's own sound.

Brutalist's compositor strips each clip's audio, and its supported way to keep a game's sound is an
explicit master track (`./art final --audio`), which must match the whole timeline. So, beat by
beat in beat_sheet.json order: a bookend is Liam alone (the outro card too, as OUTRO-LOCK.md asks);
a silent gameplay beat is the game's sound for exactly its frames (media/<beat>.game.wav, cut by
build/edit.py); a narrated gameplay beat is the game's sound with Liam laid in at the beat's
`narration_at_s`, the game ducked under his voice by side-chain compression and back when he
stops. The beats are joined end to end (PCM, no drift) and the whole is normalised to -20 LUFS
integrated, true peak -1.5 dBTP (Brutalist's loudness window: -28 to -18 LUFS, peak at most -1).
Run from the repository root:  python3 youtube/claude-liam-blackridge-walkthrough/build/mix.py [sheet]
"""
import json
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
WORK = REEL / "build" / "mix_work"
RATE = 48000


def run(cmd: list) -> None:
	subprocess.run(["ffmpeg", "-v", "error", "-y"] + cmd, check=True)


def duration(beat: dict) -> float:
	return float(beat.get("render_duration_s") or beat["actual_duration_s"])


def main() -> None:
	name = sys.argv[1] if len(sys.argv) > 1 else "beat_sheet.json"
	sheet = json.loads((REEL / name).read_text())
	WORK.mkdir(parents=True, exist_ok=True)
	parts = []
	total = 0.0
	for beat in sheet["beats"]:
		bid, dur = beat["beat_id"], duration(beat)
		out = WORK / f"{bid}.wav"
		narration = REEL / beat.get("audio_file", f"mp3/beat-{bid}.mp3")
		game = REEL / "media" / f"{bid}.game.wav"
		fmt = f"aresample={RATE},aformat=sample_fmts=fltp:channel_layouts=stereo"
		if beat.get("act") != "PLAY":
			run(["-i", str(narration), "-af", f"{fmt},apad,atrim=0:{dur:.6f}", "-ar", str(RATE),
				"-ac", "2", "-c:a", "pcm_s16le", str(out)])
		elif beat.get("silent") or not beat.get("narration_text"):
			run(["-i", str(game), "-af", f"{fmt},apad,atrim=0:{dur:.6f}", "-ar", str(RATE), "-ac", "2",
				"-c:a", "pcm_s16le", str(out)])
		else:
			at = int(round(float(beat.get("narration_at_s", 0.3)) * 1000))
			graph = (f"[1:a]{fmt},adelay={at}|{at},apad,atrim=0:{dur:.6f},asplit=2[key][voice];"
				f"[0:a]{fmt},apad,atrim=0:{dur:.6f}[game];"
				f"[game][key]sidechaincompress=threshold=0.012:ratio=12:attack=30:release=450[ducked];"
				f"[ducked][voice]amix=inputs=2:duration=first:normalize=0[mix]")
			run(["-i", str(game), "-i", str(narration), "-filter_complex", graph, "-map", "[mix]",
				"-ar", str(RATE), "-ac", "2", "-c:a", "pcm_s16le", str(out)])
		parts.append(out)
		total += dur
	listing = WORK / "parts.txt"
	listing.write_text("".join(f"file '{p}'\n" for p in parts))
	joined = WORK / "joined.wav"
	run(["-f", "concat", "-safe", "0", "-i", str(listing), "-c:a", "pcm_s16le", str(joined)])
	master = REEL / "build" / ("master.wav" if name == "beat_sheet.json" else name.replace(".json", ".wav"))
	run(["-i", str(joined), "-af", "loudnorm=I=-20:TP=-1.5:LRA=11", "-ar", str(RATE), "-ac", "2",
		"-c:a", "pcm_s16le", str(master)])
	probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of",
		"csv=p=0", str(master)], capture_output=True, text=True, check=True).stdout.strip()
	print(f"master.wav: {len(parts)} beats, timeline {total:.3f} s, file {float(probe):.3f} s")


if __name__ == "__main__":
	main()
