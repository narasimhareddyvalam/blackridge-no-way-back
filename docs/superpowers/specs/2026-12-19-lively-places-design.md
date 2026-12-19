# Livelier places: the airfield, the hangar office, the viewpoint and the depot (C87): Design

**Date:** 2026-12-19. **Status:** approved by the author in chat; built the same day (see "As built").
- The author: "i dont like the location of lily walking with ethan etc. make the place more lively,
  even when maya confronts ethan, adrisan etc. make the locations more lively, add lot of props,
  make it interesting, download already existing old abondanded places or oil rig places etc for
  those locations".
- Then: "i mean i dont like airfield and the hanger office. yeah maybe something like that", on
  Claude Code's list: derelict hangars and an old plane, fuel tanks, rusted trailers and
  machinery, drums and debris; an old oil platform out on the water; lights and sounds.

The details below are Claude Code's calls.

## Intent

The climax (Mission 4) plays at the airfield, and Lily waits in its hangar office. Both read as
empty: a clean strip with one hangar, and an office that is four walls and a lamp. The scenes where
Maya meets Ethan (the depot by her car, the viewpoint on the hill road) are thin too. These places
should feel used and lived-in, with real things a small airfield on an old industrial coast would
have.

## Goals, non-goals, anti-goals

- **Goals:**
  - The airfield's east half becomes an old, half-abandoned corner: a derelict second hangar, an
    old plane's wreck, a small fuel farm, rusted trailers, drums, gas bottles, pipes, a burn barrel.
  - A drilling rig moored offshore, lit at night.
  - The hangar office furnished as a real airfield office.
  - The viewpoint and the depot get props of their own.
  - Every downloaded model is CC0 or CC BY (the game may be sold, C15), credited in ASSETS.md, its
    folder's ATTRIBUTION.md and the game's credits.
- **Non-goals:**
  - New people, vehicles that move, new missions or story.
  - New controls.
  - New lights: the world's light budget stays at 197 (`test_place_machines` K4); new glows are by
    emission.
- **Anti-goals:**
  - A prop in the van's way, the men's walks or a mission's mark.
  - A prop inside the runway's object-free area (the windsock's rule, AC 150/5300-13B Chg 1).
  - A prop through which the van drives where a real one would stop it.
  - A model left at its download's weight (every one slimmed and its textures sized for the game).

## Approaches

- **Download and convert, build the rest in code (chosen):** real models of the things such places
  hold, from Sketchfab (CC BY 4.0) and Poly Haven (CC0), sized and slimmed by one script; the
  derelict hangar, the kerb and the office's furniture built in code like the charter's hangar.
  The author asked for downloads, and it fits the deadline.
- **Model everything ourselves in Blender:** all ours, but days of work for a dozen props.
- **Reuse only the game's own props:** quick, but the drums, tanks and trailers the places need
  are not in the game.

## Approach

- **Models:** downloaded through Blender MCP into `source_assets/` (raw, outside Git), then
  converted by one script, `tools/art/convert_lively_places.py`. It sizes each to the real thing,
  slims it, sizes its textures (1024 px at most, 512 for small props), joins its parts by material
  and stands it on its base. Its output goes to `game/features/environments/harbour_flats/art/<name>/`.
- **The rig:** the driving camera draws 350 m ahead (`van_presentation.gd`), so a platform far out
  would never show. A drilling rig moored close to shore is real here: Port Angeles, the game's
  model town, had Shell's semi-submersible Polar Pioneer moored in its harbour in 2015 (Peninsula
  Daily News: arrived 17 April aboard the Blue Marlin, floated off and moored; "the 355-foot-tall
  oil platform"). So a semi-submersible (Benkos's model) is moored off the airfield's east end, 108 m
  tall.
- **The derelict hangar:** built by the airfield's own hangar code, older: rusted cladding,
  missing panels, its door half open, no lights inside.
- **The office:** the game's own monitor, keyboard, desk phone, radio and office chair (already
  credited), and desks, filing cabinets, a locker and a notice board built in code.
- **Placement:** an `airfield_dressing.gd` built by `airfield.gd`; the viewpoint's in
  `ghat_dressing.gd`, the depot's beside Maya's car, each away from every mark.
- **Tests:** a new suite, `test_lively_places.gd`, checks:
  - each model at its real size and on the ground;
  - outside the runway's object-free area, clear of the van's route from the apron to the service
    gate, the men's posts, the apron, the taxiway, the hangar and the office door;
  - solid where real;
  - the rig in the sea within the camera's reach of the derelict corner, its lights by emission;
  - the office furnished, clear of Lily's mark and the door.

  `test_office_scene`, `test_hangar`, `test_ending` and `test_place_machines` still pass, and
  `test_menus` checks the credits.

## Left to the builder

The exact spots, turns and clusters; which drums go where; the office's layout within the
constraints; each model's triangle budget.

## As built (2026-12-19)

What changed from the plan above while building, each Claude Code's call:

- **The rig moved into the harbour.** Off the airfield's east end it would stand in the runway's
  approach and, more than 350 m from where Mission 4 is played, never be drawn. It is moored north
  of the channel between the pile beacons (`harbour_flats.gd`'s RIG_AT), within 340 m of the
  service gate, the hangar's front and the derelict corner, and is lit as an obstruction
  (`moored_rig.gd`). It cannot be seen from the viewpoint, 700 m away.
- **The plane's wreck went into the charter's hangar**, under its lights, where it is seen; the
  photoscan's ground patch sits on the hangar's slab.
- **The depot** got a 500-gallon propane tank 10 ft from the building (NFPA 58), oil drums by the
  building's front and a car trailer, at the yard's east end by Maya's car (`depot_dressing.gd`).
- **The viewpoint** got a bench facing the view (Poly Haven's street seating, already in the
  game's files), a coin-operated viewer and an information board, built in code
  (`ghat_dressing.gd`), set down once the world is built, on the road's skirt.
- **The drums are named OilDrum:** `test_back_lots` takes every "Drum" on the flats for the
  roadworks' plastic drums, which are not solid.
- **No sounds were added:** none of the game's sounds fitted, and new ones are the author's to
  generate.
- **One placer for downloaded props** (`game/shared/components/prop_placer.gd`), used by the
  airfield's dressing and the depot's.
