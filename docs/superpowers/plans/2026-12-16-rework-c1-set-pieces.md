# Rework Plan C, Part 1: the standoff, stealth moves and Dead Freight's ambush — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:**
- The standoff at the service gate is played: Ethan can't fire until Adrian draws, then time slows.
- Ethan can crouch, has strength (stamina), and takes unaware guards down from behind.
- The three meters show on foot in danger.
- Dead Freight's ambush becomes the designed fight: unarmed to cover, the floodlights dying, a takedown that gives him the rifle, a firefight. Maya stops handing him a weapon.

**Architecture:** this plan reuses the parts that exist.
- **The rifle and firing.** The player's fire input lives in `hangar_encounter.gd` (`_fire`, `handgun.pull`). Shots resolve on hit bodies that carry meta "guard" and a `shot()` method. A new fire lock goes there.
- **The guards.** `armed_guard.gd` is Assignment 9's tree-driven guard (sight, suspicion meter, attack, down). The ambush builds its gunmen from it, as the hangar does.
- **Adrian** gets a hit body like a guard's.
- **Slow motion** uses `Engine.time_scale`, owned by the mission that slows it. It is always restored on end, retry, pause and free.
- **Strength and crouch are Ethan's own state** (`driver.gd`), as his movement is.
- **Health and retries stay the mission's** (Assignment 9's rule).

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, §6.3 (tasks 7–11), §6.4 (task 12), §9.2, §9.3.

## Global Constraints

- **Writers:** one writer per animated node. `driver.gd` alone plays Ethan's clips; each guard's own script plays his.
- **State:** missions decide game state; trees and meters only read it.
- **Controls:** the only new input action is `crouch` on Left Ctrl (physical keycode 4194326), approved in C75/C77 and CLAUDE.md. E does takedowns; fire, aim and reload are as built.
- **Clips:** no new clips. The Mixamo clips wanted (`docs/superpowers/plans/2026-12-16-clips-wanted.md`) aren't in yet, so:
  - a takedown plays Ethan's existing PushStop with a one-second close cut (design §7.1), and the guard's existing Fall;
  - crouch uses the existing knee bend (`_crouch_under_roof`) and a lower eye, with no crouch clip until one is converted.
- **Determinism:** no global random numbers in decisions; the guards keep their seeded RNGs.
- **Tests and logs:** tests run the real game loop with key presses where the player acts. Logs go to `logs/a10/sets/`. Re-pins each get their own commit, with the reason.

## Review Focus

1. **Pausing in slow motion:** the pause menu restores normal time while paused, and slow motion resumes or ends correctly after. Ending, retrying or freeing the mission always leaves `Engine.time_scale` at 1.0. → Task 1, test T4.
2. **Firing before Adrian draws:** it does nothing, and no round is used. → Task 1, test T2.
3. **A takedown while the guard has seen Ethan (suspicion at or above the alert threshold):** refused; there is no takedown from the front. → Task 3, test K3.
4. **Crouching in a low space, then standing:** he doesn't stand into a ceiling. → Task 2, test S4.
5. **Skipping the ambush cutscene early:** the scene's beats still happen: lights, men, crack. That fixes the bug the code map found. → Task 4, test A6.

---

### Task 1: The standoff, played

**Files:**
- Modify: `game/features/missions/last_run/last_run.gd` (`_gate_scene`, `_run_gate_scene`; new standoff phases).
- Modify: `game/features/missions/last_run/story_scenes.gd`: `gate_confrontation()` ends on "player" before the draw. A new `adrian_falls(at)` makes a 5 s shot from far off.
- Modify: `game/features/characters/adrian/adrian.gd`: a hit body (layer 16, meta "guard"), `shot(point, from)`, and `fire_at(target)`. His gun is the cutscene's, unchanged.
- Modify: `game/features/missions/last_run/hangar_encounter.gd`: `var fire_locked := false`. `_unhandled_input` doesn't fire while it is set.
- Test: `game/tests/test_standoff.gd`

**Interfaces:**
- **Phases:** `story` gains "standoff" after the gate scene's lines; then "home" as now.
- **Standoff constants:**
  - `STANDOFF_DRAW_AFTER := 4.0`: game seconds after control returns until Adrian draws.
  - `SLOW_SCALE := 0.3`: `Engine.time_scale` from the draw.
  - `SLOW_FOR := 1.2`: game seconds of slow time.
  - `REACT_FOR := 1.4`: game seconds from the draw until he fires.
- **Outcomes:**
  - A hit on Adrian before `REACT_FOR` sets `adrian.down`, plays the fall shot, then "home".
  - Otherwise Adrian fires, Ethan is hit (`encounter.hurt(100)`), and the standoff restarts after a fade, without the cutscene.

- [ ] **Step 1: Write the failing test.** Start from a stage 4 save with the story at the gate scene (as `test_ending.gd` reaches it).
  - **T1:** after the gate scene's lines, control returns with Ethan aiming, and Adrian has not drawn.
  - **T2:** firing before the draw does nothing: the magazine is unchanged and Adrian is not hit.
  - **T3:** at the draw, `Engine.time_scale` is 0.3. Firing at his chest within the window downs him, time returns to 1.0, and the story reaches "home".
  - **T4:** a run where the player doesn't fire: Adrian fires, Ethan goes down, the standoff restarts, and `Engine.time_scale` is 1.0. Pausing during slow time shows 1.0 while paused.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_ending.gd`, `test_rescue.gd`, `test_lily_rescue.gd` and `test_ending_call.gd`.** Re-pin with reasons.
- [ ] **Step 5: Commit.**

### Task 2: Crouch and strength

**Files:**
- Modify: `game/project.godot`: the `crouch` action, Left Ctrl.
- Modify: `game/features/characters/driver/driver.gd`:
  - `var crouched: bool`: Ctrl held, on foot, not in a clip;
  - `var strength := 100.0`;
  - `func chest_height() -> float`;
  - crouched: pace × 0.55, capsule 1.3 m, eye 1.05 m, knees bent (`_crouch_under_roof`'s bend), no sprint;
  - strength drains 18/s while sprinting and refills 12/s otherwise (24/s while unseen and still); at or below 10 he can't sprint;
  - `func spend_strength(amount: float) -> bool`.
- Modify: `patrol_guard.gd` and `armed_guard.gd`: they aim their sight at `driver.chest_height()` where they aimed at +1.2 m.
- Test: `game/tests/test_crouch_strength.gd`

- [ ] **Step 1: Write the failing test.**
  - **S1:** holding Ctrl crouches him: slower than 0.6× his walk, capsule 1.3 m, eye under 1.2 m.
  - **S2:** a guard 10 m away sees a standing Ethan over a 1.1 m crate but not a crouched one.
  - **S3:** sprinting for 6 s drains strength below 10, after which he can't sprint; it refills when he stops.
  - **S4:** released under a low roof, he stays crouched until there is room.
- [ ] **Steps 2–5:** run it and see it fail; implement; run it with `test_on_foot.gd`, `test_ai_stealth.gd` and `test_escape.gd`; commit.

### Task 3: Takedowns and the meters

**Files:**
- Modify: `armed_guard.gd`:
  - `func can_be_taken_down(from: Vector3) -> bool`: not hostile, `meter.value < 0.3`, Ethan within 1.3 m and behind him, more than 120° off his facing;
  - `func taken_down() -> void`: Fall, down, the tree stops; knocked out, not killed.
- Modify: `driver.gd`: `func take_down(guard: Node3D) -> void`. It plays PushStop facing the guard, through `play_clip`, and costs 35 strength.
- Modify: `game/app/first_drive.gd`:
  - E on foot offers "Take him down" when a guard can be taken down and Ethan has 35 strength;
  - the cutscene director's one-second close shot covers the strike.
- Modify: `driving_hud.gd`: `func show_meters(health: float, stealth: float, strength: float) -> void`, beside the minimap, shown on foot in danger, plus `func meters() -> Vector3`.
- Modify: the app: the stealth meter reads the highest suspicion among guards that see Ethan, for escape and armed guards alike. Armed guards get the seen marks too.
- Test: `game/tests/test_takedown.gd`

- [ ] **Step 1: Write the failing test.**
  - **K1:** behind an unaware armed guard within 1.3 m, the prompt offers the takedown. E downs him, as knocked out, and costs 35 strength.
  - **K2:** with strength under 35, no takedown is offered.
  - **K3:** from the front, or once he has seen Ethan (meter at or above 0.3), none is offered.
  - **K4:** the meters show health, stealth (the highest guard meter) and strength while guards are near, and hide in the van.
- [ ] **Steps 2–5:** run it and see it fail; implement; run it with `test_ai_combat.gd`, `test_hangar.gd` and `test_ai_debug.gd`; commit.

### Task 4: Dead Freight's ambush, the designed fight

**Files:**
- Modify: `game/features/missions/last_run/ambush.gd`:
  - **The men:** the three plain models become armed guards (`armed_guard.gd`, posts as now), plus a leader carrying the phone. They're built like the hangar's (`hangar_encounter.gd`'s pattern), in a new `ambush_fight.gd` beside it.
  - **The order of play** after the cutscene:
    - GET TO COVER: Ethan unarmed, the van boxed in by the SUVs;
    - at 4 s the floodlights die one by one (every SpotLight3D under `waterfront.masts`, 0.6 s apart; the rain volumes too);
    - TAKE ONE DOWN: a takedown gives him the man's rifle (`encounter.arm()` moves here);
    - FIGHT YOUR WAY OUT: the leader down, his phone on him: E, CHECK THE PHONE, as now;
    - GET OUT: the van, through the gate.
  - **The cutscene's beats** happen at their times even if it is skipped.
- Modify: `last_run.gd`: Maya's MAYA_GUN handover at the service gate goes. Ethan carries the rifle from Dead Freight on, its ammunition refilled at the gate.
- Test: `game/tests/test_wharf_fight.gd`
- Re-pin, with reasons: `test_ambush.gd`, `test_maya_gun_lines.gd` (retired: the handover is gone), `test_hangar.gd` H2/H3, `test_ai_combat.gd`, `test_ai_pins.gd`.

- [ ] **Step 1: Write the failing test.**
  - **A1:** sprung at berth 2, Ethan is told to get to cover, unarmed.
  - **A2:** the floodlights go off one by one.
  - **A3:** a takedown gives him the rifle.
  - **A4:** downing the leader leaves his phone, and E reads the "M" thread.
  - **A5:** driving out through the gate ends the fight, stage 1 saved.
  - **A6:** a skipped cutscene still lights the SUVs, shows the men and cracks the glass.
- [ ] **Steps 2–5:** run it and see it fail; implement; run it with the re-pins; commit the code and the re-pins separately.

### Task 5: Every suite

- [ ] Run every suite into `logs/a10/sets/suites`, and sort the failures the same way as before.

## Later parts (planned when this one lands)

- **C2:** Mission 2's office block escape: two floors, stairs, rooms, armed crew, the keys upstairs, the fire escape.
- **C3:** SUVs that chase and shoot: road-following pursuit, bullet holes on the van, Mission 2's chase and Mission 4's getaway SUV.
- **C4:** Mission 4's intercept: back lots, the rail crossing and its freight train, the roadblock, high beams that blind, the decoy.
