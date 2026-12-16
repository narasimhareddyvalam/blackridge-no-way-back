# Rework Plan D, Part 1: the cutscenes a first-time player needs — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** three pieces that answer a first-time reader's biggest confusions (C78; `logs/a10/playthrough/first_time_reader.md`):
- Maya's voice memo plays line by line over her phone, the first time we hear Adrian; the notice that explained it goes, and Ethan reacts.
- Mission 1 ends on a held shot of Ethan frozen at the wheel in bay 2, through the cracked glass, then black.
- "Meanwhile at the crossing" (spec §6.1, §7.3): the dark van turns back, men take the body under a tarp, the shelter camera's red light goes out, a phone lights a jaw ("BR zero four eight."), then black and the title.

**Architecture:**
- The cutscene director as built (shots with from/to, field of view, lights, cards, black).
- **The memo:** Last Run plays `Scenes.MEMO_LINES` through `lines_due` (the app's phone-timed subtitles) with the phone page showing the memo playing; when they end, the rest of the phone (`Scenes.PHONE_REST`), then Ethan's line. `RECORDING_NOTE` goes.
- **Mission 1's end** belongs to the app (`_drive_completed`): after the hit (`route.fleeing`), the bay shot, then the black, then the cleanup, then the title. The quiet ending without the hit stays as built.
- **The cleanup's staging** lives in a new `game/features/missions/night_freight/crossing_cleanup.gd`: it places the dark van, two of Adrian's men (the syndicate man's model and clips; its own nodes, so it is their one writer), the tarp and the phone's glow at the crossing, around where the body lies (`pedestrian.hips_position()`), and gives the shots. Built when Mission 1 ends and freed after.
- **The shelter's camera** (spec §9.4: "the solar camera with its red light"): `bus_stop.gd` gains a small camera on the shelter with a red light, `camera_light(on)`.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, §6.1, §6.4 (task 2), §7.3, §8, §9.4; the author's C78.

## Global Constraints

- One writer per animated node; no new clips (the men use the syndicate man's Idle, Walk and Sit).
- Words are drafts for the author (C03). The body is never shown (spec §7.3).
- Skippable like every cutscene (E, Enter, Space), and a skip leaves the game where play continues.
- Tests run the real game; logs go to `logs/a10/cuts/`; re-pins get their own commits.

## Review Focus

1. **Skipping:** the memo skipped still leaves the phone's items on screen; the bay shot skipped goes on to the black; the cleanup skipped goes on to the title. → T1 M3, T2 B2, T3 C3.
2. **Pausing during the memo** holds its lines. → T1 M2.
3. **The cleanup plays once:** not again on Continue into Mission 2, and its staging is freed. → T3 C4.
4. **Mission 1's end without the hit** (the quiet ending) has neither the bay shot nor the cleanup. → T2 B3.
5. **Lines after a reload:** the memo's lines don't run on after the game goes to the title (the app's line token, I5). → T1 M2.

---

### Task 1: Maya's memo, played

**Files:** `game/features/missions/last_run/story_scenes.gd` (MEMO_LINES, PHONE_REST, MEMO_PLAYING), `game/features/missions/last_run/last_run.gd` (FIND WHAT'S BUZZING), test `game/tests/test_memo.gd`.

- [ ] **Step 1: the failing test.** On Last Run's stage 1 save, the story at "recording" (as after the depot's scene), the van in the lot:
  - **M1:** E (Find what's buzzing) shows the phone with the memo playing, and the memo's lines play as subtitles in order, ADRIAN's first, MAYA's "No." among them; no notice "She said no".
  - **M2:** a pause during the lines holds them; the title screen and Continue drop them (no ADRIAN line after).
  - **M3:** after the lines (or with them skipped by E), the phone shows the sent texts, the lighting log and Lily's video, and Ethan's line follows; MEET MAYA AT THE VIEWPOINT.
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_four_missions.gd`, `test_proof.gd`, `test_story_fixes.gd`; commit.

### Task 2: The aftermath in bay 2

**Files:** `game/app/first_drive.gd` (`_drive_completed`), test `game/tests/test_bay_two_end.gd`.

- [ ] **Step 1: the failing test.** On Mission 1's checkpoint after the hit (fleeing, stage 4), the van parked in bay 2:
  - **B1:** a cutscene plays: wide on the van in bay 2 in the rain, then close through the cracked windshield on Ethan at the wheel, seated and seen (RIDER_LAYER drawn), his hands on it; then the black, as before.
  - **B2:** skipped, it goes on to the black and the title as before.
  - **B3:** the quiet ending without the hit (a save at stage 4, not fleeing) has no bay shot.
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_first_drive*`, `test_hit_cut.gd`, `test_riding.gd`; commit.

### Task 3: Meanwhile at the crossing

**Files:** new `game/features/missions/night_freight/crossing_cleanup.gd`; `game/features/environments/industrial_loop/bus_stop.gd` (the camera and its light); `game/app/first_drive.gd`; test `game/tests/test_cleanup.gd`.

- [ ] **Step 1: the failing test.** Mission 1 ended after the hit (as in Task 2):
  - **C1:** after the black, a cutscene of about 45 s plays the spec's seven shots by name (`far`, `boots`, `through_glass`, `doors`, `camera`, `phone`, `rise`), the dark van and two men staged at the crossing by the body; the subtitle "BR zero four eight."; the shelter camera's red light on, then out.
  - **C2:** then the title screen, as before.
  - **C3:** skipped, the title screen follows, and the staging is gone.
  - **C4:** Continue into Mission 2 doesn't play it again; the shelter's camera stands on the shelter with its light (on in Mission 2).
- [ ] **Steps 2-5:** run it and see it fail; implement; run it with `test_opening.gd`, `test_cargo_opening.gd`, `test_eye_shots.gd`; commit.

### Task 4: Every suite, and the playthrough

- [ ] Run every suite into `logs/a10/cuts/suites`, sort the failures as before, and run the playthrough so its transcript shows the new scenes.
