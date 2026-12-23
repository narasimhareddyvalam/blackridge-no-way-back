# Blackridge: No Way Back — Game Design Document

**Revision:** the final project (Assignment 10), 2026-12-20. **Engine:** Godot 4.7.2 stable.
**Renderer:** Forward+ on macOS (Metal), MetalFX temporal upscaling at 0.75 scale.
**Author:** Narasimha Reddy Valam, the game's designer. **Drafted with:** Claude Code, at the
author's direction (SOURCES.md).

This is the Assignment 4 GDD of 2026-10-19 brought up to the finished game: the same twenty
sections, every feature labelled with a status and its evidence, following the course prompt
`prompts/zelda-gdd.md` from Walker. The October version is kept as a PDF outside Git
(`builds/exports/Blackridge_No_Way_Back_GDD.pdf`, 39 pages). The story and the design's source
documents stay as they were: `docs/GAME_STORY.md` and `docs/GAME_DESIGN.md`. Every decision the
author made since is in `docs/DESIGN_DECISIONS.md` (C01 to C106). The last section, "Changes since
October 19", lists what changed and why.

## Status labels

| Label | Meaning |
| --- | --- |
| **tested** | Built, and checked: an automated check passes on it in the final suite (183 runs of 181 suites, 3,264 of 3,264 checks, at `c2b4f3f1`, `logs/a10/night/suite`; the checks it names are in `game/tests/` or `tools/tests/`), or, where the row says so, the author tested it by hand. A test shows what it measures, not that the feature is fun. |
| **implemented** | Built and seen running (the playthrough bot, a capture or a log), with no automated check pinning it. |
| **proposed** | Designed, not built. |
| **human decision pending** | Only the author can settle it: how it looks, sounds or feels, whether it is fair, or a choice. None is pending: on 2026-12-20 the author tested everything in play, iterated and approved it (TEST-REPORT.md), so each such row reads **approved by the author**. |

A feature can be **tested** and also need the author's judgment, for example how it looks; the
row says both. IDs are stable: F for features, M for missions, S for systems, A for art and audio.

## 1. Name of the game

**Blackridge: No Way Back.** The repository is `blackridge-no-way-back`, not `walker-…`: the game
changed before Assignment 4, from a 2D horror game to this one (FRICTIONAL.md, 2026-10-28), and the
author kept the name.

## 2. Concept

A narrative-driven 3D crime thriller for one player on macOS. Delivery driver **Ethan Cole** hits
a man on a rainy night road and believes nobody saw. Someone did. The recording pulls him into
freight jobs for a crime boss, and he slowly learns that his sister Maya has been steering him
there to save her daughter Lily, whom the boss holds. Four missions, driven and walked, end in a
rescue, a family home, and one last chill.

| Pillar (October 19) | Where it stands |
| --- | --- |
| A believable industrial-town atmosphere | **tested** in parts (rain, wet ground, lamps, fog, places: `test_wet_ground`, `test_rain_physics`, `test_town`, `test_place_sounds`); how it looks is **approved by the author** |
| Satisfying cockpit driving | **tested** (`test_cockpit`, `test_wipers`, `test_mirrors`, `test_collision`); the feel is **approved by the author** |
| Narrative tension and emotional stakes | **implemented** (four missions, cutscenes, phone calls; `test_four_missions`); whether it lands is **approved by the author** |
| A small number of polished missions | **tested**: four missions played end to end by the playthrough bot (`game/tests/playthrough.gd`, reaches the title) |
| Technically achievable systems | **tested**: 181 suites (183 runs), an export that builds and runs (`logs/a10/night/export`) |

## 3. Game flow

| ID | Step | Status and evidence |
| --- | --- | --- |
| F3.1 | Title screen and front menu: New Game, Continue, Settings (audio, controls), Credits, Quit; keyboard and mouse | **tested** (`test_menus` 20/20, `test_mouse_menus` 5/5) |
| F3.2 | Mission 1, Night Freight | **tested** (M1 below) |
| F3.3 | Interludes between missions: phone calls, the recording, the dispatcher | **tested** (`test_maya_call`, `test_memo`, `test_proof`, `test_two_days_later`) |
| F3.4 | Mission 2, The Wrong Cargo | **tested** (M2) |
| F3.5 | Mission 3, Dead Freight | **tested** (M3) |
| F3.6 | Mission 4, Last Run | **tested** (M4) |
| F3.7 | The resolution, the home six months later, the drive Lily was promised | **tested** (`test_ending`, `test_epilogue_home`, `test_epilogue_drive`) |
| F3.8 | The watcher scene, the cut to black, then the title reveal, in that order | **tested** (`test_ending`, `test_poster_end`) |
| F3.9 | Credits, then back to the menu | **tested** (`test_menus`) |
| F3.10 | Pause at any time (Esc): Resume, Settings, Quit to Main Menu with a confirm | **tested** (`test_menus`, `test_mouse_menus`, `test_quit_mid_cutscene`) |

## 4. Game elements and assets

| ID | Element | Status and evidence |
| --- | --- | --- |
| F4.1 | One drivable van (an Iveco Daily, made fictional), with a working cockpit | **tested** (`test_cockpit`, `test_rear_doors`, `test_tail_lamps`, `check_first_drive_art.py`) |
| F4.2 | The town of Blackridge: the depot, main street, the ghat road through the forest, the harbour flats, the waterfront, the airfield, the family home | **tested** (`test_town`, `test_ghat_road`, `test_harbour_flats`, `test_waterfront`, `test_airfield`, `test_epilogue_home`) |
| F4.3 | People at work in each place (dock workers, a forklift driver, a mechanic, a watchman) | **tested** (`test_workers`, `test_worker_models`, `test_dock_worker`) |
| F4.4 | Traffic on the open road in the epilogue, farms and fields | **tested** (`test_road_life`, `test_epilogue_drive`) |
| F4.5 | Third-party models, textures and sounds, each with its source and licence | **tested** (`ASSETS.md` sorts every asset by origin, kept complete by `check_assets.py`; `SOURCES.md`, the `ATTRIBUTION.md` and `POLYHAVEN.md` files) |
| F4.6 | Props made for the game (C84): the airfield's windsock (an FAA L-807 wind cone) flying in the storm on its own clip; a green channel buoy (a USCG 5x11 lighted buoy) riding the chop, its light flashing "Fl G 4s"; eight MUTCD traffic cones by the harbour crane, clear of Mission 3's cover. Built by `tools/art/build_harbour_props.py`, clips by `tools/art/make_harbour_clips.py` | **tested** (`test_made_props` 7/7: sizes from the standards, the clips' loops, the flash, the cones out of the mission's way); the look **approved by the author** (the stills in `logs/a10/props/`) |
| F4.7 | Livelier places (C87): the airfield's derelict east corner (an older hangar with panels gone and a door fallen, a disused fuel farm in its kerb, trailers, a shed, gas bottles, a burn barrel, oil drums), an old plane's wreck in the charter's hangar, the hangar office furnished, a drilling rig moored in the harbour and lit as an obstruction (a flashing red L-864); the depot's propane tank (10 ft from the building, NFPA 58), drums and car trailer by Maya's car; the viewpoint's bench, coin-operated viewer and information board. Thirteen downloaded models (CC BY 4.0 and CC0, credited) converted by `tools/art/convert_lively_places.py` | **tested** (`test_lively_places` 8/8: sizes, the ground, out of every mark's way, solid, the rig's place and lights, no new light, the office clear of Lily's scene); the look **approved by the author** |

## 5. Main characters

| ID | Character | Status and evidence |
| --- | --- | --- |
| F5.1 | Ethan Cole, played: on foot in third person, at the wheel in third person or the cockpit | **tested** (`test_on_foot` 54/54, `test_view_switch`, `test_first_person`) |
| F5.2 | Maya, his sister: calls, the second phone, the docks | **tested** (`test_maya_call`, `test_handover`, `test_memo`) |
| F5.3 | Lily, Maya's daughter, rescued in Mission 4; on her own Mixamo rig with a sad walk and a jog (C86) | **tested** (`test_lily_rescue`, `test_rescue`, `test_lily_walk`); how her walk looks is **approved by the author** |
| F5.4 | Adrian, the crime boss, and his men (Assignment 9's armed guards) | **tested** (`test_hangar`, `test_ai_combat`, `test_adrians_suv`) |
| F5.5 | The patrol guards of Mission 2 (Assignment 9's unarmed guards) | **tested** (`test_ai_stealth`, `test_escape`, `test_guard_search_clearance`) |
| F5.6 | The dock worker whose son Ethan hit (C72) | **tested** (`test_seal_father`, `test_dock_worker`) |
| F5.7 | The unidentified watcher at the end; never named, by design | **tested** (`test_ending`) |

## 6. Story

The story is the author's (`docs/GAME_STORY.md`, unchanged). The rework of 2026-12-14 to 12-15
(C71 to C77) shaped its four missions, each with one engaging thread, and kept the order the design
requires: the hopeful family resolution, the watcher, the cut to black, then the title.

| ID | Beat | Status and evidence |
| --- | --- | --- |
| F6.1 | The hit on the night road, seen from the van, then replayed by the bus shelter's camera (C79) | **tested** (`test_hit_cut`, `test_hit_replay`, `test_hit_speeds`) |
| F6.2 | The recording sent to Ethan from an unknown number (C72) | **tested** (`test_proof`, `test_memo`) |
| F6.3 | The wrong cargo: rifles in his van (Mission 2) | **tested** (`test_cargo_opening`, `test_mission_two`) |
| F6.4 | The trap at the gas station and the wharf; Maya's part revealed (Mission 3) | **tested** (`test_gas_station`, `test_wharf_fight`, `test_docks`) |
| F6.5 | Maya refused to trade Ethan's life for Lily's; forgiveness; the rescue at the airfield (Mission 4) | **tested** (`test_last_run`, `test_airfield`, `test_lily_rescue`) |
| F6.6 | Final story wording (lines marked draft in the rework's design) | **approved by the author**, who read every line in play (2026-12-20) |
| F6.7 | Voices for the story scenes (the Assignment 8 pitch's promise) | **tested** (`test_voices`): every spoken line voiced with ElevenLabs at the author's word (C94), Maya's calls heard through the phone's voice band |

## 7. Gameplay

The core loop is unchanged: take a job, travel, deal with the cargo or the place, find the
complication, drive or fight out of it, and the reveal sets the next objective.

| ID | Mode | Status and evidence |
| --- | --- | --- |
| F7.1 | Driving in third person by default, the cockpit on a key (B), as the author chose in the rework (C71) | **tested** (`test_view_camera`, `test_view_switch`, `test_drive_camera`) |
| F7.2 | On foot in third person: walk, sprint, crouch, stairs, get in and out of the van | **tested** (`test_on_foot`, `test_stair`, `test_free_exit`, `test_crouch_strength`) |
| F7.3 | Interaction by prompt (E): doors, crates, the pallet jack, the phone (T) | **tested** (`test_gate_prompts`, `test_pallet_jack`, `test_maya_call`) |
| F7.4 | Stealth: patrol guards with sight, hearing and a suspicion meter (Mission 2) | **tested** (`test_ai_stealth`, `test_ai_meter`, `test_escape`) |
| F7.5 | Combat: the rifle (an M16, C68), aim, fire, reload, health, takedowns from behind (Missions 3 and 4) | **tested** (`test_wharf_fight`, `test_hangar`, `test_takedown`, `test_reload_edges`, `test_bullet_holes`) |
| F7.6 | Cinematics: cutscenes with letterbox bars and short cinematic moments inside play, skippable | **tested** (`test_moments`, `test_moments_missions`, `test_opening`) |
| F7.7 | Whether the loop is fun and the guards are fair to play against | **approved by the author** after the author's own full playthrough (2026-12-20) |

## 8. Goal: why the player plays

Find out who is steering Ethan's jobs and why, bring Lily home, and bring Ethan home too. The game
is won when Lily is safe, Adrian is stopped, and Ethan has faced what he did. One ending; no
branches, by design. **tested** as a whole by the playthrough bot (`game/tests/playthrough.gd`).

## 9. Game mechanics: what the player does

Controls are named Input Map actions, context-sensitive, listed in the game's Settings → Controls
(`test_menus`). Every action below is bound; none is planned.

| ID | Group | Action | Key | Status and evidence |
| --- | --- | --- | --- | --- |
| F9.1 | Driving | Accelerate, brake and reverse, steer | W, S, A, D | **tested** (`first_drive_regression.gd`, `test_collision`) |
| F9.2 | Driving | The gear lever, one notch a press along R N D (C92: a real neutral, the engine free in N; a gear against the way the van rolls only from a stop), handbrake | Q, Space | **tested** (`first_drive_regression.gd`, `first_drive_integration.gd`, `test_neutral_gear`) |
| F9.3 | Driving | Indicators, hazards | Z, C, X | **tested** (`first_drive_integration.gd`) |
| F9.4 | Driving | Headlights low, high, off; wipers; horn | L, V, H | **tested** (`test_headlights`, `test_wipers`, `test_sound_states`) |
| F9.5 | Driving | Windows, cab light, centre the view | J, K, I, F | **tested** (`test_cockpit`) |
| F9.6 | Driving | Recover when stuck | R | **tested** (`test_recover_escape`) |
| F9.7 | Both | Switch view: third person or cockpit | B | **tested** (`test_view_switch`) |
| F9.8 | Both | Interact: get in or out, doors, crates | E | **tested** (`test_on_foot`, `test_free_exit`) |
| F9.9 | Phone | Answer a call | T | **tested** (`test_maya_call`) |
| F9.10 | On foot | Move, look, sprint, crouch | W A S D, mouse, Shift, C | **tested** (`test_on_foot`, `test_crouch_strength`) |
| F9.11 | Combat | Aim, fire, reload | right and left mouse, R | **tested** (`test_reload_edges`, `test_hangar`, `test_wharf_fight`) |
| F9.12 | System | Pause; the guards' debug view | Esc, F3 | **tested** (`test_menus`, `test_ai_debug`) |
| F9.13 | Driving model: arcade handling, speed from real movement, collisions that cannot trap the van | **tested** (`test_collision` 44/44, `test_recover_escape`) |
| F9.14 | Objectives and checkpoints: each mission's steps, a map pin and a GPS route along the roads | **tested** (`test_guidance`, `test_map_route`, `test_save_rules`) |
| F9.15 | Combat resolution: hitscan, finite rounds, reloads take time, the guards' behaviour tree | **tested** (`test_ai_combat`, `test_reload_pins`, `test_ai_priority`) |
| F9.16 | Jump (planned on October 19) | **proposed**, then left out: nothing in the four missions needs it; leaving it out **approved by the author** |

## 10. Abilities and power-ups

No upgrades and no power-ups, by design. Mastery is using the same abilities better.

| ID | Ability | Status and evidence |
| --- | --- | --- |
| F10.1 | Drive and operate the van | **tested** (F9.1 to F9.6) |
| F10.2 | The rifle: an M16 Ethan takes from Maya (E), 30 rounds and one spare magazine (C68 replaced Adrian's pistol, 15 and 15), reloads that take the clip's length | **tested** (`test_hangar` H3, `test_ai_combat`, `test_reload_edges`, `test_reload_pins`) |
| F10.3 | Health: shown along the map's foot; at zero the fight is retried from its checkpoint | **tested** (`test_hangar`, `test_wharf_fight`) |
| F10.4 | Crouch and takedown from behind, the three meters (spec §9.3), shown as an icon strip at the top right (C91) | **tested** (`test_crouch_strength`, `test_takedown`, `test_hud_polish` P5-P6) |
| F10.5 | Maya's help (warnings, the gate, the floodlights) arrives through the story, not as an ability | **tested** (`test_escape`, `test_office_escape`) |
| F10.6 | The van's health (C88): 100 at the start, a crash takes 4 for each m/s of its impact above 2 m/s, at 0 the van limps at 20 km/h until recovered (C89); shown in dial G's gap with the heart beside its per cent (C90) | **tested** (`test_van_health` V3-V5, `test_hud_polish` P4) |

## 11. Levels and challenges

Four connected missions, each with one engaging thread (C71), then the ending.

| ID | Mission | Player activity | Status and evidence |
| --- | --- | --- | --- |
| M1 | Night Freight | The van and the route at night in rain, the oncoming van's glare (C96), the deer on the hill road, the hit and its replay, Ethan's panic at bay 2 (C97), the clean-up seen on the shelter camera (C99) | **tested** (`test_opening`, `test_deer`, `test_crossing`, `test_hit_replay`, `test_guidance`, `test_oncoming_glare`, `test_bay_two_panic`, `test_cleanup_clear`) |
| M2 | The Wrong Cargo | Collect a sealed load at the compound, the office block and its coffee machine (C98), see the rifles in the window scene (C100), escape past three patrol guards, their stealth icons showing (C95) | **tested** (`test_mission_two`, `test_compound`, `test_office_block`, `test_office_escape`, `test_escape`, `test_window_story`, `test_coffee_machine`, `test_stealth_marks`) |
| M3 | Dead Freight | The gas station, why berth 2 (C101), the trap at the wharf, Ethan's first fight with a gun, Maya's part revealed | **tested** (`test_gas_station`, `test_waterfront_reason`, `test_wharf_fight`, `test_docks`, `test_four_missions`) |
| M4 | Last Run | Two days later; the roadblock, Adrian's SUV, the airfield and the hangar's armed men, Lily rescued | **tested** (`test_last_run`, `test_roadblock`, `test_adrians_suv`, `test_hangar`, `test_lily_rescue`) |
| M5 | The resolution and the epilogue drive | The home six months later; the drive with traffic and farms | **tested** (`test_epilogue_home`, `test_epilogue_drive`, `test_road_life`) |
| M6 | Difficulty and pacing across the four | | **approved by the author** from the author's playthrough (2026-12-20) |

## 12. Losing or restarting

No permanent game over: failing an objective returns to its checkpoint with the mission's state
restored. The save rules were written before any save code: `docs/PHASE_BRIEF.md`, revision
2026-11-02, approved by the author on 2026-11-03; version 2 (missions in a row) on 2026-11-04,
`b4650fd`.

| ID | Situation | Result | Status and evidence |
| --- | --- | --- | --- |
| F12.1 | Ethan's health reaches zero in a fight | Retry from the fight's checkpoint | **tested** (`test_hangar`, `test_wharf_fight`) |
| F12.2 | Caught by a guard in Mission 2 | Retry the escape | **tested** (`test_escape`) |
| F12.3 | The van flipped, stuck or wedged | Recover (R) to the last safe point; not a failure | **tested** (`test_recover_escape`) |
| F12.4 | Quit mid-mission, relaunch, Continue | The last checkpoint, mission and stage restored | **tested** (`test_save_rules`, `test_session_reload`, `test_quit_mid_cutscene`) |
| F12.5 | A save that is missing, corrupt, from a newer version, or unwritable | Warns, stays playable, never overwrites a newer file | **tested** (`test_save_rules`) |
| F12.6 | Quit, relaunch, confirm by hand | | **tested** by the author by hand (2026-12-20), and **approved by the author** |

## 13. Player skills

Drive cleanly, read the place, keep calm: attention and composure over reflexes, one difficulty.

| ID | Skill | Where | Status |
| --- | --- | --- | --- |
| F13.1 | Smooth driving in rain | Every drive; the ghat road; the epilogue | **tested** by the author in play (2026-12-20); the feel **approved by the author** |
| F13.2 | Following the route | The map, its GPS route, the signs | **tested** (`test_map_route`) |
| F13.3 | Evasion and timing against the guards | Mission 2's escape | **tested** (`test_ai_stealth`); fairness **approved by the author** |
| F13.4 | Composure under fire | Missions 3 and 4 | **tested** (`test_hangar`); the feel **approved by the author** |

## 14. Graphics and styling

A rain-worn industrial town at night: wet blue-grey streets, sodium lamps, fog; detailed
functional realism (C11, C15). The images here are in-engine captures from the game, labelled as
such: `captures/audit/ending/a4/19_the_title.png` (the title), `captures/trees/driver.png` (a
night drive), `captures/tail_lamps/3_braking_now.png` (the van braking).

| ID | Feature | Status and evidence |
| --- | --- | --- |
| A14.1 | Forward+ with MetalFX upscaling; the renderer chosen on 2026-10-30 (C12) | **tested** (every suite runs on it); the look **approved by the author** |
| A14.2 | Hand-written shaders (Assignment 5): the dashboard's night dimming, the foggy windshield | **tested** (`test_materials`, `test_night_dimming` at 30, 60 and 144 fps) |
| A14.3 | Shaders written for the game later: the house's painted wood, shingles and windows; crop fields; hills | **tested** (`test_epilogue_home`, `test_road_life`) |
| A14.4 | GPU particles (Assignment 6): wiper spray, roof spill, rain in lamp light, exhaust vapour | **tested** (`test_wiper_flick_*`, `test_roof_spill_*`, `test_lamp_rain_*`, `test_exhaust_vapour_*`) |
| A14.5 | Animation wired to the player (Assignment 7): getting in the van, the rifle and pistol, the shock | **tested** (`test_animation_*`, `test_reload_*`, `test_shock_*`) |
| A14.6 | Rain on the glass, wet ground, headlights on wet roads | **tested** (`test_windshield_water`, `test_wet_ground`, `test_headlights`) |
| A14.7 | The play screen (C83): help box, map with GPS route, dial G for the speed, gear and the van's health (C90), the rifle's card naming the M16 (C93), the meters' strip (C91), subtitles | **tested** (`test_hud_polish`, `test_map_route`, `test_view_readout`, `test_neutral_gear`) |
| A14.8 | How the house, the drive, the HUD and the night look in play | **approved by the author** in play (2026-12-20) |

## 15. Music and sound effects

| ID | Feature | Status and evidence |
| --- | --- | --- |
| A15.1 | The van, doors, starter, handbrake, phone, breathing and footsteps: generated by the author with ElevenLabs on 2026-12-18 (generated assets, `docs/AUDIO.md`) | **tested** (`test_sound_states` 7/7, `check_sound_loops.py` 0 failures) |
| A15.2 | Rain muffled in the cab and open on foot; the engine from the van on foot; footsteps by surface | **tested** (`test_sound_states`) |
| A15.3 | Ambience and machines of each place, the music: made in code for this game | **tested** (`test_place_sounds`, `test_place_machines`) |
| A15.4 | How it all sounds | **approved by the author**, who listened in play. The licence is settled: the sounds were generated on the author's paid ElevenLabs plan, which includes a commercial licence (ASSETS.md, section 1) |
| A15.5 | The second batch (C85): 57 more sounds generated by the author with ElevenLabs: the M16, the fight, the menus and cues, the van's switches, vehicles on the road, the places' ambience, the scenes' events, the ending's afternoon (`docs/AUDIO.md`) | **tested** (`test_more_sounds` 11/11, `check_sound_loops.py` 0 failures) |

## 16. Technical description

| ID | System | Status and evidence |
| --- | --- | --- |
| S16.1 | Godot 4.7.2, GDScript, one project in `game/`, features in `game/features/` (`docs/ARCHITECTURE.md`) | **tested** (`check_names.py`: every file named for what it holds) |
| S16.2 | Assignment 9's behaviour tree written from scratch (`game/shared/ai/`) and its suspicion meter, deciding for every guard in the finished game | **tested** (`test_ai_*`, `test_guard_search_clearance`); audited (`audit_guard_search.gd`) |
| S16.3 | Saving: one file, version read first, the whole file validated before any state changes, a temporary file renamed over the old one; tests never touch the real save | **tested** (`test_save_rules`; `scripts/run-test.sh` fails on any change to the real save folder) |
| S16.4 | The export: macOS, universal binary, ad-hoc signed, Forward+ (Metal); the preset excludes the tests and dev scenes | **tested** (`logs/a10/export`: the pack listing, the release export, its SHA-256, a headless run of the exported app) |
| S16.5 | Tests: `scripts/run-test.sh` (Godot headless, 60 fps), every suite listed in `scripts/tests.txt` | **tested** (183 of 183) |
| S16.6 | Frame budget on the author's Mac (an M4 MacBook Air) | **tested** on the CPU (`PERFORMANCE.md`); measured in the game's window on battery: 67.6 FPS over a 10-minute drive, 24 of 600 seconds below 45 (P9 nearly, not as worded; not on power) |

## 17. Production plan

The plan was twelve weeks to 2026-12-20 (docs/ROADMAP.md). What happened, by tag: `a5` shaders,
`a6` particles, `a7` animation, `a8` the pitch, `a9` the game AI, taught; then the story and
camera rework (C71 to C83) and this release, tagged `a10`. The two films are the last step.

## 18. Risks and mitigations

| Risk | State |
| --- | --- |
| The frame rate on the M4 with the epilogue's traffic and long view | Measured on the CPU, and in the game's window on battery (67.6 FPS on average over the loop road; the epilogue not measured apart) |
| A downloaded asset's licence | Each recorded with its source (SOURCES.md); no unresolved licence known |
| The exported app on another Mac | Ad-hoc signed, not notarized: macOS asks before opening it there |
| The generated sounds | Settled 2026-12-19: generated on the author's paid ElevenLabs plan, which includes a commercial licence (ASSETS.md, section 1) |

## 19. Open questions and recorded decisions

Every decision since October 19 is in `docs/DESIGN_DECISIONS.md` (C01 to C106). The author's own
questions are settled: on 2026-12-20, having tested everything, the author approved every line
(F6.6), how the game looks and sounds (A14.8, A15.4), its fairness and fun (F7.7, F13), and the
human checks (persistence by hand F12.6, play against the guards, the exported build); F6.7 is voiced.

## 20. Definition of done

| Item | State |
| --- | --- |
| Four missions playable from launch to the end | **tested** (the playthrough bot reaches the title) |
| Checkpoint saving under rules written first | **tested** (`test_save_rules`) |
| One compact combat encounter (now two fights: the wharf, the hangar) | **tested** |
| A front menu usable by keyboard alone, focus set on start, names a screen reader can read | **tested** (`test_menus`) |
| A clean clone imports and passes every check, including `teach/` | **tested** (TEST-REPORT.md, the final project section) |
| An export | **tested** (built and run headless) and played by the author: **approved by the author** |
| The author's own full playthrough | **tested** by the author, who played everything, iterated and approved it (2026-12-20) |

## Changes since October 19

| Change | Why | Decision |
| --- | --- | --- |
| Four missions with one engaging thread each: Dead Freight and Last Run each a mission of its own | The author found the story disconnected; one engaging thread per mission | C71, C74 |
| Third person by default while driving, the cockpit on B | The professor's feedback on the camera | C71 |
| The hit seen from the van, then replayed by the bus shelter's camera | A hint that someone recorded it | C79 |
| A rifle (M16) in place of the pistol; a takedown from behind; three meters | Combat and stealth in more than one place | C68, C74, rework spec §9.2 |
| Mission 2's two-floor office block; SUVs that chase | Larger interiors and pursuit | C71 |
| The house built for the game with its own shaders | The author wanted the home real | C82 |
| Instructions as a help box with key caps, a GPS route, subtitles over the objective | A professional play screen | C83 |
| Sounds generated with ElevenLabs | The author's plan since 2026-10-18 | C80 |
| The patrol guards stop short of solid things when they search | Assignment 10's audit found them walking through the warehouse | R8, revised (CHANGE-BRIEF.md) |
| A windsock, a channel buoy and traffic cones made for the game; the harbour mouth's beacons set red right returning | The author wanted more of the game made by us, recorded honestly in ASSETS.md; the beacons were found swapped | C84 |
| The airfield's derelict corner, the furnished office, a moored rig, the depot's and the viewpoint's props | The author found the airfield and the hangar office empty and asked for livelier places, downloaded | C87 |
| The objective's line gives no directions, the titles name each stop; the van's health with its icons | The author found the line under the objective, its distance and the help line's wording unclear, and asked for the van's health | C88 |
| The lamp rain's colliders take their height fields once, not every frame | The game ran at 9 to 15 FPS in its window; trials found them redrawing the forest every frame | C89 |
| Dial G in the corner; the meters on foot as an icon strip at the top right | The author chose them among designs drawn first | C90, C91 |
| A real neutral on Q, the engine free in N | The author: "lets do this with N as well"; "A real neutral on Q" | C92 |
| The rifle's card and the controls name the M16 | The card said PISTOL under the M16's shape | C93 |
| Jump left out | Nothing in the missions needs it | (F9.16) |
| Every spoken line voiced, a voice for each speaker | The author: "add ethan and maya voice from eleven labs"; "where ever there are dialogues use a voice" | C94 |
| A stealth icon over each guard, its ring filling with his suspicion | The author: players should see stealth icons, not the debug view | C95 |
| The oncoming van's lamps and glare as our van's, seen from the front | The author found its lights "just looks like globes" | C96 |
| Ethan's panic at bay 2, and the depot yard after it | The author: "make sure ethan face looks terrfied"; "add some other shot in that gap" | C97 |
| A coffee vending machine in the drivers' room | The author: "the coffee machine doesnt look like coffee machine" | C98 |
| The clean-up seen through the shelter camera's night view | The author: "make it clear visible like a night vision camera" | C99 |
| The window scene in story order, the men on the floor | The author: "the cut scenes needs to build up the story" | C100 |
| A scene for why Ethan drives to berth 2 | The author: "add a smooth cut scene why we are driving to waterfront" | C101 |
| Adrian's SUVs as a 2021 Cadillac Escalade | The author: "download the cars from internet, nice looking large suvs realistic cars" | C102 |
| GO DARK in a narrow forest track | The author: an SUV driving past a dark van on the open lay-by "doesnt make sense" | C103 |
| Cinematic shots of the chase | The author: "smooth and realistic cinematic shots" | C104 |
| A store to walk into, a cashier at the counter | The author: "get already available assets where ethan can walk into and pay" | C105 |
| The video on the phone, a photo on the poster | The author: "play the real video on phone here"; "add a character photo" | C106 |
