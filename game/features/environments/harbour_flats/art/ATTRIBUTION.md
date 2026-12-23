# The harbour flats: attribution

Mission 3's waterfront and airfield (#359-#360, `docs/PHASE_BRIEF.md`, revision of 2026-11-21 for
steps 3, 4 and 5). Each fetched through the Blender MCP add-on's Sketchfab import by Claude Code
on 2026-11-21, at the author's word to finish Mission 3 (#359); the raw files are in
`source_assets/sketchfab/30_harbour_crane/`, `31_suburban/` and `33_pc12/` (not in Git).

- `harbour_crane/harbour_crane.glb`: "Harbor crane" by TGVMisterH,
  https://sketchfab.com/3d-models/d4d582ebd707426f93f1f5a9cdd0ce03, licensed CC BY 4.0
  (https://creativecommons.org/licenses/by/4.0/). Changed: its emissive glow removed (it lit the
  whole crane white at night), textures without images dropped
  (`tools/assets/drop_sourceless_textures.py`), textures halved to 1024 pixels as WebP; placed on
  the apron by berth 2, its boom over the water (`waterfront.gd`). Credited in the game's credits
  ("THE HARBOUR").
- `suburban/suburban.glb`: "Chevrolet Suburban 2015-Unmarked" by David_Holiday,
  https://sketchfab.com/3d-models/b01950cf99aa48c1ba2ebd0addc8a9d4, licensed CC BY 4.0. Changed:
  repainted black, scaled to a Suburban's 5.7 m; since 2026-12-20 a neighbour's SUV at the
  family home (`home_dressing.gd`), Adrian's SUVs being the Escalade (`vehicles/scripted_suv/art/`).
  Credited on the game's Credits page. Blackridge is not affiliated with Chevrolet.
- `pc12/pc12.glb`: "Pilatus PC 12/47" by helijah,
  https://sketchfab.com/3d-models/d8ab7be8b9794910930e7919d0bf3f5a, licensed CC BY 4.0. Changed:
  repainted white as a private charter's, scaled to the real 16.28 m span, textures halved to
  1024 pixels as WebP; on the airfield's apron (`airfield.gd`). Credited there. Blackridge is not
  affiliated with Pilatus.

## Made for this game (2026-12-18)

Built for this game by Claude Code for the author, at the author's word ("i feel like we just add
few more animations, props ourselves in the game ... lets do ourselves few things and add them");
nothing in them is downloaded (`docs/superpowers/specs/2026-12-18-made-props-design.md`).

- `windsock/windsock.glb`: the airfield's windsock, an FAA L-807 size 2 wind cone after Advisory
  Circular 150/5345-27F (12 ft sock, 36 in throat, its first three-eighths held in a frame of
  three rings, the bearing 16 ft up, floodlights above and a red obstruction light at the top):
  made in Blender by `tools/art/build_harbour_props.py`, which cites its sources; placed where the
  code-built one stood by `airfield.gd`. Its clip, `game/animations/windsock_fly.tres`, is written
  by `tools/art/make_harbour_clips.py`.
- `channel_buoy/channel_buoy.glb`: the harbour's green channel buoy "3", a USCG 5x11 lighted buoy
  after the USCG's table (a 5 ft hull, 10 ft 8 5/8 in overall without the lantern, a 3 ft 9 in
  draft, the light 8 ft above the water) and Bowditch (counterweight below the water, a
  self-contained LED lantern, "Fl G 4s"); its tower, number panels and reflector plates are
  Claude Code's reading of such buoys: made in Blender by `tools/art/build_harbour_props.py`,
  which cites its sources; set inside the harbour mouth on its green side by `harbour_flats.gd`.
  Its clip, `game/animations/channel_buoy_ride.tres`, is written by
  `tools/art/make_harbour_clips.py`. On the same day the mouth's two pile beacons were swapped to
  "red right returning" (red on the right of a ship coming in), so the buoy and the piles agree.
- `traffic_cone/traffic_cone.glb`: the eight traffic cones by the harbour crane, a cone for
  night work as the MUTCD (11th edition, sec. 6K.03) has it: 28 in high, its 6 in white band 3.5 in
  from the top and its 4 in band 2 in below, on a black base 13.875 in square with a 1.25 in top
  opening, as JBC's 28 in cone: made in Blender by `tools/art/build_harbour_props.py`, which cites
  its sources; set on three sides of the crane's working area by `waterfront.gd` (the side
  behind the base left open for Mission 3's cover). It is not the downloaded
  cone by MaX3Dd kept outside the game (`ASSETS.md`, section 11).

## Downloaded for the livelier places (2026-12-19, C87)

Fetched through the Blender MCP add-on's Sketchfab and Poly Haven imports by Claude Code on
2026-12-19, at the author's word ("make the locations more lively, add lot of props, make it
interesting, download already existing old abondanded places or oil rig places etc for those
locations"; `docs/superpowers/specs/2026-12-19-lively-places-design.md`). The raw files are in
`source_assets/sketchfab/<name>/` (not in Git) and `source_assets/polyhaven/<name>/`. Each was
converted by `tools/art/convert_lively_places.py`: sized to the real thing (the script cites its
sources), slimmed to a triangle budget, its textures 1024 px at most (512 for small props) as
WebP, its parts joined into one; placed by `airfield_dressing.gd` and, the rig, by
`moored_rig.gd`. Credited in the game's credits ("THE AIRFIELD'S OLD CORNER AND THE RIG").

- `moored_rig/moored_rig.glb`: "Oil Rig - Low Poly" by Benkos,
  https://sketchfab.com/3d-models/9bbb61d0e1434d9f8dba7a0ecf28a2fe, licensed CC BY 4.0
  (https://creativecommons.org/licenses/by/4.0/). Changed: sized 108 m tall, as the
  semi-submersible Polar Pioneer moored at Port Angeles in 2015; moored in the harbour 15 m deep,
  its lights the game's own.
- `plane_wreck/plane_wreck.glb`: "Piaggio P-166 Portofino wrecked Airplane" by robertmasiboda,
  https://sketchfab.com/3d-models/c2594a2d3a5d45868923264237085457, licensed CC BY 4.0. Changed:
  slimmed from 80,381 to 16,000 triangles, sized to the P.166's 11.9 m; in the charter's hangar.
  Blackridge is not affiliated with Piaggio.
- `rusted_tank/rusted_tank.glb`: "Rusted Tank storage" by ixMkc1,
  https://sketchfab.com/3d-models/57be2eaf4d6b4d2980bcee4ccb35f780, licensed CC BY 4.0. Changed:
  sized 5 m tall; the derelict fuel farm's tank.
- `chemical_tanks/chemical_tanks.glb`: "Chemical tank" by ixMkc1,
  https://sketchfab.com/3d-models/63c001e74ff5402fbcf1338479c9c0c5, licensed CC BY 4.0. Changed:
  sized 3.66 m tall; the fuel farm's skid of two pressure tanks.
- `propane_tank/propane_tank.glb`: "Propane Tank" by commonspence,
  https://sketchfab.com/3d-models/0b9597d6959343409017ed7c96533f4a, licensed CC BY 4.0. Changed:
  sized 3.0 m long, a 500-gallon tank's length.
- `site_trailer/site_trailer.glb`: "Trailer" by SAWlauncher,
  https://sketchfab.com/3d-models/89a987bbaad04beda9955f70a8c12d90, licensed CC BY 4.0. Changed:
  slimmed from 23,263 to 12,000 triangles, sized 6.5 m long, its lamp's emissive map dropped (a
  derelict trailer shows no light).
- `car_trailer/car_trailer.glb`: "PSX Low-Poly Rusty Car Trailer" by vitaliikohut.2,
  https://sketchfab.com/3d-models/fe3003d892c44a70a6e3ca5c4436fd83, licensed CC BY 4.0. Changed:
  sized 5.5 m long.
- `worn_shed/worn_shed.glb`: "Worn Shed PBR Game-Ready" by donnichols,
  https://sketchfab.com/3d-models/be6edd62e55a4f9a99da940fc164a5b9, licensed CC BY 4.0. Changed:
  sized 2.4 m tall at its ridge, textures 512 px.
- `rusted_pipes/rusted_pipes.glb`: "Old rusted hangar pipes" by ittoKubashi7,
  https://sketchfab.com/3d-models/94889355601e4dbb90b14d460407ac96, licensed CC BY 4.0. Changed:
  slimmed from 45,768 to 8,000 triangles, sized 4 m long.
- `gas_bottles/gas_bottles.glb`: "Gas Bottles Set" by step,
  https://sketchfab.com/3d-models/d671d93577b546b3bc8eda586ee75b31, licensed CC BY 4.0. Changed:
  sized to a household LPG bottle's 0.6 m.
- `red_oil_drum/red_oil_drum.glb`, `blue_oil_drum/blue_oil_drum.glb`, `barrel_stove/barrel_stove.glb`: Poly
  Haven's "Barrel 01" by Jorge Camacho, "Barrel 03" by Serhii Khromov and "Barrel Stove" by MP
  (https://polyhaven.com/a/barrel_01, /barrel_03, /barrel_stove), CC0. Changed: slimmed, textures
  512 px; the oil drums and the burn barrel.
