# Rework Plan C, Part 3: Mission 2's chase — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mission 2's getaway becomes the spec's chase (§6.2 steps 15-17, §9.2, §9.3), next in the author's order (C78):
- two SUVs follow the van out of the compound along the roads, close in and shoot from their windows;
- bullet holes mark the van's body and glass; a shot through the cab's glass costs Ethan 20 of his 100 health; at 0 the chase starts again from the gate;
- the first SUV spins out on the wet road at the gas station, and the second can't hold the hairpins and falls back;
- a van gone dark out of their sight is lost: at the viewpoint their high beams sweep past, and they're gone.

**Architecture:**
- **The pursuer** (new `game/features/vehicles/scripted_suv/pursuer.gd`, a Node, the one writer of its SUV's place):
  - It drives one `ScriptedSuv` along the ghat road (`road.points`, with their height), as `oncoming_van.gd` drives its van: a distance along the road, a lane offset, a speed capped on bends by its own grip.
  - It follows the target van's road position in whichever way the van goes. Behind it on bends; on straights, when close, it pulls alongside the cab to shoot.
  - It sees the van, never through cover (a ray): lit, within 80 m; dark and moving, within 25 m; dark and stopped, only beside it (4 m). While it can't see the van it drives on along the road, expecting the van ahead. Passing the van's place on the road by 20 m without seeing it, it has lost the van: it says so once and drives on. So on the hairpins it loses sight but not the van, and a van stopped dark at the viewpoint (on the road's widened bend, sample 404, 5.75 m half width) is passed and lost.
  - Started off the road (in the compound's gate), it first drives straight onto the road at the nearest sample (the driveway's mouth, sample 1260).
  - In sight and in range, its man fires from the window: a flash, a shot, and a hit point on the van, the body or the cab's glass, which it reports. A scripted spin-out sends it off the road at a set sample, stopped.
- **The marks** (the van's presentation, the one writer of its look): `add_hole` and `clear_holes`.
  - Small marks from radial gradients: dark with a bare-metal rim on the body, a frosted ring on the glass.
  - The windshield's first hit stars it through the existing crack (`crack_at`).
- **The chase** (Mission 2's stage 4, `the_wrong_cargo.gd`, which owns health and retries, §9.3):
  - Two pursuers are built when the van drives out of the gate, and again on a stage-4 load or retry.
  - Glass hits cost health; at 0 the mission emits `chase_down`, and the app fades, calls `retry_chase()` and says so, as it does for the escape's `escape_caught`.
  - GO DARK is done when the pursuers have lost him.
  - LOSE THEM's direction is corrected: the compound's way to the Hill Road is west. East runs into the landslide.
- **The HUD:** health shows in a chase. `show_meters` hides any row given a negative value.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, §6.2 (steps 15-17), §9.2 (shooting at the van, the SUVs' pursuit), §9.3 (the meters), §12 (the cut order); the author's C78 (the order).

**Not in this part:** Mission 4's SUV (§6.4 step 11: Adrian's SUV comes after the van across the airfield, off the roads, and slides in at the service gate) is Part 3b, built on this part's pursuer.

## Global Constraints

- **One writer each:** the pursuer alone places its SUV; the van's presentation alone draws the marks; the mission alone writes health and runs retries.
- **Seeded randomness:** each pursuer has its own `RandomNumberGenerator`, seeded per SUV. No global `randi()`/`randf()`.
- **Movement:** physics in `_physics_process` with `delta`.
- **No additions:** no new controls, autoloads or clips. Words are drafts (C03).
- **Time short:** the spec's cut order applies (§12): one chasing SUV instead of two. The moments (the gas station spin's 1-3 s shot, the camera low as the beams sweep) wait for Plan E; the spin itself happens in play.
- **Tests and logs:** tests run the real game; logs go to `logs/a10/chase/`; re-pins get their own commits.

## Review Focus

1. **A reload, Continue or retry at stage 4** starts one fresh chase from the gate: no doubled SUVs, health 100, holes cleared. → T3 X3, X6.
2. **R (recover) during the chase** sets the van at the gate with the SUVs behind it again, not left down the road. → T3 X3.
3. **Lights off in plain sight** (on the valley road, an SUV close) doesn't lose them; only out of their sight. → T1 P3, T3 X5.
4. **The van stopped or backing into them:** an SUV never drives through or into the van; it holds its gap. → T1 P1.
5. **Leaving the chase** (the poster read, the title, a new game): the SUVs and their sounds are gone. → T3 X6, X7.

---

### Task 1: The pursuer

**Files:**
- Create `game/features/vehicles/scripted_suv/pursuer.gd`.
- Modify `game/features/vehicles/scripted_suv/scripted_suv.gd` (`set_high(on: bool)`: the headlights' high beams).
- Test `game/tests/test_pursuer.gd`.

**Interfaces (produces):**
- `setup(suv: Node3D, road: RefCounted, target: Node3D, start: Transform3D, gap: float, grip: float, seed: int) -> void`
- `signal fired(at: Vector3, normal: Vector3, glass: bool)` and `signal lost_van`
- `var lost: bool`, `var out: bool`, `var distance: float` (metres along the road)
- `func sees() -> bool`, `func spin_out_at(index: int) -> void`

- [ ] **Step 1: the failing test.** The app's world loaded, the van driven along the valley road by the lane keeper (as `test_cleanup.gd` drives it), one or two pursuers set behind it (places measured from the road: the driveway's mouth 1260, the gas station 1168, the crossing 785, the viewpoint 404; hairpins before it 945-922, 844-823, 744-719, 657-635, 417-392):
  - **P1:** after 10 s at 15 m/s west, the SUV is on the road (within its half width of the middle, its height within 0.3 m of the road's) and behind the van by its gap ± 6 m; with the van stopped, it stops behind, never closer than 4 m.
  - **P2:** on the Hill Road's first hairpins (samples 945-922), a low-grip SUV falls back (its gap grows by more than 15 m) while a high-grip one keeps within 10 m.
  - **P3:** lights on, 40 m ahead, it sees the van; lights off and moving, 40 m ahead, it doesn't, but within 20 m it does; stopped dark beside the road 6 m from its line, it drives past without seeing it, `lost_van` comes once 20 m past, and it drives on. Behind cover (a hairpin's hillside), lights on, it doesn't see the van, yet it doesn't lose it.
  - **P4:** in sight and in range it fires. Two pursuers with the same seed fire at the same moments. Each hit point lies on the van's surface (a ray finds it within 0.3 m). There are none while it can't see the van; glass hits come only from alongside the cab.
  - **P5:** `spin_out_at(index)`: past that sample it turns at least once round and stops off the road's middle by more than its half width; `out`, and it fires no more.
  - **P6:** set up at the compound's gate (off the road), it reaches the road at the driveway's mouth within 6 s and follows from there.
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_hidden_suv.gd`, `test_suv_place.gd` and `test_convoy.gd`; commit.

### Task 2: The marks, and health in a chase

**Files:**
- `game/features/vehicles/freight_van/van_presentation.gd`: `add_hole(at: Vector3, normal: Vector3, glass: bool)`, `clear_holes()`, `holes() -> int`.
- `game/features/ui/driving_hud/driving_hud.gd`: `show_meters` hides a row given a negative value.
- Test `game/tests/test_bullet_holes.gd`.

- [ ] **Step 1: the failing test.** The van in the world:
  - **H1:** a hole on the body shows a mark at that point, facing out along its normal.
  - **H2:** on the windshield, the first hole stars the glass (its crack set at that point), and the next leaves a frosted mark.
  - **H3:** `clear_holes()` removes every mark and the star.
  - **H4:** no more than 24 marks; the oldest go first.
  - **H5:** `show_meters(80, -1, -1)` shows the health row alone, and `meters()` reads (80, -1, -1).
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_takedown.gd` (the meters today), `test_hit_speeds.gd` and `test_save_rules.gd` (the crack); commit.

### Task 3: Mission 2's chase

**Files:**
- `game/features/missions/the_wrong_cargo/the_wrong_cargo.gd`: the stage-4 chase, `chase_health`, `signal chase_down`, `retry_chase()`, losing them, LOSE THEM's text.
- `game/app/first_drive.gd`: `cargo.road = world.road`; `chase_down` handled; meters in a chase.
- Test `game/tests/test_chase.gd`; re-pins as needed, in their own commits (`test_getaway.gd`, `test_poster_end.gd`, and the playthrough bot's LOSE THEM).

**Interfaces (consumes):** Task 1's pursuer; Task 2's `add_hole`, `clear_holes`, `show_meters(health, -1, -1)`.

- [ ] **Step 1: the failing test.** On Mission 2's stage 3 save, the keys taken and the gate opening, the van driven out (stage 4):
  - **X1:** two SUVs come out of the compound behind it, lit, high beams on. LOSE THEM: "West on the valley road to the Hill Road, and up the switchbacks." HEALTH shows, the other meters don't.
  - **X2:** a shot through the cab's glass costs 20 health and the HUD shows it; a shot into the body costs none; both leave holes.
  - **X3:** at 0 health, a fade, then the van at the gate (OUTSIDE) with health 100, its holes cleared, two SUVs behind it again, and LOSE THEM. R during the chase does the same, health kept.
  - **X4:** the first SUV spins out at the gas station and is out; the second falls back on the Hill Road's hairpins.
  - **X5:** at the viewpoint, stopped, lights off, out of its sight: the second SUV passes with its high beams on, they lose him, and PULL OVER AT THE BUS STOP follows. With the lights on, it stops behind him and fires, and GO DARK stays.
  - **X6:** the title and Continue at stage 4, or a reload, leave no SUV behind and start one chase from the gate.
  - **X7:** with the poster read, the chase's SUVs are gone.
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_getaway.gd`, `test_poster_end.gd`, `test_session_reload.gd`, `test_last_run.gd` and `test_save_rules.gd`; commit.

### Task 4: Every suite, and the playthrough

- [ ] Run every suite into `logs/a10/chase/suites`, sort the failures as before, and run the playthrough (its LOSE THEM played: lights off at the viewpoint, the SUV past) so its transcript shows the chase.
