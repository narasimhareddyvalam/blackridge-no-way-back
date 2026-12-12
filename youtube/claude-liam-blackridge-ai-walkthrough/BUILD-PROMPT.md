# BUILD-PROMPT — How Does a Guard Decide?

A single paste-ready Claude Code prompt that rebuilds the film end to end, run from the
Blackridge repository root with the Brutalist toolkit at `~/Desktop/brutalist.art`. It never
publishes, never pushes, never calls a paid API, and never edits `game/shaders/` or
`game/project.godot`.

```text
Read ~/Desktop/brutalist.art/skills/make/godot-waikthrough/SKILL.md in full (walker mode), plus
the riff and ai-explainer skills, RENDER-TARGETS.md, docs/PIPELINE-SAFETY.md and OUTRO-LOCK.md.
Then rebuild youtube/claude-liam-blackridge-ai-walkthrough in this order, stopping on any
failure. The plan is build/plan.json; never edit the reel's beat_sheet.json by hand, and never
run two writers on it at once (a render stamps it).

1. Gate: git status shows nothing changed under game/ or teach/. No override.cfg exists under
   game/ (the captures make their own in isolated copies).
2. Footage, only if captures/ai/takes4k/ is missing or its hashes differ from coverage.json:
   bash youtube/claude-liam-blackridge-ai-walkthrough/capture/scripts/run_captures.sh <scratch>
   (Movie Maker at 3840x2160, 30 fps, isolated APFS clones with a 4K override.cfg, an empty
   HOME; m2, m2h, m3, then the two teach takes). Each player quits 1 unless its events happened.
   Read the takes' frames and logs, and set build/segments.json and build/features.json from what
   they show.
3. Audio (the master clock), only for changed narration: runtime/scripts/generate_audio_kokoro.py
   <reel> [--only <BID>] (am_onyx); bake B01's 0.8 s and B30's 0.5 s lead and B32's 1.0 s tail
   with ffmpeg and re-measure; runtime/scripts/align.py <reel>.
4. Sheet: python3 build/build_sheet.py. It must report no missing cue, segment or audio.
5. Evidence: python3 build/coverage.py, then ./art godot-waikthrough --check <reel>. It must PASS.
6. Visuals, one beat at a time, never two at once: footage beats (B02, B12-B16, B20, B24) with
   python3 build/render_chunked.py <BID>; the others with runtime/scripts/remotion_scenes.py
   <reel> --only <BID> [--force]. Pilot one of each scene and read its frames first.
7. Docs: python3 build/docs.py (NARRATION.md, SHOTLIST.md).
8. Final: ./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape. GATE T and
   Gate V must pass; the film must run under 15 minutes.
9. Visual QC: python3 build/qcframes.py; read every beat's frames; log them in _qc/VISUAL-QC.md;
   fix root causes until there is no BLOCKER or MAJOR. Report the 4K path, its SHA-256 and an
   `open` command.
```
