# Rework Plan E, Part 2: the rest of the moments — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** the four moments from spec §6 still unbuilt after Part 1. With them every "Moment:" in §6 plays. The standoff's slow motion is already built (`last_run.gd`, SLOW_SCALE).
- **M1:** "the camera swings out over the valley, showing the road down to the depot." It plays at the viewpoint, once the van has stopped there.
- **M2:** "the camera drops low outside the dark van as the beams sweep over it." Going dark at the viewpoint's lay-by, a chasing SUV's beams pass.
- **M3:** "the van smashes out through the gate." Dead Freight's GET OUT, the van at the wharf's gate.
- **M4:** "your high beams in the men's eyes, seen from their side." At the roadblock, the first man dazzled.

**Architecture:** Part 1's `play_moment` (the app) and each mission's once-per-load `_moment`. Mission 1 (`night_freight/first_drive.gd`) gets `play_moment` from the app and its own once-per-load record. Each shot is worked out from the event's own places, and each subject is checked in frame and clear with physics rays.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §6.1 step 4, §6.2 step 17, §6.3 step 11, §6.4 step 7, §7.4.

## Global Constraints

- **As Part 1:** no new controls or clips, nothing protected touched; the van holds its line (speed within 2%, heading within 2°); logs go to `logs/a10/moments2/`.
- **On foot or stopped where the spec says so:** the valley's moment waits until the van has stopped at the viewpoint, and going dark plays with the van stopped and dark.

## Review Focus

1. **The viewpoint passed without stopping:** no moment, and Mission 1 goes on as built. → T1 V2.
2. **Going dark at the lay-by with the lights still on:** no moment (the dark is the point). → T1 V4.
3. **The wharf's gate on a retry** (caught after the moment): not replayed. → T2 V6.
4. **The roadblock's dazzle again** (a man re-dazzled after looking away): not replayed. → T2 V8.

---

### Task 1: The valley (Mission 1) and the dark (Mission 2)

**Files:** `night_freight/first_drive.gd`; `the_wrong_cargo.gd`; `first_drive.gd` (the app gives Mission 1 `play_moment`); test `game/tests/test_moments_dark.gd`.
- **V1:** Mission 1, the van stopped within 15 m of the viewpoint: "the_valley" plays (3 s), the road below in its frame and clear.
- **V2:** the van driven past the viewpoint at speed without stopping: no moment.
- **V3:** Mission 2's chase, the van stopped at the lay-by with its lights off, a chasing SUV passing within 30 m: "the_dark" plays (2.5 s), the van and the SUV in its frame.
- **V4:** the same with the lights on: no moment.

### Task 2: The wharf's gate (Mission 3) and the beams (Mission 4)

**Files:** `ambush.gd`, `roadblock.gd`, `last_run.gd`; test `game/tests/test_moments_fights.gd`.
- **V5:** Dead Freight's GET OUT, the van driven at the wharf's gate within 8 m, going out: "the_wharf_gate" plays (2 s), the van in its frame; the van holds its line.
- **V6:** caught after it and back at the berth: not replayed.
- **V7:** the roadblock's first man dazzled by the high beams: "the_beams" plays (2 s), from behind his shoulder, the van's lamps in its frame.
- **V8:** a man dazzled again after looking away: not replayed.

### Task 3: Every suite and the playthrough

- [ ] Run every suite into `logs/a10/moments2/suites` and the playthrough into `logs/a10/moments2/playthrough`.
