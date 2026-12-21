# Rework Plan C, Part 4: Mission 4's intercept — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Last Run's night plays the intercept (spec §6.4, steps 4–9).
- Ethan answers Maya.
- He cuts through the back lots and beats a freight train over the port line, so the train holds the convoy at the coastal road's crossing.
- He blocks the one-lane stretch through the roadworks with his lights off.
- He blinds the convoy's men with his high beams, then fights them.
- He searches both cars and finds a decoy, while across the flats the plane's propeller spins up.
- Maya's code opens the service gate.

**Architecture:**
- **The world** gets three new parts, each built by `harbour_flats.gd`:
  - `port_line.gd`: the line, the tunnel's portal and the cut through the rim, the two level crossings and the yard;
  - `back_lots.gd`: the lane and its lots;
  - `roadworks.gd`: the narrow stretch.
- **The train,** `game/features/vehicles/freight_train/freight_train.gd`, is a locomotive and container flatcars built from boxes and the container yard's containers. It runs along the line and is the one writer of the crossings' warnings. Each crossing animates its own lamps, bell and arms.
- **The mission:**
  - `convoy.gd` is reworked from the tail to the race. It is the one writer of its SUVs' places.
  - A new `roadblock.gd`, built like `ambush.gd`, covers the men, the blind, the fight and the search. The blind is the mission writing the men's `sight_reach`, as the ambush's dark does. The guards' tree is unchanged.
  - `last_run.gd` runs the steps and their checkpoints.
  - The app wires the call's end, the failures and the retries.
- **Sounds** are synthesized by `tools/make_intercept_sounds.py`. They are the project's own work, so no credit is owed.

**Tech Stack:** Godot 4.7.2, GDScript, Python 3 (standard library only) for the sounds, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`:
- §6.4 steps 4–9;
- §9.2 (combat; the guards' brains);
- §9.4 (the row "Back lots, port rail crossing, the narrow stretch");
- §9.6 (checkpoints per task);
- §12 (Phase C: "Mission 4's race, train, roadblock and decoy");
- §13 ("the train blocking the convoy").

## Global Constraints

- **Writers:**
  - one writer per animated node;
  - the missions decide game state;
  - the guards' behaviour tree is unchanged, and the roadblock writes only their `sight_reach` (as `ambush.gd` does).
- **Controls:** no new controls.
  - T answers.
  - E acts.
  - L cycles low, high and off, as built.
  - Fire, aim and reload are as built.
- **Clips:** no new clips. The men climbing out is a walk from beside their doors.
- **Words:** every new line is a draft for the author (C03). The son and the father stay unnamed.
- **Protected:**
  - the shaders;
  - `project.godot`;
  - volumetric fog stays off;
  - AgX at exposure 1.3;
  - the fog materials;
  - `teach/`.
- **The rim's trees keep their places.** Any tree inside the cut is left out after its random draws, so every other tree stays where it was.
- **Performance:**
  - the train's cars are `AnimatableBody3D`s placed once a physics tick;
  - no per-frame tree searches;
  - the locomotive's headlight and two ditch lights are `SpotLight3D`s without shadows;
  - each crossing has one `OmniLight3D` for its lamps, without shadows; the lamps themselves are emissive meshes.
- **Tests:**
  - the real game loop, with key presses where the player acts;
  - logs go to `logs/a10/intercept/`;
  - each re-pin or retirement gets its own commit, with its reason.

## The layout and the timing (Claude Code's calls, drafts for the author's look)

- **The port line:**
  - single track along z = −10, with the rail top 0.2 m above the flats;
  - it starts deep in the tunnel at x 440 and comes out of a concrete portal at x 702, where the rim stands 8–9 m high;
  - from the portal to the rim's toe at x 718 it runs in a cut between 1 m retaining walls;
  - it ends at a buffer stop at x 1255;
  - the yard has a second track, 4.5 m north (z −14.5), from x 930 to 1240, with six parked flatcars.
- **The crossings:** the coastal road at x 726 (the convoy's) and the back lane at x 786 (Ethan's). Each has:
  - a mast with a crossbuck on each side;
  - two red lamps flashing alternately, about 50 times a minute;
  - a bell;
  - an arm across each approach lane, which starts down 3 s after the lamps, takes 8 s to lower, and rises in 6 s once the train's tail has cleared.

  An arm that a car drives through breaks off, as a real one does, until `restore()`.
- **The train:**
  - **Direction:** inbound to the port.
  - **Make-up:**
    - one locomotive, 21 m long, built to an SD40-2's proportions: 3.1 m wide, 4.7 m high, plain dark grey with yellow safety stripes, no railroad's name;
    - twelve 18.3 m container flatcars, each carrying one 40 ft container, by a seeded draw.
  - **Run:**
    - it moves at 13 m/s and warns each crossing 15 s before its front arrives (constant warning time);
    - from x 860 it brakes at 0.35 m/s² and stops on the main track in the yard;
    - cars stay hidden while their front is more than 30 m inside the portal.
- **The back lots:**
  - **The lane:** 6 m of asphalt, from the junction's east side (x 729.3, z 151.7) east to x 786, then north to the freight track at z −40, crossing the line at x 786.
  - **Between the lane and the coastal road:** a trailer park (x 742–778, z 0–140), two rows of parked semi-trailers (`trailer_dryvan.glb`). It hides the van from the convoy.
  - **East of the lane:** a container storage lot (x 794–836, z 20–140), stacked two and three high.
  - Fences along both lots, an open sliding gate at the lane's mouth, and a lamp post every 40 m.
- **The narrow stretch:**
  - the coastal road's east lane is closed for culvert works from z −68 to −103;
  - the open west lane runs between two rows of jersey barriers (0.81 m tall, 0.6 m at the base), a chute 3.3 m wide (x 722.7–726.0);
  - a drum taper on the east lane from z −48 to −68;
  - ROAD WORK AHEAD and ONE LANE ROAD AHEAD signs before it each way, a flashing arrow board at the taper, and amber lamps on the barriers every 9 m.
- **The race, timed from its start** (the van within 40 m of the junction once Maya's call has ended):
  - two SUVs set off north from z 95 and 117 at 10 m/s, 22 m apart;
  - the train's front starts 234 m short of the coastal crossing, so it reaches x 726 at 18 s and x 786 at 22.6 s;
  - the coastal crossing's lamps start at 3 s, and the lead SUV reaches its stop line (z −2) at about 9.7 s and stops for them;
  - driven through the back lots at about 12 m/s, the van crosses x 786 at about 21 s;
  - the train passes behind it and holds the convoy until its tail has cleared x 726 and the arms are up, about 44 s;
  - the convoy reaches the stretch at about 52 s.
- **The race's rules:**
  - **Seen:** the van within 25 m of either SUV for 2 s, as the tail had it. Also, once the convoy has crossed the line, the van's lights on within 150 m ahead of the lead.
  - **Through:** the lead SUV past z −110, unblocked.
  - **The train:** the van inside the train's body.

  Each sends him back to the junction for the race again. The words are "They saw you." / "They're through." / "The train." (drafts).
- **Blocked:**
  - the van stopped in the stretch (x 722–730, z −103 to −62);
  - the widest gap left beside it under 2.4 m;
  - its lights off.

  That saves the checkpoint (stage 2, `run/at = "roadblock"`).

## Review Focus

1. **A retry or reload mid-race:** one convoy and no train after it, every arm up and whole, the bells silent. → Task 4, R5 and R6.
2. **The van on the rails as the train comes, or driven into its side:** a crash and the race again. It is never pushed through the train or stuck in it. → Task 4, R4.
3. **The van parked facing north, or the high beams never used:** the men still come, the fight can still be won, and nothing waits forever. → Task 5, B5.
4. **Sitting in the van with the high beams on:** the men look away after 6 s and shoot, so it doesn't stall. → Task 5, B4.
5. **E at a car before the last man is down:** it does nothing, and the decoy needs both cars. → Task 6, D2.

---

### Task 1: The port line and its crossings

**Files:**
- Create: `game/features/environments/harbour_flats/port_line.gd`, `tools/make_intercept_sounds.py`, `game/features/audio/intercept/crossing_bell.wav` (and its import).
- Modify: `harbour_flats.gd`:
  - build the line;
  - `_embankment` leaves out the faces whose middle lies in the cut;
  - `plant` leaves out a tree inside the cut after its draws.
- Test: `game/tests/test_port_line.gd`

**Interfaces — Produces** (`port_line.gd`):
- **Constants:** `LINE_Z := -10.0`, `TUNNEL_FROM := 440.0`, `PORTAL_X := 702.0`, `BUFFER_X := 1255.0`, `CROSSINGS: Array[float] = [726.0, 786.0]`, `RAIL_TOP := 0.2`, `STOP_BACK := 8.0`, `CUT := Rect2(702.0, -14.0, 16.0, 8.0)`.
- `func point_at(along: float) -> Vector3`: the main track's centreline at rail-top height, `along` metres from TUNNEL_FROM.
- `func along_of(x: float) -> float`
- `func length() -> float`
- `func set_warning(index: int, on: bool) -> void`
- `func warning(index: int) -> bool`
- `func gates_down(index: int) -> bool`: every whole arm is horizontal.
- `func gates_up(index: int) -> bool`: every whole arm is upright.
- `func arms_broken(index: int) -> int`
- `func restore() -> void`: every warning off, every arm whole and up.

- [ ] **Step 1: Write the failing test** `test_port_line.gd`:
  - **L1:** the rails lie along z −10, their top 0.2 ± 0.05 m above the ground under them, from the rim's toe to the buffer stop. The cut is open: a ray down at (710, −10) lands within 0.3 m of the flats' level, while at (710, −20) it lands on the rim, over 1 m up. The portal's headwall stops a body above the opening.
  - **L2:** after `set_warning(0, true)`:
    - one lamp is lit at a time, swapping within 1.2 s;
    - the bell plays;
    - the arms start down after 3 s and are down by 11.5 s.

    After `set_warning(0, false)`, the arms are up within 6.5 s, the lamps are dark and the bell has stopped.
  - **L3:** the van driven through a lowered arm breaks it (`arms_broken(1) == 1`); `restore()` makes it whole and up.
  - **L4:** no tree stands in the cut, and the rim keeps every tree outside it, with the same count and places as before (the count pinned from a run before the change).
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/intercept/red scripts/run-test.sh test_port_line.gd 60 300`. Expected: FAIL, because there's no port line.
- [ ] **Step 3: Implement.** Write the sound script first:
  - `python3 tools/make_intercept_sounds.py` writes `crossing_bell.wav`: a 2 s loop, 22 050 Hz mono, three strikes a second, each strike decaying partials at 1.0, 2.76 and 5.40 × 880 Hz;
  - then import the new files with Godot's headless import, on the new files only.

  Rails, sleepers and ballast are meshes (sleepers as a `MultiMesh`). The portal and the walls are concrete, and their collision is on layer 1.
- [ ] **Step 4: Run it, plus `test_harbour_flats.gd`, `test_airfield.gd` (if present), `test_collision.gd` and `python3 tools/tests/check_first_drive_art.py`.** Expected: PASS, and the art check 0 failures.
- [ ] **Step 5: Commit.**

### Task 2: The freight train

**Files:**
- Create: `game/features/vehicles/freight_train/freight_train.gd`; `train_horn.wav` and `train_rumble.wav` from the same script.
- Test: `game/tests/test_freight_train.gd`

**Interfaces:**
- **Consumes:** PortLine's `point_at`, `along_of`, `set_warning`, `CROSSINGS`, `PORTAL_X`.
- **Produces:**
  - `setup(line: Node3D, wagons: int, seed: int)`, `run(front_along: float, speed: float)`, `clear()` (gone, every warning off);
  - `front_along: float`, `speed: float`, `rolling: bool`, `cars: Array[Node3D]`;
  - `func tail_along() -> float`;
  - `func occupies(at: Vector3, margin: float) -> bool`: `at` lies within the train's length along the line and within 1.6 m + `margin` of its centreline;
  - **Constants:** `LOCO_LENGTH := 21.0`, `CAR_LENGTH := 18.3`, `CRUISE := 13.0`, `BRAKE_FROM_X := 860.0`, `DECEL := 0.35`, `WARN_AHEAD := 15.0`, `PORTAL_HIDE := 30.0`.

- [ ] **Step 1: Write the failing test** `test_freight_train.gd` (the app's world loaded):
  - **T1:** after `run(line.along_of(600), 13)`, its front has advanced 52 ± 1 m in 4 s. Every car stands on the rails: its middle within 0.1 m of the line, its floor at the rail top. Cars more than 30 m inside the portal are hidden, and the ones outside it are shown.
  - **T2:**
    - crossing 0 starts warning 15 ± 0.5 s before the front reaches it;
    - its arms are down at least 5 s before the front arrives;
    - they are up within 7 s of the tail passing.
  - **T3:**
    - `occupies(crossing 0's middle, 0)` is true while a car spans it and false 1 s after the tail has passed;
    - the van driven at 8 m/s into a passing car's side doesn't go through it: its middle never crosses the line's centreline.
  - **T4:** it stops on the main track with its front at x 1100 ± 15 and its tail past x 806, `rolling` false and every warning off.
- [ ] **Step 2: Run it and see it fail.** Expected: FAIL, because there's no train.
- [ ] **Step 3: Implement.**
  - **The locomotive:**
    - built from boxes: frame and walkways at 1.6 m, the long hood, a cab with windows, the short nose, two three-axle trucks with wheels, a fuel tank, handrails, a horn;
    - the number "4127" on its number boards;
    - a headlight (`SpotLight3D`, 120 m) and two ditch lights (40 m), with emissive lenses.
  - **The flatcars:** a deck at 1.1 m and a container from `containers.glb`, the container yard's (`Container40` or `Container40HC`).
  - **Sounds:**
    - the rumble loops from the locomotive (3D);
    - the horn sounds long, long, short, long, played once, starting 15 s before its first crossing;
    - the script synthesizes both: the horn as a five-chime chord, D#4 F#4 G#4 B4 D#5, with reedy harmonics; the rumble as a 2-stroke diesel's low drone with rolling noise.
- [ ] **Step 4: Run it, plus `test_port_line.gd`.** Expected: PASS.
- [ ] **Step 5: Commit.**

### Task 3: The back lots and the roadworks

**Files:**
- Create: `game/features/environments/harbour_flats/back_lots.gd`, `roadworks.gd`.
- Modify: `harbour_flats.gd` (build both).
- Test: `game/tests/test_back_lots.gd`

**Interfaces — Produces:**
- `BackLots.LANE: Array[Vector3] = [Vector3(729.3, 0.0, 151.7), Vector3(786.0, 0.0, 151.7), Vector3(786.0, 0.0, -40.0)]`, `BackLots.LANE_HALF := 3.0`.
- `Roadworks.CHUTE := Rect2(722.7, -103.0, 3.3, 35.0)`, `Roadworks.STRETCH := Rect2(722.0, -103.0, 8.0, 41.0)`.
- `func passable_width(van: Node3D) -> float`: the widest gap a car could pass the van through at its place in the stretch, measured from the road's edges or the chute's barriers to the van's footprint (2.0 × 5.53 m); INF when the van's middle is outside STRETCH.

- [ ] **Step 1: Write the failing test** `test_back_lots.gd`:
  - **W1:** the lane can be driven.
    - Every 4 m along it, a ray down lands on asphalt at the flats' level.
    - A box cast 0.3–2.5 m up finds nothing solid in it.
    - From (726, 1.5, z) to (786, 1.5, z), every 10 m for z 20–130, a ray is stopped by the trailer park.
  - **W2:**
    - the chute is 3.3 ± 0.05 m wide at 0.3 m up;
    - its barriers stop a car body;
    - the taper's drums don't.
  - **W3:** `passable_width`:
    - the van stopped across the taper, heading east: under 1.0;
    - in the chute, heading south: under 1.4;
    - along the east lane in the taper, heading north: over 3.5;
    - outside the stretch: INF.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.** The stacks use `container_yard.gd`'s `stack`, as the waterfront does. The trailers are `trailer_dryvan.glb`, and the gate is `sliding_gate.gd`, left open.
- [ ] **Step 4: Run it, plus `test_port_line.gd`, `test_hidden_suv.gd`, `test_collision.gd` and the art check.**
- [ ] **Step 5: Commit.**

### Task 4: Answer Maya, and the race

**Files:**
- Modify:
  - `last_run.gd`: stage 2's steps;
  - `convoy.gd`: the race;
  - `game/app/first_drive.gd`: the call's end, the failures and the retries.
- Test: `game/tests/test_race.gd`
- Retire: `game/tests/test_convoy.gd`, in its own commit, because the design replaces the tail with the intercept (§6.4, "the tail becomes an intercept"). Drop it from the suite list.

**Interfaces:**
- **Consumes:** Tasks 1–3.
- **Produces:**
  - **`last_run.gd`:**
    - `signal intercept_failed(words: String)`;
    - `func retry_race() -> void`;
    - `func call_ended() -> void`, the app's call when a call ends;
    - `var port_line: Node3D`, `var train: Node3D`, `var roadworks: Node3D`;
    - stories `"call"`, `"to_lots"`, `"race"`;
    - titles:
      - ANSWER MAYA ("T answers.");
      - CUT THEM OFF ("Straight over at the junction into the back lots, and over the port line before the freight.");
      - BLOCK THE ROAD ("Back into the one-lane stretch through the roadworks, facing the way they'll come. Lights off (L).").
  - **`convoy.gd`:**
    - `start_race()`, `stop()`, `suvs`;
    - `signal failed(words: String)`;
    - `var blocker: Callable`: the mission's test of whether the van blocks the stretch;
    - `var stopped_short: bool`;
    - `func arrive(from_z: float) -> void`: both SUVs coming north from `from_z`, for the roadblock;
    - **Constants:** `SPEED := 10.0`, `GAP := 22.0`, `ACCEL := 2.5`, `BRAKE := 5.0`, `STOP_SHORT := 12.0`, `STOP_GAP := 8.0`, `THROUGH_Z := -110.0`, `LIGHTS_SEEN := 150.0`, `TOO_CLOSE := 25.0`, `SPOTTED_AFTER := 2.0`.
    - The SUVs still stand hidden at (726, 95) and (726, 117) until the race (`test_hidden_suv.gd`).

- [ ] **Step 1: Write the failing test** `test_race.gd`. Each check starts from a stage 2 save, as the tail's test did.
  - **R1:**
    - at the night's start the phone rings MAYA and T answers it;
    - her lines play;
    - ANSWER MAYA becomes CUT THEM OFF when the call ends;
    - no SUV is shown and no train runs before then.
  - **R2:** the van driven on a rail through the back lots at 13 m/s from 40 m short of the junction.
    - It crosses x 786 before the train's front.
    - The train passes x 786 behind it.
    - The convoy stands at the coastal crossing, its lead at z −2 ± 1.5, with the lamps flashing. While a car spans x 726, the lead is south of the line.
    - BLOCK THE ROAD.
  - **R3:** driven the same way at 8 m/s, the train is at x 786 first and the van stops short. The convoy passes the stretch: "They're through." and the race again from the junction.
  - **R4:** the van stopped on the back crossing as the train comes: "The train." and the race again. The van is never inside the train's body for more than one tick.
  - **R5:** the van following up the coastal road within 25 m for 2 s: "They saw you." and the race again. After that retry:
    - two SUVs only;
    - no train;
    - every arm up and whole;
    - the bells silent.
  - **R6:** back to the title and Continue in the middle of the race:
    - the night's start again (stage 2, the phone ringing);
    - no SUV shown, no train;
    - every arm up.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
  - The reconciliation's end and a stage 2 load both lead to story `"call"`, and `call_now(MAYA_ROUTE)` follows 3 s later.
  - `MAYA_TIMING` gives way to `MAYA_ROUTE` (drafts: the route, the freight due on the port line, the service gate's code, "When you have her, bring her there.").
  - `convoy.gd` drives each SUV by its distance along the coastal road with its own speed (`place` each tick), stops at the stop line while the crossing warns or isn't up, and goes when the arms are up.
- [ ] **Step 4: Run it, plus `test_last_run.gd`, `test_rescue.gd`, `test_hidden_suv.gd`, `test_suv_place.gd` and `test_four_missions.gd`.** Re-pin what the design moves, each in its own commit.
- [ ] **Step 5: Commit** (the retirement first, its own commit).

### Task 5: The roadblock and the fight

**Files:**
- Create: `game/features/missions/last_run/roadblock.gd`.
- Modify: `last_run.gd`, `convoy.gd`, `first_drive.gd` (caught → retry).
- Test: `game/tests/test_roadblock.gd`

**Interfaces — Produces:**
- **`roadblock.gd`:**
  - `setup(van, ethan, field, convoy, gun)`, `begin()`, `retry()`, `reset()`;
  - `phase` (`"waiting"`, `"out"`, `"fight"`, `"search"`, `"decoy"`);
  - `signal caught`;
  - `fight`: an encounter built once with `build_at`; each man is set up again at each arrival;
  - **Constants:** `DAZZLE_REACH := 60.0`, `DAZZLE_HALF_ANGLE := deg_to_rad(25.0)`, `DAZZLE_FACING := deg_to_rad(75.0)`, `DAZZLED_SIGHT := 1.0`, `RECOVER := 3.0`, `LOOK_AWAY := 6.0`, `STAY_IN_VAN := 8.0`, `OUT_AFTER := 1.0`.
- **`last_run.gd`:**
  - `func retry_roadblock() -> void`;
  - titles:
    - WAIT ("Lights off. Let them come.");
    - BLIND THEM ("High beams (L) as they climb out.");
    - FIGHT ("Out of the van (E). Right mouse aims, left mouse fires, R reloads.");
  - the checkpoint: stage 2 with `run/at = "roadblock"`.

- [ ] **Step 1: Write the failing test** `test_roadblock.gd`.
  - **B1:** the van stopped in the chute facing south with its lights off:
    - the checkpoint is saved with `at = "roadblock"`, and the title is WAIT;
    - the convoy comes, its lead stopping 12 ± 1.5 m short of the van and the second 8 m behind it;
    - 1 s after that, four men are out and walking to their posts: BLIND THEM.
  - **B2:** high beams on:
    - the men in the glare have `sight_reach` ≤ 1.0, and their meters don't rise while Ethan gets out and stands 3 m from the van;
    - 3 s after the beams go off, they see 25 m again.
  - **B3:** each man shot through the real fire input, as `test_ambush.gd` does. With every man down: SEARCH THE CARS.
  - **B4:** sitting in the van with the high beams on, he is caught within STAY_IN_VAN + LOOK_AWAY + 2 s. The retry gives:
    - the van back in the chute facing south, its lights off;
    - full health;
    - the convoy coming again, its men in the cars;
    - "They got you. Again at the roadworks." (draft).
  - **B5:** the van facing north and the beams never used. Within 30 s of WAIT the men are out, and on foot he is seen and fired on, so nothing stalls.
  - **B6:** a reload at the roadblock's checkpoint:
    - the van in the chute facing south, its lights off;
    - the convoy coming;
    - WAIT.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.**
  - A man is dazzled when all of these hold: the van's headlights and high beams are on; he is within DAZZLE_REACH in front of the van and within DAZZLE_HALF_ANGLE of its axis; and he faces it within DAZZLE_FACING.
  - Lit continuously for LOOK_AWAY, he looks away and sees again.
  - The van's lights on while the convoy is still moving within LIGHTS_SEEN: "They saw your lights." and the roadblock again.
  - The van no longer blocking when the convoy reaches it: "They're through." and the roadblock again.
- [ ] **Step 4: Run it, plus `test_race.gd`, `test_ambush.gd`, `test_hangar.gd` and `test_last_run.gd`.**
- [ ] **Step 5: Commit.**

### Task 6: The decoy and the service gate

**Files:**
- Modify:
  - `roadblock.gd`: the search;
  - `last_run.gd`: the decoy, the gate, stage 3 without Maya;
  - `airfield.gd`: `func start_engine() -> void` and `var engine_running` (the PC-12's beacon and navigation lights on, a propeller disc at its nose turning up over 6 s, and the whine).
- Create: `prop_whine.wav` (the script).
- Test: `game/tests/test_decoy.gd`
- Re-pin: `test_maya_gun_lines.gd`, in its own commit, because the gate talk goes and Maya is not at the gate before the hangar (§6.4 steps 9–10, §7.3 "the service gate").

**Interfaces — Produces:**
- titles:
  - SEARCH THE CARS ("Their boots, on foot (E).");
  - THE SERVICE GATE ("Back to the freight track, east to the airfield's south side. Her code: two, four, one, seven.");
- `func searched() -> int` on the roadblock;
- the pages `LEAD_CAR` and `SECOND_CAR` (drafts: cash in the first, passports in the second, no Lily in either);
- Maya's text `MAYA_HANGAR` (draft: the hangar office, three men, leave the van at the gate).

- [ ] **Step 1: Write the failing test** `test_decoy.gd`.
  - **D1:** every man down: SEARCH THE CARS. E at the lead car's tailgate shows a page whose text includes "CASH", and at the second car's, one whose text includes "PASSPORTS". Each car shows its page once.
  - **D2:** E at a car while any man is up shows no page.
  - **D3:** both cars searched:
    - Ethan's line;
    - the plane's `engine_running` true, with its propeller turning within 6 s;
    - Maya's text, from MAYA, includes "hangar";
    - THE SERVICE GATE.
  - **D4:** E at the gate keys the code:
    - the gate opens and stage 3 is saved;
    - GET INTO THE HANGAR follows at once, with no Maya at the gate;
    - once Lily is found (stage 4), Maya stands by her car at the gate.
  - **D5:** an old stage 3 save continues to GET INTO THE HANGAR, with no Maya at the gate.
- [ ] **Step 2: Run it and see it fail.**
- [ ] **Step 3: Implement.** The propeller disc's place is measured from the model's nose (the model is one merged mesh, with no propeller node of its own).
- [ ] **Step 4: Run it, plus `test_hangar.gd`, `test_rescue.gd`, `test_standoff.gd`, `test_adrians_suv.gd` and `test_last_run.gd`.** Re-pin `test_maya_gun_lines.gd` in its own commit.
- [ ] **Step 5: Commit.**

### Task 7: Every suite and the playthrough

- [ ] Teach `playthrough.gd` the night:
  - answer the call;
  - take the back lots on a rail;
  - back into the chute, lights off;
  - high beams, then out and fight;
  - search both cars;
  - drive to the gate and key the code.
- [ ] Run every suite into `logs/a10/intercept/suites` and the playthrough into `logs/a10/intercept/playthrough`. Sort the failures as before.
