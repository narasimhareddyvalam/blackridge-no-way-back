# Props and Animations Made for the Game: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the airfield's windsock, a channel buoy and traffic cones in our own Blender script, write their two clips with our own script, place them on the harbour flats, test them, and list them, with the parts our code builds, in `ASSETS.md`.

**Architecture:**
- One Blender script, `tools/art/build_harbour_props.py`, builds the three GLBs face by face, as `build_farm.py` builds the barn.
- One Python script, `tools/art/make_harbour_clips.py`, writes the two `AnimationLibrary` resources, as `make_pistol_reload_clip.py` writes the reload.
- Each prop's builder (`airfield.gd`, `harbour_flats.gd`, `waterfront.gd`) instances the GLB under a holder node it places once.
- For the windsock and the buoy, the builder also adds an `AnimationPlayer` that loads the clip and plays it, as `navigation_display.gd` does for the phone ring. That player is the only writer of the prop's moving nodes.
- One new suite, `game/tests/test_made_props.gd`, checks all three props.

**Tech Stack:**
- Godot 4.7.2 and GDScript, with headless SceneTree tests;
- Blender (`/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup`) with `bpy`;
- Python 3 for the clip writer and `tools/tests/check_assets.py`.

**Spec:** `docs/superpowers/specs/2026-12-18-made-props-design.md`

## Global Constraints

**Protected:**
- Never create, edit, rename or delete anything in `game/shaders/`, `game/effects/` or `teach/`, or the five existing clip files in `game/animations/` (`ethan_pistol.tres`, `ethan_rifle.tres`, `ethan_shock.tres`, `phone_ring.tres`, `pistol_reload.tres`).
- Clips are resources in `game/animations/`, written by `tools/art/make_harbour_clips.py`. They are never built in code at run time.
- Exactly one writer per animated node. Each prop's `AnimationPlayer` writes its moving parts, and the builder sets only the holder's transform, once.

**Code style:**
- Godot 4.7.2 names throughout.
- GDScript uses tabs, lines under 100 characters, `##` doc comments above declarations and no inline comments (AGENTS.md).
- No game script may contain the literal strings `"_player"`, `RingPlayer`, `ring_player`, `RingIcon` or `ring_icon` (`test_animation_structure.gd` S6, S7).

**Models and files:**
- The models carry colours only, no textures. A model's material colour goes on the Principled BSDF's inputs, found by type, never by name.
- Files under `game/` are lowercase snake_case (`check_names.py`).

**Process:**
- Work on `develop`.
- Commit messages end with "(agent)" and carry no Co-Authored-By trailer.
- A test changed for a reason gets its own commit stating that reason.
- Logs go under `logs/a10/props/`, and no earlier log is overwritten.
- No windowed Godot run. Before a test loads a new GLB, run the headless import: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --import`.
- Commit the new `.import` and `.uid` sidecars Godot writes.

**Run commands:**
- A test: `LOG_DIR=logs/a10/props scripts/run-test.sh <test>.gd 60 300`
- Blender: `/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 --python <script> [-- args]`

## Review Focus

1. **The loop seam.** Each clip must close on itself, so the pose at `length` equals the pose at 0 and nothing jumps once a loop. The tests are P2 and P6.
2. **The missions' playthroughs.** The new parts must not change them:
   - the buoy and the cones have no collider;
   - the windsock's mast collider stands 15 m from the runway edge, away from every path.
   The new test P7 checks the cones' colliders. The full suite in Task 5 covers `test_last_run.gd`, `test_hangar.gd` and `test_airfield.gd`; `playthrough.gd` is not in `scripts/tests.txt` and runs on its own (corrected 2026-12-18 on review).
3. **The flash at any frame rate.** The buoy's lamp and lens must come on and go off together, for 0.4 s in every 4 s. P6 checks this by seeking, not by waiting on frames.
4. **The scene loading on a clean clone.** Every new GLB is imported and its `.import` file committed, so `Failed loading resource` never appears (`scripts/run-test.sh` fails on it). The task steps cover it with an import before each first load and with Task 5's full suite.
5. **The beacons as charted.** After the swap, a ship coming in from the east has the red pile beacon on its right. P5 checks it.

---

### Task 1: The parts our code builds, in ASSETS.md

**Files:**
- Modify: `tools/tests/check_assets.py`: a row whose path ends in `.gd` must name a script that builds meshes.
- Modify: `ASSETS.md`: new section `## 12 Parts the game's scripts build`, and one sentence for it in "In words".

**Interfaces:**
- Produces: the regex `BUILDS = re.compile(r'MeshInstance3D|MultiMesh|ArrayMesh|SurfaceTool|ImmediateMesh|Build\.\w+\(')`, used by the check on every `.gd` row.

- [ ] **Step 1: List the scripts.** Run `git grep -l -E 'MeshInstance3D|MultiMesh|ArrayMesh|SurfaceTool|ImmediateMesh|Build\.[a-z_]+\(' -- 'game/*.gd' ':!game/tests/*' ':!game/experiments/*' > logs/a10/props/built_in_code.txt`. Also find one game script that matches none of these patterns (`git grep -L …`), for Step 2.
- [ ] **Step 2: Write the failing check.** In `check_assets.py`, for every row path ending in `.gd`, check that the script exists (already checked) and that its source matches `BUILDS`. The message is `ASSETS.md:<n>: <path> builds no meshes`. Add a temporary row naming the non-matching script from Step 1.
- [ ] **Step 3: Watch it fail.** Run `python3 -I tools/tests/check_assets.py`. Expected: `FAIL: ASSETS.md:<n>: game/features/<that script> builds no meshes`, exit 1.
- [ ] **Step 4: Write the section.**
  - Remove the temporary row.
  - Add section 12: a table headed `| Script | What it builds | Origin |`, with one row per script from Step 1. Each row gives the path (under `game/features/` unless it starts `game/`), what the script builds in at most 15 words taken from its header comment, and `Made`.
  - Above the table, one sentence: these parts are drawn by code at run time, so they are counted here and not as files in the summary.
  - Add one sentence to "In words" giving the number of scripts.
- [ ] **Step 5: Watch it pass.**
  - Run `python3 -I tools/tests/check_assets.py`. Expected: `ASSETS RESULT: 1004 assets checked, 0 failures`, with the summary unchanged.
  - Run `python3 -I tools/tests/check_names.py`. Expected: 0 failures.
- [ ] **Step 6: Commit.** `git add tools/tests/check_assets.py ASSETS.md logs/a10/props/built_in_code.txt && git commit -m "ASSETS.md: the parts the game's scripts build at run time, each script checked to exist and build meshes (agent)"`

### Task 2: The windsock

**Files:**
- Create:
  - `game/tests/test_made_props.gd` (the suite; P1–P3 here);
  - `tools/art/build_harbour_props.py` (the windsock here);
  - `tools/art/make_harbour_clips.py` ("fly" here);
  - `tools/art/render_prop_still.py`;
  - `game/features/environments/harbour_flats/art/windsock/windsock.glb`;
  - `game/animations/windsock_fly.tres`;
  - `logs/a10/props/windsock.png`.
- Modify:
  - `scripts/tests.txt` (add `test_made_props.gd:60`);
  - `game/features/environments/harbour_flats/airfield.gd` (`_windsock`, and its call at `:124`);
  - `ASSETS.md`;
  - `game/features/environments/harbour_flats/art/ATTRIBUTION.md`.

**Interfaces:**
- Produces:
  - **The airfield's `windsock: Node3D`** (the name kept for `test_airfield` F2): a holder at `WINDSOCK + Vector3.UP * TOP` = (1060, −0.1, −274). It holds:
    - `Model`, the GLB instance;
    - under `Model`, an `AnimationPlayer` named `SockAnimation`, playing `"fly"`.
  - **The GLB's nodes:**
    - `WindsockMast`, `WindsockLights` and `WindsockSwivel` at the top level;
    - `WindsockSock1` under the swivel, and `WindsockSock2` to `WindsockSock5`, each under the one before;
    - each segment's origin at its throat-end ring, the sock running along +x.
  - **The clip library `res://animations/windsock_fly.tres`:**
    - library `""` holding the clip `"fly"`: length 6.0 s, `loop_mode = 1`;
    - six `rotation` value tracks, on `WindsockSwivel` and on `WindsockSwivel/WindsockSock1` to `…/WindsockSock5`;
    - a key every 1/15 s, cubic (`interp = 2`).
  - **`make_harbour_clips.py`:** `track(index: int, path: str, times: list, values: list, interp: int, update: int) -> str`, `windsock_fly() -> str` and `main()`.
  - **`render_prop_still.py`:** arguments `-- <glb> <png> [water]`.
  - **`build_harbour_props.py`:** `windsock(collection)` and `export(collection, folder, name)`.
- **Real sizes** (FAA AC 150/5345-27, L-807 size 2; each number is confirmed against the research report and the report's URL cited in the script's docstring):
  - the sock: 3.66 m long, 0.91 m throat, 0.46 m tail, in five segments of 0.732 m;
  - aviation orange: sRGB (0.93, 0.33, 0.06), roughness 0.85;
  - the swivel 5.5 m up;
  - four floodlights on a ring 0.6 m above the swivel, and a red obstruction lamp at the top.
- **The motion, exactly** (ω = 2π/6, degrees turned to radians, t in seconds):
  - `WindsockSwivel`: rotation.y = 5·sin(ωt) + 2·sin(2ωt + 0.9); rotation.z = 1.0·sin(3ωt + 0.4).
  - `WindsockSock{k}`, for k = 1 to 5: rotation.y = A_k·sin(9ωt − 0.9k), and rotation.z = −0.5 + B_k·sin(9ωt − 0.9k + 1.3), where A = (1.0, 2.0, 3.0, 4.5, 6.0) and B = (0.5, 1.0, 1.5, 2.0, 2.5).

- [ ] **Step 1: Write the failing suite.** Create `game/tests/test_made_props.gd` on `test_airfield.gd`'s harness: `extends SceneTree`, `_check`, a 200 s timeout, and `_finish` printing `MADE PROPS RESULT: %d/%d passed; %d failed`. It loads `res://app/first_drive.tscn` and reads `IndustrialLoop` → `harbour_flats` → `airfield`.
  - **P1, the made windsock:** the holder's `Model.scene_file_path` is `res://features/environments/harbour_flats/art/windsock/windsock.glb`. The holder's position is within 0.01 of (1060, −0.1, −274). The five segments' AABB lengths along x sum to 3.66 ± 0.03, `WindsockSock1`'s AABB size in y and z is 0.91 ± 0.02, and `WindsockSwivel.position.y` is between 4.5 and 6.5.
  - **P2, its own looping clip:**
    - `SockAnimation.is_playing()` is true, its `current_animation` is `"fly"`, and its library `""` has `resource_path == "res://animations/windsock_fly.tres"`;
    - `loop_mode == Animation.LOOP_LINEAR`, there are exactly the six track paths above, and for every track `value_track_interpolate(i, 0.0)` is within 0.001 of `value_track_interpolate(i, length)`;
    - no game script outside `game/tests/` contains `WindsockSock` or `WindsockSwivel`.
  - **P3, a cone flying in a storm.** Sample with `seek(t, true)` every 0.05 s over 6 s:
    - the swivel's yaw half-range is between 3° and 10°;
    - `WindsockSock5`'s yaw range is greater than `WindsockSock1`'s;
    - the tail's end is never more than 0.6 m below the throat's centre.
  - Add `test_made_props.gd:60` to `scripts/tests.txt`.
- [ ] **Step 2: Watch it fail.** `LOG_DIR=logs/a10/props/task2_red scripts/run-test.sh test_made_props.gd 60 300`. Expected: `FAIL: P1` (no `Model`), `FAIL: P2`, `FAIL: P3`, exit 1. No `SCRIPT ERROR`: the checks guard against null.
- [ ] **Step 3: Build the model.** Write `build_harbour_props.py` with the farm's `material`/`Mesh` pattern and the windsock as specified:
  - a hinged galvanised mast 0.1 m across on a concrete pad 0.6 m square;
  - the swivel bearing;
  - the throat ring and the hoops;
  - the five tapered segments, orange;
  - the floodlights with their emissive white lenses, and the red emissive obstruction lamp.
  Export with `export_animations=False, export_lights=False, export_yup=True` to `art/windsock/windsock.glb`, and print the face count. Then run the import.
- [ ] **Step 4: Write the clip.** In `make_harbour_clips.py`, `windsock_fly()` keys the motion above. Run `python3 -I tools/art/make_harbour_clips.py`. Expected: `game/animations/windsock_fly.tres: 'fly', 6 s, 6 tracks`.
- [ ] **Step 5: Place it.** In `airfield.gd`:
  - add the constants `WINDSOCK_MODEL = preload("art/windsock/windsock.glb")` and `WINDSOCK_CLIPS = preload("res://animations/windsock_fly.tres")`;
  - `_windsock() -> void` builds the holder and `Model`, adds `SockAnimation` with the library, and calls `play("fly")` once it is in the tree;
  - add a white `SpotLight3D` above the sock, pointing down (energy 2.0, range 4.0 m, angle 55°), in place of the old `OmniLight3D`;
  - add a `CylinderShape3D` the mast's height, radius 0.06, to `_body`;
  - the call at `:124` becomes `_windsock()`.
- [ ] **Step 6: Watch it pass.** Run the import, then `LOG_DIR=logs/a10/props/task2 scripts/run-test.sh test_made_props.gd 60 300` and `… test_airfield.gd 60 300`. Expected: `MADE PROPS RESULT: 3/3 passed`, `AIRFIELD RESULT: …; 0 failed`, and no `SCRIPT ERROR`.
- [ ] **Step 7: The still.** Run `render_prop_still.py -- game/features/environments/harbour_flats/art/windsock/windsock.glb logs/a10/props/windsock.png`. The still is a 3/4 view, 1280 × 800, with a ground plane, a 1.8 m grey post for scale and sun and sky. Look at it, and fix anything that looks unlike the photos.
- [ ] **Step 8: Record it.**
  - `ASSETS.md`:
    - the GLB as a Made row in section 5, built by `tools/art/build_harbour_props.py`;
    - the clip as a Made row in section 2, written by `tools/art/make_harbour_clips.py`;
    - the summary's Made row recounted: Models 21, Clip libraries 4, All files 168.
  - `harbour_flats/art/ATTRIBUTION.md`: a section "Made for this game (2026-12-18)", in the house entry's form, with the author's words.
  - Run `check_assets.py` and `check_names.py`. Expected: 0 failures each.
- [ ] **Step 9: Commit.** Add the suite, `scripts/tests.txt`, the three tools, the GLB and its `.import`, the clip, `airfield.gd`, the `.uid` files, `ASSETS.md`, `ATTRIBUTION.md`, the still and the logs: `git commit -m "The airfield's windsock made for the game: an FAA L-807 wind cone built in Blender and its flying clip, tested in the new test_made_props.gd (agent)"`

### Task 3: The channel buoy, and the mouth beacons as charted

**Files:**
- Modify:
  - `game/tests/test_made_props.gd` (P4–P6);
  - `tools/art/build_harbour_props.py` (+ `buoy`);
  - `tools/art/make_harbour_clips.py` (+ `buoy_ride`);
  - `game/features/environments/harbour_flats/harbour_flats.gd` (`BEACONS` swapped, `_channel_buoy`, `channel_buoy`);
  - `ASSETS.md`, `ATTRIBUTION.md`.
- Create:
  - `art/channel_buoy/channel_buoy.glb`;
  - `game/animations/channel_buoy_ride.tres`;
  - `logs/a10/props/channel_buoy.png`.

**Interfaces:**
- Consumes: `track()`, `export()` and `render_prop_still.py` from Task 2.
- Produces:
  - **harbour_flats.gd:** `const BUOY_AT := Vector3(1045.0, SEA_LEVEL, 250.0)`, `const BUOY_PHASE := 1.3` and `var channel_buoy: Node3D`. The holder holds:
    - `Model`, the GLB instance;
    - an `OmniLight3D` named `BuoyLamp` under `Model/BuoyBody`, at the focal height: green `Color(0.1, 1.0, 0.3)`, range 12 m, energy 0;
    - an `AnimationPlayer` named `BuoyAnimation` under `Model`, playing `"ride"` from `BUOY_PHASE` s.
  - **The GLB's nodes:** `BuoyBody` (an empty at the waterline, on the hull's axis), with the meshes `BuoyHull`, `BuoyTower`, `BuoyNumber`, `BuoyReflector`, `BuoyLantern`, `BuoyLens`, `BuoyLensLit` and `BuoyCounterweight` under it.
  - **The clip library `res://animations/channel_buoy_ride.tres`:**
    - the clip `"ride"`: length 8.0 s, `loop_mode = 1`;
    - tracks `BuoyBody:position` and `BuoyBody:rotation` (a key every 1/15 s, cubic);
    - tracks `BuoyBody/BuoyLensLit:visible` and `BuoyBody/BuoyLamp:light_energy` (discrete, `update = 1`, keys at 0, 0.4, 4.0 and 4.4 s: on 2.0, off 0).
- **Real sizes** (USCG 5x11 lighted buoy, confirmed against the research report):
  - a hull 1.52 m across;
  - the focal plane 2.44 m (8 ft) above the waterline, a 3.27 m overall length without the lantern, a 1.14 m draft (corrected from 3.35 m by the USCG's table: "5x11" is diameter by length);
  - green sRGB (0.05, 0.42, 0.18);
  - a white block figure "3" on two panels;
  - a lattice tower, a radar reflector and an LED lantern;
  - a counterweight tube under the hull;
  - the flash "Fl G 4s", 0.4 s.
- **The motion, exactly** (ω = 2π/8):
  - position.y = 0.10·sin(2ωt) + 0.04·sin(3ωt + 1.1);
  - rotation.x = 3.5°·sin(2ωt + π/2);
  - rotation.z = 2.5°·sin(3ωt + 2.0);
  - rotation.y = 4°·sin(ωt).

- [ ] **Step 1: Write the failing checks.** Add these to the suite:
  - **P4, the made buoy, afloat on the channel's green side:**
    - `Model.scene_file_path` is `…/art/channel_buoy/channel_buoy.glb`;
    - the holder's position is within 0.01 of `BUOY_AT`, and its x is at least 20 m past `QUAY_X` (1000);
    - `BuoyHull`'s AABB is 1.52 ± 0.05 across in x and z;
    - `BuoyLensLit`'s AABB centre is 2.44 ± 0.10 above `BuoyBody` at rest;
    - the holder's z is on the green beacon's side of z = 210.
  - **P5, the mouth beacons as charted:** the beacon whose `light_color.r > light_color.g` has the smaller z of the two in `flats.get("_beacons")`. That is red on the right of a ship heading −x.
  - **P6, its own looping clip:**
    - the `BuoyAnimation` player is playing `"ride"` from `res://animations/channel_buoy_ride.tres`, LOOP_LINEAR, 8.0 s;
    - the motion tracks match at 0 and at `length` within 0.001.
    Then sample with `seek(t, true)` every 0.05 s over 8 s:
    - the heave's range is between 0.1 and 0.6 m;
    - |rotation.x| and |rotation.z| stay at or under 8°;
    - the lamp is lit (energy > 0) on exactly 16 samples, and the lens shows on the same samples.
- [ ] **Step 2: Watch it fail.** `LOG_DIR=logs/a10/props/task3_red scripts/run-test.sh test_made_props.gd 60 300`. Expected: P1–P3 pass; P4, P5 and P6 FAIL; exit 1. P5 failing shows the beacons stand swapped today. The check is new, not a changed test, so it is committed with its fix in Step 7, and develop never holds a red suite.
- [ ] **Step 3: Build the model and write the clip.** Add `buoy(collection)` to `build_harbour_props.py` and `buoy_ride()` to `make_harbour_clips.py`, as specified. Run both, then the import.
- [ ] **Step 4: Place it and swap the beacons.** In `harbour_flats.gd`:
  - `BEACONS` becomes red at (1085, 0, 170) and green at (1085, 0, 250); the comment above it stands;
  - `_channel_buoy() -> void` is called after `_beacon_piles` and builds the holder, `Model`, `BuoyLamp` and `BuoyAnimation`, then `play("ride")` and `seek(BUOY_PHASE)`;
  - nothing gets a collider.
- [ ] **Step 5: Watch it pass.** `LOG_DIR=logs/a10/props/task3 scripts/run-test.sh test_made_props.gd 60 300` and `… test_harbour_flats.gd 60 300`. Expected: `6/6 passed`, and test_harbour_flats with 0 failed.
- [ ] **Step 6: The still and the record.**
  - Run `render_prop_still.py -- …/channel_buoy.glb logs/a10/props/channel_buoy.png water`, then look at it.
  - In `ASSETS.md`, add the GLB and clip rows and recount Made: Models 22, Clip libraries 5, All files 170.
  - Add the buoy to `ATTRIBUTION.md`'s section.
  - Run `check_assets.py` and `check_names.py`. Expected: 0 failures.
- [ ] **Step 7: Commit.** `git commit -m "The harbour's channel buoy made for the game (a USCG 5x11 lighted buoy, Fl G 4s) and its riding clip; the mouth's pile beacons swapped to red right returning (agent)"`

### Task 4: The traffic cones round the crane

**Files:**
- Modify:
  - `game/tests/test_made_props.gd` (P7);
  - `tools/art/build_harbour_props.py` (+ `traffic_cone`);
  - `game/features/environments/harbour_flats/waterfront.gd` (`_cordon`, `cones`);
  - `ASSETS.md`, `ATTRIBUTION.md`.
- Create:
  - `art/traffic_cone/traffic_cone.glb`;
  - `logs/a10/props/traffic_cone.png`.

**Interfaces:**
- **waterfront.gd:**
  - `const CONE = preload("art/traffic_cone/traffic_cone.glb")`;
  - `const CORDON := Rect2(975.5, 255.5, 14.7, 13.0)`: 2 m outside the crane's collision base (977.5–986.5, 257.5–266.5) and its machinery house's east end (988.2);
  - `const CORDON_TURNS: Array[float] = [0.3, 1.1, 2.4, 0.7, 1.9, 2.8, 0.2, 1.4]`;
  - `var cones: Array[Node3D]`.
  - Eight cones, at CORDON's corners and the middles of its sides, each at y = `SLAB_TOP`.
- **The GLB:** one mesh, `TrafficCone`, with the materials `ConeOrange`, `ConeCollar` and `ConeBase`. Its origin is at the bottom of the base.
- **Real sizes** (MUTCD, confirmed against the research report):
  - 0.711 m overall;
  - a black base 0.356 m square and 0.035 m thick;
  - the body 0.27 m across at the base, with a 0.05 m opening at the top;
  - a 0.152 m white band whose top is 0.089 m below the top of the cone, then a 0.102 m band starting 0.051 m below the first band;
  - fluorescent orange sRGB (0.98, 0.40, 0.05), roughness 0.5;
  - the collars white sRGB (0.92, 0.92, 0.9), roughness 0.3.

- [ ] **Step 1: Write the failing check.** **P7, eight made cones ring the crane:**
  - `waterfront.get("cones")` holds 8 instances of `…/art/traffic_cone/traffic_cone.glb`;
  - each AABB is 0.711 ± 0.01 tall and 0.356 ± 0.01 across;
  - each stands on the slab: a ray down from 2 m hits within 0.03 of `SLAB_TOP`;
  - each is between 1.5 and 4.0 m outside the crane base, as the largest per-axis distance;
  - each is at least 18 m from the berth rectangle (`BERTH` ± `BERTH_SIZE / 2`);
  - none has a `CollisionObject3D`;
  - the mesh has a surface material named `ConeCollar`.
- [ ] **Step 2: Watch it fail.** `LOG_DIR=logs/a10/props/task4_red scripts/run-test.sh test_made_props.gd 60 300`. Expected: P1–P6 pass, P7 FAILS, exit 1.
- [ ] **Step 3: Build and place.**
  - Add `traffic_cone(collection)` to `build_harbour_props.py`. Build the body as stacked frusta, banded by material, so no band floats over the orange.
  - Run it, then the import.
  - Add `_cordon() -> void` to `waterfront.gd` and call it after `_crane()`.
- [ ] **Step 4: Watch it pass.** `LOG_DIR=logs/a10/props/task4 scripts/run-test.sh test_made_props.gd 60 300` and `… test_harbour_flats.gd 60 300`. Expected: `7/7 passed`, and 0 failed.
- [ ] **Step 5: The still and the record.**
  - Make the still at `logs/a10/props/traffic_cone.png`, then look at it.
  - In `ASSETS.md`, add the row and recount Made: Models 23, Clip libraries 5, All files 171.
  - Add the cones to `ATTRIBUTION.md`.
  - Run both checks. Expected: 0 failures.
- [ ] **Step 6: Commit.** `git commit -m "Traffic cones made for the game (MUTCD 28 in, two retroreflective collars) cordoning the harbour crane's working area (agent)"`

### Task 5: Records, the full suite and the export

**Files:**
- Modify: `HANDOFF.md`, `README.md` (suite count, checks, export checksum), `TEST-REPORT.md`, `SUBMISSION.md` (the export's checksum, if it quotes one), `docs/DESIGN_DECISIONS.md` (C84, with the author's words).

- [ ] **Step 1: The full suite.** `LOG_DIR=logs/a10/props/suite scripts/run-all-tests.sh --workers 3`. Expected:
  - `SUMMARY.txt` ends `ALL CHECKS: 0 not as they should be`;
  - 177 of 177 suites exit 0, and no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`.
- [ ] **Step 2: The export.** Run the two README commands. Write the export-pack listing and the export log to `logs/a10/props/export/`. Record the zip's size and `shasum -a 256`. Run the exported app headless for 600 frames with a scratch `HOME`. Expected: exit 0.
- [ ] **Step 3: The records.**
  - README: 177 suites and the new check total from `SUMMARY.txt`, the new SHA-256 and size.
  - TEST-REPORT: the suite and export rows.
  - C84 in `docs/DESIGN_DECISIONS.md`.
  - HANDOFF: the files changed, the exact commands and results, what the next run may rely on, and what is unverified (the author's look at the three stills, and the props in a windowed run).
- [ ] **Step 4: Commit.** `git commit -m "Records for the made props: the full suite (177 of 177), the export and its checksum, C84, HANDOFF (agent)"`
