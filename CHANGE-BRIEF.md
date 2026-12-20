# CHANGE-BRIEF.md: the final project, from brief to export (Assignment 10)

**Status: approved by the author on 2026-12-18 ("the goal is to satisfy all final project
requirements"), drafted that day by Claude Code from the records. Assignment 10 asks for this
brief before the first agent run; it was gathered here near the end instead, so each part below
quotes where it was first written, with the commit that shows it came before its code.**

**How this brief came to be.** Assignment 10's parts were briefed before their code, but in three
places, each committed first. This file brings them together as the final project's brief and
quotes each with the commit that shows it came first. What is new is marked *written
2026-12-18*; it was written after the work and is not a prediction.

| Part | Where it was written first | Committed |
| --- | --- | --- |
| The export target, the renderer, the export's predictions (P6 to P9) | Phase 1's brief, approved by the author on 2026-10-30, now `docs/PHASE_BRIEF.md` §1 to §7 | `f39cbf9`, 2026-10-30, before any of its code |
| The save rules | `docs/PHASE_BRIEF.md`, "Revision 2026-11-02", approved on 2026-11-03; version 2 (missions in a row) | before any save code; `b4650fd`, 2026-11-04 |
| The game-AI technique, its rules R1 to R17 and its test contract | Assignment 9's brief, `git show a9:CHANGE-BRIEF.md` | tag `a9` |
| The four missions, the camera, the cinematics | `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, approved on 2026-12-15 | before the rework's code |

Earlier briefs stay at their tags (`git show a5:CHANGE-BRIEF.md` … `git show a9:CHANGE-BRIEF.md`).

## 1. The element: Assignment 9's behaviour tree in the finished game

The technique is unchanged: a behaviour tree written from scratch (`game/shared/ai/`: Selector,
Sequence, Condition, Action, Wait) fed by a suspicion meter, deciding for every guard in real play.
It meets the brief's minimum for a behaviour-tree character: at least three behaviours with tree
priorities (the patrol guards' Notice, Investigate and Patrol; the armed men's Attack, Alert, Chase
and Patrol), hysteresis where a boundary could flicker (the meter rises in sight and drains out of
it, so a man at the edge of a cone neither snaps to sure nor forgets at once), and read-only state
the tests read (`state`, `sight`).

**The scenes it now works in:** Mission 2's escape (three patrol guards, `escape.gd`); Mission 3's
wharf fight; Mission 4's roadblock and the airfield's hangar (Adrian's armed men,
`hangar_encounter.gd`).

**What changes with other systems live around it** (*written 2026-12-18*):
- the third-person camera and the cockpit on B (C71): the guards read Ethan's position, never the
  camera;
- crouching (C78): a guard looks for Ethan's chest, lower when he crouches, so low cover hides him;
- the dark (the armed men's sight shortens where a mission sets it);
- takedowns from behind and the three meters (rework spec §9.2 to §9.3);
- the van, which blocks sight (layer 2), and Mission 2's office block;
- the missions decide the game's state: `escape.gd` alone catches Ethan; `hangar_encounter.gd`
  alone changes his health (CLAUDE.md, "One authority").

## 2. The test contract (Assignment 9's, unchanged)

Tests read each guard's `state` and `sight` (his meter, read-only), positions, and his board's
`seen`; the debug view's answers only where R16 tests them. They move Ethan by key presses or as a
labelled placement, never by setting a guard's internals. Every guard test runs at 60 fixed frames
a second through `scripts/run-test.sh`; the meter is also checked at 30 ticks a second, so it is
known to use `delta` (`test_ai_meter`).

## 3. Save rules (written first; quoted from `docs/PHASE_BRIEF.md`, revision 2026-11-02, v2)

- **Path and format:** `user://progress.cfg` (Godot's ConfigFile text) for progress and
  `user://settings.cfg` for settings; the version field is read before any other.
- **Missing:** a new game. **Corrupt:** warn, stay playable, keep the bad file aside.
  **Newer version:** warn, stay playable, and never overwrite it. **Unwritable:** warn and stay
  playable.
- **Writing:** the whole file validated before live state changes; a temporary file, then a rename
  over the old one.
- **Tests:** the save path is injectable; a test-mode session saves nothing unless the test sets a
  path; `scripts/run-test.sh` runs every test with `HOME` at a scratch folder and fails if the real
  save folder changes (the override verified on macOS on 2026-11-03).

## 4. The export target and its renderer (Phase 1's, quoted)

- **Target:** macOS desktop. **Renderer:** Forward+, on Metal.
- **Earlier features at risk:** none of Assignment 10's list; Forward+ supports decals, compute
  shaders, particle trails and particle SDF collision. The switch from Compatibility (2026-10-30,
  C12) came before the effects and animation, and every Assignment 5 suite and look check was rerun
  after it.
- **State expected:** "export-ready on this Mac, but only if the exported app launches and plays.
  Otherwise source-ready, with the error kept as evidence."

## 5. The pitch ledger

Assignment 8's "will exist" list (`git show a8:pitch/PROJECT-BRIEF.md`), with what was expected
when this brief was written (*written 2026-12-18, near the end: expectations at the time, not
early predictions*):

| Will exist | Expected |
| --- | --- |
| A current macOS export, measured on power and battery | Delivered if the author measures the exported build windowed; changed otherwise |
| The author's own play of Missions 2 and 3, and its fixes; story improvements | Changed: four missions after the rework; delivered once the author's playtest is recorded |
| A test report for all three missions that a stranger can rerun | Delivered, for four missions |
| Voices for the story scenes | Dropped: subtitles, as the October design said |

## 6. Predictions

| # | Prediction | Written | Outcome |
| --- | --- | --- | --- |
| P6 | Without exclude filters the pack would ship `tests/` and `experiments/`; with the preset's filters it ships neither | Phase 1, `f39cbf9` | Held: the 2026-12-18 pack listing has no test or development file |
| P7 | A fresh import creates only `game/.godot/` (ignored) and `.uid` files for new scripts, which are committed | Phase 1, `f39cbf9` | Held: the clean clone's import created exactly two `.uid` files, committed in `7e27dac` |
| P8 | With templates, `--export-release` writes a macOS `.zip` that launches; without templates it stops with a missing-template error | Phase 1, `f39cbf9` | Held both ways: a run with `HOME` at the scratch folder stopped with "No export template found"; with the installed templates it built `Blackridge.zip`, which ran headless |
| P9 | A 10-minute windowed drive at 1280×800 stays at or above 45 FPS | Phase 1, `f39cbf9` | Nearly, not as worded: on the final build (`c2b4f3f1`, on battery) the drive averaged 67.6 FPS and held 45 or more through 96% of its seconds, the slowest 32; before C89 it ran at 9 to 15 (PERFORMANCE.md) |
| A1 | One gap Assignment 9's tests do not cover: what a searching guard walks through; he is no physics body, so nothing stops him at a surface | *2026-12-18*, before the audit ran | Held: `audit_guard_search.gd` found him inside the warehouse for 634 ticks in 5 searches |
| A2 | Where the tests' runs save once persistence exists: under the scratch `HOME` (`.scratch-home/`), never the player's folder | Save rules, 2026-11-02 | Held in every run (`scripts/run-test.sh`'s check) |
| A3 | `--export-pack` needs no templates and writes the pack; `--export-release` does | Phase 1 | Held (above) |

## 7. Failure cases and how they are caught

1. **A guard walks through something solid** while the tests pass: the audit measures his body's
   clearance every tick (`audit_guard_search.gd`, `test_guard_search_clearance`).
2. **A test writes the player's real save:** `scripts/run-test.sh` fails on any change to it.
3. **The export ships tests or development scenes:** the pack listing is inspected.
4. **Checks pass on top of script errors:** `scripts/run-test.sh` fails on any `SCRIPT ERROR`,
   `SHADER ERROR` or `Failed loading resource` line.
5. **A rename breaks a reference:** every suite reruns after it, and `check_names.py` keeps the
   names.

## 8. What must not change

The earlier layers and their tests: Assignment 5's shaders (the author's own), Assignment 6's
effects, Assignment 7's clips, Assignment 9's technique and its rules, except where a dated
revision below says why.

## Revision 2026-12-18: rule R8, after the audit

The audit (A1) found the patrol guards walking through the warehouse to where they had seen Ethan
over its lower part. **R8 now reads:** after a good look, a guard walks toward where he last saw
Ethan only as far as his body can go in a straight line without meeting anything solid, stopping
0.1 m short, and looks about from there. Assignment 9's S2, Ethan seen in the open, is unchanged
and still passes; `test_guard_search_clearance` pins the new case (`604f100`, `d522923`).

## Revision 2026-12-18, evening: props made for the game (C84)

At the author's word ("lets do ourselves few things and add them"), three props and two clips were
made for the game and placed on the harbour flats: the airfield's windsock (an FAA L-807 wind cone,
flying on its own clip), a channel buoy (a USCG 5x11 lighted buoy riding the chop, its light "Fl G
4s") and eight traffic cones by the harbour crane. The harbour mouth's pile beacons were found
swapped and set red right returning. Nothing above changes: the props read no game state, none
blocks a guard's sight or a mission's path (`test_made_props` P7 reads Mission 3's cover and the
men's walks from `ambush.gd`), and the world's light budget holds (`test_place_machines` K4).

After them the full suite passed 177 of 177 at `f3656fd`, the playthrough reached the title screen,
and the export was made again: a pack listing of 2,210 files with no test or development file,
`Blackridge.zip` with SHA-256 `f45d2871d1e174f763fc10988ac4c9ae427d4ab52f3c4b967d1f8698bbbe90d0`,
and the exported app ran 600 frames headless, exit 0 (P6 and P8 held again). The frame budget was
rerun on the final build (`ace0af5`): a guard's own step takes 0.0073 ms, as at `a9`; the morning's
slower reading came from a loaded machine (`PERFORMANCE.md`).

## Revision 2026-12-18, night: 57 more sound effects (C85)

At the author's word ("add another 50-60 more sound effects. make sure they are nice and
professional"; "do till our credits are over"), 57 sounds were generated by the author with
ElevenLabs and wired into the game: the M16's own shot, its casings, impacts, empty click and
reload; the takedown and a body falling; the menus' and the play screen's cues; the van's
switches; vehicles heard on the road; the places' ambience; the cutscenes' events; and the ending's
afternoon, which falls silent at the black. Nothing above changes: no sound reads or writes game
state, the guards decide as before, and the world's light budget holds. `test_more_sounds` (11/11)
pins them; the full suite passed 178 of 178. The export was made again on the build with them
(`3580266`): a pack listing of 2,326 files with no test or development file, `Blackridge.zip` with
SHA-256 `c2e7471465bcf1a9b39344334a4781850bbcf7c6fb23e7062dccfcdc469d3a72`, the exported app 600
frames headless, exit 0; the frame budget held (a guard's own step 0.0074 ms, as at `a9`).


## Revision 2026-12-19: Lily's walk (C86) and livelier places (C87)

At the author's word, Lily was rigged again on Mixamo with the author's chosen clips (C86,
`test_lily_walk`), and the places were made livelier with downloaded props ("make the locations
more lively, add lot of props ... download already existing old abondanded places or oil rig
places"; C87, `test_lively_places`): the airfield's derelict east corner, an old plane's wreck in
the hangar, the hangar office furnished, a rig moored in the harbour, and props at the depot and
the viewpoint where Maya meets Ethan. Nothing above changes: the props read no game state; they are
solid where real things are and block the men's sight as walls do, and none stands on the men's
posts or walks, the van's ways or a mission's marks (`test_lively_places` L2, L7, L8); the rig's
lights are emission, so the world's light budget holds (`test_place_machines` K4). The full suite
passed 180 of 180 (3,245 checks), and the playthrough reached the title screen.

## Revision 2026-12-19, evening and night: the play screen, the frame rate, the dial and a real neutral (C88 to C93)

At the author's word, watching the game in a window: the line under the objective and its distance
went, and the van got its health, shown with a heart (C88). The frame rate was measured in the
game's window, 9.4 FPS on battery and 12.3 on power; trials found the cost in the 55 lamp rain
colliders taking their height fields every frame, and at the author's word ("Yes, change it") they
take them when moved, one setting in each of Assignment 6's six lamp rain scenes (C89: §8's earlier
layers, changed here with the author's OK). Dial G took the speed number's place (C90), the meters
on foot became an icon strip at the top right (C91), the van got a real neutral on Q, the lever one
notch a press, its engine's sound turning free of the wheels in N (C92), and the rifle's card and
the controls name the M16 (C93); each look was drawn first for the author to choose from. Nothing
above changes otherwise: the guards decide as before, the missions decide the game's state, the
light budget holds, and Phase 1's "Gear change blocked while moving" now reads the lever through N.
P9 on the final build: nearly, not as worded (above; PERFORMANCE.md). After them the full suite passed (183 runs, 3,264 of 3,264 checks), the playthrough reached the title screen, and the export was made again at `318b6eb7`: a pack listing of 2,488 files with no test or development file, `Blackridge.zip` with SHA-256 `ad9fc79d8fa58c6514cc8e4da083e076aeef212a36834dc2fffabd655feedf72`, and the exported app ran 600 frames headless, exit 0 (P6 and P8 held again).

## Revision 2026-12-20: the films and the submission

Both films were made with the course's Brutalist workflows and the walker modifier from the game
source of `318b6eb7`: the walkthrough (`claude-liam-blackridge-walkthrough.mp4`, 22:32) and the GDD
film (`claude-liam-blackridge-gdd.mp4`, 7:50), named with their SHA-256s and OneDrive links in
README.md and SUBMISSION.md. The author played the finished game and its exported build and
approved them ("i tested everything and everything is approved"; "i confirmed everything and
everything is working, everything is done according to what i want"), so the human checks are
done and the pitch ledger reads 2 delivered, 1 changed, 1 dropped (Film 2, rendered before the
approval, shows 1 / 2 / 1). Nothing above changes: `game/` and `teach/` at `a10` are those of
`318b6eb7`, the commits after it change records and film notes only, and the export at
`318b6eb7` (`Blackridge.zip`, SHA-256
`ad9fc79d8fa58c6514cc8e4da083e076aeef212a36834dc2fffabd655feedf72`) is `a10`'s. The corrections the
author flagged while watching the films continue on `develop` after the submission.
