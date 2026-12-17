# Rework Plan E, Part 4: the places' key workers — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** spec §9.4's people at work, the key worker in each place the player walks or stops in. This is what the author keeps first when background life must shrink (§12: "fewer extras, but each place keeps its key workers and sounds"):
- **The gas station:** the clerk behind the counter, and a man fuelling his car at a pump.
- **The depot, bay 2:** a mechanic crouched at a parked van's wheel, and a driver checking his paperwork at the dock door.
- **The wharf:** the watchman seated in the lit gatehouse.
- **The airfield:** the charter pilot by the PC-12.

**Architecture:**
- **Models:** new Microsoft Rocketbox avatars (MIT; `source_assets/rocketbox/README.md` records each file fetched, as before), converted by `tools/art/convert_rocketbox.py` with new jobs into `game/features/characters/<role>/<role>.glb`. Clips come from the library's clips already on hand (`source_assets/rocketbox/Animations/`): idles, the seated idle, the crouch, the documents and talk gestures.
- **No face twice:** no new person shares a model with a named character (Ethan, Maya, Lily, Adrian, the father, the struck man) or with anyone else in the game.
- **Placement:** one small script, `game/features/characters/worker/worker.gd`. It places a model, loops its clip, and processes its animation only within `WORK_RANGE` of the camera, as the shed's forklift does. Each place's builder adds its workers.

**Tech Stack:** Godot 4.7.2, GDScript, Blender 4 headless (the converter), headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §9.4 (the table), §10 (cast: "Background people are Claude Code's call. The look of each new named role (the pilot, the minder, the police) is shown to the author at the end, as labelled comparison tiles."; "New people come from source_assets/rocketbox/ (not for guards, #321)"), §12.

## Global Constraints

- **The pilot's look** is the author's choice, at the end: labelled comparison tiles of two or three library pilots (`label-comparisons`). Until then the plan's pick stands in.
- **The watchman is not a guard:** a night watchman in hi-vis (a construction avatar), unarmed, seated (#321 keeps Rocketbox from guards).
- **Nothing protected changes,** and no new light. The work light at the mechanic is an emissive lamp.
- **Disk:** about 100 MB of sources per avatar (git-ignored); the converted GLBs keep the converter's 1024-pixel WebP textures.
- **Logs** go to `logs/a10/workers/`.

## Review Focus

1. **A worker in the way:** of the van's ways in and out, of Ethan's routes, or standing in a cutscene's subject (Maya's scenes at the depot, the window, the office). → T2 P5.
2. **A worker who ignores the story:** the wharf's watchman during the ambush, or the pilot during the decoy and the hangar fight. → T2 P6.
3. **The cost:** workers animating far from the camera. → T2 P7.
4. **The same face twice.** → T1 Q3.

---

### Task 1: The models

**Files:**
- `tools/art/convert_rocketbox.py` (new jobs: `clerk`, `customer`, `mechanic`, `loader`, `watchman`, `pilot`);
- `source_assets/rocketbox/README.md`;
- `game/features/characters/<role>/<role>.glb`;
- test `game/tests/test_worker_models.gd`.

- [ ] **Step 1: Write the failing test.**
  - **Q1:** each GLB loads and has its clips (Idle-loop; SitIdle-loop for the watchman; CrouchIn for the mechanic; Check for the loader).
  - **Q2:** each faces -Z and stands with its feet at the origin (its shoes' lowest point within 3 cm of y 0).
  - **Q3:** each model's skin texture differs from every other character's in the game.
- [ ] **Step 2: See it fail.**
- [ ] **Step 3: Fetch and convert.** Fetch the six avatars from the library's `master` branch, record them in the README, add the jobs, and run the converter.
- [ ] **Step 4: See it pass; commit.**

### Task 2: The workers in their places

**Files:** create `game/features/characters/worker/worker.gd`; modify `town_station.gd`, `industrial_loop.gd` (the depot), `waterfront.gd`, `airfield.gd`; test `game/tests/test_workers.gd`.

- [ ] **Step 1: Write the failing test.**
  - **P1:** the gas station: the clerk standing behind the store's counter, inside, looping Idle. A man fuelling stands at the north island's pump beside a parked sedan, looping Idle.
  - **P2:** the depot, bay 2: a parked van by door 03, the mechanic crouched at its front wheel under an emissive work lamp; at door 02, the loader looping Check.
  - **P3:** the wharf: the watchman seated in the gatehouse, looping SitIdle, seen through its lit window.
  - **P4:** the airfield: the pilot by the PC-12's door, looping Idle.
  - **P5:** none stands in the van's ways (a body sweep along each place's driveway), on Ethan's routes, or inside a cutscene's frame where its subject stands.
  - **P6:** in the story:
    - the watchman isn't among the ambush's men, isn't counted by the app's guards, and holds his seat through the fight;
    - the pilot is aboard (hidden from the apron) once the decoy's engine starts, and the hangar fight's men don't target him.
  - **P7:** each worker's animation stops beyond `WORK_RANGE` (60 m) from the camera, and runs within it.
- [ ] **Step 2: See it fail.**
- [ ] **Step 3: Build the worker script and place them.**
- [ ] **Step 4: See it pass, plus the places' and missions' tests** (`test_town`, `test_waterfront`, `test_wharf_fight`, `test_decoy`, `test_hangar`, `test_airfield`, `test_moments_*`, `test_ending`, the depot's scenes).
- [ ] **Step 5: Commit.**

### Task 3: Every suite, the playthrough, and the pilot's tiles

- [ ] Run every suite into `logs/a10/workers/suites` and the playthrough into `logs/a10/workers/playthrough`.
- [ ] Render labelled comparison tiles of the candidate pilots for the author's choice at the end (headless Blender renders; each tile named, with what it is and its cost).
