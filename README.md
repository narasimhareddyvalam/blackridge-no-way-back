# Blackridge: No Way Back

**A narrative-driven 3D crime thriller built solo in Godot 4: rainy nights, cockpit driving, and guards that decide for themselves.**

<p align="center">
  <img src="captures/audit/ending/a4/19_the_title.png" width="49%" alt="Title card" />
  <img src="captures/audit/ending/a4/02_maya.png" width="49%" alt="Cutscene: Maya in the rain" />
</p>
<p align="center">
  <img src="captures/trees/driver.png" width="32%" alt="Night drive from the cockpit" />
  <img src="captures/audit/ending/a4/04_police_lights.png" width="32%" alt="Cutscene: police lights on the wet road" />
  <img src="captures/tail_lamps/3_braking_now.png" width="32%" alt="The van braking in the rain" />
</p>

## Overview

After a fatal night-time accident he believes nobody witnessed, delivery driver **Ethan Cole** is
drawn into increasingly dangerous freight jobs in the rain-worn town of Blackridge. He slowly finds
out that his sister Maya has been steering him toward a crime boss who is holding her young
daughter hostage.

| Mission | What you do |
|---|---|
| **1 · Night Freight** | Learn the van and the night route; a hit in the rain that someone recorded |
| **2 · The Wrong Cargo** | Collect a sealed load, see what it really is, and slip past the warehouse guards |
| **3 · Dead Freight** | Sent into a trap, Ethan fights back with a gun for the first time and learns Maya set him up |
| **4 · Last Run** | Ethan forgives Maya, and together they get Lily back the night Adrian tries to fly her out |

Story cutscenes, an epilogue and a final stinger tie the missions together. The design is in
[GDD.md](GDD.md), every feature labelled proposed, implemented, tested or human decision pending.

**Engine:** Godot 4.7.2 stable (standard, GDScript). **Renderer:** Forward+ on Metal, with MetalFX
temporal upscaling on macOS. **Made on:** a MacBook Air M4 (16 GB), macOS.

## Highlights

**Game AI**
- A **behaviour tree written from scratch** in GDScript (Selector, Sequence, Condition, Action,
  Wait), fed by a **suspicion meter**, deciding for every guard in the game.
- Patrol guards notice, investigate and return to patrol, with sight and hearing; armed men alert,
  chase and attack. **Press F3** in Missions 2 to 4 to see each guard's branch, meter and sight.
- An audit of the guards in the finished game found them walking through the warehouse when they
  searched; they now stop short of anything solid (`game/tests/audit_guard_search.gd`).
- Within its budget of 0.1 ms per guard per frame (0.04 to 0.09 ms on the final build,
  [PERFORMANCE.md](PERFORMANCE.md)).

**Graphics, effects and sound**
- Hand-written shaders (a night dashboard's dimming, a foggy windshield) and shaders written for
  the house, fields and hills.
- GPU particles: wiper spray, roof water spill, rain in lamp light, exhaust vapour.
- Rain on the glass, wet roads, headlights, a forest, a harbour, an airfield and a family home.
- Sounds generated with ElevenLabs; rain muffled in the cab and open on foot.

**Play**
- A drivable van with a working cockpit; third person on foot and at the wheel, the cockpit on B.
- Stealth past patrol guards, fights with a rifle, takedowns from behind, a GPS route on the map.

**Engineering**
- **3,231 automated headless checks in 178 suites**, all passing ([TEST-REPORT.md](TEST-REPORT.md)).
- Checkpoint saving under rules written before any code; a macOS export that builds and runs.
- Each course milestone is tagged (`a5` to `a9`, then `a10`).

## Getting started

You need **[Godot 4.7.2 stable](https://godotengine.org/download)** (the standard edition; .NET is
not needed) on macOS. To export, you also need its 4.7.2 export templates (Editor → Manage Export
Templates). From the repository root, import each project once before the first run:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --path teach/solution --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --path teach/starter --import
```

The import writes Godot's cache in each project's `.godot/` folder, which Git ignores.

## How to run

In Godot's Project Manager, choose **Import**, select `game/project.godot`, then press **F5**. Or
from a terminal, at the repository root:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```

The front menu starts a new game or continues from the last checkpoint. Settings → Controls lists
every control. The exported build is linked under [Demo films and the build](#demo-films-and-the-build).

## Controls

| Where | Action | Key |
| --- | --- | --- |
| Driving | Accelerate, brake and reverse, steer | W, S, A, D |
| Driving | Forward or reverse when stopped; handbrake | Q; Space |
| Driving | Headlights low, high, off; wipers; horn | L; V; H |
| Driving | Indicators left and right; hazards | Z, C; X |
| Driving | Windows; cab light; centre the view | J, K; I; F |
| Driving | Recover the van when stuck | R |
| Both | Switch view: third person or cockpit | B |
| Both | Get in or out, open, take, use | E |
| Phone | Answer a call | T |
| On foot | Move, look, sprint, crouch | W A S D, mouse, Shift, C |
| Combat | Aim, fire, reload | right mouse, left mouse, R |
| Any time | Pause menu; the guards' debug view | Esc; F3 |

Every menu works by keyboard alone (focus is set when it opens) and by mouse.

## Tests

Every check runs headless. `scripts/run-test.sh <test>.gd <fps>` runs one test at that many fixed
frames a second: **60** is the time mode of every suite (frame-counted); the night-dimming test
also runs at 30 and 144. A run fails on any `SCRIPT ERROR`, `SHADER ERROR` or
`Failed loading resource`, and on any change to the player's real save folder (each test runs with
`HOME` at a scratch folder).

```sh
# every documented check: the 178 suites, the tools checks, Assignment 9's teaching checks
scripts/run-all-tests.sh --workers 3
# one suite, for example the guards
scripts/run-test.sh test_ai_stealth.gd 60
# the tools checks: the van's art, every file's name, the sound loops, every asset's origin
python3 tools/tests/check_first_drive_art.py
python3 tools/tests/check_names.py
python3 tools/tests/check_sound_loops.py
python3 tools/tests/check_assets.py
# Assignment 9's exercises: each passes on the solution and fails on an assertion on the starter
GODOT_PROJECT=teach/solution scripts/run-test.sh check_tree.gd 60
GODOT_PROJECT=teach/starter scripts/run-test.sh check_tree.gd 60
# the guards' audit, the frame budget, and the scripted playthrough (not a playtest)
scripts/run-test.sh audit_guard_search.gd 60 900
bash logs/a10/cost/run_cost.sh
scripts/run-test.sh playthrough.gd 60 1500
```

The suites are listed in `scripts/tests.txt`; results and what they cannot show are in
[TEST-REPORT.md](TEST-REPORT.md).

## Export and the state claimed

**State claimed: export-ready, for macOS.** The preset `macOS` in `game/export_presets.cfg` (a
universal app, ad-hoc signed, not notarized) leaves out `tests/`, `experiments/`, `previews/` and
the benchmark scene, and carries no credentials. Evidence (`logs/a10/sounds2/export/`, re-exported
at `3580266` after the 57 more sound effects, C85; the earlier exports are in `logs/a10/export/`
and `logs/a10/props/export/`):

- `--export-pack` listing: 2,326 files, none of them tests or development scenes;
- `--export-release` with the installed 4.7.2 templates built `Blackridge.zip`, 835.8 MB, SHA-256
  `c2e7471465bcf1a9b39344334a4781850bbcf7c6fb23e7062dccfcdc469d3a72`;
- the exported app ran its main scene headless for 600 frames, exit 0, no error lines.

The author's play of the exported build is the human check still to record. Because the app is
not notarized, macOS on another Mac asks before opening it (right-click → Open).

```sh
mkdir -p builds/pack builds/macos
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --export-pack "macOS" ../builds/pack/blackridge_pack.zip
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --export-release "macOS" ../builds/macos/Blackridge.zip
```

## Demo films and the build

The two final films, made with the course's Brutalist workflows and the walker modifier, and the
exported build are stored in the course media storage, not in Git:

| What | File | SHA-256 | Link |
| --- | --- | --- | --- |
| Film 1, godot-walkthrough: what the finished game does | to come | to come | to come |
| Film 2, godot-gdd: why it is specified that way | to come | to come | to come |
| The macOS build | `Blackridge.zip` | `c2e7471465bcf1a9b39344334a4781850bbcf7c6fb23e7062dccfcdc469d3a72` | to come |

## Pitch ledger

Assignment 8's pitch (`git show a8:pitch/PROJECT-BRIEF.md`) promised four things:

| Will exist | Status |
| --- | --- |
| A current macOS export, measured on power and battery | **Changed**: exported and run; its frame rate on battery not yet measured |
| The author's own play of Missions 2 and 3, and its fixes; story improvements | **Changed**: the story reworked into four missions; the author's playtest still to record |
| A test report for all three missions that a stranger can rerun | **Delivered**, for four missions |
| Voices for the story scenes | **Dropped**: subtitles, as the design said |

The evidence for each is in [TEST-REPORT.md](TEST-REPORT.md).

## Starting point and credits

Blackridge is the author's own Godot 4 project, begun in October 2026 for this course's final
project, not from a Walker demo or `walker-jumpman`. Git records it as found on 2026-10-28
(`e81ec92`). It replaced the author's game from Assignments 2 to 4, a 2D horror game
(FRICTIONAL.md, 2026-10-28), so the repository is named `blackridge-no-way-back`, not `walker-…`.

How the earlier layers are carried:
- **Generated art and sound:** generated sounds (ElevenLabs) and generated textures and models
  made by the game's own scripts (`tools/art/`).
- **Blender assets (Assignment 3):** Assignment 3's assets belonged to the 2D game. This game's
  Blender work replaces them: the van made fictional and fitted with working doors, the family
  house, the farm's barn and silo, and every downloaded model converted in Blender
  (`tools/art/build_*.py`, `convert_*.py`).
- **A GDD and a 3D interaction with collision or physics (Assignment 4):** this game's GDD
  ([GDD.md](GDD.md)) and its van, which collides, recovers and never traps itself
  (`test_collision`, `test_recover_escape`), with Ethan on foot getting in and out.
- **A shader and a material, particle effects, animation wired to player actions, the game-AI
  technique:** tags `a5`, `a6`, `a7` and `a9`, all still in the game and tested.

[ASSETS.md](ASSETS.md) sorts every asset in the game by where it came from: made for this game,
generated for it (the ElevenLabs sounds), downloaded and changed, or downloaded as-is, each with
its source and licence; `tools/tests/check_assets.py` checks that it covers every file. Every
tool and source is credited in [SOURCES.md](SOURCES.md), and each downloaded asset in the
`ATTRIBUTION.md` and `POLYHAVEN.md` files beside it.

## What's where

| Path | What it is |
|---|---|
| [`game/`](game/) | The Godot project: scenes, scripts, shaders, effects, missions and tests (`game/tests/`) |
| [`teach/`](teach/README.md) | A standalone teaching package on the guards' behaviour tree: starter and solution projects, exercises and a tutorial |
| [`docs/`](docs/) | Game design, story, architecture, design decisions, validation and playtest guides |
| [`scripts/`](scripts/), [`tools/`](tools/) | The test runner and development tools |
| [`captures/`](captures/), [`evidence/`](evidence/), [`logs/`](logs/) | Screenshots, visual evidence and test logs behind each change |
| [`youtube/`](youtube/) | The films' scripts and build notes (the pitch material is kept in tag `a8`) |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | The plan to finish the game |
| [`docs/DEVELOPMENT_LOG.md`](docs/DEVELOPMENT_LOG.md) | Dated development record: requests, approvals, problems and fixes |
| [`SUBMISSION.md`](SUBMISSION.md), [`HANDOFF.md`](HANDOFF.md), [`CHANGE-BRIEF.md`](CHANGE-BRIEF.md), [`FRICTIONAL.md`](FRICTIONAL.md), [`TEST-REPORT.md`](TEST-REPORT.md), [`PERFORMANCE.md`](PERFORMANCE.md), [`SOURCES.md`](SOURCES.md) | Course records: the latest submission, handoffs, the design brief, the honest log, test results, frame times and sources |
| [`ASSETS.md`](ASSETS.md) | Every asset in the game: made for it or downloaded, with its source and licence |
| [`docs/TUNING.md`](docs/TUNING.md), [`docs/LANGUAGE_NOTES.md`](docs/LANGUAGE_NOTES.md) | Assignment 6's tuning record and Assignment 5's shader language notes |
| [`AGENTS.md`](AGENTS.md), [`CLAUDE.md`](CLAUDE.md) | Instructions for AI coding assistants working in this repo |

Start with [`docs/GAME_STORY.md`](docs/GAME_STORY.md) and [`docs/GAME_DESIGN.md`](docs/GAME_DESIGN.md) for the story and design.

## License

Copyright (c) 2026 Narasimha Reddy Valam. All rights reserved: the author's own contributions,
see [LICENSE](LICENSE). The teaching package in `teach/` is MIT (`teach/LICENSE`). Third-party
assets keep their own licences, listed in [ASSETS.md](ASSETS.md) and [SOURCES.md](SOURCES.md).

## AI use

The author designed the game, wrote its story, decided every behaviour and look, and approved each
step. Claude Code (Anthropic's Claude models) wrote most of the code, tests, tools and documents at
the author's direction; OpenAI's Codex set up the repository in October 2026 and did a few later
steps. ElevenLabs generated the sounds; Blender, driven by scripts, built and converted the
models. Who did what, assignment by assignment, is in [SOURCES.md](SOURCES.md); the author's own
account is in [FRICTIONAL.md](FRICTIONAL.md).

---

# Course and development notes

The sections below are the original per-assignment records, kept as they were written. The early status notes reflect the plan as of 2026-10-30.

## Early project status (2026-10-30)

**Final-project plan (2026-10-30).** [docs/ROADMAP.md](docs/ROADMAP.md) is the plan to finish the
game by 2026-12-20 for Assignment 10. It covers:
- all three missions;
- a near-photoreal rainy night;
- the Forward+ renderer;
- a macOS export.

A realistic game comes first and the course assignments take priority. Selling it later
is optional. Built so far on the `develop` branch:
- Forward+;
- low-beam headlights that light the road;
- a darker night;
- a single-lane road through about 6,500 pines with ferns and undergrowth;
- windshield rain that the wipers clear;
- a new gauge cluster, round vents and a new steering wheel. The author's decisions are C11–C15 in
[DESIGN_DECISIONS.md](docs/DESIGN_DECISIONS.md). Nothing in that plan is built yet, and the
rest of this section describes the game as it is today.

The first vehicle prototype is implemented in `game/app/first_drive.tscn` and set
as the main scene. It includes an industrial road loop, cockpit controls and
instruments, live-view camera wiring, windows, wipers, lights, synthesized audio,
a depot test objective, and basic third-person entry/exit.

The approved steering, audio-loop, checkpoint-feedback, and measured-speed fixes
are implemented. The retained regression suite passes **64/64 checks**. This is
ready for the author's **Phase 1 playtest**, with acceptance still pending:
[how to launch and what to try](docs/PLAYTEST.md). Graphics, perceived audio
quality, normal application-data persistence across launches, full driving
completion, and sustained M1 performance remain unverified. See the
[current validation report](docs/VALIDATION.md) for results and limitations.

The author sets detailed functional realism as the game-wide quality target.
Current procedural geometry and synthesized sounds are prototype assets. Final
audio may be generated or selected in ElevenLabs at the author's direction;
[current audio and replacement guidance](docs/AUDIO.md) records that decision.

The first approved visual pass now replaces the van/cockpit primitives with
authored GLBs and adds surface maps, depot detail, approximate local reflections,
and revised glass/rain shading. [VISUALS.md](docs/VISUALS.md) explains the code,
asset sources, Blender startup limitation, and pending graphical review. This
pass was rejected by the author as still unrealistic; target-hardware profiling
also remains pending. Automated checks do not establish visual acceptance.

Explain each implementation batch and obtain approval before changing code.
The chronological [development record](docs/DEVELOPMENT_LOG.md) tracks requests, approvals,
problems, solutions, and actual checks. Git history starts at the 2026-10-28
baseline commit `e81ec92`.

## Assignment 9 — Teach one game-AI technique: the guards' behaviour tree

**Starting point:** tag `a8` (`0a1c50e`). **Engine:** Godot 4.7.2 stable. **Renderer:** the game,
Forward+ (desktop default); the teaching projects, GL Compatibility. **Repository name:**
`blackridge-no-way-back`, not `walker-…`: games changed before Assignment 4 (FRICTIONAL.md,
2026-10-28). Designed in its brief (`git show a9:CHANGE-BRIEF.md`); the learning objectives (§3)
and the exercise designs (§6) are the author's.

**What it added:**
- **A behaviour tree, written from scratch** (`game/shared/ai/behaviour_tree/`: Selector,
  Sequence, Condition, Action, Wait), fed by a **suspicion meter** (`game/shared/ai/suspicion_meter.gd`).
  It now decides for the guards in two missions:
  - **Mission 2's escape:** three unarmed patrol guards (Notice, Investigate, Patrol). A guard
    who glimpses Ethan stops and turns to him. If Ethan slips away, the guard goes to where he
    was last seen, looks about for 4 s and returns to his round. Running near him gets heard.
  - **Mission 3's hangar:** Adrian's three armed men (Attack, Alert, Chase, Patrol).
- **The guards' debug view: press F3** (the `ai_debug` action) in either mission. Over each guard
  it shows the branch he is in, each node's answer this tick (green SUCCESS, red FAILURE, yellow
  RUNNING), his suspicion meter, his sight cone, and where he last saw or heard Ethan.
- **Tests:** eight `game/tests/test_ai_*.gd` (44 checks), pins recorded before the change, and
  `game/tests/cost_ai.gd`. Results are in [TEST-REPORT.md](TEST-REPORT.md).
- **The teaching package, [`teach/`](teach/README.md):** standalone starter and solution
  projects, four exercises whose checks fail on the starter and pass on the solution, the
  tutorial, the debugging guide and the report.

**Run it:**
- Open `game/` in Godot 4.7.2 and press F5. Mission 2's guards are in its escape; Mission 3's
  men are on the airfield.
- The exercises: [`teach/README.md`](teach/README.md).
- The tests, from the repository's root:

  ```sh
  LOG_DIR=logs/ai/check scripts/run-test.sh test_ai_stealth.gd 60
  GODOT_PROJECT=teach/solution scripts/run-test.sh check_tree.gd 60
  ```

**Controls added:** F3 toggles the guards' debug view. Every other control is unchanged.

**Known limitations:**
- The guards walk in straight lines with no collision and no pathfinding.
- A guard's sight is one ray to Ethan's chest.
- The price is measured headless, so it is the CPU's share only.
- Whether the debug view reads well, and whether the guards feel right in play, are the author's
  checks, still open.
- The tryout has not happened yet, so every claim about how well the teaching works is
  predicted (`teach/REPORT.md`).

**Film:** "How Does a Guard Decide?" (4K, 7 min 43 s), Explain → Show → Try, made by Claude Code
with the course's Brutalist godot-walkthrough workflow from the script the author approved
(`youtube/claude-liam-blackridge-ai-walkthrough/SCRIPT.md`). Footage: scripted input on the real
game and on teach/, recorded from `849bcea`. File `claude-liam-blackridge-ai-walkthrough.mp4`,
SHA-256 `8a13d27cb8dd2309e55d6877c61c277a7ea8700c14474dd5cfe037d8b5e9af9d`, on OneDrive:
[watch the film](https://northeastern-my.sharepoint.com/:v:/g/personal/valam_n_northeastern_edu/IQCOZQOkAvxOQYW7yONodddoAWVkTAp8CFj7spWVRk6lMx8?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=US5o73). The film is not in GitHub; how it was built and checked:
`youtube/claude-liam-blackridge-ai-walkthrough/BUILD-LOG.md` and `_qc/VISUAL-QC.md`.

## Assignment 7 — Animation

Four clips, designed in that assignment's brief (`git show a7:CHANGE-BRIEF.md`) and its dated
revisions. Each lives as a resource and has one authority that plays it.

- **Ring (the cycle; the graded sprite clip):**
  - a `Sprite2D` with an `AnimationPlayer` frame track (`RingIcon`, `RingPlayer`) on the dash's
    navigation screen;
  - six 64 × 64 cells drawn by `tools/art/make_phone_ring_sheet.py`, 10 fps, `LOOP_LINEAR`;
  - clip `game/animations/phone_ring.tres`;
  - played only by `navigation_display.gd` while Maya's call rings.
- **EnterVan (the committing action; the graded rig clip):**
  - Mixamo's "Entering Car" on Ethan's imported rig (`ethan.glb`, 30 fps, `LOOP_NONE` set in
    `ethan.glb.import`);
  - played only by `driver.gd` when E is pressed at the driver's door;
  - the app's boarding reads its frames 22, 32, 48 and 62.
- **Rifle reload:**
  - Mixamo's captured "reloading", upper body only, on a second player (`UpperBody`) over Ethan's
    legs, 100 frames;
  - the M16's magazine and charging handle move on its frames;
  - played by `driver.gd` through `rifle_carry.gd` in Mission 3 (C68).
- **Shock:**
  - 105 frames keyed by `tools/art/make_ethan_shock.gd` over EnterVan's last frame;
  - Ethan in the driver's seat after the hit, his hands on the wheel, seen through the windshield
    for 3.5 s inside Mission 1's 4 s hold (C67).

**Starting point:** the game at the end of Assignment 6 and Phase 2 (`a6`, then `develop` to
2026-11-22), with no sprite clip on the dash and EnterVan already in the game, played from
seconds.

**Engine and renderer:** Godot 4.7.2 stable, Forward+, on macOS (Apple M4).

**Run:** `/Applications/Godot.app/Contents/MacOS/Godot --path game`, or open
`game/project.godot` and press F5. Where each clip is seen:
- the ring: Maya calls on the climb out of the depot;
- EnterVan: walk to the driver's door and press E;
- the reload: Mission 3, the hangar; hold the right mouse button to aim, then press R;
- the shock: Mission 1, when the van stops after the hit.

**Controls:** as Assignment 6's, below. Added for Mission 3 (`project.godot`, flagged for the
author): the right mouse button aims, the left mouse button fires, and R reloads while the rifle
is out (elsewhere R recovers).

**What this assignment added:**
- the brief, the pins and `CLAUDE.md`'s authority rules;
- the ring sheet, its clip and the drawn pulse it replaces;
- EnterVan's loop mode in the importer, and the boarding moments expressed in its frames;
- the read-back, structure, state and edge tests, the mutations, and the fix for a pause during
  the fade (#374);
- the rifle with its fifteen Mixamo clips, the hold that keeps it in his hands, and the reload;
- the shock shot;
- the EnterVan strips r0 and r1 (`docs/TUNING.md`; r1 moved the cut so the player sees him climb in).

Results are in the Assignment 7 section of [TEST-REPORT.md](TEST-REPORT.md), and sources in
[SOURCES.md](SOURCES.md).

**Known limitations:**
- Step 7's r1 is Claude Code's decision while the author was away (#406). The author's verdict
  on it, and the observation-driven revision, are open.
- The author's human checks are open: the ring's seam over five wraps, the motion reading in play,
  and the ring against the dash at night.
- Every strip is a fixture capture: the van placed, the run sheet treated as signed, Mission 3 at a
  saved stage.
- The door moves one frame (1/30 s) behind Ethan's hand.
- The reload's timer ends one 60 Hz tick before the clip's last frame.
- The shock's shot has no struck man in frame, and his seat is moved forward up to 0.25 m so
  his arms reach the wheel.
- The four Poly Haven texture `.import` files the empty-cache import rewrites are left
  uncommitted, for the author.

**Film:** "Blackridge, Frame by Frame" (4K, 7 min 23 s), made by Claude Code with the course's
Brutalist godot-gamedev skill (walker) while the author was away (#406). It shows `game/` at
`1e7765e`. Its source is in `youtube/claude-liam-blackridge-animation-gamedev/`: script, beat
sheet, capture records, evidence ledger, fact check, QC and build log. File:
`Blackridge-Frame-by-Frame-4K.mp4`, SHA-256 `9dbfd495e2411014449f8642ac4cce2134889a2a9aea42b0ecb168d4fa3d4ed4`. Watch it
on OneDrive, the course's media storage (the Assignment 7 folder): https://northeastern-my.sharepoint.com/:f:/g/personal/valam_n_northeastern_edu/IgCJJIQEBdPOQIXjGOoYxva0AQGV6SCr4LIiJIzFIg1gJHY?e=C5NQm3

The film is not in GitHub.

To check the clips:

```sh
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_ring_readback.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_rig_readback.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_reload_readback.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_shock_readback.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_animation_structure.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_animation_states.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_animation_edges.gd 60 900
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_reload_edges.gd 60 900
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_shock_state.gd 60 200
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_animation_pins.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_reload_pins.gd 60
LOG_DIR=logs/animation/<step> scripts/run-test.sh test_shock_pins.gd 60 200
```

## Assignment 6 — Particle effects

Four particle effects, all `GPUParticles3D`, designed in that assignment's brief
(`git show a6:CHANGE-BRIEF.md`). Their scenes and textures are in `game/effects/`.

- **A1, wiper flick:** water thrown off the driver's blade at each top turn of its stroke.
  `van_particles.gd` fires it from `wiper_swept`.
- **A2, roof spill:** water pours off the front of the roof onto the glass on a hard brake from
  8 m/s, with a 20 s refill.
- **B1, lamp rain:** rain in every lamp's light while the camera is within 65 m, with splashes
  where the drops land. Driven by `game/features/environments/industrial_loop/lamp_rain.gd`.
- **B2, exhaust vapour:** follows the engine and the throttle through `amount_ratio`.

**Starting point:** the game at `c1ee48f` (2026-11-07): Assignment 5 (tag `a5`) and the final
project's Phase 1, with no particle effect in it.

**Engine and renderer:** Godot 4.7.2 stable, Forward+ (Godot's desktop default), with MetalFX
temporal upscaling at 75% on macOS.

**Run:** open `game/project.godot` in Godot 4.7.2 and press F5, or run
`/Applications/Godot.app/Contents/MacOS/Godot --path game`. The main scene is
`res://app/first_drive.tscn`. Each effect's preview scene in `game/previews/` also runs on its
own (F6 in the editor). The previews are fixtures that put each effect's event on the brief's
frames, and the export leaves them out.

**Controls:** the opening menu lists them: W / S accelerate and brake, A / D steer, W A S D walk
on foot, Shift run, Q forward or reverse, Space handbrake, Z / C indicators, X hazard lights,
L headlights, V wipers (the wiper flick follows them), I cabin light, J / K windows, H horn, the
mouse to look around, F center view, E get in or out, T answer a call, R recover, Esc pause.
**F9 turns vsync off and on** for the FPS check; it is a debug key, not in the menu.

**What this assignment added:** the four effects, their controllers, the configuration and state
tests, the mutations, the previews, the strip script and the cost script; the brief, the tuning
log and the test report. Revision r1 of all four effects (`docs/TUNING.md`), with its strips before
and after, and the changes to the lamps, the wet road and the roadside around them (prompt log
#150–#158), kept after the author's play (#164).

**Known limitations:**
- Godot's GPU timer reads 0 on Metal, so the GPU price was read from Apple's Metal Performance
  HUD instead (`TEST-REPORT.md`, "GPU price"). B2's exhaust costs 1.1 ms of GPU time behind the
  van, over its 0.30 ms budget; the four effects together, 1.47 ms, are at their 1.45 ms budget.
- The frame itself takes about 26 ms of GPU time from the driver's seat at 1280×800 on the
  MacBook Air's Retina display (about 39 frames a second), above a 60 FPS frame before any
  effect. The world changes (#150–#158) and the display's pixels are the likely causes, unmeasured.
- The Iveco model has no tailpipe, so B2's exhaust position is assumed (brief revision 2).
- B1's real-size splash droplets are faint from a few metres.
- B1's slowest drops fade 2–4 m above the ground.
- A headless run draws no particles and runs no GPU particle process.

**Film:** "Blackridge, Rain and Vapour" (4K, 7 min 41 s), made by Claude Code at the author's
word. The source is in `youtube/claude-liam-blackridge-particles-gamedev/`: script, beat sheet,
the captures' records, evidence ledger, fact check, QC and build log. File:
`Blackridge-Rain-and-Vapour-4K.mp4`, SHA-256 `8080d78ae388f2d6955b40411490b9ec2e64c58eb3e3e8cb44e4728a80539e92`. Watch
it on OneDrive, the course's media storage: https://northeastern-my.sharepoint.com/:v:/r/personal/valam_n_northeastern_edu/Documents/Blackridge_No_Way_Back/Assignment_6/Blackridge-Rain-and-Vapour-4K.mp4?d=w1e15a35c5a7a48f09bb3e724950cdf68&csf=1&web=1&nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=pdTot6

The film is not in GitHub.

To check the effects:

```sh
LOG_DIR=logs/particles/<step> scripts/run-test.sh test_wiper_flick_config.gd 60  # one per effect
LOG_DIR=logs/particles/<step> scripts/run-test.sh test_wiper_flick_state.gd 60   # one per effect
LOG_DIR=logs/particles/<step> scripts/run-test.sh cost_effects.gd 60 300         # headless price
scripts/capture-strips.sh <round>   # frame strips: opens a window per effect
```

- Tuning: [docs/TUNING.md](docs/TUNING.md).
- Results: the Assignment 6 section of [TEST-REPORT.md](TEST-REPORT.md).
- Sources: [SOURCES.md](SOURCES.md).

## Assignment 5 — Shaders, materials and the Godot shading language

This layer adds three hand-written shaders in `game/shaders/` and the code and tests
around them. *Blackridge* replaced the author's Assignment 2–4 game for the final; see
[FRICTIONAL.md](FRICTIONAL.md).

- **Night dashboard dimming** (`night_cluster.gdshader`, `canvas_item`): while the
  headlights are on (L), the instrument cluster fades to a warm, dim amber. The fade
  takes 0.25 s in and 0.35 s out, driven by
  `game/features/vehicles/freight_van/night_dimming.gd`.
- **Foggy windshield** (`foggy_windshield.gdshader`, `spatial`): `light_fog.tres` on the
  windshield and `heavy_fog.tres` on the driver's window. They are overlays, so the
  original glass, rain and wipers are unchanged. The three textures are written by
  `tools/make_fog_textures.py`.
- **Hint experiment** (`hint_experiment.gdshader`): the scene
  `game/experiments/hint_experiment/hint_experiment.tscn` reads one 3×1 grey PNG as
  colour and as data.

Run the tests from the repository root (Godot 4.7.2; the wrapper finds the binary):

```sh
./scripts/run-test.sh test_night_dimming.gd 30   # also 60 and 144
./scripts/run-test.sh first_drive_regression.gd 60
./scripts/run-test.sh first_drive_integration.gd 60
```

In-engine captures open a real window, for example
`/Applications/Godot.app/Contents/MacOS/Godot --path game --script ../tools/captures/capture_night_cluster.gd`.
The results are in [TEST-REPORT.md](TEST-REPORT.md). The spec and context are in that
assignment's brief (`git show a5:CHANGE-BRIEF.md`) and [CLAUDE.md](CLAUDE.md). Credits and who
wrote what are in [SOURCES.md](SOURCES.md).

**Known limitations:**
- Under Compatibility, the hint experiment shows the file's values on both quads. A
  Forward+ comparison matches the sRGB predictions.
- At the light default, five of the fog's seven controls barely show from the driver's
  view (measured in the film's 4K sweep).
- Captures are offline renders at a fixed 60 fps; real-time performance has not been
  profiled on the target MacBook Air M1.
- **Film:** "Blackridge, Shaded" (4K, about 9.5 minutes). The source is in
  `youtube/claude-liam-blackridge-gamedev/`: script, beat sheet, 4K engine captures,
  evidence ledger and build log. File: `Blackridge-Shaded-4K.mp4`, SHA-256 `89066f8d42e86392f157c76ed832ff1b5b9994b20f1c6f5b08fee695d7b6c1c2`;
  watch it on OneDrive: https://northeastern-my.sharepoint.com/:v:/g/personal/valam_n_northeastern_edu/IQCCHHcatHuxT7BIfeUyLjEyAcdyHfosv8mtnbjcAG55b2Q?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0&e=Fk9uVc

The [complete story](docs/GAME_STORY.md) and
[game design document](docs/GAME_DESIGN.md) are verified Markdown conversions of
the author's Word documents. Read both before making content or gameplay
decisions, and resolve any contradictions with the author. Documentation in this
repository is Markdown only; the original Word files remain outside the repository
in `~/Downloads/`. Conversion provenance and checksums are recorded in
[the development guide](docs/DEVELOPMENT.md).

Read the [author clarifications and open questions](docs/DESIGN_DECISIONS.md)
alongside both primary documents. Ethan and Maya initially maintain strained
contact; three playable missions do not limit the number of cinematic sequences.
The watcher scene and the title reveal after the final cut to black are essential.
These clarifications are recorded separately so the source documents remain intact.

## Repository layout

```text
Blackridge_No_Way_Back/
├── README.md               the game: story, controls, how to run and test it
├── AGENTS.md, CLAUDE.md    instructions for the coding agents
├── CHANGE-BRIEF.md, FRICTIONAL.md, HANDOFF.md, PERFORMANCE.md,
│   SOURCES.md, SUBMISSION.md, TEST-REPORT.md     the course's documents
├── ASSETS.md               every asset: made for the game or downloaded, and from where
├── docs/                   story, design, decisions, architecture, development guide,
│                           roadmap, development log, plans and specs
├── game/                   the Godot project (res://)
│   ├── app/                the entry scene: world, van, driver, HUD and audio lifetimes
│   ├── features/           audio, characters, cinematics, environments, missions,
│   │                       systems, ui, vehicles, weapons
│   ├── shared/             the guards' behaviour tree (ai/), components, saving
│   ├── shaders/            the hand-written shaders (Assignment 5)
│   ├── effects/            the particle effects (Assignment 6)
│   ├── animations/         the clip libraries (Assignment 7)
│   ├── assets/, materials/ the windshield's fog textures and materials
│   ├── previews/           the effects' preview scenes
│   ├── experiments/        Assignment 5's shader trials
│   └── tests/              the headless test suites (scripts/run-test.sh)
├── scripts/                run-test.sh and capture-strips.sh
├── tools/                  asset builders and converters, naming tools, checks, captures
├── source_assets/          editable sources and the originals of downloaded assets
├── teach/                  Assignment 9's tutorial projects (starter and solution)
├── youtube/                the film workflow
├── logs/, captures/, evidence/   test logs and frame captures the documents cite
└── builds/                 exports (ignored by Git)
```

Each feature keeps its scenes, scripts, resources and exclusive assets together
(`docs/ARCHITECTURE.md`). Every file under `game/` is named for what it holds, in lowercase
`snake_case`; `tools/tests/check_names.py` checks the names (`docs/DEVELOPMENT.md`, Naming).
Earlier assignments' write-ups and evidence that the documents no longer cite live in their git
tags (`a5` to `a9`).

## Documentation map

- [GAME_STORY.md](docs/GAME_STORY.md): primary narrative source, including the
  emotional arc, narrative rules, and ending.
- [GAME_DESIGN.md](docs/GAME_DESIGN.md): primary gameplay, scope, art, and production
  source. Optional features remain optional.
- [DESIGN_DECISIONS.md](docs/DESIGN_DECISIONS.md): author-approved clarifications,
  open narrative questions, and deferred implementation decisions.
- [ARCHITECTURE.md](docs/ARCHITECTURE.md): feature ownership, scene composition,
  dependencies, and runtime/source/tool boundaries.
- [DEVELOPMENT.md](docs/DEVELOPMENT.md): conventions, asset workflow, source
  conversion provenance, and validation.
- [AUDIO.md](docs/AUDIO.md): provisional sound inventory and author-led final replacement.
- [VISUALS.md](docs/VISUALS.md): first art pass, code explanation, sources, and review limits.
- [VALIDATION.md](docs/VALIDATION.md): measured checks, resolved findings, and remaining review.
- [PLAYTEST.md](docs/PLAYTEST.md): phase gates, launch steps, controls, and author review checklist.
- [DEVELOPMENT_LOG.md](docs/DEVELOPMENT_LOG.md): dated requests, approvals, decisions, and work history.
- [ROADMAP.md](docs/ROADMAP.md): the plan to finish the final project.
- [TUNING.md](docs/TUNING.md): Assignment 6's effect tuning record.
- [AGENTS.md](AGENTS.md): permanent instructions for Codex across the repository.

## Development setup

1. Use the standard **Godot 4.7.2 stable** editor, matching the installation
   detected during setup. GDScript does not require the .NET edition. Record and
   validate future engine upgrades in this README.
2. Open Godot's Project Manager, choose **Import**, and select
   `game/project.godot`. Do not create another project at the repository root.
3. Read [AGENTS.md](AGENTS.md) and [the development guide](docs/DEVELOPMENT.md).
   Review both primary documents and the author clarifications before implementing
   features. Use the architecture guide to choose the owning directory.
4. Blender is only needed when authoring models. Keep `.blend` files under
   `source_assets/blender/` and export game-ready `.glb` files into the feature
   that owns them. No Blender installation or third-party plugin is needed to
   open the project. The new GLB art is generated by a standalone Python authoring
   tool; Blender startup is currently blocked in the tool session, as described
   in `docs/VISUALS.md`.
5. Install export templates matching the editor version when exports are needed;
   write exports to `builds/`. Complete interactive validation before treating an
   export as ready.

The project started on **Compatibility**, a provisional choice to keep the starting
configuration simple. On 2026-10-30 it moved to **Forward+** (decision C12 in
[DESIGN_DECISIONS.md](docs/DESIGN_DECISIONS.md)). Side-by-side captures showed that
working headlights with a sharp low-beam cutoff and wet-road reflections need it, and
Assignment 10 asks for the renderer to be settled early. The export target is macOS
(C13). Assignment 5's results were measured under Compatibility, and tag `a5` keeps that
state. Godot documents the
[renderer tradeoffs](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html).

**macOS export (2026-11-01, Run 21).**
- **The preset:** `game/export_presets.cfg` holds one preset, "macOS":
  - universal, so the app runs on Intel and natively on Apple Silicon;
  - version 0.1.0, ad-hoc signed, not notarized, with no credentials;
  - it leaves out the tests, `experiments/` and the visual benchmark scene.
- **The template:** Godot's official 4.7.2 macOS template, checked against the published
  SHA-512, is installed in `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`.
- **The command,** from the repository root:

  ```sh
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path game \
    --export-release "macOS" ../builds/macos/Blackridge.zip
  ```

  It writes `builds/macos/Blackridge.zip`, which Git ignores. The ZIP holds
  `Blackridge- No Way Back.app`; macOS turns the title's colon into a dash in the file name.
- **Gatekeeper:** an ad-hoc signed app copied to another Mac is blocked by Gatekeeper until
  the game is signed with a Developer ID and notarized.

From the repository root, the installed macOS application can open the editor:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --editor --path game
```

For an import and editor-startup check without a window:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --editor --path game --import
```

The headless import does not validate graphics or gameplay. It creates an ignored
`game/.godot/` cache. Use the equivalent executable path if Godot is installed
elsewhere. Launch the current main scene with F5 or the editor's Run Project
button. The opening menu lists controls and audio settings.
[VALIDATION.md](docs/VALIDATION.md) distinguishes tested behavior from open checks.

## Conventions

Group scenes, scripts, resources, and exclusive assets by feature. Add deeper
folders only as content grows; do not create global `scripts/` and `scenes/`
collections. Use lowercase `snake_case` for runtime paths and `PascalCase` for
node and class names. The standard uppercase Markdown filenames and preserved
original document names are exceptions.

Use typed GDScript, small composed scenes, and explicit dependencies. Keep
`project.godot`, `.tscn`, `.tres`, source assets, `.import` sidecars, and `.uid`
sidecars in version control. Generated caches and builds stay out. Repository
formatting is defined in `.editorconfig` and `.gitattributes`; no plugins, Git LFS
filters, or automated test framework are required by this scaffold.

The project is a Git repository on branch `main` (initialized 2026-10-28). Commit
messages say whether the author or an agent wrote each change.
