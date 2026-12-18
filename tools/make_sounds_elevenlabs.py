"""Generate the game's sounds with ElevenLabs (rework Plan G, task 4; C80: "ElevenLabs, as you
planned", the author's plan of 2026-10-18 in docs/AUDIO.md). Written for the game by Claude Code.

Each sound below is asked of ElevenLabs' sound generation with the prompt recorded here (and in
docs/AUDIO.md), then made ready for the game with ffmpeg: mono, 16-bit, 44.1 kHz; a one-shot's
leading silence trimmed, its tail faded; a loop's end crossfaded into its start so it loops without
a seam; each brought to a set peak. Files keep the names the game already plays, so nothing in the
game changes; the synthesised placeholders are replaced. Each sound as ElevenLabs gave it is kept in
source_assets/audio/elevenlabs/ (docs/AUDIO.md: preserve the generated original).

The key is read from ~/.elevenlabs_key (never printed, never in the repository). Generation spends
the author's ElevenLabs credits: about 40 sounds. Run from the repository root:
    python3 tools/make_sounds_elevenlabs.py --list        # the plan, nothing sent
    python3 tools/make_sounds_elevenlabs.py               # every sound
    python3 tools/make_sounds_elevenlabs.py step_wet_2    # named ones only
Afterwards, import (Godot --headless --path game --import) and run the sound checks.
"""

import json
import pathlib
import subprocess
import sys
import tempfile
import urllib.request

KEY = pathlib.Path.home() / ".elevenlabs_key"
RAW = pathlib.Path("source_assets/audio/elevenlabs")
ENDPOINT = "https://api.elevenlabs.io/v1/sound-generation"
FIRST = "game/features/audio/first_drive/"
FOLEY = "game/features/audio/foley/"
RATE = 44100
PEAK_DB = -3.0
CROSSFADE = 0.5

# name: (file, prompt, seconds asked, loop, longest kept)
SOUNDS = {
    "engine": (FIRST + "engine.wav", "Diesel delivery van engine idling steadily, heard from inside "
               "the closed cab, low even rumble, no revving, constant", 8.0, True, 8.0),
    "rain": (FIRST + "rain.wav", "Heavy steady rain falling on a wet asphalt road at night, "
             "outdoors, no thunder, no wind gusts, constant", 12.0, True, 12.0),
    "cabin_rain": (FIRST + "cabin_rain.wav", "Heavy rain drumming on the metal roof of a van, heard "
                   "from inside the closed cab, muffled, constant", 12.0, True, 12.0),
    "tires": (FIRST + "tires.wav", "Van tyres rolling on a wet road, steady hiss and spray, heard "
              "from inside the cab, constant", 8.0, True, 8.0),
    "wind": (FIRST + "wind.wav", "Wind rushing past a moving van at road speed, steady, no gusts",
             8.0, True, 8.0),
    "skid": (FIRST + "skid.wav", "Van tyres skidding on wet asphalt, a sustained screech", 4.0,
             True, 4.0),
    "horn": (FIRST + "horn.wav", "A delivery van's horn held down, one steady mid-pitched tone",
             3.0, True, 2.0),
    "wiper": (FIRST + "wiper.wav", "One windshield wiper sweep across wet glass, rubber squeak and "
              "a soft motor whir", 1.0, False, 0.6),
    "window": (FIRST + "window.wav", "A van's electric window motor running as the glass slides down",
               2.5, False, 2.0),
    "indicator_on": (FIRST + "indicator_on.wav", "One click of a car's turn signal relay, a single "
                     "crisp tick", 0.5, False, 0.12),
    "indicator_off": (FIRST + "indicator_off.wav", "One softer tock of a car's turn signal relay",
                      0.5, False, 0.1),
    "door_latch": (FIRST + "door_latch.wav", "A van's steel door shut firmly, a solid clunk as the "
                   "latch catches", 1.0, False, 0.8),
    "door_stay": (FIRST + "door_stay.wav", "A metal door stay catching a van's rear door folded back, "
                  "a hollow knock", 0.8, False, 0.6),
    "collision": (FIRST + "collision.wav", "A van bumping hard into a metal barrier, a crunch and a "
                  "thud", 1.5, False, 1.2),
    "engine_tick": (FIRST + "engine_tick.wav", "One metallic tick of a hot engine cooling down", 0.5,
                    False, 0.2),
    "phone_ring": (FIRST + "phone_ring.wav", "A basic mobile phone ringing, a simple repeating "
                   "electronic ring", 4.0, True, 4.0),
    "call_connect": (FIRST + "call_connect.wav", "A phone call connecting, a short electronic beep",
                     0.6, False, 0.4),
    "call_end": (FIRST + "call_end.wav", "A phone call ending, two short electronic beeps", 0.8,
                 False, 0.6),
    "breathing": (FIRST + "breathing.wav", "A man breathing hard after running, close, steady", 6.0,
                  True, 6.0),
    "ignition": (FOLEY + "ignition.wav", "A diesel van starting: the starter motor cranks briefly, "
                 "then the engine catches and settles to idle", 3.0, False, 2.5),
    "handbrake": (FOLEY + "handbrake.wav", "A car's handbrake lever pulled up, a quick run of ratchet "
                  "clicks", 1.0, False, 0.6),
    "cab_door_open": (FOLEY + "cab_door_open.wav", "A van's driver door handle pulled and the door "
                      "opening, latch click and a little hinge creak", 1.0, False, 0.8),
}
STEPS = {
    "wet": "One footstep of a work boot on wet asphalt in the rain, a small splash",
    "concrete": "One footstep of a work boot on a dry concrete floor, close",
    "metal": "One footstep of a work boot on a van's metal floor, a hollow clang",
    "gravel": "One footstep of a work boot on loose wet gravel, a crunch",
    "grass": "One footstep of a work boot on wet grass, a soft swish",
    "wood": "One footstep of a work boot on a wooden porch deck, a hollow knock",
}
for surface, prompt in STEPS.items():
    for take in (1, 2, 3):
        suffix = "" if take == 1 else "_%d" % take
        SOUNDS["step_%s%s" % (surface, suffix)] = (FOLEY + "step_%s%s.wav" % (surface, suffix),
                                                   prompt, 0.6, False, 0.45)


def ask(key, prompt, seconds):
    body = json.dumps({"text": prompt, "duration_seconds": seconds,
                       "prompt_influence": 0.45}).encode()
    request = urllib.request.Request(ENDPOINT, data=body, method="POST", headers={
        "xi-api-key": key, "Content-Type": "application/json", "Accept": "audio/mpeg"})
    with urllib.request.urlopen(request, timeout=120) as reply:
        return reply.read()


def ffmpeg(args):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error"] + args, check=True)


def finish(source, target, loop, longest):
    ready = ["-ac", "1", "-ar", str(RATE), "-sample_fmt", "s16"]
    with tempfile.TemporaryDirectory() as scratch:
        flat = pathlib.Path(scratch) / "flat.wav"
        if loop:
            ffmpeg(["-i", str(source), "-t", str(longest + CROSSFADE)] + ready + [str(flat)])
            length = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries",
                                           "format=duration", "-of", "csv=p=0", str(flat)],
                                          capture_output=True, text=True,
                                          check=True).stdout.strip())
            x = CROSSFADE
            graph = ("[0]asplit=3[a][b][c];[a]atrim=%f:%f,asetpts=PTS-STARTPTS[body];"
                     "[b]atrim=%f:%f,asetpts=PTS-STARTPTS[tail];"
                     "[c]atrim=0:%f,asetpts=PTS-STARTPTS[head];"
                     "[tail][head]acrossfade=d=%f:c1=tri:c2=tri[join];"
                     "[body][join]concat=n=2:v=0:a=1,volume=0dB[out]"
                     % (x, length - x, length - x, length, x, x))
            shaped = pathlib.Path(scratch) / "shaped.wav"
            ffmpeg(["-i", str(flat), "-filter_complex", graph, "-map", "[out]"] + ready
                   + [str(shaped)])
        else:
            shaped = pathlib.Path(scratch) / "shaped.wav"
            ffmpeg(["-i", str(source), "-af", "silenceremove=start_periods=1:"
                    "start_threshold=-45dB,atrim=0:%f,afade=t=out:st=%f:d=0.03"
                    % (longest, max(longest - 0.03, 0.0))] + ready + [str(shaped)])
        peak = subprocess.run(["ffmpeg", "-i", str(shaped), "-af", "volumedetect", "-f", "null",
                               "-"], capture_output=True, text=True).stderr
        top = 0.0
        for line in peak.splitlines():
            if "max_volume" in line:
                top = float(line.split("max_volume:")[1].split("dB")[0])
        ffmpeg(["-i", str(shaped), "-af", "volume=%fdB" % (PEAK_DB - top)] + ready
               + [str(target)])


def main():
    wanted = [name for name in sys.argv[1:] if not name.startswith("--")]
    plan = {name: SOUNDS[name] for name in (wanted or SOUNDS)}
    if "--list" in sys.argv:
        for name, (path, prompt, seconds, loop, longest) in plan.items():
            print("%-18s %-44s %4.1fs %s  %s" % (name, path, seconds, "loop" if loop else "once",
                                                 prompt))
        print("%d sounds" % len(plan))
        return
    if not KEY.exists():
        sys.exit("No key: put the ElevenLabs key in ~/.elevenlabs_key (chmod 600) first.")
    key = KEY.read_text().strip()
    RAW.mkdir(parents=True, exist_ok=True)
    for name, (path, prompt, seconds, loop, longest) in plan.items():
        raw = RAW / (name + ".mp3")
        raw.write_bytes(ask(key, prompt, seconds))
        target = pathlib.Path(path)
        target.parent.mkdir(parents=True, exist_ok=True)
        finish(raw, target, loop, longest)
        print("SOUND: %s -> %s (as generated: %s)" % (name, path, raw))


if __name__ == "__main__":
    main()
