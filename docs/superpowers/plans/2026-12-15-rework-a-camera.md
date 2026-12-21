# Rework Plan A: the Camera — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The player plays in third person by default, on foot and in the van, and switches to first person anywhere with a tap of B.

**Architecture:**
- **Ownership.** The app (`game/app/first_drive.gd`) owns the view mode and applies it to the van and to Ethan. Each of them returns the camera for that mode from its existing `get_camera()`, so every hand-back that already calls `get_camera()` (cutscenes, the title, boarding) lands in the right view without changes.
- **The van:** a new chase camera.
- **Ethan:** a first-person camera at his eyes, with his head hidden by a skeleton modifier. While he drives he is shown seated, on a render layer the cockpit camera does not draw.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` (§9.1, §12 phase A, §13). This is the first of the rework's plans:
- A: camera.
- B: story spine.
- C: set pieces.
- D: cutscenes.
- E: life and polish.

Each later plan is written when its phase starts, from the code as it then stands.

## Global Constraints

- **Writers:** `driver.gd` alone calls `play()`, `seek()` or `pause()` on Ethan's `AnimationPlayer`. Missions and the app ask `driver.gd`.
- **Shaders:** no file in `game/shaders/` is created, edited or deleted.
- **Controls:** the only new input action in this plan is `switch_view` on B (physical keycode 66), approved in C75/C77. No other new controls, no autoloads.
- **Protected:** the headlights' L cycle, the fog materials, volumetric fog off, AgX at exposure 1.3.
- **The cockpit view stays bodiless (#355).** Ethan's seated body never renders in the cockpit camera.
- **Tests:**
  - each test extends `SceneTree` and starts the game the way `game/tests/test_free_exit.gd` does: a save file in a scratch path, `res://app/first_drive.tscn`, `DrivingTrial.checkpoint_path`, then `_begin`;
  - it presses keys with `InputEventAction` events;
  - it prints `<NAME> RESULT: x/y passed; z failed` and quits 1 on any failure.
- **Logs** go to `logs/a10/camera/`. Commits stay on `develop`, with no co-author line and "(agent)" in the message.
- **GDScript style:** tabs, typed, lines under 100 characters, no inline comments (`AGENTS.md`). `##` doc comments on new functions follow the files' style.

## Review Focus

1. **B during a cutscene, the title, the pause menu, boarding or the shock:** nothing switches; the cutscene still hands back to the chosen view. → Task A2 test V12.
2. **B in reverse while docking:** third person shows the van from behind. In first person the rear camera takes over as it does now. → Task A1 test V5, Task A2 test V11.
3. **Getting out in first person, then back in:** first person holds on foot, and in the van, and after; it never flips back to third. → Task A2 test V10, Task A3 test F6.
4. **A cutscene that shows Ethan while first person is on:** his head is visible, because the modifier hides it only when his eye camera is the one drawing. → Task A3 test F5.
5. **The shock after the hit (C67) while riding in third person:** after its shot Ethan stays seated and visible from outside; he is not hidden. → Task A4 test S5.

---

### Task 1 (A1): The chase camera behind the van

**Files:**
- Create: `game/features/vehicles/freight_van/chase_camera.gd`
- Modify: `game/features/vehicles/freight_van/van_presentation.gd`:
  - `_camera()`: make the chase camera;
  - `_follow_gear()`: rear camera only in first person;
  - the mirror and reverse-view updates near the end of `_process`: only in first person;
  - `_update_glare`: the dazzle applies to both cameras.
- Modify: `game/features/vehicles/freight_van/freight_van.gd:446` (`get_camera`), plus a new `view` property and `get_cockpit_camera()`.
- Test: `game/tests/test_view_camera.gd`

**Interfaces:**
- Produces, in `freight_van.gd`:
  - `var view: String = "third"` ("third" or "first");
  - `func get_camera() -> Camera3D`: the chase camera when `view == "third"`, else the cockpit `driving_camera`;
  - `func get_cockpit_camera() -> Camera3D`.
- Produces, in `van_presentation.gd`: `var chase_camera: Camera3D`.
- Produces, in `chase_camera.gd`:
  - `extends Camera3D`, `top_level = true`;
  - `var vehicle: CharacterBody3D`;
  - `var orbit := Vector2.ZERO` (yaw and pitch offsets in radians);
  - `func recentre() -> void`;
  - `func snap() -> void`: jump to the resting place behind the van with no lag, used on boarding and recovery.

- [ ] **Step 1: Write the failing test `game/tests/test_view_camera.gd`.** A save at Mission 1's start (version 2, `mission="night_freight"`). The van is recovered on the depot's open apron with Ethan in it, by `_enter_van`, the way `test_free_exit.gd` places it. The checks:
  - **V1:** with no B pressed, `van.view == "third"` and `get_viewport().get_camera_3d() == van.get_camera()`, which is not `van.get_cockpit_camera()`.
  - **V2:** at rest, the chase camera is behind the van: `van.to_local(cam.global_position).z` between 5.5 and 8.5 (the van's +z is its rear). Height above the van's origin is between 2.2 and 3.8 m. It looks at the van: the angle between its forward and the van's middle (1.2 m up) is under 12°.
  - **V3:** driven forward by `accelerate` for 4 s, the camera stays behind (local z > 4.5) and its distance from the van grows by at least 0.3 m against V2's (speed pull-back).
  - **V4:** a mouse motion of 400 px to the right moves `orbit.x` by more than 0.5. After 4 s with no motion `absf(orbit.x) < 0.05` (recentres). After another motion, `center_view` sets `orbit` to `Vector2.ZERO` in the same frame.
  - **V5:** `change_gear` into reverse at rest: in third person the current camera stays the chase camera, not `rear_camera`.
  - **V6:** in third person, over 2 s, `presentation.mirror_updates` does not change.
  - **V7:** `van.view = "first"` then `get_cockpit_camera().make_current()`, then reverse: the rear camera becomes current (as now). Over 2 s, `mirror_updates[0]` rises by at least 10.
  - **V8:** the chase camera's attributes carry the same `exposure_multiplier` as the cockpit's after `_update_glare` runs with `_adapt` forced to 1.0 (both less than 1.0).

- [ ] **Step 2: Run it and see it fail.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_view_camera.gd 60 300`
  Expected: SCRIPT ERROR or FAIL at V1 (`view` doesn't exist).

- [ ] **Step 3: Implement `chase_camera.gd`.**
  - Constants: `DISTANCE := 6.8`, `HEIGHT := 2.9`, `LOOK_HEIGHT := 1.2`, `LOOK_AHEAD := 2.0`, `PULL_BACK := 1.6` (m added at 25 m/s), `FOV_REST := 68.0`, `FOV_FAST := 76.0`, `FOLLOW := 3.5` (yaw lag, 1/s), `RECENTRE_AFTER := 1.5`, `RECENTRE_RATE := 2.5`, `PITCH := Vector2(-0.35, 0.55)`.
  - The resting place follows the van's heading with exponential lag (`FOLLOW`), so the camera swings out in turns.
  - The mouse adds to `orbit` while current, occupied and `input_enabled`. `center_view` calls `recentre()`.
  - A ray from the look point to the wanted place (mask `3 | 8`, the van's RID excluded) pulls the camera in front of walls by 0.2 m.
  - Field of view and pull-back follow `absf(vehicle.speed) / 25.0`, clamped to 0..1.
  - Movement in `_physics_process`.

- [ ] **Step 4: Wire it into the van.**
  - `van_presentation._camera()` makes `chase_camera` (attributes: a new `CameraAttributesPractical`, `far = 350.0`, `near = 0.05`), adds it as a child, sets `vehicle`, and calls `snap()`.
  - Neither camera is made current there anymore: the app makes the current camera current.
  - `_follow_gear()` only switches to `rear_camera` when `vehicle.view == "first"`.
  - The mirror and reverse-view update loop returns early when `vehicle.view != "first"`.
  - `_update_glare` sets the exposure multiplier on both cameras' attributes.
  - `freight_van.gd`: add `view`, `get_camera()` by view, `get_cockpit_camera()`.
  - `game/app/first_drive.gd`: where it calls `van.get_camera().make_current()` (lines 260 and 900) it keeps doing so; that now gives the chase camera.

- [ ] **Step 5: Run the test.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_view_camera.gd 60 300`
  Expected: `VIEW CAMERA RESULT: 8/8 passed; 0 failed`, exit 0, no SCRIPT ERROR.

- [ ] **Step 6: Commit** the test, `chase_camera.gd`, `van_presentation.gd`, `freight_van.gd` and the log. Message: "Third person behind the van by default (C75): chase_camera.gd ... (agent)".

### Task 2 (A2): B switches the view, and the choice holds

**Files:**
- Modify: `game/project.godot`: the input action `switch_view`, physical keycode 66 (B), placed after `interact` in the same format.
- Modify: `game/app/first_drive.gd`:
  - a new `view_mode` and `set_view()`;
  - B in `_unhandled_input`;
  - applying the view in `_enter_van` (line ~897) and `_step_out` (line ~859);
  - recovery calls `chase_camera.snap()`.
- Modify: `game/features/characters/driver/driver.gd`: `var view := "third"` and `func set_view(mode: String) -> void`. Here it only stores the mode and makes `get_camera()` current when active; Task A3 gives it the eye camera.
- Test: `game/tests/test_view_switch.gd`

**Interfaces:**
- Consumes: `van.view`, `van.get_camera()` (A1).
- Produces:
  - `first_drive.gd`: `var view_mode: String = "third"` and `func set_view(mode: String) -> void`. The latter sets `van.view`, calls `driver.set_view(mode)`, and makes `van.get_camera()` current when the van is occupied, otherwise `driver.get_camera()`. It does nothing while a cutscene, the seal scene, the title or pause is up.
  - A tap of B is a press and release less than 0.3 s apart (`TAP := 0.3`). A longer hold does nothing in this plan; Plan E gives it the cinematic camera.

- [ ] **Step 1: Write the failing test `game/tests/test_view_switch.gd`:**
  - **V9:** in the van, a tap of `switch_view` makes the cockpit camera current and `app.view_mode == "first"`. Another tap brings back the chase camera.
  - **V10:** in first person, `interact` steps Ethan out. On foot `driver.view == "first"`. `interact` near the door boards again, and after boarding the cockpit camera is current.
  - **V11:** in first person at rest, reverse makes the rear camera current. Back in drive, the cockpit returns. In third person, reverse leaves the chase camera current.
  - **V12:** while `cutscene.playing` is true (a one-shot cutscene started by the test through `app.cutscene.play(...)` with the hand-back `van.get_camera()`), a tap of B changes nothing. When it finishes, the current camera is the view's camera.
  - **V13:** holding B for 0.6 s changes nothing.

- [ ] **Step 2: Run it and see it fail.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_view_switch.gd 60 300`
  Expected: FAIL at V9.

- [ ] **Step 3: Implement.** Add the action to `project.godot`, with the same event block as `interact` and keycode 66. Then the app's `view_mode`, `set_view()` and the B handling. Record the press time on press; toggle on release if under `TAP`. Ignore B while `cutscene.playing`, `seal_cutscene.playing`, `_boarding`, `_ending` or the menu is up. Then `driver.set_view()`.

- [ ] **Step 4: Run the test, and A1's again.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_view_switch.gd 60 300` and `... test_view_camera.gd 60 300`
  Expected: `VIEW SWITCH RESULT: 5/5 passed; 0 failed` and `VIEW CAMERA RESULT: 8/8 passed; 0 failed`.

- [ ] **Step 5: Commit.** Message: "B switches first and third person (C75/C77: the new action switch_view) ... (agent)".

### Task 3 (A3): First person on foot

**Files:**
- Create: `game/features/characters/driver/head_hider.gd`
- Modify: `game/features/characters/driver/driver.gd`:
  - the eye camera beside the spring-arm camera (in its setup, near line 258);
  - `get_camera()` (line ~986) by view;
  - `set_view()`;
  - the mouse look clamp (line ~981);
  - the model's yaw in first person.
- Test: `game/tests/test_first_person.gd`

**Interfaces:**
- Consumes: `driver.set_view()` (A2).
- Produces:
  - `driver.gd`: `func get_camera() -> Camera3D` returns `_eye_camera` when `view == "first"`, else the spring-arm `_camera`.
  - `head_hider.gd`: `extends SkeletonModifier3D`, with `var eye_camera: Camera3D`. In `_process_modification()` it scales the bone `mixamorig_Head` to 0.001 only while `eye_camera` is the viewport's current camera.

- [ ] **Step 1: Write the failing test `game/tests/test_first_person.gd`.** Ethan is on foot at Mission 1's start.
  - **F1:** a tap of B makes `driver.get_camera()` current, and that camera is not the spring arm's. Its height above Ethan's feet is between 1.5 and 1.8 m. It is within 0.25 m of the head bone's rest position in the horizontal plane.
  - **F2:** in first person, the head bone's global scale is under 0.05. In third person it is 1.0 ± 0.01.
  - **F3:** walking forward (`accelerate`) for 3 s, the camera's height varies by less than 0.06 m (steadied).
  - **F4:** looking with the mouse 300 px down pitches the view below −0.9 rad (the wider first-person clamp). In third person the clamp stays at −0.5.
  - **F5:** with a test camera made current in place of the eye camera, as a cutscene does, the head bone's scale is back to 1.0 ± 0.01.
  - **F6:** walking forward after turning the view 90° to the right, the model faces within 20° of the view's direction.

- [ ] **Step 2: Run it and see it fail.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_first_person.gd 60 300`
  Expected: FAIL at F1.

- [ ] **Step 3: Implement.**
  - The eye camera is a `Camera3D` child of `_pivot` at `(0, 0.1, -0.12)`, `fov = 75`, `near = 0.03`.
  - `head_hider.gd` is a child of `_skeleton`, `eye_camera` set.
  - `set_view` makes the right camera current when `active`.
  - The pitch clamp is −1.3..1.2 in first person and −0.5..0.6 in third.
  - In first person the model's yaw follows the view's yaw.

- [ ] **Step 4: Run the test, and A2's and `test_on_foot.gd` too.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_first_person.gd 60 300`, the same for `test_view_switch.gd`, and `test_on_foot.gd 60 300`
  Expected: `FIRST PERSON RESULT: 6/6 passed; 0 failed`, `VIEW SWITCH RESULT: 5/5`, `ON FOOT RESULT: 54/54`.

- [ ] **Step 5: Commit.** Message: "First person on foot (C75): the eye camera at Ethan's eyes, his head hidden only while it draws (head_hider.gd) ... (agent)".

### Task 4 (A4): Ethan seated while he drives

**Files:**
- Modify: `game/features/characters/driver/driver.gd`:
  - new `ride()` and `dismount()`;
  - `_process` early branch while riding;
  - `end_seated()` returns to riding when riding.
- Modify: `game/features/vehicles/freight_van/van_presentation.gd`:
  - `const RIDER_LAYER := 512`;
  - the cockpit camera's `cull_mask` stays `7 | MIRROR_LAYER`, so it never includes 512.
- Modify: `game/app/first_drive.gd`:
  - `_enter_van` calls `driver.ride(van, eye, rim)`, the same eye and rim as `_shock()`, through `_wheel_rim`;
  - `_step_out` calls `driver.dismount()` before `set_active(true)`.
- Test: `game/tests/test_riding.gd`

**Interfaces:**
- Consumes: `_wheel_rim()` and `presentation.EYE` as `_shock()` uses them (`first_drive.gd:415-419`).
- Produces, in `driver.gd`:
  - `func ride(van: Node3D, eye: Vector3, rim: Array[Vector3]) -> void`. It seats him as `play_seated` does: the same placement and the same hold on the rim. It plays `shock/Shock` paused at 0.0 s, stores the seat as `van.global_transform.affine_inverse() * global_transform`, puts every `VisualInstance3D` under `_model` on layer `RIDER_LAYER` with shadows off, and follows the van each frame.
  - `func dismount() -> void`: undoes all of it.
  - `var riding: bool` (read-only for others).

- [ ] **Step 1: Write the failing test `game/tests/test_riding.gd`:**
  - **S1:** after boarding in third person, `driver.riding` is true and `driver.visible`. His head bone is within 0.35 m of the van's `EYE` in the van's frame. Every mesh under the model has `layers == 512`.
  - **S2:** after 3 s of driving, he is still at the same seat in the van's frame (within 0.02 m).
  - **S3:** `van.get_cockpit_camera().cull_mask & 512 == 0`, and the chase camera's mask includes 512.
  - **S4:** stepping out, he is on foot with `riding` false and his meshes back on their former layers.
  - **S5:** the shock (`app._shock()`, called directly with the van at rest, as `test_shock_state.gd` does): during it he is visible; after it `driver.riding` is still true and he is visible.

- [ ] **Step 2: Run it and see it fail.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_riding.gd 60 300`
  Expected: FAIL at S1.

- [ ] **Step 3: Implement `ride`, `dismount`, the `_process` branch, `end_seated`'s riding case, and the app's calls.**

- [ ] **Step 4: Run it, plus `test_shock_state.gd`, `test_shock_pins.gd` and `test_shock_readback.gd`.**
  Run: `LOG_DIR=logs/a10/camera scripts/run-test.sh test_riding.gd 60 300` and each shock test at 60.
  Expected: `RIDING RESULT: 5/5 passed; 0 failed`. The shock tests pass, or fail only because their camera now defaults to third person: Task A6 re-pins those.

- [ ] **Step 5: Commit.** Message: "Ethan seated at the wheel while he drives, seen from outside, never in the cockpit's view (#355, C75) ... (agent)".

### Task 5 (A5): The speed and gear readout in third person

**Files:**
- Modify: `game/features/ui/driving_hud/driving_hud.gd`: a new label bottom right, and `set_drive_readout`.
- Modify: `game/app/first_drive.gd`: call it every frame in `_process`.
- Test: `game/tests/test_view_readout.gd`

**Interfaces:**
- Produces, in `driving_hud.gd`:
  - `func set_drive_readout(shown: bool, speed_kmh: float, gear: int) -> void`;
  - `func drive_readout() -> String`: "" when hidden, else for example `"42 km/h  D"` (`R` in reverse).
- The app shows it only while the van is occupied, `view_mode == "third"`, and no cutscene, title or menu is up. Speed comes from `van.actual_speed * 3.6`, as `instruments.gd:33` does.

- [ ] **Step 1: Write the failing test.**
  - **R1:** in third person at about 30 km/h, `drive_readout()` reads `"%d km/h  D" % roundi(speed)`.
  - **R2:** in reverse, it ends in `R`.
  - **R3:** in first person it is "".
  - **R4:** on foot it is "".
  - **R5:** during a cutscene it is "".
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/camera scripts/run-test.sh test_view_readout.gd 60 300`
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it.** Expected: `VIEW READOUT RESULT: 5/5 passed; 0 failed`.
- [ ] **Step 5: Commit.**

### Task 6 (A6): Re-pin the tests the third-person default changes

**Files:** whichever existing tests fail only because the van's view is now third person.

- [ ] **Step 1: Run every suite.**
  Run: `bash logs/a10/baseline/run_suites.sh <scratch>` from a copy pointed at `logs/a10/camera/suites/` (`out=` edited in that copy only).
- [ ] **Step 2: Sort the failures.** Compare with `logs/a10/baseline/SUMMARY.txt`. For each new failure, read its log:
  - Caused by the default view (it expects the cockpit camera current, mirror updates, or the rear camera in reverse): at its start, after `_begin`, add `_app.call("set_view", "first")` (or `van.view = "first"` and make the cockpit current, in tests without the app).
  - Any other cause: a bug in A1–A5. Fix the code, not the test.
- [ ] **Step 3: Re-run each changed test.** Expected: the same result as in the baseline.
- [ ] **Step 4: Commit the re-pins together, separately from any code fix.** Message: "Tests about the cockpit select first person at their start, since third person is now the default (C75; design §13): <list> (agent)".

### Task 7 (A7): The GPU check after the camera

**Files:**
- Modify: `game/tests/gpu_price_depot.gd`: a third-person driving case beside its cockpit cases, in the same form as they are.
- Log: `logs/a10/gpu/`

- [ ] **Step 1:** Add the case: the van at the depot apron in third person, after the warm-up, the same frame count as the cockpit case.
- [ ] **Step 2:** Run it windowed, on power, while the author is away (C77). Use the command the file's header gives, with `LOG_DIR=logs/a10/gpu`. Record GPU and CPU frame times for the cockpit and third-person cases.
- [ ] **Step 3:** If third person costs more than 25% over the cockpit, note the largest costs (mirrors already off in third person). Name candidates for Plan E, such as shadow distance in third person or the far plane. Change nothing protected.
- [ ] **Step 4: Commit** the case and the log. Message: "The GPU check after the camera (C77): ... measured, not judged (agent)".
