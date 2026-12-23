"""The game's voices, generated with ElevenLabs text to speech (C94; the author, 2026-12-20: "add
ethan and maya voice from eleven labs"; "where ever there are dialogues use a voice"). Written for
the game by Claude Code.

The lines come from the game itself: tools/voices/list_lines.gd reads them from the scripts'
constants, so each is spoken exactly as its subtitle shows it. Each unique line is asked of
ElevenLabs' text to speech in its speaker's voice (VOICES: ElevenLabs' premade voices, Claude
Code's choice for the author to change; the first a speaker's account offers), with the lines before and after it in its scene sent as
context so a conversation keeps its tone. It is made ready with ffmpeg: mono, 16-bit, 44.1 kHz
WAV, the silence before and after trimmed, brought to a set dialogue loudness (LOUDNESS). A
caller's lines in a phone call (Maya's, the father's) are passed through the telephone voice band,
300 to 3400 Hz (ITU-T G.712's voice channel), because Ethan hears them through a phone; his own
lines stay full range; a line said both on a call and face to face keeps the face-to-face voice.
The radio's appeal is passed through a broadcast receiver's narrower band
(RADIO_BAND, Claude Code's choice).
A timed scene's line longer than the time to its scene's next line is asked again faster
(ElevenLabs' speed setting, at most 1.2).

The files go to game/features/audio/voices/ as <speaker>_<first words>_<hash>.wav, and
voice_table.gd there maps each line to its file, its length and whether it is heard through a
phone. Each line as ElevenLabs gave it is kept in source_assets/audio/elevenlabs/ (ignored by
Git); a line whose original is there is not asked for again, so a stopped run costs nothing twice.
The key is read from ~/.elevenlabs_key (never printed, never in the repository); generation
spends the author's ElevenLabs credits. Run from the repository root:
    python3 tools/make_voices_elevenlabs.py --list      # the plan, nothing sent
    python3 tools/make_voices_elevenlabs.py             # every line not yet generated
    python3 tools/make_voices_elevenlabs.py --again maya_hey_still_working_3fa9c1 ...
Afterwards: Godot --headless --path game --import, then scripts/run-test.sh test_voices.gd 60.
"""

import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request

KEY = pathlib.Path.home() / ".elevenlabs_key"
GODOT = os.environ.get("GODOT", "/Applications/Godot.app/Contents/MacOS/Godot")
RAW = pathlib.Path("source_assets/audio/elevenlabs")
OUT = pathlib.Path("game/features/audio/voices")
TABLE = OUT / "voice_table.gd"
RES = "res://features/audio/voices/"
ENDPOINT = "https://api.elevenlabs.io/v1/text-to-speech/%s?output_format=mp3_44100_128"
MODEL = "eleven_multilingual_v2"
VOICES = {
    "ETHAN": [("iP95p4xoKVk53GoZ742B", "Chris: a natural, down-to-earth American man")],
    "MAYA": [("EXAVITQu4vr4xnSDxMaL", "Sarah: a young American woman, warm")],
    "ADRIAN": [("nPczCjzI2devNBz1zQrb", "Brian: a deep, resonant American man")],
    "LILY": [("cgSgspJ2msm6clMCkdW9", "Jessica: a young American woman, raised to a child's pitch"),
             ("FGY2WhTYpPnrIDTdsKH5", "Laura: a young American woman, raised to a child's pitch")],
    "DOCK HAND": [("CwhRBWXzGAHq8TQ4Fs17", "Roger: a laid-back, casual American man")],
    "FATHER": [("pqHfZKP75CvOlQylNhV4", "Bill: an older American man")],
    "RADIO": [("cjVigY5qzO86Huf0OWal", "Eric: a smooth American presenter"),
              ("onwK4e9ZLuTAKqWW03F9", "Daniel: a presenter")],
    "MAN": [("N2lVS1w4EtoT3dr4eOWO", "Callum: a husky, intense man"),
            ("JBFqnCBsd6RMkjVDRZzb", "George: a man")],
}
SETTINGS = {"stability": 0.4, "similarity_boost": 0.8, "style": 0.3, "use_speaker_boost": True}
PHONE_SETS = {"MAYA_CALL", "MAYA_CHECK_IN", "MAYA_ROUTE", "MAYA_PLEASE", "CALL_LINES",
              "FATHER_ON_THE_LINE"}
## The account offers no child's voice (its library voices need a paid plan through the API), so
## Lily, five, is a young woman's voice raised about three and a half semitones, its length kept
## (Claude Code's choice, an approximation).
PITCH = {"LILY": 1.22}
PHONE_BAND = "highpass=f=300:poles=2,lowpass=f=3400:poles=2,acompressor=threshold=-18dB:ratio=3"
RADIO_BAND = "highpass=f=180:poles=2,lowpass=f=5500:poles=2,acompressor=threshold=-20dB:ratio=4"
LOUDNESS = "loudnorm=I=-18:TP=-3:LRA=9"
TRIM = ("silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.04,areverse,"
        "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.08,areverse")
RATE = 44100
OVERLAP = 0.2
FASTEST = 1.2


def lines() -> list:
    """Every line Ethan and Maya speak, read from the game by tools/voices/list_lines.gd."""
    with tempfile.TemporaryDirectory() as tmp:
        out = pathlib.Path(tmp) / "lines.json"
        env = dict(os.environ, HOME=str(pathlib.Path(".scratch-home").resolve()))
        subprocess.run([GODOT, "--headless", "--path", "game", "--script",
                        str(pathlib.Path("tools/voices/list_lines.gd").resolve()), "--",
                        str(out)], check=True, env=env, capture_output=True)
        return json.loads(out.read_text())


## Words a file name must not carry (tools/tests/check_names.py: they name nothing).
VAGUE = re.compile(r"^(material|mat|lambert\d*|object|untitled|new|copy|temp|tmp|final"
                   r"|scratch|wip|backup|bak|v\d+|ch\d+|[mf]\d{3}|cf\d{3})$")


def slug(speaker: str, words: str) -> str:
    """The file's name: its speaker, its first words, and a short hash that keeps it unique."""
    found = [w for w in re.findall(r"[a-z0-9]+", words.lower()) if not VAGUE.match(w)
             and not w.isdigit()]
    first = "_".join(found[:4]) or "line"
    tag = hashlib.sha1(words.encode()).hexdigest()[:6]
    return "%s_%s_%s" % (speaker.lower().replace(" ", "_"), first,
                         "h" + tag if tag.isdigit() else tag)


def plan(found: list) -> list:
    """One entry per unique line: its speaker, words, file stem, phone flag, slot and context."""
    by_source: dict = {}
    for entry in found:
        by_source.setdefault(entry["source"], []).append(entry)
    unique: dict = {}
    for source, group in by_source.items():
        for i, entry in enumerate(group):
            key = (entry["speaker"], entry["words"])
            phone = entry["speaker"] != "ETHAN" and source.rsplit(":", 1)[-1] in PHONE_SETS
            item = unique.setdefault(key, {"speaker": key[0], "words": key[1],
                                           "stem": slug(*key), "phone": phone, "slot": None,
                                           "before": group[i - 1]["words"] if i > 0 else "",
                                           "after": group[i + 1]["words"]
                                           if i + 1 < len(group) else ""})
            item["phone"] = item["phone"] and phone
            if "slot" in entry:
                slot = float(entry["slot"])
                item["slot"] = slot if item["slot"] is None else min(item["slot"], slot)
    return sorted(unique.values(), key=lambda item: (item["speaker"], item["words"]))


def ask(item: dict, key: str, speed: float) -> bytes:
    """The line as ElevenLabs speaks it, in the first of its speaker's voices the account has."""
    body = {"text": item["words"], "model_id": MODEL,
            "voice_settings": dict(SETTINGS, speed=speed)}
    if item["before"]:
        body["previous_text"] = item["before"]
    if item["after"]:
        body["next_text"] = item["after"]
    refused = None
    for voice_id, name in VOICES[item["speaker"]]:
        request = urllib.request.Request(ENDPOINT % voice_id, data=json.dumps(body).encode(),
                                         method="POST", headers={"xi-api-key": key,
                                                                 "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(request, timeout=120) as response:
                item["voice"] = name
                return response.read()
        except urllib.error.HTTPError as error:
            if error.code not in (400, 402, 404, 422):
                raise
            refused = error
    raise refused


def finish(raw: pathlib.Path, item: dict) -> float:
    """The game's file from ElevenLabs' original; returns its length in seconds."""
    band = PHONE_BAND if item["phone"] else RADIO_BAND if item["speaker"] == "RADIO" else ""
    rise = PITCH.get(item["speaker"], 1.0)
    lift = "asetrate=%d,aresample=%d,atempo=%.4f," % (RATE * rise, RATE, 1.0 / rise) \
        if rise != 1.0 else ""
    chain = lift + TRIM + ("," + band if band else "") + "," + LOUDNESS
    wav = OUT / (item["stem"] + ".wav")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-af", chain, "-ac", "1",
                    "-ar", str(RATE), "-c:a", "pcm_s16le", str(wav)], check=True)
    probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration",
                            "-of", "csv=p=0", str(wav)], capture_output=True, text=True,
                           check=True)
    return float(probe.stdout.strip())


def gd_string(text: str) -> str:
    return '"%s"' % text.replace("\\", "\\\\").replace('"', '\\"')


def write_table(items: list) -> None:
    rows = []
    for item in items:
        key = gd_string(item["speaker"] + "|" + item["words"])
        if len(key) > 92:
            cut = key.rfind(" ", 0, 88)
            key = key[:cut + 1] + '"\n\t\t+ "' + key[cut + 1:]
        rows.append('\t%s:\n\t\t[%s, %.3f, %s],' % (key, gd_string(RES + item["stem"] + ".wav"),
                                                  item["seconds"],
                                                  "true" if item["phone"] else "false"))
    TABLE.write_text("extends RefCounted\n"
                     "## Written by tools/make_voices_elevenlabs.py; do not edit by hand. Each "
                     "line Ethan and Maya speak,\n## as \"SPEAKER|words\", to [its voice file, its "
                     "length in seconds, heard through a phone].\n\nconst LINES := {\n"
                     + "\n".join(rows) + "\n}\n")


def main() -> None:
    args = sys.argv[1:]
    items = plan(lines())
    if "--list" in args:
        for item in items:
            print("%-6s %-5s slot %-5s %s" % (item["speaker"], "phone" if item["phone"] else "",
                                              item["slot"] or "", item["words"]))
        print("%d lines, %d characters" % (len(items), sum(len(i["words"]) for i in items)))
        return
    again = {a for a in args if not a.startswith("--")}
    key = KEY.read_text().strip()
    RAW.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    spent = 0
    for item in items:
        raw = RAW / ("voice_%s.mp3" % item["stem"])
        speed = 1.0
        if not raw.exists() or item["stem"] in again:
            raw.write_bytes(ask(item, key, speed))
            spent += len(item["words"])
        item["seconds"] = finish(raw, item)
        slot = item["slot"]
        while slot and item["seconds"] > slot + OVERLAP and speed < FASTEST:
            speed = min(FASTEST, round(speed * item["seconds"] / (slot + OVERLAP) + 0.02, 2))
            raw.write_bytes(ask(item, key, speed))
            spent += len(item["words"])
            item["seconds"] = finish(raw, item)
        note = " (speed %.2f)" % speed if speed > 1.0 else ""
        late = " LONGER THAN ITS SLOT %.2f" % slot if slot and item["seconds"] > slot + OVERLAP \
            else ""
        print("%s %.2f s%s%s %s" % (item["stem"], item["seconds"], note, late,
                                    item.get("voice", "(kept)")))
    write_table(items)
    print("VOICES: %d lines, %.1f s, %d characters sent" % (len(items), sum(
        i["seconds"] for i in items), spent))


if __name__ == "__main__":
    try:
        main()
    except urllib.error.HTTPError as error:
        print("ElevenLabs refused: %s %s" % (error.code, error.read()[:300].decode(
            errors="replace")))
        sys.exit(1)
