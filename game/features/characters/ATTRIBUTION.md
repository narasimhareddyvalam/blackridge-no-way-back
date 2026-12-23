# Character attribution

`ethan/ethan.glb` and `pedestrian/pedestrian.glb`, with the textures Godot extracts next to
them, are made from Adobe Mixamo characters and animations:

- **Source:** Adobe Mixamo, https://www.mixamo.com
- **Ethan:** Mixamo character "Ch33", with the animations Breathing Idle, Walking, Walking
  Backwards, Running, Entering Car and Exiting Car (decision C28), and Pushing and Push Stop
  for bay 9's pallet jack (added on 2026-11-12, Phase 2's step 2e, #240).
- **The pedestrian:** Mixamo character "Ch01", with Hit By Car, and Ethan's Walking and
  Breathing Idle (the idle added on 2026-11-01, Run 22, for waiting at the bus stop).
- **Licence:** Adobe's Mixamo terms. They are free to use in games, including games that
  are sold, and may not be shared on their own. The author accepted that this public
  repository makes them downloadable (decision C27).

## Changes

Claude Code converted the downloads with `tools/art/convert_mixamo.py` on 2026-10-31, at the
author's request:

- **Materials:**
  - each part (skin, suit, shirt, tie, belt, trousers, shoes, hair) has its own copy of the
    shared material, with its own roughness;
  - nothing is metallic, and Mixamo's gloss and specular maps are dropped, because they
    made the clothes look like plastic;
  - hair and eyelashes are clipped at half alpha.
- **The pedestrian's polo:** tinted from light grey to charcoal, so he is hard to see at
  night.
- **Textures:** halved from 4096 to 2048 pixels and stored as WebP.
- **Bones:** renamed to one prefix, so either character can play the other's animations.
- **Walk and run:** they play in place, and the game moves the character.
- **The pedestrian at real size (2026-11-01):** Mixamo's 1/100 scale and 90-degree turn are
  baked into his skeleton, so his physics ragdoll can attach to it. In the game Hit By Car now
  gives only his standing pose; the hit itself is physics.
- **Pushing and Push Stop (2026-11-12):** Pushing plays in place like the walk; Push Stop's
  forward travel is taken out at every sixth frame, and the game moves Ethan by the same
  amounts. His hands are held to the pallet jack's handle in the game, not in the clips.
- **Panic (2026-12-20):** `game/animations/ethan_panic.tres`, keyed by
  `tools/art/make_panic_clip.py` over the seated pose the shock starts from (the last frame of
  Entering Car): his fast breaths, his head's dip and shake, and his hands' tremble at the wheel.
  The base pose stays under Mixamo's terms; the keys are this game's.

The source downloads are described in `source_assets/mixamo/README.md`.

## The gate guard

`guard/guard.glb`, with the textures Godot extracts next to it, is made from the Microsoft
Rocketbox avatar library (decision C55):

- **Source:** https://github.com/microsoft/Microsoft-Rocketbox: the avatar
  `Assets/Avatars/Professions/Security_Male_01` and the animation
  `Assets/Animations/all_animations_max_motextr_static/m_sit_chair_breathe_01.max.fbx`,
  downloaded on 2026-11-11 (`source_assets/rocketbox/README.md`).
- **Licence:** MIT, copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`). Free for
  any use, including a game that is sold, if the copyright and licence notice go with it; the
  in-game credits carry them.

### Changes

Claude Code converted the downloads with `tools/art/convert_rocketbox.py` on 2026-11-11, at the
author's request:

- **The clip:** baked onto him bone by bone, because a Rocketbox clip's rest pose is its own
  first frame: each bone turns as the clip turns it, on his own bone lengths. It is named
  `SitIdle-loop`, which Godot loops as `SitIdle`.
- **Placement:** turned to face the model's front and moved so that his shoes stand at its
  origin, under his hips.
- **Materials:** one roughness per part (head 0.56, uniform 0.72, kit 0.5); Rocketbox's specular
  maps are dropped and nothing is metallic.
- **Textures:** halved from 2048 to 1024 pixels and stored as WebP.
- **In the game:** he sits at the gate booth's counter, and a `LookAtModifier3D` turns his head
  (`transfer_shed.gd`).

## The dock worker

`dock_worker/dock_worker.glb`, with the textures Godot extracts next to it, is made from the
Microsoft Rocketbox avatar library (decision C58):

- **Source:** https://github.com/microsoft/Microsoft-Rocketbox: the avatar
  `Assets/Avatars/Professions/Construction_Male_08` and the animations
  `Assets/Animations/all_animations_max_motextr_static/m_idle_neutral_01.max.fbx`,
  `Assets/Animations/all_animations_max_motextr_xy/m_walk_neutral_01.max.fbx` and
  `Assets/Animations/all_animations_max_motextr_static/m_try_door_outwards.max.fbx`,
  downloaded on 2026-11-11 (`source_assets/rocketbox/README.md`).
- **Licence:** MIT, copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`), as for
  the gate guard; the in-game credits carry the notice.

### Changes

Claude Code converted the downloads with `tools/art/convert_rocketbox.py` on 2026-11-11, at the
author's request:

- **The clips:** each baked onto him bone by bone, as the guard's is, and named `Idle-loop`,
  `Walk-loop` (the walk in place, its forward motion taken out in the library) and `Seal`, which
  Godot imports as the looping `Idle` and `Walk` and the one-shot `Seal`.
- **Placement:** moved so that his shoes stand at the origin, under his hips; he already faces
  the model's front.
- **Materials:** one roughness per part (head 0.56, work suit 0.72, hard hat 0.35); Rocketbox's
  specular maps are not used and nothing is metallic.
- **Textures:** halved from 2048 to 1024 pixels and stored as WebP.
- **In the game:** he comes out of the transfer shed's side door to seal a loaded van's doors
  at bay 9 and walks back in (`dock_worker.gd`, `transfer_shed.gd`).

## The forklift driver

`forklift_driver/forklift_driver.glb`, with the textures Godot extracts next to it, is made from
the Microsoft Rocketbox avatar library (part G of step 5 of #253; the author chose him from the
library's previews, #303):

- **Source:** https://github.com/microsoft/Microsoft-Rocketbox: the avatar
  `Assets/Avatars/Professions/Construction_Male_07` and the animation
  `Assets/Animations/all_animations_max_motextr_static/m_sit_table_idle_neutral_01.max.fbx`
  (already here for the dock worker), the avatar downloaded on 2026-11-16
  (`source_assets/rocketbox/README.md`).
- **Licence:** MIT, copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`); the
  in-game credits carry the notice.

### Changes

Claude Code converted the download with `tools/art/convert_rocketbox.py` (its `forklift_driver`
job) on 2026-11-16, at the author's request:

- **The clip:** the seated idle at a table baked onto him bone by bone, named `SitIdle-loop`
  (Godot imports it as the looping `SitIdle`), his arms forward.
- **Materials and textures:** as the dock worker's: one roughness per part (head 0.56, work
  suit 0.72, hard hat 0.35), no specular maps, textures halved to 1024 pixels as WebP.
- **In the game:** seated on the shed's forklift, his hands set on its wheel and his feet on its
  plate by two-bone IK and his head turned the way he backs (`forklift_truck.gd`,
  `look_travel.gd`).

## The compound's booth guard

`compound_guard/compound_guard.glb`, with the textures Godot extracts next to it, is made from the
Microsoft Rocketbox avatar library (Mission 2's step 5, part A, added on 2026-11-18;
`docs/PHASE_BRIEF.md`, "The guard"):

- **Source:** https://github.com/microsoft/Microsoft-Rocketbox: the avatar
  `Assets/Avatars/Professions/Security_Female_01` and the animation
  `Assets/Animations/all_animations_max_motextr_static/f_sit_chair_breathe_01.max.fbx`
  (`source_assets/rocketbox/README.md`).
- **Licence:** MIT, copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`); the
  in-game credits name her and carry the notice.

### Changes

Claude Code converted her with `tools/art/convert_rocketbox.py` (its `compound_guard` job):

- **The clip:** the seated breathing idle baked onto her bone by bone, named `SitIdle-loop`.
- **Her pistol:** left out, its faces cut in the converter, as Mission 2 has no guns (C51).
- **Materials and textures:** one roughness per part (head 0.56, uniform 0.72, hat 0.6);
  textures halved to 1024 pixels as WebP; turned to face the model's front.
- **In the game:** seated in the warehouse compound's gate booth (`compound.gd`), a stand-in (D6).

The entry was added on 2026-12-18, when `ASSETS.md` was written: she had been credited in the
game's credits and in `docs/PHASE_BRIEF.md`, but not here.

## The compound's patrol guards (Mission 2's step 6, #358)

- **Model:** "Security Guard - Rigged 3D Model" by qsardor57913,
  https://sketchfab.com/3d-models/1e3307732bbf4453b30f021bfec5bcaf (fetched 2026-11-21 through
  the Blender MCP add-on's Sketchfab import, `source_assets/sketchfab/29_security_guard/`).
- **Licence:** CC BY 4.0 (Sketchfab's "CC Attribution"); the in-game credits name the author
  ("THE COMPOUND'S PATROLS").

### Changes

Claude Code converted it with `tools/art/convert_patrol_guard.py` on 2026-11-21, at the author's
word to choose the best real-life patrol guard (#358):

- **The rig:** the Sketchfab suffixes dropped from the bone names; scaled to 1.80 m and stood with
  his shoes at the origin.
- **The clips:** Ethan's own Mixamo idle, walk and run (`source_assets/mixamo/`) baked onto him
  as turns from the T-pose, the walk and run in place (`Idle`, `Walk`, `Run`).
- **Materials:** one roughness (0.78), nothing metallic, textures halved to 1024 pixels as WebP.
- **In the game:** `patrol_guard.gd`, a stand-in (D6) with a torch on his left epaulette.

## The men at the harbour (Mission 3's step 3, #359)

- **Model:** "guard" by bumstrum, https://sketchfab.com/3d-models/9f146fae6af1482ab6bff56ed5677c28
  (fetched 2026-11-21 through the Blender MCP add-on's Sketchfab import,
  `source_assets/sketchfab/32_syndicate_man/`).
- **Licence:** CC BY 4.0 (Sketchfab's "CC Attribution"); the in-game credits name the author
  ("THE MEN AT THE HARBOUR").

### Changes

Claude Code converted it with `tools/art/convert_patrol_guard.py` (its `syndicate_man` job) on
2026-11-21, at the author's word to finish Mission 3 (#359):

- **The rig:** its bones mapped to Ethan's Mixamo names (the `BUMSTRUM` map), its A-pose limbs
  aligned before baking, scaled to 1.80 m with his shoes at the origin.
- **The clips:** Ethan's own Mixamo idle, walk and run, the hips scaled by height, so he walks at
  1.738 m/s and runs at 4.943 m/s as the patrol guards do; and Mixamo's "Hit By Car" as `Fall`
  (Mission 3's step 6), for a man put down at the airfield, no gore; and "Male Sitting Pose" as
  `Sit` (step 8), for the unidentified watcher at a sedan's wheel in the ending, his face never
  shown.
- **In the game:** the ambush at berth 2 (`ambush.gd`) and Adrian's men at the airfield
  (`armed_guard.gd`), a stand-in archetype that patrols, sees, hears, chases and shoots.
- **His pistol:** written apart (`game/features/weapons/pistol/pistol.glb`, 0.034 by 0.136 by
  0.180 m, a compact handgun's size) and scaled with him.
- **Materials:** textures halved to 1024 pixels as WebP.

## Maya and Lily (Mission 3's step 4, #359)

- **Models:** Female_Adult_07 (Maya) and Female_Child_01 (Lily) from the Microsoft Rocketbox
  avatar library, with its clips f_idle_nervous_01, f_gestic_talk_sad_01,
  f_gestic_talk_femalestressed_01, f_idle_breathe_01 and f_walk_neutral_01
  (`source_assets/rocketbox/`).
- **Licence:** MIT, Copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`); the
  in-game credits name both ("MAYA AND LILY").

### Changes

Claude Code converted them with `tools/art/convert_rocketbox.py` (its `maya` and `lily` jobs) on
2026-11-21:

- **Maya:** 8,308 triangles; her see-through part (`f007_opacity`) alpha-blended; normal maps
  kept.
- **Lily:** scaled from 1.43 m to 1.12 m, a five-year-old's height; her Bip02 bones renamed
  Bip01 for the clips; 7,102 triangles.
- **Lily, 2026-12-19** (the author: "i want to do rig animation for lily walk"): her Rocketbox body,
  exported in its T-pose, rigged by Mixamo's auto-rigger on the author's account, with the clips
  the author chose there: Sad Idle, Sad Walk and Jogging (Adobe's Mixamo terms, as Ethan's).
  `tools/art/convert_mixamo.py` (its `lily` job) builds her; her Rocketbox textures and roughness
  are kept. The Rocketbox clips f_idle_breathe_01 and f_walk_neutral_01 are no longer hers.
- **Materials:** textures halved to 1024 pixels as WebP.

## Adrian (Mission 3's step 7, #359)

- **Model:** Business_Male_03 from the Microsoft Rocketbox avatar library, with its clips
  m_idle_angry_01, m_gestic_talk_excited_01 and m_walk_neutral_01 (`source_assets/rocketbox/`),
  chosen by Claude Code from the library's seven business men as the one in a charcoal suit and
  tie who reads as in his forties (the brief: "Adrian Vale (forties, dark coat)").
- **Licence:** MIT, Copyright (c) 2020 Microsoft; the in-game credits name him ("MAYA, LILY AND
  ADRIAN").

### Changes

Claude Code converted him with `tools/art/convert_rocketbox.py` (its `adrian` job) on
2026-11-22: 7,810 triangles; normal maps kept; textures halved to 1024 pixels as WebP. In the
game (`adrian.gd`) his right arm is raised by IK to draw the men's pistol.

## The places' key workers

`customer/customer.glb`, `mechanic/mechanic.glb`, `loader/loader.glb`, `watchman/watchman.glb`
and `pilot/pilot.glb`, each with the textures Godot extracts next to it, are made from the
Microsoft Rocketbox avatar library (rework Plan E part 4; spec §10: background people are Claude
Code's call, cast from the library's previews; Pilot_Male_01 kept as the pilot, Claude Code's
pick at the author's word, 2026-12-17). A clerk (Female_Adult_02), never placed, was removed at
the author's word on 2026-12-18.

- **Source:** https://github.com/microsoft/Microsoft-Rocketbox: the avatars
  `Assets/Avatars/Adults/Male_Adult_04` (the man
  fuelling), `Professions/Construction_Male_05` (the mechanic), `Professions/Delivery_Male_01`
  (the loading driver), `Adults/Male_Adult_05` (the watchman) and `Professions/Pilot_Male_01`
  (the pilot), downloaded on 2026-12-17, and the animations already here
  (`source_assets/rocketbox/README.md`).
- **Licence:** MIT, copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`); the
  in-game credits carry the notice.

### Changes

Claude Code converted them with `tools/art/convert_rocketbox.py` (its `customer`, `mechanic`,
`loader`, `watchman` and `pilot` jobs) on 2026-12-17: 6,800-8,940 triangles each;
normal maps kept; textures halved to 1024 pixels as WebP; the mechanic's hard hat deleted with
its faces (a mechanic at a depot wears none).

## The deer on the hill road (rework Plan E part 7, spec §6.1)

- **Model:** "Realistic Animated Doe 3D Model" by WildMesh 3D,
  https://sketchfab.com/3d-models/realistic-animated-doe-3d-model-b6172618aa304473a4cf7b9246c0a218
  (fetched 2026-12-17 through Sketchfab's download API with the author's key in the Blender MCP
  add-on, `source_assets/sketchfab/35_doe/`).
- **Licence:** CC BY 4.0 (Sketchfab's "CC Attribution"; commercial use allowed); the in-game
  credits name the author ("THE DEER ON THE HILL ROAD").

### Changes

Claude Code converted it with `tools/art/convert_deer.py` on 2026-12-17, at the author's word
("The deer: get a realistic animated one ... do it for me"):

- **The rig:** the Sketchfab conversion's mirror undone (an empty scaled -1 on every axis and
  turned half round, a left-right flip that would turn her inside out in Godot), and a stray hidden
  icosphere dropped.
- **Her size:** scaled to a white-tailed doe's 0.90 m at the withers, her hooves at the origin,
  facing -Y (a glTF model's front).
- **The clips:** twelve of her 55 kept: WalkSlow, Walk, Trot, Run, Sprint, Idle, Breathe and Graze
  looping; JumpStand, SprintStart and the two turns once. Their travel stays on her root
  bone, RigRoot_01, and the game moves her by it.
- **Textures:** written as WebP, compressed for the GPU in Godot.
- **In the game:** `deer/deer.gd`, placed by Mission 1 (`night_freight/first_drive.gd`).

## The gas station's cashier (2026-12-20)

`cashier/cashier.glb`, with the textures Godot extracts next to it, is made from the Microsoft
Rocketbox avatar library, at the author's word ("add a new cashier character", 2026-12-20). She is
the avatar once converted as the station's clerk and removed unplaced on 2026-12-18, now placed
behind the store's counter.

- **Source:** https://github.com/microsoft/Microsoft-Rocketbox: the avatar
  `Assets/Avatars/Adults/Female_Adult_02` and the animations
  `Assets/Animations/all_animations_max_motextr_static/f_idle_breathe_01.max.fbx` (her idle) and
  `m_documents_take.max.fbx` (taking his money, as the dock worker takes a document), downloaded
  earlier (`source_assets/rocketbox/README.md`).
- **Licence:** MIT, copyright (c) 2020 Microsoft (`source_assets/rocketbox/LICENSE.md`); the
  in-game credits carry the notice.

### Changes

Claude Code converted her with `tools/art/convert_station_store.py`, which runs
`convert_rocketbox.py`'s own steps with her job: 8,940 triangles, 80 bones; the clips Idle-loop
(looping, as Idle) and Take (once); normal maps kept; textures halved to 1024 pixels as WebP. In the
game `cashier.gd` plays them: Idle, and Take when Ethan pays at the counter.
