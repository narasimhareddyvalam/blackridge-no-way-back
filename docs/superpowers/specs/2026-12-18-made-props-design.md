# Props and animations made for the game: Design

**Date:** 2026-12-18. **Status:** approved by the author in chat. The author answered "okay proceed" to "I'll make four things myself: a windsock that sways, a buoy that bobs with a blinking light, traffic cones around the harbour crane, and a list in ASSETS.md of everything our code builds, in about 4 hours". The details below are Claude Code's calls, for the author to look over.

## Intent

The professor asked for a file that separates what we made from what we downloaded, and `ASSETS.md` is that file. The author then said: "i feel like we just add few more animations, props ourselves in the game. like small animations, props, lets do ourselves few things and add them so that it will look we did alot". Of the four options offered, the author picked all four.

## Goals, non-goals, anti-goals

- **Goals:**
  - Three props, each built by our own Blender script.
  - Two clips, each written by our own script.
  - Everything placed on the harbour flats where it is real and can be seen.
  - Each item built test first, shown to the author as a Blender still, and listed in `ASSETS.md` as made for the game.
  - A list of the parts the game's scripts build.
  - Real standards measured against the model: FAA for the windsock, USCG for the buoy, MUTCD for the cones.
- **Non-goals:**
  - Cones that get knocked over. The van is a `CharacterBody3D`, so a rigid cone would stop it like a wall.
  - Cloth simulation.
  - New controls, autoloads or project settings.
- **Anti-goals:**
  - Any change to a mission's playthrough, the guards' sight or any existing test's outcome.
  - A prop that stands in the van's way or the men's way.
  - Anything listed as made that wasn't.

## Approaches

- **The models.**
  - **Picked: Blender scripts.** Each prop gets a script in `tools/art/` that builds it face by face and exports a GLB, as `build_farm.py` built the barn.
  - Rejected: meshes built in GDScript at run time, which is how the current windsock is made. That counts as code, not a model, and it can't be looked at outside the game.
  - Rejected: downloading, which defeats the purpose.
- **The motion.**
  - **Picked: clip resources in `game/animations/`.** A Python script writes each clip, as `make_pistol_reload_clip.py` wrote the reload. The prop's builder adds an `AnimationPlayer` and plays the clip, as `navigation_display.gd` does for the phone ring. That player is the only thing that writes to the prop's moving parts.
  - Rejected: a vertex-shader wobble. It would be a shader, not an animation, and a headless test can't check it.
  - Rejected: a cloth or physics simulation. It doesn't play the same way on every run, and it isn't a clip.

## The design

1. **The windsock at the airfield.** It replaces the code-built one at `WINDSOCK` (1060, 0, -274) and points the same way, flying toward +x.
   - **The model:** an FAA L-807 size 2 wind cone: a 3.66 m sock with a 0.91 m throat, in aviation orange. It has a hinged mast, a swivel frame with the throat ring and hoops, floodlights above the sock and a red obstruction light on top.
   - **How it moves:** the sock is five segments chained from the throat. The clip "fly" (`windsock_fly.tres`) loops without a seam. It swings the frame with the gusts and sends a wave down the segments, so the tail flutters.
   - **The airfield script** keeps its `windsock` property, which `test_airfield` F2 checks. The mast gets a thin collider, so the van can't drive through a pole.
2. **The channel buoy in the harbour.**
   - **The model:** a USCG 5x11 lighted buoy: a 1.52 m hull, about 11 ft (3.27 m) long overall, with the light 8 ft (2.44 m) above the water. (Corrected 2026-12-18 from the USCG's table: "5x11" is the hull's diameter by the overall length, not the light's height.) It is green and numbered 3, with a lattice tower, a radar reflector and an LED lantern.
   - **Where:** about (1045, `SEA_LEVEL`, 250), on the green side of the channel inside the mouth beacons. That is 45 m off the quay, where it can be seen from berth 2.
   - **How it moves:** the clip "ride" (`channel_buoy_ride.tres`, an 8 s loop) heaves and rolls it on the chop. The light flashes "Fl G 4s": one green flash every 4 s, for as long as the USCG flash lasts.
   - **Finding:** the harbour mouth's two pile beacons are swapped. A ship coming in from the east has the red one on its left, but the US rule (IALA B, "red right returning") puts red on its right. Proposal: swap their colours in the same step, so the buoy and the beacons agree. No test pins the beacons.
3. **The traffic cones at the harbour crane.**
   - **The model:** MUTCD 28 in (0.71 m) fluorescent orange cones on a black square base, with the two white retroreflective bands MUTCD requires at night.
   - **Where:** eight cones on three sides of a rectangle 2 m outside the crane's 9 × 9 m base, the way ports cordon off a crane's working area: four facing the berth, two down each end. They are more than 18 m from berth 2 and the lane. (Changed 2026-12-18 on review: the side behind the base stays open, because Mission 3's cover, `ambush.gd`'s `COVER_AT`, is there; a cone stood 0.85 m from it.)
   - **No collider,** like the roadworks' drums.
4. **The parts our code builds, in `ASSETS.md`.** A new section is a table of the scripts that build world geometry at run time, saying what each one builds, with origin Made. `check_assets.py` checks that each script named there exists and builds meshes.

**For each item:**
- a test written first: the new suite `game/tests/test_made_props.gd` and the asset check;
- a Blender still in `logs/a10/props/` for the author;
- rows in `ASSETS.md`, with the summary recounted;
- a credit in `game/features/environments/harbour_flats/art/ATTRIBUTION.md`, as made by Claude Code for the author.

After all four: the full suite (177 suites), `HANDOFF.md`, the counts in README and TEST-REPORT, and the re-export with its new checksum.

## Constraints

- Nothing in `game/shaders/`, `game/effects/` or `teach/` changes, and neither do the Assignment 7 clips already in `game/animations/`.
- The work happens on `develop`, and no earlier evidence log is overwritten. The new logs go under `logs/a10/props/`.
- Commits are labelled "(agent)", with no co-author trailer.
- No windowed Godot run without the author's OK.
- Godot 4.7.2 names throughout. The models carry no textures (colours only), so the image counts don't change.

## Left to the builder

- the colours in linear space;
- how far apart the keys sit and how smoothly they ease;
- the floodlight's energy;
- each cone's small turn;
- the lattice tower's member sizes;
- the figure "3" as block geometry.
