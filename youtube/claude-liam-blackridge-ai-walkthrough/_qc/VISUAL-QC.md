# VISUAL-QC — How Does a Guard Decide?

Read by Claude Code, 2026-12-12, from frames at 15, 50 and 85% of every beat: first each rendered
beat (`_qc/frames/<BID>.png`, `build/qcframes.py`), then the final 4K master itself
(`_qc/final/group*.png`, frames cut at each beat's offset in
`exports/landscape/claude-liam-blackridge-ai-walkthrough.mp4`). Severity: BLOCKER (wrong or
unreadable teaching), MAJOR (misleading or clearly broken layout), MINOR (polish). A frame
reading is not a viewing: sync was also checked against `mp3/words.json` for every footage beat.

## Open: none BLOCKER or MAJOR

## Found and fixed

| Beat | Severity | What the frames showed | Root cause | Fix |
| :-- | :-- | :-- | :-- | :-- |
| footage (game) | BLOCKER | F3 panel: "Notice SUCCESS" over "Sees him? FAILURE" | `bt_node.gd` `reset()` overwrote the last answer | game `8fdba0a`, test added; takes re-recorded |
| footage (game) | MAJOR | two panels on top of each other, text doubled | two near guards in line with the camera | game `105f199`, test added; takes re-recorded |
| footage (game) | MAJOR | a man who was down still read "Attack RUNNING" | a stopped tree's last answers matched its frozen tick | game `849bcea`, test added; takes re-recorded |
| B06 | MAJOR | "Next point" RUNNING from frame 0 beside "Walk" RUNNING | step start defaulted to 0 | sequence mode starts a step only after the steps before it succeed |
| B27 | MINOR | "?" number and "? Investigate" label | label repeated the marker | label without it |
| footage beats | MAJOR | cards column empty until the first cue | video height-limited; cards cue late | a "Watch" card at 0 s on every footage beat |
| B18 | MAJOR | the Attack PASS card before the Alert one | cue "Attack," matched the first spoken "Attack" | cued on "Alert on the very" / "Attack on the tick" |
| B04 | MAJOR (GATE T) | 40 px text under the 41 px floor; terracotta heartbeat read as accent text | serif x-height at 48 px; accent stroke | question 54 px; tree full size, raised clear of the handle; heartbeat in soft ink |
| B10, B11, B29 | MAJOR (GATE T on B29) | terracotta labels 2.74:1 on cream | accent colour used for text | list labels in ink; terracotta stem bar kept |
| B21 | MAJOR | code panel cut through `rate()` at line 27 | excerpt 18-32 overflowed the panel | excerpt 18-23 (the two lines the narration discusses) |

## Accepted, with reasons

| Beat | Severity | Observation | Why it stays |
| :-- | :-- | :-- | :-- |
| B13 | MINOR | Notice is green for 0.35 s (20 ticks), at 2.6 s, on "Notice turns green" | real behaviour: Ethan at the cone's 15 m edge leaves sight in one step; no retiming of gameplay. B02 shows the same moment first |
| B15 | MINOR | the action trails the narration by 1-2 s ("heard" spoken 5.6 s, heard on screen 9.7 s) | the cut ends at 103.17 s of the take, before the clipped panel below; caught (10.9 s) and the restart (11.4 s) land near their words |
| all game takes | MINOR, flagged | the objective's second line touches the frame's bottom edge; after the hearing take's restart a panel's header sits above the top edge (not in any cut) | the 16:9 capture appears to crop the game's 16:10 (1280×800) canvas; cause not verified (needs a windowed probe), left for the author |
| footage beats | MINOR | the F3 panel text is small inside the footage box (about 25 px tall in the 4K master) | the box is height-limited by the layout; legible at 4K; the cards and narration carry each row's meaning |
| B14, B13 end | MINOR | Ethan's figure in the foreground fills part of the left of the frame | he backs out through the cut toward the camera; the guard and his panel stay visible |

## Final master

- 3840×2160, H.264, 30 fps, AAC 48 kHz stereo, 463.2 s; 33/33 beats filled.
- GATE T PASS; Gate V PASS (66 frames, 0 BLOCKER, 0 MAJOR, 0 MINOR; `_qc/REPORT.md`); loudness
  PASS (−24.62 LUFS, −2.95 dBTP); sharpness PASS (median LV 475.6); `./art godot-waikthrough
  --check` PASS (13 features, 15 evidence intervals, 5 captures at 3840×2160).
- SHA-256 `8a13d27cb8dd2309e55d6877c61c277a7ea8700c14474dd5cfe037d8b5e9af9d`, 171,505,333 bytes.
