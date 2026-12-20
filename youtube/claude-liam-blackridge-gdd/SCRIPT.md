# SCRIPT: Blackridge: No Way Back, why it is made this way (draft 2, for the author's approval)

> **2026-12-20, evening:** the film was rendered again after the author's approval; the narration
> it speaks is RIFF.md's and `beat_sheet.json`'s, built by `build/make_reel.py` (BUILD-LOG.md, "The
> second render"). This script is kept as approved for the first render.

Film 2 of Assignment 10, the GDD defence (Brutalist `godot-gdd walker`): why the game is specified
the way it is, and everything that was done to make it. About 9 to 10 minutes, 3840×2160, 30 fps.
**Nothing is rendered until the author approves this script** (CLAUDE.md). Liam's narration is
written from the documents and approved before the render.

**The professor sees only the films** (the author, 2026-12-19). So every graded item has its
evidence on screen: a short exact excerpt with its ID (an F-row, a C-decision, a P-prediction, a
commit or tag), beside the game image it is about. Every claim carries its status: **proposed**,
**implemented**, **tested**, or **human decision pending**. Game images are the walkthrough's real
takes (same build), labelled as in that film.

## What the brief and rubric ask of this film, and where it is

| Asked | Where |
| --- | --- |
| Walk the GDD with game evidence, statuses kept apart | G3 |
| The pitch ledger, each item and what happened | G12 |
| The technique as it works in the finished game | G5 |
| The save rules | G6 |
| The export state claimed, with its evidence | G9 |
| The five Supervisory Capacities, each with one moment cited by tag or commit | Verdict |
| The semester's layers in one build (rubric) | G2 |
| Reproduction, the front door, frame budget, verification, limitations (rubric) | G7, G8, G10, G11 |

## The beats (times approximate)

| # | Time | What is on screen | Evidence |
| --- | --- | --- | --- |
| B00 | 0:00 | Walker's opening: the reconstructed prompt (marked as a reconstruction) | bookend |
| B01 | 0:20 | What was built, and why the film returns to the GDD: the design said three missions; the game has four and an ending; the submitted revision named | GDD §1, C71 |
| G1 | 0:50 | The game in one minute: a night-freight driver, a hit on a dark road, a syndicate's hold, his family; the pillars: realistic night driving, stealth before force, one compact fight per place | GDD §1 to §3, the opening cutscene |
| G2 | 1:30 | **The semester's layers in one build**, each with its tag and a few seconds of it in the game: the Assignment 2 to 4 game replaced by this one on 2026-10-28 (why); A5 shaders, `a5` (the dashboard's dimming, the foggy windshield); A6 particles, `a6` (wiper flick, roof spill, lamp rain, exhaust); A7 animation, `a7` (the ring, getting in, the shock, the reload); A8 the pitch, `a8`; A9 the guards' AI and the teaching projects, `a9`; A10 the final game: four missions, saving, the export, 97 sounds by the author, props made for the game, the places dressed, the play screen, the van's dial and neutral | the tags, README, ASSETS.md |
| G3 | 2:35 | **The GDD with its status labels:** how many features are tested, implemented, proposed, pending; one of each, shown in the game; the newest rows (the gear lever with N, the van's health) | GDD.md tables |
| G4 | 3:10 | The story: four missions and the ending, the rework's reasons (C71 to C77), the watcher left unidentified on purpose | GDD §11 to §12, C71, C72 |
| G5 | 3:40 | **The technique in the finished game:** the behaviour tree written from scratch, fed by the suspicion meter, deciding for every guard; the test contract (only observable state, 60 fps, the meter also at 30); **the audit of a case the tests missed** (A1: a searching guard inside the warehouse for 634 ticks; R8 revised, `test_guard_search_clearance`); the author's play against them; its cost (0.0074 ms a guard step, as at `a9`) | CHANGE-BRIEF §1 to §2, A1, R8, PERFORMANCE.md |
| G6 | 4:35 | **Saving:** the rules written before any save code (`b4650fd`): version read first, a newer file never overwritten, the whole file validated first, warn and stay playable, a temporary file renamed over the old; the tests (round trip, missing, corrupt, newer, unwritable), isolated from the real save and verified | CHANGE-BRIEF §3, `test_save_rules` |
| G7 | 5:05 | The front door: start, play, pause and quit by keyboard alone, the focus on start; the controls card with each key named | `test_mouse_menus`, the walkthrough's 0.1 and 4.5 |
| G8 | 5:20 | **Reproduction:** a clean clone of `a10` imports (its generated `.uid` files committed) and passes every documented check, Assignment 9's teaching projects included; 183 suites, 3,264 checks | TEST-REPORT.md, the clean-clone log |
| G9 | 5:45 | **The export state claimed:** macOS, Forward+ on Metal, decided in Phase 1's brief; the preset excludes tests and carries no credentials; the pack listing inspected (2,488 files, none from tests or experiments); the release export with the 4.7.2 templates, `Blackridge.zip`, SHA-256 `ad9fc79d…`; the exported app run; the author's play of the export; **export-ready**, ad-hoc signed, not notarized | CHANGE-BRIEF §4, P6 to P8, TEST-REPORT.md |
| G10 | 6:30 | **Frame budget:** Assignment 6's particle cost and Assignment 9's AI cost on the final build against `a6` and `a9`; P9 measured in the window: 9 to 15 FPS at first, the cost found in the lamp rain's colliders, then 67.6 FPS on battery, 96% of the drive at 45 or more: nearly, not as worded | PERFORMANCE.md, C89 |
| G11 | 7:10 | **Verification and revisions:** the author's full playtest of the finished build; revisions made from evidence (R8 after the audit, the colliders after the frame-rate trials, the gear rule after the Phase 1 check); the author's look, sound and feel rounds (FRICTIONAL.md); the playthrough bot labelled as a bot; honest limitations (not notarized, P9 on battery only, no outside playtest) | TEST-REPORT.md, FRICTIONAL.md |
| G12 | 7:50 | **The pitch ledger:** the four things Assignment 8 said would exist: a macOS export measured on power and battery (changed), the author's play of the missions and its fixes (changed: four missions), a test report a stranger can rerun (delivered), voices (dropped: subtitles) | TEST-REPORT.md, `a8` |
| V | 8:25 | **Verdict: the five Supervisory Capacities**, each with its moment and commit, in the author's words from FRICTIONAL.md: PA, the house and the GPS route reviewed on 2026-12-17 (`66290b7`); PF, the shader predictions written before the shaders (`2729c26`, then `c055037`); TO, the order of the work set on 2026-11-04 (`b4650fd`); IJ, keeping the dock worker's father and the recording sent to Ethan (`8cc458c`); EI, the move to this game on 2026-10-28 and every layer carried into it (`7385eb8`, `a5` to `a10`). What AI did and what the author owns | FRICTIONAL.md |
| Y | 9:20 | Your Turn: revise one design hypothesis and name its test | bookend |
| O | 9:45 | The regular outro card | bookend |

## Rules it keeps

- Short exact excerpts with their IDs; nothing paraphrased as a quote; FRICTIONAL.md's reflections
  quoted, never rewritten.
- Document boards are labelled as reconstructed views; game images are the walkthrough's real takes
  with their hashes; held frames are labelled.
- The author's playtest of the export is cited only once it has happened (TEST-REPORT.md's human
  check).
- Brutalist's gates: type at least 41 px at 4K, 4.5:1 contrast, loudness, the outro lock;
  `./art godot-gdd --check --gdd GDD.md` before and after the render.
