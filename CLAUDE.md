@AGENTS.md
@CHANGE-BRIEF.md

## Project context

- **Engine:** Godot 4.7.2 stable (`README.md:32`). **Renderer:** Forward+ on Metal, with MetalFX
  temporal upscaling at 0.75 on macOS (`game/project.godot:172-173`). `rendering_method.mobile`
  is `gl_compatibility` (`:170`), and `config/features` lists "GL Compatibility" (`:14`); `teach/`
  runs on GL Compatibility. No autoloads.
- **Entry:** `res://app/first_drive.tscn` (`game/project.godot:13`) holds the world
  (`IndustrialLoop`) and the van (`FreightVan`). `game/app/first_drive.gd` coordinates the
  missions, the camera and the HUD. The title screen and the pause menu pause the tree.
- **The story:** four missions and an ending (spec 2026-12-15, decisions C71-C84 in
  `docs/DESIGN_DECISIONS.md`):
  - Mission 1, Night Freight: `game/features/missions/night_freight/`.
  - Mission 2, The Wrong Cargo: `the_wrong_cargo/`, with the escape in `escape.gd`.
  - Mission 3, Dead Freight: in `last_run/` (the ambush at berth 2, `ambush.gd`).
  - Mission 4, Last Run: also in `last_run/` (`convoy.gd`, `roadblock.gd`,
    `hangar_encounter.gd`, then `epilogue.gd`).
- **The guards** (Assignment 9's technique: its brief is `git show a9:CHANGE-BRIEF.md`, and its
  rules R1-R17 still hold wherever guards stand, R8 as revised in `CHANGE-BRIEF.md`):
  - A behaviour tree written from scratch (`game/shared/ai/behaviour_tree/`), fed by a suspicion
    meter (`game/shared/ai/suspicion_meter.gd`).
  - It decides for Mission 2's unarmed patrol guards (`characters/patrol_guard/patrol_guard.gd`,
    placed by `escape.gd`'s `GUARDS`, `:32`).
  - It also decides for the armed men (`characters/syndicate_man/armed_guard.gd`, `state`
    `:84`). `hangar_encounter.gd` runs them (`build` `:43`, `on_them()` `:176`, `_fired_at`
    `:196`), and `ambush.gd` reuses it.
  - F3 (`ai_debug`) shows the debug view (`game/features/ui/ai_debug/`).
  - Tests: `test_ai_*.gd`, `test_escape.gd`, `test_escape_route.gd`, `test_hangar.gd`,
    `test_wharf_fight.gd`, `test_ambush_swing.gd`, `test_guard_search_clearance.gd`.
- **Saving:** `game/shared/save/save_file.gd`, a versioned progress file under `user://`. Its rules
  are tested by `test_save_rules.gd`.
- **Teaching projects:** `teach/solution/` and `teach/starter/`, two standalone greybox Godot
  projects. Each has the exercise checks `check_tree.gd`, `check_meter.gd`, `check_walk.gd` and
  `check_priority.gd` in its `tests/`.
- **Earlier layers stay as built:** Assignment 5's shaders (`game/shaders/`), Assignment 6's
  effects (`game/effects/`, `git show a6:CHANGE-BRIEF.md`), Assignment 7's clips
  (`game/animations/`, `git show a7:CHANGE-BRIEF.md`), Phase 2's missions (`docs/PHASE_BRIEF.md`).

## Codebase map

| Path | What it holds |
| --- | --- |
| `game/app/` | The entry scene and its coordinator; `visual_benchmark.tscn`, which the export leaves out |
| `game/features/` | One folder per feature (`audio`, `characters`, `cinematics`, `environments`, `missions`, `ui`, `vehicles`, `weapons`), each holding its scenes, scripts and art together |
| `game/shared/` | `ai/` (the tree and the meter), `components/` (`mesh_builder.gd`'s `Build.box`/`cylinder`), `save/` |
| `game/animations/` | Clip libraries (`*.tres`), written by scripts in `tools/art/` |
| `game/shaders/` | The author's hand-written shaders: hands off |
| `game/effects/` | Assignment 6's particle effects, their settings in scenes |
| `game/tests/` | The headless suites. `scripts/tests.txt` lists those in the full run; `playthrough.gd` runs on its own |
| `game/experiments/`, `game/previews/` | Assignment 5 trials and previews, which the export leaves out |
| `tools/art/` | Made assets: Blender `build_*.py`, clip writers `make_*`, `render_prop_still.py` |
| `tools/assets/` | Download and import helpers (Poly Haven, `configure_imports.py`) |
| `tools/tests/` | The Python checks: art, names, sound loops, `check_assets.py` |
| `tools/captures/` | Movie Maker capture scripts (windowed; the author's OK first) |
| `scripts/` | `run-test.sh`, `run-all-tests.sh`, `tests.txt` |
| `docs/` | `GAME_STORY.md`, `GAME_DESIGN.md`, `DESIGN_DECISIONS.md`, `ARCHITECTURE.md`, `DEVELOPMENT.md`, `PHASE_BRIEF.md`, `superpowers/specs/` and `plans/` |
| Root records | `README.md`; `ASSETS.md` (every asset's origin); `SOURCES.md`; `TEST-REPORT.md`; `PERFORMANCE.md`; `GDD.md`; `SUBMISSION.md` (the graded form); `HANDOFF.md` (between sessions); `FRICTIONAL.md` (the author's) |
| `logs/`, `evidence/`, `captures/` | Evidence: never overwritten; new logs go under `logs/a10/<topic>/` |
| `builds/`, `source_assets/` | Exports (ignored by Git) and raw downloads (partly outside Git) |

**How the parts talk:**
- The app asks the missions for their objectives and gives them the van and Ethan.
- The missions decide the game's state.
- The guards decide only their own actions.
- Environments compose the world, and props are built by their environment's script.

## Commands

From the repository root:

```sh
# import, after adding or changing a model or texture (commit the .import/.uid files it writes)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --import
# one suite from game/tests/ or tools/tests/, at 60 fixed frames, logged to $LOG_DIR
LOG_DIR=logs/a10/<topic> scripts/run-test.sh <test>.gd 60 [timeout-seconds]
# every documented check: 180 suites, the tools checks, the teaching checks (about 12 min)
LOG_DIR=logs/a10/<topic>/suite scripts/run-all-tests.sh --workers 3
# the whole game by bot, not in tests.txt (see Gotchas for where it writes)
LOG_DIR=logs/a10/<topic>/playthrough scripts/run-test.sh playthrough.gd 60 2400
# the tools checks alone
for c in check_first_drive_art check_names check_sound_loops check_assets; do
  python3 -I tools/tests/$c.py | tail -1; done
# the guards' cost (PERFORMANCE.md): three fresh processes
LOG_DIR=logs/a10/<topic>/cost scripts/run-test.sh cost_ai.gd 60 600
# an exercise check: PASS on the solution; on the starter, FAIL on an assertion, not a script error
LOG_DIR=logs/a10/<topic>/exercises GODOT_PROJECT=teach/solution scripts/run-test.sh <check>.gd 60
LOG_DIR=logs/a10/<topic>/exercises GODOT_PROJECT=teach/starter scripts/run-test.sh <check>.gd 60
# a made model, a clip, a still for the author (Blender without a window)
/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \
  --python tools/art/build_harbour_props.py [-- windsock channel_buoy traffic_cone]
python3 -I tools/art/make_harbour_clips.py
/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \
  --python tools/art/render_prop_still.py -- <model.glb> logs/a10/<topic>/<still>.png
# export, with the real HOME (the 4.7.2 templates live under it); record shasum -a 256
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --export-pack "macOS" ../builds/pack/blackridge_pack.zip
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --export-release "macOS" ../builds/macos/Blackridge.zip
```

`scripts/run-test.sh <test.gd> <fps|realtime> [timeout]`:
- runs Godot headless on `GODOT_PROJECT` (default `game`), with a 120 s timeout by default and
  `HOME=.scratch-home`;
- logs to `$LOG_DIR` (default `logs/`) as `<test>_<fps>fps.log`, or
  `<project>_<test>_<fps>fps.log` for another project;
- fails on `SCRIPT ERROR`, `SHADER ERROR`, `Failed loading resource`, a missing file, or any
  change to the real save folder.

## Headless facts

- A headless run draws nothing; whether anything looks right is a human check. Use Blender stills
  or, with the author's OK, a windowed Movie Maker run.
- Exit 0 is not proof of a clean run. Logs end with "resources still in use" and "RID allocations
  leaked" errors at exit, which the runner ignores; read the RESULT line.
- `--fixed-fps` fixes the frame step, not the physics rate: at `--fixed-fps 30` physics still
  ticks 60 times a second (probed 2026-12-11). To test that something uses `delta`, change
  `Engine.physics_ticks_per_second` inside the test.
- Godot follows `HOME` for `user://`. The real save folder is
  `~/Library/Application Support/Godot/app_userdata/Blackridge- No Way Back/`.
- The dummy renderer keeps no mesh vertices. Read a model's geometry through `GLTFDocument`
  (`ImporterMesh`) or in Blender; `get_aabb()` still works.

## Gotchas

- **Import before loading:** a test that loads a new or changed model before the headless import
  fails on `Failed loading resource`.
- **Stage before counting:** `check_assets.py` counts `git ls-files`, so `git add` a new asset
  before running it.
- **The playthrough's fixed path:** `playthrough.gd` writes `logs/a10/playthrough/playthrough.md`
  whatever `LOG_DIR` says. Copy it under your folder and restore the committed one with
  `git checkout -- logs/a10/playthrough/playthrough.md`.
- **The light budget:** `test_place_machines` K4 pins the world's lights (197) and shadow
  casters (55). A small lamp glows by emission, with no light node.
- **Missing properties in tests:** read a property that may not exist yet through `Variant` and
  test its type (`found is Array`). Assigning Nil to a typed variable is a SCRIPT ERROR, not a FAIL.
- **Discrete keys:** seeking an `AnimationPlayer` backward across a discrete key applies the key it
  crossed, so sample discrete tracks forward, after a `seek(0.0, true)`.
- **The open editor:** an open Godot editor answered "Ignore" on reload can undo edits to
  `project.godot` and `.import` files. Check `git diff` before an export.
- **Import settings:** run `tools/assets/configure_imports.py` on new files only; on a shared
  folder it rewrites existing textures' settings.
- **Blender:**
  - Set a material's colour on the Principled BSDF found by type, in linear values (convert sRGB).
  - With `export_yup=True`, Blender's z is Godot's y and Blender's -y is Godot's +z.
- **Search:** in zsh, `--include=*.gd` fails as a glob; use `git grep -- '<pathspec>'`.

## Best practices

**Always follow best practices** (the author, 2026-12-20). Every change uses the established
practice for its kind of work, and says which one it follows:
- Godot's documentation and the official GDScript style guide for code and scenes;
- a cited standard for anything from the real world;
- the industry's safe patterns for saves, exports and tests;
- the Brutalist skill's own rules for films.

The rules below hold on top of AGENTS.md:

- **Tests first:** write the failing check, run it and watch it fail on an assertion, then write
  the code.
- **Prove it before saying it:** before calling work done, run the full suite until it ends with
  "ALL CHECKS: 0 not as they should be", and quote the real RESULT lines. Run `playthrough.gd`
  when a change touches a mission's places.
- **Real-world references:**
  - Size things and make them behave from a cited standard or real photos (FAA, USCG, MUTCD,
    makers' sheets).
  - Put the source in the building script's docstring.
  - Mark what the sources don't give as Claude Code's choice.
- **Every asset accounted for:** a new file in `game/` gets a row in `ASSETS.md` and a credit in
  its folder's `ATTRIBUTION.md`. `check_assets.py` and `check_names.py` must pass.
- **Made assets are reproducible:** models come from scripts in `tools/art/`, never hand-edited
  GLBs, and clips from `make_*` scripts. Rerun them from the repository root.
- **Out of the way:** a new prop stays clear of the van's route, the guards' and the men's walks
  and every mission's marked spots (read them from the mission scripts in its test). It is solid
  where something real would be.
- **Small, explained commits:**
  - One concern each, saying what and why, ending "(agent)" with no co-author trailer.
  - A changed test states its reason.
  - Push `develop` only when the author asks.
- **A fresh review before merge:** a reviewer who didn't write the change reads the whole branch.
  Its Critical and Important findings are fixed test-first; the rest go in `HANDOFF.md`.
- **Keep secrets and bulk out of Git:**
  - No keys: `~/.elevenlabs_key` stays outside.
  - No MP3, MP4, exports or files over 25 MB.

## Current change

The rework is built: the story, camera and cinematics rework approved 2026-12-15 (C71-C77), its
plans A-H (`docs/superpowers/plans/`), then C78-C84. C84, 2026-12-18, added props made for the
game: `docs/superpowers/specs/2026-12-18-made-props-design.md`. Read the rework's design,
`docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, before changing a mission.

`CHANGE-BRIEF.md` is Assignment 10's brief (approved 2026-12-18); earlier briefs stay at their tags.
What remains is the final project's submission (Assignment 10, due 2026-12-20, 23:59 EST): the
author's checks, writing and films, then the pull request to `main` and the tag `a10`
(`HANDOFF.md`). Logs go under `logs/a10/`.

## Working rule

- The author approves every step before it happens: "at each step take my approval and then
  only do it" (2026-10-30, `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`).
- The one exception was the approved rework plan (the author, 2026-12-15, C77):
  - its steps ran back to back, nights included, without an OK between them;
  - each step was committed on `develop` once its tests passed;
  - windowed runs were allowed while the author was away;
  - one GPU check followed the camera.

  Anything outside the plan still needs the author's OK.
- All work happens on `develop`. `main` stays as the last graded submission and changes only
  through a pull request the author approves.
- Each run ends by writing `HANDOFF.md`: the files changed, the exact test commands with their
  real results, what the next run may rely on, and what is unverified.
- The film's script is approved by the author before anything is captured or rendered.

## Ownership

- The learning objectives (`git show a9:CHANGE-BRIEF.md` §3), the exercise designs (§6) and the
  prose of `teach/TUTORIAL.md` are the author's own words. Agents never write, edit, reformat or
  "fix" them. They may review them and suggest changes in chat; an adopted suggestion is recorded
  in `SOURCES.md`.
- `FRICTIONAL.md`'s reflections and `SUBMISSION.md`'s statements are the author's words too.
- Every file in `game/shaders/` is hand-written by the human. Agents never create, edit,
  reformat, rename or delete files there, even to fix an error; report shader problems instead.
- Effect settings live in scene files in `game/effects/`, not in code.
- Clips live as resources in `game/animations/` or in the scene that owns them (an imported
  model's clips in its `.glb`, set through its `.import` file), never built in code at runtime.

## One authority

- Exactly one node writes to each animated node. Never add a second writer to one that has one.
- Ethan's `AnimationPlayer`: only `driver.gd` calls `play()` on it (`play_clip` `:639`, `_play`
  `:1175`), with the helpers it builds. The app and the missions ask `driver.gd`.
- Each guard's `AnimationPlayer`: only the guard's own script, through its tree's actions.
- A prop's clip (the windsock's `SockAnimation`, the buoy's `BuoyAnimation`): only its own
  player. The builder sets the holder's transform once.
- The guards decide only what they do. The missions decide the game's state:
  - only `escape.gd` emits `caught` (`:143`);
  - only `hangar_encounter.gd` changes Ethan's health and retries.

  The tree, the meter and the debug view read game state and never write it.

## Godot 4 names

- Use Godot 4.7.2's class and property names (`deg_to_rad`, `PackedVector2Array`, `await`,
  `RandomNumberGenerator`, `Engine.physics_ticks_per_second`). Never Godot 3 names such as
  `deg2rad`, `PoolVector2Array`, `yield`, a boolean `loop` or `playback_speed`.
- No global `randi()`/`randf()` in a decision: each guard has its own seeded
  `RandomNumberGenerator`.
- If unsure whether a class or property exists in 4.7.2, say so instead of guessing.

## Boundaries

- The rework changed the missions, their rules, the guards' places, the save rules and the tests
  the design names (C71-C77).
  - A test that changes for a reason gets its own commit stating that reason.
  - A test that changes for any other reason is a failure to explain.
- Still protected:
  - the Assignment 5 shaders, the Assignment 6 effects and the Assignment 7 clips, as built;
  - `headlights_on` (`freight_van.gd:77`) and L's low, high, off cycle; the `LIGHTS` text and
    the switch click;
  - the fog materials, which change only with the author's OK;
  - in the main world, volumetric fog stays off and AgX at exposure 1.3
    (`industrial_loop.gd:234-235`) stays;
  - Mission 4 stays at night (C80: no dawn);
  - `project.godot` changes only as approved: `ai_debug` (F3), `switch_view` (B), `crouch` (C,
    C78). No autoloads or other new controls without the author's OK;
  - earlier evidence in `logs/*.log`, `logs/particles/`, `logs/animation/`, `evidence/captures/`,
    `captures/`, `logs/ai/` and committed `logs/a10/` files is never overwritten.
- `teach/` is untouched, and `teach/starter/` never contains an exercise's solution.

## Confirmed by the author (2026-12-20)

- The tailpipe's position (Assignment 6, B2) and every † value in Assignment 9's brief
  (`git show a9:CHANGE-BRIEF.md`): confirmed with the finished game ("i checked everything, so mark
  everything as complete").
