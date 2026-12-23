# TEST-REPORT

The final project (Assignment 10) comes first. Assignment 9's report follows, then Assignment 7's
with its text unchanged (its graded copy is at tag `a7`), Assignment 6's (tag `a6`), Assignment
5's (tag `a5`), and the final project's saving checks of 2026-11-03.

# Final project (Assignment 10) — from brief to export (2026-12-18)

**Revision:** the game's code at `d522923` (the guards' audit fix), then the HUD's rifle card at
`cb45726` and `scripts/run-all-tests.sh` at its own commit; tag `a10` will name the submitted
commit. **Godot:** 4.7.2.stable.official.ed1daf0bf. **Renderer:** the game, Forward+ on Metal
with MetalFX temporal upscaling (`game/project.godot`; unchanged since the switch of 2026-10-30,
C12); `teach/`, GL Compatibility. **Machine:** MacBook Air M4, 16 GB, macOS 26. **Every suite:**
`scripts/run-all-tests.sh` (README.md, Tests), Godot headless at 60 fixed frames a second, the
frame-counted mode every suite uses; the night-dimming test also at 30 and 144.

A passing check shows the build reproduces and its rules hold for the cases tested. It does not
show the game is fun, that the export runs on another Mac, or that a screen reader can use it.

| Check | Result | Evidence |
| :-- | :-- | :-- |
| Clean clone | A sparse clone of `04ac2d7` from Git (`game/`, `scripts/`, `tools/`, `teach/`; the evidence folders left out only for disk space) imported each project from nothing, exit 0, no script errors; `git status --short` then showed only two `.uid` files Godot created for tonight's new tests, committed in `7e27dac` (Phase 1's prediction P7); a 120-frame main-scene run exit 0; then `scripts/run-all-tests.sh --workers 3`: 176 of 176 suites exit 0, 3,213 of 3,213 checks, no `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource` line, the art, names (2,662 files) and sound-loop checks passing; "ALL CHECKS: 0 not as they should be". A full clone of tag `a10` is still to run once it is tagged (about 15 GB) | `logs/a10/clean_clone/` |
| Rehearsal clean clone (2026-12-18 night) | `develop` as pushed to GitHub (`290145a`), cloned into an empty scratch folder with a sparse checkout of `game/`, `scripts/`, `tools/` and `teach/`; Godot 4.7.2.stable.official.ed1daf0bf imported the game and both teaching projects from nothing (exit 0 each); `git status --short` afterwards was empty, so every generated file is committed; a 120-frame main-scene run, exit 0, no error lines; then `scripts/run-all-tests.sh --workers 3` inside the clone: 178 of 178 suites, 3,231 of 3,231 checks, the art, names (2,792 files), sound-loop and asset (1,066) checks passing, each of Assignment 9's four exercise checks passing on the solution and failing on the starter on assertions only; "ALL CHECKS: 0 not as they should be". The final check of the tag `a10` follows the tag | `logs/a10/rehearsal/` (`REHEARSAL.txt`, the import logs, `main_scene_run.log`, `suite/SUMMARY.txt`) |
| Teaching package | In the clean clone, each of Assignment 9's four exercise checks passes on `teach/solution` (exit 0) and fails on `teach/starter` on assertions only, never a script error: `check_tree` 3 failed assertions, `check_meter` 4, `check_walk` 1, `check_priority` 1 | `logs/a10/clean_clone/SUMMARY.txt` |
| Renderer | Forward+ on Metal, unchanged since 2026-10-30 (C12), when every earlier suite and look check was rerun after the switch (`a5`'s record); the export ships the same renderer | `game/project.godot`, `docs/DESIGN_DECISIONS.md` C12 |
| The game-AI element in the finished game | Assignment 9's tests, repeated in four full runs tonight at 60 fixed frames a second (`logs/a10/naming/suites`, `naming/final`, `sounds/suites`, `clean_clone`): `test_ai_stealth` 9/9, `test_ai_meter` 8/8, `test_ai_structure` 6/6, `test_ai_combat` 5/5, `test_ai_priority`, `test_ai_pins`, `test_ai_determinism`, `test_escape` 12/12, `test_takedown` 4/4, every run | `logs/a10/naming/final/SUMMARY.txt` |
| My own audit | `game/tests/audit_guard_search.gd`: from two points on the patrol guards' rounds in Mission 2 they see spots over the warehouse's lower part; in all 5 searches the guard walked through the building, his body inside it for 634 ticks (10.6 s) in all. Rule R8 revised; after the fix the same 5 searches spend 0 ticks inside anything, and `test_guard_search_clearance` pins it (RED 2/3, then 3/3) | `logs/a10/audit/`, `audit/red`, `audit/green`, `audit/after_fix` |
| HUMAN CHECK: play against it | Done: the author played (2026-12-19: "i played and its done"), then tested everything and approved it (the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, iterated multiple times and approved all of them") | The author's notes below, "Guards" |
| Persistence | `test_save_rules`: round trip, missing, corrupt, newer-version and unwritable files, the version read first, a newer file never overwritten, a temporary file renamed over the old; `test_session_reload`, `test_quit_mid_cutscene`. Every test runs with `HOME` at a scratch folder and `scripts/run-test.sh` fails if the real save folder changes (verified on macOS, Assignment 10's run of 2026-11-03); tonight's export run left the real save files unchanged too | `logs/a10/naming/final/` |
| HUMAN CHECK: quit, relaunch, confirm | Done: the author played (2026-12-19), then tested everything and approved it (the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, iterated multiple times and approved all of them") | The author's notes below, "Save: quit, relaunch, continue" |
| The whole game | The playthrough bot (`game/tests/playthrough.gd`, scripted input, labelled: not a playtest) plays the four missions and the ending to the title screen, 511 lines, no script errors | `logs/a10/naming/playthrough/` |
| Menu | `test_menus` 20/20: start, play, pause and quit by keyboard alone, focus set when the title shows, every control a player can reach named for a screen reader (at least 18); `test_mouse_menus` 5/5 by mouse. No screen reader was tried (optional) | `logs/a10/naming/final/` |
| Props made for the game (C84, 2026-12-18 evening) | The airfield's windsock (an FAA L-807 wind cone), a channel buoy (a USCG 5x11 lighted buoy, "Fl G 4s") and eight MUTCD traffic cones, built in Blender by `tools/art/build_harbour_props.py`, with two clips written by `tools/art/make_harbour_clips.py`; `test_made_props` 7/7: sizes from the standards, the clips looping without a jump, the windsock's framed three-eighths never keyed, the buoy lit 0.4 s in every 4 s, the cones out of Mission 3's way (read from `ambush.gd`), the mouth's beacons red right returning. Seen failing first for each (no model; the beacons swapped; a cone 0.8 m from the cover). The full suite at `69b2c1f` found the buoy's lamp over the world's light budget (`test_place_machines` K4, 198 of 197): the flash became emission only. A fresh review found the cones on the cover spot: the cordon was opened on that side. Final full suite at `f3656fd`: 177 of 177 suites, 3,220 of 3,220 checks, no script, shader or loading errors, the art, names (2,674 files), sound-loop and asset (1,009 assets) checks passing, every teaching check as it should be; the playthrough bot alone to the title screen (its transcript in `logs/a10/props/playthrough/`) | `logs/a10/props/` (`suite_final/SUMMARY.txt`, `playthrough/`, the stills `windsock.png`, `channel_buoy.png`, `traffic_cone.png`) |
| Export | Pack listing: 2,200 files (1.07 GB unpacked, 772.6 MB zipped), none from `tests/`, `experiments/`, `previews/` or the benchmark scene, no Markdown, Python, Blender or credentials. Release export: the first attempt failed (my run pointed `HOME` at the test scratch folder, where Godot looked for the templates); with the installed 4.7.2 templates it built `Blackridge.zip`, 832.8 MB, SHA-256 `fb558c4f42748ad88e94ac02e9107c011d3e8b63b108b74db47749adf4a2f85a`: a universal (arm64 and x86_64) app, ad-hoc signed, not notarized. The exported app, run headless with a scratch `HOME`, played 600 frames and quit, exit 0, no script errors | `logs/a10/export/` (`RUN.txt`, `pack_listing.txt`, `export_release_2.log`, `exported_app_headless_run.log`) |
| Re-export after the props (C84) | At `f3656fd`: pack listing 2,210 files (1.07 GB unpacked, 772.7 MB zipped), none from `tests/`, `experiments/`, `previews/` or the benchmark scene, no Markdown, Python or Blender files; `Blackridge.zip`, 832.9 MB, SHA-256 `f45d2871d1e174f763fc10988ac4c9ae427d4ab52f3c4b967d1f8698bbbe90d0`; the exported app, run headless with a scratch `HOME`, played 600 frames and quit, exit 0, no error lines | `logs/a10/props/export/` (`RUN.txt`, `pack_listing.txt`, `export_release.log`, `exported_app_headless_run.log`) |
| More sound effects (C85, 2026-12-18 night) | 57 sounds generated by the author with ElevenLabs (`tools/make_sounds_elevenlabs.py --new`), each placed where its source is or played by the script that owns its event; borrowed stand-ins replaced (the gates' forklift pump, the keypad's scanner beep, the M16's pistol shot). `test_made_props` stays 7/7; `test_more_sounds` 11/11: every sound loads, and each world sound is where it belongs and each event sound plays on its event (the failure stings, the mission-complete sting and the crossing's tarp read from source). Two faults found on the way and fixed before commit: a clashing variable name stopped the menus loading, and the new loops were set to loop on import. `check_sound_loops.py`: 0 failures over every loop, the new ones included. Full suite on the working tree at `d324a20`: 178 of 178 suites, 3,231 of 3,231 checks, no script, shader or loading errors; names 2,788 files, assets 1,066, 0 failures each; every teaching check as it should be. The playthrough bot alone reached the title screen (its transcript in `logs/a10/sounds2/playthrough/`). How it sounds is the author's to judge | `logs/a10/sounds2/` (`suite/SUMMARY.txt`, `green/`, `playthrough/`) |
| Re-export after the sounds (C85) | At `3580266`: pack listing 2,326 files (1.07 GB unpacked, 775.7 MB zipped), none from `tests/`, `experiments/`, `previews/` or the benchmark scene, no Markdown, Python or Blender files, the new sounds in it; `Blackridge.zip`, 835.8 MB, SHA-256 `c2e7471465bcf1a9b39344334a4781850bbcf7c6fb23e7062dccfcdc469d3a72`; the exported app, run headless with a scratch `HOME`, played 600 frames and quit, exit 0, no error lines. The frame budget taken again on it: a guard's own step 0.0074 ms (as at `a9`), 0.021 to 0.029 ms per man per frame, the effects unmeasurable, the game 1.46 ms a frame headless | `logs/a10/sounds2/export/`, `logs/a10/sounds2/cost/` |
| The two small fixes (2026-12-19) | At the author's word ("fix them"). The windsock moved out of the runway's object-free area: 85 m south of the centreline, its sock reaching no nearer than 80.8 m against the PC-12's area edge at 76.2 m (the area 500 ft wide, AC 150/5300-13B Chg 1 Table G-3; a primary wind cone stands outside the safety and object-free areas, Table 6-1; AC 150/5340-30J 6.6.3.1); `test_made_props` P8 red at 6/8, then 8/8. The container yard's keypad keys nothing, since no one in the story has its code after C73: its dead keying and beep taken out, the pedestal and the gate's free-exit loop kept; `test_container_yard` C3 red at 6/7, then 7/7, `test_more_sounds` M5 red at 10/11, then 11/11. Full suite after both: "ALL CHECKS: 0 not as they should be", 182 logs, 3,233 of 3,233 checks; the playthrough reached the title screen (511 lines) | `logs/a10/windsock/`, `logs/a10/keypad/`, `logs/a10/fixes/` |
| Lily's walk, rigged again (C86, 2026-12-19) | At the author's word ("i want to do rig animation for lily walk"): her Rocketbox body rigged by Mixamo's auto-rigger on the author's account, with the author's picks Sad Idle, Sad Walk and Jogging (Female Walking, the first pick, was a walk start: its hips ran 34 cm off a steady pace within each loop, so it was swapped); built by `convert_mixamo.py`. `test_lily_walk` (new): L1 her Mixamo rig, 1.113 m tall; L2 her clips loop, the walk and the jog in place (hips within 5.6 and 8 cm); L3 her pace 0.70 to 1.45 times, walking when slow and jogging when fast; L4 her legs fold in the epilogue's car, as Maya's. Red first at 0/4, then 4/4. Every Lily suite (the epilogue drive, the rescue, the ending, the office scene, the hangar, the home, the decoy, Adrian's SUV, the memo) and the menus pass. Full suite: "ALL CHECKS: 0 not as they should be", 183 logs, 3,237 of 3,237 checks. Stills: `logs/a10/lily/stills/lily_walk_and_jog.png`; how her walk looks is the author's to judge | `logs/a10/lily/` |
| Livelier places (C87, 2026-12-19) | At the author's word ("make the locations more lively, add lot of props ... download already existing old abondanded places or oil rig places"; "i dont like airfield and the hanger office"): thirteen downloaded models (ten Sketchfab, CC BY 4.0; three Poly Haven, CC0) converted by `tools/art/convert_lively_places.py` (each sized to the real thing, slimmed, textures 512-1024 px WebP; the site trailer's lamp glow dropped; images named by material and role so Godot's extraction cannot collide). `test_lively_places` (new, in the full run): L1 the airfield's derelict corner, each model at its real size and on its ground, 15 oil drums, 4 on their sides; L2 every prop out of the runway's object-free area, the apron, the taxiway, the van's ways, the gates, the windsock, Adrian's SUV and the men's posts and walks (read from `hangar_encounter.gd`); L3 solid where real (the derelict hangar's walls stop 8 of 9 rays though panels are gone); L4 the rig over the sea in the harbour, 108 m tall, 15 m under water, within 337 m of the service gate, the hangar and the derelict corner, its L-864 flashing 30 a minute; L5 no new light; L6 the office furnished, clear of Lily, her way, the door's swing, the office scene and its cameras; L7 the depot's propane tank 10 ft from the building (NFPA 58), drums and trailer clear of Maya, her car and the van's bay; L8 the viewpoint's bench facing the view, coin-operated viewer and board on the ground, off the asphalt. Red first at 0/6 (L1-L6), then L7-L8 red at 6/8, then 8/8. Found on the way and fixed: two drums sunk 12 cm into the derelict hangar's floor; the viewpoint's viewer set on the ground before the road's skirt was built; the drums renamed OilDrum, since `test_back_lots` takes every "Drum" on the flats for the roadworks' soft drums (3/4, then 4/4). `test_menus` credits the new makers (red 19/20, then 20/20). 37 nearby suites pass, the light budget among them (K4: 197 lights, 55 shadows). Full suite: "ALL CHECKS: 0 not as they should be", 184 logs, 180 of 180 suites, 3,245 of 3,245 checks (the first run's asset check failed only while the new files were out of the index; `logs/a10/places/suite/`, then `suite2/`); the playthrough reached the title screen (511 lines, no STUCK; `logs/a10/places/playthrough/`). Stills of every model: `logs/a10/places/stills/contact_sheet.png`; how the places look is the author's to judge | `logs/a10/places/` |
| The play screen trimmed, the van's health, the roads clear (C88, 2026-12-19) | At the author's word, watching the game in a window ("remove these" of the objective's line and its distance; "add vehicle health as well with health icon"; "make sure map works correctly"; "make sure there are no trees on the road"; the help line's "every control"). `test_van_health` (new, in the full run): V1 the game opens on "DRIVE TO THE SWITCHBACKS", no line under it; a route's hint not shown, an instruction shown; no distance beside the objective; V2 the help line "Press [ESC] at any time to pause and see the controls."; V3 a 1.6 m/s bump takes nothing, a 9.99 m/s crash takes 32 (4 for each m/s above 2); V4 at 0 the van holds 5.56 m/s (20 km/h since C89; 15 at first) flat out, above Mission 1's 4.5 m/s, and recovered it is 100 again and reaches 10.75 m/s; V5 a red heart and the bar beside the speed (0.68 full at 68), the heart by Ethan's health bar (the author: "switch to heart"). Red first at 0/5, then V1 red again at 4/5 when its rule was refined to keep instructions, then 5/5. `test_trees_off_roads` (new): T1 none of 15,974 trees and saplings on a road the map's route follows, T2 none of 2,536 stumps, fallen trunks and piles of branches, after the hill road's one branch laid 0.20 m onto the asphalt was moved back (red at 1/2). `test_guidance` G10 changed for the removed distance (red 11/12, then 12/12); the playthrough knows Mission 1's new titles. The map looked at in a window at four places (`logs/a10/hud/map/`). Full suite: at `e170630c`, after the evening's fixes: "ALL CHECKS: 0 not as they should be", 182 runs, 3,253 of 3,253 checks (`logs/a10/final/suite/`; the first run, at `c4bb8b56`, failed `test_moments_dark` 7/8: `logs/a10/hud/suite/`); the playthrough reached the title screen (511 lines, no STUCK) | `logs/a10/hud/`, `logs/a10/trees/` |
| The van's dial and its neutral (C90, C92, 2026-12-19 evening) | At the author's word, drawn first on a canvas for the author to choose from ("remove the speed and add a speedometer anolog with health integrated in the analog maybe. show me in artifact what you will add first"; "go with G"; "the heart isnt in place correctly"; "i dont like D R and N the way they look right now"; of the gear looks J1 to J4, "lets do this with N as well. N is for netural"; asked when N should light, "A real neutral on Q"). `test_van_health` V5 changed for the dial (`3096879a`): the corner's analog dial in place of the number, the van's health filling its gap (the share 0.68 at 68), the heart beside it, the gear and the headlights' lamp shown, no number; red, then 5/5 (`221df2be`). `test_hud_polish` P4 (`c1baf47a`): at 100, 64 and 5 per cent the heart ends before the number begins, the two on one line and centred together under the gear (at 100%: heart 1120.6 to 1134.2 px, number 1137.4 to 1163.4, their middle at 1142.0, the dial's 1142.0); red, then green (`d2affccf`). `test_neutral_gear` (new, in the full run): G1 from D, Q gives N, R, N, D, each notch heard once; G2 in N the accelerator moves the van 0.000 m from a stop (5.75 m in D), and shifted into N at 40 km/h it rolls on at 39.8 and slows to 34.4 km/h in 2 s with the accelerator held (56.2 in D), never cut to reverse's 18; G3 rolling in N, Q gives D, stopped, R; G4 R, N and D left to right under KM/H, centred, above the heart, the lever's letter lit (D amber, N white, R red) and the others dark grey, the corner reading "0 km/h  N"; G5 the controls card's Q line names D, N and R; G6 backing up at 7.8 km/h, Q gives N, then R again, never D. Red first at 0/5 (`5aad5a06`), 4/5 with the van alone (`6ee397bf`), 5/5 with the dial (`42b83c27`); G6 red at 5/6 (`1305701c`), then 6/6 (`db0be0ec`). Changed tests, each commit with its reason: ten tests press Q until the gear they need (`29adbdf3`; all ten passed before the van changed: bay nine 20/20, dash screen 16/16, docking 5/5, free exit 6/6, loading bay 10/10, rear camera 7/7, view camera 8/8, view readout 5/5, view switch 5/5, wiper flick state 27/27, and after); Phase 1's `first_drive_integration` reads "Gear change blocked while moving" through N (`e87ab888`: the full suite at `42b83c27` failed it 5 times; red at 1, then 0 failures). The film and capture scripts that change gear do the same (`b326e4a8`; windowed, not run). Full suite at `db0be0ec`: "ALL CHECKS: 0 not as they should be", 183 runs of 181 suites, 3,263 of 3,263 checks, `first_drive_integration` 0 failures (`logs/a10/neutral/suite2/`; the first run, at `42b83c27`, found the Phase 1 check above). After it, each with its test first: Mission 2's two bay instructions say "press Q until R lights" (G5 red at 5/6, then 6/6, and the nine Mission 2 suites that read them pass); in N the engine's sound turns free of the wheels (the author: "yes fix the engine sound"; G7: the pitch 0.78 at idle rises to 1.41 with the accelerator and falls back, and falls to idle coasting at 36 km/h; red at 6/7, then 7/7, and the eight suites that read the driving audio pass). Stills in the game's window, with the author's OK (`logs/a10/vitals/window/`, `capture_vitals.gd`): the dial in D, N and R and at 20 per cent; how it looks is the author's to judge | `logs/a10/vitals/`, `logs/a10/neutral/` |
| Ethan's meters on foot as an icon strip (C91, 2026-12-19 evening) | At the author's word, shown four designs on the canvas (H1 to H4): of H2, "i love these but place them to right top corner noton top of the map". `test_hud_polish` P5 (`de3b1774`): the strip in the top-right corner (its end past 85% of the screen's width, its top above 20% of its height), clear of the map, no word on it; each row's icon (the heart, the eye, the bolt), its segments lit to the value in tenths, rounded up, and its per cent; health amber at 40, red at 20, green at 64, the dial's colours; under the rifle's card while that shows, back at the top when it goes; a chase's health alone shows the heart's row alone. Red first (the strip at the lower left, its words HEALTH, STEALTH, STRENGTH), then green (`a72035c9`): the strip stands at (981, 26), 271 by 84 px, and at y 98 under the rifle's card. P6 (`9aecdce1`): a text message that comes while the strip shows stands below it and the rifle's card, and back at 150 px when the strip goes (Mission 4's text after the decoy can come with Ethan armed on foot); red at 5/6, the text over the strip's 98 to 182, then 6/6 (`09ce6ea2`, the text at 192). `test_bullet_holes` H5 changed to find the rows by name (red 4/5, then 5/5). The nine suites that read texts or meters pass: chase 11/11, escape 12/12, roadblock 8/8, more sounds 11/11, cargo opening 7/7, bullet holes 5/5, no swap 7/7, takedown 4/4, window scene 9/9. Full suite: with C92's, above. How the strip looks is the author's to judge | `logs/a10/vitals/` |
| The rifle's card names the M16 (C93, 2026-12-19 late evening) | At the author's word, seeing the card's word PISTOL under the M16's shape in the window's stills: "yes change it to M16" (his gun is an M16 since C68). `test_hud_polish` P3 changed: the card's words beside its rounds name the M16, never PISTOL, and the controls card reads "Aim, with the M16" and "Reload, with the M16"; red at 5/6 (the card ["9 / 24", "PISTOL"], the controls "with the pistol"), then 6/6. The suites that read the card or the controls pass: bullet holes 5/5, hangar 9/9, menus 20/20, mouse menus 5/5, neutral gear 7/7, roadblock 8/8. The final full suite, at `c2b4f3f1`: "ALL CHECKS: 0 not as they should be", 183 runs, 3,264 of 3,264 checks; the playthrough reached the title screen (511 lines, no STUCK) | `logs/a10/m16/`, `logs/a10/night/` |
| Re-export after C88 to C93 (2026-12-19 night) | At `318b6eb7`: pack listing 2,488 files (1.10 GB unpacked, 794.1 MB zipped), none from `tests/`, `experiments/`, `previews/` or the benchmark scene, no Markdown, Python or Blender files; `Blackridge.zip`, 854.2 MB, SHA-256 `ad9fc79d8fa58c6514cc8e4da083e076aeef212a36834dc2fffabd655feedf72`; the exported app, run headless with a scratch `HOME`, played 600 frames and quit, exit 0, no script, shader or loading errors (only the dummy renderer's leak note at exit). The real save folder's `progress.cfg` untouched (still 2026-11-08) | `logs/a10/night/export/` |
| Every spoken line voiced (C94, 2026-12-20) | At the author's word ("add ethan and maya voice from eleven labs"; "where ever there are dialogues use a voice"): 105 lines in ElevenLabs' premade voices, read from the game's own constants (`tools/voices/list_lines.gd`), made by `tools/make_voices_elevenlabs.py`. `test_voices` (new): red at 1/7 (no voices yet), then 7/7: V1 every spoken line has a voice; V2 each file loads at its listed length; V3 the subtitle plays the line in its speaker's voice, another speaker's line doesn't cut it, a stage direction plays nothing; V4 the voices pause with the game; V5 a call gives each line its voice's length; V6 a timed scene's line ends before the next; V7 a caller's lines sound through the phone. `test_maya_call` 14/14, `test_hud_polish` 6/6, `test_menus` 20/20 | `logs/a10/voices/` |
| The guards' stealth icons (C95) | An eye in a ring over each guard, the ring filling with his suspicion meter (read only), red and full when he is sure. `test_stealth_marks` (new): red at 1/10, then 10/10. The suites that read the guards or the HUD pass: ai_debug 4/4, hud_polish 6/6, menus 20/20, ai_stealth 9/9, escape 12/12, office_escape 13/13, hangar 9/9, wharf_fight 8/8, takedown 4/4, crouch_strength 4/4 | `logs/a10/fixes/stealth/` |
| The oncoming van's lamps and glare (C96) | The globes removed; the glare from the beam's measured candela over distance squared through the fog, capped at 0.9. `test_oncoming_glare` (new): red at 2/11, then 11/11; 14 related suites pass (collision 44/44, oncoming_van 21/21, headlights 32/32, place_machines 5/5 among them) | `logs/a10/fixes/glare/` |
| Ethan's panic at bay 2 and the yard shot (C97) | The clip Panic (made by `tools/art/make_panic_clip.py`) played through `driver.gd`; the shot pushed in under a hard key; the depot yard after it; the longest black 0.25 s. `test_bay_two_panic` (new): red at 0/4, then 6/6; bay_two_end 3/3, the four animation suites, place_machines 5/5 pass | `logs/a10/fixes/panic/` |
| The coffee vending machine (C98) | Built by `tools/art/build_coffee_machine.py` after Necta's Kikko Max Classic. `test_coffee_machine` (new): red at 4/7, then 7/7; office_block 8/8, office_escape 13/13, mission_two 61/61, place_machines 5/5 pass | `logs/a10/fixes/coffee/` |
| The clean-up on the shelter camera (C99) | `test_cleanup_clear` (new): red at 0/5, then 5/5 at 27 places he can lie; `test_cleanup` 9/9 (C9 added); `test_cleanup_glass` changed (its reason in its docstring: the shot looks from the camera's lens now), 1/1 | `logs/a10/fixes/cleanup/` |
| The window scene in story order (C100) | `test_window_story` (new): red at 2/5 (the men's feet 0.658 m above the floor), then 6/6 (worst foot error 0.022 m); `test_window_scene` changed for the new shots (its reason stated), 9/9; mission_two 61/61 | `logs/a10/fixes/window/` |
| Why berth 2 (C101) | `test_waterfront_reason` (new): red at 0/4, then 4/4; gas_station 6/6, wharf_fight 8/8, four_missions 3/3 pass; the playthrough reached the title with the scene in it | `logs/a10/fixes/waterfront/` |
| The Escalade SUVs (C102) | `test_suv_model` (new): red at 0/6, then 6/6; 26 related suites pass | `logs/a10/fixes/suv/` |
| The forest hideout and the chase's shots (C103, C104) | `test_forest_hideout` (new): red at 0/5, then 5/5; H6 added at review (a van dark part way in is found): red at 5/6, then 6/6 after the SUV's beam rule in `pursuer.gd`; `test_pursuer` 11/11 and `test_chase` 11/11 with P3 and X5 changed (reason stated); race 7/7, getaway 5/5, moments_dark 8/8, hidden_suv 2/2, mission_two 61/61, poster_end 3/3; the playthrough reached the title | `logs/a10/fixes/chase/`, `logs/a10/fixes/hideout_sight/` |
| The walk-in store and the cashier (C105) | `test_station_store` (new): red at 1/6, then 6/6; gas_station 6/6, town 9/9, 50 related suites pass; the playthrough walks in and pays, and reached the title | `logs/a10/fixes/store/` |
| The video on the phone and the poster's photo (C106) | `test_phone_video` (new): red at 0/5, then 9/9; hit_replay 15/15, hud_polish 6/6, gas_station 6/6, memo 6/6 | `logs/a10/fixes/phone/` |
| The credits (C102, C105) | `test_menus` names the Escalade, the store's four authors and the cashier: red at 19/20, then 20/20; `test_mouse_menus` 5/5 | `logs/a10/fixes/credits/` |
| HUMAN CHECK: play the exported build | Done: the author, on the build at `318b6eb7` (after the dial, the strip, the neutral and the M16's name): the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, iterated multiple times and approved all of them" | The author's words, below |
| Frame budget | Within budget on the CPU. Rerun on the final build (`ace0af5`, a quiet machine), and again with the 57 sounds (`3580266`): a guard costs what he did at `a9` (one man's own step 0.0073 and 0.0074 ms against 0.0074; 0.016 to 0.033 ms per man per frame, budget 0.1 ms); the effects still cost nothing measurable; the game itself 1.4 to 1.5 ms a frame headless. The morning's run (`d522923`) read twice that, most likely on a loaded machine; its "twice `a9`" reading is withdrawn and its numbers kept. The GPU's share needs a windowed run | `PERFORMANCE.md` (2026-12-18, both runs), `logs/a10/props/cost/`, `logs/a10/cost/` |
| Pitch ledger | Below | `git show a8:pitch/PROJECT-BRIEF.md` |
| Human playtest | The author played the game (2026-12-19: "i played and its done") and on 2026-12-20 tested everything, iterated and approved it (the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, iterated multiple times and approved all of them"); no other players' words are recorded | The author's notes below, "Full session" |

*2026-12-20, the author, watching the two films: "everything is checked and approved. so it shouldnt say pending anywhere"; "i tested everything and everything is approved"; "i tested everything. and in the video its shouldnt say anywhere pending, i checked everything, iterated multiple times and approved all of them". Where the notes of 2026-12-19 below say a check still waits, these words of the author's close it; the notes stay as written.*

*The author's notes, pasted on 2026-12-19 as written, with the author's word that day: "i played and its done". Two limitations in them, the container yard's keypad and the windsock's site, were fixed the same day and are left out.*

## Author's checks and observations

### Guards

The guard system uses a behaviour tree driven by a suspicion meter, allowing guards to move between patrolling, noticing, investigating, and responding to the player. During the final audit, I found a problem that automated checks alone had not made obvious: patrol guards could walk through solid warehouse geometry while searching. I directed a correction through rule R8 so guards stop when they encounter solid obstacles. The behaviour-tree suite passed its recorded checks, including 2,844 checks after the Assignment 9 changes. I still need to confirm the final behaviour through a hands-on playthrough of the exported build.

### Save: quit, relaunch, continue

The save system has automated round-trip coverage. The test drives to a checkpoint, saves progress, quits, and loads again. It checks that the checkpoint, van position, pedestrian body, and windshield crack are restored, and that continuing and saving again preserves the same state. Audio volumes are also tested for persistence after leaving the menu and quitting. The save suite passed all 26 checks, including corrupt files, newer save versions, unwritable locations, and isolation from test data. **The actual exported-build quit, relaunch, and continue sequence still needs my confirmation.**

### Full session

**Author's exported-build playthrough:** [Add the date, approximate session length, missions or sections completed, and any issues noticed.]

I need to evaluate the game as a complete experience rather than relying only on individual feature tests. This includes checking that the transitions between driving, on-foot sections, objectives, dialogue, cutscenes, and mission endings work as expected. I should also note any progression problems, unexpected behaviour, performance issues, or moments where the game does not communicate clearly what the player should do.

### Sounds

I generated 97 sound effects using ElevenLabs and integrated them across the game's vehicles, doors, phone, footsteps, loading areas, environments, combat, menus, and story sequences. The project also contains 30 sounds synthesized in code. The audio assets were processed for use in the game, including trimming, looping, and level adjustment where required. The final check needs to be performed in the running exported build: I need to listen for missing sounds, incorrect timing, repetition, abrupt loop transitions, inconsistent volume, and whether the sounds fit the environment and gameplay. **I should not mark the complete audio experience as personally verified until I have listened to it in the exported game.**

## Additional known limitations

- The final build's frame rate was measured in the game's window on battery only, not on power and not in the exported app: a 10-minute drive averaged 67.6 FPS, but 24 of its 600 seconds fell below 45 (the lowest 32), so P9 holds nearly, not as worded (PERFORMANCE.md). An earlier drive after the same fix read 39.5 FPS, for reasons not established. The GPU's share alone was not measured.
- The macOS export is ad-hoc signed and not notarized. macOS may show a security warning before opening it, and the build has only been run on the development Mac so far.
- Automated checks and scripted playthroughs do not establish that the game is fun, intuitive, or accessible. No screen-reader testing has been performed, and the scripted playthrough bot is not a substitute for a human playtest.
- The clean-clone check uses a sparse checkout of `game/`, `scripts/`, `tools/`, and `teach/`. A full checkout of the evidence directories is approximately 15 GB.
- No independent external playtest has been recorded. The final gameplay experience has not yet been independently evaluated by another player.

## Inspect and revise: observations that changed the game

| Observed | Changed | Evidence |
| :-- | :-- | :-- |
| The audit's measurement: patrol guards walking through the warehouse when they search | R8 revised: a guard walks only as far as his body can go | `604f100`, `d522923` |
| The HUD's weapon card drew a pistol while Ethan aims an M16 | The card draws the rifle | `8c31261`, `cb45726` |
| The first ElevenLabs horn was two honks with a gap; the steady loops sagged up to 36 dB where they wrap | The horn asked again; loops cut from each clip's steady middle, joined in step | `56885e7`, `374b3ee` |
| The name check: 1,398 vendor-named files and clips | Every file named for what it holds | `1881794` to `ca84874` |

## Pitch ledger (Assignment 8's "will exist")

| Will exist (the pitch, `a8`) | Status | Evidence or reason |
| :-- | :-- | :-- |
| A current macOS export, measured on power and battery | **Changed** | Exported and run (above); its CPU cost measured headless (PERFORMANCE.md). The game's frame rate measured in its window, not the exported app's: before C89 9.4 FPS on battery and 12.3 on power; on the final build 67.6 on battery (PERFORMANCE.md) |
| The author's own play of Missions 2 and 3, and its fixes; story improvements | **Delivered**, for four missions | The story was reworked into four missions (C71 to C83; GDD.md, "Changes since October 19"); the author played everything, iterated and approved it (2026-12-20, above), and the fixes from that play are C88 to C101 |
| A test report for all three missions that a stranger can rerun | **Delivered**, for four missions | This section, `scripts/run-all-tests.sh` (one command), the clean-clone check |
| Voices for the story scenes | **Delivered** | Every spoken line voiced with ElevenLabs text to speech, a voice for each speaker, the subtitles kept (C94; `test_voices`, above) |

# Assignment 9 — Teach one game-AI technique: a guard's behaviour tree (2026-12-12)

**Source revision:** the build and its runs: `40c1af1` (game) and `f418b26` (teach/); the final
runs after the film's three debug-view fixes: `849bcea` (game and teach/, the revision the film
shows). The tag `a9` will name the final commit. **Godot:** 4.7.2.stable.official.ed1daf0bf. **Renderer:** the
game, Forward+ (desktop default; `game/project.godot`); `teach/`, GL Compatibility. **Machine:**
MacBook Air M4, macOS 27.2.1. **All machine runs:** headless, through `scripts/run-test.sh`,
which fails on a SCRIPT ERROR, a SHADER ERROR, a failed resource load, or a change to the real
save folder. No test calls a guard's tree or decision function directly; Ethan acts by key
presses (`Input.parse_input_event`, `Input.action_press`) and is placed only where a rule is
about what a guard perceives, labelled so in each test.

## Baseline: every earlier test, before and after

| | Revision | Runs | Checks | Exit | Log |
| :-- | :-- | :-- | :-- | :-- | :-- |
| Before | `f7565f2` (before any Assignment 9 change) | 100 (all `game/tests/test_*.gd` and the 2 `tools/tests` suites at 60 fps; night dimming also at 30 and 144) + the art check | 2800/2800 in 99 counted suites; behaviour 0 failures; art 0 failures | all 0 | `logs/ai/baseline/SUMMARY.txt` |
| After | `40c1af1` | the same 100 + the 8 `test_ai_*.gd` | 2844/2844 in 107 counted suites; every earlier suite's count identical to the baseline's | all 0 | `logs/ai/after/SUMMARY.txt` |
| Final (after the film's three debug-view fixes) | `849bcea` | the same | 2847/2847; the only changes from After are the three new checks (stealth 9, debug 4, combat 5); art check 0 failures | all 0 | `logs/ai/final/SUMMARY.txt` |

Two earlier logs carry an `ERROR:` line that is not the engine's leak report: `test_compound`
(a string formatting error) and `test_save_rules` (a config parse error on a damaged file). Both
were in Assignment 7's baseline too, so they are not new.

## Technique behaviour (the rules of `git show a9:CHANGE-BRIEF.md` §4.1), at `--fixed-fps 60`

| Rule(s) | Test | Result | What it showed |
| :-- | :-- | :-- | :-- |
| R1 (and the stand-ins' behaviour kept) | `test_ai_pins.gd`, recorded before the change (`87bbd6f`) | 7/7 | Mission 2's rounds (60 s) and the gate guard's scan; Mission 3's rounds (30 s); seen at 9 m: alert tick 1, attack tick 31 (32 before), first shot 73 (74), 4 shots in 5 s; a heard shot: chase, then attack |
| R2, R3 | `test_ai_meter.gd` | 8/8 | full after 1.000 s at 10 m and 0.717 s at 3 m (rule 0.714), at 60 and at 30 physics ticks a second; running ×1.5 (0.300 in 0.2 s); drains in 2.0 s |
| R4 | `test_ai_priority.gd` | 2/2 | Alert on the tick Ethan, walking in by keys, is first seen; Attack on the tick the meter reaches 0.5 |
| R5, R17 | `test_ai_determinism.gd` | 6/6 | 480 (Mission 2) and 300 (Mission 3) ticks identical across two runs and a third with the debug view on |
| R6-R10, R7, R16 | `test_ai_stealth.gd` | 9/9 (`8fdba0a`) | Notice on the first tick, standing, turning; while he notices, every finished Sequence shows each step it ticked as SUCCESS (added after the film's frames showed otherwise; failed on the old `reset()`, `logs/ai/step_reset_fix/before/`); Investigate within one tick, to the last-seen point; a look from -62° to 58° for 4.02 s; back at his post; walking behind him: nothing; running: heard on the tick; no catch |
| R7 (the catch, unchanged) | `test_escape.gd` | 13/13 | E4, E5, E6, E14 as before |
| R11-R15, R16 | `test_hangar.gd` 9/9, `test_ai_combat.gd` 5/5 | 14/14 | a heard shot: run to the muzzle, search 5.03 s turning 230°, back on the round; down stays down; every state word one of five; with F3 shown, the down man's panel shows no answers (added after the film's frames; failed on the old view, `logs/ai/step_down_rows/before/`) |
| R16 | `test_ai_debug.gd` | 4/4 | F3 bound; hidden at start; a real F3 key event shows it, another hides it; each guard's header, branch rows and cone; no panel covers another (added after the film's frames showed two in one place; failed on the old view, `logs/ai/step_panel_overlap/before/`) |
| F4-F6 (structure) | `test_ai_structure.gd` | 6/6 | the AI's scripts emit only `fired_at`, never drive Ethan; the view writes nothing; no Godot 3 names; no global random calls |

Red first: the new tests failed on the stand-in guards on an assertion ("no meter", "no
board", "no tree"; `logs/ai/step6a_red/`, `logs/ai/step6b_red/`).

**The predicted re-pin, `test_escape_route.gd` (§4.5), was not needed:** it passed 1/1 as
before.

## Mutations (made on purpose, then put back)

| Mutation | Fails | Log |
| :-- | :-- | :-- |
| A pin's value changed (P3 attack tick 32 → 40) | `test_ai_pins` 6/7 | `logs/ai/pins/mutation/` |
| The meter counting 1/60 a tick, not `delta` (F2) | `test_ai_meter` 4/8: passes at 60, fails at 30 ticks a second | `logs/ai/step6a_mutation/` |
| A man's hits from the global `randf()` (F6) | `test_ai_determinism` R5 and R17, at tick 72 | `logs/ai/step6c_mutation_f6/` |
| The debug view drawing from a guard's generator (F3) | `test_ai_determinism` R17 only, at tick 138 | `logs/ai/step6c_mutation_f3/` |
| A guard setting the player's velocity (F4) | `test_ai_structure` T2 | `logs/ai/step6d_mutation/` |

## Price (`git show a9:CHANGE-BRIEF.md` §4.4)

`bash logs/ai/cost/run_cost.sh`: `cost_ai.gd` in three fresh processes, an empty-scene baseline,
60 warm-up and 300 timed frames per case at `--fixed-fps 60`, the debug view off.

| | Run 1 | Run 2 | Run 3 |
| :-- | --: | --: | --: |
| Empty scene (baseline) | 0.0023 ms | 0.0024 ms | 0.0027 ms |
| Per man per frame, 3 men | 0.0300 ms | 0.0247 ms | 0.0132 ms |
| Per man per frame, 24 men (11 attacking) | 0.0275 ms | 0.0291 ms | 0.0258 ms |
| One man's own step, timed directly | 0.0076/0.0073/0.0072 ms | 0.0076/0.0073/0.0072 ms | 0.0075/0.0071/0.0071 ms |

Budget: 0.1 ms per man per frame. Within it in every run. The per-man figure includes his
animation; the direct step does not. With 3 men the difference is near the frame's own spread.

## Exercise checks (`git show a9:CHANGE-BRIEF.md` §6)

| Check | Solution | Starter (untouched) | Starter, earlier exercises solved (own assertion) |
| :-- | :-- | :-- | :-- |
| `check_tree.gd` (E1) | PASS 3/3, exit 0 | FAIL 0/3, exit 1: "He walked 0.00 m in 20 s" | (first exercise) |
| `check_meter.gd` (E2) | PASS 4/4, exit 0 | FAIL 0/4, exit 1: "It read 0.00 after 3.00 s" | FAIL: "It read 0.00 after 3.00 s" |
| `check_walk.gd` (E3) | PASS 2/2, exit 0 | FAIL 0/1, exit 1: "Finish Exercise 1 first" | FAIL: "He stopped 9.98 m short of it" |
| `check_priority.gd` (E4) | PASS 1/1, exit 0 | FAIL 0/1, exit 1: "Finish Exercise 1 first" | FAIL: "He was in 'patrol'" |

Every starter failure is on an assertion: there are 0 SCRIPT ERROR lines in the starter logs.
Logs are in `logs/ai/exercises/solution/`, `starter/`, `starter_with_earlier_solved/`, and in
`typical_wrong/` for the three wrong answers in DEBUGGING.md entries 2, 3 and 5. A fresh clone
of `f418b26` gave the same eight results.

## HUMAN CHECKS — Assignment 9

| Check | Status and observations |
| :-- | :-- |
| Debug visualization | The F3 debug view was verified through automated tests and film captures. The suspicion meter, behaviour tree, sight cone and guard states are displayed. Three visual issues were found and fixed. Personal gameplay verification is not recorded. |
| Gameplay in both missions | The automated tests confirm that the guards patrol, notice, investigate, search and return to their routes as expected. All 2847 checks passed, including the existing game tests. Separate manual gameplay verification is not recorded. |
| Fresh-clone walkthrough | Claude Code tested the project from a fresh clone. There was an issue with the Godot executable path, which was fixed by updating the commands. The updated commands were tested again successfully. An independent author walkthrough is not recorded. |
| Tryout | No external participant feedback was collected. The starter and solution were verified through automated checks, including common wrong answers and their error messages. |
| Inspect-and-revise cycle | Three issues were found while reviewing the film captures: incorrect behaviour tree statuses, overlapping debug panels and incorrect statuses for a downed guard. All three issues were fixed and additional tests were added to prevent them from happening again. |
| Final film | Completed on 2026-12-12. I watched the final export and was happy with how everything looked. |

### Final results

The final version passed all 2847 automated checks without breaking the existing test expectations. The guard AI also stayed within the performance budget, even when tested with 24 guards.

All four exercise checks pass on the solution and fail on the starter as expected. The failures produce assertion messages instead of script errors.

The technical results are verified through automated testing and film captures. The independent human walkthrough, manual gameplay checks and external learner tryout remain unverified.

**AI disclosure:** Claude Code assisted with implementation, testing and technical verification. AI also assisted with organising and wording this report.

# Assignment 7 — Animation (2026-11-22)

Four clips are submitted (#405):
- **Ring:** the dash sprite cycle (graded pair).
- **EnterVan:** the rig committing action (graded pair).
- **Rifle reload:** motion capture, Mission 3 (C68).
- **Shock:** Ethan's shock after the hit, Mission 1 (C67).

**Source revision, engine and renderer:**
- **Revisions:** `game/` at `1e7765e`, the revision the film shows. The EnterVan preview scene was
  added after it (`ee9ddf9`, `game/previews/`, excluded from the export).
- **Engine:** Godot 4.7.2 stable (4.7.2.stable.official.ed1daf0bf), on macOS (Apple M4).
- **Rendering:** the tests run headless with Godot's dummy renderer; the strips and the film's
  takes were rendered with Forward+ by Movie Maker.

The tables below start with the pair's tests, then the two later clips'
("The rifle reload and the shock"), then Step 7's revision ("Step 7 r1").

Every run below went through `scripts/run-test.sh` at a fixed 60 fps (Godot 4.7.2, headless) from
the repository root; logs under `logs/animation/`. Exit codes are the wrapper's. Every log still
ends with the engine's "resources still in use at exit" lines, which the wrapper does not fail on.
A headless run draws nothing: none of this shows that the motion reads or that the cycle wraps
without a visible seam. Those are the author's checks in play.

## The tests

| Test | What it asserts | Result |
| :-- | :-- | :-- |
| `test_animation_pins.gd` (Step 2, before any clip) | PIN1 the call's states and timing; PIN2 boarding on foot → boarding (EnterVan) → seated, the door's clip times; PIN3 R in the active phase recovers | 3/3 before the change (`logs/animation/pins`), 3/3 after wiring (`wiring/green`) and after the fade fix (`repin`) |
| `test_ring_readback.gd` | the ring's tracks resolve; 6 keys at k × 0.1 s within half a frame period; step 0.1; length 0.6; `LOOP_LINEAR`; `UPDATE_DISCRETE`; frames 0-5 in order, each a cell of the 6 × 1 sheet; the seam rule (last key + 0.1 = length, frame 5 ≠ frame 0); the slicing; process-idle clock, no autoplay | 15/15 (`ring`, `rig/fresh_cache`, `wiring/green`, `repin`) |
| `test_rig_readback.gd` | one AnimationPlayer; every track of every clip in `ethan.glb` resolves to a real bone; EnterVan's 114 tracks all bone tracks; 164 frames at 30 fps; step 1/30; `LOOP_NONE`, set in `ethan.glb.import`; importer 30 fps; the app's boarding moments on frames 22, 32, 48, 53, in order | 8/9 red before the import setting (`rig/red`), 9/9 from an empty cache (`rig/fresh_cache`); 11/14 red before the moments were frames (`wiring/red`), 14/14 after (`wiring/green`, `repin`) |
| `test_animation_structure.gd` | the brief's state table (§5) against `phone_ring.tres` and `ethan.glb`, with loop modes; every clip the code asks for exists; the drawn pulse gone; only `navigation_display.gd` names the ring's nodes; nothing outside the driver reaches Ethan's player; the app asks `driver.gd` | 11/13 red before wiring, 13/13 after |
| `test_animation_states.gd` (real input) | the ring shows and plays `ring` exactly while the call rings or answers itself, every cell seen, wraps 5 → 0, hidden and stopped when talking; Idle, Walk, Run on foot; E boards with EnterVan; seated, Ethan hidden | 6/8 red before wiring, 8/8 after |
| `test_animation_edges.gd` (real input) | W, E, R, Esc one clip frame before, on and after frames 0, 32, 48 and 60 (48 boardings); 69 after Step 7 r1 | see below; 48/48 at the end (`edges`); 48/48 after r1 (`step7_r1`) |

## The edges (Step 6)

The rule asserted for each interrupt is the brief's (§4): W and E ignored (he does not move, the
clip runs on, he ends seated); R recovers (seated, boarding cancelled, the door shut); Esc pauses
(the clip and the door hold their frame for 30 ticks, then resume from it). Before frame 0 there is
no clip frame: the input arrives while he steps to the door. After frame 60 he is seated and the
van's rules apply (W drives, E gets him out). The full table is in the log (`TABLE:` lines).

| Run | Result | What failed, and why |
| :-- | :-- | :-- |
| r1 (`edges_r1_first_run`) | 39/48 | the test, eight times: before frame 0 he moves 0.37 m because his scripted walk to the door carries him, not the key; at frame 59-60 the boarding ended inside the 18-tick window, which the test did not allow; one input landed just after he sat. The game, once: **Esc at frame 59** |
| r2 (`edges_r2_test_fixed`) | 46/48 | the test once more (frame 61, E: the game handled it seated and he got out, the van's rule; the test chose the rule from a state read a tick early), and **Esc at frame 59** |
| r3 (`edges_r3_code_fixed`) | 47/48 | Esc at frame 59 now passes after the fix below; frame 61, E: the test checked "boarding over", but getting out holds `_boarding` as its own lock (`first_drive.gd:785`) |
| r4 (`edges`) | **48/48**, exit 0 | — |

**The finding.** Esc during the fade to black (frames 53-60) did not freeze boarding: the HUD runs
while the tree is paused (`driving_hud.gd:88`, `PROCESS_MODE_ALWAYS`), so its fade tween finished
and seated Ethan behind the pause menu, against the brief's rule. The author decided the code was
wrong (#374): that one fade in `_board_van` now stops while paused
(`set_pause_mode(Tween.TWEEN_PAUSE_STOP)`); the HUD's other fades are unchanged.

## The re-pins

The pins pass unchanged after wiring and after the fade fix. PIN2's sampled door start moved one
physics sample (1.083 → 1.100 s) and the seat (2.017 → 2.033 s) when the boarding moments became
frames (`DOOR_GRAB` 1.05 → 32/30 s, `CUT` 1.75 → 53/30 s): the brief predicted a shift of at most
1/60 s, and both stay inside the pin's ±0.02 s. No pin was edited.

## The mutations (Step 6)

Each made in its own git worktree from `590f0a3` (`git worktree add --detach`, in the scratchpad),
never in the working tree; the diffs are in `logs/animation/mutations/`.

| # | Mutation | Test | Exit | What caught it |
| :-- | :-- | :-- | :-- | :-- |
| 1 | the ring's track subname `RingIcon:frame` → `RingIcon:frame_index`, in the clip only | `test_ring_readback.gd` | **1** | `track_problems`: "ring track 0: RingIcon has no property frame_index" (R2), and R7 |
| 2 | the cycle's `loop_mode = 1` → `0` (`LOOP_NONE`) | `test_ring_readback.gd` | **1** | R6 (loop_mode 0, expected LOOP_LINEAR) |
| 3 | one frame key set to 6 (= hframes × vframes) | `test_ring_readback.gd` | **1** | R11 (every key a cell of the sheet), and R10 |
| 4 | the rig imported from an empty cache (a fresh worktree has no `game/.godot`; `--import`, exit 0) | `test_rig_readback.gd` | **0** | nothing to catch: EnterVan's loop mode is in the importer (`ethan.glb.import`), so it survives; 14/14 |

Mutation 4 does not fail, by design: it is the failure an importer setting prevents. That the
setting acts was shown in Step 4: set to 1 in `ethan.glb.import`, the clip imported looping and E7
and E8 failed (7/9, `logs/animation/rig/mutation_loop`); set back to 0, 9/9. Mutation 1 breaks a
property, not a bone: EnterVan's tracks live inside `ethan.glb` and are not edited by hand; the
bone branch of `track_problems` is exercised by every one of the rig's 114 bone tracks resolving.

The empty-cache import also rewrites four Poly Haven texture `.import` files (VRAM compression,
`green_metal_rust` and `leafy_grass`): it did so in the working tree in Step 4 and again in the
fresh worktree, so the committed files are older than their own settings. Left for the author.

## The rifle reload and the shock

| Test | What it asserts | Result |
| :-- | :-- | :-- |
| `test_reload_pins.gd` (before the clip) | PIN5 R reloads for `RELOAD_SECONDS`, the magazine full from the spare, fire and R refused meanwhile; PIN6 armed, his legs Idle standing and a walk moving | 3/3 with the pistol (`pins_two`); re-pinned for the rifle as its revision predicted (2.2 → 3.317 s observed, magazine 15 → 30, the rifle gaits), its own commit (`ea544d5`), 3/3 |
| `test_reload_readback.gd` | RifleReload on `rifle_carry.gd`'s own UpperBody: every track a bone; 100 frames, step 1/30, `LOOP_NONE` as the importer's raw clip; no bone below the waist; `RELOAD_SECONDS` = the clip's length; the magazine out 14-25, in his hand 26-46, seated 47; the charging handle 8 cm back at 64-65; process idle | 12/12 (`reload`). It replaces the read-back of the rejected hand-keyed pistol clip (12/12 at `3b00d46`) |
| `test_reload_edges.gd` (real input, Mission 3) | fire+R and Esc one clip frame before, on and after frames 0, 30, 48 and 99 | 17/22 first (the test: at the end it fired before R, so R then reloaded the round it had fired); 21/21 after R was pressed first there (`reload`) |
| `test_hangar.gd` | Mission 3's fight with the rifle (30 rounds, fire only from the aim) | 9/9 (`rifle_wire`) |
| `test_shock_pins.gd` (before the clip) | PIN4 after the hit the van holds 4.0 s before DRIVE., Ethan stays in it, the checkpoint saved | 3/3 before and after (`shock`) |
| `test_shock_readback.gd` | shock/Shock on Ethan's rig: every track a bone; 105 frames, step 1/30, `LOOP_NONE`; keyed on the phase table's 20 frames; the head up 15° in the startle, down 56° in the drop, level in the stare; turned 44° and −27° at his mirrors | 9/9 (`shock`) |
| `test_shock_state.gd` (real input, Mission 1) | when the van stops the shot plays: Ethan seen seated on shock/Shock, the cutscene camera current; both wrists within 3 cm of their places on the wheel's rim (read in `skeleton_updated`, where the IK's result shows); hidden after, the cab camera back, DRIVE. at 4.00 s | 3/3 (`shock`); with the hold switched off (a mutation, restored) the grip check fails at 0.137 m |

**The reload's two clocks.** The gun counts the reload down in `_process` and starts it on the R
press; the clip starts on the next tick, when `rifle_carry.gd` sees `reloading`. In the edge
test the reload ends at the clip's frame 98.5, one 60 Hz tick before its last frame (99). The
Esc trial at frame 98 therefore lands just after the reload has ended.

## Step 7 r1 (docs/TUNING.md)

Claude Code's decision under the author's delegation (#406), not the author's observation.
EnterVan's cut moved from frame 53 to 62 so the player sees him climb in.
- `test_rig_readback.gd` expects `CUT` 62: 14/14.
- `test_animation_edges.gd`'s seated boundary is 69: 48/48.
- `test_animation_states.gd`: 8/8.
- PIN2 failed as predicted (seated 2.333 s against 2.017) and was re-pinned in its own commit
  (`2f91bc5`): 3/3 (`step7_r1`).

## The two clocks

The tick each clip advances on, the tick gameplay reads it on, and the largest disagreement
measured.

| Clip | Advances on | Gameplay reads it | Largest disagreement, measured |
| :-- | :-- | :-- | :-- |
| Ring | `RingPlayer`, process idle (`test_ring_readback.gd`) | Nothing in gameplay reads the ring. Its one owner, `navigation_display.gd`, starts and stops it in its own `_process` from the call's state | None to measure: nothing reads the cycle's frame |
| EnterVan | Ethan's `AnimationPlayer`, process idle | `_board_van` (`first_drive.gd:914-920`) reads `clip_time()` when `process_frame` resumes it, before the player advances that tick, and sets the door | **One frame, 1/30 s** at the strips' 30 fps. `enter_van_r0.log`, capture 46: clip frame 34, door 0.011, the value for frame 33. The brief (§6) predicted 0 s |
| Rifle reload | `UpperBody`, process idle (`test_reload_readback.gd` R12) | `handgun.gd` counts `RELOAD_SECONDS` down in `_process` from the R press; `rifle_carry.gd` starts the clip on the next tick | **One 60 Hz tick, 1/60 s.** The reload ends at the clip's frame 98.5 of 99 (`test_reload_edges.gd`) |
| Shock | Ethan's `AnimationPlayer`, process idle | Nothing reads its frames. The cutscene's 3.5 s shot runs on its own timer | The clip (104/30 = 3.467 s) ends 0.033 s before the shot does and holds its last frame |

Both measured gaps are a single tick, below what the eye separates at these frame rates, and are
kept as they are.

## Every earlier suite

81 runs (every earlier test, `test_night_dimming.gd` at 30, 60 and 144 fps) and the art check, in
three workers through the wrapper (the earlier text here said "82": that counted the art check's
line). Results:
- before any change: 81/81 exit 0 (`logs/animation/baseline`);
- after wiring: 81/81 (`logs/animation/wiring/suites`);
- after the fade fix: 81/81 exit 0, art check 0 failures (`logs/animation/repin/suites`);
- with the rifle wired in: 81/81 exit 0, the art check 1 failure (`ethan.glb`'s clip list, which it
  pinned at ten clips), fixed in its own commit (`ff6c3bc`, `logs/animation/rifle_wire/suites`);
- after Step 7 r1: 81/81 exit 0, 0 failures, no SCRIPT or SHADER ERROR lines, art check
  0 failures (`logs/animation/final_suites`).

## HUMAN CHECKS (the author)

**The author's look (2026-11-22, #417, verbatim):** "i checked the video and game, all animations looks goood. i saw when maya is calling the call icon strip animation we did, looks good. the rig ethan entering animation was good as well, can be improved will work on it next. the gun reloading animations looks good after lot of iterations, the placement of hands on gun are better now. the shocked animation is real what i wanted it to be"

What those words cover, and what they do not yet say:
- **The ring:** seen in play while Maya calls, "looks good". Not said in so many words: five wraps
  watched for a stutter or jump, the handset not drifting in its cells, the darkest and lightest
  backgrounds.
- **EnterVan:** "good as well, can be improved"; the author will work on it next. Not said: that
  startup, active and recovery read as distinct, or an interrupt tried in each phase in play.
- **The reload:** "looks good after lot of iterations, the placement of hands on gun are better
  now."
- **The shock:** "real what i wanted it to be."

## HUMAN CHECKS (the author) — still to confirm

No headless run can show these, and Claude Code's readings of the strips are claims, not checks.
They wait for the author:
- **The ring:** it wraps without a visible seam, over five wraps at normal speed; the handset does
  not drift in its cells; it reads on the dash at night, on the valley road and under the depot's
  lights.
- **EnterVan in play:** startup, active and recovery read as distinct, at normal speed and at
  `--time-scale 0.25`. The verdict on Step 7 r1 (keep, revert or revise), and the observation-driven
  revision the handout asks for (docs/TUNING.md).
- **The rifle reload and the shock in play:** the hands on the rifle's parts, and the fear reading
  through the windshield.


# Assignment 6 — particle effects (2026-11-07)

| Field | Value |
| --- | --- |
| Source revision | `42772e1`, the build before tuning, for the sections from "Baseline" on; r1 (`1c8447b`) and the world changes committed after it, for "Since tuning"; the final SHA is recorded at submission |
| Godot | 4.7.2.stable.official.ed1daf0bf |
| Renderer | Forward+, Godot's desktop default (`game/project.godot` sets only the mobile method, `:135`); MetalFX upscaling at 75% on macOS |
| Machine and GPU | MacBook Air, Apple M4 and its GPU, macOS 27.2 |

Machine results come from `scripts/run-test.sh` logs in `logs/particles/`. A HUMAN CHECK row
needs the author's own observation in the running game. A headless run draws nothing and runs
no GPU particle process.

## Since tuning: r1 and the world changes, kept (2026-11-08)

The sections from "Baseline" on are for `42772e1`, the committed build before tuning. The author
kept revision r1 (`docs/TUNING.md`) and the changes to the world (prompt log #150–#158) after playing
(#164). r1 is committed with its strips and the verdicts in `1c8447b`, and the world changes in
the commit after it; their patches are `tools/tuning/r1/r1.patch` and
`tools/tuning/world/lamps_and_rings.patch`. The F9 debug key is committed (`c5e307d`). The final
results are recorded again at the submitted commit.

| Check | Result | Logs |
| --- | --- | --- |
| Fresh clone of the submission | The handout's check, at the author's word (#179): `git clone --branch a6` of `1237471` into an empty folder; `--import` once, exit 0, no SCRIPT or SHADER ERROR; then every suite through `scripts/run-test.sh` in its stated mode: every count identical to the rows above and the baseline's, all exit 0, no SCRIPT or SHADER ERROR in any log; `cost_effects.gd` exit 0, its 7 cases measured; art 0 failures. `a6` is the commit after `1237471`, which adds only this record (`TEST-REPORT.md`, these logs, `HANDOFF.md`) | `logs/particles/fresh_clone_a6/SUMMARY.txt` |
| Every earlier suite | The baseline's counts, exit 0; art 0 failures; the same with r1 alone, in a temporary worktree | `logs/particles/strips_163/SUMMARY.txt`; r1 alone: `logs/particles/r1_only_164/SUMMARY.txt` |
| Configuration | A1 451/451, A2 221/221, B1 364/364 (four scenes, the street lamps' own added), B2 44/44, exit 0 | the same |
| State | A1 27/27, A2 13/13, B1 13/13 (13 volumes; 12/12 with r1 alone, since the title check comes with the world changes), B2 10/10 (`amount` stays 300), exit 0 | the same |
| Effect A mutations, on the kept state | A1 Godot 3 rename on `BigDrops` (`initial_velocity_min` → `initial_velocity`): 450/451, exit 1, the minimum reading 0.0, while the state test passes 27/27. A1 `spread` 30 → 37: 450/451, exit 1. A2 Godot 3 rename on `RoofStreams`: 220/221, exit 1, state 13/13. A2 `RoofBeads` `spread` 24 → 30: 220/221, exit 1. Each scene was restored from git and checked clean | `logs/particles/mutations_final/` |
| Previews, headless at 30 fps | Every event on the same frame as before r1, except B1's hide: frame 109, 1.30 s after the stop, for 111 and 1.35 s, from r1's shorter lives. The brief's frame 110 is empty either way | `logs/particles/previews_headless_r1/` |
| Headless CPU price | The game with every effect off 0.459 ms; A1 −0.001, A2 −0.002, B1 −0.005, B2 +0.013 ms against it, while the rounds vary by up to 0.039 ms; the controls 0.002 and 0.003 ms. A1's case leaves out its passenger water, added later (#160); headless runs no GPU particles either way | `logs/particles/mutations_final/cost/cost_effects_60fps.log` |
| F9, the vsync debug key | In a window, vsync read on, then off after one F9, then on after two | Claude Code's scratch run |

## GPU price (windowed, measured by Claude Code at the author's request, #165)

The assignment's method is the Visual Profiler's GPU time, but Godot's GPU timer reads 0 on
Metal: the measuring script read `viewport_get_measured_render_time_gpu` too, and it was 0.000 in
every case. So each frame's GPU time came from Apple's Metal Performance HUD, which logs it
(`MTL_HUD_ENABLED=1 MTL_HUD_LOG_ENABLED=1`; Apple defines it from the GPU start and end times of
the frame's command buffers).

- **Conditions:** MacBook Air, Apple M4, macOS 27.2, on battery (100%), Low Power Mode off; the
  built-in Retina display at 60 Hz; the game's 1280×800 window, which is 2560×1600 pixels at
  2×, with MetalFX at 75%; vsync on.
- **Method** (`game/tests/gpu_price.gd`, `tools/tests/gpu_price.py`): each effect at its
  heaviest, in a view where it is on screen, since Godot runs no particles whose visibility box
  is off screen. Each effect keeps running while it is shown and hidden in alternating blocks of
  1 s (B2 2 s, since showing it restarts its 0.6 s ramp), the first 0.3 s (B2 0.8 s) of each left
  out. Its price is the mean, over the cycles, of a shown block's GPU time minus the next hidden
  block's, so a drift in the GPU's time over a minute cancels. The 95% interval comes from the
  cycles' spread.
- **A first design failed:** each case held 10 s in three rounds. With every effect off, the
  GPU's time drifted between rounds by more than every budget (20.5 to 25.8 ms a frame), and the
  HUD logs only while the game's window is in front, so some cases got no frames
  (`logs/particles/gpu_price/v1_rounds/NOTE.txt`).

| Effect | Heaviest state, view | Cycles | GPU price (ms) | 95% interval | Budget | Against it | Frames/s shown, hidden |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A1 | two bursts with their passenger water and one spill's water, 1,052 particles; the driver's seat | 40 | −0.39 | −0.46 to −0.32 | 0.25 | within | 39.1, 39.4 |
| A2 | one burst, 264 particles; the driver's seat | 49 | 0.08 | −0.03 to 0.20 | 0.20 | within | 38.8, 39.6 |
| B1 | the 8 volumes nearest the B1 strip's view of the valley lamp, 48,050 particles, 3 of them in view | 24 | 0.67 | 0.61 to 0.72 | 0.70 | at its budget | 50.1, 50.0 |
| B2 | full throttle, 300 particles; behind the van | 24 | 1.11 | 1.02 to 1.20 | 0.30 | over, 3.7 times | 44.0, 45.3 |
| All four | | | 1.47 | 1.30 to 1.64 | 1.45 | at the combined budget | |

- **A1 reads below zero.** Its cost is under what this method resolves. A GPU's time for the same
  work also falls when its clock rises with load; that is Claude Code's explanation, not
  measured.
- **A2** pools two runs. The run with 40 cycles alone gives 0.19 (0.12 to 0.25), at its budget
  (`RESULT_a.txt`).
- **B1** is priced with 3 of its 8 volumes on screen; the five off screen cost nothing, so a view
  with more lamps in it would cost more.
- **B2 is over its budget:** its 300 puffs, up to 60 cm across, are drawn with the scatter
  shader close behind the van. The author keeps it as tuned and reports it (#167).
- **The frame itself** takes about 26 ms of GPU time from the driver's seat, and 20–23 ms at the
  lamp and behind the van, before any effect: above the 16.7 ms of a 60 FPS frame. The brief's
  13.25 ms baseline was measured before the world changes (#150–#158). How much of the difference
  they cause, and how much the Retina display's pixels, is unmeasured.
- **Frames a second,** from the HUD's present intervals with vsync on: the game runs below the
  display's 60 Hz, so vsync does not cap it. No vsync-off comparison was made; GPU time is the
  primary number.
- **Logs:** `logs/particles/gpu_price/` (`RESULT.txt` pools `run_all.log` and `run_a.log`).

## Baseline (earlier suites, pinned frame rate)

Every earlier suite gives the same counts at three points:
- before any Assignment 6 code: `logs/particles/baseline/SUMMARY.txt`;
- with the effects wired in (`0a76154`): `logs/particles/wired/SUMMARY.txt`;
- before tuning (`42772e1`): `logs/particles/suites_before_tuning/SUMMARY.txt`.

| Suite | FPS | Result, all three times |
| --- | --- | --- |
| `first_drive_regression.gd` | 60 | 64/64, exit 0 |
| `first_drive_integration.gd` | 60 | 0 failures, exit 0 |
| `test_materials.gd` | 60 | 92/92, exit 0 |
| `test_headlights.gd` | 60 | 21/21, exit 0 |
| `test_rain_physics.gd` | 60 | 12/12, exit 0 |
| `test_cockpit.gd` | 60 | 25/25, exit 0 |
| `test_ghat_road.gd` | 60 | 33/33, exit 0 |
| `test_wipers.gd` | 60 | 12/12, exit 0 |
| `test_on_foot.gd` | 60 | 49/49, exit 0 |
| `test_oncoming_van.gd` | 60 | 21/21, exit 0 |
| `test_collision.gd` | 60 | 44/44, exit 0 |
| `test_crossing.gd` | 60 | 12/12, exit 0 |
| `test_maya_call.gd` | 60 | 13/13, exit 0 |
| `test_hit_speeds.gd` | 60 | 12/12, exit 0 |
| `test_dash_screen.gd` | 60 | 15/15, exit 0 |
| `test_save_rules.gd` | 60 | 29/29, exit 0 |
| `test_mirrors.gd` | 60 | 13/13, exit 0 |
| `test_menus.gd` | 60 | 20/20, exit 0 |
| `test_mission_two.gd` | 60 | 7/7, exit 0 |
| `test_night_dimming.gd` | 30, 60, 144 | 30/30 at each, exit 0 |
| `tools/tests/check_first_drive_art.py` | — | 0 failures, exit 0 |

## Configuration (headless, `--fixed-fps 60`)

Each test reads back every setting the brief names, from the effect's scene, through
`game/tests/particle_readback.gd`: node, process material, draw material, quad, texture, and the
alpha and scale curves' points. Since revision 4 each also reads `billboard_keep_scale` on every
camera-facing material.

| Test | Effect | Result | Notes |
| --- | --- | --- | --- |
| `test_wiper_flick_config.gd` | A1 | 70/70, exit 0 | `BigDrops` and `FineSpray` |
| `test_roof_spill_config.gd` | A2 | 68/68, exit 0 | `RoofStreams` (with `transform_align`) and `RoofBeads` |
| `test_lamp_rain_config.gd` | B1 | 234/234, exit 0 | All three scenes. B1's feature, collision with splashes, is read: `collision_mode`, `collision_base_size`, the sub-emitter mode, amount and path, and each heightfield collider |
| `test_exhaust_vapour_config.gd` | B2 | 42/42, exit 0 | Turbulence and the render layer. B2's feature, `amount_ratio` driven by the throttle, is runtime: see State |

## Mutations

Each mutation was undone from Git or from a copy taken before it; each folder's `MUTATION.md`
has the edit.

| Mutation | Test | Result | Folder |
| --- | --- | --- | --- |
| A1: `initial_velocity_min` renamed to the Godot 3 `initial_velocity` | A1 config | 67/68, exit 1: the minimum reads 0.0, because 4.7.2 drops the float silently | `logs/particles/mutation_a1_godot3_name/` |
| A1: `spread` 28 → 35, brief unchanged | A1 config | 67/68, exit 1 | `logs/particles/mutation_a1_value_drift/` |
| A2: the same Godot 3 rename on `RoofStreams` | A2 config | 66/67, exit 1 | `logs/particles/mutation_a2_godot3_name/` |
| A2: `RoofBeads` `spread` 24 → 30 | A2 config | 66/67, exit 1 | `logs/particles/mutation_a2_value_drift/` |
| B2: `billboard_keep_scale` removed | B2 config | 41/42, exit 1 | `logs/particles/keep_scale/mutation_keep_scale_off/` |
| B1: hidden after the rain's life only, not its splashes' | B1 state | 11/12, exit 1 | `logs/particles/b1_settle/mutation_rain_life_only/` |

Under the two renames the state tests still pass (9/9, 11/11): only a configuration test catches
a value Godot 4 drops without an error.

## State (headless, `--fixed-fps 60`)

Each test drives the condition through the real game loop and real input (actions, real Esc
presses, real E presses, the van's own wipers, throttle and brake). None calls an effect's start
or stop.

| Test | Result | What it asserts |
| --- | --- | --- |
| `test_wiper_flick_state.gd` | 9/9, exit 0 | Nothing at load or with the wipers off. One flick per top turn and none at park, on slow and fast. Each starts at the blade tip, worst 0.0 mm off. The next top turn, 0.91 s later, starts a second burst while the first is alive: two events inside one lifetime. At most two alive and none missed. Freeing the van leaves live bursts to finish, then frees them |
| `test_roof_spill_state.gd` | 11/11, exit 0 | Real throttle and brake. Nothing below 8 m/s, on gentle braking, or from a held brake. One spill on a hard brake. None during the 20 s refill; one again after it. Ethan's hard brake at the hit counts. Freeing the van takes the spill with it (revision 3) |
| `test_lamp_rain_state.gd` | 12/12, exit 0 | A volume at every lamp (9). Only those within 65 m rain, already falling. Each stops within a tick of the camera passing 65 m, and hides once its drops and splashes are gone (1.35 s). Esc freezes and resumes without a restart. Hidden stops it; shown restarts it full. None on the hill road |
| `test_exhaust_vapour_state.gd` | 10/10, exit 0 | The on-foot start, the run sheet and boarding by real E presses start the engine. The plume waits 0.4 s, then ramps over 0.6 s to `amount_ratio` 0.15 at idle and 0.80 at full throttle with the real accelerate action; `amount` stays 96. Esc freezes it. Hidden stops it; shown ramps it back. New drive stops it |

## Previews and frame strips (fixture)

- **The previews:** `game/previews/`, one per effect on the shared `preview_fixture.gd`.
  - Each runs the real game at the brief's place, with fixed seeds on its own instances, and
    ignores real keys and clicks.
  - Headless at 30 fps, every variant puts its events on the brief's frames
    (`logs/particles/previews_headless/`):
    - A1: flicks on frames 10 and 37;
    - A2: a spill on 10 and an ignored second hard brake on 25;
    - B1: on at 10, off at 70, hidden at 111;
    - B2: ignition at 10, throttle from 40 to 80, engine off at 100.
- **The strips:** captured with `scripts/capture-strips.sh` by Claude Code at the author's
  request (#163; the handout has the student run them): 22 fixture strips, r0 in `2b9e327` and
  r1 in `1c8447b`, each round with the brief's variants. The readings, the comparisons and the
  verdicts are in `docs/TUNING.md`.
- **Claude Code's own windowed checks** (renders in its scratch folder, not strips):
  - **Every effect draws where it should.** Drawn solid red for one run, each appears at the
    blade tip, the roof lip, the lamp and the tailpipe.
  - **With their real materials the effects could hardly be seen at night.** This became the
    tuning in `docs/TUNING.md`.
  - **Two build faults, fixed before r0:** brief revisions 4 (`billboard_keep_scale`) and 5
    (the streak's width).
  - **`restart()` re-runs `preprocess`,** a question in `CLAUDE.md`. B1's volume appears full,
    top to ground, on frame 13 when restarted on frame 10. A few drops show on frame 10, none on
    11 and 12. It is the same whether the volume was hidden or shown before, so Godot 4.7.2
    applies the restart about three frames late. In play this happens 65 m from the lamp.
  - **A window takes the keyboard when it opens.** Typing meant for another window reached
    the game during one capture: an E and four Backspaces were logged. So the previews now
    ignore real input and keep only the actions they hold.

## Headless CPU price

`scripts/run-test.sh cost_effects.gd 60 300`, exit 0 (`logs/particles/cost/`). The chapter's
Example 09 script is not in this repository, so `game/tests/cost_effects.gd` was written from the
assignment's description. Each case is the wall time between frames over 240 frames after 60 to
warm up; the game's cases ran in three alternating rounds.

| Case | Mean ms | Rounds' means | State at the end |
| --- | --- | --- | --- |
| Empty scene, first (control) | 0.002 | 0.002 | — |
| Game, every effect off | 0.484 | 0.429–0.593 | no GPU emitter emitting |
| A1, two bursts alive | 0.469 | 0.425–0.551 | two bursts alive |
| A2, one burst alive | 0.454 | 0.433–0.474 | one burst alive |
| B1, eight lamp volumes | 0.466 | 0.428–0.542 | eight volumes raining |
| B2, full throttle | 0.509 | 0.426–0.559 | `amount_ratio` 0.80, `amount` 96 |
| Empty scene, last (control) | 0.003 | 0.003 | — |

- **The script measures the game, not itself:** the controls read 0.002 and 0.003 ms against
  the game's 0.484 ms.
- **Every effect reads the same as every effect off:** −0.031 to +0.024 ms, while the rounds vary
  by up to 0.165 ms. These cases should differ and do not, because headless runs no GPU particle
  process, so a GPU effect's CPU share is below the noise. The brief's headless predictions,
  0.02–0.06 ms, are below it too.
- **Godot's process and physics monitors are not used:** under a script main loop they read
  1028 ms and 0.350 ms in every case.
- **The GPU price is under "GPU price", measured windowed with Apple's Metal HUD.**

## Exit messages explained

| Line | Where | Explanation |
| --- | --- | --- |
| `ERROR: N RID allocations of type '...DummyShader' were leaked at exit.` | Every suite that loads an effect scene | An engine exit message from the headless (dummy) renderer. A probe reproduces it with two default `GPUParticles3D`, each with a default process material and a default draw pass, loaded from one scene file. The same pair built in code, or either one alone, does not print it (`logs/particles/leak_probe/RESULTS.txt`). It is printed after each test's result, at exit. |
| `ERROR: N resources still in use at exit` | Most suites | Before Assignment 6 too (`logs/particles/baseline/`). |
| `ERROR: ConfigFile parse error ... Expected value` | `test_save_rules.gd` | Its deliberately damaged save file. |
| `WARNING: N ObjectDB instances were leaked at exit` | Several suites | Before Assignment 6 too, from the audio streams. |

## Export

`game/export_presets.cfg` leaves out `previews/*` beside `tests/*`, `experiments/*` and the visual
benchmark. An `--export-pack` listing has 715 entries and none from `previews/`, `tests/` or
`experiments/`; the effects and their scripts are in it (`logs/particles/export_previews/`).

## HUMAN CHECKS (the author)

| Check | Evidence to collect | Status |
| --- | --- | --- |
| In play | A1 triggered by normal play many times, with rapid repeats on fast wipers. A2 on hard brakes and at the hit. B1 starting and stopping at lamps, paused and hidden. B2 at ignition, on the throttle and at switch-off. The size verdict at 1280×800, and the boundaries holding | The author's play, 2026-11-08 (#164): "i played and all look good proceed". The author's answer to Claude Code's checklist of these cases, 2026-11-08 (#168): "everything i asked for is delivered as it is." It answers the list as a whole, not each case |
| Against the background | Each effect on its darkest and brightest real stretch: A1 on the valley road and at the depot; A2 on the valley road and under the office floodlight; B1 between lamps and under the depot posts and floodlight; B2 on the valley road and in the floodlight and reversing lamps | The author's answer to Claude Code's checklist of these cases, 2026-11-08 (#168): "everything i asked for is delivered as it is." It answers the list as a whole, not each case |
| Edge of screen | A large GPU effect near the screen's edge does not pop out: B2's 60 m visibility box, B1's volumes | The author's answer to Claude Code's checklist of these cases, 2026-11-08 (#168): "everything i asked for is delivered as it is." It answers the list as a whole, not each case |
| Scene load | B1 on the first frames after load, already falling; B2 not before its ignition | The author's answer to Claude Code's checklist of these cases, 2026-11-08 (#168): "everything i asked for is delivered as it is." It answers the list as a whole, not each case |
| Claude against you | Each of Claude Code's strip readings beside the author's verdict, with at least one disagreement named, or none | In `docs/TUNING.md`: the author's verdict after play (#164) keeps the two things Claude's readings faulted, A1's passenger line in the floodlight and A2's white streams. Asked why, the author answered (#168): "everything i asked for is delivered as it is." |
| GPU price | The Visual Profiler's GPU time with each effect off and at its heaviest, on the M4, an FPS comparison with vsync off if made, and the comparison with the brief's budgets | Measured by Claude Code at the author's request (#165), with Apple's Metal Performance HUD, since Godot's GPU timer reads 0 on Metal: "GPU price" above. B2 is over its budget. The author's own Visual Profiler reading is not recorded |

## The process shader (Step 6)

### 2026-11-08 — Generated shader and reference notes (prepared by Codex)

At the author's request, Codex used Godot 4.7.2's built-in editor conversion on a unique
copy of `ExhaustPlume`'s process material. The result is
`game/shaders/particles_generated.gdshader`, referenced by
`game/experiments/process_shader_scratch.tscn`. The live exhaust scene is unchanged.
The alpha and scale CurveTextures are explicitly bound in the scratch material so they
survive saving and reloading. These are AI-prepared technical reference notes, not an
independently written student answer.

| Item | Generated shader line(s) | Meaning |
| --- | --- | --- |
| a. Shader type | 3 | `shader_type particles;` |
| b. Entry points | 317, 370 | `void start()` and `void process()` |
| c. Initial velocity | 232, 359 | Random speed between the minimum and maximum, then multiplied by the emission direction |
| d. Gravity | 403, 416 | `force = gravity;`, then `USERDATA1.xyz += force * DELTA;`; line 444 assigns the resulting velocity to `VELOCITY` |
| e. Alpha over life | 255 | Samples `alpha_curve` and multiplies particle alpha; line 452 outputs the processed colour |
| f. Scale over life | 254 | Samples `scale_curve`; lines 462–464 and 467–469 apply the resulting scale to the transform |
| g. Brief setting | 232 | B2 revision 10's initial velocity range: 4–7 m/s, supplied by `initial_linear_velocity_min/max` in the scratch material |

The process shader implements emission shape, direction and spread, initial velocity,
gravity, damping, turbulence, base colour, alpha over life and scale over life; their
authored values and curve textures are supplied by the ShaderMaterial. The draw step
uses the quad mesh and its material for the puff texture, camera-facing orientation,
transparency and blending, lighting and scattering. Amount, lifetime, preprocess and
visibility bounds remain particle-node settings, while ignition and throttle behaviour
remain controller responsibilities.

Validation: the saved scene was reloaded and checked for its particle shader, both curve
textures, velocity range, gravity and spread. The headless import result is recorded in
the latest `HANDOFF.md` entry; this does not establish visual acceptance.

**The author's account (#171), recorded by Claude Code:** asked how to handle Step 6, the author
answered: "i told codex what to do exactly, i typed my code and gave and etc. so keep everything of
codex work and mention that i pasted everything to codex what to do etc". The handout asks the
student to save this file and write these references and answers, and asks that no agent session
change `godot/shaders/`. Here the file was made, and the notes above were written, in Codex's
session, at the author's direction.

**Claude Code's check of the line references** (the handout lets the agent check them): each line
cited above says what the table claims (3, 317, 370, 232, 359, 403, 416, 444, 255, 452, 254,
462–464, 467–469). Loaded headless, the scratch scene's material is a `ShaderMaterial` on this
file in particles mode, with 49 uniforms, initial velocity 4–7 m/s, and no shader or script error.

# Assignment 5 — shaders, materials and the Godot Shading Language

| Field | Value |
| --- | --- |
| Source revision | `5669a40` (2026-10-29); final SHA recorded at submission |
| Godot | 4.7.2.stable.official.ed1daf0bf |
| Renderer | Compatibility (`gl_compatibility`, `game/project.godot:125`) |
| Machine | MacBook Air, Apple M4, macOS 26.6.2 |

Machine results come from `./scripts/run-test.sh` logs in `logs/` and from the capture
scripts in `tools/captures/`. A HUMAN CHECK row needs the author's own observation in the
editor or in a windowed run; rows marked "author to confirm" are not done yet. A headless
run draws nothing.

## Baseline (earlier suites, pinned frame rate)

| Suite | FPS | Before Assignment 5 (`2b6b251`) | After the driver and overlays (`2204b55`) |
| --- | --- | --- | --- |
| `first_drive_regression.gd` | 60 | 64/64 passed, exit 0 | 64/64 passed, exit 0 |
| `first_drive_integration.gd` | 60 | 29/29 passed, exit 0 | 29/29 passed, exit 0 |
| `check_first_drive_art.py` (Python, outside the wrapper) | n/a | 133/133 | not affected (no art files changed) |

Both Godot logs end with an engine "resources still in use at exit" error at shutdown. It
predates Assignment 5 and is not a SHADER or SCRIPT ERROR.

## Shaders parse

| Shader | Evidence |
| --- | --- |
| `night_cluster.gdshader` | `get_shader_uniform_list()` lists `night_amount` (float), `night_color` (Color), `night_brightness` (float): checks 1–4 of `test_night_dimming.gd`. The author's reimport log `logs/import_night_cluster.log` has 0 SHADER ERROR lines. |
| `foggy_windshield.gdshader` | `test_materials.gd` lists the Fog, Shape and Detail groups, 7 uniforms and 3 samplers with the right types. The source hints and declarations match `a5`'s CHANGE-BRIEF §5.4–5.5. Reimport log `logs/import_foggy_windshield.log` has 0 SHADER ERROR lines. |
| `hint_experiment.gdshader` | `test_materials.gd` lists `color_read`, `data_read` and `show_data`, and its source hints match `a5`'s CHANGE-BRIEF §4. |

## Driver (30, 60 and 144 fps)

`game/tests/test_night_dimming.gd`, 30 checks, through real L, Escape and R input
(`Input.parse_input_event`). A `process_priority` 1000 sampler records every frame.

| Check | 30 fps | 60 fps | 144 fps |
| --- | --- | --- | --- |
| Result | 30/30, exit 0 | 30/30, exit 0 | 30/30, exit 0 |
| Start value before the first frame | 1.0 | 1.0 | 1.0 |
| Off-fade 1 → 0 (spec 0.35 s ± 1 frame) | 11 frames, 0.3667 s | 21 frames, 0.3500 s | 51 frames, 0.3542 s |
| On-fade 0 → 1 (spec 0.25 s ± 1 frame) | 8 frames, 0.2667 s | 15 frames, 0.2500 s | 36 frames, 0.2500 s |
| Retrigger (reverse from current value) | rise 0.1333 s vs 0.1190 s | rise 0.1000 s vs 0.0952 s | rise 0.0833 s vs 0.0794 s |
| On-fade at `time_scale` 0.5, real time (spec 0.50 s) | 15 frames, 0.5000 s | 30 frames, 0.5000 s | 72 frames, 0.5000 s |

Every frame-rate run also showed:
- the value holds while paused;
- L while paused changes nothing;
- R recovery changes nothing;
- a second van keeps its own material and value;
- no frame changes faster than the fade-in rate.

The measured frame counts equal the author's CHANGE-BRIEF Q5 table (`git show a5:CHANGE-BRIEF.md`).

## Mutations

| Mutation | Test | Exit status |
| --- | --- | --- |
| Delete one semicolon in the effect shader (line 4) | `test_night_dimming.gd` at 60 fps | **1**: 2 `SHADER ERROR: Expected a ';'` lines, uniform list empty, 25/30 (`logs/mutation_semicolon_60fps.log`) |
| Rename the driven uniform in the shader only (`night_amount` → `night_level`) | `test_night_dimming.gd` at 60 fps | **1**: no SHADER ERROR (still valid), but `night_amount` is missing from the uniform list and the declaration and colour-line checks fail, 27/30 (`logs/mutation_rename_60fps.log`) |
| Remove `source_color` from the colour sampler (`foggy_windshield.gdshader:26`) | `test_materials.gd` at 60 fps | **1**: the `fog_color` hints check fails (found `filter_linear, repeat_enable`), 75/76 (`logs/mutation_source_color_60fps.log`) |

## Controlled values (HUMAN CHECK)

Scripted in-engine captures from a real window, using `tools/captures/capture_night_cluster.gd`.
The driver is stopped, the value is set, and the cluster's own 640×256 SubViewport is read
after `frame_post_draw`. Images are in `evidence/captures/night_cluster_*.png`.

| `night_amount` | Background (10, 10): predicted → measured | Dial hub (155, 136): predicted → measured |
| --- | --- | --- |
| 0.0 | (8, 14, 18) → (8, 14, 18) | (135, 156, 148) → (135, 156, 148) |
| 0.5 | (6, 9, 10) → (6, 9, 10) | (105, 102, 82) → (105, 102, 82) |
| 1.0 | (4, 4, 2) → (4, 4, 2) | (74, 47, 16) → (74, 47, 16) |
| 2.0 (set from code) | not predicted → (0, 0, 0) | not predicted → (13, 0, 0) |

- The 2.0 capture differs from the 1.0 capture, so `hint_range` did not clamp a value set
  from code.
- **OS screenshot comparison:** Claude Code cropped the dashboard from the author's macOS
  screenshot (headlights on) and put it beside `cockpit_night_amount_0.0.png` and `_1.0.png`
  (`evidence/playtest/cluster_compare.png`). It matches the amber 1.0 capture, not the
  mint-white 0.0 capture.
- **Author's check (2026-10-29, as reported to Claude Code):** after watching the film
  preview, which shows these captures and the dashboard dimming in play, the author confirms
  the dimming "looks right".

## In play (HUMAN CHECK)

The author's playtest on 2026-10-29, as reported to Claude Code in answer to its checklist:
- **L:** the headlights turned off and on, the dashboard changed between dim amber and its
  normal mint-white, the LIGHTS text changed, and the switch click played.
- **J:** the driver's window went down, and its fog went down with it.
- **Screenshot:** the author's macOS screenshot with the headlights on, as pasted:
  `evidence/playtest/os_screenshot_cockpit_headlights_on.png`.

## Hint experiment (HUMAN CHECK)

Captures: `evidence/captures/hint_experiment_compatibility.png` and `_forward_plus.png`.

| Band (file value) | Predicted, `source_color` | Predicted, data | Compatibility, `source_color` | Compatibility, data | Forward+ comparison, `source_color` | Forward+ comparison, data |
| --- | --- | --- | --- | --- | --- | --- |
| 64 | 64 | 137 | 64 | 64 | 64 | 137 |
| 128 | 128 | 188 | 128 | 128 | 128 | 188 |
| 192 | 192 | 225 | 192 | 192 | 192 | 225 |

- A separate data-only texture gives the same split: 64/128/192 under Compatibility and
  137/188/225 under Forward+ (`evidence/captures/hint_diagnose_results.txt`).
- **The author's explanation, in their own words:** docs/LANGUAGE_NOTES.md Q4 and FRICTIONAL.md
  (2026-10-29 testing notes).
- **4K re-capture for the film:** the same values on both renderers
  (`youtube/claude-liam-blackridge-gamedev/capture/hint_samples_4k.txt`).

## Interface sweep (HUMAN CHECK)

Scripted captures of the windshield's `light_fog.tres`, one per uniform at minimum, default
and maximum: `evidence/captures/fog/sweep_<uniform>_<min|default|max>.png` (21 images, made
by `tools/captures/capture_fog.gd`).

**Author's check (2026-10-29, as reported to Claude Code):** the author looked at the sweep
images and reports that they "look nice and how they are supposed to look".

**Measured by Claude Code** on the 4K re-capture made for the film (time frozen, wipers
parked):
- Files: `youtube/claude-liam-blackridge-gamedev/capture/sweep_*.png`, compared with
  `build/sweep_diff.py`. The measure is the share of pixels that changed by more than 6
  levels against the default frame.
- **fog_amount at max:** 8.12%; the pane clouds over.
- **clear_center at 0:** 0.80%; fog appears in the top-left corner.
- **fog_opacity, edge_softness, normal_strength, texture_scale, fog_tint:** 0.06% or less.
  At fog_amount 0.25 the fog band sits behind the window frame, so these barely show from
  the driver's view. Judging them needs a heavier base fog.

## One shader, two materials (HUMAN CHECK)

- **Side by side:** `evidence/captures/fog/side_by_side_world_fog_off.png` and
  `_world_fog_on.png`, with the windshield (light fog) and the driver's window (heavy fog)
  in one view.
- **Material edit:** at runtime, `light_fog` fog_amount went 0.25 → 1.0 while `heavy_fog`
  stayed 0.75 (`material_edit_light_fog_amount_1.0.png`).
- **Author's check (2026-10-29, as reported to Claude Code):** the author reports doing the
  shader-edit test in the editor and restoring the line, and says the results "look nice and
  how they are supposed to look". Git shows the shader file unchanged.
- **Scripted captures for the film** (`youtube/claude-liam-blackridge-gamedev/capture/`):
  - **Material edit** (light_fog fog_amount 0.25 → 1.0): 19.7% of the windshield region
    changes, and nothing on the driver's-window overlay.
  - **In-memory shader edit at the light default:** only the driver's window visibly changed
    (windshield 0.00%).
  - **A second take with light_fog's fog_amount raised to 1.0 first** (disclosed): both
    windows change, the windshield by 31.9% and the driver's window by 40.6%.
  - Files: `material_edit.mp4`, `shader_edit_visible.mp4`, CAPTURE.md.

## Material wiring

- **Fresh cache:** `game/.godot` deleted, then a full headless reimport
  (`logs/import_fresh_cache.log`: 0 errors, 0 SHADER ERROR lines).
- **Materials test after the fresh cache:** `test_materials.gd` **76/76**, exit 0
  (`logs/test_materials_fresh_cache_60fps.log`).
- **Other suites on the same cache:** night dimming 30/30, regression 64/64, integration
  0 failures.
- **Real J press:** lowers the driver's window and its fog overlay by 0.880 m. The test
  measures this in the van's frame, because the van also settles onto the ground.
- **`source_color` mutation:** run by the author. It exited 1, and a clean rerun after the
  restore gives 76/76 (see Mutations).

## Texture data

Curl ratio (`game/tests/normal_map_check.gd`, stride 4):

| Map | Read as GL | Read as DX |
| --- | --- | --- |
| Poly Haven `box_profile_metal_sheet_nor_gl_1k.png` (calibration, known good) | 0.5792 | 1.4208 |
| Poly Haven `box_profile_metal_sheet_nor_dx_1k.png` (calibration) | 1.4208 | 0.5792 |
| `fog_normal.png` (generated) | 0.0033 | 1.9967 |

- **Sign convention:** correct. The GL file is lower when read as GL, so no flip is needed.
- **Known-good drift:** the GL file drifts toward 1 because the panel is mostly flat.
- **Pair check:** the green channel is exactly inverted; red and blue are identical.
- **Pass threshold, from the known-good pair:** read as GL ≤ 0.5792 and lower than read as DX.

## Import settings

Set explicitly, then reimported:

| File | `compress/mode` | `compress/normal_map` | `mipmaps/generate` | `detect_3d/compress_to` |
| --- | --- | --- | --- | --- |
| fog textures | 0 | 1 for `fog_normal`, 2 for the others | true | 0 |
| hint PNG | 0 | 2 | false | 0 |

The first headless import had written normal_map=0 (Detect), mipmaps=false and
detect_3d/compress_to=1.

After the author's first editor session (2026-10-29), `git status` showed four changed
`.import` files. None of them is an Assignment 5 texture:
- `game/features/vehicles/freight_van/art/body_legends.png.import`
- `game/features/vehicles/freight_van/art/cabin_legends.png.import`
- `game/features/vehicles/freight_van/art/steering_legends.png.import`
- `game/features/environments/industrial_loop/art/crate_legends.png.import`

All four diffs are the same:
- `compress/mode` went from 0 (Lossless) to 2 (VRAM Compressed);
- `detect_3d/compress_to` went from 1 to 0 (Disabled);
- the imported file changed from `.ctex` to `.s3tc.ctex`, with `"vram_texture": true`.

These textures still had Godot's default Detect 3D setting. When the editor first used them
in a 3D material, it reimported them as VRAM Compressed and then turned detection off. That
is what Detect 3D does. Headless runs never trigger it, which is why the baseline import had
not changed them.

None of the fog textures changed, and neither did the hint PNG. Their `detect_3d/compress_to`
was already 0, which is the result the explicit import settings were meant to give.

The editor's change was kept and committed, so the next editor session leaves the tree
clean. After it, all five suites still pass at 60 fps (regression 64/64, integration
0 failures, materials 76/76, night dimming 30/30, art check 0 failures). The only changes in
the logs are the engine's leak counts at exit.

VRAM compression is lossy, so the legend text needs a look. In the author's playtest
screenshot, the legend text that shows ("B R" on the wheel hub, "AC" on the console) is
readable. That is Claude Code's reading of the screenshot. To undo the change, set those
four textures to Lossless with Detect 3D disabled.

## Inspect-and-revise cycle

Candidates, all observed:
1. `test_night_dimming.gd` first failed 1 check, because it counted a frame after the fade
   had finished. Fixed in `_first_at`.
2. Float rounding made the 60 fps fade land one frame late, so the driver now snaps within
   1e-6.
3. The Compatibility hint-experiment result differed from the Forward+ prediction, which led
   to the diagnostic run.
4. The first `test_materials.gd` run failed one check. The overlay seemed to drop 1.13 m on
   J, because the whole van settles 0.25 m onto the ground. The test now measures in the
   van's frame: 0.880 m.

## What no headless run can show

- Whether the dimmed cluster is readable or looks right.
- Whether the fog looks natural, and how it layers with the rain shader.
- Real-window colour output (covered only by the captures above).
- Performance on the M4.

## Agent session record

Session 1 (CLAUDE.md draft, `sessions/session-1.jsonl`):
- result `success`, 34 of 40 turns, `end_turn`;
- 4 Bash calls denied by the tool scope (a for-loop, `command -v`, two `git -C`);
- read-only `cat` and `grep` still ran, so the checksum comparison is the real guarantee.

The shader sha256 sums were unchanged after every agent step.

# Final project: saving (Assignment 10)

## Final project, 2026-11-03: saving (Assignment 10 persistence)

| Field | Value |
| --- | --- |
| Source | `develop`, Run 27; the save rules were committed first, as `301c250` |
| Godot | 4.7.2.stable.official.ed1daf0bf |
| Renderer | Forward+ |
| Machine | MacBook Air, Apple M4, macOS 26.6.2 |

### Tests isolated from the real save, verified on macOS

1. **Godot follows `HOME`.** Run with `HOME="$PWD/.scratch-home"`, a script printing
   `OS.get_user_data_dir()` gave
   `.scratch-home/Library/Application Support/Godot/app_userdata/Blackridge- No Way Back`
   (`logs/phase_1/run27/home_check/scratch_home.log`). The first check of
   `test_save_rules.gd` repeats this on every run.
2. **Before the change,** one run of `test_wipers.gd` through the old wrapper changed the real
   folder: Godot rotated its own logs there (`logs/phase_1/run27/before_isolation/`, the
   listings before and after).
3. **Every run now** goes through `scripts/run-test.sh`:
   - it sets `HOME` to `.scratch-home/`;
   - it fingerprints the real save folder (every file's path, size and time) before and after;
   - any difference fails the run with "REAL SAVE FOLDER CHANGED".

   No run reported it: not the baseline, the final suites, the mutations or the import.
4. **Saving is off unless a path is given.** A game that a test builds has no save paths:
   `test_save_rules.gd` checks that `user://` is unchanged after a checkpoint and a volume change.
   Only the scene Godot launches uses `user://progress.cfg` and `user://settings.cfg`. A headless
   launch of the real main scene, in the scratch home, set aside a damaged `progress.cfg` there
   (`logs/phase_1/run27/real_launch/`).

### The prediction (written in the save rules, before any code)

| Prediction | Result |
| --- | --- |
| The existing tests' runs save to their own scratch checkpoint files | Confirmed: every game test sets `checkpoint_path` to a file in the system's temporary folder |
| Today's runs touch the real folder: the HUD reads the real volumes, and Godot probably writes its log to `user://logs/` | Confirmed: one run rotated Godot's logs in the real folder. With the scratch home and saving off by default, no run changes it |

### `test_save_rules.gd` (26 checks)

| Rule | What is checked |
| --- | --- |
| Round trip | Continuing from a save made after the hit restores the checkpoint, the van's place, the body and the crack. It is saved again as version 1 with the mission's name, and quitting and loading again gives the same. Volumes are saved when the menu is left, load back, and are saved on quitting too |
| Missing | A new drive at the default volumes, with no warning and no file created |
| Corrupt | Text that is not a save; no version, a version in quotes, 1.5 or 0; nine single bad values among good ones; damaged settings. Nothing from the file is used, each is kept as `.corrupt`, and the game warns. A damaged file that cannot be moved stays where it is and is never saved over |
| Newer | Progress and settings from version 2 are not loaded or moved, and are byte-for-byte unchanged after a checkpoint and after leaving the menu. A newer file that appears after loading is not written over either |
| Unwritable | In a read-only folder, the game warns, the old file is unchanged, no `.tmp` is left, and the game plays on with recovery working |
| Isolation | `user://` is in the scratch home; a game built by a test writes nothing; launched as the game, it uses `user://` there |

Before the build: 4/26 (`logs/phase_1/run27/before/`). After: 26/26 (`logs/phase_1/run27/suites/`).

### Mutations

| Mutation | Result |
| --- | --- |
| The version read after the other fields | 24/26, exit 1 |
| A file applied before it is checked | 21/26, exit 1 |
| A newer file written over | 21/26, exit 1 |
| No save at the end of the drive (`test_collision.gd`) | 43/44, exit 1 |

### Human check (Assignment 10)

See the author's checks and observations in the final project's section at the top (2026-12-19).
