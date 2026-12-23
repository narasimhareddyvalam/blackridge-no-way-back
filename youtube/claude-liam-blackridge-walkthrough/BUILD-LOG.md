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

## Version 2 (2026-12-20 night to 2026-12-21)

The author's corrections (C94 to C106) built, then six takes recorded again on version 2's working
tree, uncommitted at the author's word ("i dont want to commit and push anything till we are done
with the video"; "yes replace them": each new take replaced its old one).

- **Takes recorded again** (`~/Desktop/blackridge-capture/cap_v4/record.sh`, the display at More
  Space, 3420x2148, Movie Maker at 30 fps; `logs/a10/films/recapture/record_v2.log`): night_freight
  t1, t2, t3, wrong_cargo t6b, t7, last_run t8a, each RESULT ok, no Metal fence error. The first t8a
  stopped at the store's door (the bot cut its corner onto the 1 m door's east jamb; the log kept as
  `logs/a10/films/recapture/last_run_t8a.failed_jamb.log`); `film_a10_last_run.gd` now walks the
  door's middle line (DOORWAY_REACH 0.3 m), proved headless (RESULT ok, 592.0 s), and t8a was
  recorded again (RESULT ok). In t7 the bot's first drive after the new hunt shot ran into the hill
  by the gate and stood about 230 s before the chase; no beat uses those seconds, and the van's
  heart reads 20% from bumps on the switchbacks (kept: a chase).
- **Padded** (capture/logs/pad_takes.log) and **cut points moved** (build/retime_cuts.py on the
  logs' anchors; by hand from the logs' events: B12's note, the night view; B19/B19B at 51.0 s,
  the window scene's seven shots; B22, B23, B24 on the new chase; B26/B26B around the store and
  the cutscene of why; the earlier cut list kept as `logs/a10/films/recapture/cuts.before_v2.json`).
- **Voices** laid into every beat cut from an older take (build/voice_overlay.py): B34B and B36 to
  B38 as well as B29 to B32; no subtitled line without its voice file.
- **Narration** rewritten by Claude Code to match the new takes (not yet approved by the author):
  B12, B19B, B23 (the forest track), B28 (no F3), and the Verdict's count (192 suite runs, 3,281
  checks: `logs/a10/v2/suite_final/SUMMARY.txt`, ALL CHECKS: 0 not as they should be). Kokoro
  am_onyx through Brutalist's `.venv`. B23's narration moved to 10.0 s.
- **Feature inventory and coverage:** the moved takes' intervals carried; F3 observations replaced
  (the new takes do not press F3); voices implemented (B26B, the father's lines). Each capture
  names the build it was recorded on: version 2's working tree (`df72c755...`) for the six, c2b4f3f1
  (`23f7274b...`) for the other seven. `./art godot-waikthrough --check` therefore FAILS with
  "last_run_t10: stale/different game build"; with the builds made equal in memory only, every other
  rule passes (38 implemented features, 38 intervals, 13 captures at 3840x2160).
- **Frame check** (build/qc_preview.py): 102 frames, 0 blocker, 0 major, after B23 was declared dark
  by design (the van hidden with its lights off; the_dark is nearly black until the SUV's lights).
- **Master** (build/mix.py): 1435.600 s, -19.9 LUFS integrated, true peak -1.5 dB.
- **Export of version 2** (`builds/v2/`, the v1 export untouched): pack listing 2,776 files, no test
  or development file; `Blackridge.zip` 870,892,477 bytes, SHA-256
  `1cb9937fd40ce07456a955e2b60b9b4d80a7ca773d4305875613ec11fa5fbf77`; the exported app ran 600
  frames headless with a scratch HOME, exit 0, no script, shader or loading error
  (`logs/a10/v2/export/`).
- **The render** (2026-12-21, started about 02:50 EST, written 18:37 EST; far slower than v1's 70
  minutes, cause not established): `./art final <reel> --height 2160 --fps 30 --audio
  <reel>/build/master.wav --out <reel>/exports/landscape`. GATE T: PASS; 51 of 51 slots filled;
  `claude-liam-blackridge-walkthrough.verified.json` status "ready"
  (`logs/a10/films/recapture/art_final_v2.log`).
- **The film (version 2):** `claude-liam-blackridge-walkthrough.mp4`, 3840x2160, 30 fps, 1435.6 s
  (23:55.6), 5,202,538,873 bytes, SHA-256
  `28ccc04231f605474021d1c6e6f9fe799d7dddbd9eaf84e77a64a2dae83c25a6` (shasum -a 256 agrees with the
  verified record). Sound: -20.0 LUFS integrated, peak -1.1 dB. A contact sheet one frame a minute
  was read for the order of the story and the Verdict's count; watching and listening to it whole
  is the author's.
- `./art godot-waikthrough --check` after the render: FAIL, "last_run_t10: stale/different game
  build" (seven takes on c2b4f3f1, six on version 2; the author's decision).
