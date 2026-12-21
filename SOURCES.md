# SOURCES

The final project (Assignment 10) comes first, then Assignment 9's work, then Assignment 7's (tag
`a7`), then Mission 2's (the final project's Phase 2), then Assignment 6, whose graded copy is at
tag `a6`. Assignment 5's record
follows with its text unchanged; its graded copy is at tag `a5`.

# Final project (Assignment 10) — from brief to export (2026-10-28 to 2026-12-20)

## Tools

| Tool | Version | What it did |
| --- | --- | --- |
| Godot Engine | 4.7.2 stable (standard), Forward+ on Metal | The game, its tests and its export (MIT) |
| Claude Code | Anthropic's Claude; the final stretch with Claude Opus 5.5 | Wrote most of the code, tests, tools and documents at the author's direction, in sessions that each end in `HANDOFF.md` |
| OpenAI Codex | | Set up the repository in October 2026 (`AGENTS.md`, `docs/CLAUDE_HANDOFF.md`) and a few later steps |
| ElevenLabs | Sound Effects API, 2026-12-18, the author's key, on the author's paid plan | The author generated the 97 sound effects with it, 40 (C80) and then 57 more (C85), from Claude Code's prompts (`docs/AUDIO.md`); originals in `source_assets/audio/elevenlabs/`; a paid plan includes a commercial licence (ASSETS.md, section 1) |
| Blender | 5.2.2 LTS, run by scripts | Built the house, the farm, the van's fittings; converted every downloaded model (`tools/art/`) |
| Blender MCP | | Searched and imported Sketchfab and Poly Haven models into Blender |
| ffmpeg | 8.0.1 | Readied the sounds: mono, trimmed, loops joined in step |
| Python | 3.14, numpy 2.5, Pillow 12.3 | The tools in `tools/`, the checks in `tools/tests/` |
| Frictional | `ad1df6f` (github.com/nikbearbrown/frictional) | The course's audit, run on this repository before submitting |
| Walker's `prompts/zelda-gdd.md` | github.com/nikbearbrown/walker | The rules GDD.md follows: statuses kept apart, stable IDs |
| Brutalist | `ecb63431` (~/Desktop/brutalist.art), the course's workflows `godot-waikthrough` and `godot-gdd`, walker modifier | The two final films, `claude-liam-blackridge-walkthrough.mp4` and `claude-liam-blackridge-gdd.mp4` (README.md, "Demo films and the build"); their records in `youtube/claude-liam-blackridge-walkthrough/` and `youtube/claude-liam-blackridge-gdd/` |
| Kokoro | `kokoro_onnx`, voice `am_onyx` (Liam), run locally | The films' narration, through Brutalist |
| Remotion | 4.0.550 (upgraded from 4.0.535 with the author's OK, 2026-12-20) | Rendered Film 2's scenes, through Brutalist |
| Cursor | | The editor the author wrote FRICTIONAL.md's notes, SOURCES.md's disclosure and SUBMISSION.md's summary in |

## Assets

[ASSETS.md](ASSETS.md) sorts every asset in the game by origin (made for this game, generated,
downloaded and changed, downloaded as-is), with its source and licence;
`tools/tests/check_assets.py` checks that it covers every file in `game/`. Every downloaded or
generated asset is also credited beside it, with its source and licence:
`game/features/characters/ATTRIBUTION.md` (the cast: Mixamo animations, Microsoft Rocketbox avatars
under MIT, Sketchfab models under CC BY 4.0), the `ATTRIBUTION.md` files in
`game/features/environments/*/art/`, `game/features/missions/last_run/art/`,
`game/features/vehicles/freight_van/art/*/`, `game/features/weapons/rifle/` and
`game/features/audio/` (the sounds), and the
`POLYHAVEN.md` files (CC0; each lists its catalog ID beside the local name). The HUD's font is
Barlow Condensed (SIL Open Font License, `game/features/ui/driving_hud/fonts/OFL.txt`). The house,
the barn and silo, the signs and the generated textures were made for this game by its scripts.
The 97 sound effects the author generated with ElevenLabs, on the author's paid plan, are the van,
the doors, the phone and the footsteps, then the fight, the menus' cues, the places, the scenes'
events and the ending's afternoon; the other 30 sounds were made in code. No asset's licence is
known to be unresolved.

## Human and AI contributions

- **The author:** the story and the game's design; every decision recorded in
  `docs/DESIGN_DECISIONS.md` (C11 to C85: the realism bar, four missions, the camera, the house
  built for the game, the play screen, the sounds, the props made for the game); the shaders of
  Assignment 5; the 97 sound effects, generated with ElevenLabs on the author's own paid plan and
  credits; approving each step and judging how the game looks, sounds and plays.
- **Claude Code:** the code, scenes, tests, tools, documents and audits, each at the author's
  direction and approval; the naming pass; the guards' audit and its fix; the prompts for the
  sound effects and the script that sends them and readies each one; the export and its records;
  drafts of GDD.md and the final CHANGE-BRIEF.md for the author's review.
- **What the author accepted, changed or rejected:** recorded per step in
  `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` and `docs/DESIGN_DECISIONS.md`; for example, the author
  rejected the Rocketbox patrol guards (#321) and the hands in the cab (#355), kept the copyright
  licence over MIT, and chose the clean-up of the repository's top level.
- **Playtesters:** none besides the author is recorded.

## Labor-separation disclosure

### Stage of labor separation reached

I reached a supervised, AI-assisted development workflow in which I retained responsibility for the project's direction, design decisions, review and approval, while Claude Code carried out much of the implementation and supporting documentation.

This was not a process in which I delegated the project and accepted whatever was produced. I established the requirements, chose between alternatives, set constraints, reviewed the results and requested changes when the implementation did not meet the intended standard. I also made substantial contributions directly, including the game's story and design, the Assignment 5 shaders, the 97 sound effects generated through my own ElevenLabs account, and the tutorial explanations for Assignment 9.

Claude Code produced most of the game's code, scenes, tests, tools and technical documents. I directed that work through prompts and recorded the decisions, approvals, changes and rejections in `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` and `docs/DESIGN_DECISIONS.md`. I used Codex for the repository's initial setup and selected later work. I did not treat generated output as automatically correct: I reviewed the results and used tests, audits and visual inspection to identify problems.

The division of work was therefore between my responsibility for what the game should become and whether the results were acceptable, and AI assistance with much of the technical execution. I disclose that distinction rather than presenting AI-generated implementation as code I personally wrote.

### Five Supervisory Capacities

**1. Plausibility Auditing (PA)**

I judged the result against the experience I wanted to create, not simply whether a feature technically existed. During the December 17 home-screen and route work, for example, I felt that the house looked too much like a model house and that the GPS route looked too pink and too wide. I asked for a more believable result, changed the route to orange and constrained its width so it would not exceed the road. These decisions show that I was evaluating the experience before accepting the implementation. The related work is recorded in `FRICTIONAL.md` and the design decisions around C80–C83.

**2. Problem Formulation (PF)**

I translated visual and gameplay intentions into constraints that could guide implementation. Assignment 5 provides a clear example: I established the shader brief, its visual targets, material plan and predictions before implementation. I specified the intended night-time presentation and the foggy-windshield effect, then reviewed the results against those expectations. The brief and shader work are recorded in Assignment 5's `CHANGE-BRIEF.md` (tag `a5`), including commit `2729c26`, and the shader implementations include `c055037` and `3bac73e`.

**3. Tool Orchestration (TO)**

I directed work in stages rather than treating the project as one large implementation request. I sequenced tasks, established what needed to be completed first, and used handoff documents to preserve context between sessions. The November 4 planning and handoff work is one example (`b4650fd`). The final stretch followed the same approach: I approved the direction, reviewed the intermediate results and then moved on to the next set of work. The task sequencing and handoffs are documented in `FRICTIONAL.md`, `HANDOFF.md` and the relevant session records.

**4. Interpretive Judgment (IJ)**

I made decisions about what the player should understand and what information the game should communicate. During the December story and dialogue revisions, I wanted conversations to connect more clearly to the characters and events rather than feel disconnected from the story. I also retained the father and pedestrian elements when choosing to continue the original story one mission at a time. These decisions involved judging whether the narrative communicated the intended context, not merely whether dialogue could be added. The relevant decisions and revisions are recorded around C69–C77.

**5. Executive Integration (EI)**

I held the semester's layers toward one game. On October 28, I moved the project toward the 3D driving and thriller direction that became *Blackridge: No Way Back*, rather than continuing with the earlier 2D horror direction. I also maintained the distinction between my contributions and AI-generated work, recorded the sources and licences of external assets, and rejected suggestions that did not fit the project. Examples include rejecting the proposed Rocketbox patrol guards and removing Ethan's hands from the cab after seeing them. I kept the asset credits and contribution records as part of the project rather than treating attribution as an afterthought.

These capacities were not separate steps that happened only once. They were part of an ongoing process of deciding what to build, communicating constraints, directing implementation, evaluating results and taking responsibility for what I accepted into the project.

# Assignment 9 — Teach one game-AI technique (2026-12-11 onward)

## Code and assets

- **The behaviour tree, the suspicion meter, the guards' trees, the debug view, the tests and the
  cost script:** written for this project by Claude Code (Anthropic's Claude, through Claude
  Code), reviewed and directed by the author. No third-party code. The behaviour tree's node
  types follow the standard Selector/Sequence/Condition/Action design described in the sources
  below; no code was copied from them.
- **`teach/starter/` and `teach/solution/`:** the same code, cut down. The scenes use Godot
  primitives only (boxes and capsules); there are no downloaded assets, so everything in `teach/`
  can be shared with a learner. Licence: MIT, `teach/LICENSE`.
- **The guards' models in the game** are unchanged: qsardor57913's security guard and
  bumstrum's "guard" (CC BY 4.0), as recorded below and in
  `game/features/characters/ATTRIBUTION.md`.

## Sources cited in the tutorial, the report and the film

Each was found and checked to exist on 2026-12-12. Quote only what they say.

- Damián Isla, "Handling Complexity in the *Halo 2* AI", GDC 2005 proceedings, published on
  Gamasutra (now Game Developer), 11 March 2005:
  https://www.gamedeveloper.com/programming/gdc-2005-proceeding-handling-complexity-in-the-i-halo-2-i-ai
  It describes Halo 2's AI as a hierarchical structure he calls a "behavior DAG", with about 50
  behaviours. It is the case usually cited for behaviour trees in games; the film and the
  tutorial say "a behavior DAG", as he does, and do not claim more about how Halo 2 works.
- Alex J. Champandard and Philip Dunstan, "The Behavior Tree Starter Kit", chapter 6 of
  *Game AI Pro* (ed. Steve Rabin, CRC Press, 2013), free at
  https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter06_The_Behavior_Tree_Starter_Kit.pdf .
  It builds a behaviour tree up from the simplest version, and discusses how often to update one.
- Michele Colledanchise and Petter Ögren, *Behavior Trees in Robotics and AI: An Introduction*
  (CRC Press, 2018), arXiv:1709.00084, https://arxiv.org/abs/1709.00084 . It defines the node
  types formally and relates behaviour trees to state machines.

## Human and AI contributions

- **The author:**
  - chose the technique from ten options: "go with your recommendation, behaviour tree with
    suspicion meter";
  - wrote the learning objectives (`git show a9:CHANGE-BRIEF.md` §3) and the four exercise designs
    with their hints (§6);
  - chose to keep the exercises in order in one starter (choice A);
  - pointed out that physics ticks stay at 60 Hz whatever the frame rate, so E2's check must
    really catch a wrong use of `delta`;
  - reviewed CLAUDE.md ("no changes");
  - asked for the film's script to be approved before any video.
- **Claude Code:** drafted the rest of the brief (rules, boundaries, evidence split, budget,
  predictions), wrote all the code, the tests and pins, the cost script, the teaching projects
  and their checks, `teach/DEBUGGING.md`, the draft of `teach/REPORT.md`, `TEST-REPORT.md`'s
  section, and this record. It chose E1's measurable scenario and E2's tick-rate method, at
  the author's request. Both are labelled in the brief.
- **`teach/TUTORIAL.md`:** Claude Code laid out its sections, the exact commands and the Mermaid
  diagrams (2026-12-12). The explanations are the author's, pasted as given (2026-12-12); the
  author discloses that AI helped with their wording (SUBMISSION.md, "Summary of my work").
  Claude Code did not write or edit them in this repository. Any edit Claude suggests for the
  author's prose, if adopted, is recorded here.
- **Tutorial edits suggested by Claude and adopted:**
  - §7, the challenge: the scaffold suggested an "Investigate" branch (walk to the last-seen point
    at 0.3 or more, look left and right for 4 s, go back); the author kept the idea and wrote it in
    their own words.
  - §3, placement only: the author's Exercise 2 text says "the graph above", so it sits after the
    meter graph rather than where the scaffold's ✍️ line was. No word changed.


# Assignment 7 — Animation (2026-11-22)

| Asset | Source | Authors (roles) | Licence | Date | Used in |
| --- | --- | --- | --- | --- | --- |
| `phone_ring.png` in `game/features/vehicles/freight_van/art/ring/` | drawn by `tools/art/make_phone_ring_sheet.py` (Pillow), committed beside it; six 64 x 64 cells, `hframes` 6, `vframes` 1 (`git show a7:CHANGE-BRIEF.md` §2) | Claude Code wrote the script at the author's direction (#365-#366) | none needed: drawn for this game by code; the script is its provenance (`ATTRIBUTION.md` beside it) | 2026-11-22 | the dash's ringing phone, the `ring` clip (`game/animations/phone_ring.tres`) |
| `EnterVan` in `game/features/characters/ethan/ethan.glb` | Mixamo's "Entering Car" (`source_assets/mixamo/Entering Car.fbx`), already credited in the game ("THE PEOPLE") | Adobe Mixamo; converted by `tools/art/convert_mixamo.py` | Mixamo's terms, as for Ethan's other clips | 2026-11-22 (its loop mode set in `ethan.glb.import`) | Ethan getting into the van |
| `PistolIdle`, `PistolReload` (and `PistolAim`, its first frame) in `ethan.glb`, upper body in `game/animations/ethan_pistol.tres` | Mixamo's "Pistol Idle" and "Reloading" for Ch33 (`source_assets/mixamo/`), downloaded by the author with their Adobe account (#389) | Adobe Mixamo; converted by `tools/art/convert_mixamo.py`, the upper body kept by `tools/art/make_pistol_upper_body.gd` | Mixamo's terms, as for Ethan's other clips | 2026-11-22 | Ethan's pistol held and reloaded in Mission 3 |
| `m16.glb` in `game/features/weapons/rifle/` | "M16 Assault Rifle" on Sketchfab (https://sketchfab.com/3d-models/339d0f7b21024387853dd926a5d51b50) | jeandiz (author) | CC BY 4.0 | 2026-11-22 (scaled to 1.00 m, textures 2K WebP; `ATTRIBUTION.md` beside it) | Ethan's rifle in Mission 3 (C68, #393-#394) |
| The rifle clips in `ethan.glb`: `RifleGrab`, `RifleIdleA`, `RifleIdleB`, `RifleAimDown`, `RifleAim`, `RifleFire`, `RifleReload`, `RifleHit`, `RifleAway` (the upper body also in `game/animations/ethan_rifle.tres`), and the gaits and turns `RifleWalk`, `RifleWalkBack`, `RifleRun`, `RifleRunBack`, `RifleStrafe`, `RifleStrafe2`, `RifleStrafeLeft`, `RifleStrafeRight`, `RifleTurnLeft`, `RifleTurnRight` | Mixamo clips for Ch33, downloaded by the author with their Adobe account (#393-#396): single rifle clips in `source_assets/mixamo/rifle/` and Mixamo's "Basic Shooter Pack" in `source_assets/mixamo/basic_shooter_pack/` (the FBX files are not committed, `.gitignore`); "rifle jump", "toss grenade" and the pack's character not used | Adobe Mixamo; converted whole by `tools/art/convert_mixamo.py` (the gaits walked in place), the upper body kept by `tools/art/make_rifle_upper_body.gd` | Mixamo's terms, as for Ethan's other clips | 2026-11-22 | Ethan's rifle in Mission 3: the draw, ready, aim, fire, the reload (Assignment 7's third clip), the hit, the put-away and the armed gaits |
| `Sit` in `ethan.glb` | Mixamo's "Male Sitting Pose" (`source_assets/mixamo/`) | Adobe Mixamo; converted by `tools/art/convert_mixamo.py` | Mixamo's terms | 2026-11-22 | converted for the shock, then not used by it (its base is EnterVan's last frame) |
| `Shock` in `game/animations/ethan_shock.tres` | keyed by `tools/art/make_ethan_shock.gd` over the last frame of Mixamo's "Entering Car" (EnterVan): turns of his spine, neck, head and shoulders at the phase table's frames | Claude Code wrote the script at the author's direction (#380-#381, #404) | as EnterVan's base (Mixamo's terms); the keys are this game's | 2026-11-22 | Ethan's shock after the hit, seen through the windshield in Mission 1 (Assignment 7's fourth clip, C67) |

# Phase 2 — Mission 2, The Wrong Cargo (2026-11-08 onward)

## Models

| Asset | Source | Authors (roles) | Licence | Date | Used in |
| --- | --- | --- | --- | --- | --- |
| `guard.glb` in `game/features/characters/guard/`, with six extracted WebP textures | Microsoft Rocketbox avatar library, https://github.com/microsoft/Microsoft-Rocketbox: the avatar `Security_Male_01` and the animation `m_sit_chair_breathe_01` (`source_assets/rocketbox/README.md`) | Microsoft (Rocketbox Studios; Microsoft Research). Converted by Claude Code with `tools/art/convert_rocketbox.py` (Blender 5.2.2) on 2026-11-11: the clip baked onto him bone by bone, his shoes at the origin, one roughness per part, the specular maps dropped, textures halved to 1024 pixels as WebP (`game/features/characters/ATTRIBUTION.md`) | MIT, copyright (c) 2020 Microsoft; the notice is in the in-game credits (C55) | 2026-11-11 | the gate guard at the transfer shed, a stand-in (D6) |
| `dock_worker.glb` in `game/features/characters/dock_worker/`, with six extracted WebP textures | Microsoft Rocketbox avatar library, https://github.com/microsoft/Microsoft-Rocketbox: the avatar `Construction_Male_08` and the animations `m_idle_neutral_01`, `m_walk_neutral_01` and `m_try_door_outwards` (`source_assets/rocketbox/README.md`) | Microsoft (Rocketbox Studios; Microsoft Research). Converted by Claude Code with `tools/art/convert_rocketbox.py` (Blender 5.2.2) on 2026-11-11: the clips baked onto him bone by bone, his shoes at the origin, one roughness per part, textures halved to 1024 pixels as WebP (`game/features/characters/ATTRIBUTION.md`) | MIT, copyright (c) 2020 Microsoft; the notice is in the in-game credits (C58) | 2026-11-11 | bay 9's dock worker, who seals the van's doors, a stand-in (D6) |
| `dock_door.glb` in `game/features/environments/industrial_loop/art/depot/` | "Industrial Overhead Door" by Maxwell autodoors, https://sketchfab.com/3d-models/industrial-overhead-door-20ced63367824ec1a2ada0fbf118b413 (`source_assets/sketchfab/01_door_maxwell/README.md`), fetched through the Blender MCP add-on on 2026-11-11 | Maxwell autodoors (Sketchfab `maihupronoob`). Converted by Claude Code with `tools/art/convert_depot_models.py` (Blender 5.2.2): its red wall, its trim and its overhead tracks and springs removed, its panel scaled to the 2.74 x 3.05 m opening, reduced to 5,341 triangles, no textures | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-11 | the transfer shed's nine dock doors |
| `dock_seal.glb` in `game/features/environments/industrial_loop/art/depot/` | "Foam Pad Dock Seal" by Maxwell autodoors, https://sketchfab.com/3d-models/foam-pad-dock-seal-e1225eb3cddf47d7b1d627c3aa0054e0 (`source_assets/sketchfab/03_seal_maxwell/README.md`) | Maxwell autodoors (Sketchfab `maihupronoob`). Converted by Claude Code with `tools/art/convert_depot_models.py`: its gap widened to 2.80 m and its side pads 3.25 m tall, 556 triangles, no textures | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-11 | the seals round the shed's nine dock doors |
| `dock_leveller.glb` in `game/features/environments/industrial_loop/art/depot/` | "DLHH Electrohydraulic Dock Leveler" by Maxwell autodoors, https://sketchfab.com/3d-models/dlhh-electrohydraulic-dock-leveler-47b0d1d2ed4e4e4a843082f63c9582d9 (`source_assets/sketchfab/02_leveller_maxwell/README.md`) | Maxwell autodoors (Sketchfab `maihupronoob`). Converted by Claude Code with `tools/art/convert_depot_models.py`: its deck 2.13 x 2.44 m, 9,187 triangles, three textures of at most 512 pixels | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-11 | the levellers inside docks 1-8 |
| `forklift.glb` in `game/features/environments/industrial_loop/art/depot/` | "Warehouse Forklift Gameready" by Kamran Mughal, https://sketchfab.com/3d-models/warehouse-forklift-gameready-94e21059f00c4e989c6403ada034516e (`source_assets/sketchfab/09_forklift/README.md`), fetched through the Blender MCP add-on on 2026-11-11 | Kamran Mughal (Sketchfab `absologixemployee`). Converted by Claude Code with `tools/art/convert_depot_models.py` (Blender 5.2.2): 7,786 triangles as made, its specular map left out, two textures halved to 1024 pixels and saved as JPEG. Its lettering, "SQUIRE" and "e-TL2", names no forklift maker a web search found (2026-11-11) | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-11 | the forklift behind dock 5 |
| `pallet_jack.glb` in `game/features/environments/industrial_loop/art/depot/` | "Pallet Jack" by FFeller, https://sketchfab.com/3d-models/pallet-jack-eccf1ee2e5d64743a7b4be69acfc734f (`source_assets/sketchfab/10_pallet_jack/README.md`), fetched through the Blender MCP add-on on 2026-11-11 | FFeller (Sketchfab `FFeller`), who adds: "If you use it in a game or in a video it is royalty free, if you make some changes and reupload it, please give me credit." Converted by Claude Code with the same script: 6,450 triangles as made, three textures halved to 1024 pixels and saved as JPEG; on 2026-11-12 cut by the same script into its frame, its steering unit (turning on the pump's axis) and its handle (hinged at the shaft's foot), so the handle tilts and the steering turns as a real one does (step 2f, #244) | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-11 | the pallet jack at bay 9 |
| `pallet.glb` in `game/features/environments/industrial_loop/art/depot/` | "Euro pallet photoscanned" by widthRider, https://sketchfab.com/3d-models/euro-pallet-photoscanned-84132ceb4323477292ccf22a349b9f9d (`source_assets/sketchfab/11_pallet/README.md`), fetched through the Blender MCP add-on on 2026-11-11 | widthRider (Sketchfab `widthRider`). Converted by Claude Code with the same script: sized as the American 48 x 40 in pallet (1.219 x 1.016 x 0.15 m), reduced from 42,662 to 3,000 triangles, its wood matte (roughness 0.85), two textures halved to 1024 pixels and saved as JPEG. No EPAL or EUR stamp on its blocks | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-11 | the eleven pallets inside docks 5 and 9 |
| `metal_office_desk` model (1k), in `game/features/environments/industrial_loop/art/dock_station/models/` (recorded in its `POLYHAVEN.md`) | https://polyhaven.com/a/metal_office_desk | Ulan Cabanilla | CC0 1.0 | 2026-11-13 | bay 9's dock desk, along the edge rail east of the lift (`dock_station.gd`, #263) |
| `clipboard` model (1k), same folder | https://polyhaven.com/a/clipboard | ProgrammerOnCoffee | CC0 1.0 | 2026-11-13 | the dock worker's seal log on his desk |
| `stationery_supplies` model (1k), same folder | https://polyhaven.com/a/stationery_supplies | Mateusz Sadek | CC0 1.0 | 2026-11-13 | the pen cup on his desk |
| `wet_ground.gdshader` in `game/features/environments/industrial_loop/` (its ripple and reflection functions) | "Rain Puddle Shader v3" by GloriousGlider8 (as YourSoftware Foundation), https://godotshaders.com/shader/rain-puddles-v1/, whose screen-space reflections come from GodotSSRWater by Marcel Bankmann, https://github.com/marcelb/GodotSSRWater; fetched 2026-11-13; tried as it comes in `game/experiments/rain_puddles_v3/` (#273) | Adapted by Claude Code into the game's own wet ground (#275-#278): the ripples from a ring data texture drawn by `tools/art/make_ripple_data.py` from Lagarde's description, the reflection march given as emission with water's Fresnel, over the puddles and the whole wet film | MIT (both); the notices are in the shader's header; credited in game ("THE WET GROUND") | 2026-11-13 | the road, the depot yard and the dock apron in the rain |
| `can_rusted`, `plastic_bottle_gallon`, `wine_bottles_01` and `trashbag` models (1k), in `game/features/environments/industrial_loop/polyhaven/models/` (recorded in its `POLYHAVEN.md`) | https://polyhaven.com/a/can_rusted, /plastic_bottle_gallon, /wine_bottles_01, /trashbag | Rahul Chaudhary (can, jug), Rico Cilliers and Jurita Burger (bottles), Benny Weimer (bag) | CC0 1.0 | 2026-11-13 | litter on the forest highway's verges and at the lay-by (#267, part B) |
| `mountain_hemlock.glb` in `game/features/environments/industrial_loop/art/trees/` | https://sketchfab.com/models/225cd2dfbf7d4163bc3a062a0c0623aa ("Realistic HD Mountain hemlock (21/43)") | PlantCatalog | CC BY 4.0 | 2026-11-14 | the forest highway's hemlocks (#280); credited in the game ("THE ROADSIDE TREES") |
| `young_firs.glb` in the same folder | https://sketchfab.com/models/f58e8b6d733e4b0586e5b7db847b89e7 ("Realistic fir trees pack (LODS, gameready)") | lolipop_1707 | CC BY 4.0 | 2026-11-14 | the road edge's young Douglas firs (#280); credited in the game |
| `western_red_cedar.glb` in the same folder | https://sketchfab.com/models/fdd3274350144d8abe119d8a73cdce34 ("Western Red Cedar *Inspired* Tree - WINTER Ver.") | SirSonat | CC BY 4.0 | 2026-11-14 | the roadside's western red cedars (#280); credited in the game |
| `red_alder.glb` and `red_alder_bark_diff.jpg` in the same folder | Written by code: `tools/art/build_red_alder.py`, `tools/art/make_alder_bark.py` (Claude Code), from Poly Haven's "Chinese Hackberry Bark" (https://polyhaven.com/a/chinese_hackberry_bark) | Claude Code (scripts); the bark photographed by Charlotte Baglioni | Original models; the bark CC0 1.0 | 2026-11-14 | the roadside's bare red alders (#280) |
| `gas_pump.glb` in `game/features/environments/industrial_loop/art/town/` | https://sketchfab.com/models/7fcc112afa0440fd8d286dda2ba3ef96 ("Gas pump") | SavinienBerault | CC BY 4.0 | 2026-11-14 | the gas station's four dispensers (#267 part C); credited in the game ("THE GAS STATION AND MAIN STREET") |
| `payphone.glb` in the same folder | https://sketchfab.com/models/8235545da48a4ceeb787f8a138b7a8f3 ("Pay phone Scan MEDPOLY") | evan4129 | CC BY 4.0 | 2026-11-14 | the store's pedestal payphone; credited in the game |
| `sedan.glb` in the same folder | https://sketchfab.com/3d-models/fairheaven-lt-80-low-poly-model-e2678da920cc4be68dbc193727919ffb | Daniel Zhabotinsky | CC BY 4.0 | 2026-11-14 | the sedan parked on main street; credited in the game |
| `town_signs.png`, `store_interior.png`, `cage_mesh.png` in the same folder | Written by code: `tools/art/make_town_signs.py` (Claude Code) | Claude Code (script) | Original, no licence needed | 2026-11-14 | the station's and shops' signs, the store's lit inside, the propane cage's mesh |
| `painted_plaster_wall`, `painted_brick` textures and `propane_tank`, `utility_box_02` models in `game/features/environments/industrial_loop/polyhaven/` | https://polyhaven.com/a/painted_plaster_wall, /painted_brick, /propane_tank, /utility_box_02 | Amal Kumar (walls), Slinc (tank), James Ray Cock (box) | CC0 1.0 | 2026-11-14 | the store and shops' walls, the propane cage's cylinders, the store's utility box (#267 part C) |
| `office_chair.glb` in `game/features/environments/industrial_loop/art/depot/` | "Office Chair" by Red Fox, https://sketchfab.com/3d-models/office-chair-b228a29fa84544c2be501c295653ffe7 (`source_assets/sketchfab/13_office_chair/README.md`), fetched through the Blender MCP add-on on 2026-11-13 | Red Fox (Sketchfab `nokillnando`). Sized by its seat to 0.47 m (a task chair's 0.41-0.52 m), centred on its gas lift, converted by Claude Code with `tools/art/convert_depot_models.py`: 9,450 triangles as made, its four materials' textures halved to 1024 pixels and saved as JPEG | CC BY 4.0; credited in game ("THE DEPOT") | 2026-11-13 | bay 9's dock worker's chair at his desk (#265) |
| `carton.glb` in `game/features/environments/industrial_loop/art/depot/` | Poly Haven's "Cardboard Box 01" by Rahul Chaudhary, https://polyhaven.com/a/cardboard_box_01, from the depot yard's copy (`game/features/environments/depot_yard/polyhaven/`) | Rahul Chaudhary. Converted by Claude Code with the same script: reduced from 16,952 to 399 triangles, its three textures halved to 512 pixels | CC0; Poly Haven credited in game ("THE FOREST, THE ROAD AND THE YARD") | 2026-11-11 | the cartons on the staged pallets |
| `rollershutter_door.gltf`, reused from `game/features/environments/depot_yard/polyhaven/models/` (its `POLYHAVEN.md`) | https://polyhaven.com/a/rollershutter_door | MP | CC0 1.0 | 2026-11-11 (reused) | the transfer shed's drive-in door, scaled 1.2 |

# Assignment 6 — particle effects (2026-11-07)

## Tools

- Godot 4.7.2 stable, standard build, Forward+ (MetalFX upscaling at 75% on macOS).
- Claude Code (model Claude Opus 5.5), through the author's Claude account.
- Python 3 with NumPy and Pillow, used by `tools/make_particle_textures.py`.

## Textures

| Asset | Source | Authors (roles) | Licence | Date | Used in |
| --- | --- | --- | --- | --- | --- |
| `water_bead.png`, `fine_spray.png`, `roof_stream.png`, `exhaust_puff.png` | Written by code: `tools/make_particle_textures.py` (Claude Code), seed 6; every run writes the same bytes | Claude Code (script) | Original, no licence needed | 2026-11-07 | A1's beads and mist, A2's streams and beads, B1's splashes, B2's puffs |
| `rain_streak.png` | The same script; redrawn as wide as its quad in brief revision 5 | Claude Code (script) | Original, no licence needed | 2026-11-07 | B1's streaks |
| `cladding_grey_diff_2k.jpg` in `game/features/environments/industrial_loop/art/depot/` | Made by code from https://polyhaven.com/a/box_profile_metal_sheet (its 2k colour map, in the depot yard's copy): `tools/art/make_depot_textures.py` (Claude Code) turns the red sheet a light warm grey; the shed uses the sheet's own normal and ARM maps, and `concrete_wall_006` (2k), from the same folder | Amal Kumar (the sheet); Claude Code (script) | CC0 1.0 | 2026-11-11 | the transfer shed's cladding and dock face |
| `hazard_stripes.png` in `game/features/environments/industrial_loop/art/depot/` | Drawn by code: `tools/art/make_depot_textures.py` (Claude Code) draws a 128-pixel tile of yellow and black stripes at 45 degrees | Claude Code (script) | Made for this game; no outside licence | 2026-11-11 | the painted edges of bay 9's dock lift (step 2d) |

All five are in `game/effects/textures/`, imported with mipmaps. The script is their provenance
record: it draws each shape from formulas and fixed-seed noise, and fetches nothing.

## Generative models

None. The author first chose AI-generated textures for the effects, then asked for everything
else to follow best practice, and Claude Code drew them with a script instead (#142).

## Human and AI contributions

### Written or decided by the author

- The choice of the four effects, which are graded, and the realism bar (#131–#141).
- The draft of `CHANGE-BRIEF.md` (now `git show a6:CHANGE-BRIEF.md`), with its intent, timings,
  contrast, scale and predictions, and the decisions written into it on 2026-11-07: both B effects
  graded; B1's condition, its collision with splashes and its rain already falling; A2 moving with
  the van and firing at the hit.
- The request that all four effects be clearly visible, as in the real world (#144).
- Then delivered for `a6` (submitted 2026-11-08): the frame strips, the verdicts in `docs/TUNING.md`,
  the checks in the running game, the GPU price, Step 6's process shader and its answers, and the film.

### Written by Claude Code

- Corrections to the brief's Godot names, units and flags, and the values marked †, all
  disclosed in the brief's "How it was made" line; the brief's dated revisions 1–5.
- `docs/PARTICLE_RESEARCH.md`.
- The effect scenes in `game/effects/` and the five textures with their script.
- The controllers `van_particles.gd` and `lamp_rain.gd`, and the throttle member in
  `freight_van.gd`.
- The configuration, state and cost tests, `particle_readback.gd`, and the mutations.
- The preview scenes in `game/previews/`, `scripts/capture-strips.sh`, the runner changes in
  `scripts/run-test.sh`, and the leak probe in `logs/particles/leak_probe/`.
- The Assignment 6 sections of `TEST-REPORT.md`, `docs/TUNING.md` (its predictions and comparisons),
  this file, `README.md` and `HANDOFF.md`.

# Assignment 5 — shaders, materials and the Godot Shading Language

## Starting point

*Blackridge: No Way Back*, as found on 2026-10-28 (commit `e81ec92`). It is
the author's own game. Its earlier code, tools and docs were made with Codex
and Claude at the author's direction; `docs/DEVELOPMENT_LOG.md` records that history.
Assignments 2–4 used a different game; see `FRICTIONAL.md`.

## Tools

- Godot 4.7.2 stable, standard build, Compatibility renderer. One Forward+
  comparison capture was made for the hint experiment only.
- Claude Code 2.1.299 (model Claude Opus 5.5), through the author's Claude
  account.
- Python 3 with NumPy 2.5.3 and Pillow 12.3.0, used by `tools/make_fog_textures.py`.

## Textures

| Asset | Source | Authors (roles) | Licence | Date checked | Normal-map convention | Used in |
| --- | --- | --- | --- | --- | --- | --- |
| `fog_color.png`, `fog_data.png`, `fog_normal.png` | Written by code: `tools/make_fog_textures.py` (Claude Code), seed 20261029 | Claude Code (script); no other contributors | Original, no licence needed | 2026-10-29 | OpenGL (green up) | fog overlays (`light_fog.tres`, `heavy_fog.tres`) |
| `greys_3x1.png` | Written by code: `tools/make_hint_png.gd` (Claude Code) | Claude Code (script) | Original, no licence needed | 2026-10-29 | n/a | hint experiment |
| `box_profile_metal_sheet_nor_gl_1k.png`, `_nor_dx_1k.png` | https://polyhaven.com/a/box_profile_metal_sheet | Amal Kumar ("All", per the Poly Haven API) | CC0 1.0 | 2026-10-29 | GL and DX pair | curl-check calibration only |
| `tarred_gravel` (diff, nor_gl, arm, 2k) | https://polyhaven.com/a/tarred_gravel | Dimitrios Savva | CC0 1.0 | 2026-10-30 | OpenGL | forest road surface |
| `leaf_scattered_gravel` (diff, nor_gl, arm, 2k) | https://polyhaven.com/a/leaf_scattered_gravel | Dimitrios Savva | CC0 1.0 | 2026-10-30 | OpenGL | road edges |
| `forest_leaves_04` (diff, nor_gl, arm, 2k) | https://polyhaven.com/a/forest_leaves_04 | Rob Tuytel | CC0 1.0 | 2026-10-30 | OpenGL | forest floor |
| `pine_bark` (diff, nor_gl, arm, 2k) | https://polyhaven.com/a/pine_bark | Dimitrios Savva | CC0 1.0 | 2026-10-30 | OpenGL | pine trunks; lumber-yard logs |
| `conifer_branch_diff.png`, `conifer_branch_nor_gl.png`, `conifer_deadwood_diff.png`, `conifer_deadwood_nor_gl.png` | Built by code from the twig atlas of https://polyhaven.com/a/fir_tree_01 (`twig_diff`, `twig_alpha`, `twig_nor_gl`, 2k): `tools/make_conifer_cards.py` (Claude Code), seed 20261030 | Rob Tuytel, Rico Cilliers (scan); Claude Code (script) | CC0 1.0 | 2026-10-31 | OpenGL (green up) | live branch cards; dead lower branches |
| `low_beam_pattern.png` | Written by code: `tools/make_low_beam_pattern.py` (Claude Code), from the measured medians in `tools/data/umtri_2004_23_low_beam_medians.csv` (since 2026-11-14, #281) | Claude Code (script); the measurements: Schoettle, Sivak, Flannagan and Kosmatka, UMTRI-2004-23, University of Michigan Transportation Research Institute (https://backend.production.deepblue-documents.lib.umich.edu/server/api/core/bitstreams/f1d0eb69-093d-4e54-9785-865477c8b1b6/content) | Original image; the report's Table 4 medians are measured facts, credited | 2026-10-30, 2026-11-14 | n/a | headlight low-beam pattern, the measured US low beam |
| `high_beam_pattern.png` | Written by code: `tools/make_high_beam_pattern.py` (Claude Code), from the measured US high beam in `tools/data/umtri_2001_19_us_high_beam_medians.csv` plus the measured low beam (since 2026-11-14, #282) | Claude Code (script); the measurements: Schoettle, Sivak and Flannagan, UMTRI-2001-19, University of Michigan Transportation Research Institute (https://hdl.handle.net/2027.42/49446) | Original image; the report's Table 6 medians are measured facts, credited | 2026-10-31, 2026-11-14 | n/a | headlight high-beam pattern, the measured US high beam with the low beam lit |
| `rock_wall_02` (diff, nor_gl, arm, 2k) | https://polyhaven.com/a/rock_wall_02 | Rob Tuytel | CC0 1.0 | 2026-10-31 | OpenGL | rock faces on the hill's steep cuts (`hill_ground.gdshader`) |
| `rustic_stone_wall` (diff, nor_gl, arm, 1k) | https://polyhaven.com/a/rustic_stone_wall | Dimitrios Savva | CC0 1.0 | 2026-10-31 | OpenGL | dry-stone walls at the hairpins and the viewpoint |
| `weathered_plank_siding` (diff, nor_gl, arm, 2k) | https://polyhaven.com/a/weathered_plank_siding | Dimitrios Savva | CC0 1.0 | 2026-11-01 | OpenGL | the site office's walls and its landing's sides (C36) |
| `corrugated_iron` (diff, nor_gl, arm, 1k) | https://polyhaven.com/a/corrugated_iron | Jenelle van Heerden, Dimitrios Savva | CC0 1.0 | 2026-11-01 | OpenGL | the site office's roof and door hood |
| `rough_pine_door` (diff, nor_gl, arm, 1k) | https://polyhaven.com/a/rough_pine_door | Dimitrios Savva | CC0 1.0 | 2026-11-01 | OpenGL | the site office's door |
| `stair_planks` (diff, nor_gl, arm, 1k) | https://polyhaven.com/a/stair_planks | Rob Tuytel | CC0 1.0 | 2026-11-01 | OpenGL | the site office's landing and step |
| `brushed_concrete_03` (diff, nor_gl, arm, 1k) | https://polyhaven.com/a/brushed_concrete_03 | Amal Kumar | CC0 1.0 | 2026-11-01 | OpenGL | the site office's plinth and splash block |
| `road_signs.png` | Written by code: `tools/make_road_signs.py` (Claude Code). The lettering is drawn with the macOS system font Arial Bold, which is not copied into the repository | Claude Code (script) | Original, no licence needed | 2026-10-31 | n/a | warning signs, chevrons, plates and boards on the ghat road |
| `fern_02` model (1k) | https://polyhaven.com/a/fern_02 | Rob Tuytel, Rico Cilliers | CC0 1.0 | 2026-10-30 | OpenGL | roadside ferns |
| `dry_branches_medium_01` model (1k) | https://polyhaven.com/a/dry_branches_medium_01 | Rico Cilliers | CC0 1.0 | 2026-10-30 | OpenGL | fallen branches |
| `tree_stump_01` model (1k) | https://polyhaven.com/a/tree_stump_01 | Rob Tuytel | CC0 1.0 | 2026-10-30 | OpenGL | stumps |
| `rock_moss_set_02` model (1k) | https://polyhaven.com/a/rock_moss_set_02 | Kless Gyzen | CC0 1.0 | 2026-10-30 | OpenGL | mossy rocks; the landslide |
| `dead_tree_trunk` model (1k) | https://polyhaven.com/a/dead_tree_trunk | Rob Tuytel | CC0 1.0 | 2026-10-30 | OpenGL | fallen trunks |
| `security_light` model (1k), in `game/features/environments/depot_yard/polyhaven/models/` (recorded in its `POLYHAVEN.md`) | https://polyhaven.com/a/security_light | Maximilian Schuster | CC0 1.0 | 2026-11-08 | OpenGL (glTF) | the freight depot's wall lights, one above each roller door, its glass drawn as a lit lens (#151) |
| `green_metal_rust` (diff, nor_gl, arm, 1k; the diffuse is not used) | https://polyhaven.com/a/green_metal_rust | Rob Tuytel | CC0 1.0 | 2026-11-08 | OpenGL | the street lamps' pole and head: its relief and roughness under a grey paint (#154) |
| `streetlight.glb` in `game/features/environments/industrial_loop/art/streetlight/` | Written by code: `tools/art/build_streetlight.py` (Claude Code), run in Blender 5.2.2 | Claude Code (script) | Original, no licence needed | 2026-11-08 | n/a (no images embedded) | the roadside street lamps: pole, davit arm, cobra head, refractor, footing (#154) |
| `leafy_grass` (diff, nor_gl, arm, 1k) | https://polyhaven.com/a/leafy_grass | Charlotte Baglioni | CC0 1.0 | 2026-11-08 | OpenGL | the mowed grass strip along the valley road, blended into the ground beyond the gravel verge (#157) |
| `cabin.glb`, `steering.glb` (rebuilt) | Written by code: `tools/art/build_first_drive_art.py` (Codex; cabin and wheel parts changed by Claude Code on 2026-10-30) | Codex, Claude Code (script) | Original, no licence needed | 2026-10-30 | OpenGL | van interior |
| `body.glb` and `door.glb` (the driver's door split out) | Written by code: `tools/art/build_first_drive_art.py` (Codex; the driver's door, its lowered handle and its share of the trim moved into `door.glb` by Claude Code on 2026-10-31, Run 19) | Codex, Claude Code (script) | Original, no licence needed | 2026-10-31 | OpenGL | van body; the driver's door that swings open when Ethan gets in |
| `cockpit/` in `game/features/vehicles/freight_van/art/`: `cockpit_front`, `cockpit_back`, `cockpit_roof` and `cockpit_wheel` (glTF), 27 textures, two shadow stand-ins | "FREE // Honda E (Detailed Interior) 2021", https://sketchfab.com/3d-models/free-honda-e-detailed-interior-2021-814cf3f8cfd64594b1c4f96e873c3cef | Alex Murias (Sketchfab: Xlay3D), model and textures. Changed by Claude Code in Blender on 2026-10-31: fitted to the van's cab (dash widened to the windshield, doors and seats moved, roof stretched, cab closed behind the seats), Honda badges and screen pictures removed, slimmed with no visible change, textures resized to 1k and 2k, split into four files; its own sunroof frame reopened as a moon roof on 2026-10-31 (Run 16) | CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/) | 2026-10-31 | OpenGL (glTF) | van cockpit (C22); `cabin.glb` and `steering.glb` stay in the repository, unused |
| `ethan.glb` and `pedestrian.glb` in `game/features/characters/`, with six extracted WebP textures | Adobe Mixamo, https://www.mixamo.com: characters "Ch33" (Ethan, C28) and "Ch01" (the pedestrian); animations Breathing Idle, Walking, Walking Backwards, Running, Entering Car, Exiting Car and Hit By Car, downloaded by the author on 2026-10-31, and Pushing and Push Stop, downloaded by the author on 2026-11-12 with Crouch Walk Forward, which is not used (`source_assets/mixamo/README.md`) | Adobe Mixamo (characters, rigs and motion). Converted by Claude Code with `tools/art/convert_mixamo.py` on 2026-10-31: one material per part with its own roughness, no metal, Mixamo's gloss and specular maps dropped, hair clipped, the pedestrian's polo tinted charcoal, textures halved to 2048 pixels as WebP, one bone prefix, walk and run in place; on 2026-11-12, Ethan alone rebuilt with Pushing in place and Push Stop's travel taken out at knots every six frames (step 2e, #240) | Adobe Mixamo terms: free in games, including sold games; not to be shared on their own. Committed as an exception to C10 (C27) | 2026-10-31 | glTF; Mixamo's convention not checked | Ethan on foot at the start of Mission 1; the pedestrian in the collision |
| `iveco/` in `game/features/vehicles/freight_van/art/`: `iveco_exterior.glb` and `iveco_cab.glb`, with 35 extracted WebP textures | "Iveco Daily Van 2014", https://sketchfab.com/3d-models/iveco-daily-van-2014-30003fba5b074d6eb7bc74fd5e1e7d19, imported through the Blender MCP add-on on 2026-11-01; the raw copy is in `source_assets/sketchfab/iveco_daily_2014/`, not in Git | Max (Sketchfab: Max-7215), model and textures. Converted by Claude Code with `tools/art/convert_iveco.py` on 2026-11-01: real size, turned to face -Z, the raised IVECO letters (grille, rear door) and the wipers removed, the name painted out of the textures (grille, rear door, steering-wheel badge), the French plate replaced by "BR 048" and a rear plate added, the doors, wheels, steering wheel, windshield and lamp lenses split out, a moon roof opening cut over the front seats (C32), textures 2048 (outside) and 1024 (cab) as WebP; on 2026-11-11 (step 2d) the two rear doors split out too, each turning about the body's outer rear corner to open 270 degrees, the rear plate on the left one | CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/), plus the author's note "You must inform me of your usage"; the Blackridge author informs Max before the van ships | 2026-11-01 | glTF (OpenGL) | the player's van and its cab (C31), since Run 23 step 3; also, painted dark grey with its own plate, the oncoming van (C33), since Run 23 step 4 |
| `number_plate.png` in `source_assets/artwork/` | Written by code: `tools/make_number_plate.py` (Claude Code). The lettering uses the macOS system font DIN Condensed Bold, which is not copied into the repository | Claude Code (script) | Original, no licence needed | 2026-11-01 | n/a | the Iveco van's front and rear plates |
| `number_plate.png` in `game/features/vehicles/oncoming_van/art/` | Written by code: `tools/make_number_plate.py --registration "BR 731" --width 768` (Claude Code), with the same font | Claude Code (script) | Original, no licence needed | 2026-11-01 | n/a | the oncoming van's front and rear plates (C33) |
| `office/site_office.glb` in `game/features/environments/industrial_loop/art/` | Written by code: `tools/art/build_site_office.py` (Claude Code), run in Blender 5.2.2. The "OFFICE" letters are geometry from Blender's built-in text font; no font file is copied into the repository | Claude Code (script) | Original, no licence needed | 2026-11-01 | n/a (the Poly Haven textures above are applied in Godot) | the lumber yard's site office (C36) |

Credits files: `game/assets/textures/windshield/ATTRIBUTION.md`,
`game/tests/calibration/ATTRIBUTION.md` and
`game/features/environments/industrial_loop/polyhaven/POLYHAVEN.md`,
`source_assets/polyhaven/POLYHAVEN.md` (checksums and authors) and
`game/features/vehicles/freight_van/art/cockpit/ATTRIBUTION.md`,
`game/features/characters/ATTRIBUTION.md`, `source_assets/mixamo/README.md`,
`game/features/vehicles/freight_van/art/iveco/ATTRIBUTION.md` and
`source_assets/sketchfab/iveco_daily_2014/README.md`.

## Generative models

- **Game assets:** none. No image, sound or text generator made any Assignment 5 game asset.
- **Film narration:** Kokoro-82M (Apache-2.0), run locally through kokoro-onnx (MIT), voice
  `am_onyx`. It is free, uses no voice cloning, and has no paid TTS.
- **Film word timing:** faster-whisper (MIT), Whisper `base`.
- **Film visuals:** no image, video or music generator. Every visual is real engine output,
  an actual source file, or a Remotion teaching view. Details are in
  `youtube/claude-liam-blackridge-gamedev/SOURCES.md`.

## Human and AI contributions

### Written by the author, by hand

- `CHANGE-BRIEF.md` (commit `2729c26`): the spec, colour line, rules, hand
  predictions, material plan and answers. Claude Code put the author's text into
  the file and drafted the parts listed in that commit message.
- `game/shaders/night_cluster.gdshader` (`c055037`), and the reimport.
- `game/shaders/foggy_windshield.gdshader` (`3bac73e`) and
  `hint_experiment.gdshader` (`1bc3d34`).
- `docs/LANGUAGE_NOTES.md` (`c23d4cd`, revised `e72e9d9`; Claude Code checked and
  entered the Part A line numbers) and the annotations in
  `standard_generated.gdshader` (`4d8e568`; the shader itself was generated by
  Godot).
- The `CLAUDE.md` review decisions (`4bba9b2`), every HUMAN CHECK, and the
  `FRICTIONAL.md` experience entries.

### Written by Claude Code

- The `CLAUDE.md` draft, made in scoped session 1 (`ea88542`).
- `scripts/run-test.sh`, adapted from the course wrapper.
- Driver and test:
  - `night_dimming.gd` and the `van_presentation.gd` hookup;
  - `game/tests/test_night_dimming.gd`.
- Fog:
  - `tools/make_fog_textures.py` and the three fog textures with their import
    settings;
  - `light_fog.tres` and `heavy_fog.tres`, with the author's values from
    `a5`'s CHANGE-BRIEF §5.8;
  - the overlay hookup.
- Hint experiment and captures:
  - `tools/make_hint_png.gd`, the hint-experiment scene and its materials;
  - the capture scripts in `tools/captures/`.
- Curl check: `normal_map_check.gd`, the course's code with tab indentation, and the
  calibration download.
- Docs: the doc skeletons and the measured parts of `TEST-REPORT.md`.
- The film "Blackridge, Shaded" (`youtube/claude-liam-blackridge-gamedev/`). Claude wrote:
  - the script draft, the beat sheet and the narration text;
  - the evidence ledger and the shared `GodotEngineEvidence` component;
  - the 4K capture drivers and takes, through a subagent on an isolated copy of `game/`;
  - the build and QC.
  The author approved the script and set the rule that the narration never frames the work
  as course requirements.

### Suggestions adopted, modified or rejected

From the final-project work on, every author prompt, approval and decline is recorded verbatim in [`docs/AUTHOR_PROMPTS_AND_DECISIONS.md`](docs/AUTHOR_PROMPTS_AND_DECISIONS.md).

- Night dimming was one of Claude's suggested effects. The author picked it.
- The author first chose rain-wet metal cladding, then a foggy windshield. The
  foggy-windshield idea was the author's own. Claude suggested overlays rather
  than replacing the glass.
- The author rejected the impact flash, which Claude had recommended.
- The author accepted Claude's review findings. On the brief, the author wrote the dated
  revision in their own words (`a09eb4e`). On `CLAUDE.md`, the author approved the fixes and
  Claude applied them (`4bba9b2`).
