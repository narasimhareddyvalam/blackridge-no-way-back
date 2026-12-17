# Rework Plan E, Part 3: the places' sounds and machines — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** spec §9.4's sounds and machines that need no new people, in the places the player walks or stops in: "the key workers and sounds" the author keeps first if time runs short (§12). People who need new models (the clerk, the man fuelling, the mechanic, the watchman, the pilot) wait for a later part: every Rocketbox avatar on hand is already cast (Maya, Lily, Adrian, the father, the forklift driver, two booth guards). So do the machines that need models the project doesn't have: the ship at the next berth, the terminal across the harbour, the passing tug, the yard tractor, the log truck and the deer.

**Architecture:**
- **Sounds:** new loops and one-shots, synthesized by `source_assets/audio/life/synthesize.py` (modelled on the shed's generator) into `game/features/audio/life/`. Each place gets its own sounds; no two radios play the same thing.
- **Players:** `AudioStreamPlayer3D`s on the "Ambience" bus, each placed by its place's builder script, with a bounded reach (`max_distance`).
- **Machines:** built in each place's builder from meshes. Lights are emissive only, never a new `Light3D`.

**Tech Stack:** Godot 4.7.2, GDScript, Python 3 (wave, the standard library) for synthesis, headless tests through `scripts/run-test.sh`.

**Spec:** `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md` §9.4 (the table's "Life in it"), §2 G5 ("Realistic, lively places: people at work, machines running, sound"), §12 (E; the cut order and the author's fallback).

## Global Constraints

- **Lighting, shadows and rain are the author's.** No new `Light3D` anywhere, and no change to any existing light, rain volume, fog or shader; the protected paths stay untouched (`game/shaders/`, `game/effects/`, the Assignment 7 clips, `project.godot`).
- **The GPU budget:** the light count and the shadow casters stay as they are. New meshes are simple, a few per place, and fade with a `visibility_range_end`.
- **Sounds:**
  - every loop is seamless (added to `tools/tests/check_sound_loops.py`);
  - each player has a reach that ends within its place;
  - nothing is louder than the shed's radio (−12 dB at 2 m unit size).
- **Real-life detail:** each machine follows its real counterpart's measures and behaviour. Each ledger line cites the reference used.
  - A 40 ft high-cube reefer: 12.19 × 2.44 × 2.90 m, its machinery panel at the door's far end, a status lamp, and a power cable to a reefer plug.
  - An aerodrome beacon: alternating white and green, 24–30 flashes a minute.
- **Logs** go to `logs/a10/life/`.

## Review Focus

1. **A sound heard from the wrong place:** a radio or a hum carrying into another place, or audible from the road at speed. → T1 L6.
2. **A machine in the van's or Ethan's way:** a reefer, cable or camera blocking a lane, the berth or the gate. → T2 K5.
3. **Anything new casting light or shadow:** the counts stay the same. → T2 K4.
4. **The foghorn too often, or close:** far out over the water, no more than once a minute. → T1 L5.

---

### Task 1: The sounds

**Files:** create `source_assets/audio/life/synthesize.py` and `game/features/audio/life/*.wav` (with their `.import`); modify `industrial_loop.gd` (the lumber yard's office, the depot), `town_station.gd` (the gas station), `waterfront.gd` (the wharf); test `game/tests/test_place_sounds.gd`; extend `tools/tests/check_sound_loops.py`.

- [ ] **Step 1: Write the failing test.** Each player exists, plays, loops (or repeats), sits at its place, and has a bounded reach:
  - **L1:** the lumber yard: rain on the office's corrugated iron roof, at its roof.
  - **L2:** the gas station: the shop's radio inside the store, and rain on the canopy, under it.
  - **L3:** the depot, bay 2: a radio by the dock office's door; a reversing beeper somewhere in the yard, in bursts (a truck backing that isn't seen).
  - **L4:** the wharf: the reefers' hum, by their stack.
  - **L5:** the foghorn sounds over the water more than 300 m from the berth, at least once in 150 s and never twice within 60 s.
  - **L6:** no new player reaches past its place: each is silent (beyond `max_distance`) at the nearest other place and from the middle of the nearest main road.
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/life/red scripts/run-test.sh test_place_sounds.gd 60 600`.
- [ ] **Step 3: Synthesize and place.**
  - The radios: talk and music, each a different station.
  - Rain on iron: dense, ringing ticks. Rain on the canopy: a duller drum.
  - The beeper: 1 kHz, about 1 s on and 1 s off, in bursts.
  - The reefer hum: a compressor at 50–60 Hz and its harmonics, under fan noise.
  - The foghorn: two low tones, about 3 s.
- [ ] **Step 4: Run it, `check_sound_loops.py`, and the tests of each place touched** (`test_bay_nine`, `test_moments_missions`, `test_wharf_fight`, `test_proof`).
- [ ] **Step 5: Commit.**

### Task 2: The machines

**Files:** modify `airfield.gd` (the beacon), `waterfront.gd` (the reefers and the switched-off cameras); test `game/tests/test_place_machines.gd`.

- [ ] **Step 1: Write the failing test.**
  - **K1:** the airfield's rotating beacon:
    - its head turns, and its white and green lenses alternate;
    - it flashes toward the camera 24–30 times a minute;
    - it is emissive, not a light.
  - **K2:** the wharf's reefers:
    - several 40 ft high-cube reefers among the stacks, at their measures, each with its machinery panel;
    - a lit status lamp, emissive;
    - a power cable to a plug post;
    - their hum player beside them.
  - **K3:** the wharf's cameras: on the gatehouse and a mast, with no lit LED (switched off).
  - **K4:** the world's `Light3D` count and its shadow casters are the same as before the task (measured in the RED run; the GPU note counted 197 lights, 55 casting shadows).
  - **K5:** nothing new stands in the lane from the gate to the berth, on the berth's apron or in the gate, for the van's body (`clear_ahead`-style sweeps along the lane) or for Ethan's on-foot path to cover.
- [ ] **Step 2: Run it and see it fail.** `LOG_DIR=logs/a10/life/red scripts/run-test.sh test_place_machines.gd 60 600`.
- [ ] **Step 3: Build them.**
- [ ] **Step 4: Run it, plus `test_wharf_fight`, `test_moments_missions`, `test_moments_fights`, `test_airfield`, `test_hangar`, `test_decoy`.**
- [ ] **Step 5: Commit.**

### Task 3: Every suite, the playthrough, and the renderer's counts

- [ ] Run every suite into `logs/a10/life/suites` and the playthrough into `logs/a10/life/playthrough`.
- [ ] Run `gpu_price_depot.gd --counts` into `logs/a10/life/counts`, with the wharf and the airfield added as cases, so the draw calls each adds are on record for the GPU run.
