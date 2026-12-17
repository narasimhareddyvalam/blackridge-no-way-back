# Rework Plan E, Part 5: hold B, the cinematic camera — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** spec §9.1: "Hold B while driving: a cinematic camera that cuts between roadside, low and high angles every few seconds. Let go to get your view back." This is §12's E ("hold-B"), the first cut if time runs short; there is time.

**Architecture:**
- **The camera:** one new node, `game/features/cinematics/drive_camera.gd`, a Camera3D. It alone moves itself, cutting between three angles worked out from the van as it drives:
  - **roadside:** a fixed spot ahead beside the road, panning with the van as it passes;
  - **low:** near the van's rear corner, a hand above the road, looking ahead along its flank;
  - **high:** high behind it.
  - Each angle is pulled in short of anything solid, or skipped if none is clear.
- **The app:**
  - Already tells a tap of B (the view) from a hold (`VIEW_TAP`, Plan A), and keeps the hold for this.
  - At the wheel, a hold past `VIEW_TAP` makes the drive camera current. Letting go hands back the view the player had, unchanged.
  - The player keeps driving throughout.
  - A cutscene or moment, getting out, the ending, or the pause ends it.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §9.1 (the camera), §12.

## Global Constraints

- **No new controls:** B is `switch_view`, approved. No new clips, nothing protected touched.
- **Ownership:** the director stays the only camera writer in cutscenes and moments; the drive camera never runs during one.
- **Clear views:** the camera never stands inside anything solid, and keeps a clear line to the van.
- **Logs** go to `logs/a10/holdb/`.

## Review Focus

1. **A tap still switches the view, and a hold doesn't switch it.** → `test_view_switch`; T1 D1.
2. **Hold B while a cutscene or moment starts:** the director takes over, and play hands back the player's own view. → T1 D5.
3. **Hold B into a wall or a tunnel of trees:** no camera inside solids. → T1 D4.
4. **Getting out while holding B:** the drive camera ends with the boarding. → T1 D5.

---

### Task 1: The drive camera

**Files:** create `game/features/cinematics/drive_camera.gd`; modify `game/app/first_drive.gd`; test `game/tests/test_drive_camera.gd`; re-pin `test_view_switch.gd` V13 only if hold-B changes what it reads (in its own commit, with the reason).

- [ ] **Step 1: Write the failing test.**
  - **D1:** at the wheel on the coastal road at 12 m/s, B held 0.6 s makes the drive camera current. Let go, and the player's own camera is current again, the view unchanged.
  - **D2:** held 9 s, it cuts at least twice, through at least two of the three angles.
  - **D3:** held, the van still drives: W raises its speed.
  - **D4:** over the hold, the camera stands outside anything solid every frame, with a clear line to the van.
  - **D5:** no drive camera on foot or during a cutscene. A moment starting mid-hold ends it, and play hands back the player's view.
- [ ] **Step 2: See it fail.** `LOG_DIR=logs/a10/holdb/red scripts/run-test.sh test_drive_camera.gd 60 300`
- [ ] **Step 3: Build it.**
- [ ] **Step 4: See it pass, plus `test_view_switch`, `test_view_readout`, `test_first_person`, `test_moments`, `test_camera_switch`.**
- [ ] **Step 5: Commit.**

### Task 2: Every suite and the playthrough

- [ ] Every suite into `logs/a10/holdb/suites`, the playthrough into `logs/a10/holdb/playthrough`.
