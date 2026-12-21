# Rework Plan C, Part 2: Mission 2's office block escape — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mission 2's escape moves into the east warehouse (spec §6.2, steps 10–14).
- Ethan waits in the drivers' room by the dock and, through its window, sees the rifles found. He
  must get out before Vale's crew reach the door.
- He goes through the racking and up the stairs, past the guards, and takes his keys from the key
  cabinet in the manager's office on the upper floor.
- He gets down to his van by the fire escape and breaks out.

The yard's three patrol guards stay as built (Assignment 9's stealth scenario).

**Architecture:**
- **The building** is a new environment part, `game/features/environments/industrial_loop/office_block.gd`,
  built inside the east warehouse by `compound.gd`. It holds:
  - the drivers' room behind the warehouse's man door (x 234.6), with its window onto the floor;
  - racking across the floor;
  - a two-floor office block in the back west corner: an open steel stair, a corridor, the
    manager's office with the key cabinet, a break room;
  - the fire escape: a door in the west wall and an exterior steel stair down to the yard.
- **The crew** is a new mission part, `game/features/missions/the_wrong_cargo/crew.gd`, built as the
  roadblock's is: an encounter of Assignment 9's armed guards from posts, with no gun of Ethan's,
  since he is unarmed. Its men shoot on sight after the meter's glance and shout; the encounter
  alone changes his health. Takedowns are the app's, as built.
- **The mission flow** lives in `the_wrong_cargo.gd`.
- **`escape.gd`**'s yard guards still catch him outdoors.

**Tech Stack:** Godot 4.7.2, GDScript, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`:
- §6.2 (steps 10–15, "The escape's rules", "Removed from the built mission");
- §9.2 (crouch, takedowns, "Ethan has no gun in Missions 1–2");
- §9.3 (the meters).

## Global Constraints

- **Writers:**
  - one writer per animated node;
  - the missions decide game state;
  - the guards' tree is unchanged;
  - the crew's encounter alone changes Ethan's health, and `escape.gd` alone emits `caught`.
- **Controls:** no new controls (crouch is Left Ctrl, takedowns are E, as built).
- **Clips:** no new clips.
- **Weapons:** Ethan is unarmed in Mission 2.
- **Words:** every new line is a draft for the author (C03).
- **Assignment 9's evidence stays valid.** The yard's patrol guards keep their places and their
  catch rules; `test_escape.gd` and `test_ai_*` stay green.
- **Protected:** the shaders, `project.godot`, `teach/`.
- **Performance:** the building's meshes are shared and its small parts cast no shadow. The
  office's lights are a few `OmniLight3D`s without shadows.
- **Tests:**
  - the real game loop, with the real E, crouch and walking (a rail only where a test's subject
    isn't the walk);
  - logs go to `logs/a10/office/`;
  - each re-pin or retirement gets its own commit, with its reason.

## The layout (Claude Code's calls, drafts for the author's look)

East warehouse: x 232.3–267.7, z 108.5–131.5, floor at 1.22 m, roof at about 10.5 m; docks on its
z 131.5 face, door 3 at x 248.
- **The drivers' room:** x 232.5–238.3, z 126.0–131.3, a door on its east wall onto the floor, a
  window in its south wall. It has a coffee machine, a TV, chairs and a table. The man door (x 234.6)
  opens into it.
- **The racking:** three rows of pallet racks (4.5 m high, 1.1 m deep) along x from 246 to 265, at
  z 113.5, 117.5 and 121.5, with 3 m aisles; a cross aisle at x 244–246.
- **The office block:** x 232.5–244.5, z 108.7–117.7, its upper floor at 4.62 m (3.4 m above the
  warehouse floor).
  - An open steel stair along its north face rises west from the floor at x 244 to the upper
    landing at x 238.5 (17 risers, 0.2 m each, 0.28 m treads, 1.0 m wide, handrails).
  - Up there, a corridor along the north side (z 115.9–117.7) with windows onto the floor.
  - The manager's office: x 232.5–238.3, z 108.7–115.9, with the key cabinet on its north wall at
    (234.0, 115.6). The break room: x 238.5–244.5.
- **The fire escape:** a door in the west wall from the manager's office (x 232.3, z 111), a landing,
  and a steel stair down the outside of the west wall to the yard at z 120, then round the corner to
  the dock face.
- **The crew, four men:**
  - two at the opened pallet inside door 3, who walk to the drivers' room door once Ethan is seen
    at the window;
  - one walking the racking aisles;
  - one in the corridor upstairs.

## Review Focus

1. **Seen in the drivers' room's doorway as the two men arrive:** caught, and the escape again from
   the drivers' room, with the keys back in the cabinet. → Task 2, O4.
2. **Running up the stairs past the corridor man:** he sees him and fires. Unarmed, Ethan can only
   go on, hide or take him down from behind. → Task 2, O5.
3. **Down the fire escape into the yard:** the yard's patrol guards catch him as built
   (`escape.gd`), and the retry is the drivers' room. → Task 2, O6.
4. **A reload at stage 3:** the escape again from HAND IN YOUR KEYS, the van at door 3. → Task 2, O7.
5. **The stair and the fire escape are walked with the real controls**, not placed, and a capsule
   climbs them both. → Task 1, F2 and F3.

---

### Task 1: The office block

**Files:**
- Create: `game/features/environments/industrial_loop/office_block.gd`.
- Modify: `compound.gd` (build it inside the east warehouse).
- Test: `game/tests/test_office_block.gd`

**Interfaces — Produces** (`office_block.gd`):
- **Constants:** `DRIVERS_ROOM := Rect2(232.5, 126.0, 5.8, 5.3)`, `ROOM_DOOR := Vector3(238.3, 1.22, 128.0)`,
  `ROOM_WINDOW := Vector3(235.4, 1.22, 126.0)`, `STAIR_FOOT := Vector3(244.3, 1.22, 116.8)`,
  `UPPER := 4.62`, `KEY_CABINET := Vector3(234.0, 4.62, 115.6)`,
  `FIRE_DOOR := Vector3(232.3, 4.62, 111.0)`, `FIRE_FOOT := Vector3(231.0, 0.0, 120.5)`.
- `func build(concrete: Material, metal: Material) -> void`.
- `func in_drivers_room(at: Vector3) -> bool`.

- [ ] **Step 1: Write the failing test** `test_office_block.gd`. The app's world is loaded and Ethan
  walks with the real move input (as `test_on_foot.gd` drives him).
  - **F1:** Ethan stands inside the drivers' room, having come through the man door from the yard
    landing; the room's door opens onto the floor (a capsule fits through).
  - **F2:** walked from the stair's foot up its flight, he reaches the upper floor (his feet at
    4.62 ± 0.1) within 10 s.
  - **F3:** walked from the manager's office through the fire door and down the fire escape, he
    reaches the yard (feet at 0.0 ± 0.1) within 15 s.
  - **F4:** the racking's rows stand solid between the aisles (a ray across a row is stopped).
    From the corridor's windows the floor is seen; from the floor the upper office isn't, its
    walls being solid.
  - **F5:** the van docked at door 3 and the trailers outside are unchanged (`test_compound.gd`'s
    checks still pass).
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/office/red scripts/run-test.sh test_office_block.gd 60 300`
- [ ] **Step 3: Implement.** The rooms' walls are 0.12 m stud walls (painted board), with doors as
  openings. The stair's collision is a ramp under its treads, so the driver's capsule climbs it.
  The fire escape is steel: grating treads and rails.
- [ ] **Step 4: Run it, plus `test_compound.gd`, `test_warehouses.gd`, `test_on_foot.gd`,
  `test_collision.gd` and the art check.**
- [ ] **Step 5: Commit.**

### Task 2: The crew and the escape indoors

**Files:**
- Create: `game/features/missions/the_wrong_cargo/crew.gd`.
- Modify:
  - `the_wrong_cargo.gd`: the steps, the cabinet, the catch, the retries;
  - `game/app/first_drive.gd`: `_all_guards` reaches the crew; their caught → the retry.
- Test: `game/tests/test_office_escape.gd`
- Re-pin, each in its own commit with its reason: `test_no_swap.gd` W10 (the drivers' room is
  inside), W11 (the retry is the drivers' room) and W13 (the keys are in the cabinet upstairs).

**Interfaces — Produces:**
- **`crew.gd`:**
  - `setup(ethan, ground)`, `begin()`, `reset()`;
  - `signal caught`;
  - `men`, `fight` (an encounter of four armed guards; `hears_van` false; no gun of Ethan's);
  - `func come_for_him() -> void`: the pallet's two men walk to the drivers' room's door.
- **`the_wrong_cargo.gd`:** the steps and their words (drafts):
  - WAIT IN THE DRIVERS' ROOM ("Through the man door at the warehouse's west corner.");
  - the caption and the text, as built;
  - GET OUT OF THE DRIVERS' ROOM ("Before they reach the door.");
  - GET UPSTAIRS TO THE OFFICE ("Through the racking and up the stairs. Ctrl crouches; E behind a
    man takes him down.");
  - TAKE YOUR KEYS ("The key cabinet in the manager's office.");
  - GET DOWN TO YOUR VAN ("The fire escape, then door 3. Keep clear of the yard's torches.");
  - DRIVE OUT, as built.

- [ ] **Step 1: Write the failing test** `test_office_escape.gd`, from a stage 3 save (docked at door 3).
  - **O1:** E at the hatch hands the keys in. In the drivers' room, the caption and the text come,
    then GET OUT OF THE DRIVERS' ROOM, and the pallet's two men walk to its door.
  - **O2:** out of the room before they reach it: GET UPSTAIRS TO THE OFFICE; walked up the stair:
    TAKE YOUR KEYS.
  - **O3:** E at the cabinet takes the keys: GET DOWN TO YOUR VAN. Down the fire escape, at the van
    E boards. The gate opens and driving out saves stage 4.
  - **O4:** still in the room when the two men reach its door: caught, and the escape again from the
    drivers' room, with the keys in the cabinet.
  - **O5:** seen by the corridor man on the stair: he fires (shots, his meter at attack).
  - **O6:** caught by a yard guard after the fire escape (forced, as `test_escape.gd` does): the
    escape again from the drivers' room.
  - **O7:** a stage 3 reload starts at HAND IN YOUR KEYS with the van at door 3.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it, plus `test_no_swap.gd` (re-pinned), `test_escape.gd`, `test_escape_route.gd`,
  `test_mission_two.gd`, `test_ai_stealth.gd`, `test_ai_pins.gd`, `test_chase.gd` and
  `test_crouch_strength.gd`.**
- [ ] **Step 5: Commit** (re-pins first, each in its own commit).

### Task 3: Every suite and the playthrough

- [ ] Teach `playthrough.gd` the office: the room, out, the stair, the cabinet, the fire escape, the
  van (the men held, as at the wharf).
- [ ] Run every suite into `logs/a10/office/suites` and the playthrough into
  `logs/a10/office/playthrough`. Sort the failures as before.
