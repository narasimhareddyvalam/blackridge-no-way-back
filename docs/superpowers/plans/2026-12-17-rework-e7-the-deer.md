# Rework Plan E, Part 7: the deer on the hill road — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** spec §6.1, Mission 1's step 3: "Also new: a deer steps into the lights and bounds away. A near miss that sets up the hit." It is §12's E (the deer, second in the cut order). The author, 2026-12-17: "The deer: get a realistic animated one (I'd need to use your Blender) - do it for me."

**Architecture:**
- **The model:** `game/features/characters/deer/deer.glb`, converted by `tools/art/convert_deer.py` from WildMesh 3D's "Realistic Animated Doe 3D Model" (CC BY 4.0, `source_assets/sketchfab/35_doe/`). A white-tailed doe, 0.90 m at the withers, with 12 clips; her travel is on the root bone `RigRoot_01`.
- **`game/features/characters/deer/deer.gd`, an actor that decides what she does:**
  - grazing at the verge, then stepping into the lane as the van's lights come on her;
  - freezing in them, then bounding across into the trees;
  - she moves by her clips' root motion, her hooves kept to the ground, and she alone plays her clips.
- **Mission 1 (`night_freight/first_drive.gd`)** places her once per load in stage 0 (THE SWITCHBACKS), at road index 54. That is 58 m past the deer-crossing sign at index 25, on the flat straight before the climb and before Maya's call at index 91, on the right verge, with forest on both sides.

**Tech Stack:** Godot 4.7.2, GDScript. Verified on 4.7.2: `AnimationMixer.root_motion_track` and `get_root_motion_position()`. The deer's sprint carries her about 11.3 m/s.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §6.1 (step 3), §9.4 (the hill road's "a log truck, the deer (new)"), §12.

## Global Constraints

- **No new controls, lights, or anything protected.** The A5 shaders, A6 effects and A7 clips stay as built.
- **One writer:** `deer.gd` alone plays her clips and moves her.
- **She can never be struck** and never passes through the van. A near miss means she is in the van's lane in its lights, then clear of it before it arrives, at any speed the van can make.
- **Credits:** WildMesh 3D credited in the game and in `characters/ATTRIBUTION.md` (CC BY 4.0).
- **Logs** go to `logs/a10/deer/`.

## Review Focus

1. **A van at top speed (about 19 m/s), a van crawling, a van stopped short of her:** she always crosses and never touches it. → K3, K4, K5.
2. **Her hooves on the ground and no sliding:** she moves by her own clips. → K2.
3. **Once per load; none in later stages; none after a Continue from stage 1 on.** → K6, K7.
4. **The credit the licence requires is in the game.** → K1.

---

### Task 1: The deer

**Files:**
- Create: `game/features/characters/deer/deer.gd`;
- Modify: `night_freight/first_drive.gd`, `front_menu.gd` (credits) and `characters/ATTRIBUTION.md`;
- Add: the converted model and its importer files;
- Test: `game/tests/test_deer.gd`, and `test_menus.gd`'s credited names (WildMesh 3D).

- [ ] **Step 1: Write the failing test.**
  - **K1:**
    - The model loads with its clips (Walk, Sprint, Trans_Stand_to_Sprint, Stand_Idle_02, Stand_Eating_01), stands 0.85–0.95 m at the withers, and faces +Z.
    - The credits name WildMesh 3D.
  - **K2:** in stage 0 a doe grazes on the right verge at index 54. As the van comes up the straight at about 13 m/s:
    - she steps into its lane while it is 15–60 m off, in its lights;
    - she freezes, then bounds left across the road and at least 8 m into the trees, then is gone;
    - while she sprints she covers 9.5–13.5 m/s;
    - her hooves stay within 0.15 m of the ground below her throughout.
  - **K3:**
    - her body and the van's (its box grown by 0.5 m) never meet;
    - she was in the van's lane when it was 40 m or nearer, and clear of it before it was 6 m from her.
  - **K4:** the same at the van's top speed (19 m/s): never meeting.
  - **K5:** the van stopped 30 m short: she still steps out, freezes no longer than 1.5 s, bounds away and is gone.
  - **K6:**
    - once per load: brought back before her place by R, the van finds no deer;
    - none in stage 1 onward;
    - none after a Continue from a stage 1 checkpoint.
- [ ] **Step 2: See it fail.** `LOG_DIR=logs/a10/deer/red scripts/run-test.sh test_deer.gd 60 600`
- [ ] **Step 3: Build it.**
- [ ] **Step 4: See it pass, plus `test_menus`, `test_collision`, `test_hit_cut` and `first_drive_regression`.**
- [ ] **Step 5: Commit.**

### Task 2: Every suite and the playthrough

- [ ] **Runs:** every suite into `logs/a10/deer/suites`, the playthrough into `logs/a10/deer/playthrough`.
