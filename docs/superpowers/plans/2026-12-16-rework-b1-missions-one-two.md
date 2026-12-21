# Rework Plan B, Part 1: Missions 1 and 2's story — Implementation Plan

> **Status at submission (2026-12-20, recorded by Claude Code):** this is a dated record, kept as
> written. Every check, verdict, playtest or approval it shows as pending, waiting or to come was
> settled by the final submission: the author played the finished game and its exported build and
> approved it ("i tested everything and everything is approved"; "i confirmed everything and
> everything is working, everything is done according to what i want"). The current state is in
> TEST-REPORT.md, GDD.md and README.md.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Missions 1 and 2 play the approved story in the places that exist:
- the hit is seen clearly in either view;
- no overweight paperwork, and no van swap;
- the father at the seal, the seal log signed, the radio appeal;
- keys handed in, a warning text, the keys taken back from the office past the patrols;
- the mission ends at the bus shelter with the MISSING poster.

**Architecture:**
- **Mission 1:** the app's hit handler (`game/app/first_drive.gd`) gains the 2-second cockpit cut.
- **Mission 2** (`game/features/missions/the_wrong_cargo/the_wrong_cargo.gd`) keeps its stage numbers but stops using stage 2 (the swap). After the seal it goes straight to the compound. At door 3 it runs new on-foot steps before and inside the existing escape (`escape.gd`'s patrol guards and catch rules are kept, so Assignment 9's technique still decides). It ends at the crossing's bus shelter.
- **Lines** are drafts for the author (C03). A new `line_spoken` signal carries them to the HUD's subtitles, as Last Run's does. New paper uses the HUD's existing document view.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` (§5, §6.1, §6.2). The set-piece versions come in Plan C: the office block, armed men, takedowns, the chase. The cinematic versions come in Plan D: the window, the poster's flash, the cleanup.

## Global Constraints

- **Writers:** one writer per animated node. Missions decide game state; `escape.gd` alone emits `caught`.
- **Text:** every new line on screen is a draft marked in its `##` doc comment as "a draft for the author (C03)". No name is invented for the son or the father: the poster and the lines don't name them.
- **No new controls:** E interacts and T answers, as now.
- **Saving:**
  - Save version stays 2.
  - The Mission 2 stage values keep their meaning: 0 start, 1 sealed, 3 docked at door 3, 4 out of the compound.
  - Stage 2 is no longer reached. An old save at stage 2 (the dark van taken) loads as stage 1.
- **Tests and logs:** tests start the game as `game/tests/test_mission_two.gd` does. Logs go to `logs/a10/story/`. Each retired or re-pinned test is its own commit, with its reason.

## Review Focus

1. **Skipping the seal scene with E halfway through its lines:** the subtitles clear, and the seal log still comes up to sign. → Task 2 test W4.
2. **A reload at stage 3 (docked):** the new on-foot steps restart from HAND IN YOUR KEYS and the van is still at door 3. → Task 4 test W12.
3. **Caught by a patrol after taking the keys:** the retry puts him back at the start of the escape with the keys on the board again. → Task 4 test W11.
4. **Pressing E at the van with the keys handed in:** he can't drive off; a note says the keys are in the office. → Task 4 test W9.
5. **Stopping near the shelter at speed:** nothing happens until the van is stopped and E is pressed. → Task 5 test W15.

---

### Task 1: Mission 1's hit, seen through the windshield in third person

**Files:**
- Modify: `game/app/first_drive.gd`: `_struck` (the hit; about line 400); `_process` (the cut's timer).
- Test: `game/tests/test_hit_cut.gd`

**Interfaces:**
- Consumes: `van.view`, `van.get_cockpit_camera()`, `van.get_camera()` (Plan A).
- Produces, in `first_drive.gd`:
  - `const HIT_CUT := 2.0`;
  - `var _hit_cut_left := 0.0`;
  - in third person, `_struck` makes the cockpit camera current and sets the timer;
  - when the timer runs out, the chase camera comes back, unless a cutscene (the shock, C67) holds the view, which hands back to it anyway.

- [ ] **Step 1: Write the failing test.** Start as `test_hit_speeds.gd` does: stage `ENCOUNTER_STAGE`, spawn the pedestrian, place the van 60 samples before the crossing at 40 km/h with the lane keeper.
  - **H1:** in third person, on the frame `pedestrian.hit` becomes true, the current camera is `van.get_cockpit_camera()`.
  - **H2:** once the shock cutscene has finished, the current camera is the chase camera.
  - **H3:** after `app.set_view("first")` and a fresh run, the cockpit is current throughout, and after the shock it is still current.
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/story scripts/run-test.sh test_hit_cut.gd 60 300`. Expected: FAIL at H1.
- [ ] **Step 3: Implement** the cut in `_struck` and the timer in `_process`.
- [ ] **Step 4: Run it, plus `test_hit_speeds.gd`, `test_crossing.gd` and `test_shock_state.gd`.** Expected: `HIT CUT RESULT: 3/3`, the others as their baseline.
- [ ] **Step 5: Commit.**

### Task 2: No overweight paperwork, the father's lines, and the seal log signed

**Files:**
- Modify: `game/features/missions/the_wrong_cargo/the_wrong_cargo.gd`:
  - `_check_seal` (`_bill_read` stays true: no inspection);
  - remove the bill branches in `wants_interact`, `interact` and `interact_label`, and the `READ THE BILL OF LADING` objective;
  - new `FATHER_LINES` and `SEAL_LOG`;
  - new `signal line_spoken(speaker: String, words: String)` and `signal lines_cleared`.
- Modify: `game/app/first_drive.gd`:
  - connect `cargo.line_spoken` to `hud.show_subtitle` and `lines_cleared` to `hud.clear_subtitle`;
  - `_show_seal_check` shows `SEAL_LOG` and signs it "E. Cole" after `SIGN_DELAY`, as the run sheet does;
  - when the seal cutscene starts, the father's lines play over it;
  - skipping the scene clears them.
- Retire: `game/tests/test_inspection.gd` (the author dropped the overweight thread, C71).
- Test: `game/tests/test_seal_father.gd`

**Interfaces:**
- Produces, in `the_wrong_cargo.gd`:
  - `const FATHER_LINES: Array` of `[speaker, words]`;
  - `const SEAL_LOG: String`;
  - `func father_lines() -> Array`.
- Produces, in `first_drive.gd`: `func _play_lines(lines: Array, owner_token: int) -> void`. It shows each line for `1.0 + 0.06 * words.length()` seconds, the phone call's timing (`phone_call.gd` `LINE_BASE`, `LINE_PER_LETTER`), and stops when the token changes.

- [ ] **Step 1: Write the failing test.** Start from a stage 0 save and bring the van to bay 9, sealed, as `test_sealing.gd` does.
  - **W1:** while the seal cutscene plays, the subtitle shows `FATHER_LINES[0]`, then later a line containing "hill road".
  - **W2:** when the seal is checked, the document shows the seal log, with the van's seal number, and is signed "E. Cole" within 2 s.
  - **W3:** after the seal, no objective reads "READ THE BILL OF LADING", and E in the cab offers no bill.
  - **W4:** skipping the seal cutscene with E clears the subtitle, and the seal log still comes up.
- [ ] **Step 2: Run it and see it fail.** Expected: FAIL at W1.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_sealing.gd`, `test_dock_worker.gd`, `test_handover.gd` and `test_mission_two.gd`.** Re-pin only what this design requires (the bill), in its own commit.
- [ ] **Step 5: Commit.** The code and the new test go in one commit; the retirement of `test_inspection.gd` goes in another.

### Task 3: The radio appeal on the way to the compound

**Files:**
- Modify: `the_wrong_cargo.gd`: `RADIO_LINES`, `func radio_due() -> bool` (stage 1, the van more than 120 m from the shed's gate, not yet played), `func radio_played() -> void`.
- Modify: `first_drive.gd`: `_process` plays them through `_play_lines` once due, if no phone call is active.
- Test: `game/tests/test_radio_appeal.gd`

- [ ] **Step 1: Write the failing test.** From a stage 1 save, drive the van 150 m along the valley road toward the compound.
  - **W5:** the subtitle's speaker is "RADIO" and the text mentions the Hill Road.
  - **W6:** it plays once: after it ends, driving on 200 m shows nothing new.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it and `test_mission_two.gd`.**
- [ ] **Step 5: Commit.**

### Task 4: No van swap: keys handed in, the warning, the keys taken back past the patrols

**Files:**
- Modify: `the_wrong_cargo.gd`:
  - `_update_objective`: stage 1 uses `_to_the_compound()`;
  - `_judged`: docked from stage 1;
  - `configure`: no swap restored; stage 2 loads as 1;
  - the yard branches go;
  - new on-foot steps at stage 3: `_handing`, `_waiting`, `_keys_taken`, `_back_in_van`;
  - `_escaping` becomes the new objectives;
  - `_take_van_back` becomes `_drive_out`, at stage 4 once the van is out of the compound's gate.
- Modify: `escape.gd`:
  - the warning's words become the design's: "They saw you. Get out. Your keys are on the board in the office.";
  - it is sent when the mission says so (`func warn_now() -> void`), not 4 s after he leaves the van;
  - `outside` no longer ends the escape;
  - the catch rules are unchanged.
- Modify: `game/app/first_drive.gd`: E at the van while `cargo.keys_handed_in` notifies "Your keys are on the board in the office." and does not board.
- Test: `game/tests/test_no_swap.gd`
- Re-pin or retire, each with its reason, any test that walks the swap or the fence: `test_container_yard.gd`'s Mission 2 part, `test_escape_route.gd`, `test_getaway.gd`, `test_free_exit.gd`'s stage 2 part, `test_mission_two.gd`. Assignment 9's `test_ai_*` stay green, since the guards and their catch rules don't change.

**Interfaces:**
- Produces, in `the_wrong_cargo.gd`:
  - `const KEY_HATCH := Vector3` (beside door 3, on the dock face);
  - `const DRIVERS_ROOM := Vector3` (the east warehouse's west corner);
  - `const KEY_BOARD := Vector3` (the west warehouse's dock face, across the patrolled yard);
  - `const WAIT_SECONDS := 6.0`;
  - `var keys_handed_in: bool`, `var keys_taken: bool`;
  - the on-foot actions, through `foot_action()` and `do_foot_action()`: "Hand in your keys" at KEY_HATCH, "Take your keys" at KEY_BOARD.
- The objectives, all drafts:
  - HAND IN YOUR KEYS / "At the dock office's hatch beside door 3, as drivers do."
  - WAIT IN THE DRIVERS' ROOM / "Through the door at the warehouse's west corner."
  - then the caption line, a stand-in for Plan D's window cutscene: "Through the glass: your pallet opened. Rifles in the timber. A man looks up at you.";
  - the text;
  - TAKE YOUR KEYS / "The board in the office, across the yard. Keep the trailers between you and the torches.";
  - GET BACK TO YOUR VAN / "Door 3.";
  - DRIVE OUT / "The gate's opening." (a text from the same unknown number: "Gate's opening. Go.").

- [ ] **Step 1: Write the failing test.** Start from a stage 1 save at the shed's gate.
  - **W7:** the objective is DRIVE TO THE WAREHOUSE COMPOUND (no container yard), and docking at door 3 saves stage 3.
  - **W8:** E at KEY_HATCH hands the keys in.
  - **W9:** E at the van then notifies the keys line and does not board.
  - **W10:** at DRIVERS_ROOM for WAIT_SECONDS, the caption line and then the text arrive, and the objective is TAKE YOUR KEYS.
  - **W11:** caught by a patrol (the guards' catch, forced as `test_escape.gd` does), the retry puts him back at HAND IN YOUR KEYS with `keys_taken` false.
  - **W12:** a stage 3 reload starts at HAND IN YOUR KEYS with the van at door 3.
  - **W13:** E at KEY_BOARD takes the keys. At the van E boards. The gate opens, and driving out past the gate saves stage 4.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, then `test_escape.gd`, `test_ai_stealth.gd`, `test_ai_pins.gd`, `test_compound.gd` and `test_mission_two.gd`. Re-pin or retire, with reasons, only what the swap's removal requires.**
- [ ] **Step 5: Commit.** The code and the new test go in one commit; the re-pins and retirements in another.

### Task 5: The end at the bus shelter, and the MISSING poster

**Files:**
- Modify: `the_wrong_cargo.gd`:
  - stage 4's objectives (all drafts):
    - LOSE THEM / "Up the valley road and onto the hill road.";
    - GO DARK / "Pull into the viewpoint and switch your lights off (L).";
    - PULL OVER AT THE BUS STOP / "The shelter at the crossing, down the hill.";
    - LOOK AT THE POSTER / "E.";
  - `POSTER` text;
  - `_check_end` ends on the poster read, not at road sample 990.
- Modify: `first_drive.gd`: E near the shelter while the mission wants it shows `POSTER` as a document.
- Test: `game/tests/test_poster_end.gd`

**Interfaces:**
- Produces, in `the_wrong_cargo.gd`:
  - `const SHELTER_STOP := 8.0` (m from the shelter);
  - `const POSTER: String`: "MISSING / HAVE YOU SEEN HIM? / Last seen Thursday night near the bus shelter on the Hill Road. / Please call (360) 555-0172 — his father", no name, a draft;
  - `var poster_read: bool`;
  - the viewpoint's pull-off is reached within 20 m of Mission 1's target 1 point (458.48, 43.6, -114.17), with `headlights_on` false.

- [ ] **Step 1: Write the failing test.** Start from a stage 4 save.
  - **W14:** the objectives run LOSE THEM → GO DARK (at the viewpoint with the lights on) → PULL OVER AT THE BUS STOP once the lights are off.
  - **W15:** at the shelter at speed, nothing happens. Stopped, E shows the poster with "(360) 555-0172".
  - **W16:** reading it ends the mission: `drive_completed` is emitted and the save becomes Last Run's start.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, `test_getaway.gd` (re-pin or retire with its reason), `test_last_run.gd` and `test_mission_two.gd`.**
- [ ] **Step 5: Commit.**

### Task 6: Every suite

- [ ] Run every suite (a copy of `logs/a10/baseline/run_suites.sh` with `out=` set to `logs/a10/story/suites`). Sort each new failure: a re-pin this design requires (its own commit, with its reason), or a bug (fixed with a failing test first). Commit the logs.
