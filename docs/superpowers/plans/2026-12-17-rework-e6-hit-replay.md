# Rework Plan E, Part 6: Mission 1's hit replayed by the shelter camera — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** soon after the impact, which is seen from the van as built, the bus shelter's camera replays the hit as security footage, hinting to the player that someone recorded it. Then Ethan's shock, then "DRIVE."

**Architecture:**
- **Recording:** `game/features/missions/night_freight/hit_replay.gd` records each physics frame through the encounter: the van's transform and clock, and the man's bones in the world.
- **Playback:** it plays the tape back while the director holds its camera at the shelter camera's lens. Each mover moves itself on the replay's request:
  - the van through `freight_van.gd` (`show_replay` / `end_replay`, its physics paused);
  - the man through `pedestrian.gd` (a pose layer after his ragdoll, his ragdoll bodies frozen meanwhile).
- **The look:** the director gains two shot keys:
  - `tick`, called with the shot's time each frame;
  - `cctv`, the film look's security-footage preset (grey, grain, no bars, a label, REC and the time).
- **Sequencing:** the app plays the replay before the shock (`_shock()`). Mission 1 holds the van until both have played.

**Tech Stack:** Godot 4.7.2, GDScript. Probed on 4.7.2:
- `SkeletonModifier3D._process_modification_with_delta` runs each frame after the `PhysicalBoneSimulator3D` when it is the skeleton's last child, reads the ragdoll's pose, and its `set_bone_global_pose` shows (read it in `skeleton_updated`);
- `PhysicsServer3D.body_set_mode` exists.

**Spec:** `docs/superpowers/specs/2026-12-17-hit-replay-design.md` (the author's "go with A, the replay"), under `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §6.1, §7.3, C67, C72.

## Global Constraints

- **Protected, as built:** the shock clip (`game/animations/ethan_shock.tres`), the A5 shaders, the A6 effects and the A7 clips. No new lights, no new controls, nothing in `game/shaders/`.
- **One writer each:** the van moves only through `freight_van.gd`, the man's skeleton only through `pedestrian.gd`, and the camera only through the director.
- **Plays once**, at the hit. Continuing from the hit's checkpoint doesn't replay it (C38).
- **Re-pins in their own commits** with the design's reason: `test_shock_pins` PIN4 and `test_shock_state` ("DRIVE." after the replay and the shock).
- **Logs** go to `logs/a10/replay/`.

## Review Focus

1. **Skipping mid-replay, or quitting to the title mid-replay:** the van and the man come back exactly, and the van drives. → R7, plus `test_quit_mid_cutscene`.
2. **The live ragdoll still settling when the replay starts:** nothing shoves it, and it settles after. → R3, R4.
3. **The replay seen at all:** the lens sees the crossing, not the shelter's own roof. → R5, R8.
4. **Continue from the hit's checkpoint, or R recover after the hit:** no replay, no stale tape. → R10.

---

### Task 1: The tape

**Files:**
- create `game/features/missions/night_freight/hit_replay.gd`;
- modify `pedestrian.gd`, `freight_van.gd` and `night_freight/first_drive.gd` (arm at `_spawn_pedestrian`, mark at `_on_struck`, stop before `came_to_rest` is emitted, clear on restart, reload and recover);
- test `game/tests/test_hit_replay.gd`, with the hit driven as `test_hit_cut` drives it.

**Interfaces:**
- **pedestrian.gd:**
  - `pose_now() -> Array[Transform3D]` (65 bones in the world, after the ragdoll);
  - `show_pose(world: Array[Transform3D])` (shown until `end_pose()`, the ragdoll frozen meanwhile);
  - `end_pose()`.
- **freight_van.gd:** `show_replay(pose: Transform3D)` (physics paused; the live pose kept), `end_replay()` (the live pose back), and `var replaying`. `recover()` ends a replay.
- **hit_replay.gd:**
  - recording: `record(van, man)`, `mark_impact()`, `stop_recording()`, `has_tape() -> bool`, `span() -> float`;
  - playback: `show_at(t: float)` (15 fps) and `stop()` (idempotent; restores both);
  - the overlay: `stamp_at(t: float) -> String`.

- [ ] **Step 1: Write the failing test.**
  - **R1:** the hit leaves a tape. Its frames run from the man's appearing, with the impact marked, and end at the van's stop, the van and 65 bones each frame.
  - **R2:** shown at the impact's frame, the van stands where it stood (≤ 1 cm) and the man's hips show where they were (≤ 3 cm, read in `skeleton_updated`). At the span's start the van is ≥ 15 m up the road from the impact.
  - **R3:** while shown, the live ragdoll's bodies don't move and the van's physics is paused.
  - **R4:** after `stop()`, the van is exactly where it stopped (≤ 1 mm), the man's bodies where they were (≤ 1 cm), and the van drives (W).
- [ ] **Step 2: See it fail.** `LOG_DIR=logs/a10/replay/red scripts/run-test.sh test_hit_replay.gd 60 400`
- [ ] **Step 3: Build it.**
- [ ] **Step 4: See it pass, plus `test_hit_cut`, `test_hit_speeds`, `test_crossing`, `test_cleanup`, `test_save_rules`.**
- [ ] **Step 5: Commit.**

### Task 2: The shot and its place in the hold

**Files:**
- `cutscene_director.gd` (`tick` and `cctv` keys);
- `film_look.gd` (`show_cctv(label)`, `set_stamp(text)`, `hide_cctv()`);
- `bus_stop.gd` (the camera's head turned to the crossing; `camera_view() -> Transform3D`);
- `crossing_cleanup.gd` (the close-up at the head's front);
- the app's `_shock()` (the replay first) and `route.cutscene_playing`;
- `night_freight/first_drive.gd` (`replay_shot() -> Dictionary`; the hold released only after the cutscenes);
- `van_presentation.gd` ("BR 048" on the rear doors).

- [ ] **Step 1: Write the failing test** (in `test_hit_replay.gd`).
  - **R5:** at the van's stop the replay plays from the shelter camera's lens, the crossing in its view (in its frustum, with a clear line), in the CCTV look: no bars, the label, REC, and "THU  23:5x:xx" equal to the van's clock at the shown frame.
  - **R6:** then the shock (Ethan on `shock/Shock`), then "DRIVE." only after it ends, the van held until then.
  - **R7:** E during the replay restores the van and the man at once; the shock still plays, then "DRIVE.".
  - **R8:** the shelter camera's head faces the crossing, its axis within 15° of the line to the crossing's centre.
  - **R9:** the rear doors carry "BR 048", facing back, lit by the scene, at least 0.12 m high.
  - **R10:** Continue from the hit's checkpoint plays neither the replay nor the shock.
- [ ] **Step 2: See it fail.** `LOG_DIR=logs/a10/replay/red2 scripts/run-test.sh test_hit_replay.gd 60 400`
- [ ] **Step 3: Build it.**
- [ ] **Step 4: See it pass**, plus `test_shock_state`, `test_shock_pins` and `test_cleanup`. Re-pin the shock tests in their own commits.
- [ ] **Step 5: Commit.**

### Task 3: The record and every suite

- [ ] **The record:**
  - `docs/DESIGN_DECISIONS.md` C79 (the author's words; the replay; C67's timing);
  - the spec: §6.1 (step 6's cutscenes) and §7.3 (a row for the replay).
- [ ] **The runs:** every suite into `logs/a10/replay/suites`, the playthrough into `logs/a10/replay/playthrough`.

### Task 4: The shelter past the crossing (added 2026-12-17)

The author, on seeing the first footage (the camera stood behind the van, whose body hid the impact, and its last 2 s went nearly black): "Move the shelter past the crossing".

**Files:**
- `bus_stop.gd`: the shelter 10 m past the crossing (`SHELTER_AHEAD`), its first place kept as a clearing (`FIRST_BACK`) and the new one cleared after the forest's draw (`cleared_after`); the camera on the roof's corner nearer the crossing; the close-up at the head's facing;
- `industrial_loop.gd`: `cleared_after` passed to the forest and its floor;
- `ghat_dressing.gd`: the BUS STOP flag two samples beyond the shelter (`FLAG_BEYOND`);
- `hit_replay.gd`: `reaches(point: Vector3) -> float`, where the van's nose reaches a point after the impact;
- `night_freight/first_drive.gd`: the footage plays the tape until the van reaches the camera (or its stop), then holds that frame and its time.

- [ ] **Step 1: Write the failing tests** (in `test_hit_replay.gd`, the tests' changes in their own commit with the reason):
  - **R5:** its third place is the van's front plate as it comes, facing the camera within 60°, where it had been the van's stop;
  - **R12:** braking after the impact checked only until the van reaches the camera, where the footage now ends (the final review: it had been dropped on the wrong premise that the van reaches the camera before Ethan brakes);
  - **R13:** on the camera's last frame before the impact, a clear line from the lens to his hips, the van's body counted (at the impact itself his hips are inside the van's box collider);
  - **R14:** the footage's last moment shows the van with its nose at or past the camera's plane by less than one camera frame's travel, its wheels still, the time the held frame's, the van stopped further on;
  - **R15:** `reaches()` lands on the camera's own frames (15 a second from the impact);
  - `test_cleanup_glass` G1: the cleanup's through-glass shot sees the man on the road through the shelter's glass, and him and both men clear of its other parts, wherever a hit leaves him (4-36 m past the crossing, across the road);
  - `test_crossing` (the shelter past the crossing), and `test_poster_end`, `test_getaway`, `test_last_run` and the playthrough parking at its new place.
- [ ] **Step 2: See them fail** with the shelter in its first place (`logs/a10/replay/move/red_place`, `red`, `red_end`).
- [ ] **Step 3: Build it.**
- [ ] **Step 4: See them pass** (`logs/a10/replay/move/green`, `green_end`), and the neighbours (`near`, `near2`).
- [ ] **Step 5: Commit, then every suite and the playthrough** (`logs/a10/replay/move/suites`, `playthrough`).
- [ ] **Step 6: The final review's fix pass** (`logs/a10/replay/fix2`): R13, R14 and R15 made to hold at any hit speed (`reaches()` on the camera's frames; R13 a camera frame before the impact); R12's braking restored; the held frame's wheels still; the cleanup's through-glass eye chosen where the shelter's posts and timetable don't hide the men (`crossing_cleanup.gd` `_glass_eye()`, `bus_stop.gd` `through_glass()` and `clear_of_shelter()`).
