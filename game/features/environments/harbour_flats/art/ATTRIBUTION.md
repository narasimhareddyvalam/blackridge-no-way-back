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
  repainted black, scaled to a Suburban's 5.7 m; the convoy's and the ambush's SUVs
  (`scripted_suv.gd`). Credited there. Blackridge is not affiliated with Chevrolet.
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
