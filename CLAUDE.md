@AGENTS.md

## Project context

- Engine: Godot 4.7.2 stable (`README.md:74`). Renderer: Forward+ on desktop, Godot's default:
  `game/project.godot` sets only `rendering_method.mobile="gl_compatibility"` (`:155`), though
  `config/features` lists "GL Compatibility" (`:15`).
- Main scene: `res://app/first_drive.tscn` (`game/project.godot:14`), holding the world
  `IndustrialLoop` and the van `FreightVan`. The title screen and the pause menu pause the tree.
- Assignment 9's technique (`CHANGE-BRIEF.md` §1): a behaviour tree written from scratch, fed by a
  suspicion meter, deciding for the guards in two scenarios:
  - **Mission 2, the escape (stealth):** three unarmed patrol guards,
    `game/features/characters/patrol_guard/patrol_guard.gd`, placed by
    `game/features/missions/the_wrong_cargo/escape.gd` (`GUARDS`, `:32-41`). Today `escape.gd`
    counts how long each guard sees Ethan and decides "caught" (`:107-121`); the mission keeps
    that decision, reading the guard's meter.
  - **Mission 3, the hangar (combat):** three armed men,
    `game/features/characters/syndicate_man/armed_guard.gd`, a flat string state machine today
    (`state`, `:51`; `_physics_process`, `:190-226`), placed by
    `game/features/missions/last_run/hangar_encounter.gd` (`build`, `:35-73`), which reads their
    `state` (`on_them`, `:140`) and their shots (`_fired_at`).
  - Tests that cover the guards today: `game/tests/test_escape.gd` (E4, E5, E6, E14),
    `test_escape_route.gd`, `test_hangar.gd` (H4, H6), `test_ambush.gd`.
- The teaching projects: `teach/solution/` and `teach/starter/`, two standalone Godot projects
  (greybox only), each with its exercise checks in `tests/` (`check_tree.gd`, `check_meter.gd`,
  `check_walk.gd`, `check_priority.gd`; `CHANGE-BRIEF.md` §3, §6).
- Tests: `scripts/run-test.sh <test.gd> <fps|realtime> [timeout-seconds]` runs Godot headless on
  the project in `GODOT_PROJECT` (default `game`), timeout 120 s by default.
  - For `game`: the test comes from `game/tests/` or `tools/tests/`, logged as
    `<test>_<fps>fps.log`.
  - For any other project: `res://tests/<test>`, logged as `<project>_<test>_<fps>fps.log`.
  - Logs go to `$LOG_DIR` (default `logs/`).
  - It runs with `HOME=.scratch-home` and fails on `SHADER ERROR`, `SCRIPT ERROR`,
    `Failed loading resource`, a missing project or test file, or any change to the project's
    real save folder (`scripts/run-test.sh`).
- Commands, from the repository root. Assignment 9's logs go under `logs/ai/`:

  ```sh
  # the game (game/tests/, the guards' rule tests and pins, CHANGE-BRIEF.md §4.3)
  LOG_DIR=logs/ai/<step> scripts/run-test.sh <test>.gd 60
  # the cost script (game/tests/cost_ai.gd, CHANGE-BRIEF.md §4.4), three fresh processes
  LOG_DIR=logs/ai/cost scripts/run-test.sh cost_ai.gd 60 600
  # the exercise checks: every one must PASS on the solution (teach/solution/tests/<check>.gd)
  LOG_DIR=logs/ai/exercises GODOT_PROJECT=teach/solution scripts/run-test.sh <check>.gd 60
  # and FAIL on an assertion, never a script error, on the starter (teach/starter/tests/<check>.gd)
  LOG_DIR=logs/ai/exercises GODOT_PROJECT=teach/starter scripts/run-test.sh <check>.gd 60
  # every earlier suite, in three workers (logs/ai/baseline/run_suites.sh, tests.txt beside it)
  bash logs/ai/baseline/run_suites.sh <scratch>
  python3 tools/tests/check_first_drive_art.py
  ```

- Earlier layers stay as built: Assignment 5's shaders (`game/shaders/`), Assignment 6's effects
  (`game/effects/`, `git show a6:CHANGE-BRIEF.md`), Assignment 7's clips
  (`game/animations/`, `git show a7:CHANGE-BRIEF.md`), Phase 2's missions
  (`docs/PHASE_BRIEF.md`).

## Headless facts

- A headless run draws nothing; whether anything looks right is a human check.
- Exit 0 is not proof of a clean run: logs end with the engine's "resources still in use at
  exit" error, which the runner does not fail on.
- `--fixed-fps` fixes the frame step, not the physics rate: at `--fixed-fps 30` physics still
  ticks 60 times a second (probed 2026-12-11). To test that something uses `delta`, change
  `Engine.physics_ticks_per_second` inside the test.
- Godot follows `HOME` for `user://`. The real save folder is
  `~/Library/Application Support/Godot/app_userdata/Blackridge- No Way Back/`.
- Frame captures come from a windowed Movie Maker run, started only with the author's OK.

## Current change

The final project's story, camera and cinematics rework (approved 2026-12-15; decisions C71-C77
in `docs/DESIGN_DECISIONS.md`). Read the design,
`docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, and the plans in
`docs/superpowers/plans/` before working. Assignment 9's brief, `CHANGE-BRIEF.md`, is history
(tag `a9`); its rules R1-R17 still describe how the guards decide wherever guards stand.
Its logs go under `logs/a10/`.

## Working rule

- The author approves every step before it happens: "at each step take my approval and then
  only do it" (2026-10-30, `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`).
- Except, for building the approved rework plan only (the author, 2026-12-15, C77): its steps run
  back to back, nights included, without an OK between them; each step is committed on
  `develop` once its tests pass; windowed runs are allowed while the author is away; one GPU
  check follows the camera. Anything outside the plan still needs the author's OK.
- All work happens on `develop`. `main` stays as the last graded submission and changes only
  through a pull request the author approves.
- Each run ends by writing `HANDOFF.md`: the files changed, the exact test commands with their
  real results, what the next run may rely on, and what is unverified.
- The film's script is approved by the author before anything is captured or rendered.

## Ownership

- The learning objectives (`CHANGE-BRIEF.md` §3), the exercise designs (§6) and the prose of
  `teach/TUTORIAL.md` are the author's own words. Agents never write, edit, reformat or "fix"
  them; they may review them and suggest changes in chat, and an adopted suggestion is recorded
  in `SOURCES.md`.
- Every file in `game/shaders/` is hand-written by the human. Agents never create, edit,
  reformat, rename or delete files there, even to fix an error; report shader problems instead.
- Effect settings live in scene files in `game/effects/`, not in code.
- Clips live as resources in `game/animations/` or in the scene that owns them (an imported
  model's clips in its `.glb`, set through its `.import` file), never built in code at runtime.

## One authority

- Exactly one node writes to each animated node; never add a second writer to one that has one.
- Ethan's `AnimationPlayer`: `driver.gd` alone calls `play()` on it (`play_clip`, `_play`), with
  the helpers it builds; the app and the missions ask `driver.gd`.
- Each guard's `AnimationPlayer`: the guard's own script alone, through its tree's actions.
- The guards decide only what they do. The missions decide the game's state: `escape.gd` alone
  emits `caught`; `hangar_encounter.gd` alone changes Ethan's health and retries. The tree, the
  meter and the debug view read game state and never write it.

## Godot 4 names

- Use Godot 4.7.2's class and property names (`deg_to_rad`, `PackedVector2Array`, `await`,
  `RandomNumberGenerator`, `Engine.physics_ticks_per_second`). Never Godot 3 names such as
  `deg2rad`, `PoolVector2Array`, `yield`, a boolean `loop` or `playback_speed`.
- No global `randi()`/`randf()` in a decision: each guard has its own seeded
  `RandomNumberGenerator`.
- If unsure whether a class or property exists in 4.7.2, say so instead of guessing.

## Boundaries

- The rework changes the missions, their rules, the guards' places, the save rules and the tests
  the design names (C71-C77). A test that changes for a reason the design requires gets its own
  commit stating that reason; a test that changes for any other reason is a failure to explain.
- Still protected:
  - the Assignment 5 shaders, the Assignment 6 effects and the Assignment 7 clips, as built;
  - `headlights_on` and L's low, high, off cycle; the `LIGHTS` text and the switch click;
  - the fog materials, which change only with the author's OK;
  - volumetric fog stays off, and AgX at exposure 1.3 (`industrial_loop.gd:206-207`) stays; the
    dawn drive of Mission 4 waits for the author's OK;
  - `project.godot` changes only as approved: `ai_debug` (F3), and with the rework B
    (`switch_view`) and C held (`crouch`, C78); no autoloads or other new controls without the
    author's OK;
  - earlier evidence in `logs/*.log`, `logs/particles/`, `logs/animation/`, `evidence/captures/`,
    `captures/` and `logs/ai/` is never overwritten; the rework writes under `logs/a10/`.
- `teach/` is untouched, and `teach/starter/` never contains an exercise's solution.

## Unconfirmed

- The tailpipe's position (Assignment 6, B2): an assumed point until the author confirms it.
- Every † value in `CHANGE-BRIEF.md`, until the author confirms it.
