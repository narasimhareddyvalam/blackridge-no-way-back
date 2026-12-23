# FACTCHECK: Blackridge: No Way Back, Played

Each factual claim Liam makes, with where it is shown or recorded. "Log" means the take's log in
`capture/logs/` (identical to its headless dry run in `logs/a10/films/dryrun/`). Judgments of feel
or fun are not made; they are the author's.

| Beat | Claim | Source | Kind |
| --- | --- | --- | --- |
| B00 | A night-freight thriller played from a van in the rain; the prompt is a reconstruction | `docs/GAME_STORY.md`, `GDD.md` §1; PROMPTS.md | record |
| B01 | Four missions and an ending; guards that decide for themselves; checkpoint saves; a macOS export; the submitted build by scripted input, not a playtest | C71-C77 (`docs/DESIGN_DECISIONS.md`); CHANGE-BRIEF §1, §3, §4; TEST-REPORT (export at `318b6eb7`); capture/CAPTURE.md | record |
| B02 | The title works from the keyboard alone: Settings, the volume by the arrows, the controls page, New game | Log `night_freight_t1` (INPUT Down, Enter, Left, Right, Esc; FILM the focus and the Master volume 71 to 61 to 71) | shown |
| B04 | The run sheet names van BR 048; getting in is Assignment 7's clip, Mixamo's Entering Car on Ethan's rig | Log t1 (DOCUMENT ... Van BR 048; STATE clip:EnterVan); README "Assignment 7" | shown, record |
| B05 | The exhaust's vapour follows the throttle, one of Assignment 6's effects; a doe in the lights | README "Assignment 6" (B2); log t1 (DEER lines) | shown, record |
| B06 | Each wiper stroke flicks water (A6); the dashboard fades to amber with the lights and the fog on the glass, the author's hand-written shaders (A5); the phone rings on the dash (A7) | Log t1 (V, L presses; "the wipers' flick threw its spray 61 times"); README "Assignment 5", "Assignment 6" (A1), "Assignment 7" (Ring); CLAUDE.md ("Every file in game/shaders/ is hand-written by the human") | shown, record |
| B08 | A hard stop spilled the roof's water down the glass; Esc pauses; the page of controls names every key | Log t1 ("stopped from 38 km/h; the roof's water spilled onto the glass: true"; INPUT Esc, the Controls tab); README "Assignment 6" (A2, from 8 m/s); `front_menu.gd` CONTROLS | shown |
| B09 | A checkpoint at the viewpoint | Log `night_freight_t1b` (NOTICE: Checkpoint saved) | shown |
| B10 | Toward the crossing at forty; an oncoming van with its high beams; a man steps out | Log `night_freight_t2` (about 40 km/h; ONCOMING ... high beams on; MAN: on the crossing; the hit at 34.9 km/h) | shown |
| B11 | Q moves the lever a notch at a time: N, then R, back, then D | Log t2 (STATE van:N, van:R; INPUT Q, Q); C92 | shown, record |
| B13 | The game was closed and launched again; the title offers Continue; the save survived the restart | Log `night_freight_t4` (a new process from Mission 1's end save; "Continue offered true (The Wrong Cargo · The freight depot; Saved today ...)") | shown |
| B14 | E hands the guard the run sheet at the transfer shed's booth | Log `wrong_cargo_t5` (INPUT E (hand the guard the run sheet)) | shown |
| B15 | Q until R lights; in the driver's seat reverse turns the view into the rear camera with its guides | Log t5 (B; Q; "the view is the van's rear camera and its guides"); `test_dash_screen` | shown, tested |
| B16 | The chock, the side door, the pallet jack pumped and pushed into the hold | Log t5 (E chock, side door, take the jack, pump) | shown |
| B18 | The compound's booth: E, the gate slides open; door three | Log `wrong_cargo_t6a` (E; WAIT FOR THE GATE; DRIVE IN: door 3) | shown |
| B19 | Keys in at the hatch; a coffee by the window | Log `wrong_cargo_t6b` (E hand in your keys; E get a coffee) | shown |
| B19B | Over each guard, an eye in a ring shows his suspicion, filling as he sees Ethan; straight out, the rings fill red | Log t6b (the guards' meters and states, STATE guards); C95 (the stealth icons) | shown, record |
| B20, B20B | Caught, the escape starts again from its checkpoint; crouched up the stair; the corridor man taken down from behind | Log t6b (back in the drivers' room; C held; E take him down; STATE cutscene:takedown) | shown |
| B22 | Two SUVs; the first spins out at the gas station | Log `wrong_cargo_t7` (STATE cutscene:the_spin) | shown |
| B23 | Off the road into a forest track, deep among the trees; lights off, keep still; the second SUV passes by | Log t7 ("in the forest track: 23.1 m along it, hidden true"; "lights off 6.0 m short of the hideout"; STATE cutscene:the_dark, cutscene:the_pass; "Pursuer2 lost"); C103, C104 | shown |
| B24 | A missing poster: the man from the crossing | Log t7 (the poster shown); `docs/GAME_STORY.md` (the missing man is the pedestrian) | shown, story |
| B26, B26B | Dead Freight, the next night; fill up, pay inside; he calls the number on the poster | Log `last_run_t8a` (the opening card; E Fill up, Pay inside, Call the number on the poster) | shown |
| B27 | Berth two is a trap | Log t8a (the trap at berth 2) | shown |
| B28, B28B | Adrian's men patrol, alert, chase and attack by their trees; a takedown; the M16: right mouse aims, left fires, R reloads | Log t8a (the men's states; E takedown; the leader down); CHANGE-BRIEF §1; `front_menu.gd` CONTROLS; C68, C93 | shown, record |
| B33, B33B | Lights off, backed into the roadworks' chute; high beams blind them as they climb out | Log `last_run_t9` (L; Q to R; L, L; the beams) | shown |
| B34, B34B | Four men, four shots; the boots hold cash and passports | Log t9 (four head shots; the boots' documents) | shown |
| B35 | Three of Adrian's men decide by their trees: alert, chase, attack | Log `last_run_t10` (F3; STATE guards) | shown |
| B40 | Quit by keyboard from the title | Log t10 (Down ×4, Enter (Quit); "the app quits") | shown |
| B41 | 192 suite runs, 3,281 checks, all passing | `logs/a10/v2/suite_final/SUMMARY.txt` (version 2's working tree, 2026-12-21) | tested |
| B41 | Armed men can stand inside solid things, and once attacking never stop | The players' dry runs (`logs/a10/films/dryrun/last_run_t9.log`, `last_run_t10.log`, `wrong_cargo_t6b.log`) and `armed_guard.gd` (`_hunt`, the Attack sequence); not covered by a test | observed, code reading |
| B42 | The Your Turn prompt | PROMPTS.md | prompt |
