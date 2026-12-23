#!/usr/bin/env python3
"""Lays the game's voices (C94) into the sound of beats cut from takes recorded before them.

The game speaks each subtitled line in its speaker's voice (game/features/audio/voices/, generated
by tools/make_voices_elevenlabs.py) the moment the line's subtitle shows. A take recorded before
the voices has the subtitles but not the voices, and its log records each subtitle's physics frame
("FILM <frame> subtitle: SPEAKER: words"). For each beat named, this script finds the subtitles
inside the beat's window of its take, and mixes each line's voice file into the beat's game sound
(media/<beat>.game.wav) at the subtitle's moment, at the game's own level for voices (unity, as
voice_player.gd plays them on the Master bus). The beat's sound without the voices is kept as
media/<beat>.game.dry.wav, and is always the source, so running the script again never doubles a
voice. A line whose voice the game doesn't have (a stage direction) is left silent, as in the game.

Usage, from the repository root:
    python3 youtube/claude-liam-blackridge-walkthrough/build/voice_overlay.py B29 B30 ...
"""
import importlib.util
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
REEL = REPO / "youtube" / "claude-liam-blackridge-walkthrough"
MEDIA = REEL / "media"
LOGS = REEL / "capture" / "logs"
VOICES = REPO / "game" / "features" / "audio" / "voices"
PHYSICS = 60
SUBTITLE = re.compile(r"^FILM\s+(\d+)\s+subtitle: ([A-Z][A-Z .']*): (.+)$")


def voice_slug():
    spec = importlib.util.spec_from_file_location(
        "make_voices", REPO / "tools" / "make_voices_elevenlabs.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.slug


def subtitles(take: str, t_in: float, t_out: float) -> list:
    found = []
    for line in (LOGS / f"{take}.log").read_text(errors="replace").splitlines():
        match = SUBTITLE.match(line.strip())
        if match:
            at = int(match.group(1)) / PHYSICS
            if t_in <= at < t_out:
                found.append((at - t_in, match.group(2), match.group(3)))
    return found


def overlay(beat: str, slug) -> None:
    labels = json.loads((MEDIA / f"{beat}.labels.json").read_text())
    take, t_in, t_out = labels["take"], float(labels["in"]), float(labels["out"])
    wet, dry = MEDIA / f"{beat}.game.wav", MEDIA / f"{beat}.game.dry.wav"
    if not dry.exists():
        shutil.copyfile(wet, dry)
    lines = subtitles(take, t_in, t_out)
    inputs, chains, mixed = ["-i", str(dry)], [], []
    for at, speaker, words in lines:
        voice = VOICES / f"{slug(speaker, words)}.wav"
        if not voice.exists():
            print(f"  {beat}: no voice for {speaker}: {words[:40]}")
            continue
        index = len(inputs) // 2
        inputs += ["-i", str(voice)]
        delay = int(round(at * 1000))
        chains.append(f"[{index}:a]aresample=48000,aformat=channel_layouts=stereo,"
                      f"adelay={delay}|{delay}[v{index}]")
        mixed.append(f"[v{index}]")
        print(f"  {beat}: {at:6.2f} s  {speaker}: {words[:50]}")
    if not mixed:
        shutil.copyfile(dry, wet)
        print(f"{beat}: no voiced line in {take} {t_in:.2f}-{t_out:.2f} s")
        return
    graph = ";".join(chains + [f"[0:a]{''.join(mixed)}amix=inputs={len(mixed) + 1}:"
                               "duration=first:normalize=0[out]"])
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + inputs + ["-filter_complex", graph, "-map",
                    "[out]", "-ac", "2", "-ar", "48000", "-c:a", "pcm_s16le", str(wet)],
                   check=True)
    print(f"{beat}: {len(mixed)} voiced lines laid into {take} {t_in:.2f}-{t_out:.2f} s")


def main() -> None:
    slug = voice_slug()
    for beat in sys.argv[1:]:
        overlay(beat, slug)


if __name__ == "__main__":
    main()
