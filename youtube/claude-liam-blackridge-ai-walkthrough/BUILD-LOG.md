# BUILD-LOG — How Does a Guard Decide?

Built 2026-12-12 by Claude Code with the Brutalist toolkit at `~/Desktop/brutalist.art`,
following `skills/make/godot-waikthrough/SKILL.md` in walker mode, with `riff` and
`ai-explainer`. The author approved SCRIPT.md draft 2 ("proceed. approved. make sure we are
following all best brutalist best practices. turn on caffine mode till you are done"). The Mac
was kept awake with `caffeinate` for the build.

## Where the build follows the toolkit's laws instead of the approved draft

The author asked for "all best brutalist best practices", so where the draft and a law differ,
the law wins. Each change is listed here:
- **Beat 2 is the hesitant writer** (EXECUTIVE-SUMMARY LAW). The draft's hook moved to B02. The
  writer types "The guards follow a script" and corrects it to "decide for themselves": the
  misconception the body dismantles.
- **The drawn scenes are on the Claude page** (cream, EB Garamond, one terracotta accent), not
  the game's night palette (FIDELITY brand law). The game's own colours stay in the footage.
- **Status colours are data, not accents.** SUCCESS green, FAILURE red, RUNNING gold, the same
  code as the game's F3 view, so the viewer learns one code (the draft's request). Terracotta
  stays the one accent (the spark, the guess ring, the focal number). This is Claude Code's
  decision.
- **Every code beat is followed by the behaviour it produces** (the handout, and the toolkit's
  code→result pairs): B17→B18, B19→B20, B21→B22.
- **The handoff is read aloud and discussed** (HANDOFF LAW), and the outro is the locked
  ClaudeTitleOutro, spoken, no music (OUTRO-LOCK).

## Library first (GATE L)

`./art scenes` found nothing for behaviour-tree figures, status tiles, a meter over time, a
tick-rate split or a frame budget bar. Each was a punt, so one component was built:
`runtime/remotion/src/scenes/BehaviourTreeLesson.tsx`, registered in `Root.tsx` as
`BehaviourTreeLesson` and `BehaviourTreeLesson916`. Its modes are tangle, heartbeat, answers,
sequence, selector, meter, tickrate, cost, list and columns, plus an optional pause-and-guess
overlay. Every reveal is timed by the word clock. The portrait id is registered, per the
dual-aspect law, but its layout is not tuned: no Short was made.

## Footage

Five 4K takes (`capture/CAPTURE.md`). What the first takes' frames showed, and what changed:
- **The teaching scenes' camera looked at the sky** (a grey frame). Their Transform3D tilt had
  the wrong sign. Fixed in teach/ (`768358f`).
- **The F3 rows collapsed onto each other.** They were 3D labels 0.16 m apart, so from above or
  at 15 m they overlapped. They became an on-screen panel over each guard (`768358f`).
- **A far guard's panel covered the near guard's.** Panels now show only within 30 m of the
  camera; far guards keep their cones.
- **Ethan's back hid the guard he was watching.** The players turn the view 18° to one side of
  the guard.
- **Mission 3's first take had Ethan's auto-aim drop a man before any guard noticed him.** The
  player now fires only at a man already after him (chasing or attacking), so each man's Alert
  and Attack show first.
- **The hearing shot took four stagings:**
  1. following on the north strip stalled against the van's nose;
  2. the guard had already turned back and saw Ethan;
  3. the gap between the trailers is too narrow to walk;
  4. what works: Ethan sprints after the guard from 14 m, because running is heard only within
     6 m.
- **The panel contradicted itself.** In the second Mission 2 take, the Notice row read SUCCESS
  over two steps reading FAILURE. A finished Sequence's `reset()` overwrote its steps' last
  answers. Fixed at the source in the game and both teaching projects, with a test that failed on
  the old code (`8fdba0a`, `teach/DEBUGGING.md` entry 17). Every take was recorded again from
  `8fdba0a`: a teaching film must not show a wrong answer.
- **Two panels in one place.** In that take, just out of the van, two near guards' panels lay one
  over the other and the text read doubled. The nearest guard's panel now keeps its place and a
  farther one moves beside it, with a test that failed on the old view (`105f199`, entry 18).
- **A man who was down still read "Attack RUNNING".** His tree had stopped, so its last answers
  looked current. Rows now show answers only while a tree is still being ticked, with a test that
  failed on the old view (`849bcea`, entry 19). Every take was recorded again from `849bcea`.
- **Longer takes.** The hearing take now holds 9 s after the restart and Mission 3's 8 s after the
  fight (still answering any man after Ethan), so B15 and B18 can place the moment on its words.
- **Coverage, not a shortcut.** The walkthrough contract fails any implemented feature without
  footage. Hearing was going to be shown only through test results, so it was recorded rather
  than relabelled.

## Narration

- Kokoro `am_onyx`, local, cost $0.00.
- The word clock is `align.py`'s: 33 of 33 aligned, no fallbacks.
- The silences baked with ffmpeg and re-measured: B01's 0.8 s and B30's 0.5 s lead, and B32's
  1.0 s tail.

## A mistake in the build

The background render queue (`remotion_scenes.py`) stamps `beat_sheet.json` after each beat.
While it ran, `build_sheet.py` was also rewriting the sheet. The queue saved its older copy over
the newer one, and B15's audio fields were lost. This is the concurrent-writer case that
PIPELINE-SAFETY.md forbids. From then on, the sheet is written only while no render runs.

## QC so far (pilot, before batching)

- **B05:** the three cards' chips sat at different heights (centred content); now top-aligned.
- **B03:** the top box ran into the title; the diagram moved down and grew.
- **B04:** the question ran into the logo bug; it now sits above the tree.
- **B06:** all three steps turned SUCCESS within two seconds, hiding the point. "Walk to the
  point" now stays RUNNING through "comes back to that same item next tick".
- **B10:** the third line was cued on the last word and a list is a slide (PPT test). It is now
  cued on "Ours", with 50 dots (Isla's number) against our 4 branches.
- **B11:** the empty lower half filled; the objectives' stem shown as their heading.
- **B17:** lines 25-26 cut off; the excerpt now ends at line 21, the return.
- **B18:** test text over empty space. It now shows the behaviour, B16's take replayed and
  labelled so, with the test's two PASS lines on cards.

## QC after the forced re-render (pass 2)

- **B06 (major):** "Next point" showed RUNNING from the first frame beside "Walk to the point":
  the schema defaults a step's start to 0. `BehaviourTreeLesson`'s sequence mode now starts a step
  only once every step before it has succeeded, the Sequence's own rule. Re-rendered and read.
- **B27 (minor):** the number column's "?" and the label's leading "?" doubled. The label lost it.
- **Footage beats:** the video is height-limited, so the cards column stood empty until the first
  cue. Each footage beat now opens with a "Watch" card naming where to look (the panel's top line,
  the gold rows), so the column carries teaching from the first frame.
- **B15's cut:** after the escape restarts, the cab view puts a guard's panel against the frame's
  top edge, its header cut. The objective's second line also touches the bottom edge in every game
  take: the 16:9 capture appears to crop the game's 16:10 (1280×800) canvas top and bottom. The
  cause is not verified (it needs a windowed probe) and is left for the author. B15 starts at
  88.6 s so its cut ends before that panel shows; the action then trails the words by 1-2 s.

## Final cut gates

- **GATE T (type) failed twice on the first `./art final`:** B04's tree labels were 40 px at 4K,
  under the 41 px floor; B29's terracotta labels sat at 2.74:1 on cream, under 4.5:1. The heartbeat
  tree now draws at full size (moved up clear of the handle), and list labels are ink, with the
  terracotta stem bar kept as the accent. B04, B10, B11, B27 and B29 were re-rendered and read.
  The second run still failed B04: the smallest run was the word "now" in the question (EB
  Garamond's small x-height, 40 px), now 54 px; then the terracotta heartbeat's spikes read as
  accent text at 2.74:1, so the heartbeat is drawn in soft ink. GATE T then passed.
- **B18's PASS cards came in the wrong order:** the cue "Attack," matched the first spoken
  "Attack". The cards are now cued on "Alert on the very" and "Attack on the tick".
- **B21's code panel cut through `rate()`** at line 27 (frames of the final master). The excerpt
  now ends at line 23, the two lines the narration discusses.
- **Final master:** every beat's frames read again from the master (`_qc/VISUAL-QC.md`).

## The film

`exports/landscape/claude-liam-blackridge-ai-walkthrough.mp4` (not in Git): 3840×2160, H.264,
30 fps, AAC 48 kHz, 463.2 s (7 min 43 s), 171,505,333 bytes, SHA-256
`8a13d27cb8dd2309e55d6877c61c277a7ea8700c14474dd5cfe037d8b5e9af9d`. Game and teach/ at `849bcea`.
Gates: T PASS, V PASS (66 frames, 0/0/0), loudness PASS (−24.62 LUFS, −2.95 dBTP), sharpness PASS
(median 475.6), walkthrough check PASS. Frame QC of the master: `_qc/VISUAL-QC.md`.
