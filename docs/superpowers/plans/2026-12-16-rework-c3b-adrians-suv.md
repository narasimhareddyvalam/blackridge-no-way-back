# Rework Plan C, Part 3b: Adrian's SUV across the airfield — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mission 4's step 11 as the spec has it (§6.4): "Get Lily out (the service gate). Adrian's SUV comes after you across the airfield." Then the service gate's scene (§7.3): "Adrian's SUV slides in and he steps out, backlit by his own headlights."
- With Lily aboard, Adrian's black SUV comes out from the hangar's apron after the van, its high beams in the mirrors, and follows it across the airfield. Adrian doesn't shoot; his daughter is in the van.
- At the service gate it slides in and stops behind his mark, its lights on. Adrian steps out of its driver's door into its beams and walks to where he speaks.

**Architecture:**
- **A trail follower** (new `game/features/vehicles/scripted_suv/trail_follower.gd`, a Node, the one writer of its SUV's place while it follows):
  - It follows the van's own trail, off the roads: the van's places every metre.
  - It keeps a gap behind along the trail, on the ground (a ray), facing its way.
  - It's never nearer than 4 m, and stops when the van stops.
  - `stop_at(place)` sends it the last stretch to a stop.
- **Last Run** (`last_run.gd`):
  - When Lily is aboard (`_lily_aboard()`, story "out"), it builds Adrian's SUV at the hangar's apron behind the van, lit on high beams, and the follower after the van.
  - The gate scene sends the SUV to its stop behind Adrian's mark, and Adrian starts at its driver's door.
  - The SUV stays parked, lit, through the standoff. It's freed with the mission's other scene pieces: on the ending, a reload, the title, or a new game.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, §6.4 (step 11, the service gate's cutscene), §7.3 (M4 the service gate), §9.2 (the SUVs' pursuit, "built on the scripted SUVs").

## Global Constraints

- **One writer each:** the follower alone places the SUV while it follows. The gate scene's stop is the follower's too (`stop_at`). Adrian's own script places Adrian.
- **No additions:** no shooting from Adrian's SUV. No new clips, controls or autoloads. Words unchanged (C03).
- **Shots:** the gate scene's shots stay as built; they already look at Adrian from where he starts.
- **Tests and logs:** tests run the real game; logs go to `logs/a10/adrian_suv/`; re-pins get their own commits.

## Review Focus

1. **Retry or reload at the out stage** leaves one SUV, not two. → T2 A3.
2. **The van driven toward the SUV, or reversing** past it: the SUV never drives into it. → T1 F2.
3. **The gate scene skipped:** the SUV is still at its stop behind Adrian, lit. → T2 A2.
4. **The ending:** the SUV is gone with the scene. → T2 A3.

---

### Task 1: The trail follower

**Files:**
- Create `game/features/vehicles/scripted_suv/trail_follower.gd`.
- Test `game/tests/test_trail_follower.gd`.

**Interfaces (produces):**
- `setup(suv: Node3D, van: Node3D, gap: float) -> void`
- `stop_at(place: Transform3D) -> void`
- `var stopped: bool`

- [ ] **Step 1: the failing test.** The app's world loaded; the van on a rail across open ground (off the road: a curve on the airfield's apron), the follower set behind it:
  - **F1:** after 10 s at 8 m/s it follows the van's own path (within 1.5 m of where the van went), the gap ± 3 m behind it, its wheels on the ground (height within 0.15 m of the ground under it).
  - **F2:** the van stopped, it stops no nearer than 4 m. The van backing towards it, it backs off or waits; it never comes within 4 m.
  - **F3:** `stop_at(place)` takes it to `place` (within 0.5 m and 10°) along a straight last stretch, then `stopped`.
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_pursuer.gd`, `test_suv_place.gd` and `test_hidden_suv.gd`; commit.

### Task 2: Adrian's SUV in Last Run

**Files:**
- `game/features/missions/last_run/last_run.gd`.
- Test `game/tests/test_adrians_suv.gd`.

**Interfaces (consumes):** Task 1's follower.

- [ ] **Step 1: the failing test.** On Last Run's save at Lily's rescue (as `test_rescue.gd` reaches it), Lily aboard:
  - **A1:** an SUV comes from the hangar's apron after the van, lit on high beams. It's behind within 35 m while the van drives to the service gate, and never nearer than 4 m.
  - **A2:** at the gate scene, played or skipped, the SUV stands stopped behind Adrian's mark, its lights on. Adrian starts at its driver's door, with the SUV behind him from Ethan's side (backlit).
  - **A3:** the title and Continue at that stage, or a reload, leave at most one such SUV; after the ending, none.
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_rescue.gd`, `test_standoff.gd`, `test_ending.gd` and `test_last_run.gd`; commit.

### Task 3: Every suite, and the playthrough

- [ ] Run every suite into `logs/a10/adrian_suv/suites`, sort the failures as before, and run the playthrough so its transcript reaches the title screen with the SUV in it.
