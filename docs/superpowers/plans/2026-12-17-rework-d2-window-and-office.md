# Rework Plan D, Part 2: the window and the hangar office — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** the two cutscenes in spec §7.3 that aren't built yet.
- **M2 the window** (~8 s) replaces the caption that has stood in for it since C73. It plays at the end of Ethan's wait in the drivers' room.
- **M4 the hangar office** (~14 s; the spec's ~20 s is a target) plays at Lily's rescue, on E by her, before the fade to the wheel that is built.

**Architecture:**
- The cutscene director as built: shots with from/to, field of view, grade and lights; skippable with E, Enter or Space.
- Each scene's staging is a node of its own, as `crossing_cleanup.gd` is. It places its props and its own actors (their one writer), gives its shots, and runs its clock with them. It is built when its scene starts and freed after, except what the story leaves behind.
- **The window:** `game/features/missions/the_wrong_cargo/window_scene.gd` (new).
  - **The opened pallet:** his pallet, unloaded at door 3's bay. A pallet of sawn timber whose top planks lift to show three rifles in foam (the M16 model). It stays after the scene, the van unloaded, until door 3 is reset.
  - **Three of Vale's men at it**, the syndicate man's model and Idle. In the reverse shot one turns to the window and brings his arms up (his own AimArms), and the others turn.
  - **A coffee cup** on the window's sill.
  - The crew's real men are out of sight while the actors play. They stand at the same places, facing the pallet, so the hand-back jumps nothing.
- **The hangar office:** `game/features/missions/last_run/office_scene.gd` (new).
  - The office's door leaf, open.
  - The minder: the compound guard's model, her cap hidden, a stand-in (the clips plan has no hands-up clip for her). She stands back against the wall.
  - Lily on the chair by the desk (her Idle, as the clips plan's fallback for a seated Lily), her backpack beside her, and the desk lamp.
  - Ethan stands in the doorway: no kneel clip, so the line plays over a fade (the clips plan's fallback for kneeling).
- **The missions ask the app** to play a scene (`play_cutscene`, `cutscene_playing`, `stand_ethan`), as Last Run already does. The app owns the director.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, §6.2 (the window cutscene), §6.4 (step 10, Lily), §7.2 (the look), §7.3 (both shot lists). The fallbacks are in `docs/superpowers/plans/2026-12-16-clips-wanted.md`.

## Global Constraints

- **Clips:** no new clips. The men use the syndicate man's Idle; Lily and the minder use their Idle; Ethan uses what he has.
- **Writers:** one writer per animated node. The staging's actors are its own nodes, and the crew's men are never moved by the staging.
- **Skipping:** every scene can be skipped, and a skip leaves the game where play goes on: the text and GET OUT OF THE DRIVERS' ROOM, or at the wheel with Lily aboard.
- **Words:** drafts for the author (C03). The kneel line is the one built (`KNEEL_LINES`).
- **Tests:** they run the real game, with skips by the real E. Logs go to `logs/a10/cuts2/`. Re-pins get their own commits with their reasons.

## Review Focus

1. **Skipping the window:** the opened pallet still stands, the van is unloaded, the text comes, and the crew hunts from its posts. → T1 W3.
2. **A retry after the window:** being caught replays neither the scene nor the wait. The escape begins again from the drivers' room with the opened pallet still there. → T1 W4.
3. **A stage 3 reload:** the pallet is in the van again and nothing is opened. → T1 W5.
4. **Skipping the office:** at the wheel with Lily aboard, GET LILY OUT. → T2 H2.
5. **A stage 4 reload:** the office is staged again only on E by Lily. Nothing is left from the first time. → T2 H3.

---

### Task 1: M2 the window

**Files:**
- Create: `game/features/missions/the_wrong_cargo/window_scene.gd`; test `game/tests/test_window_scene.gd`.
- Modify:
  - `the_wrong_cargo.gd`: the wait's end plays the scene, then the text; the opened pallet is kept; `_reset_door_three` frees it.
  - `crew.gd`: the pallet men's posts face the pallet.
  - `first_drive.gd`: `cargo.play_cutscene`, `cargo.cutscene_playing`, `cargo.stand_ethan`.
- Re-pin, each in its own commit: `test_no_swap.gd` W10 and `test_office_escape.gd` O1, which expect the caption.

**Interfaces — Produces** (`window_scene.gd`):
- `PALLET := Vector3(248.15, 1.22, 125.7)`, `AT_WINDOW := Vector3(237.6, 0.8, 129.6)` (Ethan's place; its height is under the room's ceiling, for the app's ground ray), `SHOTS` (three: `through_glass` 3 s, `long_lens` 2 s, `reverse` 3 s).
- `func stage(cargo_van: Node3D) -> void`
- `func shots() -> Array`
- `func follow() -> void`
- `func keep_pallet() -> Node3D` (the opened pallet, handed to the mission when the scene is freed).

- [ ] **Step 1: Write the failing test** `test_window_scene.gd`, from a stage 3 save, the coffee taken by E:
  - **W1:** after the wait, the window's scene plays: three shots named `through_glass`, `long_lens` and `reverse`, Ethan at the window and the crew's men out of sight. No caption is shown.
  - **W2:** played through: the opened pallet stands at door 3's bay with three rifles; the van is unloaded; the text comes; GET OUT OF THE DRIVERS' ROOM; the crew hunts from its posts.
  - **W3:** skipped by E at 1.5 s: the same as W2.
  - **W4:** caught after it: back in the drivers' room, no scene and no wait again, the pallet still opened.
  - **W5:** a stage 3 reload: no opened pallet, the van loaded, HAND IN YOUR KEYS.
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/cuts2/red scripts/run-test.sh test_window_scene.gd 60 400`
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_office_escape`, `test_no_swap` (both re-pinned), `test_recover_escape`, `test_mission_two`, `test_escape`, `test_ai_debug`.**
- [ ] **Step 5: Commit** (re-pins first).

### Task 2: M4 the hangar office

**Files:**
- Create: `game/features/missions/last_run/office_scene.gd`; test `game/tests/test_office_scene.gd`.
- Modify: `last_run.gd`: E by Lily plays the scene, then `_lily_aboard()`; the kneel's timer waits for the scene.
- Re-pin, only if a wait no longer fits, each in its own commit: `test_rescue.gd`, `test_lily_rescue.gd`.

**Interfaces — Produces** (`office_scene.gd`):
- `func stage(field: Node3D, lily: Node3D) -> void`
- `func shots() -> Array` (four: `door`, `minder`, `past_his_legs`, `the_line`; the last fades out)
- `func follow() -> void`
- `signal spoke(speaker: String, words: String)`

- [ ] **Step 1: Write the failing test** `test_office_scene.gd`, from a stage 4 save:
  - **H1:** E by Lily plays the office scene: four shots in order, the minder against the wall, Lily by the chair with her backpack, the desk lamp lit, and Ethan's line spoken in the last shot. Then at the wheel with Lily aboard, GET LILY OUT.
  - **H2:** skipped by E: at the wheel with Lily aboard, GET LILY OUT.
  - **H3:** a stage 4 reload: no staging left over; FIND LILY; E by her stages it again.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_rescue`, `test_lily_rescue`, `test_adrians_suv`, `test_hangar`, `test_decoy`.**
- [ ] **Step 5: Commit.**

### Task 3: Every suite and the playthrough

- [ ] Teach `playthrough.gd` both scenes (the bot skips none: it watches them).
- [ ] Run every suite into `logs/a10/cuts2/suites` and the playthrough into `logs/a10/cuts2/playthrough`.
