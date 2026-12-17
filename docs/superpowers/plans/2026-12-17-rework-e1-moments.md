# Rework Plan E, Part 1: the moments — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** the cinematic moments inside play (spec §7.4: "1–3 seconds each. While driving, the van holds its line during the shot, then control is straight back. On foot, the moment happens while Ethan is in cover or still."), starting with the two that are never cut (§12) and three more that are cheap:
- **M4:** "the barriers drop and the train thunders between you and the convoy" (never cut).
- **M3:** "every floodlight dies, one by one. The dark saves him." (never cut).
- **M2:** "the van bursts through the opening gate".
- **M2:** "an SUV spins out on the wet road at the gas station".
- **M4:** "across the flats, the plane's propeller spins up".

The rest of §6's moments (the valley swing, going dark, the wharf gate, the high beams from the men's side) wait for a later part.

**Architecture:**
- **A moment** is a one-shot cutscene through the director as built. It hides the HUD, can be skipped with E, Enter or Space, and holds Ethan's keys on foot.
- **The app** gets `play_moment(shot: Dictionary)`, injected into the missions as `play_cutscene` is.
  - With Ethan at the wheel, the van holds its line for the shot: its speed and steering are kept, with no drag and no input (a new `holding_line` on `freight_van.gd`). Control returns at once when the shot ends.
  - A moment never starts while another scene plays.
- **Each mission** fires its moments at their events, once per load (a retry doesn't replay them). The shots are worked out from the event's own places.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §6.2, §6.3, §6.4 (each **Moment**), §7.2, §7.4, §12 (cut order).

## Global Constraints

- **No new controls and no new clips.** Nothing protected is touched (shaders, effects, project.godot).
- **The van:** while a moment plays at the wheel, its speed stays within 2% and its heading within 2° of where they were.
- **Framing:** each moment's subject is in its frame and clear of anything solid, checked with physics rays and the shot's own transforms (D2's lesson).
- **Tests:** they run the real game. Logs go to `logs/a10/moments/`.

## Review Focus

1. **A moment during another scene:** it doesn't start, and the scene plays on. → T1 M2.
2. **Skipping a moment at the wheel:** control returns, and the van keeps going. → T1 M3.
3. **A retry after a moment** (the race, the ambush): it isn't replayed. → T2 N3, T3 N6.
4. **R during a moment:** nothing happens (D2's rule holds for moments). → T1 M4.

---

### Task 1: The moment, and the van holding its line

**Files:**
- Modify: `freight_van.gd` (`holding_line`); `first_drive.gd` (`play_moment`, the missions' `play_moment` callables).
- Test: `game/tests/test_moments.gd` (M1–M4, using a test shot).

- [ ] **Step 1: Write the failing test.**
  - **M1:** at the wheel at 12 m/s, `play_moment` with a 2 s shot plays it. Over the shot the van's speed stays within 2% and its heading within 2°; after it, W drives again.
  - **M2:** during another cutscene a moment doesn't start.
  - **M3:** skipped by E at 1.2 s, control returns at once and the van keeps its speed.
  - **M4:** R during a moment does nothing.
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/moments/red scripts/run-test.sh test_moments.gd 60 300`
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_camera_switch`, `test_on_foot`, `test_window_scene`.**
- [ ] **Step 5: Commit.**

### Task 2: Mission 4's train and propeller

**Files:** `last_run.gd`; test `game/tests/test_moments_last_run.gd`.
- **N1, the train:**
  - **Trigger:** in the race, the train's first car enters the coastal crossing.
  - **Shot (2.5 s):** from the crossing's north side, low, looking south across it. The train runs across the frame, and the convoy waits beyond at the lowered barriers.
  - **Check:** the train and the lead SUV are in frame, and the line to the SUV is clear except for the train.
- **N2, the propeller:**
  - **Trigger:** at the decoy, the engine starts.
  - **Shot (2.5 s):** a long lens from by the convoy's cars across the flats to the PC-12, its propeller turning.
  - **Check:** the plane is in frame and clear.
- **N3:** a retry of the race replays neither moment.

### Task 3: Mission 3's floodlights; Mission 2's gate and spin-out

**Files:** `ambush.gd`, `last_run.gd` (Dead Freight's), `the_wrong_cargo.gd`, `pursuer.gd` (`spinning()`); test `game/tests/test_moments_missions.gd`.
- **N4, the floodlights:**
  - **Trigger:** at the ambush, the first floodlight dies.
  - **Shot (3 s):** high and wide over berth 2, the masts going dark one by one.
  - **Check:** the masts are in frame.
- **N5, the gate:**
  - **Trigger:** at Mission 2's drive out, the van within 6 m of the opening gate, going out.
  - **Shot (2 s):** low outside the gate, the van bursting through.
  - **Check:** the van is in frame; the van holds its line.
- **N6, the spin-out:**
  - **Trigger:** in Mission 2's chase, the first SUV starts its spin.
  - **Shot (2 s):** from the gas station's forecourt, the SUV spinning on the wet road.
  - **Check:** the SUV is in frame.
  - A retry of the chase doesn't replay it.

### Task 4: Every suite and the playthrough

- [ ] Run every suite into `logs/a10/moments/suites` and the playthrough into `logs/a10/moments/playthrough`.
