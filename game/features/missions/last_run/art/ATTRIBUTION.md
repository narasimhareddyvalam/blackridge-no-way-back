# Last Run's ending: attribution

## The family home (C82)

- `house/built_house.glb`: built for this game by Claude Code for the author, 2026-12-17, at the
  author's word ("maybe the new house we should build it manually ... you should write own
  asssts, shaders and props as well"): made in Blender by `tools/art/build_family_house.py`, run
  from the repository root as its docstring says; nothing in it was downloaded. The house six
  months later and, in their own paint (the right one built the other way round), its neighbours.
- `../house/painted_wood.gdshader`, `../house/asphalt_shingles.gdshader` and
  `../house/window_interior.gdshader`: written for this game by Claude Code for the author, with
  the house (not in `game/shaders/`, which holds the author's own); `../house/house_look.gd` puts
  them on a built house.

## The farms along the drive (C81, C82)

- `farm/barn.glb` and `farm/silo.glb`: built for this game by Claude Code for the author,
  2026-12-17, at the author's word ("add props more props, i want realistic things. create props
  if you want to add in blender"): made in Blender by `tools/art/build_farm.py`; nothing in them was
  downloaded. A dairy barn (upright boards, gambrel roof of standing-seam metal, a sliding door with
  its cross-brace, a hayloft door, a cupola and weathervane) and a concrete stave silo with its
  hoops, dome and chute. `../road/crop_rows.gdshader` and `../road/forested_hills.gdshader` were
  written for the game by Claude Code for the author; `../road/road_life.gd` sets the farms, the
  fields, the signs, the hills and the traffic along the road. The farmhouses are the family's
  house built again in farm paint; the traffic is the game's own vehicles.

## No longer used

- `house/family_house.glb` (with its textures beside it) is kept in the repository but no longer
  shown: the ending's house was this model until C82 replaced it with the house built for the game.
  It is no longer credited in the game. Its record, as fetched:
  "Suburban House V2" by strielecki,
  https://sketchfab.com/3d-models/92b305cf37ad4b0daec1630028e4499c, licensed CC BY 4.0
  (https://creativecommons.org/licenses/by/4.0/). Fetched 2026-11-22 through the Blender MCP
  add-on's Sketchfab import by Claude Code, at the author's word to finish Mission 3 (#359), as a
  white clapboard family house with a dark shingle roof, dormers, a covered porch and a back deck,
  the modest home on Blackridge's outskirts of the story's ending. Changed: scaled to 14 m across,
  textures halved to 1024 pixels as WebP; in the ending's own sunlit world (`epilogue.gd`).
  Credited in the game's credits ("THE FAMILY HOME"). Raw file:
  `source_assets/sketchfab/34_family_house/` (not in Git).

## The street round the house (rework Plan G, task 1; C80)

Fetched 2026-12-17 through the Blender MCP add-on by Claude Code, at the author's word ("make it
more realistic add lot of realistic props around the house like trees, drive way, car fill it with
props"). Each was exported to `home/` as one GLB with its base at its origin, its textures cut to
1024 pixels as WebP, and placed by `home_dressing.gd`. Credited in the game's credits ("THE FAMILY
HOME"). The raw downloads were not kept. Two neighbours' houses fetched the same day ("Suburban
House" by strielecki and by mbuannoart) were removed when C82 built the neighbours for the game.

From Sketchfab, licensed CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/):

- `home/home_mailbox.glb`: "Home US Mailbox" by glowbox3d,
  https://sketchfab.com/models/132c790ac74c42a0bb1a5fc7e3d43d7e: the mailbox at the drive's end,
  1.25 m to the top of its post.
- `home/home_bin.glb`: "wheelie bin game asset" by sameegh779,
  https://sketchfab.com/models/390046444cab4de0b668fe702269b5c1: the two bins by the house, 1.07 m.
- `home/home_scooter.glb`: "Kid's Scooter" by pamruta,
  https://sketchfab.com/models/1b818ba5dc514854bdf8672d913e9613: Lily's scooter on the lawn, 0.7 m
  long.

From Poly Haven, released CC0 (https://polyhaven.com), at their 1k textures:

- `home/home_pole_transformer.glb` and `home/home_pole.glb`: "Modular Electricity Poles" by James
  Ray Cock (its first and second assembled poles);
- `home/home_hydrant.glb`: "Fire Hydrant" by Gonçalo Felício (its clean one);
- `home/home_rocking_chair.glb`: "Rockingchair 01" by Jorge Camacho;
- `home/home_pot_tall.glb` and `home/home_pot_low.glb`: "Potted Plant 01" and "Potted Plant 02" by
  Rico Cilliers (the first's pebbles thinned and its leaves left unsmoothed);
- `home/home_fern_large.glb` and `home/home_fern_small.glb`: two clumps of "Fern 02" by Rico
  Cilliers and Rob Tuytel;
- `home/home_flowers.glb`: six clumps of "Shrub 01" by Rico Cilliers;
- `home/home_hose.glb`: "Garden Hose Wall Mounted 01" by Kuutti Siitonen;
- `home/home_watering_can.glb`: "Watering Can Metal 01" by Charles Nderitu;
- `home/home_planter.glb`: "Planter Box 03" by James Ray Cock;
- `home/home_table_set.glb`: "Outdoor Table Chair Set 01" by James Ray Cock;
- `home/home_gnome.glb`: "Garden Gnome" by Bhargav Kubal.

The cars are the game's own (the town's sedan, repainted, and the black SUVs' model); the fences,
sidewalks, drives and wires are built in `home_dressing.gd`; the trees are the epilogue's own kinds.
