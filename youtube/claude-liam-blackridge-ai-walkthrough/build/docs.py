"""Writes NARRATION.md and SHOTLIST.md from beat_sheet.json (and build/segments.json), so the
documents cannot drift from the film. SCRIPT.md stays as the author approved it (draft 2,
b85bc29); NARRATION.md is the narration as built. Adapted from youtube/blackridge-pitch/build/docs.py.
Run: python3 build/docs.py
"""
import json
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
sheet = json.loads((REEL / "beat_sheet.json").read_text())
segs_path = REEL / "build" / "segments.json"
segments = json.loads(segs_path.read_text()) if segs_path.exists() else {}
title = sheet["metadata"]["title"]
beats = sheet["beats"]
total = sum(b.get("actual_duration_s") or 0 for b in beats)
words = sum(len(b["narration_text"].split()) for b in beats)

text = [f"# NARRATION: {title}", "",
        "As built from build/plan.json; voiced by Kokoro `am_onyx` (Liam, in for Bear); "
        f"{len(beats)} beats, {words} words, {total:.1f} s measured. The script the author approved "
        "is SCRIPT.md (draft 2, `b85bc29`); BUILD-LOG.md lists where this follows the toolkit's "
        "laws instead.", ""]
for b in beats:
    dur = b.get("actual_duration_s")
    text += [f"## {b['beat_id']} · {b['act']}" + (f" · {dur:.1f} s" if dur else ""), "",
             b["narration_text"], ""]
(REEL / "NARRATION.md").write_text("\n".join(text))


def shown(b):
    rem = b["shot"]["remotion"]
    p = rem.get("props", {})
    pat = rem["pattern"]
    if pat == "GodotEngineEvidence":
        parts = [p.get("label", "")]
        for i, m in enumerate(p.get("media", [])):
            seg = segments.get(f"{b['beat_id']}_{i}")
            where = f"{seg[0]}.mp4 +{seg[1]:g} s" if seg else "?"
            parts.append(f"{m.get('caption', '')} ({where})")
        if p.get("documentLabel"):
            parts.append(f"real output: {p['documentLabel']}")
        for c in p.get("cards", []):
            parts.append(f"card '{c.get('label', '')}'")
        return " · ".join(x for x in parts if x)
    if pat == "BrutalistHesitantWriter":
        return (f"typed: {p.get('text', '').replace(chr(10), ' ')} (corrected on screen: "
                f"{p.get('triggerWords')} → {p.get('replacementWords')})")
    if pat == "GodotDevWorkbench":
        return f"{p.get('path', '')} lines {p.get('startLine')}+ verbatim; " + \
            ", ".join(c["label"] for c in p.get("cues", []))
    if pat == "BehaviourTreeLesson":
        return f"{p.get('mode')}: {p.get('spark')}"
    if pat == "ClaudeComposerAsk":
        return f"composer: {p.get('command', '')[:90]}…"
    return pat


rows = [f"# SHOTLIST: {title}", "",
        "| Beat | Act | s | Scene | What is shown |", "| --- | --- | --- | --- | --- |"]
for b in beats:
    dur = b.get("actual_duration_s") or 0
    rows.append(f"| {b['beat_id']} | {b['act']} | {dur:.1f} | {b['shot']['remotion']['pattern']} | "
                f"{shown(b).replace('|', '/')} |")
(REEL / "SHOTLIST.md").write_text("\n".join(rows) + "\n")
print(f"NARRATION.md, SHOTLIST.md · {len(beats)} beats · {words} words · {total:.1f} s")
