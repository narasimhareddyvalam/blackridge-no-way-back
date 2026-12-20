# Rework Plan B, Part 2: Missions 3 and 4's story — Implementation Plan

> **Status at submission (2026-12-20, recorded by Claude Code):** this is a dated record, kept as
> written. Every check, verdict, playtest or approval it shows as pending, waiting or to come was
> settled by the final submission: the author played the finished game and its exported build and
> approved it ("i tested everything and everything is approved"; "i confirmed everything and
> everything is working, everything is done according to what i want"). The current state is in
> TEST-REPORT.md, GDD.md and README.md.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Last Run's code plays as two missions, Dead Freight and Last Run, each with its title. Dead Freight opens at the 24-hour gas station. Last Run opens on Maya's phone, takes Lily out without hand-holding, and ends with the call to the father and the gun put down.

**Architecture:**
- **One mission node.** `game/features/missions/last_run/last_run.gd` stays one mission. Its save id stays `last_run`, so saves and the app's wiring keep working. Its name comes from `mission_name()`: "Dead Freight" until the confrontation at the depot has played, "Last Run" after it.
- **The app** shows the right name, plays Dead Freight's opening (the flag `opening_pending` was set but never read), and runs the new steps through the calls it already makes on the mission.
- **Lines and words** are drafts for the author (C03). The phone's video, the kneel at the office door and the ending's police scene stay in their stand-in forms (captions, subtitles, fades) until Plan D films them. The weapon handover at the service gate stays as a stand-in until Plan C's takedown gives the rifle in Dead Freight.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`, §6.3 and §6.4.

## Global Constraints

- **Writers and words:**
  - One writer per animated node.
  - Missions decide game state.
  - New words are drafts for the author (C03); the son and the father go unnamed.
- **Controls:** E and T only; no new controls.
- **Saving:** save version 2; the mission id stays `last_run`; its stage values keep their meanings.
- **Tests:**
  - Each test starts the game as `game/tests/test_last_run.gd` does. Logs go to `logs/a10/story2/`.
  - Re-pins and retirements the design requires each get their own commit, with the reason.

## Review Focus

1. **A reload in the middle of Dead Freight's gas station steps:** the mission restarts from the start of the steps, not halfway, and the video is not sent twice. → Task 2, test D6.
2. **Pausing during the call to the father:** the call keeps its place when the game resumes. → Task 2, test D5.
3. **Continuing Last Run from its stage 4 save (at the office door):** Lily is not left following a hand. → Task 4, test L6.
4. **Pressing E during the ending's call:** it does not put the gun down before the call has ended. → Task 5, test E3.

---

### Task 1: Two missions out of one, each with its title

**Files:**
- Create: `game/features/missions/last_run/opening_cutscene.gd`. Dead Freight's opening: cards "THE NEXT NIGHT" / "BLACKRIDGE" on black, then "DEAD FREIGHT" / "MISSION THREE" full screen. It ends on "player" with `hide_driver`.
- Modify: `last_run.gd`:
  - `func mission_name() -> String`;
  - `func opening_played() -> void`, which re-saves stage 0 without the opening flag, as Mission 2's does.
- Modify: `story_scenes.gd`: `confrontation()` gains a shot after "TWO DAYS LATER" with the full card "LAST RUN" / "MISSION FOUR", on black.
- Modify: `game/app/first_drive.gd`:
  - `_mission_name()` replaces `_mission.NAME` in the HUD's mission label, the pause menu and the title's place;
  - `_process` updates the label when the name changes;
  - `_begin` plays Dead Freight's opening when `run.opening_pending`.
- Test: `game/tests/test_four_missions.gd`
- Re-pin: `test_last_run.gd` L2 (its title place and heading become Dead Freight's).

- [ ] **Step 1: Write the failing test.**
  - **M1:** a stage 0 Last Run save with the opening flag plays an opening whose texts include "DEAD FREIGHT" and "MISSION THREE". After it the heading reads "DEAD FREIGHT" and the save no longer asks for the opening.
  - **M2:** with the story past the confrontation (stage 1, "recording"), the heading reads "LAST RUN".
  - **M3:** `StoryScenes.confrontation(...)`'s texts include "LAST RUN" after "TWO DAYS LATER".
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/story2 scripts/run-test.sh test_four_missions.gd 60 300`
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_last_run.gd` (re-pin L2 in its own commit), `test_proof.gd` and `test_scene_lines.gd`.**
- [ ] **Step 5: Commit.**

### Task 2: Dead Freight opens at the gas station

**Files:**
- Modify: `last_run.gd`:
  - a new start pose at the gas station's pumps (`town_station.gd`);
  - stage 0 story steps before the drive:
    - FILL UP (E at the pump);
    - PAY INSIDE (E at the counter);
    - the dispatcher's video: a text, plus a document standing in for Plan D's clip;
    - CALL THE NUMBER ON THE POSTER (E at the payphone: the father's lines, Ethan silent, the call ends);
    - Maya's call: "Whatever they want, do it. Please.";
  - then DRIVE TO THE WATERFRONT, as built.
- Test: `game/tests/test_gas_station.gd`

- [ ] **Step 1: Write the failing test.**
  - **D1:** the start is at the pumps, and the objective is FILL UP.
  - **D2:** E at the pump moves the objective to PAY INSIDE.
  - **D3:** E at the counter brings the text from the dispatcher's number ("berth 2, 01:40") and the video's document.
  - **D4:** the objective is CALL THE NUMBER ON THE POSTER, and E at the payphone plays the father's lines ("Is that you?").
  - **D5:** a pause during the call resumes it.
  - **D6:** after the call Maya calls, then DRIVE TO THE WATERFRONT. A reload starts again at FILL UP.
- [ ] **Steps 2–5:** run it and see it fail; implement; run it with `test_ambush.gd` and `test_last_run.gd`; commit.

### Task 3: Last Run opens on Maya's phone

**Files:**
- Modify: `last_run.gd`: the "recording" step becomes:
  - FIND WHAT'S BUZZING (under the passenger seat, E);
  - Maya's phone as one document: the voice memo (story_scenes' `RECORDING`), her Mission 2 texts, the wharf's lighting log, and Lily's video ("Hi, Uncle Ethan.");
  - then her text naming the viewpoint, at first light;
  - then MEET MAYA AT THE VIEWPOINT, as built.
- Test: `game/tests/test_mayas_phone.gd`
- Re-pin: `test_proof.gd`'s recording checks, if its words change.

### Task 4: Lily without hand-holding, and the gate without the walk

**Files:**
- Modify: `last_run.gd` step 7:
  - FIND LILY → at the office door, the kneel line as a scene ("I'm your Uncle Ethan. Your mom sent me.") and a fade;
  - Ethan at the wheel by the hangar, Lily with him, hidden until Plan C seats her;
  - GET LILY OUT, to the service gate, with the in-van lines;
  - at the service gate: Lily already in Maya's car (C70's intent, by a cut), then the gate scene without the walk;
  - "Take Lily's hand" and `lead_pace` are no longer used there.
- Test: `game/tests/test_lily_rescue.gd`
- Re-pin: `test_rescue.gd`, with its reasons.

### Task 5: The ending played: the call and the gun put down

**Files:**
- Modify: `last_run.gd` and `first_drive.gd`: after Adrian falls, before the reunion:
  - CALL HIM (T): Ethan's call to the father, "It was me.";
  - then PUT THE GUN DOWN (E);
  - then the reunion as built.
- Test: `game/tests/test_ending_call.gd`
- Re-pin: `test_ending.gd`, if its timing from the shot changes.

### Task 6: Every suite

- [ ] Run every suite into `logs/a10/story2/suites`, and sort each new failure the same way as before.
