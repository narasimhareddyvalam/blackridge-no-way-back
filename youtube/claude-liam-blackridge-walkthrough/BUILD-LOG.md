# BUILD-LOG: Blackridge: No Way Back, Played

## Approvals

- **The script** (SCRIPT.md draft 2): the author, 2026-12-20: "approved, switched to more space,
  go ahead".
- **The narration** (RIFF.md as written): the author, 2026-12-20, about 10:45 EST, answering "Do you
  approve both narrations as written?": "Approve both". Recorded in `metadata.approvals.narration`
  (build/make_sheet.py).
- **Remotion 4.0.535 to 4.0.550**: the author, 2026-12-20: "yes for remotion upgrade"; the five
  bookends were rendered again on 4.0.550.
- **Where the film goes:** the author uploads it to OneDrive
  (Documents/Blackridge_No_Way_Back/Assignment_10); the local copy is deleted once it is there.

## Before the render

- Takes: 13, recorded 2026-12-19/20 (capture/CAPTURE.md), padded (capture/logs/pad_takes.log).
- `./art godot-waikthrough --check`: PASS, 37 implemented features with 37 evidence intervals, 2
  planned, 13 captures at 3840x2160 (coverage.json, build `23f7274b5f93`, the SHA-256 of
  `git ls-tree -r c2b4f3f1 game teach`).
- Brutalist's final frame check on the cut beats (build/qc_preview.py): 100 frames, 0 blocker, 0
  major (_qc/PREVIEW.md).
- The master track (build/mix.py): 1352.067 s, -20.4 LUFS integrated, true peak -1.5 dBTP.
- The clip cache: 45 gameplay beats hard-linked (build/seed_clips.py); the bookends encoded by
  compile.py.

## The render (2026-12-20, 10:51 to 11:59 EST)

- `./art final <reel> --height 2160 --fps 30 --audio <reel>/build/master.wav --out
  <reel>/exports/landscape` (Brutalist `ecb63431`, Remotion 4.0.550). GATE T: PASS. The five
  bookends were encoded by compile.py; the 45 gameplay beats came from the hard-linked cache
  (build/seed_clips.py). Gate V and the output checks passed (`exports/landscape/
  claude-liam-blackridge-walkthrough.verified.json`, status "ready").
- **The film:** `claude-liam-blackridge-walkthrough.mp4`, 3840x2160, 30 fps, 1352.067 s
  (22:32.1), 4,681,310,602 bytes, SHA-256
  `9871c1450a3e26eb37873d31215fabd22447e4d7c5e5486b827424390b272019` (shasum -a 256 agrees).
  Sound: -20.5 LUFS integrated, true peak -1.3 dBTP.
- `./art godot-waikthrough --check <reel>` after the render: PASS (37 implemented features, 37
  evidence intervals, 2 planned, 13 captures).
- A contact sheet of the film every 56 s was read for the corner labels and the order of the
  story; watching and listening to it whole is the author's (the checklist's stage 4).
- The film is uploaded by the author to OneDrive (`Documents/Blackridge_No_Way_Back/
  Assignment_10`) and the local copy then deleted; its link goes in README.md and SUBMISSION.md.

## Files edited after this render

The film linked in README.md is the render above. After it, a few build files here were edited
for a later cut (RIFF.md's Verdict and two beats' narration, `build/make_sheet.py`'s Verdict lines,
`build/cuts.json`'s captions and one added beat, `build/edit.py`'s captions), and
`tools/captures/film_a10_*.gd` lost their F3 presses. The render's own inputs are those named in
`exports/landscape/claude-liam-blackridge-walkthrough.verified.json` (kept outside Git with the film).
