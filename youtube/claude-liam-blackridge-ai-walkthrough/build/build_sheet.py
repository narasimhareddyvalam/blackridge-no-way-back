"""Builds beat_sheet.json for "How Does a Guard Decide?" (Assignment 9) from build/plan.json.

Deterministic. Adapted from youtube/blackridge-pitch/build/build_sheet.py (Assignment 8). It:
- keeps the Kokoro-measured audio fields already in the reel's sheet while a beat's narration is
  unchanged;
- fills the honest status lines (the tryout, the revision shown) from build/status.json;
- cuts each footage beat's video from the 4K takes at real speed (a time range re-encoded at the
  take's own 30 fps, never retimed) into the Remotion public folder (build/segments.json says
  which take and from when);
- quotes code verbatim from the repository (GodotDevWorkbench `file`, `first`, `last`) and log
  lines verbatim from the run logs (GodotEngineEvidence `excerpt_log`, `excerpt_grep`);
- times every reveal to the first spoken occurrence of its cue phrase (mp3/words.json, from
  runtime/scripts/align.py).
Run: python3 build/build_sheet.py
"""
import hashlib
import json
import re
import subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
PLAN = REEL / "build" / "plan.json"
STATUS = REEL / "build" / "status.json"
TAKES = REPO / "captures" / "ai" / "takes4k"
TOOLKIT = Path.home() / "Desktop" / "brutalist.art"
PUB = "blackridge-ai"
PUBLIC = TOOLKIT / "runtime" / "remotion" / "public" / PUB
FPS = 30
ASPECT = 16 / 9
SEGMENTS = json.loads((REEL / "build" / "segments.json").read_text()) \
    if (REEL / "build" / "segments.json").exists() else {}

WORDS = {}
_words = REEL / "mp3" / "words.json"
if _words.exists():
    _w = json.loads(_words.read_text())
    _fps = _w.get("fps", FPS)
    WORDS = {bid: [(w["text"].strip(".,;:!?\"'()").lower(), w["startFrame"] / _fps) for w in ws]
             for bid, ws in _w.get("beats", {}).items()}
MISSING = []


def when(bid, cue):
    """Seconds into the beat where `cue` is first spoken; a number is taken as seconds."""
    if isinstance(cue, (int, float)):
        return float(cue)
    if cue in ("", None):
        return 0.0
    target = [t.strip(".,;:!?\"'()").lower() for t in str(cue).split()]
    toks = WORDS.get(bid) or []
    for i in range(len(toks) - len(target) + 1):
        if all(toks[i + j][0] == target[j] for j in range(len(target))):
            return round(toks[i][1], 2)
    if WORDS:
        MISSING.append(f"{bid}: cue not spoken: {cue!r}")
    return 0.0


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def cut(bid, i, take, start, length):
    """Cut [start, start+length) of a 4K take into the public folder at real speed."""
    src = TAKES / f"{take}.mp4"
    out = PUBLIC / f"{bid}_{i}.mp4"
    PUBLIC.mkdir(parents=True, exist_ok=True)
    stamp = out.with_suffix(".json")
    want = {"take": take, "take_sha256": sha(src), "start_s": start, "length_s": round(length, 3)}
    if out.exists() and stamp.exists() and json.loads(stamp.read_text()) == want:
        return f"{PUB}/{out.name}", want
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{start:.3f}", "-i", str(src),
                    "-t", f"{length:.3f}", "-an", "-c:v", "libx264", "-preset", "medium",
                    "-crf", "16", "-pix_fmt", "yuv420p", "-r", str(FPS), str(out)], check=True)
    stamp.write_text(json.dumps(want, indent=1))
    return f"{PUB}/{out.name}", want


def fill(text, status):
    for key, value in status.items():
        text = text.replace(key, value)
    return text


def main():
    plan = json.loads(PLAN.read_text())
    status = json.loads(STATUS.read_text())
    built_path = REEL / "beat_sheet.json"
    built = json.loads(built_path.read_text()) if built_path.exists() else {"beats": []}
    measured = {b["beat_id"]: b for b in built.get("beats", [])}
    evidence = []
    for beat in plan["beats"]:
        bid = beat["beat_id"]
        beat["narration_text"] = fill(beat["narration_text"], status)
        beat.setdefault("voice", "am_onyx")
        beat.setdefault("engine", "kokoro")
        old = measured.get(bid, {})
        if old.get("narration_text") == beat["narration_text"]:
            for key in ("audio_file", "actual_duration_s", "audio_notes"):
                if key in old:
                    beat[key] = old[key]
        if "rendered" in old.get("shot", {}).get("remotion", {}):
            beat["shot"]["remotion"]["rendered"] = old["shot"]["remotion"]["rendered"]
        rem = beat["shot"]["remotion"]
        props = json.loads(fill(json.dumps(rem["props"], ensure_ascii=False), status))
        rem["props"] = props
        dur = float(beat.get("actual_duration_s") or 0)
        if not dur:
            MISSING.append(f"{bid}: no measured audio")
            continue
        beat["render_duration_s"] = round(round(dur * FPS) / FPS, 4)
        pattern = rem["pattern"]
        if pattern in ("GodotEngineEvidence", "GodotDevWorkbench", "BehaviourTreeLesson"):
            props["durationSeconds"] = beat["render_duration_s"]
        if pattern == "GodotEngineEvidence":
            props["handle"] = "@NikBearBrown"
            for c in props.get("cards", []):
                c["at"] = when(bid, c.get("at"))
            log = props.pop("excerpt_log", "")
            grep = props.pop("excerpt_grep", "")
            if log:
                lines = (REPO / log).read_text().splitlines()
                keep = [ln for ln in lines if re.search(grep, ln)] if grep else lines
                props["excerpt"] = "\n".join(keep)
            media = props.get("media", [])
            for i, m in enumerate(media):
                m["at"] = when(bid, m.get("at"))
                if f"{bid}_{i}" not in SEGMENTS:
                    MISSING.append(f"{bid}: no segment for media {i}")
                    continue
                take, start = SEGMENTS[f"{bid}_{i}"]
                length = dur - m["at"] + 0.5
                src, rec = cut(bid, i, take, float(start), length)
                m.update({"src": src, "startFrom": 0.0, "aspect": ASPECT})
                rec.update({"beat_id": bid, "media": i, "staged": src})
                evidence.append(rec)
            takes = [f"takes4k/{SEGMENTS[f'{bid}_{i}'][0]}.mp4 +{SEGMENTS[f'{bid}_{i}'][1]:g} s"
                     for i in range(len(media)) if f"{bid}_{i}" in SEGMENTS]
            props["source"] = " · ".join(takes + ([props["source"]] if props.get("source") else []))
            if media:
                props["layout"] = "media"
            beat["shot"]["evidence_media"] = [e["staged"] for e in evidence if e["beat_id"] == bid]
        elif pattern == "GodotDevWorkbench":
            path = REPO / props.pop("file")
            first, last = props.pop("first"), props.pop("last")
            lines = path.read_text().splitlines()
            props["code"] = "\n".join(lines[first - 1:last])
            props["startLine"] = first
            props["codeFontSize"] = 27
            for c in props.get("cues", []):
                c["at"] = when(bid, c["at"])
        elif pattern == "BehaviourTreeLesson":
            props["handle"] = "@NikBearBrown"
            for it in props.get("items", []):
                if "at" in it:
                    it["at"] = when(bid, it["at"])
                if "until" in it:
                    it["until"] = when(bid, it["until"])
            for col in props.get("columns", []):
                for ln in col.get("lines", []):
                    ln["at"] = when(bid, ln.get("at"))
            props["cues"] = {k: when(bid, v) for k, v in props.get("cues", {}).items()}
            if "guess" in props:
                props["guess"]["at"] = when(bid, props["guess"]["at"])
    plan["metadata"]["build"] = {"footage": "4K takes in captures/ai/takes4k/", "staged": PUB,
                                 "cuts": len(evidence), "status": status}
    built_path.write_text(json.dumps(plan, indent=1, ensure_ascii=False) + "\n")
    (REEL / "build" / "staged.json").write_text(json.dumps(evidence, indent=1) + "\n")
    print(f"built {len(plan['beats'])} beats, {len(evidence)} footage cuts")
    for m in MISSING:
        print("  !", m)
    return 1 if MISSING else 0


if __name__ == "__main__":
    raise SystemExit(main())
