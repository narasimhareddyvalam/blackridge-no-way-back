# ASSETS

Every asset in the game (`game/`), sorted by where it came from: what we made for this game, what
was generated for it from our prompts, and what we downloaded, then changed or used as downloaded.
"We" is the author, with the AI coding agents Claude Code and Codex working at the author's
direction; [SOURCES.md](SOURCES.md) records who did what, and each row below names the script or
the person that made the asset.

## How to read it

- **Made**: made for this game, from nothing downloaded: written, drawn, modelled, keyed or
  synthesized, by the author by hand or by a script the agents wrote for the game.
- **Generated**: made for this game by a generative AI service from our text prompts, then cut and
  levelled by our script. Only the ElevenLabs sounds.
- **Downloaded and changed**: someone else's work, downloaded, then changed for this game (resized,
  slimmed, cut apart, re-rigged, repainted, or a new texture derived from it).
- **Downloaded as-is**: someone else's work, used as downloaded; at most its files were renamed.
- Paths are under `game/features/` unless they begin with `game/`. A path ending in `/` is a
  folder. A model's row also covers the textures Godot extracts beside it
  (`<model>_<image>.<ext>`).
- Every downloaded asset's author, link and licence, and every change, are recorded beside it in
  a credits file (`ATTRIBUTION.md`, `POLYHAVEN.md`, or the folder's `README.md`); each section
  links them. The textures derived from Poly Haven's in `conifer/` and `depot_yard/derived/` are
  recorded in their rows here and in the scripts that make them. The game's Credits page names
  the authors too.
- `python3 -I tools/tests/check_assets.py` checks that every asset in `game/` is in a row here, and
  counts the summary below.

## Summary

Files in `game/`, counted by `tools/tests/check_assets.py`. "All files" also counts the glTF
models' `.bin` buffers.

| Origin | Models | Images | Sounds | Skies | Fonts | Shaders | Clip libraries | All files |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Made | 23 | 75 | 30 | 0 | 0 | 38 | 5 | 171 |
| Generated | 0 | 0 | 40 | 0 | 0 | 0 | 0 | 40 |
| Downloaded and changed | 77 | 406 | 0 | 0 | 0 | 1 | 2 | 490 |
| Downloaded as-is | 36 | 232 | 0 | 2 | 1 | 1 | 0 | 308 |

In words:

- **Made for this game:** all the code, scenes and tests; 38 of the 40 shaders (3 written by the
  author by hand); 30 of the 70 sounds, synthesized in code; the family house and its neighbours,
  the barn and silo, the airfield's windsock, the channel buoy, the traffic cones, the containers,
  the racking, the shed's fit-out, the site office, the street lights, the red alders and the van's
  hinges; every sign, label, container marking, number plate, headlight pattern and particle
  texture; five animation clips keyed by script; everything that moves without a clip; and the
  parts 60 scripts build in code as the game runs (section 12).
- **Generated:** 40 sounds (ElevenLabs).
- **Downloaded and changed:** every character and its motion-captured animations (Adobe Mixamo,
  Microsoft Rocketbox, Sketchfab), the van (an Iveco Daily from Sketchfab), the other vehicles, the
  weapons, the props from Sketchfab, two clip libraries cut from Mixamo clips, a few textures
  derived from Poly Haven's, and one shader's ripple and reflection functions.
- **Downloaded as-is:** Poly Haven's models and texture sets (CC0), its two skies, the HUD's font,
  and one shader tried in an experiment the export leaves out.

## 1. Sounds

Detail: [docs/AUDIO.md](docs/AUDIO.md), with every ElevenLabs prompt.

| Asset | What it is | Origin | Source and licence |
| --- | --- | --- | --- |
| `audio/first_drive/` | The van and the night: engine, rain on the road and on the roof, tyres, wind, skid, horn, wiper, window, indicators, rear doors, a collision, the hot engine ticking, the phone ringing, a call connecting and ending, Ethan's breathing (19 files) | Generated | ElevenLabs sound effects from our prompts, made 2026-12-18, cut to clean loops and levelled by `tools/make_sounds_elevenlabs.py`. ElevenLabs' terms: commercial use depends on the account's plan, and the free plan asks for credit; the game's Credits name ElevenLabs |
| `audio/first_drive/music.wav`, `audio/first_drive/impact_body.wav` | A sparse musical bed under the drive; the pedestrian striking the van | Made | Synthesized in code by `source_assets/audio/first_drive/synthesize.py` |
| `audio/foley/` | Footsteps on concrete, grass, gravel, metal, wet asphalt and wood, three takes each; the cab door opening, the handbrake, the ignition (21 files) | Generated | ElevenLabs, as above |
| `audio/loading/` | Loading the van: the pallet jack's pump and release, the dock lift's alarm, a ratchet strap and its hook (5 files) | Made | Synthesized by `source_assets/audio/loading/synthesize.py` |
| `audio/shed/` | The transfer shed: the forklift's motor, pump and horn, a reversing alarm, the heater, the fan, rain on the roof, the radio, the scanner (10 files) | Made | Synthesized by `source_assets/audio/shed/synthesize.py` |
| `audio/life/` | The places: rain on a tin roof and on the gas station's canopy, two radios, a reefer unit's hum, a reversing beeper, a foghorn (7 files) | Made | Synthesized by `source_assets/audio/life/synthesize.py` |
| `audio/last_run/` | A pistol shot between container stacks; a bullet striking the windshield | Made | Synthesized by `source_assets/audio/last_run/synthesize.py` |
| `audio/intercept/` | A level crossing's bell, a train's horn and rumble, a turboprop starting | Made | Synthesized by `tools/make_intercept_sounds.py` |

No sound was downloaded.

## 2. Animations

### Clip libraries the game plays

| Asset | What it is | Origin | Source |
| --- | --- | --- | --- |
| `game/animations/pistol_reload.tres` | The pistol's reload: the magazine drops, a fresh one goes in, the slide is racked (2.2 s) | Made | Keyed from a phase table by `tools/art/make_pistol_reload_clip.py` (Assignment 7) |
| `game/animations/windsock_fly.tres` | The airfield's windsock flying in the storm (6 s, looping): the frame swinging with the gusts, the free sock fluttering to its tail | Made | Keyed from sums of sines by `tools/art/make_harbour_clips.py` (2026-12-18) |
| `game/animations/channel_buoy_ride.tres` | The channel buoy riding the harbour's chop (8 s, looping): heave, roll and swing, and its green light flashing 0.4 s in every 4 s | Made | Keyed from sums of sines and the light's characteristic by `tools/art/make_harbour_clips.py` (2026-12-18) |
| `game/animations/phone_ring.tres` | The dash phone's ringing icon, six frames | Made | Keyed for Assignment 7 over the six frames of `phone_ring.png` (section 4) |
| `game/animations/ethan_shock.tres` | Ethan's shock after the hit (3.5 s): hunched over the wheel, his chest, neck, head and shoulders turning | Made | Keyed by `tools/art/make_ethan_shock.gd` (Assignment 7); its still base pose is the last frame of Mixamo's "Entering Car" |
| `game/animations/ethan_pistol.tres`, `game/animations/ethan_rifle.tres` | Ethan's pistol and rifle stances, aims and reloads for his upper body, so he can hold them while he walks | Downloaded and changed | Mixamo's motion-captured clips (below), cut to the bones above the waist by `tools/art/make_pistol_upper_body.gd` and `tools/art/make_rifle_upper_body.gd`; Mixamo's terms |

### Clips inside the character models

Each character's model carries its clips; the models are in section 3.

| Character | Clips | Source |
| --- | --- | --- |
| Ethan | 33: idle, walk, walk back, run, getting into and out of the van, pushing and pulling the pallet jack, running up stairs, pistol idle, aim and reload, rifle idles, aims, fire, reload, hit, draw and put away, rifle walks, runs, strafes and turns, a seated pose | Adobe Mixamo motion capture |
| The pedestrian | 3: hit by the van, walk, idle | Adobe Mixamo |
| The patrol guards | 3: idle, walk, run | Adobe Mixamo, put on the Sketchfab model by `tools/art/convert_patrol_guard.py` |
| The men at the harbour | 5: idle, walk, run, a fall, sitting | Adobe Mixamo, put on the Sketchfab model by the same script |
| The dock worker | 17: idle, walk, starting and stopping, four turns, sealing the van's doors, sitting down at his desk, a seated idle, standing up, checking and noting documents, taking documents, crouching | Microsoft Rocketbox's library |
| Maya, Lily, Adrian and the other people | 1 to 4 each: idles, walks, talking, sitting, checking, crouching | Microsoft Rocketbox's library |
| The deer | 12 of its 55: walks, trot, run, sprint, idles, grazing, turns, a jump | The Sketchfab model's own |

### Everything that moves without a clip

Made for this game, in code: the van's driving, wheels, steering wheel, doors, windows and wipers;
the sliding gates and the barriers' arms; the forklift's carriage; the guards' walking, turning and
aiming; the characters' heads turning to look (Godot's `LookAtModifier3D`) and arms reaching (IK);
the camera and the cutscenes' shots.

## 3. Characters

Detail: [game/features/characters/ATTRIBUTION.md](game/features/characters/ATTRIBUTION.md).
Every character was downloaded and changed: converted in Blender by our scripts, sized, its clips
baked on or trimmed, its textures reduced and stored as WebP.

| Asset | Who | Origin | Source and licence | What we changed |
| --- | --- | --- | --- | --- |
| `characters/ethan/` | Ethan | Downloaded and changed | Adobe Mixamo character "Ch33" and clips (mixamo.com); Mixamo's terms: free in games, including sold games, not to be shared on their own (the author accepted the public repository, C27) | `tools/art/convert_mixamo.py`: real size, walks played in place, bones renamed |
| `characters/pedestrian/` | The man on the crossing | Downloaded and changed | Adobe Mixamo character "Ch01"; Mixamo's terms | As Ethan; his polo tinted charcoal |
| `characters/guard/` | The gate guard | Downloaded and changed | Microsoft Rocketbox, Security_Male_01; MIT, (c) 2020 Microsoft | `tools/art/convert_rocketbox.py`: a seated idle baked on, roughness per part |
| `characters/dock_worker/` | The dock worker at bay 9 | Downloaded and changed | Microsoft Rocketbox, Construction_Male_08; MIT | The same script, with 17 clips |
| `characters/forklift_driver/` | The forklift driver | Downloaded and changed | Microsoft Rocketbox, Construction_Male_07; MIT | Seated at the forklift's wheel |
| `characters/compound_guard/` | The warehouse compound's booth guard | Downloaded and changed | Microsoft Rocketbox, Security_Female_01; MIT | Seated; her holstered pistol removed (no gun in Mission 2, C51) |
| `characters/maya/` | Maya | Downloaded and changed | Microsoft Rocketbox, Female_Adult_07; MIT | Four clips |
| `characters/lily/` | Lily | Downloaded and changed | Microsoft Rocketbox, Female_Child_01; MIT | Scaled to a five-year-old's 1.12 m |
| `characters/adrian/` | Adrian Vale | Downloaded and changed | Microsoft Rocketbox, Business_Male_03; MIT | Three clips; his arm raised by IK in the game |
| `characters/customer/`, `characters/mechanic/`, `characters/loader/`, `characters/watchman/`, `characters/pilot/` | The places' people: the man fuelling, the mechanic, the loading driver, the watchman, the pilot | Downloaded and changed | Microsoft Rocketbox, Male_Adult_04, Construction_Male_05, Delivery_Male_01, Male_Adult_05, Pilot_Male_01; MIT | The mechanic's hard hat removed |
| `characters/patrol_guard/` | Mission 2's patrol guards | Downloaded and changed | "Security Guard - Rigged 3D Model" by qsardor57913, Sketchfab; CC BY 4.0 | `tools/art/convert_patrol_guard.py`: scaled to 1.80 m, Mixamo clips put on |
| `characters/syndicate_man/` | The armed men at the harbour and the airfield | Downloaded and changed | "guard" by bumstrum, Sketchfab; CC BY 4.0 | Bones mapped to Mixamo's, Mixamo clips put on, his pistol cut out (section 4) |
| `characters/deer/` | The doe on the hill road | Downloaded and changed | "Realistic Animated Doe 3D Model" by WildMesh 3D, Sketchfab; CC BY 4.0 | `tools/art/convert_deer.py`: mirror undone, a doe's 0.90 m, 12 clips kept |

The Rocketbox licence notice is in `source_assets/rocketbox/LICENSE.md` and on the game's Credits
page.

## 4. Vehicles and weapons

Detail: the `ATTRIBUTION.md` beside each.

| Asset | What it is | Origin | Source and licence | What we changed |
| --- | --- | --- | --- | --- |
| `vehicles/freight_van/art/iveco/` | Ethan's van, outside and in its cab; also the oncoming van | Downloaded and changed | "Iveco Daily Van 2014" by Max (Sketchfab `Max-7215`); CC BY 4.0 | `tools/art/convert_iveco.py`: real size, split into its moving parts, the IVECO name painted out, the plate replaced, a moon roof cut, textures reduced |
| `vehicles/freight_van/art/iveco/tail_lamp_masks.png` | Where each tail lamp lights | Downloaded and changed | Made from the Iveco model's own textures by `tools/art/make_tail_lamp_mask.py` | |
| `vehicles/freight_van/art/van_hinges.glb` | The rear doors' hinges | Made | Built in Blender by `tools/art/build_van_hinges.py`, measured against photos of real hinges | |
| `vehicles/freight_van/art/low_beam_pattern.png`, `vehicles/freight_van/art/high_beam_pattern.png` | The headlights' beam patterns | Made | Written by `tools/make_low_beam_pattern.py` and `tools/make_high_beam_pattern.py` from published measurements (UMTRI-2004-23, UMTRI-2001-19) | |
| `vehicles/freight_van/art/ring/` | The dash phone's ringing icon, a six-frame sheet | Made | Drawn by `tools/art/make_phone_ring_sheet.py` | |
| `vehicles/oncoming_van/art/number_plate.png` | The oncoming van's plates | Made | Drawn by `tools/make_number_plate.py` | |
| `vehicles/freight_van/art/` | The first van: body, cab, driver's door, steering wheel and tyre, with their textures | Made | Built by `tools/art/build_first_drive_art.py` (Codex, changed by Claude Code) | Kept in the repository but no longer drawn; `game/tests/test_cockpit.gd` checks that |
| `vehicles/freight_van/art/cockpit/` | The first cab's interior | Downloaded and changed | "FREE // Honda E (Detailed Interior) 2021" by Alex Murias (Sketchfab `Xlay3D`); CC BY 4.0 | Fitted to the van's cab, badges removed, slimmed. No longer drawn since the Iveco's cab replaced it (`test_cockpit.gd` checks) |
| `environments/harbour_flats/art/suburban/` | Adrian's black SUVs | Downloaded and changed | "Chevrolet Suburban 2015-Unmarked" by David_Holiday, Sketchfab; CC BY 4.0 | Repainted black, scaled to a Suburban's 5.7 m |
| `environments/harbour_flats/art/pc12/` | The plane at the airfield | Downloaded and changed | "Pilatus PC 12/47" by helijah, Sketchfab; CC BY 4.0 | Repainted white, scaled to its real 16.28 m span, textures halved |
| `environments/industrial_loop/art/depot/tractor_1980.glb` | A tractor unit in the yard | Downloaded and changed | "Semi Truck 1980" by Brian Trepanier (Sketchfab `CMBC`); CC BY 4.0 | `tools/art/convert_depot_models.py`: slimmed from 201,782 faces to 35,162 triangles, textures halved |
| `environments/industrial_loop/art/depot/trailer_dryvan.glb` | A dry-van trailer | Downloaded and changed | "Truck Trailer FREE" by NLM (Sketchfab `NLM-Group`); CC BY 4.0 | Slimmed to 20,000 triangles, its landing gear made a separate part |
| `environments/industrial_loop/art/depot/box_truck.glb` | A box truck | Downloaded and changed | "LCT 3000 '95 - Low poly model" by Daniel Zhabotinsky, Sketchfab; CC BY 4.0 | Textures halved |
| `environments/industrial_loop/art/town/sedan.glb` | The sedan on main street, and the family's car | Downloaded and changed | "Fairheaven LT '80 - Low poly model" by Daniel Zhabotinsky, Sketchfab; CC BY 4.0 | `tools/art/convert_town_models.py` |
| `environments/industrial_loop/art/depot/forklift.glb` | The shed's forklift | Downloaded and changed | "Warehouse Forklift Gameready" by Kamran Mughal (Sketchfab `absologixemployee`); CC BY 4.0 | Its carriage cut free to ride up the mast |
| `environments/industrial_loop/art/depot/pallet_jack.glb` | The pallet jack Ethan pushes | Downloaded and changed | "Pallet Jack" by FFeller, Sketchfab; CC BY 4.0 | Textures halved |
| `environments/industrial_loop/art/container_yard/top_loader/` | The container yard's top-loader | Downloaded and changed | "CONTAINER LOADER" by jinjinjin (Sketchfab `thejinjinjin`); CC BY 4.0 | Its spreader drawn in to a 20 ft box |
| `weapons/rifle/` | Ethan's M16 | Downloaded and changed | "M16 Assault Rifle" by jeandiz, Sketchfab; CC BY 4.0 | Scaled to 1.00 m, parts kept apart so the reload can move them |
| `weapons/pistol/` | The men's pistol | Downloaded and changed | Cut from bumstrum's "guard" (section 3); CC BY 4.0 | Written out as its own model by `tools/art/convert_patrol_guard.py` |

## 5. Buildings, props and plants

### Made for this game

Nothing downloaded is in these; each is built in Blender or in code by the script named.

| Asset | What it is | Origin | Made by |
| --- | --- | --- | --- |
| `missions/last_run/art/house/` | The family home and, in their own paint, its neighbours and the farmhouses | Made | `tools/art/build_family_house.py` (C82) |
| `missions/last_run/art/farm/` | A dairy barn and a concrete stave silo | Made | `tools/art/build_farm.py` |
| `environments/industrial_loop/art/container_yard/containers.glb` | The shipping containers | Made | `tools/art/build_containers.py` |
| `environments/industrial_loop/art/container_yard/container_codes.png`, `environments/industrial_loop/art/container_yard/container_lines.png`, `environments/industrial_loop/art/container_yard/container_panels.png` | The containers' owner codes and markings | Made | `tools/art/make_container_markings.py`, lettered in Barlow Condensed (section 7) |
| `environments/industrial_loop/art/racking/` | The shed's pallet racking and its ducts, with their labels, signs and faces | Made | `tools/art/build_racking.py`, `tools/art/build_shed_services.py`, `tools/art/make_rack_textures.py` |
| `environments/industrial_loop/art/fitout/` | The shed's fit-out and kit, with its signs, posters, clock face, dock numbers and labels | Made | `tools/art/build_shed_fitout.py`, `tools/art/build_shed_kit.py`, `tools/art/make_shed_signs.py` |
| `environments/industrial_loop/art/office/` | The lumber yard's site office | Made | `tools/art/build_site_office.py` |
| `environments/industrial_loop/art/streetlight/` | The street lamps | Made | `tools/art/build_streetlight.py` |
| `environments/harbour_flats/art/channel_buoy/channel_buoy.glb` | The harbour's green channel buoy "3", a USCG 5x11 lighted buoy: hull, tower, number panels, radar reflector, LED lantern | Made | `tools/art/build_harbour_props.py` (2026-12-18) |
| `environments/harbour_flats/art/traffic_cone/traffic_cone.glb` | The traffic cones marking off the harbour crane's working area: MUTCD 28 in, fluorescent orange with two white retroreflective bands, on a black base | Made | `tools/art/build_harbour_props.py` (2026-12-18) |
| `environments/harbour_flats/art/windsock/windsock.glb` | The airfield's windsock, an FAA L-807 size 2 wind cone: mast, frame, floodlights, obstruction light and sock | Made | `tools/art/build_harbour_props.py` (2026-12-18) |
| `environments/industrial_loop/art/trees/red_alder.glb` | Bare red alders | Made | `tools/art/build_red_alder.py`; its bark is derived (section 6) |
| `environments/industrial_loop/art/bollard.glb`, `environments/industrial_loop/art/crate.glb`, `environments/industrial_loop/art/pallet.glb` | The depot's bollards, crates and wooden pallets | Made | `tools/art/build_first_drive_art.py` |
| `environments/industrial_loop/art/depot/hazard_stripes.png` | Yellow and black stripes for bay 9's dock lift | Made | `tools/art/make_depot_textures.py` |
| `environments/industrial_loop/art/town/town_signs.png`, `environments/industrial_loop/art/town/store_interior.png`, `environments/industrial_loop/art/town/cage_mesh.png` | The gas station's and shops' signs (no real brand), the store's lit inside, a cage's mesh | Made | `tools/art/make_town_signs.py` |
| `environments/industrial_loop/art/road_signs.png` | The road's warning signs, chevrons and boards | Made | `tools/make_road_signs.py` |

### Downloaded and changed

| Asset | What it is | Origin | Source and licence | What we changed |
| --- | --- | --- | --- | --- |
| `environments/industrial_loop/art/depot/dock_door.glb` | The dock doors | Downloaded and changed | "Industrial Overhead Door" by Maxwell autodoors (Sketchfab `maihupronoob`); CC BY 4.0 | Wall, trim, tracks and springs removed, sized to the opening, slimmed |
| `environments/industrial_loop/art/depot/dock_seal.glb`, `environments/industrial_loop/art/depot/dock_leveller.glb` | The dock seals and levellers | Downloaded and changed | "Foam Pad Dock Seal" and "DLHH Electrohydraulic Dock Leveler" by Maxwell autodoors; CC BY 4.0 | Sized to the docks |
| `environments/industrial_loop/art/depot/pallet.glb` | Loaded pallets | Downloaded and changed | "Euro pallet photoscanned" by widthRider, Sketchfab; CC BY 4.0 | Sized as an American 48 x 40 in pallet, slimmed, made matte |
| `environments/industrial_loop/art/depot/office_chair.glb` | Office chairs | Downloaded and changed | "Office Chair" by Red Fox (Sketchfab `nokillnando`); CC BY 4.0 | Sized by its seat |
| `environments/industrial_loop/art/booth/models/draughtsman_chair/` | The gatehouse's tall chair | Downloaded and changed | The same "Office Chair" | Raised for a counter, a foot ring added |
| `environments/industrial_loop/art/depot/dumpsters.glb` | Dumpsters | Downloaded and changed | "dumpster" by YJ_, Sketchfab; CC BY 4.0 | Textures halved |
| `environments/industrial_loop/art/depot/carton.glb` | Cartons | Downloaded and changed | Poly Haven's "Cardboard Box 01" by Rahul Chaudhary; CC0 | Slimmed to 399 triangles, textures 512 px |
| `environments/industrial_loop/art/booth/models/dell_monitor/` | The booths' monitor | Downloaded and changed | "Monitor Dell P2314H" by GregorJan (Sketchfab `login166`); CC BY 4.0 | Sized to the real monitor |
| `environments/industrial_loop/art/booth/models/keyboard/`, `environments/industrial_loop/art/booth/models/mouse/` | Keyboard and mouse | Downloaded and changed | "PC Setup - Game Ready" by Melon Polygons (Sketchfab `Melonpolygons`); CC BY 4.0 | Only these two kept, cut from its one mesh |
| `environments/industrial_loop/art/booth/models/desk_phone/` | A desk phone | Downloaded and changed | "Corded Phone With Buttons" by dudecon, Sketchfab; CC BY 4.0 | Sized |
| `environments/industrial_loop/art/booth/models/walkie_talkie/` | A walkie-talkie | Downloaded and changed | "Walkie Talkie" by barism09, Sketchfab; CC BY 4.0 | Sized |
| `environments/industrial_loop/art/booth/models/ac_indoor_unit/` | A wall air conditioner | Downloaded and changed | "Indoor air conditioner unit" by Rylae Shylna (Sketchfab `risteralline`); CC BY 4.0 | Sized, textures reduced |
| `environments/industrial_loop/art/gates/barrier_cabinet/` | The boom barriers' cabinets | Downloaded and changed | "Automatic Boom Barriers" by Maxwell autodoors; CC BY 4.0 | Its arm and stripes removed (the game draws the arm) |
| `environments/industrial_loop/art/gates/gate_motor/` | The sliding gates' motors | Downloaded and changed | "Sliding Gate Motors - Residential" by Maxwell autodoors; CC BY 4.0 | Placed at its base |
| `environments/industrial_loop/art/gates/warning_light/` | Warning lights | Downloaded and changed | "Abandoned Factory Warning Light" by x4vier28 (Sketchfab `xs196441`); CC BY 4.0 | Its intact version kept, sized |
| `environments/industrial_loop/art/gates/led_flood/` | LED floodlights | Downloaded and changed | "LED Floodlight" by The Street Light Man (Sketchfab `thestreetlightman`); CC BY 4.0 | Sized, its yoke turned |
| `environments/industrial_loop/art/town/gas_pump.glb` | The gas station's pumps | Downloaded and changed | "Gas pump" by SavinienBerault, Sketchfab; CC BY 4.0 | `tools/art/convert_town_models.py` |
| `environments/industrial_loop/art/town/payphone.glb` | The store's payphone | Downloaded and changed | "Pay phone Scan MEDPOLY" by evan4129, Sketchfab; CC BY 4.0 | The same script |
| `environments/harbour_flats/art/harbour_crane/` | The harbour cranes | Downloaded and changed | "Harbor crane" by TGVMisterH, Sketchfab; CC BY 4.0 | Its glow removed, textures halved |
| `environments/industrial_loop/art/trees/mountain_hemlock.glb` | Mountain hemlocks | Downloaded and changed | "Realistic HD Mountain hemlock (21/43)" by PlantCatalog, Sketchfab; CC BY 4.0 | `tools/art/convert_roadside_trees.py` |
| `environments/industrial_loop/art/trees/young_firs.glb` | Young Douglas firs | Downloaded and changed | "Realistic fir trees pack (LODS, gameready)" by lolipop_1707, Sketchfab; CC BY 4.0 | The same script |
| `environments/industrial_loop/art/trees/western_red_cedar.glb` | Western red cedars | Downloaded and changed | "Western Red Cedar *Inspired* Tree - WINTER Ver." by SirSonat, Sketchfab; CC BY 4.0 | The same script |
| `missions/last_run/art/home/home_mailbox.glb` | The home's mailbox | Downloaded and changed | "Home US Mailbox" by glowbox3d, Sketchfab; CC BY 4.0 | One GLB, textures 1024 px WebP |
| `missions/last_run/art/home/home_bin.glb` | Wheelie bins | Downloaded and changed | "wheelie bin game asset" by sameegh779, Sketchfab; CC BY 4.0 | As above |
| `missions/last_run/art/home/home_scooter.glb` | Lily's scooter | Downloaded and changed | "Kid's Scooter" by pamruta, Sketchfab; CC BY 4.0 | As above |
| `missions/last_run/art/home/home_pole.glb`, `missions/last_run/art/home/home_pole_transformer.glb`, `missions/last_run/art/home/home_hydrant.glb`, `missions/last_run/art/home/home_rocking_chair.glb`, `missions/last_run/art/home/home_pot_tall.glb`, `missions/last_run/art/home/home_pot_low.glb`, `missions/last_run/art/home/home_fern_large.glb`, `missions/last_run/art/home/home_fern_small.glb`, `missions/last_run/art/home/home_flowers.glb`, `missions/last_run/art/home/home_hose.glb`, `missions/last_run/art/home/home_watering_can.glb`, `missions/last_run/art/home/home_planter.glb`, `missions/last_run/art/home/home_table_set.glb`, `missions/last_run/art/home/home_gnome.glb` | The street round the home: poles, a hydrant, a rocking chair, pots, ferns, flowers, a hose, a watering can, a planter, a table set, a gnome | Downloaded and changed | Poly Haven models (authors in [the ending's credits](game/features/missions/last_run/art/ATTRIBUTION.md)); CC0 | Each exported as one GLB, textures 1024 px WebP |

Credits files: [depot](game/features/environments/industrial_loop/art/depot/ATTRIBUTION.md),
[booth](game/features/environments/industrial_loop/art/booth/ATTRIBUTION.md),
[gates](game/features/environments/industrial_loop/art/gates/ATTRIBUTION.md),
[town](game/features/environments/industrial_loop/art/town/ATTRIBUTION.md),
[trees](game/features/environments/industrial_loop/art/trees/ATTRIBUTION.md),
[harbour](game/features/environments/harbour_flats/art/ATTRIBUTION.md),
[top-loader](game/features/environments/industrial_loop/art/container_yard/top_loader/ATTRIBUTION.md),
[the ending](game/features/missions/last_run/art/ATTRIBUTION.md).

### Downloaded as-is

Poly Haven models, CC0 (public domain), used as downloaded; only their files were renamed for what
they are (`tools/assets/name_polyhaven_assets.py`). Each `POLYHAVEN.md` lists every model with its
authors and its Poly Haven name.

| Asset | What it is | Origin | Source and licence |
| --- | --- | --- | --- |
| `environments/depot_yard/polyhaven/models/` | 15 models: a roller shutter door, a security light, a gutter, an air conditioner, a utility box, a trash can, a cardboard box, a steel drum, a road barrier, a chain-link fence, a manhole cover, an old tyre, a covered car, electricity poles, a fire hydrant | Downloaded as-is | Poly Haven, CC0 ([POLYHAVEN.md](game/features/environments/depot_yard/polyhaven/POLYHAVEN.md)) |
| `environments/industrial_loop/polyhaven/models/` | 12 models: a fern, dry branches, a tree stump, mossy rocks, a dead tree trunk, a rusted can, a gallon bottle, wine bottles, a trash bag, street seating, a propane tank, a utility box | Downloaded as-is | Poly Haven, CC0 ([POLYHAVEN.md](game/features/environments/industrial_loop/polyhaven/POLYHAVEN.md)) |
| `environments/industrial_loop/art/booth/models/security_camera/`, `environments/industrial_loop/art/booth/models/exterior_aircon_unit/`, `environments/industrial_loop/art/booth/models/wall_clock/`, `environments/industrial_loop/art/booth/models/office_notepads/`, `environments/industrial_loop/art/booth/models/modified_thermos/`, `environments/industrial_loop/art/booth/models/medical_box/` | The booths' camera, air conditioner, clock, notepads, thermos and first-aid box | Downloaded as-is | Poly Haven, CC0 ([POLYHAVEN.md](game/features/environments/industrial_loop/art/booth/POLYHAVEN.md)) |
| `environments/industrial_loop/art/dock_station/models/` | Bay 9's desk, clipboard and stationery | Downloaded as-is | Poly Haven, CC0 ([POLYHAVEN.md](game/features/environments/industrial_loop/art/dock_station/POLYHAVEN.md)) |

## 6. Textures and materials

The textures inside the models above belong to their models. These are the others.

| Asset | What it is | Origin | Source |
| --- | --- | --- | --- |
| `game/assets/textures/windshield/` | The windshield fog's colour, thickness and droplets | Made | `tools/make_fog_textures.py` (Assignment 5) |
| `game/effects/textures/` | The particle effects' exhaust puff, spray, rain streak, roof stream and water bead | Made | `tools/make_particle_textures.py` (Assignment 6) |
| `environments/industrial_loop/art/asphalt_albedo.png`, `environments/industrial_loop/art/asphalt_normal.png`, `environments/industrial_loop/art/concrete_albedo.png`, `environments/industrial_loop/art/concrete_normal.png` | Asphalt and concrete made from noise | Made | `tools/art/build_first_drive_art.py` |
| `environments/industrial_loop/art/wet_ground/` | The rain's ripples on wet ground | Made | `tools/art/make_ripple_data.py` |
| `ui/driving_hud/art/` | The mission map's ground, pictured from the game's own world | Made | `tools/art/bake_mission_map.py` |
| `environments/industrial_loop/art/conifer/` | The conifers' branch and deadwood cards | Downloaded and changed | Built by `tools/make_conifer_cards.py` from Poly Haven's "Fir Tree 01" twig atlas (Rob Tuytel, Rico Cilliers); CC0 |
| `environments/industrial_loop/art/trees/red_alder_bark_diff.jpg` | The red alders' grey bark | Downloaded and changed | `tools/art/make_alder_bark.py` from Poly Haven's "Chinese Hackberry Bark" (Charlotte Baglioni); CC0 |
| `environments/industrial_loop/art/depot/cladding_grey_diff_2k.jpg` | The depot's grey cladding | Downloaded and changed | `tools/art/make_depot_textures.py` from Poly Haven's "Box Profile Metal Sheet" (Amal Kumar); CC0 |
| `environments/depot_yard/derived/` | The same sheet turned grey for the depot yard | Downloaded and changed | `tools/assets/derive_textures.py` from the same; CC0 |
| `environments/depot_yard/polyhaven/textures/` | 7 sets: asphalt, worn concrete floor, box profile metal sheet, concrete wall, painted metal shutter, rusty metal plate, rubber tiles | Downloaded as-is | Poly Haven, CC0 ([POLYHAVEN.md](game/features/environments/depot_yard/polyhaven/POLYHAVEN.md)) |
| `environments/industrial_loop/polyhaven/textures/` | 16 sets: brushed concrete, bark, corrugated iron, forest leaves, rusted green metal, gravel, grass, painted brick, plaster, pine bark, rock, a pine door, stone walls, stair planks, tarred gravel, plank siding | Downloaded as-is | Poly Haven, CC0 ([POLYHAVEN.md](game/features/environments/industrial_loop/polyhaven/POLYHAVEN.md)) |
| `missions/last_run/art/home/textures/` | The home's concrete drive and paths | Downloaded as-is | Poly Haven's "Gravel Concrete 03", CC0 ([POLYHAVEN.md](game/features/missions/last_run/art/home/textures/POLYHAVEN.md)) |
| `game/tests/calibration/` | A normal map in both conventions, for a test that checks normal maps | Downloaded as-is | Poly Haven's "Box Profile Metal Sheet", CC0 ([ATTRIBUTION.md](game/tests/calibration/ATTRIBUTION.md)) |

## 7. Skies and the font

| Asset | What it is | Origin | Source and licence |
| --- | --- | --- | --- |
| `environments/depot_yard/polyhaven/hdris/` | The night sky over Blackridge | Downloaded as-is | Poly Haven's "Rooftop Night" by Greg Zaal; CC0 |
| `missions/last_run/art/sky/` | The ending's late-afternoon sky | Downloaded as-is | Poly Haven's "Lonely Road Afternoon (Pure Sky)", photographed by Dimitrios Savva and processed by Jarod Guest; CC0 |
| `ui/driving_hud/fonts/` | The lettering of the HUD, the cutscenes and the ending: Barlow Condensed SemiBold | Downloaded as-is | Copyright 2017 The Barlow Project Authors; SIL Open Font License 1.1 (`OFL.txt` beside it) |

## 8. Shaders

The three in `game/shaders/` marked "the author, by hand" are the author's own (Assignment 5);
the agents never edit that folder. The rest were written for the game by the agents at the
author's direction.

| Asset | What it draws | Origin | Written by |
| --- | --- | --- | --- |
| `game/shaders/foggy_windshield.gdshader` | Fog on the windshield | Made | The author, by hand |
| `game/shaders/night_cluster.gdshader` | The dashboard dimming at night | Made | The author, by hand |
| `game/shaders/hint_experiment.gdshader` | One image read as colour and as data | Made | The author, by hand |
| `game/shaders/standard_generated.gdshader` | A standard material as shader code | Made | Godot's converter; annotated by the author |
| `game/shaders/particles_generated.gdshader` | A particle process material as shader code | Made | Godot's converter; notes by Codex (Assignment 6) |
| `environments/industrial_loop/wet_ground.gdshader` | Wet ground in heavy rain: puddles, ripples, reflections | Downloaded and changed | Claude Code, with ripple and reflection functions adapted from "Rain Puddle Shader v3" by GloriousGlider8 (MIT), whose reflections come from marcelb's GodotSSRWater (MIT); both notices in its header |
| `environments/depot_yard/wet_ground.gdshader` | The depot yard's wet ground | Made | The agents |
| `environments/industrial_loop/wet_asphalt.gdshader` | Wet asphalt | Made | The agents |
| `environments/industrial_loop/industrial_wall.gdshader` | The industrial buildings' walls | Made | The agents |
| `environments/industrial_loop/hill_ground.gdshader` | The hills' ground and rock cuts | Made | The agents |
| `environments/industrial_loop/verge_grass.gdshader` | Roadside and lawn grass | Made | The agents |
| `environments/industrial_loop/conifer_needles.gdshader` | The conifers' branches | Made | The agents |
| `environments/industrial_loop/lamp_mist.gdshader` | Mist round the street lamps | Made | The agents |
| `environments/industrial_loop/retroreflector.gdshader` | Reflectors catching the headlights | Made | The agents |
| `environments/industrial_loop/chain_link.gdshader` | Chain-link fencing | Made | The agents |
| `environments/industrial_loop/thin_wire.gdshader` | Thin wire | Made | The agents |
| `environments/industrial_loop/shed_floor.gdshader` | The shed's trowelled concrete floor | Made | The agents |
| `environments/industrial_loop/art/container_yard/container_paint.gdshader` | The containers' paint and liveries | Made | The agents |
| `vehicles/freight_van/windshield.gdshader` | Rain, film and wiped water on the windshield | Made | The agents |
| `vehicles/freight_van/rain_drops.gdshaderinc` | Raindrops on glass, shared by the windows | Made | The agents |
| `vehicles/freight_van/side_glass.gdshader` | The side windows' glass | Made | The agents |
| `vehicles/freight_van/side_window_rain.gdshader` | Rain on the side windows | Made | The agents |
| `vehicles/freight_van/window_slide.gdshaderinc` | A side window sliding down | Made | The agents |
| `vehicles/freight_van/mirror_glass.gdshader` | The mirrors' glass | Made | The agents |
| `vehicles/freight_van/headlamp_lens.gdshader` | The headlamps lit behind clear glass | Made | The agents |
| `vehicles/freight_van/tail_lamp.gdshader` | The tail lamps lit | Made | The agents |
| `vehicles/freight_van/beam_mist.gdshader` | The headlights' haze in the rain | Made | The agents |
| `vehicles/freight_van/cockpit_screen.gdshader` | The dash screen | Made | The agents |
| `missions/last_run/house/painted_wood.gdshader` | The home's painted siding and trim | Made | Claude Code |
| `missions/last_run/house/asphalt_shingles.gdshader` | The home's shingle roofs | Made | Claude Code |
| `missions/last_run/house/window_interior.gdshader` | The home's windows, with rooms behind them | Made | Claude Code |
| `missions/last_run/road/crop_rows.gdshader` | Fields along the drive | Made | Claude Code |
| `missions/last_run/road/forested_hills.gdshader` | Forested hills on the horizon | Made | Claude Code |
| `cinematics/film_grade.gdshader` | The cutscenes' film look | Made | The agents |
| `ui/driving_hud/map_fade.gdshader` | The mission map fading at its edges | Made | The agents |
| `ui/menus/menu_blur.gdshader` | The game blurred behind the menus | Made | The agents |
| `game/effects/scatter_particle.gdshader` | A falling drop as a camera sees it, for the particle effects | Made | Claude Code (Assignment 6) |

## 9. Experiments

`game/experiments/` holds trials the export leaves out (`export_presets.cfg`).

| Asset | What it is | Origin | Source and licence |
| --- | --- | --- | --- |
| `game/experiments/hint_experiment/greys_3x1.png` | Three greys for the hint experiment | Made | `tools/make_hint_png.gd` (Assignment 5) |
| `game/experiments/headlights/beam_mist_trial.gdshader`, `game/experiments/headlights/lens_trial.gdshader` | Trials of the beams' haze and a lit lens | Made | The agents |
| `game/experiments/rain_puddles_v3/rain_puddles_v3.gdshader` | A ready-made puddle shader, tried as it comes | Downloaded as-is | "Rain Puddle Shader v3" by GloriousGlider8, godotshaders.com; MIT (in its header) |
| `game/experiments/rain_puddles_v3/ripple_data.png` | The ripple texture that shader needs | Made | `tools/art/make_ripple_data.py` |

## 10. Code, scenes and tools

Not counted above, all made for this game:

- **The story and the design:** the author's own: `docs/GAME_STORY.md`, `docs/GAME_DESIGN.md`
  and the decisions recorded in `docs/DESIGN_DECISIONS.md`.
- **Code and scenes:** every GDScript file (`.gd`), scene (`.tscn`) and resource (`.tres`) in
  `game/` other than the clip libraries above, the effects' scenes in `game/effects/`, and the
  tests in `game/tests/` and `tools/tests/`. Written by the agents at the author's direction:
  the game as found on 2026-10-28 (`e81ec92`) with Codex and Claude, and since then with Claude
  Code (commits marked "(agent)") and in places with Codex (Assignment 6's step 6; the dialogue
  revisions of 2026-12-13).
- **Tools:** every script in `tools/`, `scripts/` and `source_assets/audio/`. Two come from the
  course: `scripts/run-test.sh` is adapted from the course's test wrapper, and
  `game/tests/normal_map_check.gd` is the course's code with tab indentation.
- **The teaching projects** in `teach/` (Assignment 9, MIT, `teach/LICENSE`): written by the
  agents, except the learning objectives, the exercise designs and the tutorial's prose, which are
  the author's.

## 11. Downloaded, not in the game

`source_assets/` keeps the downloads' own records (`README.md` beside each) and, outside Git, the
raw files: the Sketchfab models before our changes (`source_assets/sketchfab/`), the Rocketbox
avatars and clips (`source_assets/rocketbox/`), the Mixamo characters and clips
(`source_assets/mixamo/`) and the ElevenLabs originals (`source_assets/audio/elevenlabs/`). Two
downloads are not in the game: a traffic cone (MaX3Dd, CC BY 4.0; the game's cones are built for
it, section 5), and the ending's first house ("Suburban House V2" by strielecki, CC BY 4.0),
replaced on 2026-12-17 by the house built for the game and removed on 2026-12-18.

## 12. Parts the game's scripts build

These parts are not files. The scripts below build them in code when the game runs, so they are
listed here and not counted in the summary. All are made for this game.
`tools/tests/check_assets.py` checks that each script exists and builds meshes. Where a script only
places downloaded models, its row says so.

| Script | What it builds | Origin |
| --- | --- | --- |
| `characters/dock_worker/dock_worker.gd` | The dock worker's clipboard and sheet, pen, barcode scanner and bolt seal | Made |
| `characters/patrol_guard/patrol_guard.gd` | Each patrol guard's torch and its beam | Made |
| `environments/depot_yard/depot_yard.gd` | The first depot: its ground, building blocks, docks, wall lamps, boundary and stacked boxes | Made |
| `environments/harbour_flats/airfield.gd` | The runway with its lights and numbers, the taxiway, apron floods, the hangar and its office | Made |
| `environments/harbour_flats/back_lots.gd` | The back lane, its gate posts and leaves, privacy screens and parked trailers | Made |
| `environments/harbour_flats/harbour_flats.gd` | The flats' land, quay walls and kerbs, the sea, the rim's embankment, the mouth's pile beacons | Made |
| `environments/harbour_flats/port_line.gd` | The port rail line's rails, sleepers and ballast; the level crossing's arms, lights and crossbucks | Made |
| `environments/harbour_flats/roadworks.gd` | The culvert works: jersey barriers, drums, road plates, work signs, arrow board, barrier lamps | Made |
| `environments/harbour_flats/rotating_beacon.gd` | The airfield's rotating beacon: its turning head and lenses | Made |
| `environments/harbour_flats/waterfront.gd` | The terminal's slab, access road, gatehouse, light masts, reefer units, bollards, fenders, berth lines | Made |
| `environments/industrial_loop/bus_stop.gd` | The bus shelter, its pull-off and footpath, and the solar camera over the crossing | Made |
| `environments/industrial_loop/chain_link_fence.gd` | Every chain-link fence: posts, mesh, barbed-wire arms and strands | Made |
| `environments/industrial_loop/compound.gd` | The warehouse compound's paving, booth island, bollards, gate, flood poles and stop lines | Made |
| `environments/industrial_loop/conifer_builder.gd` | The code-built Douglas firs: trunks with bark and branch cards | Made |
| `environments/industrial_loop/container_yard.gd` | The container yard's paving, high masts and floods, gate, keypad, top loader and bay lines | Made |
| `environments/industrial_loop/depot_detail.gd` | The first depot's dock doors: rubber seals, steel guides, bumpers, number plates and slats | Made |
| `environments/industrial_loop/depot_ground.gd` | The bigger depot's platform cut into the hill and the walls that hold the cut | Made |
| `environments/industrial_loop/dock_access.gd` | The transfer shed's dock stair with its rails and nosings, and its side door | Made |
| `environments/industrial_loop/dock_dressing.gd` | Each dock door's number placards, plates and hi-vis bands | Made |
| `environments/industrial_loop/dock_lift.gd` | Bay 9's scissor dock lift: platform, bridge lip, edge stripes and pendant control | Made |
| `environments/industrial_loop/dock_staging.gd` | The staged loads: cartons, stretch wrap, empty pallets, floor bay tape and labels | Made |
| `environments/industrial_loop/forest_floor.gd` | Places the downloaded ground plants in instanced batches (the plants themselves are downloads) | Made |
| `environments/industrial_loop/ghat_dressing.gd` | The valley road's roadside: delineators, barriers, the convex mirror and a landslide's debris | Made |
| `environments/industrial_loop/guard_booth.gd` | The gatehouse booths: walls, door, counter, ceiling light, CCTV mast and downpipes | Made |
| `environments/industrial_loop/hill_terrain.gd` | The terrain's road cuts through high ground | Made |
| `environments/industrial_loop/industrial_loop.gd` | The loop's ground and roads, lamp posts, town windows, the lumber yard and street furniture | Made |
| `environments/industrial_loop/office_block.gd` | Mission 2's office block: fire doors, fire escape, rails, key cabinet, coffee machine, exit signs | Made |
| `environments/industrial_loop/pallet_jack.gd` | The pallet jack's ratchet and hook in Ethan's hands | Made |
| `environments/industrial_loop/racking.gd` | The pallet racking's floor stripes, end guards and roof liner | Made |
| `environments/industrial_loop/roadside_forest.gd` | Places the downloaded roadside trees in instanced batches, with saplings and stand-ins | Made |
| `environments/industrial_loop/roadside_grass.gd` | The verges' grass blades, built and scattered in instanced batches | Made |
| `environments/industrial_loop/shed_fitout.gd` | The shed's unit heaters with their flues and gas drops, and the fit-out overhead | Made |
| `environments/industrial_loop/shed_kit.gd` | The shed's safety kit: signs on rods, charging marks, the exit stair and its rails | Made |
| `environments/industrial_loop/shed_sounds.gd` | The desk radio the shed's music plays from | Made |
| `environments/industrial_loop/sliding_gate.gd` | Every cantilever sliding gate: leaf, rails, rollers, posts, motor and warning lamp | Made |
| `environments/industrial_loop/town_station.gd` | The gas station and main street: canopy, forecourt, store front, price sign, benches, bins | Made |
| `environments/industrial_loop/transfer_building.gd` | The transfer shed's building: gables, dock doors and floor, dock lights, downpipes | Made |
| `environments/industrial_loop/transfer_shed.gd` | The shed's way in: spur road, kerbs, barrier arm, bollards, fence and stop line | Made |
| `environments/industrial_loop/transfer_yard.gd` | The bigger depot's yard: kerbs, bay numbers, wheel chocks, walkway rails and signs | Made |
| `environments/industrial_loop/warehouse.gd` | The compound's tilt-up warehouses: walls, dock doors, bumpers, lights and downpipes | Made |
| `environments/industrial_loop/yard_vehicles.gd` | The wheel chocks under the yard's parked vehicles | Made |
| `missions/last_run/epilogue.gd` | The ending's worn concrete, lawns and slabs | Made |
| `missions/last_run/epilogue_drive.gd` | The drive's fence posts and wires along the road | Made |
| `missions/last_run/home_dressing.gd` | The home's street: sidewalks, drives, lawns, fences and power line wires | Made |
| `missions/last_run/lawn_grass.gd` | The lawns' mowed grass blades, in instanced batches | Made |
| `missions/last_run/office_scene.gd` | The hangar office: desk, chair, desk lamp, backpack and door leaf | Made |
| `missions/last_run/road/road_life.gd` | The drive's ground, fields, hay bales, signs, pennants and hills | Made |
| `missions/night_freight/crossing_cleanup.gd` | The tarp Adrian's men cover the struck man with | Made |
| `missions/the_wrong_cargo/window_scene.gd` | The opened pallet seen through the window: case sides, lid planks, foam, cut wrap, coffee cup | Made |
| `ui/ai_debug/ai_debug_view.gd` | The F3 debug view's sight cones and lines | Made |
| `ui/driving_hud/mission_map.gd` | The 3D mission map's ground and picture | Made |
| `vehicles/forklift/forklift_truck.gd` | The forklift's blue warning spot and steering knob | Made |
| `vehicles/freight_train/freight_train.gd` | The train's headlights, ditch lights, number boards and radiator fans | Made |
| `vehicles/freight_van/mirror_glass.gd` | The van mirrors' glass, cut to the model's mirror heads | Made |
| `vehicles/freight_van/van_hold.gd` | The van's hold: floor, side walls, bulkhead, roof and wheel arches | Made |
| `vehicles/freight_van/van_presentation.gd` | The van's glass, mirrors, cabin lamp, bolt seal, moon roof and rain stops | Made |
| `vehicles/freight_van/wiper.gd` | The wiper arms and blades | Made |
| `vehicles/oncoming_van/oncoming_van.gd` | The oncoming van's number plates and headlight beams | Made |
| `vehicles/scripted_suv/scripted_suv.gd` | The black SUVs' lamp lenses | Made |
| `game/shared/components/mesh_builder.gd` | The shared helper that builds the boxes and cylinders the scripts above use | Made |
