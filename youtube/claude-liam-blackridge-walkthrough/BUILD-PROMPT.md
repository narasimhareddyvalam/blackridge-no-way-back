# BUILD-PROMPT: Blackridge: No Way Back, Played

How this film is rebuilt, from the repository root, with Brutalist (`~/Desktop/brutalist.art`, at
`ecb63431`, its venv active).

1. Record the takes (windowed, fullscreen; the display at 1710×1112 points; nobody touching the Mac):
   `bash youtube/claude-liam-blackridge-walkthrough/capture/scripts/run_captures.sh <scratch> night_freight:t1 night_freight:t1b night_freight:t2 night_freight:t3 night_freight:t4 wrong_cargo:t5 wrong_cargo:t6a wrong_cargo:t6b wrong_cargo:t7 last_run:t8a last_run:t8b last_run:t9 last_run:t10`
2. Pad them unscaled to 3840×2160: `bash youtube/claude-liam-blackridge-walkthrough/capture/scripts/pad_takes.sh <take>...`
3. Cut the beats with their corner labels: `python3 youtube/claude-liam-blackridge-walkthrough/build/edit.py`
   (H.264 CRF 16; B02-B12 and B25-B28B were cut at CRF 14 before the change, made to keep the 4K
   build within this Mac's disk; both are far below visible loss at 4K).
4. The beat sheet from RIFF.md and the cut list: `python3 youtube/claude-liam-blackridge-walkthrough/build/make_sheet.py`
5. Liam's voice: `python3 runtime/scripts/generate_audio_kokoro.py <reel>` (in Brutalist); then step 4 again
   (the bookends take their measured lengths).
6. The bookends: `python3 runtime/scripts/remotion_scenes.py <reel>` (in Brutalist).
7. The master track, Liam over the game's own sound: `python3 youtube/claude-liam-blackridge-walkthrough/build/mix.py`
8. Coverage: `python3 youtube/claude-liam-blackridge-walkthrough/build/coverage.py`, then
   `./art godot-waikthrough --check <reel>`.
9. The shot list (a paperwork gate of the final): `python3 youtube/claude-liam-blackridge-walkthrough/build/make_shotlist.py`
10. Brutalist's final frame check, run early on the cut beats, so a beat it would refuse is found
    before the encode: `python3 youtube/claude-liam-blackridge-walkthrough/build/qc_preview.py`
    (each gameplay beat declares itself edge-to-edge footage with its corner label as its text,
    `qc` in beat_sheet.json, set by make_sheet.py).
11. The clip cache: `~/Desktop/brutalist.art/.venv/bin/python3 youtube/claude-liam-blackridge-walkthrough/build/seed_clips.py`
    hard-links each cut gameplay beat that already has the timeline's exact size, rate, pixel
    format and frame count as its clip, so the compositor joins them without a second 4K copy
    (rerun it after any beat is cut again).
12. The film: `./art final <reel> --height 2160 --fps 30 --audio <reel>/build/master.wav --out <reel>/exports/landscape`,
    then `./art godot-waikthrough --check <reel>` again, and watch it.
