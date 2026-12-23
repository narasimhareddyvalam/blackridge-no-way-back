# HANDOFF.md

## For Codex: finish the final project's submission (written 2026-12-20, about 17:10 EST, by Claude Code)

**Deadline: Assignment 10, 2026-12-20, 23:59 EST.** Read CLAUDE.md, AGENTS.md and CHANGE-BRIEF.md
first. Commit messages end "(agent)" with no co-author trailer. Never commit to `main` directly:
only through the pull request the author approves. Never touch `game/shaders/`, `teach/`,
FRICTIONAL.md's reflections or SUBMISSION.md's statements (the author's words). Ask the author
before any windowed Godot run, any push you weren't told to make, or deleting anything.

### There are two versions

**Version 1 is the one to submit first, and it is safe.** It is the backup pair: the two films
already rendered, and the game they show.
- The game: `game/` and `teach/` unchanged since `318b6eb7` (`git diff 318b6eb7 24e3a9f6 -- game
  teach` is empty). Its export: `Blackridge.zip`, SHA-256
  `ad9fc79d8fa58c6514cc8e4da083e076aeef212a36834dc2fffabd655feedf72`.
- The films, in `~/Desktop/finalProjectVE/`:
  - `claude-liam-blackridge-walkthrough.mp4` (22:32), SHA-256
    `9871c1450a3e26eb37873d31215fabd22447e4d7c5e5486b827424390b272019`;
  - `claude-liam-blackridge-gdd.mp4` (7:50), SHA-256
    `f68962292797361f502eacd9a86d286b15164b66a55e64c353d4d5cb5f548abe`.
- It is prepared in a separate worktree, `../blackridge-submit`, on branch `a10-submit`, made from
  `24e3a9f6`. Uncommitted there, ready to commit:
  - README.md's film table and SUBMISSION.md's film fields and revision line (filenames,
    SHA-256s, "shown: 318b6eb7");
  - both film folders' records (`youtube/claude-liam-blackridge-*`, media excluded by their
    `.gitignore`);
  - `tools/captures/film_a10_*.gd` and `film_labels.gd`;
  - a note in each film's BUILD-LOG on the files edited after its render.

**Version 1, the steps left:**
1. The author uploads both films to OneDrive (`Documents/Blackridge_No_Way_Back/Assignment_10`)
   and gives the two links. Replace `LINK_WALK` and `LINK_GDD` in the worktree's README.md and
   SUBMISSION.md. Check each link opens in a private window.
2. In `../blackridge-submit`:
   - Run `python3 -I tools/tests/check_names.py | tail -1` and `check_assets.py`.
   - Commit, for example "Films linked: README and SUBMISSION name both films, their SHA-256s and
     OneDrive links, the game source shown (318b6eb7, unchanged at a10); the film folders' records
     committed (agent)".
3. Tag `a10` on that commit. Push the branch and the tag (the author asked to submit). Open the PR
   `a10-submit` into `main` with `gh pr create`, ending its body with the attribution line in the
   system reminder. The author approves the merge.
4. Clean clone of `a10` in an empty folder (outside the repo):
   - `--import` for `game/`, `teach/solution` and `teach/starter`;
   - `git status --short` must stay empty;
   - then `LOG_DIR=... scripts/run-all-tests.sh --workers 3` with its own `SCRATCH=`.
   - It was green on the same game source at `50d18a33` (`logs/a10/night/clean_clone/`).
   - Record the result in the worktree's TEST-REPORT and HANDOFF in a follow-up commit; that
     commit must not touch `game/` or `teach/`.
5. Canvas: the `a10` commit SHA (from `git rev-list -n1 a10`), both film links, SUBMISSION.md,
   and a source ZIP of the tag: `git archive --format=zip -o ../blackridge-a10.zip a10`.
6. After OneDrive is confirmed, the local film copies may be deleted only on the author's word.

### Version 2 (after version 1 is in): the author's corrections, in the main working tree

Everything below is uncommitted on `develop` in this working tree. The full list of the author's
28 corrections, in their words, is `logs/a10/corrections/LEDGER.md`.

**Done, each with its own test green** (logs in `logs/a10/fixes/<topic>/` and `logs/a10/voices/`):

| Fix | Decision | Test | Notes |
| --- | --- | --- | --- |
| Every spoken line voiced (105 lines, 8 speakers) | C94 | `test_voices` 7/7 | `tools/make_voices_elevenlabs.py`, `tools/voices/list_lines.gd`, `game/features/audio/voices/` |
| Stealth icons over guards | C95 | `test_stealth_marks` 10/10 | |
| Oncoming van's glare | C96 | `test_oncoming_glare` 11/11 | |
| Panic attack at bay 2, and the yard shot | C97 | `test_bay_two_panic` 6/6 | |
| Coffee vending machine | C98 | `test_coffee_machine` 7/7 | |
| Clean-up on the shelter camera's night view | C99 | `test_cleanup_clear` 5/5 | `test_cleanup_glass` changed, its reason stated |
| Window scene in story order | C100 | `test_window_story` 6/6 | `test_window_scene` changed, its reason stated |
| Why berth 2 (cutscene) | C101 | `test_waterfront_reason` 4/4 | The playthrough reached the title with it |
| The chase SUVs as a downloaded 2021 Escalade | none yet | `test_suv_model` 6/6 | Credits not yet updated (see below) |

Fix notes:
- Ethan's model has no face rig, so the panic is shown through his body and the shot.
- The ElevenLabs API reported the key's account as free tier (library voices refused), so only
  premade voices were used. Lily is Jessica, raised in pitch. Check the licence wording before
  claiming a commercial licence for the voices.

**Started by helper agents, state unknown when this was written.** Read their files, and finish
them or revert them before any suite run:
- the forest hideout for GO DARK and the chase cutscenes: `the_wrong_cargo.gd` and
  `industrial_loop/forest_track.gd`. At one point `forest_track.gd` did not parse, which breaks
  every suite that loads the world.
- the walk-in store with a cashier: `town_station.gd`, `last_run.gd`, `industrial_loop/art/store/`.
  `drinks_cooler.glb` failed to import.
- the phone video and the poster photo: `last_run.gd`, a new `game/features/ui/phone_video/`.

**Not started:** blood and hit reactions, the gas station dimmed, every vehicle's wheels turning,
the Mixamo takedown (needs the author's login).

**Records already written for version 2, so valid only once version 2 is submitted:**
- in this tree: GDD.md (no "pending", four missions, C94-C101 rows), README.md and TEST-REPORT.md
  (voices delivered, the author's approval quoted), docs/DESIGN_DECISIONS.md (C94-C101), ASSETS.md,
  CLAUDE.md's best-practices lines;
- the films: Film 2's `build/make_reel.py`, with 64 wording changes and no "pending";
  `build/count_status.py`.

**Version 2's films, if there is time:**
- Recording copy: `../blackridge-capture/cap_v3/`, with `record.sh`. It is HEAD plus the finished
  fixes. Rebuild it after any later fix.
- The takes to re-record are `night_freight:t1 night_freight:t2 night_freight:t3 wrong_cargo:t6b`,
  then t7 and t8a if the hideout and store land.
- `record.sh` keeps each old take and log as `.v1`.
- Run it on a quiet machine. The first try died with a Metal "timeout waiting for fence" while the
  full suite and four agents ran, and the laptop had to be restarted.
- At 4K the game records at about one sixth of real time.
- Then:
  - `build/retime_cuts.py <takes> --write` moves the cut points by matching log events;
  - `build/edit.py <beats>`;
  - `build/voice_overlay.py <beats>` lays voices into beats from old takes; it is already done for
    B29 to B32;
  - `build/make_sheet.py`;
  - Kokoro for the changed narration (B12, B19B, B41);
  - `remotion_scenes.py --only B41`, `build/mix.py`, `seed_clips.py`, then `./art final`;
  - see the reel's BUILD-PROMPT.md.
- A new beat, B16B (pushing the pallet), is in cuts.json and RIFF.md.
- Film 2 needs its numbers updated after the final suite, export and clean clone, then a render.

**Before version 2 can be submitted:**
- the full suite, the playthrough, a new export and SHA, a new clean clone;
- the in-game credits for the Escalade (`front_menu.gd` about 608) and
  `harbour_flats/art/ATTRIBUTION.md` line 17;
- a decision row for the SUVs;
- the men's model floats 0.64 m above its origin in scenes other than the window (unchecked).

**The author's checklist** (https://claude.ai/artifact/F1UxvSmSy2QtqbwAabgJV6, collection
"checks"): three items hold the author's chat words. The rest need one line each in the author's
own words. Never write them for the author.


**Continued 2026-12-20, night to morning: the two films' captures and edit (not yet rendered).**

- **What:** Film 1, the long walkthrough ("Blackridge: No Way Back, Played", 22:32.1, 50 beats,
  45 of them gameplay) and Film 2, the short GDD film ("Why Blackridge Is Made This Way", 7:50,
  26 beats). Thirteen scripted-input takes of `c2b4f3f1` recorded with Movie Maker fullscreen at
  the native 3420x2148 (the display at More Space), padded unscaled to 3840x2160
  (`captures/a10/takes4k/`, ignored by Git; hashes in `capture/logs/pad_takes.log`); the 45
  beats cut frame-exactly with their corner labels; the master track (Liam over the game's own
  sound); Film 2's 25 stills and 4 composites cut at native size.
- **Files** (all uncommitted; the films' commit waits for the author's OK):
  `youtube/claude-liam-blackridge-walkthrough/` (SCRIPT, RIFF, FACTCHECK, PROMPTS, BUILD-PROMPT,
  SHOTLIST, `capture/CAPTURE.md`, `capture/scripts/run_captures.sh` and `pad_takes.sh`,
  `capture/logs/*.log`, `build/edit.py`, `make_sheet.py`, `mix.py`, `coverage.py`,
  `seed_clips.py`, `qc_preview.py`, `make_shotlist.py`, `cuts.json`, `features.json`,
  `beat_sheet.json`, `coverage.json`); `youtube/claude-liam-blackridge-gdd/` (its paperwork,
  `build/make_reel.py`, `build/cut_stills.py`, `evidence/`); `tools/captures/film_labels.gd`,
  `film_a10_night_freight.gd`, `film_a10_wrong_cargo.gd`, `film_a10_last_run.gd`, `film_kit.gd`.
- **Checked:** every take's log equals its headless dry run (`logs/a10/films/dryrun/`) but for the
  save's path and time, `RESULT ok`, no script, shader or loading error; the capture copy of
  `game/` equals `game/` at `c2b4f3f1` but for its `override.cfg`; `./art godot-waikthrough
  --check`: PASS (37 implemented features with 37 evidence intervals, 2 planned, 13 captures at
  3840x2160); Brutalist's final frame check on the cut beats (`build/qc_preview.py`): 100 frames,
  0 blocker, 0 major; `bookend_check.py` PASS and `beat_lint.py` clean for both films;
  `./art godot-gdd --check` PASS (22 sections, 12 excerpts, 33 evidence files); Film 1's master
  1352.067 s, -20.4 LUFS integrated, true peak -1.5 dBTP.
- **Fixed in the edit:** gameplay beats declare themselves edge-to-edge footage with the corner
  label as their text (`qc` in `beat_sheet.json`; Brutalist's frame check is made for title
  cards); the clip cache is hard-linked to the cut beats (`seed_clips.py`: no second 4K copy);
  the outro's handle; a one-frame wrong label at B03's start; the chase's meter labelled AI
  (the SUVs are scripted; `edit.py` labels a meter in the van as gameplay); B40 cut 0.1 s past its
  take; B13, B25, B32 and B35 now start after the title's fade and its green band; B24 trimmed to
  1.5 s of its fade to black; t4 recorded again with the title held 6 s (the first kept as
  `night_freight_t4.first`); Film 2's guard stills show Vale's men (no patrol guard is on screen
  with F3 on in any take), its reload is the hangar's, its "made" and "livelier" frames are the
  cones and the moored rig, each label saying so.
- **Found while filming** (not fixed, `capture/CAPTURE.md`): armed men stand inside solid things
  and never end an attack; the hill road's verge; going dark only while rolling; the patrol guards
  hear Ethan in the drivers' room; "Ctrl crouches" against the hint's "Hold C"; the van passes
  through the struck man; a green band across the title for about 2 s on a fresh launch when it
  offers Continue (in Movie Maker; on a screen not established).
- **Waiting on the author:** both narrations (`RIFF.md` in each reel) before any render; OK to
  copy Film 2's stills into Brutalist's `runtime/remotion/public/blackridge-gdd/`; about 2 GB of
  disk (6.6 GB free; candidates are the author's call: `builds/pack/blackridge_pack.zip` 794 MB,
  the A9, A5, A7 and A6 reels' `clips/` render caches 398, 251, 255 and 239 MB); whether to
  upgrade Remotion (4.0.535 to 4.0.550) before Film 2's scenes; the Ctrl text (recommended: leave,
  it is disclosed; a game change makes every take stale); the FRICTIONAL drafts.
- **Next:** Film 2's scenes (`remotion_scenes.py`), its final; Film 1's final
  (`./art final <reel> --height 2160 --fps 30 --audio <reel>/build/master.wav --out
  <reel>/exports/landscape`); the checks again; each film's SHA-256 into SUBMISSION's film fields;
  the films' commit, the PR to `main`, the tag `a10`.
- **Unverified:** how the films look and sound (nothing is rendered yet); Brutalist's frame gate
  on the real finals; the takes' corner labels beyond the sampled frames and contact sheets.
- The display is still at More Space and `caffeinate` runs; set the display back to Default after
  the renders.

**Continued 2026-12-19, late evening: dial G, the meters' strip, the van's neutral (C90 to C92).**

- **What** (the author, each look chosen from designs drawn on a canvas first): the corner's speed
  number became dial G, an analog speedometer with the van's health in its gap and the heart and
  per cent centred together under the gear (C90); on foot the meters became H2's icon strip at the
  top right, a text message standing below it (C91); the gear in the dial is J2 with an N, R N D
  side by side with the lever's letter lit (D amber, N white, R red); and the van got a real
  neutral on Q, the lever one notch a press, D to N to R and back, R and D against the way the van
  rolls only from a stop (C92: "A real neutral on Q"); in N the engine's sound revs with the
  accelerator and idles otherwise ("yes fix the engine sound"); Mission 2's bay instructions say
  "press Q until R lights"; the rifle's card and the controls name the M16 (C93: "yes change it
  to M16").
- **Files:** `van_gauge.gd`, `meter_icon.gd` and `meter_segments.gd` (new), `driving_hud.gd`,
  `driving_audio.gd` (the engine in N), `the_wrong_cargo.gd` (the bay instructions), `freight_van.gd` (the lever, `gear_letter()`, the top speed in N), `instruments.gd` (the cab's
  P R N D lights N), `front_menu.gd` (the Q line), `app/first_drive.gd`; tests
  `test_neutral_gear.gd` (new, in the full run), `test_hud_polish.gd` (P4 to P6),
  `test_van_health.gd` (V5), `test_bullet_holes.gd` (H5), ten tests and Phase 1's
  `first_drive_integration.gd` pressing Q until the gear they need; the film and capture scripts
  likewise (`film_kit.gd`'s `gear_to`).
- **Checked:** `test_neutral_gear` 7/7, `test_hud_polish` 6/6, the suites that change gear or
  read the dial, the meters, the texts, the driving audio or the controls (TEST-REPORT.md, C90 to
  C93); full suite at `db0be0ec`: "ALL CHECKS: 0 not as they should be", 183 runs of 181 suites,
  3,263 of 3,263 checks (`logs/a10/neutral/suite2/`); the final full suite, at `c2b4f3f1` after
  the engine's sound and the M16's name: "ALL CHECKS: 0 not as they should be", 183 runs, 3,264 of
  3,264 checks (`logs/a10/night/suite/`), and the playthrough reached the title screen (511 lines,
  no STUCK; `logs/a10/night/playthrough/`). Stills in the game's window
  (`logs/a10/vitals/window/`, `tools/captures/capture_vitals.gd`, the author's OK). The frame
  rate on battery: 67.6 FPS on average (PERFORMANCE.md).
- **The export** at `318b6eb7` (`logs/a10/night/export/`): a pack of 2,488 files with no test or
  development file; `Blackridge.zip` 854.2 MB, SHA-256
  `ad9fc79d8fa58c6514cc8e4da083e076aeef212a36834dc2fffabd655feedf72`; the exported app 600 frames
  headless, exit 0. Next: the author's play of it, then the films.
- **Unverified:** how the dial, the strip and the letters look to the author (the stills are
  there to see); the film and capture scripts' gear changes (windowed, not run). In the stills'
  N shot the van, coasting with no one steering, ran off the road and bumped to a stop.

**Continued 2026-12-19, evening: the frame rate, the fresh review, the rain's colliders (C89).**

- **The frame rate:** measured in the game's 1280x800 window by `tools/captures/measure_frame_rate.gd`
  (new): 9.4 FPS on battery and 12.3 on power over a 10-minute drive; trials with settings set for
  one run each found the cost in the 55 lamp rain colliders taking their height fields every frame
  (PERFORMANCE.md, "Settings tried"). At the author's word ("Yes, change it") the six lamp rain
  scenes take them when moved; the final build's 10-minute drive: on battery at `c2b4f3f1`, 67.6 FPS on
  average, 576 of 600 seconds at 45 or more, the lowest 32 (P9 nearly, not as worded;
  `logs/a10/framerate/at_c2b4f3f1/`); an earlier drive at `e170630c` read 39.5, falling below 30
  for most of its second half, for reasons not established.
- **The fresh review** (an agent that wrote none of it, read `f3656fd2..HEAD`'s code): one
  Important, fixed test-first: a van limping at 15 km/h could never bring Mission 1's man out, so
  the van limps at 20 km/h (the author's choice; `test_van_health` V4). One of its minors fixed
  because the films show it: Lily jogs to the van in the ending at her pace (`test_lily_walk` L5).
  **Deferred minors** (not fixed):
  - One player per cue: the HUD's cues share one player, so the checkpoint cue is cut by the
    objective chime at each of Mission 1's stops and the caught sting by a retry's chime; the
    handgun's two shot players alternate, so each shot cuts the last and `max_polyphony` never
    applies; `test_more_sounds` counts plays and cannot hear it.
  - The objective chime plays over the title screen (at launch and on return to it).
  - `test_lily_walk` L3's bounds (x0.7 to x1.45) are `lily.gd`'s own clamp, so that part cannot
    fail; it misses the walk asked past x1.45 (feet slide a little near 0.8 m/s).
  - The hangar's armed men run in straight lines when they hunt and can pass through the new
    wreck and drums; L2 checks their patrol walks only.
  - `tools/captures/film_mission_two.gd` calls the container yard's removed keypad methods (stale
    since C73; not run).
  - In `app/first_drive.gd`, `_take_down`'s doc comment sits above `_sound_at`.
  - The van's health shows only in the view behind the van, not in the driver's seat.
- **Checked:** the full suite at `e170630c`: "ALL CHECKS: 0 not as they should be", 182 runs,
  3,253 of 3,253 checks (`logs/a10/final/suite/`); the playthrough reached the title screen (511
  lines, no STUCK; `logs/a10/final/playthrough/`).
- **Next:** the export, then the author's play of it, then the films.

**Continued 2026-12-19: the play screen trimmed, the van's health, the roads clear (C88).**

- **What** (the author, watching the game in a window: "remove these" of the objective's line
  and its distance; "add vehicle health as well with health icon"; "make sure map works
  correctly"; "make sure there are no trees on the road where van is suppose to be driven"; the
  help line's "every control"; then "go ahead with that design. make sure to add icons"):
  route hints gone from under the objectives, each title naming where to go (Mission 1 by its
  stop); instructions kept; the distance beside the objective gone; the Esc line reworded; the
  van's health (100; 4 a m/s of impact above 2; limps at 20 km/h at 0 since C89; recovered,
  mended) shown beside its speed with a red heart, the heart by Ethan's bar too; the hill
  road's one branch on the asphalt moved back; the map checked in a window at four places.
- **Files:** `driving_hud.gd`, `health_icon.gd` (new), `drive_lessons.gd`, `freight_van.gd`,
  `first_drive.gd` (app: the van's health to the readout), the three missions' objectives,
  `ghat_dressing.gd` (the branch), `forest_floor.gd` and `roadside_forest.gd` (records the tree
  scan reads), `test_van_health.gd` and `test_trees_off_roads.gd` (new), `test_guidance.gd` (G10),
  `playthrough.gd` (Mission 1's titles), `tools/captures/capture_map_check.gd` and
  `measure_frame_rate.gd` (new).
- **Checked:** `test_van_health` 5/5, `test_trees_off_roads` 2/2, `test_guidance` 12/12,
  `test_roadside` 4/4; full suite: at `e170630c` with the evening's fixes, "ALL CHECKS: 0 not as they
  should be" (`logs/a10/final/suite/`; the first run, at `c4bb8b56`, failed `test_moments_dark` 7/8); the playthrough reached the title screen (511
  lines, no STUCK; `logs/a10/hud/playthrough/`).
- **The frame rate:** the battery run (`logs/a10/framerate/battery/`) read 9.4 FPS on the loop
  road and 10.8-12.5 parked at the airfield, Low Power Mode off, the Mac warm and the window
  possibly behind the terminal. The run on power waits for the charger and an idle Mac.
- **Unverified:** how the van's health row and the heart look to the author. The window capture
  (`logs/a10/hud/map/map_2.png`, bottom right) shows the row with its first icon, a van with a red
  cross, which could read as an ambulance; the author chose a heart instead.

**Continued 2026-12-19: livelier places (C87).**

- **What** (the author: "make the locations more lively, add lot of props ... download already
  existing old abondanded places or oil rig places"; "i dont like airfield and the hanger
  office"; "its on now, go ahead"): the airfield's east corner gone derelict and unlit (an older
  hangar built in code, panels gone, a door leaf hanging and one fallen; a fuel farm in a concrete
  kerb; trailers, a shed, gas bottles, a burn barrel, oil drums); a P.166's wreck in the charter's
  hangar; the hangar office furnished; a semi-submersible rig moored in the harbour, lit as an
  obstruction by emission; a propane tank, drums and a car trailer at the depot by Maya's car; a
  bench, a coin-operated viewer and an information board at the viewpoint.
- **Files:** `tools/art/convert_lively_places.py` (new; rerun it from the root with Blender, then
  Godot's import, then `configure_imports.py` on the new folders only); thirteen model folders in
  `game/features/environments/harbour_flats/art/`; `airfield_dressing.gd` and `moored_rig.gd`
  (new, built by `airfield.gd` and `harbour_flats.gd`); `industrial_loop/depot_dressing.gd` (new,
  built by `industrial_loop.gd`); `ghat_dressing.gd` (the viewpoint); `game/shared/components/
  prop_placer.gd` (new); `front_menu.gd` (credits); `test_lively_places.gd` (new, in the full run);
  `test_menus.gd` (the new makers); ASSETS, the harbour's ATTRIBUTION, C87, GDD F4.7, TEST-REPORT,
  CHANGE-BRIEF's revision; the design with its as-built notes
  (`docs/superpowers/specs/2026-12-19-lively-places-design.md`).
- **Correction to the entry below:** the rig in the game is Benkos's semi-submersible ("Oil Rig -
  Low Poly", CC BY 4.0); Ghosttisti's fixed platform (497k faces) was downloaded but not used.
- **Checked:** `test_lively_places` 8/8 (red first 0/6, then L7-L8 red at 6/8); `test_menus` 20/20
  (red 19/20 first); 37 nearby suites, the light budget among them; the four tools checks 0
  failures; full suite (`SCRATCH=<scratch>/suite_clones_places LOG_DIR=logs/a10/places/suite
  scripts/run-all-tests.sh --workers 3`): "ALL CHECKS: 0 not as they should be", 184 logs, 180 of 180 suites, 3,245 of 3,245 checks (`logs/a10/places/suite2/`); the playthrough reached the title screen (511 lines, no STUCK; `logs/a10/places/playthrough/`).
- **Unverified:** how the places look: a headless run draws nothing. The contact sheet of the
  models is `logs/a10/places/stills/contact_sheet.png`; the placed corner, office, rig, depot and
  viewpoint want the author's look in a window (with the author's OK), or in the films. The rig
  cannot be seen from the viewpoint (the world is drawn to 350 m). No sounds were added.
- **Next, in the author's order:** the frame rate (a windowed run, the author's OK first), the
  export, the author's play of it, the films.

**Continued 2026-12-19: Lily's walk rigged again (C86), and the places' downloads.**

- **Lily** (the author: "i want to do rig animation for lily walk"; "lets do option A"; "downloaded
  sad walk, use it"): her Rocketbox body, exported in its T-pose
  (`source_assets/mixamo/lily/lily_for_mixamo.fbx`), rigged by Mixamo's auto-rigger on the
  author's account, with Sad Idle, Sad Walk and Jogging; built by `convert_mixamo.py -- lily`.
  `lily.gd` walks her up to 0.78 m/s and jogs her above; `epilogue_drive.gd`'s Seated folds her
  Mixamo legs. Commits `402efe1d` (test, red first 0/4), `c2f7f630` (model and code).
- **Checked:** `test_lily_walk` 4/4; every Lily suite and the menus pass; full suite
  (`SCRATCH=<scratch>/suite_clones_lily LOG_DIR=logs/a10/lily/suite scripts/run-all-tests.sh
  --workers 3`): "ALL CHECKS: 0 not as they should be", 183 logs, 3,237 of 3,237 checks. A
  Blender still of her walk and jog is in `logs/a10/lily/stills/`; the author's look is open.
- **The places** (the author: "make the locations more lively, add lot of props ... download
  already existing old abondanded places or oil rig places"; "i dont like airfield and the hanger
  office"): twelve models downloaded through Blender MCP, raw, outside Git, ten in
  `source_assets/sketchfab/` (all CC BY: Ghosttisti's offshore oil rig platform, robertmasiboda's
  Piaggio P-166 wreck, ixMkc1's rusted storage tank and chemical tanks, commonspence's propane
  tank, SAWlauncher's site trailer, vitaliikohut.2's rusty car trailer, donnichols' worn shed,
  ittoKubashi7's rusted pipes, step's gas bottles) and three in `source_assets/polyhaven/` (CC0:
  Barrel 01, Barrel 03, Barrel Stove). Next: convert them, dress the airfield, the hangar office,
  the depot and the viewpoint, credit and test them.

**Continued 2026-12-19: the two small fixes, and the author's notes.**

- **The windsock** (the author: "alright fix them first"): moved to 85 m south of the runway's
  centreline, outside the PC-12's object-free area (500 ft wide; AC 150/5300-13B Chg 1, Tables 6-1
  and G-3; AC 150/5340-30J 6.6.3.1; both circulars downloaded and read, cited in `airfield.gd`);
  `test_made_props` P8 (`cc34c63e`, `6893f50a`).
- **The container yard's keypad** keys nothing: its keying, unreachable since C73, and its beep
  taken out; the pedestal, the stop line and the gate's free-exit loop kept; `test_container_yard`
  C3, `test_more_sounds` M5 (`6c91904d`, `91514599`).
- **Checked:** the full suite (`SCRATCH=<scratch>/suite_clones_fixes LOG_DIR=logs/a10/fixes/suite
  scripts/run-all-tests.sh --workers 3`): "ALL CHECKS: 0 not as they should be", 182 logs, 3,233
  of 3,233 checks; the playthrough reached the title screen (`logs/a10/fixes/playthrough/`).
- **The author's notes** are in TEST-REPORT ("Author's checks and observations"), as written, less
  the two limitations fixed today. The check rows record "i played and its done"; the exported
  build's play waits for the final export. SUBMISSION's known limitations: the two fixed gaps are
  gone, and the author's line on no external playtest is added.
- **Left as found (deferred):** the yard's swap, bay and dark-van door code, and
  `test_container_yard`'s swap and reload checks (not run), unused since C73 as the keypad was;
  `tools/captures/film_mission_two.gd` follows the pre-C73 Mission 2 and no longer runs as written.
  For later runs: `scripts/run-all-tests.sh` stops if `../blackridge-test-clones` is left from an
  earlier run, so pass `SCRATCH`.
- **Next:** Lily's rigged walk (Mixamo, on the author's login; her body for upload is
  `source_assets/mixamo/lily/lily_for_mixamo.fbx`), then the airfield, the hangar office, the depot
  and the viewpoint dressed (the author: "make it more lively"), then the frame rate, the export
  and the films.

**Continued 2026-12-19: the author's writing is in.**

- `FRICTIONAL.md`: the author's reflection, "What I learned from iterative supervision", pasted
  verbatim (`4671c1dd`).
- `SOURCES.md`: the author's labor-separation disclosure and the five capacities, with the fixes the
  author approved (`21be1f55`).
- `SUBMISSION.md`: Assignment 10's form (Assignment 9's stays at tag `a9`), with the author's own
  "Summary of my work" pasted verbatim, as the author wants it. The author says its claims are true,
  including listening to the sounds and reviewing the guards in play ("they are true, i did all
  those and you dont know"). TEST-REPORT's HUMAN CHECK rows wait for the author's notes.
- **Still to fill in `SUBMISSION.md`:** the films' revision, links and SHA-256s; the exported
  build's play note; the author's own known limitations. The tag's SHA goes in the Canvas note.
- **Next:** the two small fixes and Lily's rigged walk; then the export, the author's play of it,
  the films, the pull request and the tag `a10`.

**Continued 2026-12-19: FRICTIONAL.md's record of iterations, and Lily's walk.**

- **FRICTIONAL.md** (the author: "i also feel like you havent been updating fractional.md with our
  decisions. so maybe you should write fractional.md like we had lot of iterations and kept
  iterating it based on looks. take my approval first"; on the draft: "its fine keep it out"): a
  section, "Iterations on how it looks, sounds and feels", recorded by Claude Code from the record,
  facts only, retrospective. It holds 287 rounds from 2026-10-30 to 2026-12-19 in six dated
  entries, by subject. Four read-only searches gathered them from the prompt log, the decisions,
  HANDOFF and the commit messages. Every quote (178) was checked word for word against the
  committed record, and every commit cited (121) exists. The rounds kept only in the local stash
  of 2026-12-08 (Lily's walk, #475 to #482) are left out at the author's word. The course audit
  after it: no findings.
- **Lily's walk** (the author: "i want to do rig animation for lily walk at the end before video
  because i am not satisfied with lily walk animation"): a rigged walk animation for Lily, made at
  the end, before the films, with the two small fixes (the windsock's site, the yard's keypad).
  After them: the full suite, the playthrough, the export made again with its SHA-256 and the
  records that name it, the author's play of the exported build, then the films.

**Continued 2026-12-19: the sound effects credited to the author, and FRICTIONAL.md.**

- **The credits** (the author: "make sure the sound effects are credited to me"): the game's
  credits screen (SOUND, `front_menu.gd`) now says Narasimha Reddy Valam generated the 97 sound
  effects with ElevenLabs, and no longer says every other sound was made in code, untrue since
  C85. `test_menus` pins both (red first, 19/20, `logs/a10/credits/red/`; then 20/20, and
  `test_mouse_menus` 5/5, `logs/a10/credits/green/`). `game/features/audio/ATTRIBUTION.md` (new)
  credits them beside the files; README, SOURCES, GDD (A15.1, A15.5), `docs/AUDIO.md` and ASSETS
  use the same wording: the author generated them on their own paid plan and credits, Claude Code
  wrote the prompts and the script.
- **Full suite after it:** `LOG_DIR=logs/a10/credits/suite scripts/run-all-tests.sh --workers 3`:
  "ALL CHECKS: 0 not as they should be"; 3,231 of 3,231 checks; every tools and teaching check as
  it should be.
- **The export is now behind the game** (the credits text changed): it is made again, with its
  SHA-256 and the records that name it, after the two small fixes, before the films.
- **FRICTIONAL.md:** the author's final-project entries and the five capacities (`e5207541`), then
  the fixes the author approved (`ec07df21`). The course's audit: every row filled, 6 entries
  marked retrospective, no findings; all 60 cited commits exist.
- **Waiting on the author:** the FRICTIONAL section of look-driven iterations (proposed, not yet
  approved); SOURCES' labor-separation disclosure; SUBMISSION's summary (`SUBMISSION.md` holds
  Assignment 10's form, uncommitted); the frame-rate run; the play checks.

**Continued 2026-12-19: the author's answers, and the writing opened for the author.**

- **The generated sounds' licence is settled.** The author: "i used elevan labs paid plan".
  `ASSETS.md` section 1 now says so and cites ElevenLabs' help centre (paid plans include a
  commercial licence; sound effects made on one need no credit). `SOURCES.md` (its ElevenLabs row
  now counts 97 sounds; the author's decisions run to C85), `GDD.md` (A15.4 and section 18; S16.5
  now reads 178 of 178) and `docs/AUDIO.md` match.
- **The two small gaps are fixed as the last step before the films** (the author: "fix them. do
  this as last step before film"): the windsock, which may stand inside a real runway's
  object-free area, and the container yard's keypad, which no mission uses. Until then they stay in
  `SUBMISSION.md`'s known limitations. After the fix: the full suite, the playthrough, a new
  export and its SHA-256, and every record that names the old one.
- **The writing comes first** (the author: "lets finish the documentation first"):
  `FRICTIONAL.md`, `SOURCES.md`'s labor-separation disclosure and `SUBMISSION.md`'s summary, in
  the author's words. `SUBMISSION.md` now holds Assignment 10's form with the facts filled in
  (Assignment 9's stays at tag `a9`); it is committed once the author has written their part. The
  skeleton for `FRICTIONAL.md` is `FRICTIONAL.final-project-skeleton.md` in the session's scratch
  folder.
- **Checked:** `python3 -I tools/tests/check_first_drive_art.py` 0 failures; `check_names.py` 2,792
  files, 0 failures; `check_sound_loops.py` 0 failures; `check_assets.py` 1,066 assets, 0 failures.
  No game file changed, so the suite was not rerun.
- **Still open:** the frame rate on power and on battery (a windowed run, with the author's OK);
  the author's play checks; the films; the pull request; the tag, `a10` (the author, 2026-12-18
  night: "no then just let it be a10").

**Continued 2026-12-18, night: the rehearsal clean clone, at the author's word ("okay start the
rehearsal clone now").**

- `develop` as pushed (`290145a`), cloned from GitHub with a sparse checkout of `game/`, `scripts/`,
  `tools/` and `teach/` (the script: `rehearsal.sh` in the session's scratch folder; its steps are
  in `logs/a10/rehearsal/REHEARSAL.txt`).
- **Results:** imports exit 0 (game, `teach/solution`, `teach/starter`); `git status --short`
  empty; the main scene 120 frames, exit 0, no error lines; the full suite inside the clone 178 of
  178, 3,231 of 3,231 checks, every tools and teaching check as it should be.
- **The next run may rely on:** what is on GitHub rebuilding by itself. The final clone of `a10`
  is still to run after the tag.

**Continued 2026-12-18, night: 57 more sound effects (C85), at the author's word ("add another
50-60 more sound effects. make sure they are nice and professional"; "do till our credits are over,
how many ever we get do them").**

- **Generated:** all 57, in one run of `python3 -I tools/make_sounds_elevenlabs.py --new`. The
  credits held. Every prompt and where each sound plays are in `docs/AUDIO.md`. `ASSETS.md` credits
  the author with generating them, and says the prompts and the script are Claude Code's.
- **Wired:**
  - **The gun and the fight:** `handgun.gd` (the M16's shots, casings, impacts, empty click),
    `rifle_carry.gd` (reload frames 14, 47, 65), `armed_guard.gd` (a body falling),
    `first_drive.gd` (the takedown).
  - **The menus and the play screen:** `front_menu.gd` and `driving_hud.gd`. The app cues the
    checkpoint, the mission complete and every failure.
  - **The van and the traffic:** `freight_van.gd` gains the signals `gear_changed`,
    `cabin_light_switched` and `engine_stopped`, which `driving_audio.gd` plays, along with the
    rear doors. `game/shared/components/road_sound.gd` sits on the oncoming van and the SUVs.
  - **The places:** placed with `PlaceSound` in `waterfront.gd`, `airfield.gd` (with Maya's code's
    beeps and the gates' motors), `industrial_loop.gd`, `ghat_dressing.gd`, `town_station.gd`,
    `transfer_yard.gd`, `warehouse.gd` and `office_block.gd` (with its fire door and coffee
    machine).
  - **The cutscenes and the ending:** `window_scene.gd`, `crossing_cleanup.gd` and `epilogue.gd`.
    The ending's sounds use the Master bus and are freed at the black.
  - **Stand-ins replaced:** in `container_yard.gd` and `compound.gd`, the gates and the keypad now
    have their own sounds.
- **Tests (real results):** `test_more_sounds` 11/11; `check_sound_loops.py` 0 failures; full suite
  (`LOG_DIR=logs/a10/sounds2/suite scripts/run-all-tests.sh --workers 3`): 178 of 178, 3,231 of
  3,231 checks, "ALL CHECKS: 0 not as they should be"; playthrough to the title screen (its
  transcript moved to `logs/a10/sounds2/playthrough/` and the committed one restored).
- **Export at `3580266`** (`logs/a10/sounds2/export/`): pack 2,326 files, none from tests,
  experiments or previews; `Blackridge.zip` 835.8 MB, SHA-256
  `c2e7471465bcf1a9b39344334a4781850bbcf7c6fb23e7062dccfcdc469d3a72`; the exported app 600 frames
  headless, exit 0, no error lines. Cost scripts (`logs/a10/sounds2/cost/`): a guard's step 0.0074
  ms, effects unmeasurable, the game 1.46 ms. README, TEST-REPORT, PERFORMANCE and CHANGE-BRIEF
  carry them.
- **Unverified:** how any of it sounds (the author listens); the levels in a windowed run.
- **Watch out:** the new loops loop because their `.import` files set `loop_mode=2`. A new loop
  needs the same.

**Continued 2026-12-18, night: Assignment 10's CHANGE-BRIEF.md committed, the frame budget rerun,
GDD.md updated, at the author's word ("the goal is to satisfy all final project requirements").**

- **CHANGE-BRIEF.md** is now Assignment 10's brief: this morning's draft, approved, plus a dated
  revision for C84 and the re-export. It says plainly that it was gathered near the end, with each
  part quoting the commit that shows it came first.
  - CLAUDE.md imports it (`@CHANGE-BRIEF.md`), as the course asks.
  - References to earlier assignments' briefs in CLAUDE.md, README.md, TEST-REPORT.md, SOURCES.md
    and PERFORMANCE.md now point at their tags (`git show a5:` ... `a9:CHANGE-BRIEF.md`).
  - Code comments and older HANDOFF entries that name `CHANGE-BRIEF.md` were left as written: they
    describe their own time, and the new brief points at `a9` for the guards' rules.
- **PERFORMANCE.md and TEST-REPORT.md:** both cost scripts rerun on the final build (`ace0af5`,
  `logs/a10/props/cost/`). A guard's own step takes 0.0073 ms, as at `a9`. The morning's "twice
  `a9`" reading came from a loaded machine and is withdrawn; its numbers are kept.
- **GDD.md:** the made props (F4.6, tested) and the C84 row; the tested label points at the final
  suite.
- **Waiting for the author:**
  - the list of 57 new sound effects (proposed in chat, not started);
  - the play checks, FRICTIONAL.md, the labor-separation note and the submission statements;
  - the films, the PR and the tag `a10`.

**Continued 2026-12-18, night: CLAUDE.md brought to the current game, at the author's word ("make
sure claude.md contains to follow best practices rules"; on the quality report, "i want 100/100
everywhere").**

- **Files changed:** `CLAUDE.md` and `AGENTS.md`.
  - **CLAUDE.md's new sections:** Best practices, a codebase map, the current commands (the full
    suite, the playthrough, the tools checks, Blender, export) and the gotchas found on 2026-12-18.
  - **Updated in CLAUDE.md:** every line reference, re-read from the code. It had pointed at
    Assignment 9's old line numbers and at `test_ambush.gd`, which no longer exists.
  - **AGENTS.md:** three stale lines updated: "repository setup only" became the built game,
    and the M1 became the author's M4.
  - Every rule kept; none loosened.
- **Checked:** every path CLAUDE.md cites exists (48 checked); its line references match the
  code. No game code changed, so no suite was rerun.
- **The next run may rely on:** CLAUDE.md's commands as written.

**Continued 2026-12-18, later in the evening: props and clips made for the game (C84), at the
author's word: "i feel like we just add few more animations, props ourselves in the game. like
small animations, props, lets do ourselves few things and add them so that it will look we did
alot". Of four offered the author picked all four, then "okay proceed"; told the harbour mouth's
lights stood swapped, "yes go ahead".**

- **Design and plan:** `docs/superpowers/specs/2026-12-18-made-props-design.md` and
  `docs/superpowers/plans/2026-12-18-made-props.md` (both corrected where the research and the
  review showed them wrong).
- **Claude Code's calls in building it:** the windsock rebuilt to the FAA's figures before its
  first commit (the framed three-eighths never keyed; the bearing 4.88 m, not the plan's 5.5); the
  buoy's light 8 ft up from the USCG's table (the plan's 3.35 m misread "5x11", which is diameter by
  length); the cone's base 13.875 in and opening 1.25 in from JBC's drawing; the buoy's tower,
  panels, reflector and lantern details, the colours, the floodlights' height and the spot's range
  and angle chosen against the stills; the loop test compares the wrap to the clip's largest step
  (loop wrap makes the plan's check always pass); P6 samples the flash forward, as play runs.
- **What was built, each test first:**
  - `ASSETS.md` section 12: the 60 scripts that build meshes at run time, each with what it
    builds; `tools/tests/check_assets.py` checks each listed script constructs a mesh.
  - The airfield's windsock (`game/features/environments/harbour_flats/art/windsock/`): an FAA
    L-807 size 2 wind cone after AC 150/5345-27F (12 ft sock, 36 in throat, its first
    three-eighths in a frame of three rings, the bearing 16 ft up, floodlights, a red light on
    top), with its clip `game/animations/windsock_fly.tres` (6 s loop: the frame swings with the
    gusts, the free sock flutters to its tail). `airfield.gd` places it where the code-built one
    stood, keeps `windsock`, adds a spot on the sock and a collider on the mast.
  - The channel buoy (`art/channel_buoy/`): a USCG 5x11 lighted buoy, green "3", its light 8 ft
    up, with `game/animations/channel_buoy_ride.tres` (8 s loop: heave, roll, swing; the lens lit
    0.4 s in every 4 s, emission only). `harbour_flats.gd` sets it at (1045, -2.6, 250), inside
    the mouth on its green side.
  - Eight traffic cones (`art/traffic_cone/`): MUTCD 28 in with the two white bands, on JBC's
    base, on three sides of the harbour crane's working area (`waterfront.gd`'s `_cordon`), the
    side behind the base left open for Mission 3's cover.
  - `tools/art/build_harbour_props.py` (Blender, cites its sources), `make_harbour_clips.py`,
    `render_prop_still.py`; `game/tests/test_made_props.gd` (P1-P7) added to `scripts/tests.txt`.
- **Found and fixed on the way:** the harbour mouth's pile beacons stood swapped (red on a
  returning ship's left); swapped to red right returning (P5 failed first). The first full suite
  (`logs/a10/props/suite`, at `69b2c1f`) failed `test_place_machines` K4 (198 lights of 197): the
  buoy's lamp was dropped, its flash emission only, as the rotating beacon's (`ba70557`). The
  branch review (a fresh reviewer, read-only) found a cone 0.85 m from Mission 3's cover
  (`ambush.gd`'s `COVER_AT`): the cordon was opened on that side and P7 now reads the cover, the
  men's walks and the SUVs' swing from `ambush.gd` (`f3656fd`).
- **Tests (real results):** `test_made_props` 7/7; `test_airfield` 5/5; `test_harbour_flats` 8/8;
  `test_place_machines` 5/5. **Full suite at `f3656fd`** (`LOG_DIR=logs/a10/props/suite_final
  scripts/run-all-tests.sh --workers 3`): 177 of 177 suites exit 0, 3,220 of 3,220 checks, no
  `SCRIPT ERROR`, `SHADER ERROR` or `Failed loading resource`; art 0 failures, names 2,674 files 0
  failures, sound loops 0, assets 1,009 assets 0 failures; every teaching check as it should be;
  "ALL CHECKS: 0 not as they should be". **Playthrough** (`LOG_DIR=logs/a10/props/playthrough
  scripts/run-test.sh playthrough.gd 60 2400`): exit 0, "reached the title screen", the bot
  placed behind the crane's base at the cover beat; its one ERROR line ("material is null")
  appears in earlier runs too.
- **Export at `f3656fd`** (`logs/a10/props/export/`): pack 2,210 files, none from tests,
  experiments or previews; `Blackridge.zip` 832.9 MB, SHA-256
  `f45d2871d1e174f763fc10988ac4c9ae427d4ab52f3c4b967d1f8698bbbe90d0`; the exported app ran 600
  frames headless, exit 0, no error lines. README and TEST-REPORT carry the new counts and checksum.
- **The next run may rely on:** `test_made_props` failing if a prop's model, size, clip, loop or
  place changes, or if a cone comes within 2.5 m of the cover; `make_harbour_clips.py` and
  `build_harbour_props.py` regenerating the clips and models exactly (rerun Godot's import after a
  model changes); `check_assets.py` counting 23 made models and 5 made clip libraries.
- **Watch out:** `playthrough.gd` writes its transcript to `logs/a10/playthrough/playthrough.md`
  whatever `LOG_DIR` says, overwriting the committed one; this run's copy was moved to
  `logs/a10/props/playthrough/` and the committed file restored.
- **Unverified:** the author's look at the stills (`logs/a10/props/windsock.png`,
  `windsock_sock.png`, `channel_buoy.png`, `traffic_cone.png`); the props in a windowed run (none
  was made); the windsock's site, which predates this work, may stand inside the runway's
  object-free area. Deferred from the review: no test pins the mast's collider or the buoy having
  none; the sock's joints may open about 7 mm at peak flutter (a 0.04 m overlap would close it);
  `WINDSOCK_TOP` in `airfield.gd` repeats the model's bearing height. Commits on `develop`, not
  pushed.

**Continued 2026-12-18, evening: ASSETS.md, at the author's word: "my professor told we should add
a file which differentiates everything we did vs assets we downloaded online / when i say assets i
mean audio,animations,props etc etc".**

- **Files changed:** `ASSETS.md` (new, at the root), `tools/tests/check_assets.py` (new),
  `scripts/run-all-tests.sh` (runs the new check), `README.md` and `SOURCES.md` (link it),
  `game/features/characters/ATTRIBUTION.md` and `game/features/missions/last_run/art/ATTRIBUTION.md`
  (two missing credits); commits `9105815`, `b4b8135`, `9016d96` on `develop`, not pushed.
- **What ASSETS.md says:** 1,004 asset files in `game/`: 166 made for the game, 40 generated
  (ElevenLabs), 490 downloaded and changed (every character and its motion-captured clips, the
  van, the other vehicles, the weapons, the Sketchfab props, a few derived textures, one shader's
  adapted functions), 308 downloaded as-is (Poly Haven's models, textures and skies, the font,
  one trial shader). No sound was downloaded.
- **Found while writing it:** the booth guard (Rocketbox Security_Female_01) and the ending's
  afternoon sky (Poly Haven) had no entry in their `ATTRIBUTION.md` (now added; the game's
  credits already named both); the first built van and the Honda e cockpit are still in the
  repository but not drawn (`test_cockpit` checks it; ASSETS.md says so); the Rain Puddles V3
  shader in `game/experiments/` is a download (MIT), outside the export; `docs/AUDIO.md` does
  not describe the `intercept/`, `life/` and `last_run/` sounds (ASSETS.md does; AUDIO.md
  unchanged).
- **Tests (real results):** `python3 -I tools/tests/check_assets.py`: seen failing on a removed
  row, a misspelt path, a contradicted origin and a zeroed summary, then `ASSETS RESULT: 1004
  assets checked, 0 failures`; the other tools checks after the change: art 0 failures, names
  2,664 files 0 failures, sound loops 0 failures (`logs/a10/assets/`). No game code changed, so
  the suites were not rerun.
- **The next run may rely on:** `check_assets.py` failing whenever an asset is added to `game/`
  without a row in ASSETS.md; its summary counts are checked, so a new asset also means updating
  the summary table.
- **Unverified:** the authors named for the afternoon sky come from Poly Haven's API, not its
  page; whether each Sketchfab model's page still shows the same licence today was not rechecked.

**Continued 2026-12-18, morning to afternoon: the final project's submission work (Assignment 10),
at the author's word: "make sure everything is fixed and make sure i get full marks", with the
brief pasted in full.**

- **The course's audit tool:** cloned from github.com/nikbearbrown/frictional to
  `~/Desktop/frictional` (outside this repository), identical to its `origin/main` (`ad1df6f`). It is
  a static audit: it reads the folder, never runs it, and reports next steps. Run on this
  repository it first flagged the README's missing headings, no licence, and four FRICTIONAL.md
  rows; now only the FRICTIONAL.md rows remain, and those are the author's to write. Its scan
  stops at 30,000 files (this repository tracks about 35,000, mostly `logs/`), and it reads the
  last 250 commits only.
- **The author's decisions (2026-12-18):** a copyright licence, all rights reserved; the final
  CHANGE-BRIEF.md drafted for review, not committed; FRICTIONAL.md organised by Claude Code and
  written by the author; `develop` pushed.
- **What changed:**
  - **GitHub's `develop` had the author's README commit of Dec 14** (`4d86b3f`, from the other
    account): merged, not overwritten (`e0528c1`), and pushed.
  - **The guards' audit** (the final project's own audit, `game/tests/audit_guard_search.gd`): in
    Mission 2 the patrol guards walked through the warehouse when they searched (634 ticks inside
    it in 5 searches). Rule R8 revised: a guard walks only as far as his body can go
    (`_reachable`, a capsule swept with `cast_motion`); `test_guard_search_clearance` RED 2/3,
    then 3/3; the audit then finds 0 ticks inside anything; Assignment 9's guard tests unchanged
    and passing (`604f100`, `d522923`).
  - **The HUD's weapon card** drew a pistol while Ethan carries the M16 (C68): it draws the rifle
    (`8c31261`, `cb45726`).
  - **`scripts/run-all-tests.sh`** and `scripts/tests.txt`: every documented check in one command,
    the teaching checks included (`04ac2d7`).
  - **LICENSE, GDD.md** (the October GDD's twenty sections, every feature with a status and its
    evidence), **the README's front page** (every section the brief lists), **PERFORMANCE.md**
    (the frame budget against `a6` and `a9`), **SOURCES.md** (the final project's tools and
    contributions), **TEST-REPORT.md** (the final project's evidence table, the inspect-and-revise
    cycles, the pitch ledger).
  - **The export:** the pack listing and the release export with the installed templates
    (`Blackridge.zip`, 832.8 MB, SHA-256 `fb558c4f…f85a`, git-ignored in `builds/`); the exported
    app run headless.
  - **The ElevenLabs MP3 originals left Git** (the brief keeps MP3 files out of GitHub); they stay
    on the author's disk, git-ignored (`0bf96fc`).
  - **Two `.uid` files** the clean clone's import created, committed (`7e27dac`).
- **Tests (real results):**
  - the guards: `test_guard_search_clearance` 3/3 (from 2/3), `test_ai_stealth` 9/9,
    `test_ai_meter` 8/8, `test_ai_structure` 6/6, `test_escape` 12/12, `test_escape_route` 1/1,
    `test_ai_combat` 5/5, `test_takedown` 4/4 (`logs/a10/audit/green`);
  - `test_hud_polish` 3/3 (from 2/3, `logs/a10/hud_rifle/`);
  - the export: pack 2,200 files, none of them tests; release exit 0 with the templates; the
    exported app's headless run exit 0, 600 frames, no script errors (`logs/a10/export/`);
  - the cost scripts: within budget, the guards twice `a9`'s cost (`logs/a10/cost/`);
  - the clean clone (a sparse clone of `04ac2d7` from Git, imported from nothing): 176 of 176
    suites, 3,213 of 3,213 checks, the tools checks passing, each teaching check passing on the
    solution and failing on the starter on assertions only; two `.uid` files found and committed
    (`logs/a10/clean_clone/`, TEST-REPORT.md);
  - the course's audit after the work: only FRICTIONAL.md's rows remain.
- **For the author, before Dec 20 11:59 PM:**
  - **Review and approve the final CHANGE-BRIEF.md**, drafted at
    `/private/tmp/claude-501/-Users-narasimhareddyvalam-Desktop-Blackridge-No-Way-Back/83f12f61-9234-4a52-b2a8-f9b95ec7f6dc/scratchpad/CHANGE-BRIEF.draft.md`;
    once approved it replaces CHANGE-BRIEF.md and CLAUDE.md's "Current change" follows.
  - **Write FRICTIONAL.md's final entries and the five capacities**, from the skeleton at
    `/private/tmp/claude-501/-Users-narasimhareddyvalam-Desktop-Blackridge-No-Way-Back/83f12f61-9234-4a52-b2a8-f9b95ec7f6dc/scratchpad/FRICTIONAL.final-project-skeleton.md`,
    and SOURCES.md's labor-separation disclosure.
  - **The human checks:** play against the guards (stand at the edge of sight, hide, reappear while
    he searches); quit, relaunch and Continue; menus by keyboard; play the exported build; one full
    session from launch to the end.
  - **The two films** (godot-walkthrough, godot-gdd) with the Brutalist workflows, then their
    links, filenames and SHA-256 in the README and SUBMISSION.md (draft at
    `/private/tmp/claude-501/-Users-narasimhareddyvalam-Desktop-Blackridge-No-Way-Back/83f12f61-9234-4a52-b2a8-f9b95ec7f6dc/scratchpad/SUBMISSION.draft.md`).
  - **Then:** a pull request `develop` → `main` for the author to approve, the tag `a10`, a clean
    clone of `a10`, the source ZIP and Canvas.
- **Unverified:**
  - the GPU's frame time, windowed, on power and battery (the pitch's "measured on power and
    battery");
  - the exported app on another Mac (not notarized);
  - how the sounds, the house and the HUD look and sound in play;
  - a full (not sparse) clone of `a10`, which needs about 15 GB free.
- **What the next run may rely on:**
  - every suite green, from this tree and from a clean clone;
  - `scripts/run-all-tests.sh --workers 3` runs every documented check, with its SUMMARY.txt;
  - the course's audit: `~/Desktop/frictional/frictional audit <repo> --out <new folder>`.

**Continued 2026-12-18, night: the ElevenLabs sounds (C80, "ElevenLabs, as you planned"; the
author created the key that night).**

- **What a player hears now:** the van, its doors, the starter, the handbrake, the phone, the
  breathing and the footsteps are real recorded-style sounds generated with ElevenLabs. They
  replace the synthesized placeholders, under the names the game already plays. That is 40 sounds:
  the van's 19, the three new events, and three takes of each of the six footsteps.
  - Each original is kept in `source_assets/audio/elevenlabs/` (1.5 MB).
  - The music and the body's impact were not in the list and are unchanged.
- **Fixed on the way:**
  - **The horn** came back from ElevenLabs as two honks with silence between, so a held horn would
    have pulsed. It was asked for again, once, with a firmer prompt, and is now one unbroken tone.
  - **The steady loops** sagged where they wrap: the wind by 22 dB and the skid by 36 dB, because
    the clip's own fade-out was crossfaded into its fade-in. The engine's firing pulse also
    cancelled itself in the join. `tools/make_sounds_elevenlabs.py` now finishes each steady loop
    in four steps: levelled, cut from the clip's steady middle, its end set in step with its head,
    and an equal-power cross-fade.
  - **Re-running is safe:** the tool asks for no sound twice (`--again` asks again).
  - **The footsteps' second and third takes** are numbered (`step_wet_2.wav`), as game audio
    numbers its variations. The name check allows a take's number only beside its first take.
- **Built** (on `develop`, nothing pushed): the loop check 56885e7, the take rule 67c6768, the
  sounds 374b3ee and their logs 11c990c.
- **Tests (real results):**
  - `tools/tests/check_sound_loops.py` now covers the game's nine loops: no jump at the wrap, no sag
    or hole at the join, and the steady ones hold their level all the way round. Results: RED 7
    failures on the first finish and on the first horn, then 0
    (`logs/a10/sounds/red_loops`, `red_horn`, `green_horn`).
  - `test_sound_states`: 7/7.
  - Full suite with the new sounds: 177 of 177 exit 0, that is 175 Godot tests with no script or
    shader errors, the art check and the name check (`logs/a10/sounds/suites`).
  - Menus after the credits change: `test_menus` 20/20 and `test_mouse_menus` 5/5
    (`logs/a10/sounds/menus`).
- **For the author:**
  - **Listen:** a generated sound isn't final until you say so (`docs/AUDIO.md`). The likeliest to
    want another try are the horn, the phone ring and the breathing.
  - **Licence:** commercial use depends on your ElevenLabs plan. Its terms give the free plan no
    commercial licence and ask it to credit ElevenLabs; the credits now do.
  - **The key** has Sound Effects access only (no User read), so Claude Code can't see your
    remaining credits. Each sound's prompt and length are in `docs/AUDIO.md`.
- **Unverified:** how the sounds sound. Only levels, lengths, seams and the game's wiring were
  measured; nothing was heard.

**Continued 2026-12-17, evening, to 12-18, night (building under C77 and the author's asks
C80-C83): Rework Plan G finished and reviewed, Plan H (the play screen polished), the unused house
and clerk deleted, the naming pass and the top level tidied.** The plan:
`docs/superpowers/plans/2026-12-17-rework-g-finish.md` (its ledger, with every ruling and the final
review's lines:
`.superpowers/sdd/2026-12-17-rework-g-finish/progress.md`). Plan H and the naming pass followed the
author's asks that night directly; their steps are in the commits below.

- **The author's deadline (2026-12-17, night):** everything finished by **December 18 evening
  EST**; the video on the nights of the 18th and 19th; submission **December 20, 11:59 PM**.
  The professor will test the game with AI agents and gave a tool to validate the project (its
  location not given yet), and will check how the files are structured and named.
- **The naming pass. The author asked:** "professor told he will check the way we structure our
  files and name our files. everything should be professional and best practices. for example it
  cant be animation 1, animation 2 etc. it should be run_animation, walk_animation etc".
  - **The rule** (`docs/DEVELOPMENT.md`, Naming): every file under `game/` is lowercase snake_case
    and says what it holds; no vendor IDs, default names or bare numbers; a model's textures are
    `<model>_<surface>_<channel>`; clips are PascalCase verb phrases.
  - **The check:** `python3 tools/tests/check_names.py` reads every file under `game/` and every
    image and clip inside its models. At 0546c1f it found 1,398 failures
    (`logs/a10/naming/red/check_names.log`).
  - **The textures inside the downloaded models:** 371, in 67 models, were named by their vendors
    (`suburban_Material__12163_baseColor.png`, `ethan_Ch33_1001_Diffuse.webp`,
    `patrol_guard_Material_2.webp`). Each is now named for the surface it covers and the channel it
    holds (`suburban_grille_mesh_base_color.png`, `ethan_body_base_color.webp`,
    `patrol_guard_uniform_base_color.webp`), the unclear ones named after looking at them, the
    hemlock's look-alike variants by their measured colour. `tools/art/name_model_images.py` renames
    the image inside each `.glb` (only its JSON chunk changes: geometry, clips and image bytes
    proved identical) and moves the extracted file with `git mv`, so all 371 kept their import
    settings and uids (compared one by one). Its table, `tools/art/model_image_names.json`, keeps
    every source name beside the new one.
  - **The Poly Haven assets:** the 17 with catalog numbers took plain names (`barrel_03` is
    `steel_drum`, `fern_02` `fern`, `concrete_floor_worn_001` `worn_concrete_floor`,
    `security_camera_01` `security_camera`), and the aircon unit's texture sets, the wine labels and
    the home's gravel concrete followed. `tools/assets/name_polyhaven_assets.py` moved them and
    pointed the `.gltf` files and 15 scripts at the new names. The catalog IDs stay in the fetch
    lists and in each `POLYHAVEN.md`, which now has a table of the local names. The gravel concrete
    gained its own `POLYHAVEN.md`.
  - **The deer's clips** were the pack's (`Stand_Idle_02`, `Stand_Eating_01`,
    `Trans_Stand_to_Sprint`, `Trans_TurnL`). They are now `Idle`, `Graze`, `Breathe`,
    `SprintStart`, `TurnLeft` and `TurnRight`, in the model, `deer.gd`, `convert_deer.py` and the
    credits.
  - **The HUD's font** is `barlow_condensed_semibold.ttf`.
  - **Ethan's two quick strafes** (Assignment 7's clips, renamed at the author's word,
    2026-12-18): `RifleStrafe` and `RifleStrafe2` are `RifleQuickStrafeRight` and
    `RifleQuickStrafeLeft`, measured by how his planted feet slide (right at 2.9 m/s, left at
    1.8 m/s). Neither plays in the game; their loop modes in `ethan.glb.import` were kept.
- **What a player gets from the night's earlier work** (Plan G's finish and Plan H):
  - **The ending's home:**
    - the house built for the game (`tools/art/build_family_house.py`), dressed by three shaders
      written for it (painted wood, shingles, windows with a dim room, curtains, blinds and
      screens);
    - the neighbours in their own paint;
    - the walk leads to the porch steps.
  - **The drive Lily was promised:**
    - oncoming traffic (sedans, box trucks, white vans, semis), only once out on the open road,
      easing round parked cars, braking for the van, never into it;
    - farms with a barn and silo built for the game, crop fields, signs and hazy ridges;
    - the van kept to the road; S at a standstill backs it up, so the player can always get
      round;
    - the engine and the music loop, and the music fades at the empty driveway;
    - the letterbox away while driving; Esc shows the pause menu over it.
  - **The sound's wiring:**
    - the outside rain muffled in the cab, opening with the door or a window and on foot;
    - the roof drums inside, and outside the rain drums on the van's roof;
    - on foot the engine comes from the van and fades with distance;
    - the door's latch and clunk, the starter, the handbrake's ratchet;
    - footsteps on what he walks on: even, softer crouched, never doubled.
    - The sounds are ffmpeg placeholders; the ElevenLabs generator is ready.
  - **The play screen (C83):**
    - no lists of keys on the screen: instructions are short sentences in a dark rounded help box
      at the upper left, with key caps, once in a new game when they first matter (B's view,
      Esc's menu, the high beams, the wipers, crouching, the pistol);
    - prompts for what can be done just now (E, T, R when stuck) at the bottom centre;
    - while someone talks, the subtitle takes the objective's place;
    - the pistol's card (its shape and rounds) at the upper right, health in green along the
      map's foot, the escape's meters above the map;
    - the speed as a large number with the gear in a key cap;
    - **a GPS route on the map:** a narrow orange line along the roads (the author: "orange ... as
      wider as the icon ... smooth ... shouldnt be wider than the road on the map"), its length in
      the map's corner and beside the objective;
    - **every menu works by mouse:** BACK buttons on Settings and Credits, the wheel scrolls the
      credits.
  - **The picks:**
    - the controls list (B, crouch, aim, fire, reload);
    - a gravel pull-off at the shelter's first place;
    - Pilot_Male_01 kept;
    - the people at work credited.
- **The top level** (the author, 2026-12-18: "Tidy now, history in tags", then the corrected
  list):
  - `docs/ROADMAP.md` lists what the course wants at the top level, so these stay: the course's
    documents (CHANGE-BRIEF, FRICTIONAL, HANDOFF, PERFORMANCE, SOURCES, SUBMISSION, TEST-REPORT);
    `logs/`, `captures/` and `evidence/`, which those documents cite (HANDOFF cites `logs/` 330
    times); and `youtube/`, the film workflow.
  - `ROADMAP.md`, `fractional.md` (now `docs/DEVELOPMENT_LOG.md`, the roadmap's own §5.1
    plan), `TUNING.md` and `LANGUAGE-NOTES.md` (now `docs/LANGUAGE_NOTES.md`) moved into `docs/`
    unchanged, with every link updated. No relative link in the repository's documents is broken.
  - `pitch/` and `prompts/` left `develop`; tags `a8` and `a5` keep them.
  - The README's folder map shows the real layout. The top level went from 27 entries to 21.
  - Left as written on purpose: HANDOFF's dated entries, `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`,
    the tests' comments that name `TUNING.md`, and CHANGE-BRIEF §3 and §6.
- **Deleted at the author's word:**
  - the unused house (strielecki's `family_house.glb` and its six textures) and the clerk avatar
    (0546c1f);
  - the crane's orphaned `harbour_crane_Crane_Spreader_4K_emissive.webp` and the empty
    `game/app/.gitkeep` (064125b).
- **Built** (on `develop`; nothing pushed):
  - Plan G's last task and final review: 5dd994a, 03dcbf2 and dd1f01b.
  - Plan H, the play screen:
    - C83 recorded: a1be774;
    - step 1, the instructions: 7db88ff and b0ae3e0;
    - step 2, the GPS route: 8ae9c53 and 66290b7;
    - step 3, clickable menus: 498f63a and 997bbb6.
  - The house and clerk: b20ea03 and 0546c1f.
  - The naming pass:
    - the check: 1881794;
    - tests following the renames: 749b02e, 0831df3 and 6fd7988;
    - the models' textures: 49f820a;
    - Poly Haven and the font: 9c04055;
    - the deer: c4dd969;
    - Ethan: 0815200;
    - the leftovers: 064125b;
    - `docs/DEVELOPMENT.md`: 2f3b9d1;
    - three tests' `.uid` files: 5091991;
    - the case-only renames, which macOS's case-blind file system had kept out of Git: ca84874.
  - The top level: 24d7f6e.
- **Tests (real results):**
  - **Full suite before the naming pass**, at 997bbb6: 176 of 176 exit 0
    (`logs/a10/polish/suites`). The playthrough reached the title.
  - **Full suite on the renamed tree** (clones of the working tree on 0546c1f, taken before the
    rifle rename and the leftovers): 175 Godot tests, the art check and the name check, 177 of 177
    exit 0, no script or shader errors (`logs/a10/naming/suites`). The playthrough reached the
    title screen (`logs/a10/naming/playthrough`).
  - **Final full suite at 24d7f6e** (the later commits change only `logs/` and `HANDOFF.md`): 177
    of 177 exit 0. That is 175 Godot tests with no script or shader errors, the art check at 0
    failures, and the name check at 0 failures over 2,636 files (`logs/a10/naming/final`).
  - **The clean-clone check** (`docs/ROADMAP.md` §4: "a clean clone ... imports and passes every
    check"): `game/`, `tools/` and `scripts/` exported from 57df14d with `git archive` (tracked
    files only, no Godot cache), imported by Godot from nothing (exit 0), then every suite run from
    that copy: 177 of 177 exit 0, no script or shader errors (`logs/a10/naming/clean`).
  - **RED, then GREEN:**
    - `check_names` 1,398 failures at 0546c1f, then 0 failures over 2,632 files;
    - `test_deer` 5/6, then 6/6;
    - `check_first_drive_art` 1 failure, then 0.
    - Logs: `logs/a10/naming/red*` and `green*`.
  - **Proved, not assumed:**
    - every renamed model differs only in its image (and, for the deer and Ethan, clip) names, with
      geometry and image bytes identical;
    - all 371 moved textures kept their import settings and uids after Godot's import.
- **For the author:**
  - **The final project's `SUBMISSION.md`** is still Assignment 9's text. Your roadmap says the
    final project's `SUBMISSION.md` and `TEST-REPORT.md` start fresh at the root. The submission
    text is yours to write; Claude Code can draft the test report's final section if you say so.
  - **The professor's validation tool:** tell Claude Code where it is, and whether the game runs
    from the project or an exported app, so it can be run before the 18th evening.
  - **ElevenLabs:** put the key in `~/.elevenlabs_key`
    (`! pbpaste > ~/.elevenlabs_key && chmod 600 ~/.elevenlabs_key`).
    - Then `python3 tools/make_sounds_elevenlabs.py` generates 40 sounds; every prompt is in
      `docs/AUDIO.md`.
    - Then import, run `test_sound_states`, and listen.
  - **Looks:**
    - the house, the drive's farms and traffic, and the HUD (help box, weapon card, route) in play;
    - the pull-off (unseen, because the crossing is dark).
  - **Kept as built** (say if they should change):
    - Ethan's `RifleIdleA` and `RifleIdleB`, Assignment 7's two alternating rifle idles in
      `game/animations/ethan_rifle.tres`. They are lettered, not numbered.
    - `game/experiments/`, Assignment 5's trials, which `test_materials` still reads.
- **Unverified:**
  - GPU frame time on the M4 with the drive's traffic, farms and 2.5 km view (no priced run);
  - the sound mix by ear (the sounds are placeholders);
  - how the route looks across the harbour flats (outside the baked map image);
  - the AI agents' own way of playing;
  - no windowed look since the renames. Only names changed, and the bytes were proved identical;
  - the converters and the Poly Haven fetcher with the new names were not re-run
    (`convert_deer.py`, `convert_mixamo.py`, `build_red_alder.py`, a fresh fetch). Both naming
    tools skip what is already named, and `check_names` would catch a slip.
- **What the next run may rely on:**
  - every suite green at 24d7f6e, from the working copy and from a clean export; the playthrough
    reaching the title;
  - `python3 tools/tests/check_names.py` at 0 failures; run it after adding any asset;
  - for a downloaded model, run `python3 tools/art/name_model_images.py` (add its rows to
    `tools/art/model_image_names.json`); for a Poly Haven fetch, run
    `python3 tools/assets/name_polyhaven_assets.py`. Then run
    `Godot --headless --path game --import`;
  - `tools/tests/show_home.gd`, `show_drive.gd` and `show_hud.gd` for windowed looks (each with
    `--always-on-top`, or macOS stops redrawing a hidden window).

**Continued 2026-12-17, midday to afternoon (building under C77, and the author's own asks): Plan E
part 6, Mission 1's hit replayed by the shelter camera (C79), and part 7, the deer on the hill
road.** The plans: `docs/superpowers/plans/2026-12-17-rework-e6-hit-replay.md` (task 4 is the
shelter's move) and `docs/superpowers/plans/2026-12-17-rework-e7-the-deer.md`.

- **The replay. The author asked:** "it should be seen from the van first and then ... a cctv camera
  shot or something like that kind of giving a hint to user someone recorded it", then picked "go
  with A, the replay".
  - **What a player gets:**
    - The hit from the van, as before.
    - As the van comes to rest, the bus shelter's solar camera replays the last seconds as night
      CCTV footage, about 4 s:
      - black and white and grainy, with "CAM 04 HILL RD / BUS SHELTER", a blinking "• REC" and
        "THU 23:52:0x" (canon's clock: the impact at 23:52:07);
      - the van coming down the hill road at the camera, lights full on;
      - the man stepping onto the crossing in its beams;
      - the impact;
      - the van coming on and passing beneath the camera. That frame holds a moment and fades.
    - Then Ethan's shock, then "DRIVE.".
    - E skips the footage after its first 1.5 s. It plays once, never on continuing from the hit's
      checkpoint.
  - **The shelter moved past the crossing.** On seeing the first footage, the author chose "Move
    the shelter past the crossing". In that footage the camera stood behind the van, whose body hid
    the impact, and the last 2 s went nearly black.
    - It now stands 10 m past the crossing, the way the van comes down, so the camera faces the
      oncoming van.
    - Its first place stays a clearing, so the forest's trees (and the man's fall and the oncoming
      van's hiding, which depend on them) are unchanged. The BUS STOP flag moved with it.
    - The footage now ends as the van reaches the camera (the van stops out of its view).
    - Mission 2's poster ending stops at the new place.
  - **Built:**
    - 9ce3c56 (the tape) and d08e8a9 (the shot), with re-pins c4177fc (`test_shock_pins` PIN4),
      e6ab952 (`test_shock_state`) and 30613b4 (`test_collision`'s sight after the hit);
    - C79 a771f1f; logs 85d9f9c;
    - fix pass 9d3da9d (logs e3dde44);
    - the window tools 7df1ac8 (`tools/tests/show_replay.gd`, `show_deer.gd`);
    - the shelter's move: fb7f9c7 (the tests, with the reason) and e7ea4bc (the game and the
      docs);
    - the forest's two pins re-pinned for it, 22c4c59 (`test_roadside_trees` T8) and 9f5811b
      (`test_harbour_flats` H8): its new place leaves out the 2 trees standing on it;
    - logs aef8eeb;
    - the move's own final review: fix pass e9a8b35, R4's tolerance eb1b316, logs c036866.
  - **Tests:** `test_hit_replay` 15/15 (R1-R15); `test_cleanup_glass` 1/1 (new).
  - **The final review** (a fresh Opus reviewer): one critical, two important and three raised.
    All were fixed, each seen failing first:
    - the camera looked along its own roof;
    - the stamp read the dash clock;
    - a duplicate "BR 048" label;
    - the stop lamps lit through the approach;
    - E skipping the footage at once;
    - a recording that never ended after Continue.
  - **The move's own final review** (a fresh Opus reviewer, on 7df1ac8..9f5811b): "with fixes".
    It found no critical problem, four important ones and four minor ones. The move itself is
    sound: the forest is untouched outside the new plot, Mission 2 follows the shelter, and the
    thrown man never touches it at 20-70 km/h. Fixed, each seen failing first:
    - R14 passed only because 40 km/h landed on the camera's frames. `reaches()` now gives the
      first camera frame with the van at the camera, and R15 checks it.
    - R13 measured the man inside the van's box collider. It now checks the camera's last frame
      before the impact.
    - The cleanup's through-glass shot was hidden by the shelter's posts or its timetable at some
      hits. Its eye is now the nearest place behind the glass with a clear view (`_glass_eye()`).
      `test_cleanup_glass` G1 checks 27 places, 4-36 m past the crossing.
    - R12's braking check had been dropped on a false premise. It is restored.
    - The held frame's wheels kept turning. It now holds still.
    - R4's 1 mm failed at 39 km/h; it is now 1 cm, as the man's bodies.
    - Wording: C79 had misread C38's "uphill side", which is the side of the road.
- **The deer.** The author asked: "get a realistic animated one (I'd need to use your Blender) - do
  it for me".
  - A white-tailed doe, "Realistic Animated Doe 3D Model" by WildMesh 3D (Sketchfab, CC BY 4.0).
    - She is credited in the game's credits and in `characters/ATTRIBUTION.md`.
    - She was converted in Blender by `tools/art/convert_deer.py`: 0.90 m at the withers, 12 of
      her 55 clips.
  - In stage 0 she grazes on the right verge at road index 54, on the flat straight 58 m past the
    deer-crossing sign.
    - As the van's lights come on her, she walks into its lane, freezes, then bounds left across
      the road into the trees.
    - She moves by her clips' own root motion and never touches the van, at a crawl or at top
      speed (K3-K5).
    - Once per load; none from stage 1 on.
  - **Built:** 41ec01f, logs 895945b; fix pass 29eff3c. **Tests:** `test_deer` 6/6.
  - **The final review:** "not ready as committed". The critical finding: in play she was drawn
    upside down under the road. That is fixed, with the important finding (the hooves check could
    never fail) and two raised minors (idle per-frame work; vanishing in plain sight).
- **Runs at e9a8b35, the fix pass** (exact commands, real results):
  - `LOG_DIR=logs/a10/replay/fix2/green_final scripts/run-test.sh test_hit_replay.gd 60 700` at
    eb1b316 → HIT REPLAY RESULT: 15/15 passed. It also passes at 42 and 38 km/h in clones
    (`logs/a10/replay/fix2/kmh42`, `kmh38`).
  - `LOG_DIR=logs/a10/replay/fix2/green scripts/run-test.sh test_cleanup_glass.gd 60 700` →
    CLEANUP GLASS RESULT: 1/1 passed (RED first: 60 blocked views, `fix2/red`).
  - Neighbours (`logs/a10/replay/fix2/near`): all 21 pass.
  - `bash logs/a10/replay/fix2/suites/run_suites.sh <scratch>` at e9a8b35 → 168 runs, all exit 0
    with 0 failures, no script or shader errors; the art and sound checks 0 failures.
  - The playthrough (`logs/a10/replay/fix2/playthrough`) reached the title screen.
- **Runs at e7ea4bc** (exact commands, real results):
  - `LOG_DIR=logs/a10/replay/move/green_end scripts/run-test.sh test_hit_replay.gd 60 700` → HIT
    REPLAY RESULT: 14/14 passed. With the shelter in its first place it fails R5, R13 and R14
    (`logs/a10/replay/move/red_place`, 11/14).
  - Neighbours (`logs/a10/replay/move/near`, `near2`):
    - first_drive_regression 64/64; first_drive_integration 0 failures;
    - mission_two 61/61, collision 44/44, ghat_road 33/33, save_rules 29/29, menus 20/20, shed_kit
      17/17, crossing 12/12, hit_speeds 12/12, chase 11/11, drive_camera 9/9, cleanup 8/8, opening
      7/7, deer 6/6, getaway 5/5, roadside 4/4;
    - poster_end, last_run, hit_cut, bay_two_end, quit_mid_cutscene, shock_pins and shock_state
      3/3 each.
  - `bash logs/a10/replay/move/suites/run_suites.sh <scratch>` at e7ea4bc → 167 runs, 165 green.
    Two forest pins failed, `test_roadside_trees` T8 and `test_harbour_flats` H8 (11477 trees
    against 11479):
    - the shelter's new place leaves out the 2 trees standing on it;
    - every other collider was compared one by one and kept its x, y, z and radius
      (`logs/a10/replay/move/repin/colliders_compared.txt`);
    - both were re-pinned (22c4c59, 9f5811b) and pass 8/8 (`logs/a10/replay/move/repin`).
  - `bash logs/a10/replay/move/suites2/run_suites.sh <scratch>` at 9f5811b → 167 runs, all exit 0
    with 0 failures, no script or shader errors; the art and sound checks 0 failures.
  - `LOG_DIR=logs/a10/replay/move/playthrough scripts/run-test.sh playthrough.gd 60 2400` →
    PLAYTHROUGH RESULT: reached the title screen. The footage ran 4.1 s at 01:47, and the poster
    was read at the new bus stop at 06:50.
- **Looked at in a window** (Movie Maker, `tools/tests/show_replay.gd`, 40 km/h):
  - The man stands lit at the crossing's edge in the oncoming glare, then walks into the van's
    beams.
  - His silhouette meets the van's front and is gone in the glare.
  - The van comes on, its beams on the wet road and its cracked windshield seen from above, and
    passes beneath the camera; the frame fades.
  - The deer, from the cab (`show_deer.gd`): she steps into the beams upright and bounds left
    across.
- **For the author:**
  - **Look at the footage:** re-record it with the usage in `tools/tests/show_replay.gd`'s header.
    The impact is lit only by the van's own lights, as night CCTV without an infrared lamp would see
    it. A clearer impact would need an infrared lamp on the camera during the footage, which is a
    new light and needs your OK.
  - **The deer's species:** the Cascades' roadside deer is the black-tailed deer; she is a
    white-tail (her raised white tail shows it). Your call.
  - **The pause menu's controls list** still lacks B, crouch, fire, aim and reload.
  - **Blender** was left open with an unsaved scene (the doe's import); close it without saving.
  - **The opening's "empty_shelter" shot** ("out of the empty shelter at the road") has always been
    framed from the crossing's kerb, never from inside the shelter. Framed from the shelter's new
    place, it would show the CCTV's own view before the hit. Your call; unchanged.
  - **The shelter's first place** is left as a bare 10 × 10 m patch with no trees, kept so the
    forest stays as it was. It sits in the background of the CCTV footage (about 30° off its axis),
    the opening's "crossing" shot (about 11°) and the cleanup's "rise" (about 28°). It could be
    dressed, for example as a gravel pull-off. Your look.
  - Every ruling and deferred minor is in the E6 and E7 ledgers (`.superpowers/sdd/`).
- **Deferred minors:**
  - **E6:**
    - only the tape's actors step at 15 fps, while the rain and grain run at the render rate;
    - the shock cuts in hard after the footage's fade;
    - `PHYSICS_FPS` is fixed at 60 in `hit_replay.gd`;
    - quitting to the title mid-replay, and first person, are untested.
  - **E7:**
    - a van in the left lane or swerving left is untested (she clears it by only 0.1-0.3 s if it
      accelerates);
    - she ignores Ethan on foot.
- **The next run may rely on:**
  - the shelter's place: `bus_stop.gd`'s `SHELTER_AHEAD`; tests park at the crossing's index + 5;
  - `hit_replay.gd`'s `reaches(point)` (on the camera's frames) and `show_at(t, still)`;
  - Mission 1's `replay_shot()`, which ends at the camera and holds that frame still;
  - `bus_stop.gd`'s `through_glass()` and `clear_of_shelter()`, and `crossing_cleanup.gd`'s
    `_glass_eye()`.
- **Unverified:**
  - how either looks on the GPU at speed;
  - the impact's readability in motion, a human look;
  - hits at other speeds in a window. R1-R15 drive at 40 km/h (38 and 42 checked once). The
    reviewer's probes showed hits at 25 km/h or less stop short of the camera, so the footage runs
    to the stop; no test covers that path.
- **What remains of the rework:**
  - the epilogue drive and dawn, which wait for your lighting OK;
  - Phase F: the timed GPU run with the screen unlocked (`logs/a10/gpu2/NOTE.txt`), your
    playthrough, and fixes.

**Continued 2026-12-17, mid-morning (building under C77): Plan E part 5, hold B's cinematic camera**
(`docs/superpowers/plans/2026-12-17-rework-e5-hold-b.md`). Spec §9.1: "Hold B while driving: a
cinematic camera that cuts between roadside, low and high angles every few seconds. Let go to get
your view back." It was first in the cut order (§12), and there was time.
- **What a player gets:**
  - At the wheel, hold B (past the 0.3 s that tells a hold from a tap) and a cinematic camera takes
    over while you keep driving. A tap still switches first and third person.
  - It cuts every 3-4.5 s round three angles:
    - **high:** behind and above the van, following its heading with a lag;
    - **roadside:** a still camera at a person's height beside the road the van is about to pass,
      panning as it goes by;
    - **low:** a hand above the road at the van's rear corner, looking along its flank.
  - Let go and your own view is back, unchanged (the camera behind the van, or the cockpit).
  - It never stands inside anything solid (the depot's one-way walls included) or under the
    hillside, and keeps a clear line to the van; a shot that loses its line cuts at once. Where no
    angle is clear (backed tight against a wall) it shows nothing.
  - Ethan is seen in his seat, the mirror glass isn't drawn, and the glare dims it as it dims the
    camera behind the van.
  - It doesn't show on foot, in a cutscene or moment, while getting in or out, at the ending, on the
    title, or while Mission 1's man is out (the glare and his stepping out too late stay in your
    own view). A moment, a scene or getting out ends it; that hold is spent until B is pressed
    again.
- **Built:**
  - 604d288 (the plan; `game/features/cinematics/drive_camera.gd`; the app's `_follow_drive_shot()`;
    `test_drive_camera`) and 41bce66 (its logs).
  - Fix pass: 8645a2d, its logs 1833126.
  - Tests: `test_drive_camera` 9/9 (RED 0/8 first). Its neighbours all pass; `test_view_switch`'s
    V13 holds as written (it reads the view after B is let go).
- **The final review** (a fresh Opus reviewer, reading only) said "with fixes": two important.
  - Fixed, seen failing first (`logs/a10/holdb/fix/red`): the roadside camera could stand inside the
    depot or a warehouse, whose walls are one-way trimesh collision (227 frames of it inside the
    depot). Its line to the van is now looked along both ways.
  - Not reproduced: shots cut by one lost frame. The forest's middle shots ran 4.48 and 3.63 s; a
    new check (D9) guards the forest, the dock and the depot.
  - After it, every suite at 8645a2d: 165 runs, all exit 0 with 0 failures, no script or shader
    errors; the art and sound checks 0 failures (`logs/a10/holdb/fix/suites/SUMMARY.txt`).
  - The playthrough reached the title screen after the ending.
- **For the author** (every ruling and minor is in the E5 ledger,
  `.superpowers/sdd/2026-12-17-rework-e5-hold-b/progress.md`):
  - **The look:** the lenses (55°, 50°, 72°), the high camera 9 m up and 13 m back, the 3-4.5 s
    cadence and the hard cuts are drafts for your look; nothing headless sees framing.
  - **Mission 1:** no cinematic camera from when the man appears (about 10-20 s before the
    crossing). After the hit a hold can frame him lying on the road, as the mouse look behind the
    van already can. Your tone call.
  - **The pause menu's controls list** has no B (neither the tap nor the hold), nor crouch, fire,
    aim or reload, so players can't find them there. The wording is yours.
  - The HUD stays up under the cinematic camera; the speed readout shows only when it is held from
    third person.
- **Deferred minors:**
  - in the forest, saplings and dead branches have no collision, so a roadside shot can stand in
    foliage;
  - a train, car or worker crossing a still roadside camera: the two-way line should catch it,
    untested;
  - letting go in a tight place can show one frame of the camera behind the van inside a wall;
  - in first person the mouse still turns the hidden cockpit view during a hold;
  - the door mirrors keep rendering during a first-person hold;
  - a hold that began with no clear angle stays spent;
  - the high shot jumps when a post or trunk crosses its line, as the camera behind the van does.
- **What remains of the rework:**
  - The deer: the library's roe deer has no animation (cut second).
  - The epilogue drive and dawn: both wait for your lighting OK.
  - Phase F: the timed GPU run with the screen unlocked (`logs/a10/gpu2/NOTE.txt`), your
    playthrough, and fixes.

**Continued 2026-12-17, morning (building under C77): Plan E part 4, the places' key workers**
(`docs/superpowers/plans/2026-12-17-rework-e4-key-workers.md`). This is spec §9.4's people at work,
what the author keeps first when background life must shrink (§12).
- **What a player sees:** six new Microsoft Rocketbox avatars (MIT), cast from the library's own
  previews, none sharing a face with anyone in the game. Each worker animates only within 60 m of
  the camera.
  - **The gas station:** a man fuelling his dark red sedan at the first pump, off the lane the van
    drives. It is a repaint: the model is Maya's car.
  - **The depot:**
    - a van backed to door 01, the mechanic crouched at its front wheel under a work lamp (up for a
      stretch now and then);
    - the loading driver at door 02's edge with his paperwork on a clipboard, out of the way of the
      van that starts Mission 2 in bay 2.
  - **The wharf:** the gatehouse is now glazed, and the night watchman sits facing the gate, seen
    from the access road as you drive in.
  - **The airfield:** the charter pilot sits in the PC-12's left seat while its engine runs.
- **Also fixed: the PC-12** (7ade6d3, found while seating the pilot). Its propeller had been
  spinning 7 m out on the left wing, its nav lights sat at the nose and tail, its beacon stood off
  to the side, and its collision lay across the wings. All four now follow the model's nose
  (`test_pc12`), and the propeller's moment aims at the real nose.
- **Built:**
  - cee3bb5 plan; d9d4e1e (the models: `convert_rocketbox.py`'s six new jobs; the sources' record in
    `source_assets/rocketbox/README.md` and `characters/ATTRIBUTION.md`); ec7922e (the workers,
    `characters/worker/worker.gd`); 5543fd6 (suites, the pilot's tiles).
  - Fix pass: 0295551.
  - The PC-12: c541053 (its moment and N2 read `airfield.nose()`) and 7ade6d3.
  - Tests: `test_worker_models` 4/4, `test_workers` 10/10, `test_pc12` 4/4.
- **The final review** (a fresh Opus reviewer, with probes) said "with fixes": four important, three
  raised. Fixed in one pass, each seen failing first (`logs/a10/workers/fix/red`):
  - the in-the-way check couldn't catch a worker in the way; it now sweeps the van along each
    place's ways;
  - the loader mimed with empty hands, dead ahead of Mission 2's start;
  - the watchman faced the fence;
  - the pilot had been deferred on a wrong premise;
  - the fuelling sedan wore Maya's car's own paint;
  - the face check compared bytes and could never match across import formats;
  - the new textures were uncompressed (now compressed for the GPU), and the depot van had no draw
    distance (now 90 m).
  - After it, every suite at 7ade6d3: 164 runs, all exit 0 with 0 failures, no script or shader
    errors; the art and sound checks 0 failures (`logs/a10/workers/fix/suites/SUMMARY.txt`).
  - The playthrough reached the title screen after the ending, never stuck.
- **For the author:**
  - **The pilot's look:** pick one of the library's five pilots in `logs/a10/workers/pilot_tiles.png`
    and its note (Pilot_Male_01 stands in).
  - **The clerk:** placed nowhere, because the store's windows are a flat picture; a real storefront
    would be needed.
  - **The gatehouse's new look:** you now see into it, where before it showed a glowing panel.
  - **The work lamp:** it lights nothing (no new lights without your OK).
  - **The credits:** the six new avatars aren't yet named in them; the MIT notice is there.
  - Every ruling and minor is in the E4 ledger.
- **Deferred minors:**
  - the depot van's collision box is the old size;
  - clip changes don't blend;
  - the mechanic holds still while crouched;
  - the fuelling car has no hose;
  - the gatehouse has no door;
  - the same people stand in the same places every night.
- **What remains of the rework:**
  - The deer: the library's roe deer has no animation, and the cut order drops it second. Hold-B is
    dropped first.
  - The epilogue drive and dawn: both wait for your lighting OK.
  - Phase F: the timed GPU run with the screen unlocked (`logs/a10/gpu2/NOTE.txt`), your
    playthrough, and fixes.

**Continued 2026-12-17, morning (building under C77): Plan E part 3, the places' sounds and
machines** (`docs/superpowers/plans/2026-12-17-rework-e3-sounds-and-machines.md`). These are spec
§9.4's sounds and machines that need no new people: "the key workers and sounds" the author keeps
first (§12).
- **What a player hears:** each sound is synthesized for its place, provisional until the author
  chooses final audio (`docs/AUDIO.md`).
  - **The lumber yard:** rain ringing on the site office's corrugated iron roof.
  - **The gas station:** the shop's radio on a pop station, inside the store, and rain drumming on
    the canopy with its drip.
  - **The depot:** a talk show on the radio by the docks, and an unseen truck backing behind the
    depot, in bursts.
  - **The wharf:** the reefers humming, and a ship's foghorn 400 m out every 70-110 s.
  - None carries to the road's middle or to another place, except the beeper and the foghorn, which
    carry by nature. The loops join without a click or a dip.
- **What a player sees:**
  - the airfield's rotating beacon on the hangar ridge: white and green, 26 flashes a minute, a
    lighted land airport's;
  - the wharf's four white reefers, each with its refrigeration unit, lit display and cable to a
    plug post with a red socket;
  - two switched-off cameras.
  - No new light: still 197 lights, 55 casting shadows.
- **Built:**
  - ef2d175 plan; 0d7a027 (the sounds), fb001ce (the machines; `container_yard.gd`'s `stack()`
    takes an optional paint).
  - Fix pass: 90230f4 (K1's sampling, in its own commit) and 206dbc7.
  - Files: `source_assets/audio/life/synthesize.py`, `game/features/audio/life/` (the seven sounds
    and `place_sound.gd`), `rotating_beacon.gd`, `industrial_loop.gd`, `town_station.gd`,
    `waterfront.gd`, `airfield.gd`, `container_yard.gd`, `check_sound_loops.py`.
  - Tests: `test_place_sounds` 6/6, `test_place_machines` 5/5.
- **The final review** (a fresh Opus reviewer, with probes) said "with fixes": two important. Fixed
  in one pass, each seen failing first (`logs/a10/life/fix/red`):
  - the beeper and foghorn checks couldn't see a replay (headless audio keeps a clip "playing" far
    longer); they now count real soundings;
  - the canopy's and the office roof's rain carried to the roads; their reaches are now 11.8 m and
    12 m;
  - the rain loops dipped 3 dB at every join (a breath every 8 s); they now cross-fade at equal
    power.
  - **Also fixed (1a9a171), found by the same review outside this part:** Dead Freight's two SUVs
    drove through the container blocks as they swung in. Each now leaves its gap into the lane first
    (`test_ambush_swing`).
  - After it, every suite at 1a9a171: 161 runs, all exit 0 with 0 failures, no script or shader
    errors; the art and sound checks 0 failures (`logs/a10/life/fix/suites/SUMMARY.txt`).
  - The playthrough reached the title screen after the ending, never stuck.
- **For the author** (the E3 ledger has every ruling and minor):
  - **The sounds' levels and timbres are yours to tune by ear.** The foghorn reads −30 dB at the
    service gate, and the pop station −30 dB at the payphone.
  - **Reefer details to check against photos:** the grille's height, the corrugated dry-box body
    (real reefers have smooth walls), the rigid cable, and the 45G1 code (a reefer's is 45R1).
  - **The foghorn:** its grunt is a shore fog signal's, while a stopped ship sounds two prolonged
    blasts.
  - **The depot:** its sounds are faint where the player stands.
  - The renderer's counts for these places wait for Phase F's windowed GPU run.
- **Deferred minors:**
  - the mast camera sits 9 cm into its pole;
  - per-unit materials where shared ones would do;
  - `docs/AUDIO.md` doesn't list the new sounds.
- **Next:** Plan E part 4, the key workers (cee3bb5). New Rocketbox avatars are needed for each:
  the clerk, the man fuelling, the mechanic, the loading driver, the wharf's watchman and the pilot.
  The pilot's look goes to you as labelled tiles. The disk has 9.3 GB free.

**Continued 2026-12-17, late morning (building under C77): Plan E part 2, the rest of the
moments** (`docs/superpowers/plans/2026-12-17-rework-e2-more-moments.md`). With Part 1's five, every
"Moment:" in spec §6 now plays; the standoff's slow motion was already built.
- **What a player gets: four more moments** (each plays once per load; E skips it; R does nothing):
  - **Mission 1:** told to stop at the viewpoint, and stopped there by driving to it, "the_valley"
    (3 s) swings out from beside the van, up over the slope, toward the town. It doesn't play
    after a Continue or an R recovery that puts the van there, until he drives.
  - **Mission 2:** stopped dark on the viewpoint's lay-by, anywhere along its widened stretch, as a
    chasing SUV that has lost him drives past within 30 m: "the_dark" (2.5 s) drops low ahead of
    the van, looking back to the SUV's lamps. It doesn't play while an SUV still knows where he is.
  - **Mission 3:** at GET OUT, the van within 8 m inside the wharf's open gate, lined up and with its
    way clear: "the_wharf_gate" (2 s), low outside the gate.
  - **Mission 4:** as the first man with a clear view of the high beams is dazzled: "the_beams"
    (2 s), from behind his shoulder into the lamps.
  - A van holding its line no longer rolls on a slope (it had rolled 1.76 m at the viewpoint).
  - At the wheel no man can hurt him, so only his time in the van holds over the beams' moment, and
    the men go on.
- **Built:** c12482e plan; 2d5ea76, 3806427 and f8214cc; the fix pass d10f574 and 761f437.
  - Re-pins in their own commits: `test_roadblock` B2 (1cce31c) and the playthrough bot (2c65019).
    E would skip the beams' moment, so both now let it play out first.
  - Files: `night_freight/first_drive.gd`, `the_wrong_cargo.gd`, `ambush.gd`, `roadblock.gd`,
    `last_run.gd`, `pursuer.gd` (`knows`), `freight_van.gd`.
  - Tests: `test_moments_dark` 8/8, `test_moments_fights` 6/6.
- **The final review** (a fresh Opus reviewer, with headless probes) said "with fixes": four
  important, nothing critical. One pass (761f437), each fix seen failing first
  (`logs/a10/moments2/fix/red`):
  - the dark's moment played for the SUV parked behind him in plain sight, and used itself up;
  - Mission 1's moment record lasted the whole run of the game, not one load;
  - nothing asked the player to stop at the viewpoint;
  - only about ±4 m of the 36 m lay-by counted;
  - the beams' camera stood inside a convoy car for the men on the cars' right (raised from minor).
  - After it, every suite at 761f437: 158 runs, all exit 0 with 0 failures, no script or shader
    errors; the art and sound checks 0 failures (`logs/a10/moments2/fix/suites/SUMMARY.txt`).
  - The playthrough reached the title screen after the ending, never stuck
    (`logs/a10/moments2/fix/playthrough/playthrough.md`).
  - Commands, from the repository root:
    `LOG_DIR=logs/a10/moments2/fix/green2 scripts/run-test.sh test_moments_dark.gd 60 900`;
    `bash logs/a10/moments2/fix/suites/run_suites.sh <new scratch folder>`.
- **Rulings for the author** (the E2 ledger has all of them):
  - The viewpoint's words ask him to stop, but the stage still moves on as built if he drives
    through. Requiring the stop would change Mission 1's flow.
  - E right after the high beams skips their moment and costs one more press to get out. Left for
    your playtest.
- **Deferred minors:**
  - the wharf gate's camera stands on the north post's line, so a rare line from the south passes
    through it;
  - moments meant for a stopped van keep a creeping van's speed (up to about 1 m);
  - small cleanups.
- **Unverified (headless draws nothing):** how the four shots look; tree crowns have no collision,
  so only your look can tell whether one hides a shot.
- **Next:** Plan E part 3, background life. An audit against spec §9.4's table found what is
  missing:
  - the gas station has no clerk, nobody fuelling, no radio and no rain on its canopy;
  - bay 2 at the depot has no forklift, mechanic, radio or reversing beepers;
  - the wharf has no watchman, reefer hum or foghorn;
  - the airfield has no rotating beacon or pilot;
  - the hill road has no log truck or deer;
  - the lumber yard's iron roof has no rain sound.

**Continued 2026-12-17, morning (building under C77): the GPU search, and Plan E part 1, the
moments** (`docs/superpowers/plans/2026-12-17-rework-e1-moments.md`):
- **The GPU price (eb075a3), not yet timed.** The screen was locked, so the Metal HUD logged nothing
  and macOS held the window to about 10 frames a second. What the renderer counts:
  - in the shed's court, about 2,115 draw calls and 1.45 M primitives: the shed itself +1,569
    draws, every shadow +774, the compound +1,109, the forest +296;
  - 197 lights, 55 casting shadows.
  - The timed run needs the screen unlocked, about 3 minutes; the command is in
    `logs/a10/gpu2/NOTE.txt`. Nothing protected was changed: shadows, lighting and rain are the
    author's.
- **What a player gets: five short moments inside play** (1–3 s; E skips; R does nothing):
  - Mission 2:
    - the van bursting out through the opening gate, low outside it;
    - the first SUV spinning out on the wet road at the gas station.
  - Mission 3: every floodlight dying, high and wide over berth 2.
  - Mission 4:
    - the train thundering across the coastal crossing between him and the convoy;
    - the PC-12's propeller across the flats at the decoy.
  - Each plays once per load; a retry doesn't replay it.
  - At the wheel the van holds its line: its speed is kept and its wheels go straight.
  - Each moment at the wheel waits until the van's way is clear for the shot.
  - While the floodlights' moment plays, the wharf's men hold still, and so does his time in the
    van.
  - A moment waits while he gets in or out of the van, or reads a page.
  - Anything that moves Ethan (a retry, a scene) ends a playing moment first.
- **Built:** c0df19b plan; 170bdc8, ee27fa7 (with the `test_decoy` re-pin f4b0acc), f7cc862.
  - Fix pass: 53f6967 (the N1, N5 and N6 rays strengthened, in their own commit) and 3249acd.
  - Files: `freight_van.gd` (`holding_line`, `clear_ahead`), the app (`play_moment`,
    `_end_moment`), `last_run.gd`, `ambush.gd`, `hangar_encounter.gd` (`hold`),
    `the_wrong_cargo.gd`, `pursuer.gd` (`spinning`).
  - Tests: `test_moments` 7/7, `test_moments_last_run` 4/4, `test_moments_missions` 7/7.
- **The final review** (a fresh Opus reviewer) said "with fixes": three critical, three important.
  One pass (3249acd), each fix seen failing first (`logs/a10/moments/fix/red`, `red2`):
  - the gate's moment fired 45.9 m from the gate, mid-turn out of door 3's bay;
  - the floodlights' moment froze him in the floodlit open while the men hunted, and the van's 8 s
    clock ran on (caught at 8.0 s);
  - holding the line froze the steering: 68° of turn from a slight correction;
  - the train's moment came in the race's deciding seconds;
  - the camera handed back was the one from the moment's start, and retries didn't end a moment;
  - the spin's camera could stand behind the van.
  - After it, every suite at 3249acd: 156 runs, all exit 0 with 0 failures, no script or shader
    errors; the art and sound checks 0 failures (`logs/a10/moments/fix/suites/SUMMARY.txt`).
  - The playthrough reached the title screen after the ending, never stuck
    (`logs/a10/moments/fix/playthrough/playthrough.md`).
  - Commands, from the repository root:
    `LOG_DIR=logs/a10/moments/fix/green2 scripts/run-test.sh test_moments_missions.gd 60 900`;
    `bash logs/a10/moments/fix/suites/run_suites.sh <new scratch folder>`.
- **Rulings for the author** (the E1 ledger has all of them):
  - The floodlights keep their timing (they start dying 4 s into play) and the moment plays as the
    first one dies. Spec §7.4 says on foot a moment plays "while Ethan is in cover or still", so a
    player already running is stopped mid-run, harmlessly, because the men hold too.
  - Waiting for cover would lose the moment for most players. Starting the lights from cover would
    change the fight's difficulty, which is the author's call.
- **Deferred minors (the E1 ledger):**
  - a scene started during a moment replaces it;
  - a moment that can't start is still marked played;
  - the exhaust idles during a moment at the wheel;
  - the second SUV fires during the spin's moment;
  - the HUD text timer runs while a moment hides the text;
  - the page wait counts paused time;
  - no test retries the ambush after its moment.
- **Unverified (headless draws nothing):** how every moment looks; frame captures wait for the
  author's OK.
- **Next:** Plan E part 2 (c12482e): the valley at Mission 1's viewpoint, going dark at the lay-by,
  the wharf's gate, the high beams from the men's side.

**Continued 2026-12-17, early morning (building under C77): Plan D part 2, the window and the
hangar office** (`docs/superpowers/plans/2026-12-17-rework-d2-window-and-office.md`):
- **What a player gets:**
  - **Mission 2, the window** (~8 s), replacing the caption that stood in since C73:
    - His keys handed in, his pallet stands closed at door 3's bay, the crew at work by it.
    - With his coffee by the window, the scene plays. Past his cup, through the glass, the pallet
      opened: the stretch wrap cut, and three rifles in foam in the timber case the cartons hid.
    - A long lens on a rifle lifted into the light.
    - The reverse from the floor: a man turns to his silhouette in the window and brings his pistol
      up at it, and the other turns.
    - The warning follows, and the opened pallet stays.
    - The pallet's two coming for him don't shoot through the window while he is in the room.
  - **Mission 4, the hangar office** (~14 s):
    - As Lily is found, her office is dressed: a desk and its lamp, her chair and backpack, the
      minder seated back against the wall (a stand-in, her cap hidden), all of it solid.
    - E by her plays the scene: his silhouette in the doorway against the hangar lights; the
      minder; Lily past his legs; behind him, her face in the lamp, his line; the fade.
    - Then up from black at the wheel with her aboard.
  - Both scenes can be skipped by E, and R does nothing while a scene plays.
- **Built** (45f9bfd plan; a825193, 3e98bd4, ccdbf0c; fix pass 4626ed5), each test seen failing
  first (`logs/a10/cuts2/red`, `fix/red`):
  - new files: `window_scene.gd` and `office_scene.gd`;
  - Mission 2 asks the app for scenes, as Last Run does;
  - `test_window_scene` 9/9, `test_office_scene` 8/8.
  - Re-pins, each in its own commit: `test_no_swap` W10 and `test_office_escape` O1 (the caption
    is now the scene), and `test_lily_rescue` L1 (the line comes about 10.4 s in).
- **The final review** (a fresh Opus reviewer, with line-of-sight scripts) said "with fixes": one
  critical, four important. I raised six minors to important. One pass (4626ed5):
  - three of the office's four shots didn't show their subjects (the leaf, the front wall, his
    neck);
  - the reverse hid Ethan behind the load;
  - the long lens aimed near the world's origin (found by the new framing test);
  - a skip during the lift left a floating rifle;
  - the office's fade flashed a frame of play;
  - R during a scene broke the camera;
  - the cup stood in the glass, and the rifles in foam were never seen;
  - the men stared at empty floor before the scene;
  - the minder's cap showed;
  - the office's props had no collision.
  - After it: every suite at 4626ed5, 153 runs, all 0 failures; the art and sound checks 0; the
    playthrough reached the title screen (`logs/a10/cuts2/fix/`).
- **Deferred minors (the D2 ledger):**
  - stagings linger after leaving their mission;
  - no window-scene fallback without the app;
  - the van's load weight stays after unloading;
  - cleanups: stale "caption" comments, a duplicated app lambda, a few long lines;
  - in-app Quit then Continue mid-scene, untested.
- **Next:** the GPU price run on power. The Dec 15 check found the shed's court at 11-12 frames a
  second, about four times November's cost (`logs/a10/gpu/NOTE.txt`). I'll search by hiding groups
  (rain volumes, forest, town, shadow-casting lights), then fix what isn't protected and report the
  rest. Then Plan E's moments (the train and the floodlights first).

**Continued 2026-12-17, night (building under C77; C78's order): Plan C part 2, Mission 2's escape
through the office block** (`docs/superpowers/plans/2026-12-17-rework-c2-the-office-block.md`):
- **What a player gets (Mission 2 at door 3):**
  - Docked at door 3: HAND IN YOUR KEYS at the hatch, as built.
  - WAIT IN THE DRIVERS' ROOM: up the east warehouse's man door steps; E opens the door, which
    swings shut on its closer behind him. Inside, a TV, a table and chairs, and the coffee machine
    by the window, which looks onto door 3's bay. E gets a coffee.
  - Six seconds later the caption (Plan D's window cutscene stands in until it is built) and the
    text: GET OUT OF THE DRIVERS' ROOM. The pallet's two men walk to the room's door, about 10 s.
    Still in the room when the first gets there, he is caught.
  - GET UPSTAIRS TO THE OFFICE: through the racking and up the open steel stair along the office
    block's north face. Crouch and takedowns from behind are the app's, as built.
  - Vale's crew are four armed men who shoot on sight after the meter's glance. Ethan is unarmed;
    the crew's encounter alone changes his health. One man walks the racking's aisles and one the
    corridor upstairs; the corridor man sees him on the stair's top and its landing through the
    corridor's windows.
  - TAKE YOUR KEYS: E at the key cabinet in the manager's office.
  - GET DOWN TO YOUR VAN: E opens the fire door. Down the fire escape's two flights to the yard,
    where the yard's patrols (Assignment 9's, unchanged) still catch him. Then round to door 3 and
    board; DRIVE OUT as built.
  - Caught (shot down, at the room's door, or by a yard patrol): the escape begins again from the
    drivers' room, the keys back in the cabinet and the fire door shut.
  - Inside the warehouse the van can't be boarded through the dock's wall, and the marker points
    to the stair.
- **Built** (ade2c80 plan; e0e729f..5999ae7; follow-up d19445a; fix pass 091d39d), each test
  seen failing first (`logs/a10/office/red`, `red-idle`, `fix/red`):
  - `office_block.gd` (new, inside the east warehouse): the drivers' room, the two-floor block
    (corridor, manager's office, break room), the stair, double rows of the shed's racking parts,
    and the fire escape.
    - Every stair is 0.2 m risers and 0.28 m treads with a hidden incline, given to Ethan's feet.
    - `warehouse.gd`: the man door swings open, the fire door's opening is cut in the west wall,
      and the stand-in rack ends are gone.
  - `crew.gd` (new): the four men in their own encounter.
    - They stand by, ticking but blind to Ethan, until the warning, then hunt him.
    - They walk a navigation mesh baked at runtime from the warehouse's solid parts, the stair
      included, through a new optional `walker` on `armed_guard.gd`. It is empty for every other
      mission's men, and the tree is unchanged.
  - The new tests: `test_office_block` 8/8, `test_office_escape` 13/13, `test_crew_walk` 4/4.
  - Re-pins the design requires, each in its own commit: `test_no_swap` W10 and W11 (15a7931,
    48ac2ed) and `test_recover_escape` (de3ec91).
- **The final review** (a fresh Opus reviewer) said "with fixes": no critical, three important.
  I raised one minor to important. One fix pass (091d39d), each fix seen failing first:
  - a man who lost Ethan where he couldn't reach (the fire escape) ran on the spot forever;
  - boarding the van through door 3's wall from inside skipped the fire escape and the yard;
  - the keys were offered through the corridor's wall;
  - a knocked-out man still caught Ethan at the room's door.
- **Results after the pass:**
  - every suite at 091d39d: 151 runs, all exit 0 with 0 failures (`logs/a10/office/fix/suites`);
  - the art check and the sound-loop check: 0 failures each;
  - the playthrough reached the title screen after the ending, never stuck
    (`logs/a10/office/fix/playthrough/playthrough.md`).
- **Deferred minors (in the C2 ledger):**
  - "Open the door" at the transfer shed at stage 3 would open the compound's man door;
  - the crew keeps ticking if Mission 2 is left mid-escape, as the yard's patrols do;
  - a "fired already connected" engine error when two encounters run at once (not in play);
  - the plan's and CLAUDE.md's "escape.gd alone emits caught": crew.gd has its own caught; the
    author may amend the rule;
  - the navigation bake runs synchronously at docking, and the block's boxes aren't shared
    meshes (about 230 draws): price both in the GPU run;
  - the man door's stair isn't given to Ethan's feet;
  - before the warning he can wander the floor among a crew that ignores him (the author's call);
  - the doorway catch isn't tested; a few lines of 100-101 columns.
- **Rulings (all in the C2 ledger):**
  - the drivers' room's window is in its east wall (onto door 3's bay) and its door is in its
    south wall;
  - the stair rises east from x 238.6;
  - the racks are 20 ft frames;
  - the fire escape is two flights with a 1.5 m landing (IBC 1011.8);
  - E opens the man door and the fire door, and the man door closes behind him;
  - the coffee step comes from spec step 10;
  - the crew counts among the guards in play only from the warning;
  - `_begin_escape()` stays the yard's patrols only (Assignment 9's tests call it);
  - `DRIVERS_ROOM`'s y is 0.8, under the room's ceiling, for the app's ground ray;
  - test_no_swap W13 needed no re-pin.
- **The next run may rely on:**
  - `office_block.gd`'s constants (`DRIVERS_ROOM`, `ROOM_DOOR`, `ROOM_WINDOW`, `STAIR_FOOT`,
    `UPPER`, `KEY_CABINET`, `FIRE_DOOR`, `FIRE_FOOT`, `FIRE_OPENING`), `in_drivers_room`,
    `stairs`, `open_fire_door`, `near_fire_door`, `reset`;
  - `warehouse.gd`'s `open_man_door`, `close_man_door`, `shut_man_door`, `near_man_door`,
    `west_door`;
  - `crew.gd`'s `setup`, `reset`, `stand_by`, `begin`, `come_for_him`, `hunting`, `hide`, `men`,
    `fight`, `caught`;
  - the mission's `fight()`, `boarding_blocked`, `MAN_DOOR`, `COFFEE`, `ROOM_FLOOR`,
    `ROOM_WAY_OUT`;
  - `armed_guard.gd`'s `walker`.
- **Unverified (the author's look and play):**
  - the building's look (walls, racking, stair, fire escape, furniture);
  - how the escape feels: the men's timing, the corridor man's view, crouch and takedowns
    indoors;
  - whether the window shows the pallet well enough before Plan D's cutscene replaces the
    caption.
- **Next:**
  - Plan D part 2: "M2 the window" (8 s, replacing the caption) and "M4 the hangar office" (20 s;
    its minder needs a character);
  - then Plan E (life, moments; dawn and the epilogue drive need the author's OK);
  - then F: the GPU price run on power, which also takes the navigation bake and the block's draw
    count, plus every suite and the author's playthrough.

**Continued 2026-12-17, night (building under C77; C78's order): Plan C part 3b, Adrian's SUV, and
Plan C part 4, Mission 4's intercept** (`docs/superpowers/plans/2026-12-16-rework-c3b-adrians-suv.md`,
`docs/superpowers/plans/2026-12-16-rework-c4-the-intercept.md`):
- **3b, what a player gets:**
  - With Lily aboard, Adrian's black SUV comes after the van across the airfield on high beams,
    22 m back. It follows where the van drives, including a turn back round the hangar, and never
    comes nearer than 4 m to its bumper.
  - At the service gate it slides in on its own line to a stop 15 m inside the gate. Adrian steps
    out of its driver's door once it has stopped, into its lights. A skipped gate scene finds it
    already at its stop.
- **3b's final review** (a fresh reviewer, live probes) said "not ready": 2 critical and 5
  important. One fix pass followed (46ddfd3), each fix seen failing on the old code first
  (`logs/a10/adrian_suv/fix/red`):
  - Adrian floated 1.89 m up when the van stopped in the gate, because the ground rays hit the
    SUV's roof.
  - The SUV swung 146° in one tick and drove through him.
  - Adrian walked before the SUV had stopped.
  - The trail stalled when the van turned back, then cut through the hangar.
  - The SUV closed on a van passing it.
  - A skipped scene left the SUV still rolling in.
  - The plan's 4 m to the bumper was restored.

  Every suite afterwards: 144 runs, all exit 0, 0 failures (43d6cc0). The convoy cars parked on
  the apron are gone with C4.
- **C4, what a player gets (Mission 4's night):**
  - Maya calls as the night begins (T answers): the convoy's route, the freight due on the port
    line, the service gate's code. CUT THEM OFF.
  - Within 40 m of the junction the race begins. The convoy drives north up the coastal road, and a
    freight train comes out of a tunnel in the rim. It's a locomotive built to an SD40-2's
    proportions with twelve container flatcars, at 13 m/s.
  - Straight over at the junction into the back lots: a lane between a trailer lot, screened from
    the road, and a container lot.
  - Over the port line's back crossing before the train. The lamps start 20 s ahead and the arms
    are down 9 s ahead; drive round them or through them, and they break off. The train then holds
    the convoy at the coastal crossing, between you and them.
  - BLOCK THE ROAD: the one-lane chute through roadworks on the coastal road (culvert works, jersey
    barriers, a drum taper, signs each way, an arrow board, amber lamps). Stopping in it with the
    lights off saves a checkpoint. WAIT.
  - BLIND THEM: the convoy stops 12 m short and four men climb out and walk up. High beams in their
    eyes leave them seeing 1 m; after 10 s of glare they look away, and they recover 3 s after it
    leaves them. FIGHT on foot with the rifle. Staying in the van 8 s with one of them able to see
    gets you shot.
  - SEARCH THE CARS: cash in one boot, passports in the other, no Lily, a decoy. "She was never in
    them." Across the flats the PC-12's propeller spins up, and Maya texts: the hangar office,
    three men, leave the van at the gate.
  - THE SERVICE GATE: her code saves stage 3 and gives GET INTO THE HANGAR at once. Maya waits at
    the gate only once Lily is found.
  - Losing: seen, the convoy through, or hit by the train sends you back on the east road for the
    race again. Caught at the roadblock starts the roadblock again.
- **Built:** tasks 1–7 (60c51b4..f45a52a), each test seen failing first (`logs/a10/intercept/red`,
  `t1`–`t7`):
  - `test_port_line` 4/4, `test_freight_train` 5/5, `test_back_lots` 4/4, `test_race` 6/6,
    `test_roadblock` 7/7, `test_decoy` 6/6.
  - Re-pins and retirements the design requires, each in its own commit:
    - `test_harbour_flats` H2 leaves the roadworks out;
    - `test_proof` P5 expects ANSWER MAYA;
    - `test_hangar` H2 and H3: no gate talk;
    - `test_lamp_rain_state`: 55 lamps;
    - `test_convoy` and `test_maya_gun_lines` retired.
  - `test_bullet_holes` H1 measured while the van still fell from its start. That was bisected to
    task 2's added world content shifting the startup settle, and fixed with the reason (1a49696).
- **Results:**
  - Every suite at 87dae63: 148 runs, 146 exit 0. The two failures are the H1 timing and the lamp
    count, both fixed and re-run (`logs/a10/intercept/recheck`). The art check had 0 failures.
  - The first playthrough stuck at the roadblock. The 3.3 m chute blocked both van doors, so Ethan
    could never get out. The chute is now 5.0 m (f45a52a).
  - The second playthrough stuck on FIGHT: the roadblock's men weren't among the app's guards, so
    there were no takedowns, no stealth meter and no marks. Fixed in 9b95a87; `test_roadblock` B7
    went red, then green.
  - The third playthrough reached the title screen after the ending, never stuck
    (`logs/a10/intercept/playthrough3/playthrough.md`, 468 lines).
- **C4's final review** (a fresh reviewer, live probes) said "with fixes": 2 critical, 1
  important, 12 minor. I raised 3 of the minors to important because every player meets them. One
  fix pass followed, each fix seen failing first (`logs/a10/intercept/red`, then
  `logs/a10/intercept/fix`):
  - A van stopped on a crossing was shoved 306 m down the line by the train with no crash; R4's
    rail had pinned the van. The crash rule now tests the van's whole body, and the train halts
    before it touches.
  - The roadblock fight had no crosshair, rounds or health bar, and the meter read 100; `fight()`
    was returning the hangar's encounter.
  - The four men vanished the moment the last one fell. They now lie where they fell until a retry
    or a reload.
  - (raised) The convoy appeared in plain view as the race began. It now starts with the van still
    in the cut, out of sight, and the train comes 2 s later to keep the margin.
  - (raised) The PC-12's whine clicked every 2 s at its loop. It now holds its pitch over the loop;
    `tools/tests/check_sound_loops.py` checks it.
  - (raised) R mid-race, or a death in the hangar, sent the van to the viewpoint or the roadworks.
    `recovery_pose` now follows the night.
  - Deferred minors, all in the ledger:
    - Ethan on foot is shoved by the train and the SUVs;
    - the horn ends at the first crossing;
    - a broken arm just disappears;
    - the way out of the roadworks after the fight is untold;
    - about 834 shadow-casting meshes (price them in the GPU run);
    - per-tick work;
    - a test rail inside a barrier;
    - a few 101-column lines;
    - the second boot's page, Ethan's line and Maya's text all arrive at once.
  - After the pass:
    - every suite at 591cd30: 148 runs, all exit 0 with 0 failures;
    - the art check and the sound-loop check: 0 failures each;
    - the playthrough reached the title screen after the ending, never stuck
      (`logs/a10/intercept/fix/`).
- **Rulings (all in the C4 ledger):**
  - The portal is at x 703.4, on the embankment's mesh row.
  - The warning is 20 s, the US minimum, not the plan's 15.
  - The lamp in the lane's mouth now stands either side of it.
  - After a lost race the van goes back 60 m short of the junction.
  - Blocked means no 2.4 m gap left beside the van, at any heading.
  - The chute is 5.0 m wide.
  - The men look away after 10 s and hold their posts.
  - The PC-12 has a propeller disc of its own.
  - Its engine runs from the decoy until Lily is found.
- **The next run may rely on:**
  - `PortLine` (`point_at`, `along_of`, `set_warning`, `warning`, `gates_down/up`, `arms_broken`,
    `lamps_lit`, `bell_playing`, `restore`, `CROSSINGS`, `LINE_Z`);
  - `FreightTrain` (`setup(line, yard, wagons, seed)`, `run`, `halt`, `clear`, `occupies`,
    `build_flatcar`);
  - `Roadworks.passable_width`;
  - the convoy's `start_race`, `arrive`, `stopped_short`, `failed`;
  - the roadblock's `phase`, `car_at`, `search`, `searched`, `caught`;
  - Last Run's stories `call`, `to_lots`, `race`, `block`, `wait`, `blind`, `fight`, `search`,
    `service`; `retry_intercept`; `restore_place`;
  - `airfield.start_engine/stop_engine/propeller_turning`.
- **Unverified (the author's look and listen):**
  - the train, the crossings, the lots and the roadworks, and the propeller disc;
  - the synthesized sounds (bell, horn, rumble, whine);
  - the race's timing and feel, and the dazzle's.
  - The moments (the train between, the high beams seen from the men's side, the propeller) wait
    for Plan E.

**Continued 2026-12-16, evening (building under C77; C78's order): Plan C part 3, Mission 2's
chase** (`docs/superpowers/plans/2026-12-16-rework-c3-the-chase.md`):
- **What a player gets:**
  - Out of the compound's gate, two black SUVs come out of the yard after the van on high beams
    and follow it along the roads. Their men shoot from the windows: every hit leaves a hole in
    the body, and the windshield's first hit stars it.
  - A shot through the cab's glass costs Ethan 20 of his 100 health. Health shows alone beside the
    map. At 0, a fade, and the chase starts again from the gate ("They shot you up. Again from the
    gate." is a draft).
  - The first SUV pulls alongside on straights and spins out on the wet road at the gas station.
    The second can't hold the Hill Road's hairpins and falls back.
  - At the viewpoint, pulled onto its widened bend with the lights off, the second SUV comes past
    on high beams and loses him: PULL OVER AT THE BUS STOP. With the lights on, it stops behind
    and keeps shooting. LOSE THEM now says west; east runs into the landslide.
- **Built, each task tested first:**
  - the pursuer (7afc64e, `test_pursuer.gd` 6/6);
  - bullet holes and health alone (b627e4d, `test_bullet_holes.gd` 5/5);
  - the chase (c7053cf, `test_chase.gd` 7/7);
  - re-pins for the design: `test_getaway.gd` G2 and `test_poster_end.gd` W14 (18d294e). GO DARK
    now ends when the chase loses him.
- **Results:** every suite at 2c86483: 142 runs, all exit 0 with 0 failures, the art check 0
  failures (`logs/a10/chase/suites/SUMMARY.txt`). The playthrough reached the title screen
  (`logs/a10/chase/playthrough/playthrough.md`).
- **Final review** (a fresh reviewer with five live probes): verdict "not ready", 2 critical and 6
  important. The chase broke in ordinary play, and the 18 passing checks couldn't see it. Every
  one is fixed in one pass, each with a check that failed first (`test_pursuer.gd` 11/11,
  `test_chase.gd` 11/11):
  - **Direction:** a drive-out from most of the gate lane sent both SUVs east, ending the chase
    in 6 s, and turning east or U-turning lost them with the lights on. Now:
    - the SUVs wait on the valley road just east of the driveway's mouth, never crossing the
      compound's gate;
    - they turn round when the van goes back past them;
    - the spin-out happens where its sample is crossed.
  - **Spacing:** the SUVs drove into a van stopped in their lane, and one parked inside a van
    stopped at the GO DARK marker for good. Now they keep 2 m bumper to bumper, braking on their
    stopping distance from the van and from each other, and they back off a van that reverses.
  - Switching off in plain sight no longer loses them: they remember where they saw him stop.
  - A van blocking their lane is found in their own beams. The GO DARK marker and words point to
    the viewpoint's lay-by: "Pull off onto the viewpoint's lay-by and switch your lights off
    (L)." is a draft.
  - The second SUV sees past the first, and the lead keeps clear of the van's side alongside.
  - Holes are cleared on Continue and New game.
  - The first shot through the cab's glass now stars the windshield.
  - The 5 minors and every ruling are in the C ledger
    (`.superpowers/sdd/2026-12-16-rework-c3-the-chase/progress.md`).
- **Rulings:**
  - a lit van's glow is seen round a bend within 30 m, because the viewpoint sits in a hairpin;
  - "pull into the viewpoint" means its lay-by's outer edge, 4 m off the road's middle. A van
    in the road's middle there is found and shot.
- **The next run may rely on:**
  - `Pursuer.setup(suv, road, van, start, gap, grip, seed)`, `pulls_alongside`, `sees()`,
    `spin_out_at()`, `fired`, `lost_van`;
  - the van presentation's `add_hole()`, `clear_holes()`, `holes()`;
  - `hud.show_meters(health, -1, -1)`;
  - Mission 2's `pursuers`, `chase_health`, `chasing()`, `retry_chase()`, `chase_down`.
- **Unverified (the author's look):** the chase's feel and pace, the marks' look, and the SUVs'
  high beams sweeping past at the viewpoint. The moments (the spin's 1-3 s shot, the camera low as
  the beams sweep) wait for Plan E (spec §12).
- **Next:** Mission 4's SUV (Adrian's, across the airfield; C3 part 3b), C2, C4, Plan E, and the
  GPU regression.

**Continued 2026-12-16, afternoon and evening (the author's C78 answers; building under C77): the
story fixes, the crouch key, and Plan D part 1** (`docs/superpowers/plans/2026-12-16-rework-d1-key-cutscenes.md`):
- **The author's story fixes** (efe719c, 57647f6; the lines are drafts, C03):
  - At the viewpoint Ethan throws "He trusts me" at Maya. She answers that Adrian stood over her
    while she typed it, so Lily wouldn't pay, and that she cut the lights.
  - Her memo is dated 21 NOV, after the rifles night.
  - The leader's M texts are at 23:36-23:42, off the hit's 23:52 and the gate text's 23:58.
  - "Lock it anyway, little sister." is said in Mission 1's call.
  - The card HE TOLD THEM EVERYTHING is cut.
- **Crouch is C held** (C78): on macOS Godot turns Ctrl+left-click into a right-click, so a
  crouched Ethan couldn't fire. `crouch` is now the physical C key in `game/project.godot`; in the
  van, C stays the right indicator. **If the Godot editor is open, reload the project.**
- **Plan D part 1, built** (each task tested first; re-pins in their own commits):
  - **Maya's voice memo, played** (3b30201, 314cc36): E (FIND WHAT'S BUZZING) shows her phone with
    the memo PLAYING. Its lines play as subtitles: Adrian (the first time he is heard), "A long
    silence.", her "No.". Then the rest of her phone, and Ethan's "...Maya." (a draft). The notice
    that explained it is gone. `test_memo.gd` 4/4.
  - **Mission 1's end, held on Ethan** (e547a1c, 49286ec): after the hit, parked in bay 2: wide on
    the van in the rain (4 s), then Ethan frozen at the wheel through the cracked windshield (5.5 s
    still, then a 3 s fade to black within the shot). The quiet ending keeps its hold.
    `test_bay_two_end.gd` 3/3.
  - **Meanwhile at the crossing** (fcf2e1f, d4c55cc): after the black, the dark van turns back up
    the hill road. Two of Adrian's men cover the man on the road with a tarp, and the van's doors
    close on him (the body never shown). The bus shelter's new solar camera's red LED goes out. A
    phone lights a man's jaw: "BR zero four eight." (a draft). The van drives off, the camera rises
    over the empty road, then the title. Skippable. `test_cleanup.gd` 5/5.
- **Bugs found on the way, each fixed with a test that failed first:**
  - Going to the title from a cutscene's end (an idle frame) let the title's pause switch the
    physics off with moving bodies still queued for their callbacks. The first physics step after
    Continue then printed 6 engine errors (`self_list.h:46`). The ending now goes to the title on a
    physics frame, as the old ending did (`test_cleanup.gd` C5). The pause menu, opened by a key,
    might do the same while bodies move; no test shows it (unverified).
  - The bay shot handed play back before its fade, so the HUD showed during the fade to black. A
    shot's new `out` (the cutscene director) fades it to black itself, and the HUD's new `cover()`
    keeps it black as the cutscene ends.
  - The camera's red LED was an OmniLight3D 13 m from the crossing, so the crossing was no longer
    the dark stretch it is built as (`test_crossing.gd`). Now the LED glows and lights nothing.
  - Re-pinned for the design: `test_collision.gd` waits 75 s for the title after Mission 1; the
    cleanup comes first.
- **The playthrough bot** now leaves out what a black screen hides, and marks any line that first
  shows on a black screen (there are none). Its transcript at 6dc4663:
  `logs/a10/cuts/playthrough/playthrough.md`, a new game to the title after the ending, the three
  new scenes in it.
- **Plan D part 1's final review** (a fresh reviewer with 8 live probes): 1 critical, 4 important,
  6 minor. Fixed with tests that failed first (7876a40, c51206a):
  - **Critical:** choosing Main menu from the pause menu during a cutscene left the cutscene
    playing over the title and into the next session, lost Mission 2's opening for good, and
    after the cleanup left a black screen. Going to the title now stops any cutscene
    (`test_quit_mid_cutscene.gd` 3/3).
  - **Critical (re-graded):** every cutscene's subtitle lay under the film's letterbox bar, so no
    line spoken in any cutscene could be read. Subtitles now have their own layer above the bars
    (`test_cleanup.gd` C6).
  - The memo's page closed after 6 s, and E then got Ethan out of the van. The page now stays
    while the memo plays, and E skips it (`test_memo.gd` 6/6).
  - The dark van drove off backwards at up to 36 m/s. It now pulls away forwards (C7).
  - The cleanup's staging now stands on the road (C8):
    - the van is pitched with the grade;
    - the men stand on the ground (standing, not the seated Sit);
    - the tarp covers the body;
    - the doors shot has no man in front of its camera;
    - every jump in place falls on a cut.
  - The 6 minors and every ruling are in the D ledger
    (`.superpowers/sdd/2026-12-16-rework-d1-key-cutscenes/progress.md`).
- **Results:** every suite after the fix pass, at c51206a: 139 runs, all exit 0 with 0 failures,
  the art check 0 failures (`logs/a10/cuts/review/suites/SUMMARY.txt`). The playthrough at
  c51206a reached the title screen, with no line on a black screen
  (`logs/a10/cuts/playthrough/playthrough.md`). Commands, from the repository root: `bash
  logs/a10/cuts/review/suites/run_suites.sh <scratch>` (every suite); one test:
  `LOG_DIR=logs/a10/cuts scripts/run-test.sh <test>.gd 60 600`.
- **Found, not fixed, for the author's look:** the armed men's model (`syndicate_man.glb`, used by
  Missions 3 and 4's armed guards and the cleanup's two men) may float. Working out the skinned
  mesh vertex by vertex, as the renderer draws it, puts its boots about 0.62 m above the ground
  and makes it about 1.16 m tall, in its rest pose too. The same sum puts the man on the road's
  sneakers and the patrol guard's soles at 0.00 m. One windowed look would confirm it. The fix
  would be in the model's import (scale and offset), or one offset where the model is placed;
  every armed-guard test would need checking.
- **The next run may rely on:**
  - `crossing.camera_light(on)`, `camera_lit()`, `camera_point()` (`bus_stop.gd`);
  - `CrossingCleanup` (`stage()`, `shots()`, `follow()`; signals `spoke`, `quiet`);
  - a cutscene shot's `out` (seconds faded to black at its end) and `hud.cover()`;
  - `Scenes.MEMO_PLAYING`, `MEMO_LINES`, `MEMO_REACTION`, `PHONE_REST`; `run.skip_memo()`.
- **Unverified (a headless run draws nothing; the author's look):**
  - the cleanup's framing: the men's Sit clip as their crouch, the tarp a flat sheet, the camera's
    look;
  - the bay shot's framing;
  - how the memo's subtitles read.
  - New scripts have no `.uid` sidecars yet: `head_hider.gd`, Last Run's `opening_cutscene.gd`,
    `chase_camera.gd`, `crossing_cleanup.gd`. The editor writes them; commit them as cc725e5 did.
- **The author's to decide:** the draft lines (Maya's answer at the viewpoint, "...Maya.", "BR zero
  four eight.", "A long silence."); whether the freeze on Dec 18 applies (spec §12: the
  deliverables).
- **Next:** C3, Mission 2's chase (`docs/superpowers/plans/2026-12-16-rework-c3-the-chase.md`,
  written, not yet built). Then Mission 4's SUV (C3 part 3b), C2, C4, Plan E, and the GPU
  regression.

**Continued 2026-12-16, day (the author: "keep going, do the set pieces next"; building under
C77): Plan B's review fixed, and Plan C part 1 built** (`docs/superpowers/plans/2026-12-16-rework-c1-set-pieces.md`):
- **Plan B's final review** (a fresh reviewer on B1 and B2): 1 critical, 7 important, 6 minor. The
  critical and important ones are fixed, each with a test that failed first (78ccc0e, 744e205):
  - C1: Mission 2 couldn't be finished in play: the sealed van couldn't open its doors at the
    warehouse. Now, as at a real consignee, the driver cuts the seal at the door: CUT THE SEAL (E),
    then OPEN THE REAR DOORS (`test_seal_cut.gd` 4/4). **A story step the design didn't name: the
    author's to confirm or change.**
  - I1: the escape's catch rules no longer switch off for good after a step through the fence
    (`test_escape.gd` E15).
  - I2: R during the escape is the escape's retry (on foot in the drivers' room, the keys on the
    board, the gate shut), not a drivable van (`test_recover_escape.gd` 2/2).
  - I3-I5: Mission 2's end flags, Last Run's ending and the app's lines clear on the game's own
    reload (`test_session_reload.gd` 3/3).
  - I6: the van no longer stands on Adrian's mark at the gate (Plan C task 1).
  - I7: Maya turns to her car when she stops, and Ethan's draft line reads "Get back to the car.
    Don't let her look." (Lily is already in it, C74). **A draft for the author.**
  - The 6 minors are in the B ledgers (`.superpowers/sdd/2026-12-16-rework-b*/progress.md`).
- **Plan C part 1, built (each task tested first, re-pins in their own commits):**
  - **The standoff, played** (744e205): the gate scene ends with Ethan's rifle on Adrian; HOLD
    YOUR FIRE; no round fires until Adrian draws ("She's my daughter."); then time slows to 0.3
    for 1.2 game seconds, the game's one slow motion (normal again on a hit, a loss, a retry, a
    reload, leaving and while paused). A hit in 1.4 s: his fall under a beat of black, 5 s seen
    from far off, home. Too slow: he fires first, a fade, the standoff again. After an on-foot
    cutscene, play now returns to Ethan's own camera (it gave the van's).
  - **Crouch and strength** (a5e0fe9): Left Ctrl held (the approved `crouch` action, added to
    `game/project.godot`): slower, shorter, eyes low, knees bent, no sprint; stays down under a low
    roof. Strength drains sprinting and refills resting; winded at 10 until 40. Guards look for his
    chest at 0.8 m crouched, so a 1.1 m crate hides him.
  - **Takedowns and the meters** (f5ba715): behind an unaware armed man, E "Take him down" (35
    strength, knocked out, a 1 s close shot). HEALTH, STEALTH and STRENGTH show right of the map on
    foot near guards.
  - **Dead Freight's ambush, the designed fight** (4815b7c): a 6 s box-in cutscene (its beats now
    happen even when skipped); GET TO COVER, unarmed; the floodlights die one by one with their
    rain, and the men see 10 m in the dark; TAKE ONE DOWN gives him the gun he keeps; FIGHT YOUR WAY
    OUT; CHECK HIS PHONE on the leader; GET OUT through the gate saves stage 1. Maya no longer hands
    him a gun; her gate lines keep where Lily is and why she stays out (drafts).
- **Results:**
  - new tests: standoff 4/4, crouch and strength 4/4, takedown 4/4, wharf fight 7/7, seal cut 4/4,
    recover in the escape 2/2, session reload 3/3;
  - re-pins (own commits): test_rescue, test_ending, test_getaway G1, test_loading_bay L5,
    test_hangar H3, test_maya_gun_lines (G2 and G3 retired, G5 added); test_ambush retired (the
    wharf fight replaces it);
  - **every suite: 131 runs at 43e7487, all exit 0 with 0 failures, the art check 0 failures
    (`logs/a10/sets/suites/SUMMARY.txt`).**
  - Commands, from the repository root: `bash logs/a10/sets/suites/run_suites.sh <scratch>` (every
    suite, three workers); one test: `LOG_DIR=logs/a10/sets scripts/run-test.sh <test>.gd 60 400`.
- **Plan C part 1's final review** (a fresh reviewer, with live probes): no critical findings, 4
  important, 12 minor. Fixed with tests (529f3e3, 5a6e923):
  - the rifle no longer follows Ethan into Missions 1-2 after New game or Restart
    (`test_rifle_left_behind.gd` 2/2);
  - the STEALTH bar now fills as a guard gets closer to firing, as spec §9.3 says (K4 re-pinned);
  - the wharf's firing is tested (`test_wharf_fight.gd` A8, checked against a broken copy).
  - **For the author:** on macOS, Godot turns Ctrl+left-click into a right-click, so while Left
    Ctrl is held (crouch) a left click aims instead of firing. The spec says "hold Left Ctrl", so a
    toggle, another key or a macOS-only workaround is the author's choice.
  - The 12 minors are in the C ledger (`.superpowers/sdd/2026-12-16-rework-c1-set-pieces/progress.md`).
  - Every suite after the fix pass: 133 runs, all exit 0 with 0 failures, the art check 0 failures
    (`logs/a10/sets/final/SUMMARY.txt`).
- **The playthrough bot** (`game/tests/playthrough.gd`, the author's "go through and play the game
  and catch bugs"): it plays a new game through all four missions to the title after the ending,
  pressing the player's keys and placing what it can't play (saying so). It writes everything the
  screen shows to `logs/a10/playthrough/playthrough.md`. Run it with
  `LOG_DIR=logs/a10/playthrough scripts/run-test.sh playthrough.gd 60 2400`. Not in the suite.
  - Fixed from it: Last Run opened at the depot instead of the gas station's lot (636bf08,
    `test_two_days_later.gd` 2/2); the checked run sheet was offered again at the gates (7de1a88,
    `test_gate_prompts.gd` 2/2).
- **A first-time reader** (a fresh agent that saw only the transcript) scored it 6.5/10. It
  followed the big beats: the hit, the guilt, Maya's secret, the rescue, the confession. The plot
  behind them lost it. **Story decisions for the author (C03), most important first:**
  - Who sent "He trusts me" from Maya's number, if she said "No" to Adrian?
  - Adrian's reason to kill Ethan: the memo is dated 19 NOV, before the 20 NOV rifles night (a
    draft date; 21 NOV fixes it).
  - M's texts at 23:52-23:58 share minutes with the hit (23:52) and "Gate's opening" (23:58), so
    the player suspects the hit was a setup (draft times).
  - The victim is "missing" though hit, and the footage's keeper is unknown: Plan D's cleanup at the
    crossing answers both.
  - "Sister" is never said, so Maya can read as Ethan's daughter.
  - Mission 1 ends with no aftermath of the hit.
  - Mission 4's turn is rushed: the proof is one document plus a notice that explains it.
  - The confession is told three times.
  - Adrian's death and the father get no final beat.
  - The reader's full report: `logs/a10/playthrough/first_time_reader.md`.
- **The next run may rely on:**
  - one gun: the hangar encounter's Handgun, shared by the wharf's encounter
    (`hangar_encounter.gd build_at`);
  - `run.fight()` for whichever fight runs;
  - `driver.crouched`, `strength`, `chest_height()`, `take_down()`;
  - `armed_guard.can_be_taken_down()`, `taken_down()`, `sight_reach`;
  - `waterfront.put_out()`, `light_all()`; `lamp_rain.set_dark()`;
  - `hud.show_meters()`, `meters()`.
- **Unverified (headless draws nothing; the author's look and play):**
  - the crouch's look: a 0.35 m knee bend on the legs' IK, with no crouch clip;
  - the takedown's look: PushStop as the strike;
  - the far shot of Adrian's fall;
  - the wharf fight's balance: whether he survives to the dark;
  - the men carry pistols, though the spec says rifles;
  - the crouch key set to the left Ctrl only.
  - If the Godot editor is open, reload the project: `project.godot` gained `crouch`.
- **The author's to decide:**
  - who cuts the seal at the warehouse (C1);
  - Ethan's and Maya's changed draft lines;
  - the deliverables, the son's name, the Mixamo clips, Blender with the MCP add-on.
- **Next:** Plan C part 2 (Mission 2's office block escape), C3 (SUVs that chase and shoot), C4
  (Mission 4's intercept and train), Plan D (cinematic cutscenes), Plan E (life, dawn, the epilogue
  drive), the GPU regression.

**Continued 2026-12-16, 00:15-00:47 (the author: "keep going, finish missions 3 and 4"; stopped at
8% battery, never plugged in): Plan B part 2 built** (`docs/superpowers/plans/2026-12-16-rework-b2-missions-three-four.md`):
- **Two missions from Last Run's code:** Dead Freight, then Last Run (`mission_name()`; the save id
  stays `last_run`). Dead Freight's opening card plays; LAST RUN / MISSION FOUR follows TWO DAYS
  LATER.
- **Dead Freight's gas station start:**
  - FILL UP, then PAY INSIDE;
  - the dispatcher's threat (berth 2, 01:40) and the video as a document;
  - CALL THE NUMBER ON THE POSTER: the father answers, Ethan can't speak;
  - then Maya's "Whatever they want, do it. Please." and the drive to the waterfront.
- **Last Run opens on Maya's phone** (FIND WHAT'S BUZZING): her memo with C69's lines, the
  Mission 2 warnings she sent, the wharf's lighting log, Lily's video.
- **Lily without hand-holding:** a kneel at the office door, then a cut to the van with Lily
  aboard (hidden), GET LILY OUT to the service gate; she is already in Maya's car, with no walk.
- **The ending played:** CALL HIM (T): "It was me."; PUT THE GUN DOWN (E); then the reunion.
- **Results:**
  - new tests: four missions 3/3, gas station 6/6, ending call 4/4, Lily rescue 5/5;
  - re-pins in their own commits: test_last_run, test_ambush, test_waterfront, test_proof,
    test_ending, test_rescue (R2 and R3 retired);
  - **every suite: 125 runs, all exit 0 with 0 failures, art check 0 failures
    (`logs/a10/story2/suites/SUMMARY.txt`, revision b1128cb).**
- **Stand-ins until later plans:**
  - Maya still hands over the rifle at the service gate (Plan C's takedown replaces it);
  - the phone video is a document, and the kneel and the police are lines and cuts (Plan D);
  - Lily is hidden in the van, not seated;
  - the cut into the van after the kneel has no fade.
- **Next:** Plan C (set pieces), Plan D (cinematic cutscenes), Plan E (life, dawn, the epilogue
  drive), the GPU regression.

**This run (2026-12-15/16 night, the story, camera and cinematics rework; C71-C77; the author
asleep, building under C77; it stopped at 00:05 with the Mac's battery at 18%, never plugged in):**
- **Decided and written:**
  - the design: `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`;
  - decisions C71-C77 in `docs/DESIGN_DECISIONS.md`;
  - `CLAUDE.md` pointed at the rework;
  - plans: `docs/superpowers/plans/2026-12-15-rework-a-camera.md` (A) and
    `docs/superpowers/plans/2026-12-16-rework-b1-missions-one-two.md` (B, part 1);
  - the wanted Mixamo clips: `docs/superpowers/plans/2026-12-16-clips-wanted.md`.
- **Committed first, as found:** the Codex session's Dec 13 work (785a9ef), Assignment 9's `.uid`
  sidecars (cf57b3a), the run sheet's 2 pallets (dc97b05).
- **Built, Plan A (the camera):**
  - third person behind the van by default; B (`switch_view`) switches first and third person anywhere;
  - first person on foot, at his eyes, his head hidden for them only, and following his head
    during clips;
  - Ethan seated at the wheel, seen from outside, never in the cockpit's view (#355);
  - the speed and gear readout in third person.
- **Plan A's final review** (a fresh reviewer): one critical and four important findings, all fixed,
  each with a test that failed first:
  - the camera inside the van's hold;
  - the camera jammed at the docks (it now rises over the roof);
  - frozen mirror glass;
  - a headless body in first-person clips;
  - seated Ethan in the cab-eye cutscene shots;
  - plus the shock test re-pinned.

  Eight minor findings were deferred (in the plan's ledger, `.superpowers/sdd/`).
- **Built, Plan B part 1 (Missions 1 and 2's story):**
  - the hit seen through the windshield for 2 s in third person, then C67's shock shot;
  - the father's lines over the seal (drafts, no names), the seal log signed, no bill of lading;
  - the radio appeal;
  - no van swap: keys handed in at door 3, the drivers' room, the rifles caption (a stand-in for
    the cutscene), the warning text, the patrols (Assignment 9's guards unchanged), the keys taken
    back, the gate opening;
  - the end: LOSE THEM, GO DARK at the viewpoint, the bus shelter at the crossing, the MISSING
    poster with his father's number ((360) 555-0172, a draft).
- **Results (exact):**
  - Baseline: 109 tests, all pass (`logs/a10/baseline/`).
  - **At the night's end, every suite: 121 runs, all exit 0 with 0 failures, art check 0
    failures (`logs/a10/night_end/SUMMARY.txt`).**
  - Re-pins and retirements, each in its own commit with its reason:
    - eight cockpit and seated-Ethan tests (377224f);
    - test_sealing H6; test_inspection retired (572cdd2);
    - test_getaway, test_last_run (82a622e);
    - Assignment 9's guard tests (setup only, every count equal to its baseline); test_escape
      (two yard checks retired); test_container_yard (swap checks retired); free exit,
      loading bay, mission two (f3c47c7);
    - test_shock_state (c051762).
- **Found, for the author:**
  - **Performance:** the GPU check (`logs/a10/gpu/NOTE.txt`) shows the game about four times
    heavier than on 2026-11-11 at the same court view: 13.6 frames a second, 73.7 ms of GPU.
    This is not the camera (third person is 11.8 ms cheaper than the cockpit); it needs a run on
    power and a search.
  - **Battery:** the Mac stayed on battery all night.
- **Not done yet (next, in order):**
  1. Plan B part 2, Missions 3 and 4's story: Dead Freight and Last Run shown as their own missions
     with titles; the gas station opening; the video and the payphone; Maya's phone; Lily without
     hand-holding; the ending's call and gun down.
  2. Plan C, the set pieces: the office block, armed men, takedowns, crouch, meters, the SUV chase,
     the ambush redesign, the intercept and train, the standoff.
  3. Plan D, cinematic cutscenes, including the cleanup at the crossing.
  4. Plan E, life, dawn and the epilogue drive.
  5. The performance search.
- **From the author:**
  - whether the final project still needs the films, export, clean-clone check, pitch ledger and
    documents by Dec 20;
  - Chrome connected to the session for the Mixamo clips (or a download);
  - Blender open with its MCP add-on updated;
  - the son's name.
- **The next run may rely on:**
  - the camera: `van.view`, `van.get_camera()` by view, `get_cockpit_camera()`; `app.set_view()`,
    `app.view_mode`; `driver.view`, `set_view()`, `pitch_limits()`, `ride()`, `dismount()`,
    `riding`; `hud.set_drive_readout()`;
  - Mission 2: `keys_handed_in`, `keys_taken`, `keys_away()`, `retry_on_foot()`,
    `KEY_HATCH`, `DRIVERS_ROOM`, `KEY_BOARD`, `shelter`, `poster_read`, `radio_due()`,
    `father_lines()`;
  - the compound: `compound.let_out()`;
  - the app: `app._play_lines()`; the `lines_due` signal.
- **Unverified:**
  - how any of it looks or plays (no windowed stills of the new camera or Mission 2's new steps);
  - the mouse look (headless Godot cannot capture it);
  - the stand-in positions of the key hatch, the drivers' room and the board against the patrols'
    sight in real play.

**This run (2026-11-23/24, #450-#467: Assignment 8, the pitch film, built overnight under #467):**
- **Built:** the film `youtube/blackridge-pitch/exports/landscape/blackridge-pitch.mp4` (not in
  Git): 3840×2160, 30 fps, 218.5 s, 317,949,575 bytes, SHA-256
  `96123b97bb4b4b4cdca4bc263ca305562bae491e98a99f97d75669a4ab23c800`; hard-linked as
  `~/Desktop/Blackridge-Pitch-4K.mp4` for upload. `pitch/`: `README.md`, `PROJECT-BRIEF.md`,
  `beat_sheet.json`, `SOURCES.md`, `FRICTIONAL.md`, `BUILD-PROMPT.md`, `CHECKS.md`. The reel
  `youtube/blackridge-pitch/` (sheet, `build/` scripts, `coverage.json`, `capture/logs/`,
  FACTCHECK, PROMPTS, SCRIPT, SHOTLIST, TYPECHECK, `_qc/`). `tools/captures/film_missions.gd`
  gained `-- 3 gate` (Last Run from its stage 3 save). Toolkit checkout (not committed there):
  `GodotEngineEvidence.tsx` `handle` prop; new local `remotion.config.ts` (frame cache 600 MB).
- **Footage:** ten 4K windows in `captures/pitch/takes4k/` (ignored), from Mission 1 (title on,
  10,200 frames), Mission 2's `load` and `yard` parts, Mission 3 from its service-gate save; every
  frame counted; each run's `.ogv` deleted after its windows were checked. The old 1280×800 clips
  (`captures/pitch/clips/`, 873 MB) deleted after all three 4K sets were checked (#465).
- **Results (exact):** `./art godot-waikthrough --check`: PASS (14 implemented, 3 planned, 10
  captures). `./art final ... --height 2160 --fps 30`: GATE T PASS, Gate V 32 frames 0 BLOCKER
  0 MAJOR. Loudness PASS -24.70 LUFS, tp -2.94 dBTP. Sharpness PASS, median LV 607.5. Visual QC
  of 48 master frames: 0 BLOCKER, 0 MAJOR (`_qc/VISUAL-QC.md`). `test_save_rules.gd` 29/29
  (2026-11-23 20:33).
- **Claude Code's choices overnight, for the author's review:** B04's sentence reworded to what
  its shot shows (the pallet onto the lift); B07's "My export predates the missions" corrected to
  "My only export is from before missions two and three" (Mission 1 is older than the export);
  the brief's §5 and "Exists today" lines made exact; B15's disclosure split into two lines and
  declared sparse by design; Mission 2 and 3 footage from parts and the gate checkpoint (labelled).
- **Not done (the author's):** watch the film; push `develop`; tag `a8`; upload the film and add
  its link to `pitch/README.md`; the Canvas zip
  (`~/Desktop/Valam_Narasimha_CSYE7270_FinalProjectPitch.zip`, `pitch/` only) and submission.
- **Found, not fixed:** Mission 3's reunion logs "Target and up vectors are colinear" 13,818
  times (`story_scenes.gd:223`); the rifle (jeandiz, CC BY) missing from the in-game Credits;
  Security_Female_01 missing from `characters/ATTRIBUTION.md` and `SOURCES.md`;
  `sessions/session-1.jsonl` committed outside `pitch/` (`ea88542`).
- **Unverified:** a person playing any of it (all footage is scripted input); the B13 verdict's
  lines come in on the component's own stagger, not their spoken cues.

**This run (2026-11-22, #359-#360: Mission 3's step 8; Mission 3 playable to its end):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-22 (Mission 3's step 8 built ...)".
  Files: `game/features/missions/last_run/epilogue.gd` (new), `art/house/` and `art/ATTRIBUTION.md`
  (new), `last_run.gd` (the reunion, police lights, the epilogue), `story_scenes.gd` (reunion,
  cards), `game/app/first_drive.gd` (`_ending_begins`, `_game_finished`), `cutscene_director.gd`
  (`all_texts`), `front_menu.gd` (the house's credit), the syndicate man's `Sit` clip
  (`tools/art/convert_patrol_guard.py`), `tools/captures/capture_ending.gd` (new).
- **Results (exact):** `test_ending.gd` 0/2 red, then 5/5; mutations (`python3 -I
  logs/phase_2/last_run/step8/mutations/mutations_step8.py <scratch> <out>`): nine, all exit 1;
  suites (`bash logs/phase_2/last_run/step8/suites/run_suites.sh <scratch>`): 82 runs exit 0,
  art check 0 failures.
  Stills `captures/audit/ending/a4/`. Committed on `develop` (not pushed).
- **Mission 3 now plays from Mission 2's end to the title:** the waterfront and the ambush, the
  depot, the recording, the viewpoint, the convoy, the airfield's encounter, Lily, Adrian, the
  reunion, six months later, the watcher, black, the title.
- **For the author's joint review of Missions 2 and 3:** every Mission 3 word but the final
  cinematic's (drafts); the new controls (fire, aim, reload: a protected change); the models
  (crane, Suburban, bumstrum's men, PC-12, Maya, Lily, Adrian, the house); step 5 as a tail (the
  brief had a choke point); the pistol from Maya; the save after the end.
- **Next:** the author's look and play of Missions 2 and 3 together (#359); voices; the GPU price
  on power; the map's ground east of x 630; the missing `weathered_plank_siding_diff_2k.jpg`.

**This run (2026-11-22, #359-#360: Mission 3's step 7, Lily and Adrian):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-22 (Mission 3's step 7 built ...)".
  Files: `game/features/characters/lily/lily.gd`, `game/features/characters/adrian/` (new: the
  model, `adrian.gd`), `last_run.gd`, `story_scenes.gd` (the gate scene), `hangar_encounter.gd`
  (`stand_down`), `driver.gd` (`lead_pace`, `left_hand`), `front_menu.gd` and
  `game/features/characters/ATTRIBUTION.md` (Adrian), `tools/art/convert_rocketbox.py`,
  `tools/captures/capture_rescue.gd` (new), `source_assets/rocketbox/README.md`.
- **Results (exact):** `test_rescue.gd` 0/1 red, then 4/4; mutations (`python3 -I
  logs/phase_2/last_run/step7/mutations/mutations_step7.py <scratch> <out>`): eight, all exit 1;
  suites (`bash logs/phase_2/last_run/step7/suites/run_suites.sh <scratch>`): 81 runs exit 0, art
  check 0 failures; `test_menus.gd` 20/20 after Adrian's credit. Stills
  `captures/audit/rescue/a7/`. Committed on `develop` (not pushed).
- **Claude Code's calls for the review:** Adrian's model; every gate-scene word; Lily on his
  trail; his child's pace; the scene's cut on the shot and the pistol on the ground after it.
- **Next:** step 8 (the reunion, the statement card, six months later the family home in
  sunlight, the watcher, black, the title; house: strielecki's "Suburban House V2", CC BY,
  exported to `game/features/missions/last_run/art/house/`, not yet committed).

**This run (2026-11-22, #359-#360: Mission 3's step 6, the guard encounter at the hangar):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-22 (Mission 3's step 6 built ...)".
  Files: `game/project.godot` (`fire`, `aim`, `reload`: a protected change, decided under
  #358/#359, flagged for the author), `game/features/weapons/pistol/` (`handgun.gd`,
  `aim_arms.gd` new), `game/features/characters/syndicate_man/` (`armed_guard.gd` new, the model
  with `Fall`), `game/features/missions/last_run/` (`hangar_encounter.gd` new, `last_run.gd`),
  `driver.gd` (aiming), `driving_hud.gd` (rounds, health, crosshair), `airfield.gd` (office door,
  apron lights, `open_service_now`), `game/app/first_drive.gd`, `front_menu.gd`,
  `tools/art/convert_patrol_guard.py`, `tools/captures/capture_hangar.gd` (new).
- **Results (exact):** `test_hangar.gd` 0/3 red, then 9/9; mutations (`python3 -I
  logs/phase_2/last_run/step6/mutations/mutations_step6.py <scratch> <out>`): ten, all exit 1;
  suites (`bash logs/phase_2/last_run/step6/suites/run_suites.sh <scratch>`): 79 of 80 exit 0,
  art check 0 failures, `test_convoy.gd` 3/4 there (C4's objective now MAYA), changed, then 4/4;
  `test_menus.gd` 20/20. Stills `captures/audit/hangar/a4/`. Committed on `develop` (not pushed).
- **Claude Code's calls for the review:** the controls; Maya handing over Adrian's pistol at the
  service gate; the men's numbers (sight 25 m, 60 degrees, 18 m to shoot, 20 a hit, two body
  rounds); the van heard on the airfield; the stand-in fall; Adrian as Rocketbox's
  Business_Male_03 (a charcoal suit, his forties), chosen for step 7.
- **Next:** step 7 (Lily in the office, her hand taken, out to Maya; Adrian at the gate, his
  draw, Ethan's shot, no gore), step 8 (home, the watcher, black, the title).

**This run (2026-11-21 into 11-22, #359-#360: Mission 3's steps 3, 4 and 5):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Mission 3's steps 3, 4 and 5
  built ...)". Files: `game/features/environments/harbour_flats/` (`waterfront.gd`,
  `airfield.gd` new, `harbour_flats.gd`, `art/` with the crane, the Suburban and the PC-12),
  `container_yard.gd` (`stack`), `industrial_loop.gd`, `game/features/missions/last_run/`
  (`ambush.gd`, `convoy.gd`, `story_scenes.gd` new; `last_run.gd`),
  `game/features/vehicles/scripted_suv/` (new), `game/features/characters/` (`syndicate_man/`,
  `maya/`, `lily/` new; `patrol_guard.gd` CLIP_SPEED), `game/features/weapons/pistol/` (new),
  `game/features/audio/last_run/` (new), `game/app/first_drive.gd`, `front_menu.gd` (credits),
  `tools/art/convert_patrol_guard.py`, `convert_rocketbox.py`,
  `tools/assets/drop_sourceless_textures.py` (new), `tools/captures/capture_waterfront.gd`,
  `capture_ambush.gd`, `capture_proof.gd`, `capture_airfield.gd`; tests below.
- **Results (exact):** `test_waterfront.gd` 8/8, `test_ambush.gd` 5/5, `test_proof.gd` 6/6,
  `test_airfield.gd` 5/5, `test_convoy.gd` 4/4 (each red first); `test_maya_call.gd` 14/14 (its
  subtitle check red 13/14 first). Mutations (`python3 -I
  logs/phase_2/last_run/<step3a|step3b|step4|step5>/mutations/mutations_*.py <scratch> <out>`):
  28, all exit 1 (two survived first, c1 and the leaf across the gate; C1 and C4 strengthened,
  then exit 1). Changed with reasons: `test_gate_light.gd` G6, `test_lamp_rain_state.gd` (50
  volumes), `test_getaway.gd` G3 (its run-up; Mission 2's g2 mutation still exit 1),
  `test_menus.gd` (credits, red 19/20 then 20/20). Suites: `bash
  logs/phase_2/last_run/step5/suites_final2/run_suites.sh <scratch>`: 79 runs exit 0, art check 0
  failures; after it only the SUV's lenses and `test_convoy.gd` changed, so every test loading
  the SUV reran (`logs/phase_2/last_run/step5/after_lenses/`): convoy 4/4, ambush 5/5,
  waterfront 8/8, proof 6/6, last run 3/3. Stills: `captures/audit/waterfront/a2/`,
  `ambush/a3/`, `proof/a1/`, `airfield/fixed/`, `convoy/a1/` (before) and `convoy/a7/` (the gate
  and lamps fixed). Committed on `develop` (not pushed).
- **Claude Code's calls for the joint review (#359-#360):** every Mission 3 word (the phone's
  messages, the confrontation, the recording, the reconciliation, Maya's call); the waterfront's
  and airfield's layout; the models (crane, Suburban, bumstrum's guard as the men, PC-12, Maya,
  Lily); the phone dropped into the cab; step 5 as a tail to the service gate (the brief had a
  choke point; GAME_STORY says he follows the convoy); N04's Maya at the service gate.
- **Next:** step 6 (the hangar's guard encounter: one handgun, hitscan, magazine and reload,
  health, guards that patrol, alert, chase and attack; its fire, aim and reload keys are a new
  control and need the author's OK, so drafted and flagged); step 7 (Lily and Adrian); step 8
  (home, the watcher, black, the title). Still waiting: the map's baked ground east of x 630, the
  missing `weathered_plank_siding_diff_2k.jpg` (in every run since before Mission 3), the GPU
  price on power.

**This run (2026-11-21 into the night, #358: Mission 2 finished, steps 3, 6, 7 and 8):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, Mission 2's steps 3, 6, 7
  and 8 built: Mission 2 playable to its end, #358)" and the save rules' revision before it. Files:
  `game/features/characters/patrol_guard/` (new: the model, `patrol_guard.gd`),
  `game/features/missions/the_wrong_cargo/` (`escape.gd`, `opening_cutscene.gd` new;
  `the_wrong_cargo.gd`), `compound.gd` (the cut), `container_yard.gd` (`at_keypad`,
  `at_left_door`, `key_in(on_foot)`, `unswap`, `restore_unswapped`), `driving_hud.gd` (text card,
  seen marks), `seen_marks.gd` (new), `film_look.gd` (titles fit), `game/app/first_drive.gd`,
  `night_freight/first_drive.gd` (the opening flag), `front_menu.gd` and `ATTRIBUTION.md` (the
  guard's credit), `tools/art/convert_patrol_guard.py`, `tools/captures/capture_escape.gd`,
  `capture_mission_two_end.gd` (new); tests below.
- **Results (exact):** `test_escape.gd` 13/13, `test_escape_route.gd` 1/1, `test_getaway.gd` 5/5,
  `test_inspection.gd` 5/5, `test_cargo_opening.gd` 7/7 (each red first). Mutations (`python3 -I
  logs/phase_2/<escape|getaway|inspection|cargo_opening>/mutations/mutations_*.py <scratch> <out>`):
  29, all exit 1. Suites: `bash logs/phase_2/mission_two_end/suites/run_suites.sh <scratch>`: 71
  runs exit 0, art check 0 failures; after it the full title's fit: `test_opening.gd` 7/7,
  `test_cargo_opening.gd` 7/7, `test_menus.gd` 20/20 (`logs/phase_2/mission_two_end/after_title/`).
  Committed on `develop` (not pushed).
- **Claude Code's calls for the author's review (#358):** the guard model; the guards' rounds,
  sight (15 m, 50 degrees, 1.0 s, 1.5 m) and the seen mark; the cut's place and size; the yard's
  gate held 20 s on foot; S2 (NORTHLINE DISPATCH, K. MARSH, by text), S3 (the warning's and Maya's
  words), S4 (410 kg against 1,180 kg, VALE FREIGHT under a label, the load never seen), S5 (the
  windshield replaced); the ending at sample 990 as Mission 1's.
- **Next:** the author's morning look (stills open); guidance step 3 (the route line); the GPU
  price on power now the mission is whole; Mission 3's brief.

**This run (2026-11-21, guidance step 2, #358; the opening's restart fixed):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, mission guidance (#356),
  step 2 built; the opening on a restart, fixed)". Files: `objective_marker.gd` (new),
  `mission_map.gd`, `driving_hud.gd`, `the_wrong_cargo.gd` (`objective_target`,
  `interact_label`), `game/app/first_drive.gd` (`_aim_marker`, `_new_drive`), `test_guidance.gd`,
  `test_opening.gd`, `tools/captures/capture_markers.gd` (new).
- **Correction:** the opening's commit (`55e4069`) said every suite passed; `test_collision.gd`
  had failed 42/44 there. Fixed here; now 44/44.
- **Results (exact):** `LOG_DIR=logs/phase_2/guidance/step2/precommit scripts/run-test.sh
  test_guidance.gd 60 300` exit 0, 11/11; `test_opening.gd` 7/7, `test_collision.gd` 44/44,
  `test_on_foot.gd` 52/52 (`logs/phase_2/opening/restart/green/`). Mutations: `python3 -I
  logs/phase_2/guidance/step2/mutations/mutations_step2.py <scratch> <out>` seven exit 1; p8 exit
  1. Suites: `bash logs/phase_2/guidance/step2/suites_rerun/run_suites.sh <scratch>`: 66 runs
  exit 0, art check 0 failures. Committed on `develop` (not pushed).
- **In progress (not in this commit):** Mission 2's step 6, the escape: `escape.gd`, the patrol
  guard (`game/features/characters/patrol_guard/`, `tools/art/convert_patrol_guard.py`), the cut
  in `compound.gd`, `test_escape.gd` (9/9 so far).

**This run (2026-11-21, Mission 1's opening cutscene, #357; overnight run #358 begun):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, Mission 1's opening
  cutscene (#357), built)". Files: `game/features/cinematics/` (new: `cutscene_director.gd`,
  `film_look.gd`, `film_grade.gdshader`), `game/features/missions/night_freight/opening_cutscene.gd`
  (new), `game/app/first_drive.gd`, `driver.gd` (`RAIN_SHIELD`), `game/tests/test_opening.gd`
  (new), `test_on_foot.gd`, `test_exhaust_vapour_state.gd` (one E press to skip the opening),
  `tools/captures/capture_opening_board.gd`, `capture_opening_film.gd` (new).
- **Results (exact):** `test_opening.gd` 6/6; mutations (`python3 -I
  logs/phase_2/opening/mutations/mutations_opening.py <scratch> <out>`): seven exit 1. Suites
  (`bash logs/phase_2/opening/suites/run_suites.sh <scratch>`): 65 of 66 runs exit 0, art check 0
  failures; `test_exhaust_vapour_state.gd` 4/10 there (its E presses went to the opening), then
  `LOG_DIR=logs/phase_2/opening/fix scripts/run-test.sh test_exhaust_vapour_state.gd 60` exit 0,
  10/10. Committed on `develop` (not pushed).
- **Next:** guidance step 2 (the target's marker, map pin, distance and key prompt; `G10`, `G11`
  in `test_guidance.gd` written first, red), then the rest of Mission 2 overnight (#358).

**This run (2026-11-21, mission guidance, step 1, #356; cutscenes looked at, #357):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, mission guidance as a
  professional game's (#356), step 1 built)". Files: `game/features/ui/driving_hud/`
  (`mission_map.gd` new, `map_fade.gdshader` new, `art/mission_map_ground.png` and `.json` new,
  `fonts/` new, `driving_hud.gd`, `van_guide.gd`), `game/app/first_drive.gd`,
  `industrial_loop.gd` (`map_roads`, `map_places`, `map_fences`, `map_blocks`),
  `driver.gd` (`facing_yaw`), `tools/art/bake_mission_map.py` (new),
  `tools/captures/capture_map_base.gd`, `capture_guidance.gd`, `capture_storyboard.gd` (new),
  `game/tests/test_guidance.gd` (new).
- **Results (exact):** `LOG_DIR=logs/phase_2/guidance/g13 scripts/run-test.sh test_guidance.gd
  60 300` exit 0, 9/9; `test_mirrors.gd` 13/13 (`g12`). Mutations (`python3 -I
  logs/phase_2/guidance/mutations/mutations_guidance.py <scratch> <out>`): six exit 1. Suites:
  `bash logs/phase_2/guidance/suites/run_suites.sh <scratch>`: 65 runs exit 0, no script or
  shader errors, art check 0 failures. Committed on `develop` (not pushed).
- **Cutscenes (#357):** a survey found one real cutscene (the seal round) and no film look, no
  camera paths and no cutscene framework; three looks shown on real frames; the author chose
  "C Neo-noir". Nothing built yet.
- **Next:** a cutscene plan in the neo-noir look (which scenes, shot lists, the tooling), shown
  to the author first; guidance steps 2-3 after.

**This run (2026-11-21, Mission 2's audit, the run sheet handover, #355):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, Mission 2's audit: the
  run sheet handover (#355), built)". Files: `guard_booth.gd`, `transfer_shed.gd`, `compound.gd`,
  `the_wrong_cargo.gd` (the pull-in hint), `freight_van.gd` (`window_hold`),
  `game/tests/test_handover.gd` (new), `test_mission_two.gd`, `test_compound.gd`,
  `tools/captures/capture_handover.gd` (new). The seated Ethan tried first was removed (the
  author did not like hands in the cab).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/handover/h11 scripts/run-test.sh
  test_handover.gd 60 300` exit 0, 10/10; `test_mission_two.gd` 61/61 and `test_compound.gd`
  10/10 (`handover/g10`). Mutations (`python3 -I
  logs/phase_2/realism/handover/mutations/mutations_handover.py <scratch> <out>`): seven exit 1.
  Suites: `bash logs/phase_2/realism/handover/suites/run_suites.sh <scratch>`: 64 runs exit 0, no script or shader errors, art check 0
  failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** Mission 2's step 6 (the escape: the patrol guards' looks still to choose, walking
  clips needed); then step 7; then a Mission 3 brief.
- **Unverified:** whether her 57-degree lean reads as natural in play (the author: "okay looks
  good" on the stills).

**This run (2026-11-21, the rain as real rain at night, step 5, #354):**
- **Built:** `CHANGE-BRIEF.md` revision 17. Files: the six `game/effects/lamp_rain_*.tscn`,
  `game/tests/test_lamp_rain_config.gd`, `tools/captures/capture_rain_views.gd` (two close views
  of the lit ground).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/rain/step5/g1 scripts/run-test.sh
  test_lamp_rain_config.gd 60` exit 0, 588/588. Mutations (`python3 -I
  logs/phase_2/realism/rain/step5/mutations/mutations_rain_step5.py <scratch> <out>`): five exit 1.
  Suites: `bash logs/phase_2/realism/rain/step5/suites/run_suites.sh <scratch>`: 63 runs exit 0 (the laptop slept mid-run; none timed out),
  no script or shader errors, art check 0 failures (`suites/SUMMARY.txt`). Committed on `develop`
  (not pushed).
- **The rain's five steps are done.** For the author's look: see the brief's last line under the
  #354 revision. The GPU price waits for the mission's end (the author's word).
- **Next on the list:** the run sheet handover at the booths; then Mission 2's steps 6 and 7; then
  a Mission 3 brief.

**This run (2026-11-21, the rain as real rain at night, step 4, #354):**
- **Built:** see `docs/PHASE_BRIEF.md`'s step 4 line under "Revision 2026-11-21 (Phase 2, the
  rain as real rain at night (#354), step 1 built)" and `CHANGE-BRIEF.md` revision 16. Files:
  `game/effects/headlight_rain.tscn` (new), `scatter_particle.gdshader` (`back_scatter`), the six
  lamp-rain scenes, `van_presentation.gd` (`_headlight_rain`, `RainStop`, `rain_backlit`),
  `beam_rain.gdshader` deleted, `game/tests/test_headlights.gd`, `test_oncoming_van.gd`,
  `test_lamp_rain_config.gd`, `tools/captures/capture_rain_views.gd` (a view from in front).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/rain/step4/g5 scripts/run-test.sh` on
  `test_headlights.gd` 32/32, `test_oncoming_van.gd` 21/21, `test_lamp_rain_config.gd` 588/588,
  `test_gate_light.gd` 6/6, all exit 0. Mutations (`python3 -I
  logs/phase_2/realism/rain/step4/mutations/mutations_rain_step4.py <scratch> <out>`): eight exit
  1 (see its SUMMARY's note). Suites: `bash logs/phase_2/realism/rain/step4/suites/run_suites.sh
  <scratch>`: 63 runs exit 0, no script or shader errors, art check 0 failures
  (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** step 5, splashes. The author looks at the end; the GPU price at the mission's end
  (22,000 more drops while the lamps are on).

**This run (2026-11-21, the rain as real rain at night, step 3, #354):**
- **Built:** `CHANGE-BRIEF.md` revision 15. Files: `game/effects/scatter_particle.gdshader`
  (`far_pixels`, `far_sheen`), the five `lamp_rain_*.tscn`, `lamp_rain_flood_high.tscn` (new),
  `lamp_rain.gd` (`FLOOD_HIGH`), `compound.gd` (rain heights), `industrial_loop.gd`,
  `game/tests/test_lamp_rain_config.gd`, `test_gate_light.gd` (G6).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/rain/step3/g2 scripts/run-test.sh` on
  `test_lamp_rain_config.gd` 582/582, `test_gate_light.gd` 6/6, `test_lamp_rain_state.gd` 16/16,
  all exit 0. Mutations (`python3 -I
  logs/phase_2/realism/rain/step3/mutations/mutations_rain_step3.py <scratch> <out>`): eight exit
  1. Suites: `bash logs/phase_2/realism/rain/step3/suites/run_suites.sh <scratch>`: 63 runs exit 0, no script or shader errors, art check 0
  failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** step 4, rain in the van's headlights; 5, splashes. The author looks at the end; the
  GPU price at the mission's end.
- **Unverified:** the speckle of far floodlight rain and dotted near streaks (see the brief).

**This run (2026-11-21, the rain as real rain at night, step 2, #354):**
- **Built:** `CHANGE-BRIEF.md` revision 14. Files: `game/effects/scatter_particle.gdshader`
  (`near_fade`), the five `game/effects/lamp_rain_*.tscn`, `game/tests/test_lamp_rain_config.gd`.
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/rain/step2/g1 scripts/run-test.sh
  test_lamp_rain_config.gd 60` exit 0, 475/475. Mutations (`python3 -I
  logs/phase_2/realism/rain/step2/mutations/mutations_rain_step2.py <scratch> <out>`): five exit 1.
  Suites: `bash logs/phase_2/realism/rain/step2/suites/run_suites.sh <scratch>`: 63 runs exit 0, no script or shader errors, art check 0
  failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** step 3, rain from the light (the floodlight volumes at their heads, slow drops
  reaching the ground, the compound's four volumes slanting with the rest); 4 headlights;
  5 splashes. The author looks at the end; the GPU price at the mission's end.

**This run (2026-11-21, the rain as real rain at night, step 1, #354):**
- **Built:** see `CHANGE-BRIEF.md` revision 13 and `docs/PHASE_BRIEF.md`, "Revision 2026-11-21
  (Phase 2, the rain as real rain at night (#354), step 1 built)". Files:
  `game/effects/scatter_particle.gdshader`, the five `game/effects/lamp_rain_*.tscn`,
  `game/tests/test_lamp_rain_config.gd`, `tools/captures/capture_lookup.gd` and
  `capture_rain_views.gd` (new).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/rain/g1 scripts/run-test.sh
  test_lamp_rain_config.gd 60` exit 0, 470/470. Mutations (`python3 -I
  logs/phase_2/realism/rain/step1/mutations/mutations_rain_step1.py <scratch> <out>`): five exit 1.
  Suites: `bash logs/phase_2/realism/rain/step1/suites/run_suites.sh <scratch>`: 63 runs exit 0, no script or shader errors, art check 0
  failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** step 2, brightness and density in the light; then 3 (rain from the light, and the
  compound's four volumes' slant), 4 (headlights), 5 (splashes). The author looks at the end.
- **Unverified:** the GPU price (deferred to the mission's end at the author's word).

**This run (2026-11-21, Mission 2's audit, the compound gate's light, #353):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, Mission 2's audit: the
  compound gate's light (#353), built)". Files: `compound.gd`, `industrial_loop.gd`,
  `art/gates/led_flood/` (new), `art/gates/ATTRIBUTION.md`,
  `source_assets/sketchfab/28_led_flood/README.md`, `front_menu.gd` (credits),
  `game/tests/test_gate_light.gd` (new), `test_menus.gd`, `test_lamp_rain_state.gd`,
  `tools/captures/capture_gate_light.gd` (new).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/gate_light/g3 scripts/run-test.sh
  test_gate_light.gd 60` exit 0, 5/5; `test_menus.gd` 20/20; `test_lamp_rain_state.gd` 16/16;
  `test_compound.gd` 10/10. Mutations (`python3 -I
  logs/phase_2/realism/gate_light/mutations/mutations_gate_light.py <scratch> <out>`): nine exit 1
  (l9 through `scripts/run-test.sh` in a clone). Suites: `bash
  logs/phase_2/realism/gate_light/suites/run_suites.sh <scratch>`: 63 runs exit 0, no script or shader errors, art check 0
  failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Blender:** the export is in the default scene's collection `LEDFloodExport`; earlier imports
  are still in that scene.
- **Next:** the rain seen looking straight up, the run sheet handover; then steps 6 and 7, then a
  Mission 3 brief.
- **Unverified:** the floods have not been seen in motion from the van at the gate.

**This run (2026-11-21, Mission 2's audit, the docks, #352):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-21 (Phase 2, Mission 2's audit: the
  docks (#352), built)". Files: `dock_dressing.gd` (new), `transfer_building.gd`, `warehouse.gd`,
  `game/tests/test_docks.gd` (new), `tools/captures/capture_docks.gd` (new).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/docks/g2 scripts/run-test.sh test_docks.gd
  60` exit 0, 15/15; mutations (`python3 -I
  logs/phase_2/realism/docks/mutations/mutations_docks.py <scratch> <out>`): ten exit 1. Suites:
  `bash logs/phase_2/realism/docks/suites/run_suites.sh <scratch>`: 62 runs exit 0, no script
  or shader errors, art check 0 failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** the compound gate's light at night, the look-up rain, the run sheet handover; then
  steps 6 and 7, then a Mission 3 brief.
- **Unverified:** the number plates are too small to read from the far end of the shed's row
  (clear in the close stills).

**This run (2026-11-20, Mission 2's audit, the container yard, #351):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-20 (Phase 2, Mission 2's audit: the
  container yard (#351), built)". Files: `container_yard.gd`, `art/container_yard/`
  (`container_paint.gdshader`, `container_codes.png`, `container_panels.png`,
  `container_lines.png`, `container_marks.json`, `top_loader/` with its `ATTRIBUTION.md`),
  `tools/art/make_container_markings.py`, `source_assets/fonts/barlow_condensed/` (font and
  OFL), `source_assets/sketchfab/27_container_loader/README.md`, `front_menu.gd` (credits),
  `game/tests/test_yard_realism.gd` (new), `test_menus.gd`, `tools/captures/capture_yard.gd`.
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/yard/g5 scripts/run-test.sh
  test_yard_realism.gd 60` exit 0, 5/5; mutations (`python3 -I
  logs/phase_2/realism/yard/mutations/mutations_yard.py <scratch> <out>`): eight exit 1. Suites:
  `bash logs/phase_2/realism/yard/suites/run_suites.sh <scratch>`: 61 runs exit 0, no script or
  shader errors, art check 0 failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Also:** the overnight run (#350) was called off by the author before any code changed.
- **Next:** the docks; then the compound gate's light, the look-up rain, the handover; then
  steps 6 and 7.

**This run (2026-11-20, Mission 2's audit, the gates, #349):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-20 (Phase 2, Mission 2's audit: the
  gates (#349), built)". Files: `sliding_gate.gd` (new), `container_yard.gd`, `compound.gd`,
  `transfer_shed.gd`, `front_menu.gd` (credits), `art/gates/` (new: three Sketchfab models,
  `ATTRIBUTION.md`), `source_assets/sketchfab/24_..26_` READMEs, `game/tests/test_gates.gd`
  (new), `test_mission_two.gd`, `test_menus.gd`, `tools/captures/capture_gates.gd` (new).
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/gates/g4 scripts/run-test.sh test_gates.gd
  60` exit 0, 18/18; the rest as in the brief. Mutations (`python3 -I
  logs/phase_2/realism/gates/mutations/mutations_gates.py <scratch> <out>`): ten exit 1. Suites:
  `bash logs/phase_2/realism/gates/suites/run_suites.sh <scratch>`: 60 runs exit 0, no script or
  shader errors, art check 0 failures (`suites/SUMMARY.txt`). Committed on `develop` (not pushed).
- **Next:** the audit's container yard, then the docks, the rest; then step 6.
- **Unverified:** the gates moving have not been filmed.

**This run (2026-11-20, Mission 2's audit, the guard booths, #348):**
- **Built:** see `docs/PHASE_BRIEF.md`, "Revision 2026-11-20 (Phase 2, Mission 2's audit: the
  guard booths (#348), built)". Files: `guard_booth.gd`, `guard_lean.gd` (new),
  `game/shared/components/hand_turn.gd` (moved from the dock worker's folder),
  `transfer_shed.gd`, `compound.gd`, `the_wrong_cargo.gd`, `front_menu.gd` (credits),
  `art/booth/` (new: Poly Haven and Sketchfab models, `POLYHAVEN.md`, `ATTRIBUTION.md`),
  `tools/assets/guard_booth_assets.json`, `source_assets/sketchfab/19_..23_` READMEs,
  `game/tests/test_booths.gd` (new), `test_mission_two.gd`, `test_menus.gd`,
  `tools/captures/capture_booths.gd`, `film_booth_window.gd`, `film_gate_handover.gd`.
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/booths/green14 scripts/run-test.sh
  test_booths.gd 60` exit 0, 31/31; `test_mission_two.gd` 61/61; `test_compound.gd` 10/10;
  `test_menus.gd` 20/20 (`booths/green15`). Mutations: `booths/mutations*/` all exit 1 but r4.
  Suites: `bash logs/phase_2/realism/booths/suites/run_suites.sh <scratch>`: 59 runs exit 0, no
  script or shader errors, art check 0 failures (`suites/SUMMARY.txt`; the gate test's logs carry
  the known missing plank texture). Committed on `develop` (not pushed).
- **Blender:** the MCP add-on updated to 2.0 (`uvx mcp-for-blender install-addon`, the author's
  OK); libraries are switched per scene, so imports go in Blender's default scene.
- **Next:** the audit's gates, then the container yard, the docks, the rest; then step 6.
- **Unverified:** the run sheet does not visibly pass between them (not built).

**This run (2026-11-20, #330: rain in the cab and the passenger wiper's water, #345; the
windshield's water planned, #346):**
- **Found** (two window runs at the author's OK, `tools/captures/capture_330.gd`, stills in
  `captures/issue330/`): docked at bay 9 the cab stands under the dock front's rain; the moon
  roof's opening (cut by `convert_iveco.py`) has see-through glass, which a lamp rain's height-field
  collider never takes, so rain fell onto the seats. The passenger blade's line of water drew as
  pale flat tiles. Seen, not fixed: rain seen straight up points every way.
- **Built:** `MoonRoofCollider` under the glass (`van_presentation.gd`, `_moon_roof()`); the
  `PassengerLine` as a thin clear ridge (`game/effects/wiper_flick.tscn`, ten settings,
  `CHANGE-BRIEF.md` revision 12); new `game/tests/test_moon_roof_rain.gd`; new values in
  `game/tests/test_wiper_flick_config.gd`. Records: `docs/PHASE_BRIEF.md` (the #330 revision and
  the windshield's brief), the prompt log #345-#346.
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/issue330/red scripts/run-test.sh
  test_moon_roof_rain.gd 60` exit 1, 0/4 (before the fix); `.../green` exit 0, 4/4.
  `test_wiper_flick_config.gd` 441/451 (red), 451/451 (green); `test_wiper_flick_state.gd` 27/27,
  `test_lamp_rain_state.gd` 16/16. Mutations (`python3 -I
  logs/phase_2/realism/issue330/mutations/mutations_330.py <scratch> <out>`): six, all exit 1.
  Suites: `bash logs/phase_2/realism/issue330/suites/run_suites.sh <scratch>`: 57 runs exit 0,
  no script or shader errors, art check 0 failures (`suites/SUMMARY.txt`); the logs' missing
  `weathered_plank_siding_diff_2k.jpg` error was in the tail lamps' run too. Stills committed: the
  ones the records cite; the rest of `captures/issue330/` (222 MB) stays local, untracked.
- **Committed:** #330 on `develop` (not pushed). Step 0's capture (`capture_windshield.gd`) is
  written, not committed, not yet run.
- **Then the windshield's water, step 1 (#346):** step 0's stills (`captures/windshield/step0/`);
  the soak (a second wipe map, 8 s), blobs to the slide radius, merged patches, the world's lamps
  handed to the van by the app and the brightest eight caught in the water near them
  (`windshield.gdshader`, `van_presentation.gd`, `rain_physics.gd`, `windshield_wipe_map.gd`,
  `game/app/first_drive.gd`); `LOG_DIR=logs/phase_2/realism/windshield/step1e scripts/run-test.sh
  test_windshield_water.gd 60` exit 0, 11/11; nine mutations exit 1
  (`logs/phase_2/realism/windshield/mutations/`); suites
  (`bash logs/phase_2/realism/windshield/suites/run_suites.sh <scratch>`): 58 runs exit 0, no
  script or shader errors, art check 0 failures (`suites/SUMMARY.txt`). Committed on `develop`
  (not pushed), with `1_unwiped_ahead.png` and `2_sweep_04.png` of each stills pass; the other
  frames stay local, untracked.
- **Then steps 2-4 (#347, "yes finish all the steps and show me"):** the thick film smears the
  lamps down it (`wet_glass_streaked`, `rain_drops.gdshaderinc`), the ridge 9 mm and brighter, a
  thin film behind the blade; `test_windshield_water.gd` 14/14; five mutations exit 1
  (`windshield/mutations_step2/`); suites
  (`bash logs/phase_2/realism/windshield/suites_step2/run_suites.sh <scratch>`): 58 runs exit 0,
  no script or shader errors, art check 0 failures. The author liked the stills and asked to
  commit; committed on `develop` (not pushed).
- **New standing rule (#347):** before any work, look up real photos on the internet and compare
  my stills with them side by side; this windshield's depth is the baseline.
- **Next:** the rest of Mission 2's audit (booths, gates, container yard, docks, others), then
  step 6 (patrol guards, renders first). Seen, not fixed: rain seen straight up points every way.
- **Unverified:** the windshield's water in motion (stills only).
- **Unverified:** the stills are single frames; the author's own look comes last.

**This run (2026-11-19/20, fix 4 of the Mission 2 audit, the dock worker, #333-#343; not committed):**
- **Built:** the seal cutscene (`seal_cutscene.gd`); the seal log at its true size in his hands
  (it had been 1/100: the skeleton's scale, #337), its page and this van's row (BR 048, the seal's
  number, R.M.) and the tick drawn under his pen as he notes, shown as he sees it; at the van, all
  from one place 0.78 m out: he crouches (Rocketbox `m_crouch_in`/`m_crouch_out`, fetched, MIT)
  and lays the log wholly on the rear step, half rises and seals (hands on the hasp, elbows bent),
  checks it (tug, twist), crouches again, takes it up, hands it to his left hand and ticks it;
  walking, the log hangs at his side by its edge; bay 9's wheel guides start 1 m out from the dock
  face (`transfer_yard.gd`, the author's "Walkway, no step", #342) and his way runs between, clear
  of the seals, bollards and chock. One IK and one hand turn an arm (`hand_turn.gd`).
- **Dropped on the way:** a high step over the guide (#340, #341: leg IK over a standing clip read
  wrong), a carry before him on his palm (#341), a stoop (nothing needed it).
- **Files:** `dock_worker.gd`, `hand_turn.gd` (new), `worker_stair.gd` (new), `dock_worker.glb`
  (17 clips), `seal_cutscene.gd` (new), `first_drive.gd`, `driver.gd`, `transfer_shed.gd`,
  `transfer_yard.gd`, `dock_access.gd`, `dock_staging.gd`, `driving_hud.gd`, `test_dock_worker.gd`,
  `test_sealing.gd`, `tools/art/convert_rocketbox.py`, `tools/art/make_shed_signs.py`
  (`seal_log_page.png`, `shipping_label.png`), `tools/tests/check_first_drive_art.py`,
  `source_assets/rocketbox/` (crouch clips, README), `tools/captures/film_seal_cutscene.gd`,
  `tools/captures/capture_dock_worker_fix04.gd`; and, for the next step, `tools/art/make_tail_lamp_mask.py`.
- **Results (exact):** `LOG_DIR=logs/phase_2/realism/fix04_dock_worker/k_try2 scripts/run-test.sh
  test_dock_worker.gd 60 700` exit 0, 32/32; `test_sealing.gd` the same way exit 0, 15/15. Every
  suite (`bash logs/phase_2/realism/fix04_dock_worker/suites/run_suites.sh <scratch>`): 55 runs exit
  0 with no script or shader errors, the art check 0 failures (`suites/SUMMARY.txt`, run before
  the last two small changes, which both tests above cover). Mutations
  (`python3 -I logs/phase_2/realism/fix04_dock_worker/mutations/mutations_fix04.py <scratch> <out>`):
  47 in `mutations/run342/`, m30, m45 and m46 rerun in `run342b/`; 46 exit 1. m29 (the floor taken
  from a metre up) survives: his way now passes 0.47 m clear of the staged load it guarded.
- **Unverified:** the look of the final round has not been filmed (the author: "Later"); the
  film in `captures/seal_cutscene/` predates the walkway. The author's own look comes last.
- **Committed:** fix 4 as `eda1036` on `develop` (not pushed).
- **Then the tail lamps (#343, #344, built, not committed):** `tail_lamp.gdshader` (van's folder)
  with the lens's own texture and its masks (`tools/art/make_tail_lamp_mask.py` →
  `freight_van/art/iveco/tail_lamp_masks.png`): the red prism lens glowing in its own colours (stop
  5x tail, UN R7), the clear section's chrome reflector catching the red, amber for its own side's
  indicator, white in reverse; the converter's two cut pieces wear the same lamp (no gaps); the
  reversing band mesh dropped (`van_presentation.gd`); `test_dash_screen.gd`'s reversing check reads
  the lamps. `LOG_DIR=logs/phase_2/realism/tail_lamps/after4 scripts/run-test.sh test_tail_lamps.gd
  60 300` exit 0, 6/6; five mutations exit 1 (`tail_lamps/mutations/`); stills
  `captures/tail_lamps/` (the author: "Right, run suites + commit"); every suite rerun (see
  `tail_lamps/suites/SUMMARY.txt`).
- **Next:** #330, the rain the author saw "inside the cabin" and the passenger wiper's water
  (being found: so far no lamp rain volume reaches over the van's cab or the shed's floor; the
  author's image came from a stills camera at bay 9), then the rest of the audit, step 6.


**Last run:** Phase 2, step 2f part 1 (#243–#246), 2026-11-12, on the author's second Claude account:
step 2e's push finished (#243–#244), then, after the author watched the real-play capture and found
the stair jerky (#245), part A of the plan they approved with B and C (#246): Ethan smooth on foot.
**The push finished:** the jack's tiller cut from its mesh (Chassis, Steering, Tiller), tilting to
his hands and turning with A and D; upright behind it once rolling; pulling upright outside the van;
the rear doors open only where their swing is clear (G3); the dock front's rain 3.5 m deep.
**A:** under the dock stair's drawn steps, one hidden incline along its nosings (`dock_access.gd`,
`stair()`); near it Ethan's stair steps (`driver/stair_steps.gd`, `feet_flat.gd`, `ankle_watch.gd`):
his walk slowed to 76 steps a minute up and kept at its 116 down (Di Giulio et al. 2019: about 76
and 117), each foot set on its own tread by leg IK, one tread a step, heel lifting as his walk's,
hips lowered to the standing foot, the foot behind first after a stop; kerbs and single steps glide
his camera and model up and down over about a quarter second; his camera comes in at once, eases
back out, and eases in ahead of a rail his walk takes it behind (`driver.gd`). Measured first: the
old stair stalled him on its first tread up to 12 s, then jumped him 0.21–0.30 m a frame. Design
and results: `docs/PHASE_BRIEF.md`'s last revision; tasks in `docs/DEPOT_PLAN.md` (part 1,
continued). **Tests:** part 1's: `test_loading.gd` 22/22, `test_bay_nine.gd` 20/20, rain 455/455 and
16/16, eighteen mutations, the 33 suites (`logs/phase_2/step2f/part1/`). A's:
`LOG_DIR=logs/phase_2/step2f/part1_a/after scripts/run-test.sh test_stair.gd 60 300`, 1/15
(`part1_a/before/`) → 17/17, exit 0; fourteen mutations exit 1 on their own checks
(`part1_a/mutations/`, `mutations_part1_a.py` beside them; a fifteenth found an untested rule, which
was removed); every suite by `bash logs/phase_2/step2f/part1_a/suites/run_suites.sh <scratch>`
(three APFS workers, each run by `scripts/run-test.sh`): 34 runs exit 0 with the baseline's counts,
`test_stair.gd` 17/17, the art check 0 failures (`part1_a/suites/SUMMARY.txt`);
`HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import`: exit 0, no errors, the
new `.uid` sidecars, the real save folder unchanged. **Film:** `captures/stair/a/stair_up_and_down.mp4`
(44 s, Movie Maker, `tools/captures/capture_stair.gd`) and stills 01–04; the two raw AVIs beside them
(107 and 111 MB) are not for Git. **Changed (A):** `dock_access.gd`, `driver.gd`, new `stair_steps.gd`,
`feet_flat.gd`, `ankle_watch.gd` (and their `.uid`), `app/first_drive.gd` (gives Ethan the stair),
new `test_stair.gd`, new `tools/captures/capture_stair.gd`, the brief, the plan, the prompt log
(#245–#246), this note; with step 2e and part 1, **not committed**. **Rely on:** `develop` is 11
commits ahead of `origin/develop`, unpushed until A6 is graded; `stair_steps.gd`'s `STRIKES`,
`LIFTS`, `SIDES`, `ANKLE_UP`, `TOE_REACH` were measured from Ethan's Walking (31 frames) and must be
measured again if that clip changes; `test_stair.gd` takes about two minutes. **Unverified:** the
look in motion beyond the film; the lane's floor reads as dirt and the lane is dark (part 2).
**Then #249, 2026-11-13:** his legs crossed on the stair; each foot now lands under its own hip
(`stair_steps.gd`'s `SIDES` 0.103/−0.071, square to the flight, `_turn_with()` on the level; knee
poles over the feet in `driver.gd`); `test_stair.gd` 17/19 → 19/19 (S11), four mutations exit 1,
36 suite runs exit 0 (`logs/phase_2/step2f/part1_d/`); not yet filmed again. **Then #250:** the jack's handle went into his chest and face and his hands lay open on it;
new `driver/handle_clear.gd` (his back straightened clear of the handle, under the hold's roof) and
`driver/hand_grip.gd` (hands turned and closed round the loop), `push_gait.gd`'s `GRIP_STOOPED`
(0.47, 0.96), `pallet_jack.gd` gives the handle and its bars; `test_loading.gd` 23/24 → 25/25 (H11,
H12), six mutations exit 1, 36 suite runs exit 0 (`logs/phase_2/step2f/part1_e/`); not filmed. **Then #252-#253:** the rear doors' hinges (`_rear_hinges()`), the lift's pendant post moved to the
entry's far corner and made solid (`dock_lift.gd`), the rear camera as the view in reverse
(`_rear_view()`, `_follow_gear()`); R10, R11, H13, the dash check; 36 suite runs exit 0
(`logs/phase_2/step2f/part1_f/`). Five new Mixamo clips clone-copied into `source_assets/mixamo/`
(not yet converted): Running Up Stairs, Descending Stairs, Pull Heavy Object, Stand Up, Male
Sitting Pose; next, step 2 of #253 (the clips), then the seated sealer, the van's loading, the
depot. **Step 2 of #253 built (#254-#257, not committed):** the captured climb (`StairsUp`), the stair
rebuilt to 6 risers of 0.217 m on 0.25 m treads, the heavy pull in the hold (`PullBack`) with a
bend under the roof; `test_stair.gd` 28/28, `test_loading.gd` 27/27, 36 suite runs exit 0, art 0
failures (`logs/phase_2/step2f/part2_clips/`; `docs/PHASE_BRIEF.md`'s last revision). Descending
Stairs.fbx is a crouch; going down keeps the walk gait. The film's black frames were his camera backing through bay 9's open door (not the laptop's sleep): camera-only walls in the open dock doors (`_camera_wall()`, layer 8), `test_sealing.gd` 12/13 → 13/13. Films: `captures/stair/step2/stair.mp4`, `captures/loading/step2/the_whole_job.mp4` (made before the camera walls). Next: step 3, the dock worker seated by
the dock door (Stand Up, Male Sitting Pose, retargeted from Ch33 to Rocketbox). **Then #258-#259 (not committed):** Pallet5 moved to dock 8 (H14); the drive-in door filled by the plain shutter alone (E4); the pull's crouch under the door header; the rear doors' hinges made in Blender (`tools/art/build_van_hinges.py` into `freight_van/art/van_hinges.glb`, strap arm on the door, plate, lugs and capped pin on the body, at 0.52 and 1.65 m), R10 17/18 → 18/18, two mutations exit 1, the art check and `test_cockpit.gd` taught the new file, every suite in `logs/phase_2/step2f/part4_hinges/` (brief's last revision); stills in `captures/hinges/blender/` (`tools/captures/capture_hinges.gd`, windowed). **Then #260-#261:** the author did not want the hinges seen from outside; remade compact (a 0.03 m pad on the door, 0.039 m tall) in the finish of the door where each sits, the white paint above the lamp, the black trim below (R12, 19/19, two mutations exit 1, `logs/phase_2/step2f/part5_white_hinges/`; stills `captures/hinges/compact/`). The whole job's film still predates the camera walls. **Then step 3 of #253, part 1 (#263-#265, not committed):** bay 9's dock station (`dock_station.gd`): Poly Haven's Metal Office Desk along the edge rail east of the lift, Red Fox's Office Chair (Sketchfab, CC BY, `13_office_chair`, credited) in its kneehole, the seal log and pen cup on the desk; the drive-in lane floored in the shed's concrete at the apron's 0.02 m (`_lane_floor()`); new `test_dock_worker.gd` W1-W6 (6/6), Mission 2's E11 (55/55), the menus' credit (20/20), four mutations exit 1, suites in `logs/phase_2/step3/part1/`; stills `captures/dock_station/part1_built/`. The unused Plastic Monobloc Chair was removed (#266). Next: the worker seated (Rocketbox chair clips to fetch). **Then #266-#269 (not committed):** the plastic chair removed; the plan for step 5 brought forward written into the brief (#267; the author chose main street on the south valley road and the order shed, highway, town, #268); **part A built**: the shed's racking, stock, floor lines, joists, liner, ducts, sprinkler mains and aisle lights (`racking.gd`, `build_racking.py`, `build_shed_services.py`, `make_rack_textures.py`; `transfer_building.gd`'s staging row kept, its z 5 row moved onto the aisles), `test_racking.gd` 11/11, eight mutations exit 1, 37 suite runs exit 0 (`logs/phase_2/step5/partA/`), GPU price 1.52 ms (1.43-1.61) on power (`gpu_price/`), stills `captures/shed_racking/partA/`. Next: the author's look at part A, then part B (the forest highway), then C (main street). The dock worker's seating (step 3, part 2) waits behind them. **Then #270-#278 (not committed):** real light and the wet ground, toward the author's two photos of a rainy night: lighting options measured and shown labelled (`captures/lighting/compare/`; none kept); Rain Puddles V3 tried as it comes (`game/experiments/rain_puddles_v3/`); the new `wet_ground.gdshader` on the road, the depot yard and the dock apron (Lagarde's wet surfaces, drainage-placed puddles rippled at 0.08, V3's ripples and reflections combined, MIT, credited; the whole wet film reflecting, 1.2-2.0 ms), the road's strip carrying its place across as vertex colour, the lamps' cones four times their haze (`MIST_SCATTERING`); `test_wet_ground.gd` 5/5, five mutations exit 1, 38 suite runs exit 0 (`logs/phase_2/wet_ground/`). Not kept by the author: specular 1.0 and probes, glow, darker fog, lamps like real ones, a rougher film. Stills: `captures/wet_ground/` (trials) and `final/`. **Then #279:** committed as `641ba57` on `develop` (films left out), not pushed; **part B built (not committed):** the forest highway's roadside in `ghat_dressing.gd` (valley delineators at the MUTCD's spacings, a weathered leaning SPEED LIMIT 45 and a clean one, two deer crossings, mile markers 0 and 1, three branches, litter, the lay-by's bin), five sign cells in `make_road_signs.py`, Poly Haven litter (`tools/assets/roadside_assets.json`); `test_roadside.gd` 4/4, four mutations exit 1, suites in `logs/phase_2/step5/partB/`; stills `captures/roadside/partB/`. **Then #280-#281 (built, not committed):** the pale trunks traced to the low beam (full to 9 degrees each side); the author chose, from labelled stills, the measured US low beam (UMTRI-2004-23 medians in `tools/data/`, drawn by `tools/make_low_beam_pattern.py`, aimed 0.5 degrees down; high beams keep 2) and haze in the rain (`freight_van/beam_mist.gdshader`, a `Mist` box on each headlight, about 0.9 ms of GPU time); `test_headlights.gd` 28/28, six mutations exit 1, suites in `logs/phase_2/headlights/suites/`; stills `captures/headlights/`. **Rely on:** after changing an imported PNG, run `Godot --headless --path game --import`, because a test run does not re-import (the headlights test now catches a stale pattern). **Then #282 (built, not committed):** the headlamps lit as real ones (`freight_van/headlamp_lens.gdshader`: the clear cover, the projector on low, the reflector too on high), the measured US high beam with the low beam on (UMTRI-2001-19, `tools/data/`), aimed level, and the oncoming van given the same; **then #283:** the low beams aimed as UN R48 allows (cutoff -1.75%, `LOW_BEAM_TILT` -1.25), so the high beam's energy is 1,147 (decision C62); `test_headlights.gd` 32/32, eleven mutations exit 1, suites in `logs/phase_2/headlights/suites/`; stills `captures/headlights/r2/`. **Then #285:** committed as `2afcb81`; the Pacific Northwest roadside trees built (C63, not yet committed): `tools/art/convert_roadside_trees.py`, `tools/art/build_red_alder.py`, `tools/art/make_alder_bark.py`, `art/trees/`, `roadside_forest.gd`'s kinds; `test_roadside_trees.gd` 8/8, six mutations exit 1, suites in `logs/phase_2/trees/suites/`; GPU about 1.7 ms on battery (wants a run on power); stills `captures/trees/`. The asset fetcher now sends a generic client name. **Then:** trees committed as `52f4390`; part C built (C64, not yet committed): `town_station.gd` (the gas station and main street), `tools/art/convert_town_models.py`, `tools/art/make_town_signs.py`, `art/town/`; the forest leaves the plot's trees out without moving others (`cleared_after`); `test_town.gd` 8/8, six mutations exit 1, suites in `logs/phase_2/town/suites/`; stills `captures/town/`. **Rely on:** a new clearing added to the forest's `clearings` reshuffles every later tree (and so the struck man's fall and the oncoming van's start); pass it as `cleared_after` instead. **Then:** town committed (`c8ee987`); step 3 part 2 built (not yet committed): `dock_worker.gd` seated at the desk and his round by the stair with VVTT, five Rocketbox clips (`convert_rocketbox.py`'s `MOVING` bakes the xyz clips' root motion), `transfer_shed.gd`'s desk and stair ways; `test_dock_worker.gd` 12/12, `test_sealing.gd` 13/13, mutations exit 1, suites in `logs/phase_2/step3/part2/suites/`. **Rely on:** tests must leave the title screen (`_resume`) or the paused tree stops animations and walks. Next: step 4 (the van's loading and the lift, researched). **Then #286:** the dock worker committed (`282ac7f`); step 4's proposals shown (`captures/step4_proposals/labelled_step4.png`) and all four chosen; **built (C65, not yet committed):** the lift runs only while E is held at its pendant and stops when E is let go or Ethan leaves (`dock_lift.gd`'s `hold()`, `resume()`; `van_bay.gd`'s `operate_lift(holder)`, `_at_controls()`), the pendant's UP, DOWN and red stop and a looping 2.8 kHz beep; the jack pumped up a stroke per E from arm's length, the lever's 0.4 s at neutral, the step-in (`push_gait.gd`'s `step_in()`, `driver.gd`'s `push_step_in()`), the 1.2 s lowering; strapping by hand to the hold's new floor rings (`van_hold.gd`'s `_rings()`, `pallet_jack.gd`'s `strap()` returns true when done); five synthesized sounds (`source_assets/audio/loading/synthesize.py`, `game/features/audio/loading/`, `docs/AUDIO.md`), on the Ambience bus. **Tests:** `LOG_DIR=logs/phase_2/step4/after scripts/run-test.sh test_loading.gd 60 600` 25/30 (`before/`) → 33/33 (H15-H20), fifteen mutations exit 1 (`lift/mutations/`, `jack_straps/mutations/`), suites by `bash logs/phase_2/step4/suites/run_suites.sh <scratch>` (`suites/SUMMARY.txt`). **Rely on:** the beep loops only by its import (`lift_beep.wav.import`'s `loop_mode=2`); rerunning the synth keeps the imports; `test_loading.gd` counts a clip's settling from each segment's start. **Unverified:** the stroke, the step-in and the straps in motion beyond the stills (`captures/loading/step4/`); the rings' places on a real Daily; the beep's and the jack's loudness. Step 4's strap stills were not filmed (the author interrupted the filming; its restart was refused) and the author put #287 first (#288). **Then #287-#290:** the docking: the rear camera on the roof's edge tilted 45° (`van_presentation.gd` `REVERSE_CAMERA`/`REVERSE_TURN`), the guides worked out on the ground every frame (`parking_guides.gd`, `van` set by `_parking_guides()`), the red stop line `STOP_LINE` 0.10 m that `van_bay.gd`'s `DOCKED_WITHIN` reads, measured at its two bumpers; the hold, the sill (`sill()`, `floor_point()`, `body()`), the plate (`dock_lift.gd` keeps it on the live sill) and a loaded pallet following the body under load; the legs: the stair lets his feet go off the flight walking across (`stair_steps.gd` `leaving()`), feet aim where he goes, the climb only going up, the swing on its own arc, climbing in two stages, hips between his feet (`BETWEEN`), no `STAIR_BEND`, the crouch's watcher forgetting (`driver.gd`), each foot on its own side (new `stance.gd`). **Tests:** new `test_rear_camera.gd` 7/7 and `test_docking.gd` 5/5 (`LOG_DIR=logs/phase_2/docking/... scripts/run-test.sh <test> 60 600`), `test_stair.gd` 33/33, `test_loading.gd` 35/35, `test_on_foot.gd` 50/50, `test_bay_nine.gd` 20/20, `test_dash_screen.gd` 16/16; ten docking and seven legs mutations exit 1; suites in `logs/phase_2/docking/suites/` and `logs/phase_2/legs/suites/`. Stills `captures/docking/fixed/`, `captures/legs/fixed/`. **Rely on:** guides and the stop line are tested from `segments()`; `test_dash_screen.gd` asks the rear view to look back more than 0.6 (was 0.8); `test_bay_nine.gd` G4 uses `DOCKED_WITHIN`. **Unverified:** the look in motion; the stair's 70° knees going down; Ethan's jack keeps the deck's height in the settled van (about 1 cm). **Then #291:** step 4 and #287 committed together as `866fbab` on `develop` (they share files), not pushed. **Then #292-#294:** the author's checks moved to the end; step 5 of #253, part D, the shed's floor, built and committed on `develop` (#297, not pushed): new `shed_floor.gd` and `shed_floor.gdshader` in `industrial_loop/` (sawn joints, tyre marks, scuffs, oil, epoxy repairs and the wet reach painted into the floor's own material over Poly Haven's worn floor concrete), `transfer_building.gd` (the slab pieces `DockFloor1`-`3`, `PitFloor`, `LaneFloor` in it), `test_mission_two.gd` E11 taught the shader (`_textured()`), the GPU cases FL and FB (`gpu_price_depot.gd`, `gpu_price.py`). **Tests:** `LOG_DIR=logs/phase_2/step5/partD/after scripts/run-test.sh test_shed_floor.gd 60 300` 0/1 → 18/18; thirteen mutations exit 1 (`logs/phase_2/step5/partD/mutations/`); suites by `bash logs/phase_2/step5/partD/suites/run_suites.sh <scratch>` (`suites/SUMMARY.txt`); the headless import exit 0 (`import/`). **Rely on:** Godot imports a normal map with x and y only, so a shader sampling one must rebuild z; the floor's map follows `racking.gd`'s rows and `dock_staging.gd`'s places through constants mirrored in `shed_floor.gd`, and `test_shed_floor.gd` fails if they part. **Unverified:** the GPU price, which the author put after the whole of Mission 2 (#296: one windowed run on power then, not one per part); the look in motion; stills `captures/shed_floor/partD/` beside `before/`. **Then #297-#298:** part D committed (`37c37bf`); part E, overhead and on the walls, built and committed on `develop` (#299, not pushed): new `shed_fitout.gd` (six unit heaters with rods, struts, flues and gas; two 20 ft fans turning at 15 rpm; three sprinkler mains over the staging and the cross-aisle; ladder trays; each dock's number, control station, operator and conduit; the side door's time clock, card racks and notice board with six posters), `transfer_building.gd` (`_fitout()`, `DockSignalInside1`-`8`), new `tools/art/build_shed_fitout.py` (`art/fitout/shed_fitout.glb`) and `tools/art/make_shed_signs.py` (its five PNGs), GPU case FE. **Tests:** `LOG_DIR=logs/phase_2/step5/partE/after scripts/run-test.sh test_shed_fitout.gd 60 300` 0/1 → 23/23; sixteen mutations exit 1 (`logs/phase_2/step5/partE/mutations/`); `bash logs/phase_2/step5/partE/suites/run_suites.sh <scratch>`: 45 runs exit 0, art 0 failures. **Rely on:** in a Blender script, give faces their materials from each new part's own vertices (`link_faces`), never by counting faces: the export's order is not the build's; a wall part seen from its front (-z) has its right at -x. **Unverified:** the GPU price (after the mission, #296); the fans in motion; stills `captures/shed_fitout/partE/`. **Then #299-#300:** part E committed (`100a085`); part F, the safety and work kit, built and committed on `develop` (#301, not pushed): new `shed_kit.gd` (the strip's lights, the west exit with its door, landing and stair outside, lit EXIT signs, emergency lights, eight extinguishers with signs, the charging bay with eyewash and spill kit, six aisle mirrors, first aid, the baler, bales, bins, hand trucks, wrap stand, the walkway crossing and traffic signs), `transfer_building.gd` (`DockFloor4` over the strip, `WEST_EXIT` cut in the west wall, `_kit()`), `shed_floor.gd` (the strip), new `tools/art/build_shed_kit.py` (`art/fitout/shed_kit.glb`), `make_shed_signs.py`'s safety signs, GPU case FK. **Tests:** `LOG_DIR=logs/phase_2/step5/partF/after scripts/run-test.sh test_shed_kit.gd 60 400` 0/2 → 17/17; `test_shed_floor.gd` 18/18 on the wider floor; sixteen mutations exit 1 (`logs/phase_2/step5/partF/mutations/`); `bash logs/phase_2/step5/partF/suites/run_suites.sh <scratch>`: 46 runs exit 0, art 0 failures. **Rely on:** `test_shed_kit.gd` measures travel on a 0.5 m grid round what is solid; a new solid in the shed must be added to `shed_kit.gd`'s `solids()` or the test's blocked list to be counted. **Unverified:** the GPU price (after the mission); stills `captures/shed_kit/partF/`. **Then #301-#303:** part F committed (`ef2b50b`); part G, the shed at work, built and committed on `develop` (#304, not pushed): new `game/features/vehicles/forklift/forklift_truck.gd` and `look_travel.gd` (the working forklift, its driver, his IK and his look back), `dock_staging.gd` (the truck and its `PutawayLoad`), `convert_depot_models.py` (the carriage cut; `forklift.glb`), `convert_rocketbox.py`'s `forklift_driver` job (`game/features/characters/forklift_driver/`, `source_assets/rocketbox/Construction_Male_07/`), `dock_worker.gd` (`go_scan`, `scanned`, `lift`), `transfer_shed.gd` (`forklift`, the scan's trigger), new `shed_sounds.gd` and `source_assets/audio/shed/synthesize.py` (ten WAVs), `driving_audio.gd` (`shelter`), `app/first_drive.gd`, the credits (`front_menu.gd`, `test_menus.gd`), `docs/AUDIO.md`, the attributions. **Tests:** `LOG_DIR=logs/phase_2/step5/partG/after scripts/run-test.sh test_shed_work.gd 60 1200` 0/1 → 25/25 (about six minutes: two trips); seventeen mutations exit 1 (`logs/phase_2/step5/partG/mutations/`); `bash logs/phase_2/step5/partG/suites/run_suites.sh <scratch>`: 47 runs exit 0, art 0 failures. **Rely on:** a skeleton's bones read outside `skeleton_updated` are the pose before its modifiers; the forklift works only while the camera is within 60 m (tests that read it at the start find it parked); new looping WAVs need `loop_mode=2` in their imports. **Unverified:** the GPU price (after the mission); the look and sound in motion; the driver's hands high on the wheel; stills `captures/shed_work/partG/`. **Then #304-#309:** part G committed (`1553577`); part H, the yard at night, built and committed on `develop` (#310, not pushed): new `yard_vehicles.gd` (trailers at docks 1-3, a dropped trailer and the coupled 1980 tractor in the trailer bays, the box truck, the sedan and the covered car, the dumpsters by the east wall, each solid), `transfer_shed.gd` (`YardVehicles`), `convert_depot_models.py`'s jobs `trailer`, `tractor`, `box_truck`, `dumpsters` (`art/depot/`), the credits ("THE YARD AT NIGHT", `test_menus.gd`), GPU case YV. **Tests:** `LOG_DIR=logs/phase_2/step5/partH/after scripts/run-test.sh test_yard.gd 60 300` 0/1 → 13/13; twelve mutations exit 1 (`logs/phase_2/step5/partH/mutations/`); `bash logs/phase_2/step5/partH/suites/run_suites.sh <scratch>`: 48 runs exit 0, art 0 failures. **Rely on:** slim a heavy model before cutting parts from it, and cut by place, not by loose parts (the trailer took minutes the other way and seven seconds this way). **Unverified:** the GPU price of D-H (after the mission, #296); stills `captures/yard/partH/`. With H, step 5 of #253 is built; next: the rest of Mission 2. **Then #310-#312:** part H committed (`d6cf6e7`); Mission 2's step 4, the container yard and the swap, built (not committed): new `industrial_loop/container_yard.gd` (`ContainerYard`: the fence, the cantilever gate and its keypad, 88 ISO containers, two masts, the bay, the dark van, `key_in()`, `in_bay()`, `swap()`, `restore_swapped()`), new `chain_link_fence.gd`, new `tools/art/build_containers.py` (`art/container_yard/containers.glb`), `make_shed_signs.py`'s `no_entry.png`, `industrial_loop.gd` (`CONTAINER_YARD_PLOT` flat and `cleared_after`, the nine Phase 1 boxes and the railing east of x 60 gone), `van_presentation.gd` (`set_paint()`, `paint()`, `exterior()`, `paint_model()`), `the_wrong_cargo.gd` (stage 1 to the yard, the keypad by E, the swap saving stage 2, `DARK_VAN`), `app/first_drive.gd` (`cargo.yard`), GPU case CY (0.8 ms †). **Tests:** `LOG_DIR=logs/phase_2/mission2_step4/after scripts/run-test.sh test_container_yard.gd 60 400` 0/1 (b0) → 17/17; twenty mutations exit 1 (`logs/phase_2/mission2_step4/mutations/`); `bash logs/phase_2/mission2_step4/suites/run_suites.sh <scratch>`: 49 runs, 48 exit 0 and `test_roadside_trees.gd` T8 7/8, its baseline then lowered for the yard's 81 trees and 28 saplings (every other collider unchanged, `trees/`) → 8/8; `test_collision.gd` 44/44 and `test_hit_speeds.gd` 12/12 after the last change; art 0 failures; the headless import exit 0. `test_sealing.gd` H6 and `test_mission_two.gd`'s Continue now expect step 4's objective and the dark van at stage 2. **Rely on:** a test reloading a save must leave the title by `_begin` (Continue), since `_resume` leaves the van at the title's place; the yard's parked dark van takes the van's own box only once the mission `watch()`es it. **Unverified:** the GPU price (after the mission); the far fence reads as a pale wall; stills `captures/container_yard/step4/`. Committed on `develop` (#313), not pushed. Next: steps 3 (S4), 5 (S1), 6-8. **Then #314-#315:** step 5 planned (the brief's revision "written before any code") and chosen: both warehouses rebuilt, another guard, built as written; **part A built (not committed):** new `industrial_loop/compound.gd` (`WarehouseCompound`: the stepped fence round both warehouses, the paving, the driveway, the cantilever gate, the stop line, the booth's kerbed island and bollards, `hand_run_sheet()`, `vehicle_at_booth()`, `vehicle_through()`, `DOOR` 3), new `guard_booth.gd` (the shed's booth as a helper; the shed keeps its copy), `convert_rocketbox.py`'s job `compound_guard` (Security_Female_01 seated, her pistol cut by `drop_parts()`; `game/features/characters/compound_guard/`; sources in `source_assets/rocketbox/Security_Female_01/`, gitignored, listed in its README), `industrial_loop.gd` (`COMPOUND_PLOT`, `COMPOUND_DRIVE_PLOT`, `_compound()`), `the_wrong_cargo.gd` (`compound`, `_to_the_compound()`, E at the booth), `app/first_drive.gd`, the credits (`front_menu.gd`, `test_menus.gd`), `test_roadside_trees.gd` T8's baseline. **Tests:** `LOG_DIR=logs/phase_2/mission2_step5/partA/after scripts/run-test.sh test_compound.gd 60 300` 0/1 → 10/10; sixteen mutations exit 1 (`partA/mutations/`); `bash logs/phase_2/mission2_step5/partA/suites/run_suites.sh <scratch>`: 50 runs, 49 exit 0 and T8 7/8 → 8/8 after its baseline (`partA/trees/`), collision 44/44, hit speeds 12/12, art 0 failures; `test_menus.gd` 20/20. **Rely on:** a test reading the objective must read the HUD's `_objective` and `_detail` labels: the mission emits `objective_changed` only when it changes, before a test can connect. **Unverified:** stills `captures/compound/partA/`; her pistol left out pending the author's word. Committed on `develop` (#316), not pushed. Next: part B (both warehouses rebuilt, heights kept: 9.99 m and 10.53 m) and part C. **Then part B built (not committed):** new `industrial_loop/warehouse.gd` (a tilt-up concrete warehouse: walls with the dock face, joints, reveals, parapet and coping, roof deck and units, docks with the shed's door and seal models, bumpers, signals, numbers, dock lights, wall packs, the man door's landing, stair, rails and guard, the FDC and key box, scuppers and downpipes; `dock_openings()`, `panel_joints()`, `handrail_heights()`), `compound.gd` (`build_warehouses()`, `DOCK_XS`, `MAN_DOOR_XS`), `industrial_loop.gd` (`COMPOUND_WAREHOUSES` not drawn, their draws and clearings kept; `warehouse_heights`). **Tests:** `LOG_DIR=logs/phase_2/mission2_step5/partB/after scripts/run-test.sh test_warehouses.gd 60 300` 0/1 → 21/21; nineteen mutations exit 1 (`partB/mutations/`); `bash logs/phase_2/mission2_step5/partB/suites/run_suites.sh <scratch>`: 51 runs exit 0, art 0 failures. **Rely on:** skipping a Phase 1 building's drawing must keep its `_random` draws and its clearing, or every later random placement and the forest move. **Unverified:** stills `captures/compound/partB/`. Committed on `develop` (#317), not pushed. Next: part C (door 3 open and lit inside, the court marked, the yard dressed, the dock judged, stage 3). **Then part C built (not committed):** `warehouse.gd` (`open_dock()`, `set_docked()`, `open_bumpers()`, `_raise()`, `_court()`, `_inside()`: the open door in its tracks with a camera wall, the floor at 1.22 m over the whole inside, the leveller, two pallet loads by `dock_staging.gd`'s `_cartons()`, rack ends, a high bay light; numbers and guide lines on the court), new `dock_judge.gd` (bay 9's judgement alone), `compound.gd` (`OPEN_DOCK`, `judge`, `door_house()`, `_dress()`: floods, trailers, pallet stacks, forklift, dumpsters), `the_wrong_cargo.gd` (`AT_DOOR_THREE`, `_judged()`, `restore_place()`, the misses at door 3, stage 3), `app/first_drive.gd` (`restore_place()` after Continue's recover), GPU case CP (1.0 ms †). **Tests:** `LOG_DIR=logs/phase_2/mission2_step5/partC/after scripts/run-test.sh test_loading_bay.gd 60 450` 0/1 → 10/10 (about three minutes); nineteen mutations exit 1 (`partC/mutations/`); `bash logs/phase_2/mission2_step5/partC/suites/run_suites.sh <scratch>`: 52 runs exit 0, art 0 failures. **Rely on:** `freight_van.gd`'s `recover()` shuts the rear doors, so a place that needs them open restores them after (`restore_place()`); a Godot light's energy falls with the square of distance, so a flood 20 m off needs about fifty times a dock light's (energy 40 against 3). **Unverified:** stills `captures/compound/partC/`; the van's 0.6 m floor at a 1.22 m dock. With part C, step 5 is built. Committed on `develop` (#318), not pushed. Next: step 6 (the escape), planned before any code. **Then #320-#321:** none of Rocketbox's men suit the patrols (step 6 waits for another source); a realism audit of Mission 2 shown. **Known bug (confirmed, not fixed):** `container_yard.gd` opens its gate only by `key_in()` from the outside stop line, and at stage 2 the mission offers E only at the compound, so the dark van cannot leave the yard after the swap; `test_container_yard.gd` and `test_loading_bay.gd` move the van past the gate and miss it. A real yard has a free-exit loop. **Then #322 ("FIX ALL ONE BY ONE"), fix 1 built (not committed):** the shed's barrier had no way out either; a free-exit loop inside each (`transfer_shed.gd` and `container_yard.gd`'s `EXIT_LOOP`, `_on_exit_loop()`, `_exiting`; `container_yard.gd`'s `exiting()`; WAIT FOR THE GATE in `the_wrong_cargo.gd`). **Tests:** `LOG_DIR=logs/phase_2/realism/fix01_free_exit/after scripts/run-test.sh test_free_exit.gd 60 320` 2/6 → 6/6; seven mutations exit 1; `bash logs/phase_2/realism/fix01_free_exit/suites/run_suites.sh <scratch>`: 53 runs exit 0. **Rely on:** the forklift model has four wheels (two drive at the front, 0.64 m; two steer at the back, 0.55 m; wheelbase 1.46 m), its steering wheel a separate ring of parts 0.26 m across at (0, 1.415, -0.405) on an axis (0, -0.71, 0.71), its mast channels at z 0.37-0.53 (scratch inspection of `09_forklift`); `forklift_truck.gd` drives it as a three-wheeler pivoting on its front axle. Committed on `develop` (#323), not pushed. Next: fix 2, the forklift. **Then #323-#324, fix 2 built (not committed):** the forklift as the four-wheel rear-steer truck it is: `convert_depot_models.py`'s `forklift` job cuts `SteeringWheel`, `DriveWheelL`/`R`, `SteerWheelL`/`R` and `Mast` free, each with its origin at its pivot, the `Carriage` on the mast (`forklift.glb`, 7786 triangles in 8 parts); `forklift_truck.gd` plans each turn from v·tan(δ)/L (L 1.461 m), the steer wound at 1.5 turns a second at most to 2.25 turns at lock, filleted into the legs, cusps swung backing, setting off by a bisected arc; Ackermann steer wheels (the inner 75 degrees), every wheel rolling, the mast tilted back 4 degrees loaded, lift 0.35 m/s and lowering 0.5 m/s, the spot lit whenever it moves; a spinner knob added, his left hand on it, his right on the lever or (backing) the overhead guard's post, his chest turned 30 degrees (`look_travel.gd`, now before the arms' IK); the putaway into floor bay FS-01 (`dock_staging.gd`'s `_floor_bay()`, the author's choice #324: aisle 03 is 3.81 m, a right-angle stack needs about 4.2 m), the rounds along the cross-aisle with the horn at aisle 05's mouth. **Tests:** `LOG_DIR=logs/phase_2/realism/fix02_forklift/d_after scripts/run-test.sh test_forklift.gd 60 900` 0/2 (`a_before/`) → 13/13; `test_shed_work.gd` 25/25 (its floor place, horn place and W10's trigger changed, each written in it); sixteen mutations exit 1 (`mutations/`, `mutations_fix02.py`); `bash logs/phase_2/realism/fix02_forklift/suites/run_suites.sh <scratch>`: 54 runs exit 0, art 0 failures; the headless import exit 0. **Rely on:** the truck's API `steer()`, `steer_wheels()`, `steering_turns()`, `tilt()`, `rolled()`, `knob_point()`, `grips()`, `chest_turned()`; turns are sampled at each turn's own spacing (sampling them at the legs' spacing spun the wheel 1.73 turns a second); FS-01's middle at (-48.0, 9.1), 3.24 m from the dock's edge. **Unverified:** the look in motion; the right hand's lever and post points set by eye; stills `captures/forklift/fix02/` (`tools/captures/capture_forklift.gd`, windowed). Next: fix 3, the pallet jack. **Then #325 (fix 2 committed, `230ba34`) and #326-#327, fix 3 built (not committed):** bay 9's pallet jack as a real one: `convert_depot_models.py`'s `pallet_jack` job cuts `SteerWheels` (in `Steering`), `RollerL1`/`L2`/`R1`/`R2` and `BogieL`/`R` (in `Chassis`), each bogie about its rollers' middle (`pallet_jack.glb`, 10 parts); `pallet_jack.gd`: lowered 24 mm (forks' tops 91 mm), the frame rising 76 mm over four strokes, the load once the forks meet it (36 mm) and 40 mm clear at the fourth, wheels and rollers on the floor (`_frame()`, `_load_lift()`); A and D swing the steering unit to 105 degrees at 120 degrees a second, easing back when let go (#326), no faster than half his pace carries him round and only 10 degrees standing (#327, no sidestep clips); it turns about its rollers' line at v·sin(δ)/L (`_rolled()`); every wheel rolls (`_roll()`); Ethan's walk stops when he is stopped 0.15 s; `driver.gd`'s `push_step()` no longer presses him down on the floor (it held him at the bridge plate's edge). **Tests:** `LOG_DIR=logs/phase_2/realism/fix03_pallet_jack/d_after scripts/run-test.sh test_pallet_jack.gd 60 700` 0/9 (`a_before/`) → 11/11; `test_loading.gd` 35/35 (H18 reads the forks; its driver steers the swinging handle in proportion, easing off, and steers the pull out; each written in it); seventeen mutations exit 1 (`mutations/`); `bash logs/phase_2/realism/fix03_pallet_jack/suites/run_suites.sh <scratch>`: 55 runs exit 0; `python3 -I tools/tests/check_first_drive_art.py` 0 failures after it was taught the jack's new parts. **Rely on:** a test driving the jack must steer its handle as a driver does, not hold A or D for any error; the rig's `_pace` and `_reach` give the swing's limit. **Unverified:** the look in motion; standing he slides round the 10-degree shuffle without stepping; stills `captures/pallet_jack/fix03/` (`tools/captures/capture_pallet_jack.gd`, windowed). Next: fix 4, the dock worker. **Then #328 (fix 3 committed, `f5fb63b`) and #329, fix 4 built (not committed):** bay 9's dock worker: seven more Rocketbox clips (walk start and stop, four turns, taking documents; `convert_rocketbox.py`); new `dock_worker/worker_stair.gd` (a tread a step at 117 and 76 steps a minute, legs' IK onto the treads, his rail-side hand on the rail by arm IK, his body 3 cm under his lower tread); `dock_worker.gd` (pace up at 2.8 m/s², down over his last metre, corners rounded with a 0.4 m lookahead and slowed for, turns on the spot by clip, the log in his right hand going out and his left coming back, the bolt seal and a pen in his right hand, the scanner dark but for a 0.4 s red line to a shipping label and a 0.2 s green flash at the beep, `use_stair()`, `aim_end()`); `dock_access.gd`'s `rail_top()`; `dock_staging.gd`'s two shipping labels on every load (`shipping_label.png`, `make_shed_signs.py`); `transfer_shed.gd`'s worker ways moved (0.2 m toward the stair's rail, and between the dock face and the wheel guides). **Tests:** `LOG_DIR=logs/phase_2/realism/fix04_dock_worker/d_after scripts/run-test.sh test_dock_worker.gd 60 400` 12/18 (`a_before/`) → 19/19; `test_sealing.gd` 13/13 (its window 90 s, written in); seventeen mutations exit 1; `bash logs/phase_2/realism/fix04_dock_worker/suites/run_suites.sh <scratch>`: 55 runs exit 0; the art check 0 failures after it was taught his fifteen clips. **Rely on:** bones read in `_physics_process` are before the IK; read posed bones in `skeleton_updated`; his round takes about 70 s. **Unverified:** the look in motion; the scanner not raised; Rocketbox's stand-up clip dips his left toe 0.16 m under the floor (found, not fixed). Stills `captures/dock_worker/fix04/` (`tools/captures/capture_dock_worker_fix04.gd`). **Then #330:** the author found the passenger wiper's water unrealistic and rain inside the cabin looking up (from the stills run's window); to be reproduced and planned. **Then B and C, approved (#247, "okay proceed"), 2026-11-12 to 13:** B, the rear doors by Ethan's
hands (`freight_van/rear_door_hands.gd`; `driver.gd`'s `handling`, `door_step()`, `door_hand()`,
a lean for reach; `freight_van.gd`'s `open_rear_doors()`, `close_rear_doors()`,
`rear_doors_busy()`, `rear_door_hold()`, `rear_door_angles()`, signal `rear_door_sounded`; the
mission and the app call them and ignore E while he works): right door by its handle pulled to 65°,
walked round, pushed on to its stay; the left by its edge; closing the left first, tugged off its
stay from past its edge, walked shut onto its latch; sounds `door_latch.wav` and `door_stay.wav`
added to `synthesize.py` (the other nineteen byte for byte), `docs/AUDIO.md`. C: the objective
only goes on (`the_wrong_cargo.gd`, the jack's `on_lift()`); `tools/captures/capture_loading.gd`
rewritten to play the whole job by real play from the court, stills from a hidden SubViewport
camera, `frames` argument logs frame times. **Tests:** `LOG_DIR=logs/phase_2/step2f/part1_b/after
scripts/run-test.sh test_rear_doors.gd 60 300` 6/14 (`part1_b/before/`) → 16/16; thirteen
mutations exit 1 (`part1_b/mutations/`, two untested rules removed); `test_bay_nine.gd` 20/20 and
`test_sealing.gd` 11/11 now wait for the job (`DOORS_BY_HAND`); `test_loading.gd` 22/23
(`part1_c/before/`) → 23/23 (H10); C's two mutations exit 1 (`part1_c/mutations/`); every suite,
`bash logs/phase_2/step2f/part1_c/suites/run_suites.sh <scratch>`: 36 runs exit 0, art 0 failures
(`part1_c/suites/SUMMARY.txt`; H10's last tightening, a test-only change, rerun alone 23/23).
**Film:** `captures/loading/c/the_whole_job.mp4` (222 s, Movie Maker); stills
`captures/loading/c_realtime/` (33, real time); the raw `captures/loading/c/job.avi` (622 MB) is
not for Git. **Frame rate, real time, 60 Hz, vsync on:** court 55.9 fps, backing onto bay 9 47.2,
stair 59.5, dock and hold 59.7, closing and seal 57.0 (`logs/phase_2/step2f/part1_c/capture/
realtime.log`). **Next:** the author's look at the film and OK to commit step 2e, part 1 and A–C
(label "(agent)", no co-author trailer, no push); whether to turn on physics interpolation (a
`project.godot` change, the author's OK) and bring the yard within budget; then parts 2–4 from
the models' shortlist (Blender's add-on must be connected to fetch the Sketchfab ones).

**Before it:** Phase 2, step 2e finished: Ethan's push and stop (#236–#240), 2026-11-12, on the
author's second Claude account. The author downloaded Mixamo's Pushing, Push Stop and Crouch Walk
Forward for Ch33 (#238); Claude Code moved them, at their word, from the author's Downloads into
`source_assets/mixamo/` (#239), measured them frame by frame and rendered five stills with the jack;
the author approved the plan (#240, C59). Converted with `tools/art/convert_mixamo.py -- ethan`
(Ethan alone): `Push` in place and `PushStop` with its travel taken out at knots every six frames;
his six other clips, mesh and skin are byte for byte as before and `pedestrian.glb` is untouched;
Crouch Walk Forward is not used. His new gait (`push_gait.gd`) plays them at the pace the load goes:
Pushing 1.5 times faster on the dock and the lift (0.566 m/s), its own 0.377 m/s in the hold, a slow
start (0.45 m/s²); the jack runs out from 1.17 m to arm's length (1.50 m); both wrists held on the
handle's loop by two-bone IK; let go of outside, Push Stop from the step he is on, the load rolling
on, then he stands and lets go; in the hold he holds Pushing's own planted frames, stooped; against
something he finishes his steps up to the handle; pulling, he steps in and walks back outside, and
plays Pushing backward in the hold. **Changed beyond the plan, for the author to check:** A and D
steer only as the jack rolls; the strap's reach is 1.2 m (was 1.0 m); while pushing, his pace is the
same on slopes and never more across the floor than his step. Design and results:
`docs/PHASE_BRIEF.md`'s last revision ("step 2e: Ethan's push and stop, built"); tasks at the end of
`docs/DEPOT_PLAN.md`. **Tests** (`logs/phase_2/step2e/`):
`LOG_DIR=logs/phase_2/step2e/push_after7 scripts/run-test.sh test_loading.gd 60 450`, 16/21
(`push_before/`) → 21/21, exit 0, and again 21/21 on the final code (`push_final/`), after a last
rename that changed no behaviour and came after the mutations and suites;
`python3 tools/tests/check_first_drive_art.py`, 1 failure → 0; ten mutations exit 1 on their own
checks (`push_mutations/mutations_summary.txt`, its script beside it); every suite, each as
`LOG_DIR=logs/phase_2/step2e/push_suites scripts/run-test.sh <test>.gd <fps> 450` for the 33 runs,
then the art check (`push_suites/SUMMARY.txt`, `run_suites.sh` beside it): all exit 0 with the
baseline's counts, `test_loading.gd` 21/21; no SCRIPT or SHADER ERROR; the struck man's fall did not
move (hips 2.4 m out). `HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import`:
exit 0, no errors, the new `push_gait.gd.uid`, the real save folder unchanged. **Changed:**
`tools/art/convert_mixamo.py`, `ethan.glb`, new `driver/push_gait.gd` (and its `.uid`), `driver.gd`,
`pallet_jack.gd`, `test_loading.gd`, `check_first_drive_art.py`, `source_assets/mixamo/README.md`
(the three new FBX files there are ignored by Git), `SOURCES.md`, `characters/ATTRIBUTION.md`,
`docs/PHASE_BRIEF.md`, `docs/DEPOT_PLAN.md`, `docs/DESIGN_DECISIONS.md` (C59), the prompt log
(#236–#240), this note; with step 2e's first run below, **not committed**. **Rely on:** `develop` is
11 commits ahead of `origin/develop`, unpushed until A6 is graded; `STOP_TRAVEL` in `push_gait.gd`
must match the knots the converter prints, or his feet slide in the stop; `test_loading.gd` takes
about five minutes (450 s timeout). **Unverified:** every look (nothing drawn yet): his lean, his
grip, the stop, the hold; his feet slide sideways a little while steering; his palms sit up to 5 cm
off the bar in a push's first 0.3 s from the close stance. **Next:** the stills (a game window: tell
the author first), then the author's OK to commit step 2e.

**Before that:** Phase 2, step 2e built (#230–#235), 2026-11-11, on the author's second Claude
account: the load and the seal at bay 9, so Mission 2 plays from the gate to its "loaded"
checkpoint. Ethan goes in by the shed's side door and up the stair, works the lift from its
pendant (its 0.91 m bridge plate resting on the van's rear sill, through a passage cut under bay
9's door to a 0.4 m sill), rolls the pallet on with the dock's pallet jack, rides down, pushes it
into the van's measured hold stooping behind it (#231) against the bulkhead, straps it and pulls
the jack out, the van settling on both axles; then the chock out, a pull forward of 2.5 m, the
doors shut, Rocketbox's `Construction_Male_08` (C58) walking out to seal them, Ethan's check of
the seal's number against the run sheet's, and stage 1 saved; a reload puts the van in front of
bay 9, loaded and sealed. Design and results: the last revision of `docs/PHASE_BRIEF.md` ("step
2e: the load and the seal, built"); tasks at the end of `docs/DEPOT_PLAN.md`. **Tests**
(`logs/phase_2/step2e/`): `test_loading.gd` 1/5 → 16/17 (its one failure, Ethan's stoop, waits
for the clips); the new `test_sealing.gd` → 11/11; Mission 2 54/54, bay 9 19/19, the menus 20/20,
the art check 0 failures; sixteen of seventeen mutations exit 1 on their own checks, the
seventeenth removed an allowance that proved unneeded (`mutations_summary.txt`). Every suite,
each as `LOG_DIR=logs/phase_2/step2e/suites scripts/run-test.sh <test>.gd <fps> 450` for the 33
runs (the 31 before, `test_loading.gd` and `test_sealing.gd` at 60), then
`python3 tools/tests/check_first_drive_art.py` (`suites/SUMMARY.txt`): all exit 0 but
`test_loading.gd`, after two regressions the run found were fixed and rerun (`test_cockpit.gd`
25/25, Mission 2 54/54); no SCRIPT or SHADER ERROR; the struck man's fall did not move (2.4 m).
`guard.glb` is byte for byte as before. **Changed:** `transfer_building.gd`, `dock_lift.gd`,
`dock_staging.gd`, `transfer_shed.gd`, `transfer_yard.gd` (the guides' collision 0.2 m),
`van_bay.gd`, new `dock_access.gd` and `pallet_jack.gd`, new `van_hold.gd`, `freight_van.gd`,
`van_presentation.gd`, `driver.gd`, `the_wrong_cargo.gd`, `night_freight/first_drive.gd`
(`save_progress()`), `app/first_drive.gd`, `front_menu.gd` (credits), new
`characters/dock_worker/` (`dock_worker.gd`, `dock_worker.glb` and its textures),
`characters/ATTRIBUTION.md`, `tools/art/convert_rocketbox.py` (two jobs),
`check_first_drive_art.py`, new `test_loading.gd` and `test_sealing.gd`, `test_mission_two.gd`,
`test_bay_nine.gd`, `test_cockpit.gd`, `test_menus.gd`, `SOURCES.md`,
`source_assets/rocketbox/README.md`, `docs/PHASE_BRIEF.md`, `docs/DEPOT_PLAN.md`,
`docs/DESIGN_DECISIONS.md` (C58), the prompt log (#230–#235), this note. **Not committed.**
**Rely on:** `develop` is 11 commits ahead of `origin/develop`, unpushed until A6 is graded; the
van's hold is built when its rear doors first open, so Mission 1 never has it; `test_loading.gd`
takes about four minutes and `test_sealing.gd` about three (450 s timeouts); the scratch suite
runner lists both. **Unverified:** every look (nothing drawn yet): the plate, the passage, Ethan
stooped in the hold, the worker's walk and reach, the seal; the jack's forks pass through the
van's 4.6 cm sill strip under the pallet. **Next:** the author's two Mixamo clips for Ch33,
"Crouched Walking" and "Pushing" (#231), into `source_assets/mixamo/`; then convert them
(`tools/art/convert_mixamo.py`, as `CrouchWalk` and `Push`), `test_loading.gd` to 17/17, the
stills (a game window opens: tell the author first), and the author's OK to commit.

**Earlier:** Phase 2, step 2d built (#227–#229), 2026-11-11, on the author's second Claude
account: backing onto bay 9, the first step toward a playable Mission 2 (#226). Bay 9's dock
lift in a pit behind its door (new `dock_lift.gd`), its inside light, two wheel guides and a
chock on the dock face; the van's rear doors cut from the Iveco body (`tools/art/convert_iveco.py`)
and swung by E on foot; each stop at the bumpers judged (new `van_bay.gd`), a miss named and
retried on the spot (U3 a), a docking chocked by Ethan on foot (U1 a), then the bay's lights
turn and the van cannot drive off. Design and results: the last two revisions of
`docs/PHASE_BRIEF.md` (rules G1–G7; "step 2d: built"); tasks at the end of
`docs/DEPOT_PLAN.md`. **Tests** (`logs/phase_2/step2d/`): the new `test_bay_nine.gd` 0/5 → 19/19
over three tasks, each failing first; fourteen mutations exit 1, each on its own check
(`mutations_summary.txt`). Every suite, each as
`LOG_DIR=logs/phase_2/step2d/suites scripts/run-test.sh <test>.gd <fps> 450` for the 31 runs
(the 30 before and `test_bay_nine.gd` at 60), then `python3 tools/tests/check_first_drive_art.py`
(`suites/SUMMARY.txt`): all 31 exit 0 with the baseline's counts; the art check failed once on
the van's parts list, then passed with the rear doors in it; no SCRIPT or SHADER ERROR; the
struck man's fall did not move (3.7 s). Stills: `captures/bay_nine/2d/` (`bay_nine_sheet.png`), from
the new `tools/captures/capture_bay_nine.gd`. **Changed:** see the revision; committed on `develop`
at the author's word (#229). **Rely on:** `develop` is 11 commits ahead of `origin/develop`, unpushed until
A6 is graded; on foot in Mission 2, E at the van's rear or at its rear wheel acts before getting
in; `test_bay_nine.gd` takes about four minutes (run it with a 450 s timeout).
**Unverified:** the look of the doors, the lift, the guides and the chock in a window; whether
players read the retry messages; the hold floor's 0.46 m against a real Daily's 0.68 m. **Next:**
2e, the load and the seal: its research and brief first, then the author's OK (#229).

**Earlier still:** Phase 2, step 2c revised, part 2 built (#225–#227), 2026-11-11, on the author's
second Claude account: the docks at work. Seals, 18 solid bumpers, the dock edge, a light over
each of the ten doors and red/green signals at the nine docks; levellers in docks 1–8; docks 5
and 9 open, their panels raised into tracks, an arm light inside each; inside, ten high-bay
lights, lanes, six wrapped pallets of 96 cartons, the forklift, the pallet jack and a stack of
empties (new `dock_staging.gd`); the dock front's rain (new `game/effects/lamp_rain_dock.tscn`,
20 volumes). Its design and results are the last two revisions of `docs/PHASE_BRIEF.md` (rules
F1–F8, then "part 2: built"); its tasks end `docs/DEPOT_PLAN.md`. **Tests**
(`logs/phase_2/step2c_p2/`): Mission 2 46/49 → 53/53 over three tasks, each failing first; the
lamp rain's config 364/365 → 455/455 and state 13/15 → 15/15; the menus 19/20 → 20/20; art
4 → 0 failures; twelve mutations exit 1, each on its own check (`mutations_summary.txt`); import
clean. Every suite, each as `LOG_DIR=logs/phase_2/step2c_p2/suites scripts/run-test.sh
<test>.gd <fps> 300` for the 30 runs, then `python3 tools/tests/check_first_drive_art.py`
(`suites/SUMMARY.txt`): all exit 0 with part 1's counts but Mission 2's and the lamp rain's; no
SCRIPT or SHADER ERROR. **The struck man's fall moved** (3.7 s, 2.4 m; part 1 5.3 s, 2.0 m),
both collision checks passing; `fall_probes_summary.txt` shows it flips between the two with the
exact set of bodies. GPU price (`gpu_price/NOTE.txt`): part 2's additions 0.84 ms (0.80–0.89),
within D9's 1.5 ms, from `MTL_HUD_ENABLED=1 MTL_HUD_LOG_ENABLED=1 HOME="$PWD/.scratch-home" godot
--path game --resolution 1280x800 --script res://tests/gpu_price_depot.gd -- --only=P2
--cycles=40` and `python3 tools/tests/gpu_price.py <log>` (its output for A6's logs unchanged).
Stills: `captures/transfer_shed/2c_p2/` from `tools/captures/capture_depot.gd` (two new views).
**Changed:** `transfer_building.gd`, new `dock_staging.gd`, `transfer_shed.gd`,
`industrial_loop.gd`, `lamp_rain.gd`, new `lamp_rain_dock.tscn`,
`industrial_loop/art/depot/` (`dock_door.glb` re-made, new `dock_seal.glb`, `dock_leveller.glb`,
`forklift.glb`, `pallet_jack.glb`, `pallet.glb`, `carton.glb` and their extracted textures,
`ATTRIBUTION.md`), `tools/art/convert_depot_models.py`, `front_menu.gd` (credits),
`test_mission_two.gd`, `test_lamp_rain_config.gd`, `test_lamp_rain_state.gd`, `test_menus.gd`,
new `gpu_price_depot.gd`, `tools/tests/gpu_price.py`, `check_first_drive_art.py`,
`capture_depot.gd`, `SOURCES.md`, three `source_assets/sketchfab/<model>/README.md`,
`docs/PHASE_BRIEF.md`, `docs/DEPOT_PLAN.md`, the prompt log (#225–#227), this note; committed
on `develop` at the author's word (#227). **Rely on:** `develop` is 10 commits ahead of
`origin/develop`, unpushed until A6 is graded; the bumpers are solid but nothing inside the shed
is; the capture script leaves the van in the court with its headlights on the docks, which
lights views 2 to 3c. **Unverified:** the look in motion and from the van backing in; the
drive-in shutter, still dark; the east yard light's rain, off near the gate under B1's cap of
eight. **Next:** step 2d, backing onto bay 9, toward a playable Mission 2 (#227); part 3 (the
parked trucks, trailers and cars) waits for the polish pass.

**Before those:** Phase 2, step 2c revised, part 1 built (#223), 2026-11-11, on the author's second
Claude account: the bigger depot's platform cut into the hill behind 65 concrete walls (11 m at
the back), the 50 x 30 m shed (`transfer_building.gd`) in grey box-profile cladding over a 1.3 m
concrete dock face, the office's two lit storeys, nine of Maxwell autodoors' dock doors and Poly
Haven's roller shutter as the drive-in door, the yard re-laid (`transfer_yard.gd` rewritten), the
fence along the platform's edges and the walls' tops, five yard lights. The design and the plan
are the last two revisions of `docs/PHASE_BRIEF.md` (rules E1–E10) and `docs/DEPOT_PLAN.md`.
**Tests** (`logs/phase_2/step2c_p1/`): Mission 2 39/41 → 46/46 over four tasks, each failing
first; the lamp rain 12/13 → 13/13 (19 volumes); the menus 19/20 → 20/20; art 1 → 0 failures; ten
mutations exit 1, each on its own check (`mutations_summary.txt`); import clean. Every suite, each
as `LOG_DIR=logs/phase_2/step2c_p1/suites scripts/run-test.sh <test>.gd <fps> 300` for the 31
runs, then `python3 tools/tests/check_first_drive_art.py` (`suites/SUMMARY.txt`): all exit 0 with
the baseline's counts but Mission 2's and the collision's (44/44 under C57); no SCRIPT or SHADER
ERROR; the struck man's fall unchanged. Stills: `captures/transfer_shed/2c_p1/`
(`depot_part1_sheet.png`, opened for the author), from `tools/captures/capture_depot.gd`.
**Changed:** new `depot_ground.gd`, `transfer_building.gd` (and their `.uid`),
`industrial_loop/art/depot/` (`cladding_grey_diff_2k.jpg`, `dock_door.glb`, `ATTRIBUTION.md`),
`tools/art/make_depot_textures.py`, `tools/art/convert_depot_models.py`, `docs/DEPOT_PLAN.md`,
`docs/DEPOT_RESEARCH.md`; `transfer_yard.gd` (rewritten), `transfer_shed.gd`, `industrial_loop.gd`,
`front_menu.gd` (credits), `test_mission_two.gd`, `test_lamp_rain_state.gd`, `test_menus.gd`,
`check_first_drive_art.py`, `tools/captures/capture_depot.gd`, `SOURCES.md`, `docs/PHASE_BRIEF.md`,
the prompt log (#215–#224), twelve `source_assets/sketchfab/<model>/README.md`, this note;
committed on `develop` at the author's word (#224). **Rely on:** `develop` is 9 commits ahead of
`origin/develop`,
unpushed until A6 is graded; the twelve Sketchfab models in `source_assets/sketchfab/` (out of
Git, each README in Git); the Blender MCP add-on keeps its Sketchfab switch per scene;
`tools/assets/fetch_polyhaven.py` puts the project's name in its User-Agent, so this run did not
use it (flagged to the author). **Next:** part 2, with the author's OK: the docks
at work (seals, levellers, bumpers, a light over each door, red and green lights, the inside by
the docks lit and dry, rain in every lamp's light), each step approved. **Unverified:** the GPU
price (D9); the drive-in shutter, dark until part 2's lights; how the walls read from the hill.

**Long before:** Phase 2, step 2c-1 built (#212), 2026-11-11, on the author's second Claude account:
the depot's yard for layout B (new `transfer_yard.gd`): the front and side yards paved, the
concrete strip and its drain, the side yard cut level behind two retaining walls (the east one
not foreseen by the brief), the fence moved out to x −27 and along the wall's top, bay lines and
numbers, the hatched box, three arrows, the railed walkway, trailer and car bays, the car park's
kerb, four bollards, three signs on solid posts, and two pole lights with B1's rain (16
volumes). Its revision is the last in `docs/PHASE_BRIEF.md`. **Tests**
(`logs/phase_2/step2c1/`): `test_mission_two.gd` 31/36 before, 36/39 before the marks were
corrected, 39/39 after; `test_lamp_rain_state.gd` 12/13 → 13/13; nine mutations exit 1, each on
its own check (`mutations_summary.txt`); import clean. Every suite, each as
`LOG_DIR=logs/phase_2/step2c1/suites scripts/run-test.sh <test>.gd <fps> 300` for the 31 runs,
then `python3 tools/tests/check_first_drive_art.py` (`suites/SUMMARY.txt`): 30 exit 0 with the
baseline's counts (Mission 2 now 39/39), art 0 failures, no SCRIPT or SHADER ERROR, but
**`test_collision.gd` 43/44**: the lean check's gain is 0.98 m against its 1.0 m, identical on
reruns (`collision_rerun/`, `collision_marks/`). It is the brief's predicted failure 1: the yard
changes Mission 1's fall (2.0 m out, not 2.4 m); `fall_sensitivity/SUMMARY.txt` shows that any
extra body built into the world does it, and that nothing tried since moves the new fall.
Reported to the author before anything was changed. **Then, at the author's word (#213,
C57):** the lean check asks for at least 0.9 m, still at his hips: `test_collision.gd` 44/44
(`lean_bar/`); Ethan leaning 30 cm instead of 42, exit 1. Nothing else in `game/` changed
after `suites/`, so **every suite passes.** **Changed:** new `transfer_yard.gd` and its
`.uid`, `transfer_shed.gd`, `industrial_loop.gd`, `test_mission_two.gd`,
`test_lamp_rain_state.gd`, `test_collision.gd`, `docs/PHASE_BRIEF.md`,
`docs/DESIGN_DECISIONS.md` (C57), the prompt log (#212–#214), this note, the logs; committed
on `develop` at the author's word (#214). **Rely on:** `develop` is 8 commits ahead of
`origin/develop`, unpushed until A6 is graded; 2c-1's baseline is `logs/phase_2/step2b_r2/suites/`. **Next:** the yard's strip (a
game window), with the author's OK; then 2c-2. Rerun every suite after each
depot step: the struck man's fall can move again. **Unverified:** every look: the paint, the walls and the dip
behind them, the poles' pools and their rain, the signs; the GPU price (D9). **Then** (#215–#216,
not committed): six stills of the yard from new `tools/captures/capture_depot.gd` in a game
window, in `captures/transfer_shed/2c1/` (bay 3's "3" overlaps "NO PARKING"; the yard is dark at
night); the author does not like the docks' shutters and shelters and wants everything more
real and bigger, so `docs/DEPOT_RESEARCH.md` holds research on real docks and on free models
(CC0/CC-BY). **Then** (#217–#221): the mix approved (free models, no own builds, #221); the
shed becomes about 50 x 30 m with eight truck docks and the van bay, set back into the hill
behind retaining walls (about 10.5 m), the yard 35 m deep, with parked trucks and cars and
realistic lights and rain at and inside the docks (#219–#220,
`captures/transfer_shed/2c_models/proposed_layout.png`); twelve CC BY Sketchfab models chosen
(`chosen_models.png`) and fetched through the Blender MCP add-on (#222) into
`source_assets/sketchfab/<model>/` (the .glb out of Git, a README each in Git), at real sizes.
No brief or code yet.

**Longer before:** Phase 2, step 2b r1 built (#195–#204), 2026-11-11, on the author's second Claude
account: the booth beside the driver's window on a kerbed island with three bollards, glazed, with
its counter, monitor, logbook, drafting chair and Rocketbox's seated guard (C55), whose head turns
to Ethan at the stop; E lowers the driver's window for the hand-over; the fence in galvanized steel
with glinting chain-link and thin barbed wire; the credits carry Rocketbox's MIT notice. Its
revisions are the last three in `docs/PHASE_BRIEF.md`. **Tests** (`logs/phase_2/step2b_r1/`):
`test_mission_two.gd` 15/28 before, 28/28 after; `test_menus.gd` 19/20 → 20/20; art 1 → 0
failures; three mutations exit 1; import clean. Every suite rerun after the build, each as
`LOG_DIR=logs/phase_2/step2b_r1/suites scripts/run-test.sh <test>.gd <fps> 300` for step 2b's 31
runs, then the art check: 30 exit 0 with the baseline's counts, but `test_hit_speeds.gd` 11/12 (at
60 km/h a knee or elbow of the struck man passed its limit for 4 ticks, peak −106°), identical on
a rerun: the shed's new bodies changed his chaotic tumble. **Then, at the author's word (#205–#206,
C56):** a `LimbGuard` on each lower leg and forearm (`pedestrian.gd`) keeps every knee and elbow
between −5° and 150°; `test_hit_speeds.gd` made strict (no tick past −10° or 155°): 9/12 before,
12/12 after, the guard removed exit 1; `test_collision.gd`'s lean check now asks for at least 1.0 m
gained by leaning (it measured exactly 1.00 m once the tumble changed). **Every suite passes:** all
31 runs in `suites_limbs/` exit 0 with the baseline's counts (Mission 2 28/28, the hit at speed
12/12) except the collision test, which passes 44/44 after the lean change (`lean_check/`);
nothing else changed between them. **Changed:** `pedestrian.gd`, `test_hit_speeds.gd`,
`test_collision.gd`, `transfer_shed.gd`,
`chain_link.gdshader`, new `thin_wire.gdshader`, `first_drive.gd`, `front_menu.gd`, the tests
`test_mission_two.gd` and `test_menus.gd`, `tools/tests/check_first_drive_art.py`, new
`tools/art/convert_rocketbox.py` and `game/features/characters/guard/`,
`source_assets/rocketbox/README.md` and `LICENSE.md`, `.gitignore`, `SOURCES.md`,
`game/features/characters/ATTRIBUTION.md`, `docs/DESIGN_DECISIONS.md` (C55, C56), the prompt log,
this note. Nothing committed. **Rely on:** `develop` is 5 commits ahead of `origin/develop`, unpushed
until A6 is graded (#201); the guard's downloads sit in `source_assets/rocketbox/`, out of Git, and
its README says how to fetch them again. **Then the second strip** (#207, `captures/transfer_shed/2b_r1/`, the take looking left after
the stop): the hand-over as predicted; the fence's chain-link a white speckle like snow. **Then
r2** (#208): the chain-link blended with a 0.12 glint, the guard moved clear of the windscreen
pillar (101°), his monitor's glow on his face; Mission 2 28/31 → 31/31; every suite passes
(`logs/phase_2/step2b_r2/suites/`); the third strip (`captures/transfer_shed/2b_r2/`): no
speckle, the guard readable. **Then** (#209–#210): the third strip kept;
the author chose layout B for the depot around the shed (the yard 26 m east into a side yard
with parked trailers, a staff car park apart, an office, a skip and two pole lights; Ethan
backs into bay 3, the van bay with its dock lift), drawn over the real ground from research on
truck courts, aprons, wheel guides, one-way yards and pedestrian separation; and this work
committed on `develop` (`684f8d3`), not pushed. **Then step 2c's brief** (#211–#212), the
last revision in `docs/PHASE_BRIEF.md`: the depot's yard for layout B from research, parts
2c-1 to 2c-3, 2d and 2e, rules D1–D9, committed alone before any code. **Next:** 2c-1, the
yard, tests first; its baseline is `logs/phase_2/step2b_r2/suites/`, run on the code
committed in `684f8d3`. **Unverified:** every look: the glass, the room's light (energy 1.5 †), the fence's
glints, the guard through the window; the GPU price of the shadowed booth light.

**Longest before:** Phase 2, step 2b r1's brief (#192–#194), 2026-11-11, in a session on the author's
second Claude account. The author's verdict on the gate's first strip (`0c87333`, #188) is option
3: r1 for the booth and the fence, with a stand-in guard at the desk (#193); and the booth moves
beside the driver's window, onto a kerbed island before the barrier (#194). The r1 revision is the
last in `docs/PHASE_BRIEF.md`, written before any code, with its tests and the second strip's
predictions. **Tests:** every suite rerun as the baseline, each as
`LOG_DIR=logs/phase_2/step2b_r1/baseline scripts/run-test.sh <test>.gd <fps> 300` for the 31 runs
in step 2b's list, then `python3 tools/tests/check_first_drive_art.py`: all exit 0 with step 2b's
counts, no SCRIPT or SHADER ERROR, art 0 failures (`logs/phase_2/step2b_r1/baseline/SUMMARY.txt`;
the engine's exit lines vary between 1 and 2 per log, as before). **Changed:** only
`docs/PHASE_BRIEF.md`, the prompt log (#192–#194) and this note; nothing in `game/`; nothing
committed. **Rely on:** `develop` is 5 commits ahead of `origin/develop` (`8ddceca` to `0c87333`),
unpushed until the author says. **Next:** the author's OK to build r1 and the guard's Mixamo file
in `source_assets/mixamo/`; then the build, tests first; then the second strip (a game window).
**Unverified:** every look in the r1 revision; the † values are proposals.

**Older:** Phase 2, steps 2a and 2b (#182–#187), 2026-11-08: the transfer shed's brief from
research (`b4f6574`), then the spur, fence, guard booth, barrier and gate lamp, tests first, and
the struck man's ragdoll made firm; see the step 2b revision at the end of `docs/PHASE_BRIEF.md`.
Every suite passes (`logs/phase_2/step2b/suites/SUMMARY.txt`, 31 runs, exit 0), Mission 2 15/15.
**Next:** the gate's frame strip (a game window opens; predictions first, then the author's
verdict), then 2c, the shed, the dock lift and the floodlights, each approved first.

**Assignment 6 is submitted** on Canvas by the author (#181, 2026-11-08): the ZIP of `a6`
(`0216d23`), `SUBMISSION.md` with the SHA, and the note with the tag and film links.
**After `a6` (#180):** `main` brought up to `a6` by pull request #1, merged by the author as
`f968a49` (a merge commit; `main`'s files identical to `a6`'s, none deleted; `develop`, `a5` and
`a6` unchanged). This note and prompt-log #180 are local commits after the submission.

**Last run:** the submission (#177–#179), 2026-11-08: the film's link, the prompt log back in Git,
the fresh-clone check of the tagged commit (every count as recorded), then `a6` and the push of
`develop`; its section is below. **Next, the author's:** Canvas, with the files in
`~/Desktop/assignment_6/`. Before it, the film, made by Claude Code at the author's word
(#172–#174): "Blackridge, Rain and Vapour", 4K, 7 min 41 s, its records committed as `725464b`.
Before the film, Step 6, made by
Codex in its own session at the author's direction, then kept and committed with the author's
account (#170–#171); Codex's own section is below. Before it, "do everything for me please"
(#165): the brief's revisions 6–10, the `CLAUDE.md` review, Effect A's mutations and the cost
script again, and the GPU price from Apple's Metal Performance HUD. Before those, the author's
verdicts after play (#164): all four effects kept, committed with their strips (`1c8447b`), then
the world changes (`1dfe865`). Before those, the strips, run by Claude Code at the author's
request (#163): 22 fixture strips, all read, r0 committed as the first strip (`2b9e327`).

Before those, fixes from the author's play of r1 (#160): the title's rain, the roof spill, and both
wipers. Before those, the submission's agent parts (#159): the F9 vsync key, `SUBMISSION.md`,
`TEST-REPORT.md`, `README.md` and the honest log. Before those, the author's brief for a
photorealistic rainy road, done one approved step at a time (C53): the wet road's reflections
(#153), the streetlight (#154), the rain and its splashes (#156), the roadside (#157) and the
rendering (#158), after the depot lit from its wall (#151), the street lamps and the road's
puddles (#150), and Assignment 6's r1 (#145–#149). All those game changes stay uncommitted in
the working tree; their records, a patch copy of each, and this handoff are committed, not
pushed. Their sections are below, newest first.

Before it, the build after the brief (#142–#144), committed in 18 commits from `7f1f7bb` (the
test runner) to `4f73f98`, not pushed. Before that:
- `7bbf0a4`: the old brief moved, and the brief template (#138);
- `5d5ca7e`: Phase 2, step 1b, missions in a row and the progress file's version 2 (#129–#130);
- `b4650fd`: the version 2 save rules, before any code (#127–#128);
- `2ebd682`: the Phase 2 brief, Mission 2, before any code (#126);
- `31840c9`: Phase 1, Run 34, the front door in design A (#122–#124, C50).

Before those, Run 33: real door mirrors and the yard gravel at real size (#119, C48), then the
passenger mirror turned toward the driver (#120, C49).
Runs 27 to 33 are committed together on `develop` and pushed (#121): saving (C43), Ethan's step,
the beam shape and wet bark (C44), the beam reach (C45), the forecourt start (C46), the reversing
lamps (C47) and Run 33. Committed before them, in order:
- `3d257a2`: Run 19;
- `301c250`: the save rules, on their own (#107);
- `573862b`: Runs 20–26, after the author had told Max about the van on 2026-11-03 (#109).

`develop` is pushed up to `c1ee48f`; every commit after it is local, not pushed; `main` is
untouched.

**Assignment 6 (particles) began on 2026-11-07 (#131–#138, C52):** four effects, the author's
brief first, then the test runner, the baseline and the assignment's Step 1. See the section
below.

**The author's agreed order (#108–#109), each step approved on its own:**

1. ~~Runs 20–26 committed and pushed~~ (done);
2. ~~saving, built to the committed save rules, test first~~ (done, Run 27); the author's check
   (quit at a checkpoint, relaunch, continue) is still to come;
3. ~~the keyboard-only menu, Assignment 10's front door~~ (done, Run 34); the author's keyboard
   check is still to come;
4. Mission 2, The Wrong Cargo: planned on a map (#124–#125, C51), and its brief written as the
   Phase 2 revision at the end of the old brief, now `docs/PHASE_BRIEF.md` (#126). It is built
   one approved step at a time:
   - step 1a, the version 2 save rules, is committed (#128);
   - step 1b, missions in a row and the version 2 code, is committed (`5d5ca7e`, #130);
   - step 2, the transfer shed, waits until Assignment 6 is tagged (Claude Code's
     recommendation; the author has not confirmed it);
5. Mission 3, Last Run, with the combat encounter and the story scenes;
6. the author's own full playtest, then the story changes, the "gamify" pass and the polish.

**The bar for every step (#109):** realistic down to the minor details, built to best practice.

**Set aside until the author returns to them (#103–#104):** the opening cutscene, the live title
screen with the game logo (C42), the film look in cutscenes, the filmed ending and the studio
intro.

No slow motion. No title card before the end shows the game's title (C04).

## 2026-11-08 — The submission: the fresh-clone check, `a6` and the push (#177–#179)

- **Asked:** "i confirmed the link opens and push" (#179), after the film's link (#177) and the
  prompt log back in Git (#178).
- **Before the push:** GitHub's `develop` (`c1ee48f`) is contained in the local one, so the push
  only adds commits; no file is deleted since it; `main` (`a2dd684`) and the `a5` tag are not
  touched; `game/` is unchanged since the film's revision `c1c9d8b`.
- **The fresh-clone check** (`logs/particles/fresh_clone_a6/SUMMARY.txt`): `git clone --branch a6`
  of `1237471` into an empty folder in Claude Code's scratch space, then:

  ```sh
  HOME=$PWD/.scratch-home /Applications/Godot.app/Contents/MacOS/Godot --headless --editor --path game --import
  LOG_DIR=logs/particles/fresh_clone_a6 scripts/run-test.sh <each suite> 60   # night dimming also 30, 144
  LOG_DIR=logs/particles/fresh_clone_a6 scripts/run-test.sh cost_effects.gd 60 300
  python3 tools/tests/check_first_drive_art.py
  ```

  The import: exit 0, 823 imported files, no SCRIPT or SHADER ERROR. Every suite: the same counts
  as the last full run (`logs/particles/strips_163/`), exit 0, no SCRIPT or SHADER ERROR; the cost
  script exit 0; art 0 failures. The windowed GPU price (`gpu_price.gd`) needs a window and the
  Metal HUD, so it is not part of this headless check.
- **`a6`** is the commit after `1237471`, adding only this record; it is pushed with `develop`
  at the author's word (#179). The source ZIP is made from `a6`, and the submitted SHA goes into
  the Desktop copy of `SUBMISSION.md` and the Canvas note (`~/Desktop/assignment_6/`), not into
  this commit.
- **Next, the author's:** submit on Canvas: the ZIP and `SUBMISSION.md` from the Desktop folder,
  and the note in `CANVAS-NOTE.txt` there.

## 2026-11-08 — The film, made by Claude Code at the author's word (#172–#174)

- **Asked:** "yes start the film now" (#172); what it must be (#173): everything done for the
  assignment, apt, the toolkit's best practices, not too long, and "make sure the script says i
  did everything", which the film does not do: it states contributions as the records state
  them, with the author first (#173); "ok continue. let me know when its done" (#174).
- **Made:** "Blackridge, Rain and Vapour", with the Brutalist toolkit's godot-gamedev skill and its
  walker modifier, in `youtube/claude-liam-blackridge-particles-gamedev/`. Assignment 5's film
  folder is untouched.
- **Footage:** Movie Maker takes from an isolated copy of `game/` at `c1c9d8b`: one scripted-input
  take on the real main scene and seven fixture takes (`capture/CAPTURE.md`,
  `capture/manifest.json`). `game/` was not changed, so no game test was rerun; the results in
  the sections below still stand.
- **Narration:** Kokoro `am_onyx`, 28 beats, 1,541 words; aligned 28/28, no fallback.
- **Checks** (the toolkit at `~/Desktop/brutalist.art`; `<reel>` is the film's folder):
  - `python3 <reel>/build/ledger.py`: files 98 · exclusions 680 · excerpts 7 · pairs 7;
  - `./art godot-gamedev --check <reel> --game <repo>/game`: `"status": "PASS"`;
  - `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`: GATE T PASS (28
    beats, 0 FAILs, `TYPECHECK.md`); the toolkit's Gate V 56 frames, 0 BLOCKER, 0 MAJOR
    (`_qc/REPORT.md`); the master written, 460.8 s;
  - frame-level QC (`_qc/VISUAL-QC.md`): the first pass found layout faults (clipped code, the
    pause leaking into B08, wrapped tables); a second pass compared every narrated sentence and
    label with the records and corrected eight claims (B09, B13, B15, B17, B18, B20, B21, B23);
    the master was sampled at 15%, 50% and 85% of every beat and read;
  - the master's audio: −24.6 LUFS integrated, true peak −3.2 dBFS, no silence over 2.5 s.
- **The master:** `<reel>/exports/landscape/Blackridge-Rain-and-Vapour-4K.mp4`, a hard link to the
  compiler's `claude-liam-blackridge-particles-gamedev.mp4` (as Assignment 5's upload was named),
  3840×2160, 30 fps, H.264 and AAC stereo, 460.8 s (7 min 41 s), 66.9 MB, SHA-256
  `8080d78ae388f2d6955b40411490b9ec2e64c58eb3e3e8cb44e4728a80539e92`. Media stays out of Git (`.gitignore`).
- **Changed:** the film's folder (`725464b`); `README.md` and `SUBMISSION.md` (the film's name, hash
  and the revision shown, `c1c9d8b`; one sentence on the film added to the author's summary, for
  the author to check; the URL waits for the upload); this file. Not pushed.
- **The prompt log** was out of Git from the author's `1f55566` (#175) and is back at the
  author's word (#178), so the entries the film, `SUBMISSION.md`, `TEST-REPORT.md`,
  `FRICTIONAL.md` and the brief cite can be opened in the repository again.
- **The author's own notes** in `FRICTIONAL.md`, written by the author, committed unchanged at
  the author's request (`7e2da58`, #175).
- **The link (#177):** the author uploaded the film to OneDrive, the course's media storage; its
  link is in `README.md` and `SUBMISSION.md`. Whether a reviewer can open it is the author's
  check: it needs a Northeastern login, which Claude Code does not have.
- **Next, the author's:** check the link's access and `SUBMISSION.md`'s summary; then the OK to
  push, the `a6` tag, a fresh-clone check, the source ZIP from the tag, and Canvas.
- **Unverified:** the author has not watched the film; how it looks on another screen or after the
  media storage re-encodes it.

## 2026-11-08 — Process shader scratch conversion (Codex)

The author explicitly requested Step 6's shader conversion and line references in this
session. Codex generated `game/shaders/particles_generated.gdshader` with Godot
4.7.2.stable.official.ed1daf0bf's built-in editor conversion, retained its `.uid`, and
saved `game/experiments/process_shader_scratch.tscn`. Its material is a unique copy of
`ExhaustPlume`'s process material; both curve textures were explicitly bound so they
survive reload. No live effect, project setting, branch or commit was changed.

`TEST-REPORT.md` now contains the verified line references and an explanation labelled
as prepared by Codex. This does not count as the author's independently written answer.
The graphical editor instance launched for this task exited.

Checks:
- `/Applications/Godot.app/Contents/MacOS/Godot --headless --editor --path game --import
  --log-file /private/tmp/blackridge_process_shader_import.log`: exit 0, no errors on the
  final run outside the sandbox. The sandboxed attempt reported certificate access and
  editor-settings write errors.
- Temporary verification script `/private/tmp/blackridge_verify_particles.gd`: exit 0;
  reloaded the scratch scene and verified particle shader mode, both CurveTextures,
  their point counts, velocity minimum/maximum, gravity and spread. Its sandboxed run
  also printed the certificate access error.
- `git diff --exit-code -- game/effects/exhaust_vapour.tscn game/project.godot`: exit 0.

Earlier conversion probes failed without saving project files. The successful automated
editor conversion printed editor-window/debugger errors and shutdown resource warnings;
the subsequent independent import completed without errors. Scratch rendering and the
author's human checks were not performed. Temporary scripts and logs are outside Git.

## Everything left that an agent may do (#165)

**The instruction (#165):** "do everything for me please".

**Kept for the author, and why** (prompt log #165):
- Step 6's save of `game/shaders/particles_generated.gdshader`, its line references and its
  answer: the handout says the agent "does not write the answers", and no agent may change
  `game/shaders/`.
- The human checks and the author's own notes, in the author's words.
- Canvas and the course's media storage.

**Done:**
- `CHANGE-BRIEF.md` revisions 6–10, written by Claude Code at the author's request: B1's own
  feature is the splash sub-emitter (A1 and A2 now collide with the glass), then r1 of each
  effect, with §8's new peaks (A1 1,052, A2 264, B1 up to 7,750 per street-lamp volume, B2 300).
- `CLAUDE.md` reviewed, 119 lines: 18 line references moved by later commits corrected (the van's
  by the wiring commit's new `throttle` member, the world's by #150–#158, `first_drive.gd` and
  `project.godot` by F9); the three headless facts added with their evidence; the Godot facts
  the build found moved out of "Unconfirmed".
- Effect A's four mutations on the committed scenes, each restored from git and checked clean;
  the cost script again.
- The GPU price: `game/tests/gpu_price.gd` (windowed) and `tools/tests/gpu_price.py`.
  `TEST-REPORT.md` has the method, the conditions, the table and the first design's failure.
- `TEST-REPORT.md`, `README.md`, `SUBMISSION.md` and `FRICTIONAL.md` (facts only) brought up to
  date.

**Commands and real results:**
- `logs/particles/mutations_final/`: A1 Godot 3 rename 450/451 exit 1, state 27/27; A1 spread
  450/451 exit 1; A2 rename 220/221 exit 1, state 13/13; A2 spread 220/221 exit 1. Cost script
  exit 0: controls 0.002 and 0.003 ms, the game 0.459 ms, every effect within 0.039 ms of it.
- GPU price: `MTL_HUD_ENABLED=1 MTL_HUD_LOG_ENABLED=1 HOME=$PWD/.scratch-home godot --path game
  --resolution 1280x800 --script res://tests/gpu_price.gd [-- --only=A1,A2 --cycles=40]`, then
  `python3 tools/tests/gpu_price.py <logs>`: A1 −0.39, A2 0.08, B1 0.67, B2 1.11 ms (over its
  0.30 budget), all 1.47 against 1.45 (`logs/particles/gpu_price/RESULT.txt`).
- Headless import with the scratch home: exit 0, no errors; only `gpu_price.gd.uid` appeared.

**What the next run may rely on:** the HUD logs only while the game's window is in front, and the
GPU's own time drifts by several milliseconds a minute, so only alternating blocks give a price.
The game takes about 26 ms of GPU time a frame from the driver's seat at 1280×800 on this
Retina display.

**Unverified:** why A1 reads below zero (Claude Code's guess: the GPU's clock rises with load);
how much of the 26 ms frame the world changes cause.

## The verdicts: all kept (#164)

**The instruction (#164):** "i played and all look good proceed. is the video only thing thats
left?"

**Done:**
- The author's verdict recorded: r1 of all four effects kept, A2 with its clear sheet. Claude
  Code took "all" to cover the world changes (#150–#158) and #160's title fix as well; the
  author can say otherwise. `TUNING.md` quotes the words under each effect, beside the two
  readings of Claude's the verdict overrules (A1's passenger line, A2's white streams).
- HEAD plus the r1 patch alone checked in a temporary worktree (imported, then every suite), so
  the r1 commit stands on its own.
- Committed `1c8447b`: the r1 change (24 files), its 11 strips, the comparisons and verdicts in
  `TUNING.md`, the prompt log's #164 and the r1-only logs.
- Committed after it: the world changes (35 files: scripts, shaders, the streetlight model and
  its build script, the Poly Haven textures, `SOURCES.md`, the asset lists), `TEST-REPORT.md`'s
  "Since tuning" at the latest counts, `TUNING.md`'s commit fields, and this handoff.

**Commands and real results:**
- r1 alone, `logs/particles/r1_only_164`: import exit 0; 30 runs exit 0, at the counts below
  except B1's state 12/12, since its 13th check, the title's, comes with the world changes; art
  0 failures.
- r1 and the world together, `logs/particles/strips_163`: 30 runs exit 0 (configurations 451,
  221, 364, 44; states 27, 13, 13, 10); art 0 failures. Both patch copies matched the working
  tree before the commits (the world's byte for byte, r1's file by file).

**What the next run may rely on:** `develop` holds r1 and the world changes, not pushed; the
patches in `tools/tuning/` are copies of what is now committed.

**Unverified:** the human checks in the author's words, the GPU price, Step 6's shader, and the
brief revisions for the kept changes: all the author's.

## The strips, run by Claude Code (#163)

**The instruction (#163):** "can you run them for me". Asked who starts them, since the
handout says "You run the capture, not the agent", the author answered "Claude Code runs them".

**Done:**
- 22 fixture strips with Movie Maker, 1280×800 at 30 fps, each run in its own window: r0 from
  `4f73f98` in a temporary worktree, r1 from the working tree (the r1 and world patches, #160
  included). Each round has the defaults and the brief's variants: A1 with retrigger on, at
  50 km/h and in the depot; A2 with retrigger on and on the valley road; B1 at the door lamp;
  B2 in the reverse camera.
- Every strip read. `TUNING.md` has Claude's reading of r0 for each effect and its comparison
  of r1 with its prediction, and says who captured the strips.
- Committed in `2b9e327`: the 11 r0 strips (kept frames, `events.txt`, `godot.log`), the r0
  readings and the prompt log's #163.
- In the working tree, uncommitted: the 11 r1 strips (72 MB) and the r1 comparisons in
  `TUNING.md`. They go into one commit with the r1 change and the author's verdicts, in the
  handout's order: first strip, tuning change, its strip, verdict.

**Commands and real results:**
- `FROM=4f73f98 scripts/capture-strips.sh 0` and `scripts/capture-strips.sh 1`: exit 0 each.
- The variants, both rounds, exit 0 each: `FROM=4f73f98 scripts/capture-strips.sh 0
  wiper_flick:retrigger=true wiper_flick:speed_kmh=50 wiper_flick:place=depot
  roof_spill:retrigger=true roof_spill:place=valley lamp_rain:place=door
  exhaust_vapour:view=reverse_camera`, then the same with `1` and no `FROM`. The first attempt
  passed them as one argument from zsh and made one wrongly named folder per round; both were
  deleted, and the variants run again from a bash array.
- Every suite, `LOG_DIR=logs/particles/strips_163`: 30 runs exit 0, at the counts of #160
  (configurations 451, 221, 364, 44; states 27, 13, 13, 10); the art check 0 failures. Each log
  ends with the engine's exit messages only (DummyShader RIDs, resources still in use).

**What the strips show (Claude's claims, `TUNING.md`):**
- r0: no effect visible in any strip, although every events log has it fire.
- r1: all four visible. B2 matches every predicted frame; B1 every frame but two details.
- Wrong predictions: #160's A1 passenger line on frame 10 (it shows from 11) and A2's streams on
  frame 15 (they come between 15 and 20).
- The clearest fault: with the office floodlight behind it, A1's passenger line turns into a
  bright white zigzag (A2's office strips, frames 25–50). A2's streams are white, more icicles
  than clear water.
- Not readable from the strips: B1's splashes, and whether any drop falls under the door's hood.

**What the next run may rely on:** the r0 strips match `4f73f98`; the r1 strips match the
working tree as it stands. A re-render repeats the effects (fixed seeds); the game's own rain
differs a little.

**Unverified:**
- Everything the strips can't show: the author's verdicts in the running game.
- `game/shaders/standard_generated.gdshader` was written at 13:51:29, during the captures, with
  its content unchanged (git shows no difference). The capture script works only in a temporary
  worktree. The Godot editor, open earlier, has since closed, and most likely saved it on
  quitting. Nothing in `game/shaders/` changed.

## Fixes from the author's play of r1 (#160)

**The instruction (#160):** "fix this home screen, make it subtle less or no rain and
professional. its glitching right now with too much rain and also, the hard break water falling
down effect isnt working. And also the wiper particle effect works only with left wiper and the
right wiper isnt doing that effect. right wiper should do same effect and left wiper should wipe
off that particles i guess. check how it works in real life and do it."

**Found:**
- The title's streaks were the office lamps' rain, frozen by the title's pause.
- The roof spill fires in play but was hidden: wherever the glass is wet, the windshield
  (`windshield.gdshader`) draws a copy of the solid scene over see-through water beyond it.
- The wipers are a tandem pair. The passenger blade leaves its water inside the driver's
  blade's sweep at the top turn.

**In the working tree, uncommitted:**
- In the r1 patch:
  - `wiper_flick.tscn`: `PassengerWater` and `PassengerLine` (layer 2, render priority 1,
    `COLLISION_HIDE_ON_CONTACT`, 60 fps).
  - `van_particles.gd`:
    - `wipe_with()` puts a `BladeWipe` collider on the driver's blade, masked to layer 2;
    - `passenger_water_at()` places the water on the glass's outside, ahead of the passenger
      blade;
    - the glass colliders' masks leave out layer 2.
  - `van_presentation.gd` calls `wipe_with()`.
  - `roof_spill.tscn`: render priority 1 on its four materials.
  - `lamp_rain_*.tscn`: each collider's mask leaves out layer 2.
  - The A1, A2 and B1 configuration tests and the A1 state test.
- In the world patch: `first_drive.gd` hides `world.lamp_rain` on the title and shows it on
  leaving, with its check in `test_lamp_rain_state.gd` (that test's other changes are already
  in the world patch, so the code and its test travel together).
- `TUNING.md`: a "#160" entry under A1, A2 and B1 with the author's words, the finding, the
  change and the prediction per strip frame.

**Tests:** `LOG_DIR=logs/particles/fixes_160`, every suite exits 0: A1 configuration 451/451 and
state 27/27, A2 221/221 and 13/13, B1 364/364 and 13/13, the rest at their counts; art 0 failures.

**Unverified:**
- The look in play, and the strips (the author's).
- The wipe itself, which only a windowed run shows (Claude Code's magenta check).
- Whether the driver's own flick is also hidden where the glass is wet: its emitters keep
  render priority 0, untouched.
- The brief revisions these need (A1's passenger water; B1 hidden, not frozen, on the title):
  the author's to write.

## The submission's agent parts (#159)

**The instruction (#159):** "yes fill in other remaining things", answering the offer to fill in
`SUBMISSION.md` and bring `TEST-REPORT.md` up to date; then "Yes, F9 (Recommended)" for the
vsync debug key.

**Committed:** `c5e307d`. It adds a `vsync_debug` action on F9 in `game/project.godot`, and
`first_drive.gd` toggles vsync with a short notice. Checked in a window: vsync on, off, on.
**The Godot editor was open on this project during this run:** if it asks, choose Reload, not
Ignore, or the action may be lost when the editor next saves project settings.

**Records (this commit):**
- `SUBMISSION.md`: the assignment's 17 fields. The tag's SHA, the film's revision, URL and
  SHA-256 stay blank until submission, and the summary ends with a bracketed part for the author
  to complete.
- `TEST-REPORT.md`: "Since tuning", the working tree's results, beside the build before tuning;
  the GPU price row names F9 and the capped frame time.
- `README.md`: the Assignment 6 section has every item the assignment lists (starting point,
  engine and renderer, run, controls with F9, what was added, limitations, film to come).
- `FRICTIONAL.md`: Claude Code's facts-only entry for #142–#159. The author's notes stay blank.
- Earlier in this file: the brief's dated revisions after a verdict are the author's to add, as
  the assignment says.

**Tests** (logs committed):
- `LOG_DIR=logs/particles/submission_prep`, every suite and `test_night_dimming.gd` at 30, 60
  and 144 exit 0 with step 5's counts; art 0 failures; `cost_effects.gd 60 300` exit 0 (0.479 ms).
- Effect A mutations on r1 (`logs/particles/r1_mutations/`): four config failures, each exit 1;
  each scene restored from a copy, byte for byte.
- Previews headless at 30 fps (`logs/particles/previews_headless_r1/`): every event on its r0
  frame except B1's hide, frame 109 (111).

**Found:** this Mac is an Apple M4 (`sysctl`: Mac16,12, macOS 27.2), as `TEST-REPORT.md` says;
`AGENTS.md` and `README.md`'s first paragraph still say M1. `CLAUDE.md`'s "Unconfirmed" still
lists whether preprocess re-runs on `restart()`, which `TEST-REPORT.md` confirms.

**Unverified:** the README and the submission describe r1 and the world as pending; both need
another pass after the verdicts.

## The brief, step 5: the rendering (#158)

**The instruction (#158):** "proceed with step 5. what else is left in the assignment do?"

**Found:** every rendering setting is Godot's default except MetalFX temporal upscaling at 75% on
macOS. The moon's mirror glint made wet surfaces shine silver-blue and the needles look frosted;
under full cloud the moon gives only diffuse light. Four candidates changed almost nothing
visible, so none was made: shadows to 65 m, soft contact shadows, a reflection probe at the west
bend, and anisotropic filtering on the road (renders and pixel counts in the prompt log).

**In the working tree, uncommitted,** in `tools/tuning/world/lamps_and_rings.patch`:
`industrial_loop.gd`'s moon has `light_specular = 0.0`.

**Tests:** `LOG_DIR=logs/particles/brief_step5`, every suite and `test_night_dimming.gd` at 30, 60
and 144 exit 0 with step 4's counts; art 0 failures; `cost_effects.gd 60 300` exit 0 (0.467 ms).

**Unverified:** the darker night in play, on foot and in the van; the author's view of losing the
frosted look of the trees.

## The brief, step 4: the roadside (#157)

**The instruction (#157):** "alright proceed with step 4" (guardrails, grass, lamps in the
distance and thin mist, the mist without volumetric fog).

**Found:**
- The straight past the lamps is flat, so a real road would have no guardrail there. The bends
  east and west of the depot (radius 42 m and 48 m) have trees within the widened clear zone on
  their outside, so each gets a guardrail there.
- Poly Haven's grass models are too heavy (0.2–1.6 million polygons each).
- `_outer_side()` in `ghat_dressing.gd` returns a curve's inside. Only the lay-by walls use it;
  it is left as it is, as a question for the author.

**In the working tree, uncommitted,** in `tools/tuning/world/lamps_and_rings.patch`:
- `ghat_dressing.gd`:
  - a real W-beam profile (311 × 83 mm, its top at 787 mm);
  - posts every 1.905 m by arc length, with timber spacer blocks;
  - a white reflector on every 16th post;
  - a terminal head and striped marker at each end of every rail run;
  - wet galvanized steel, its roughness patched by noise;
  - `build()` takes `outside_rails`, pairs of points along which the outside of the curve gets a
    rail, its side found once from the whole bend's turn.
- `retroreflector.gdshader`, new: matt sheeting plus a return toward each light,
  `return_peak / (1 + (angle / return_spread)²)` in the observation angle.
- `industrial_loop.gd`:
  - `CURVE_RAILS` (two bends);
  - `_bend_lamps()`, four lamps on the west bend's outside, 38 m apart and 1.3 m beyond the
    verge;
  - `_mist()` under every street lamp, depot wall light, the floodlight and the door lamp;
  - the ground's turf textures, and `OFFICE_PLOT` (the office's clearing, unchanged);
  - the grass built after the forest, from the built plots, the forecourt and the office.
- `roadside_grass.gd`, new:
  - about 45,000 tufts in the valley road's verge (2.5 m mowed, thinning to 4 m), in 16 m
    tiles, drawn up to 45 m with a lighter tuft beyond 18 m, and without shadows;
  - a 1 m map of distance beyond the verge, which `paint()` hands to the ground shader.
- `verge_grass.gdshader`, new: wet blades that sway with the +x wind and twitch in the rain.
- `hill_ground.gdshader`: `leafy_grass` turf blended in by the verge map, with a ragged edge,
  kept matt (roughness 0.85).
- `forest_floor.gd`: no prop inside the mowed strip of a valley section. The random sequence
  is kept, so the rest of the forest floor is unchanged.
- `lamp_mist.gdshader`, new: equi-angular sampling (10 samples) of a spot light's in-scattering
  along the view through a box around its cone:
  - Godot's own cone and range falloff;
  - two Henyey–Greenstein lobes;
  - scattering 0.004 and extinction 0.0045 per metre;
  - clipped by the scene's depth;
  - faded with the lamp's distance fade.
- `polyhaven/textures/leafy_grass/` (CC0) and `tools/assets/verge_assets.json`, new;
  `SOURCES.md` and `POLYHAVEN.md` record it.
- `test_lamp_rain_state.gd`: 13 rain volumes (9).

**Tests:** `LOG_DIR=logs/particles/brief_step4`, every suite and `test_night_dimming.gd` at 30,
60 and 144 exit 0 with the same counts as step 3 (regression 64/64, lamp rain 360/360 and
12/12); art 0 failures; `cost_effects.gd 60 300` exit 0 (the game reads 0.469 ms headless).

**Unverified:**
- The GPU price of the grass, the mist and the four lamps. Godot's GPU timer reads 0 on Metal,
  and frame times on battery were noisy.
- The look in motion, and in the van's headlights.
- Whether the author wants the mist stronger or fainter (`scattering`).
- Whether the lay-by walls should move.

## The brief, step 3: the rain and its splashes (#156)

**The instruction (#156):** "alright proceed with step 3".

**Found:** B1's splashes never fired. In Godot 4.7.2 `COLLISION_HIDE_ON_CONTACT` sets off no
`SUB_EMITTER_AT_COLLISION`; `COLLISION_RIGID` does (a scratch scene, then large markers in the
game). The configuration test read only the settings.

**In the working tree, uncommitted** (the r1 patch, and in the world patch only
`_lamp_post()`'s `LampRain.STREET`):
- `game/effects/lamp_rain_street.tscn`, new: the street lamps' rain, 10 × 10 m, 5,000 drops,
  2,750 splash droplets, a 12 × 12 m collider; `lamp_rain.gd` gains `STREET`; the preview's valley
  lamp uses it.
- All four rain scenes: rigid collisions (friction 1, bounce 0), `fixed_fps` 60, splashes 3 cm up,
  and `still_fade` 1 on the drops; the street and post splashes 0.5–1.5 mm, `scatter` 30,
  `diffuse` 1.
- `scatter_particle.gdshader`: `still_fade` fades a particle whose streak has lost its speed
  stretch (`shape_ratio`, its length over its width before any widening).
- `test_lamp_rain_config.gd`: four scenes, 360 checks.

**Tests:** `LOG_DIR=logs/particles/brief_step3`, every suite exits 0 (lamp rain 360/360 and
12/12), art 0 failures.

**Unverified:** the splash droplets are real size and faint from a few metres; whether the author
wants them more visible. The particle count per street lamp is 7,750 (3,100 before); the GPU
price is unmeasured.

## The street lamps: a pool under each (#155)

**The instruction (#155):** "the street light lits entire road. make sure it light only road under
it radius. check how it is is real life and do it please."

**In the working tree, uncommitted,** in the world patch: `POST_SPREAD` 72 → 55, `POST_REACH`
30 → 15 m, and the street lamps' `spot_angle_attenuation` 0.5 → 1.5, so each lights a pool about
8 m in radius. **Tests:** `LOG_DIR=logs/particles/lamp_pool_155`, every suite exits 0, art 0
failures. **Unverified:** the pool in motion; the lamp's reflection now shows only within about
12 m of it.

## The brief, step 2: the streetlight (#154)

**The instruction (#154):** "alright proceed", then "Amber like your reference (Recommended)" for
the street lamps' light (C54).

**In the working tree, uncommitted,** in `tools/tuning/world/lamps_and_rings.patch` (which now
carries new files as well):
- `tools/art/build_streetlight.py`, new: run with
  `/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1
  --python tools/art/build_streetlight.py`; it writes
  `game/features/environments/industrial_loop/art/streetlight/streetlight.glb` (1,626
  triangles; slots "pole", "housing", "lens", "footing", "steel"; an empty "Lens").
- `tools/assets/streetlight_assets.json`, new: Poly Haven's `green_metal_rust` (1k), fetched
  with `python3 -I tools/assets/fetch_polyhaven.py tools/assets/streetlight_assets.json`, its
  imports set by `configure_imports.py` (the six other import files it touched were put back).
- `industrial_loop.gd`: `_lamp_post()` places the model and replaces its materials
  (`_streetlight_material()`); the light, amber `STREET_LIGHT_COLOR`, energy 90, sits at the
  "Lens" empty; `_halo(size, color)` now takes a colour; the depot keeps `WALL_LIGHT_COLOR`.
- `SOURCES.md`: rows for the texture and the model.

**An r1 change with it,** in `tools/tuning/r1/r1.patch`: B1's post scene scatters 5 (60), as the
brighter lamps had blown its amber to white; `test_lamp_rain_config.gd` reads each scene's own
strength. It assumes the world patch's lamps.

**Tests:** `LOG_DIR=logs/particles/brief_step2`, the same commands as #150: every suite exits 0
with the same counts, art 0 failures, and the cost script reads every effect the same as every
effect off.

**Unverified:** the model in the running game up close; the GPU price is unchanged in kind
(four shadowed spot lights, as before). Found, not changed: `rock_wall_02` and
`rustic_stone_wall` import without mipmaps or VRAM compression.

## The brief, step 1: the wet road's reflections (#153)

**The instruction (#153):** "Yes, start step 1", after the author kept the effects as they are
("Keep the game as it is (Recommended)") over their old picks from the options page.

**In the working tree, uncommitted,** in `tools/tuning/world/lamps_and_rings.patch` with #150
to #152 (`wet_asphalt.gdshader`):
- an uneven water film (`film`, slow noise, wetter round the puddles): the asphalt under it a
  quarter darker, roughness `FILM_ROUGHNESS` 0.16, its normal map flattened, and the stone tops
  (the brightest quarter of the aggregate, `stone_top`) kept bumpy at `WET_STONE_ROUGHNESS` 0.22;
- the rain rings in the film too (`FILM_RINGS` 0.45 of their strength), and where they are finer
  than the pixels, a smooth random tilt per patch of about two pixels (`dance_at()`, slope 0.05,
  changing five times a second, blended between two sizes so no seam shows).

**Tests:** `LOG_DIR=logs/particles/brief_step1`, the same commands as #150: every suite exits 0
with the same counts, art 0 failures, and the cost script reads every effect the same as every
effect off.

**Unverified:** the shimmer in motion in the running game and under MetalFX's temporal upscaling;
the GPU price of the rings, now on the film as well as the puddles.

## The depot lit from its wall (#151), each light a small pool (#152)

**#152:** "those lights shouldnt light up entire depot, it should lightup only things below those
lights in small radius". Each wall light's beam now points nearly straight down (10° out from
the wall), 40° each side with a soft edge (`spot_angle_attenuation` 1.5), reaching 9 m at energy
60, with a 1.2 m glow (`_halo(size)` now takes the size): a pool about 4 m across in front of each
door, the rest of the depot dark. Every suite passes (`logs/particles/depot_152/SUMMARY.txt`).
The values below are #151's first ones.

**The instruction (#151):** "those lights at shed looks so bad i mean, real physics and in real
life thats not how they are added near sheds, look for already available assets maybe", then "i
want them to be stuck onto the wall directly, i dont want any streetlight style lamps at depot".
With it, a pasted brief for a photorealistic rainy road, to be taken one part at a time ("Shed
lights, then brief step by step"), with volumetric fog off and the exposure fixed ("Keep them
fixed"). The street lamps' colour is open until the brief's streetlight step (C53).

**In the working tree, uncommitted until the author has looked,** in the same patch as #150
(`tools/tuning/world/lamps_and_rings.patch`, which now holds both, applying to HEAD):
- `industrial_loop.gd`: `_wall_light()` in place of the depot's three `_lamp_post()` calls:
  Poly Haven's Security Light (already in `depot_yard/polyhaven/models/`) on the wall above
  each roller door, 5.45 m up, its glass drawn with the street lamps' lens, casting no shadow
  itself; a spot light at its glass, aimed 35° from straight down and out over the apron, 60°
  each side, energy 140, reach 20 m, `spot_attenuation` 2, shadows to 45 m; the street lamps'
  glow; a B1 rain volume (the post scene) 4 m out from the wall and 0.45 m below the light,
  clear of the roof's 1 m overhang.
- `front_menu.gd`: the credits read "Textures, trees, plants, rocks and props from Poly Haven".
- `SOURCES.md`: a row for the Security Light.
- `test_lamp_rain_state.gd`: its message names the lamps as they are (4 posts, the depot's 3
  wall lights, the floodlight, the door lamp); the expected count, 9, is unchanged.

**Tests:** `LOG_DIR=logs/particles/depot_151` with the same commands as #150: every suite exits 0
with the same counts, art 0 failures, and the cost script reads every effect the same as every
effect off (`logs/particles/depot_151/SUMMARY.txt`).

**Unverified:** the wall lights in the running game and their GPU price (three shadowed spot
lights, as the three posts had); the bus stop's Poly Haven trash can, which ships, has no row in
`SOURCES.md` (found, not changed).

## The street lamps and the road's puddles (#150)

**The instruction (#150):** "can we add ripple effect when rain is falling under light on the
floor?? do research how it looks in real life and do it and can we make the lamp light more
realistic as in real life?" The research, with links to its sources, is in the prompt log (#150).
It lifts `CHANGE-BRIEF.md` §6's "do not change lamp behaviour" for the lamps themselves.

**In the working tree, uncommitted until the author has looked,** like r1.
`tools/tuning/world/lamps_and_rings.patch` is a committed copy: `git apply` restores it on HEAD
(checked with `git apply --cached --check`). r1's patch leaves these two files out and is
unchanged.
- `game/features/environments/industrial_loop/industrial_loop.gd`, `_lamp_post()` and the new
  `_halo()`, for all seven posts:
  - a `SpotLight3D` at the lens under the head, pointing down: 72° from straight down, energy
    60, reach 30 m, `spot_attenuation` 2 (falling off with the square of distance), the same
    colour and the same distance fade from 65 m, which B1's condition reads; shadows on every
    post, to 45 m (before: an omni light 0.4 m under the head, energy 3, attenuation 1.6, which
    also lit upward; shadows only on the depot's three);
  - the head: a dark metal housing and a bright lens beneath it (`_lens`, an HDR colour), in
    place of a head that glowed all over;
  - a halo: a 2.4 m additive billboard around the lens, fading where it meets geometry.
- `game/features/environments/industrial_loop/wet_asphalt.gdshader` (the valley road, the
  crossing and the depot yard):
  - puddles with defined edges and the stones at their rims, from the same noise, fewer of them
    (`PUDDLE_LEVEL` 0.62); their water flat (no road texture under it) and smooth;
  - raindrop rings in the water (`ring_slope()`, four layers, `rain_rings` to turn them off), in
    place of a fixed grid of waves that moved together; where the rings are finer than the
    pixels they widen and fade, and the water's roughness rises from 0.075 to 0.175.

**Tests, with the exact commands** (from the repository root):

```sh
LOG_DIR=logs/particles/lamps_150 scripts/run-test.sh <test>.gd 60   # every suite
LOG_DIR=logs/particles/lamps_150 scripts/run-test.sh test_night_dimming.gd 30  # and 60, 144
LOG_DIR=logs/particles/lamps_150 scripts/run-test.sh cost_effects.gd 60 300
python3 tools/tests/check_first_drive_art.py
```

- **Every suite** (`logs/particles/lamps_150/SUMMARY.txt`), all exit 0, no script or shader
  errors, with the same counts as `realistic_r1d`, and art 0 failures.
- **The cost script:** controls 0.002 and 0.003 ms against the game's 0.475 ms; every effect reads
  the same as every effect off.
- **Claude Code's renders** (scratch, not committed): the valley lamp before and after from four
  views; the puddles mapped with a copy of the shader that paints them red; rings seen in the
  lamp's reflection in a puddle from 2–4 m; every preview, with no script or shader errors.

**What the next run may rely on:**
- No test reads the post lamps' light or the road's puddles; `test_crossing.gd` reads only the
  crossing's paint.
- Findings:
  - `Build.luminous` makes an unshaded material, and Godot ignores an unshaded material's
    emission: only its albedo colour shows, so an HDR colour is what makes it bright;
  - rings show only in flat, smooth water: the old soft-edged puddles, half water and half
    textured road, hid them;
  - a puddle mirrors the lamp about a fifth of the way from the eye to the lamp (the eye 1.7 m
    up, the lamp 7 m).

**Unverified:**
- How it looks in the running game and in motion; MetalFX's temporal upscaling may soften rings.
- The GPU price: seven shadowed spot lights (three omni lights with cube shadows before) and the
  rings, four layers on each puddle pixel.
- Whether the author wants the road's new puddles: the road's look changes everywhere it uses
  this shader.
- B1's rain volume, 6 × 6 m under the head, is now smaller than the lamp's pool of light.

## Assignment 6, r1 applied at the author's direction: the realistic look (#145–#149)

**The instructions:**
- #146: "make them more realistic. i want the bigger droplets effect even under no lights in
  normal when driving. make everything realistic as fuck as if its a real world game", after the
  options page the author asked for in #145: https://claude.ai/artifact/3e4vVuGdFm9fBS5TndPFRZ;
- #147: "make wiper flick and roof spill more realistic. like give me ideas to choose from
  first", then the author's choices: every A1 idea, three of the four A2 ideas, and B1's
  splashes as its feature that the A effects don't use;
- #148: "make wiper flicker more visible and realistic and real physics as if in real life. go
  do research how it looks in real life first". The research and its sources are in the
  prompt log (#148) and `TUNING.md`;
- #149: "do the same thing do research of how the other three effects look in real life and
  redo them to match real life and realisitic." The research, with links to its sources, is in
  the prompt log (#149); the changes and predictions are in `TUNING.md`.

**In the working tree, uncommitted until the author's verdicts** (the handout: "Do not commit"
until the verdict). `tools/tuning/r1/r1.patch` is a committed copy: `git apply
tools/tuning/r1/r1.patch` on `4f73f98` restores it (checked with `git apply --cached --check`).
- `game/effects/scatter_particle.gdshader` and its `.uid`, new: the particle shader for all four
  effects (`TUNING.md` lists its parts). It is an effect resource, not in `game/shaders/`. The
  water is drawn like the windshield's own drops (`rain_drops.gdshaderinc`), and a drop turned
  along its motion draws as a comet.
- The six effect scenes: every draw material is a `ShaderMaterial` running that shader. A1 has
  six emitters (`WaterSheet`, `HeavyDrops`, `SpillWater` and `PillarRunoff` are new) and A2 four
  (`Rivulets` and, from #149, `WaterWash`, a clear sheet of water drawn first, are new); their
  values are in `TUNING.md`. #149 also changed B1 (real drop sizes and speeds, streaks
  stretched by speed, 2,000 drops a post lamp) and B2 (a short jet, gone in 1.6 s), and gave
  the shader a `ripple` setting for A2's sheet.
- The shader's water also shows, in each drop's upper part, an average of the headlit scene
  below it (`ground_reach`), and reflects at least 35% of the night sky's glow over all of it.
- `van_particles.gd`:
  - each van gets its own copy of the flick's and spill's process materials, since their gravity
    changes at runtime;
  - the flick is turned to the windshield's frame and placed at the blade tip, its bow-wave
    sheet laid along the blade (`_lay_along_blade`); each tick its
    gravity is the still air's plus the air's push up the glass, or back along the side for the
    run-off (`_blow_flicks`), none parked or reversing;
  - the run-off is thrown only above 5 m/s; a spill's water is thrown by the first top turn
    within 3 s of it;
  - the spill is turned to the windshield's frame at the roof lip (#149), and each tick its
    gravity is the still air's plus its water's surge as the van's speed changes
    (`_pour_spill`);
  - three thin colliders follow the curved windshield, each a plane fitted to a third of the
    glass model (`_fit_glass`);
  - `setup()` takes the windshield's `MeshInstance3D`, and `van_presentation.gd`'s one call
    passes it.
- The previews fix the new emitters' seeds (`WaterWash` last, so the others keep theirs);
  `cost_effects.gd` restarts them.
- `particle_readback.gd` reads a `ShaderMaterial` and per-axis curves, and checks that an emitter
  uses no sub-emitter, turbulence or driven `amount_ratio`.
- The four configuration tests take the new values, B1's with each lamp's own counts and its
  per-axis stretch; the A1 state test adds the colliders, the air's push, the run-off at speed,
  the spill's water and freeing the van; the A2 state test adds the water's surge;
  `test_exhaust_vapour_state.gd` expects an amount of 300.

**Committed:**
- this handoff;
- `TUNING.md`: r1 for each effect, with the predictions;
- the prompt log (#145–#149);
- `scripts/capture-strips.sh`: `FROM=<commit>` renders that commit's game from a temporary
  checkout;
- `tools/tuning/r1/r1.patch`, in place of the first proposal, which stays at `bf962da`;
- `logs/particles/realistic/` (r1 as of #146), `logs/particles/realistic_r1b/` (as of #147),
  `logs/particles/realistic_r1c/` (as of #148) and `logs/particles/realistic_r1d/` (as of
  #149).

**Tests, with the exact commands** (from the repository root):

```sh
HOME=$PWD/.scratch-home /Applications/Godot.app/Contents/MacOS/Godot --headless --editor \
  --path game --import
LOG_DIR=logs/particles/realistic_r1d scripts/run-test.sh <test>.gd 60   # every suite
LOG_DIR=logs/particles/realistic_r1d scripts/run-test.sh test_night_dimming.gd 30  # and 60, 144
LOG_DIR=logs/particles/realistic_r1d scripts/run-test.sh cost_effects.gd 60 300
python3 tools/tests/check_first_drive_art.py
```

- **The import:** exit 0 with no errors.
- **Every suite** (`logs/particles/realistic_r1d/SUMMARY.txt`), all exit 0, no script or shader
  errors:
  - the earlier suites with their baseline counts: 64/64, 0 failures, 92/92, 21/21, 12/12, 25/25,
    33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 15/15, 29/29, 13/13, 20/20, 7/7, 30/30
    ×3, and art 0 failures;
  - configuration 339/339, 217/217, 255/255 and 44/44;
  - state 22/22, 13/13, 12/12 and 10/10.
- **The cost script** (run alone, the log kept): controls 0.002 and 0.003 ms against the game's
  0.456 ms. A1 reads +0.071 ms while its rounds vary by 0.164 ms (one slow round, up to
  3.4 ms), A2 +0.018, B1 +0.005 and B2 +0.005 ms, within 0.049 ms: all read the same as every
  effect off, so still no GPU particle process headless. A first run, made while Claude Code's
  renders ran, read +0.001 to +0.006 ms within 0.009.
- **The only ERROR lines:** the same engine messages as before tuning. A verbose run names the
  resources still in use at exit as `wiper.wav` and `collision.wav`, sounds still playing, not
  the effects.

**What the next run may rely on:**

- r1 renders in the game as the page shows: Claude Code rendered every preview from the working
  tree into its scratch folder, with A1 also at 50 km/h and in the depot (the previews use fixed
  seeds).
- `FROM=4f73f98 scripts/capture-strips.sh 0 …` renders r0. It was tested for A1 at 50 km/h, into
  the scratch folder, and its temporary checkout was removed.
- Findings from this run:
  - The windshield model is curved, 3.4 cm proud of its plane at the middle and 7–12 cm behind it
    at the sides; the wipers sweep the plane.
  - GPU trails redraw every draw pass once per trail section, so a bead cannot head a trail, and
    a trail misbehaves once its particle rests; rigid collision works for local-coordinate
    particles against colliders that move with them.
  - Turned along their motion, particles face the driver's camera correctly even with the
    mirrors' cameras drawing them too.
  - At night only a particle's emission shows; a lens that shows only the dark scene behind it
    disappears, so the water copies the windshield drops' sky-filled lower half.
  - A test that times a deceleration counts ticks with the van's clock, not a fixed duration.
  - Measured in renders of the parked flick: drops showing only the dark scene lifted their
    pixels by 1–3 levels of 255; with the bow-wave sheet, the average view below and the sky's
    reflection, the sheet's frames lift them by a median of 18–23 and up to 47.
  - The previews repeat in their effects, but the game's own background rain is not seeded.
  - #149: a transparent particle that shows the screen copy hides any transparent particle drawn
    before it, since the copy holds only opaque objects; A2's clear sheet hid its own streams
    until `sorting_offset` −0.25 m drew it first.
  - #149: turning the spill to the glass's frame kept its water's angles in the world (10.4°
    off the glass, the rivulets 5° into it), measured in the van.
  - #149: with every seed fixed, two renders that differ in one emitter differ only where it
    draws, so its effect can be measured (A2's sheet: 2.9% of the frame at 0.47 s).

**Waiting on the author (`TUNING.md`):**

1. If the Godot editor is open and says files changed on disk, choose Reload, not Ignore: Ignore
   and a later save would write r0's scenes back over r1.
2. Look at the four effects in the game at 1280×800:
   - the wiper flick, parked and driving on the dark valley road, and in the depot;
   - a hard brake at the office, with the wipers running;
   - a lamp on the valley road;
   - the exhaust at the office.
3. Capture `FROM=4f73f98 scripts/capture-strips.sh 0`, then `scripts/capture-strips.sh 1`, and
   the A1 variants named in `TUNING.md`.
4. Give a verdict per effect.
   - **For each effect kept,** Claude Code commits its part of r1. The author adds the brief's
     dated revisions, as the assignment says ("If you keep it, add a dated revision to the
     brief's settings"; `TUNING.md` agrees), and Claude Code may draft their wording from the
     list under each effect in `TUNING.md`. That list includes revision 6: B1's feature that the
     A effects don't use is its splash sub-emitter (#147).
   - **For each effect reverted,** Claude Code restores its part from `4f73f98`.

**Unverified:**

- How r1 looks in the author's strips and in the running game, which decide.
- r1's GPU price:
  - more particles (A1 804 at its peak, A2 264, B1 3,100 a post lamp and up to 24,800 at eight
    post volumes, B2 300);
  - a shader that reads the screen for A1's and A2's water, up to four times a pixel for the
    flick's drops;
  - three more particle colliders;
  - the windowed frame-time check is the author's (§8).
- Whether the parked flick on the unlit road reads as real: the sheet shows; the drops after
  it stay small and faint, as real ones are there.
- The wind speed at which drops of each size start to climb: no measured value was found, so
  the air's push stays an estimate.
- The side-window run-off is beyond the pillar, out of the driver's view in these strips; it is
  seen through the side window and from outside.
- The tailpipe's position (revision 2).
- #149: whether the author wants A2's clear sheet, which is close to the "Clear sheet" idea not
  chosen in #147 (the streams stay on top of it here); B1's slowest drops fade out 2–4 m above
  the ground instead of landing (`TUNING.md`, "A known gap"); B2's jet speed and how fast it
  stops are Claude Code's estimates, and no source gave how long exhaust vapour stays visible.

## Assignment 6, the build: effects, wiring, previews, fixes, price and documents (#142–#144)

**The instruction (#142):** finish every agent part following best practice, and leave the
author's own tasks for the end. Then #144: make all four effects clearly visible, as in the real
world.

**Files changed (committed):**

- **The effects:** `game/effects/` holds four scenes, three B1 variants and five textures, with
  `tools/make_particle_textures.py`.
- **The controllers:**
  - `game/features/vehicles/freight_van/van_particles.gd`, new, for A1, A2 and B2;
  - `game/features/environments/industrial_loop/lamp_rain.gd`, new, for B1; its hide time comes
    from the scene's lifetimes (1.35 s);
  - the hooks: `van_presentation.gd`, `industrial_loop.gd`, and `throttle` as a member in
    `freight_van.gd`.
- **The previews:** `game/previews/` (the shared `preview_fixture.gd` and one per effect), left
  out of the export (`game/export_presets.cfg`).
- **The tools:** `scripts/capture-strips.sh`, new; `scripts/run-test.sh` (`7f1f7bb`).
- **The tests:**
  - `game/tests/`: four configuration tests, four state tests, `particle_readback.gd` and
    `cost_effects.gd`;
  - `logs/particles/` holds every run, each mutation with its `MUTATION.md`, and the leak
    probe.
- **Documents:**
  - `CHANGE-BRIEF.md`, revisions 1–5;
  - `CLAUDE.md` (`05eefd3`);
  - `TEST-REPORT.md`, `SOURCES.md` and `README.md`, each with an Assignment 6 section first;
  - `TUNING.md`, new;
  - `FRICTIONAL.md`, the prompt log (#143–#144) and this file.

**Tests, with the exact commands** (from the repository root; logs under `logs/particles/`):

```sh
LOG_DIR=logs/particles/<step> scripts/run-test.sh <test>.gd 60
LOG_DIR=logs/particles/<step> scripts/run-test.sh test_night_dimming.gd 30  # and 60, 144
LOG_DIR=logs/particles/cost scripts/run-test.sh cost_effects.gd 60 300
python3 tools/tests/check_first_drive_art.py
```

- **Every suite before tuning** (`logs/particles/suites_before_tuning/SUMMARY.txt`), all exit 0:
  - the earlier suites with their baseline counts: 64/64, 0 failures, 92/92, 21/21, 12/12, 25/25,
    33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 15/15, 29/29, 13/13, 20/20, 7/7, 30/30
    ×3, and art 0 failures;
  - configuration 70/70, 68/68, 234/234 and 42/42;
  - state 9/9, 11/11, 12/12 and 10/10.
- **The cost script:** controls 0.002 and 0.003 ms against the game's 0.484 ms. Every effect is
  within −0.031 to +0.024 ms of it while the rounds vary by up to 0.165 ms: no GPU particle
  process runs headless.
- **The mutations:** all six exit 1, as in `TEST-REPORT.md`.
- **The only ERROR lines:** the engine's DummyShader leak, "resources still in use", and the save
  test's damaged file, explained in `TEST-REPORT.md`.

**What the next run may rely on:**

- Every effect fires on the right game state and on the preview's frames, headless and in a
  window. Drawn solid red for one check, each draws where it should.
- The build matches the brief: revisions 4 (`billboard_keep_scale`) and 5 (the streak's width).
- Godot 4.7.2 runs `restart()` with `preprocess` about three frames late, and it does re-run the
  preprocess.
- A capture window takes the keyboard; the previews ignore real input.

**Waiting on the author (the tuning loop, `TUNING.md`):**

1. Capture the before strips: `scripts/capture-strips.sh 0`.
2. Approve revision r1, the scattering draw material for each effect, or change it. Its patch
   and shader wait in `tools/tuning/r1/`, outside `game/`, so nothing imports or exports them,
   and they change nothing until applied with
   `python3 -I tools/tuning/r1/apply_r1.py tools/tuning/r1/scatter_particle.gdshader`:
   - it adds `game/effects/scatter_particle.gdshader`;
   - it swaps each effect's draw material;
   - it teaches `particle_readback.gd` to check a shader material;
   - it updates the four configuration tests.
3. After r1: capture `scripts/capture-strips.sh 1`; Claude Code compares; the author judges in
   the game.
4. r2 is proposed after r1's strips, for the sizes and counts the brief's own scale asks for: A1's
   drops at 2–5 px and B2's plume to 0.5–0.8 m.

**Unverified:**

- How the effects look in the record: no strip has been captured by the author yet.
- The GPU price: Godot's GPU timer read 0 on Metal in Run 17.
- The tailpipe's position (revision 2).

## Assignment 6, step 1: the old brief moved, and the brief template (approved: #138)

**The effects (C52):** A1 the wiper flick and A2 the roof spill on hard braking, both graded as
Effect A; B1 rain in every lamp's light and B2 exhaust vapour as Effect B. Real-life physics
throughout. Whether the B effects are graded is open.

**Files:**

- **Moved, unchanged:** `CHANGE-BRIEF.md` to `docs/PHASE_BRIEF.md` (SHA-256 `6ed86df9…`, the same
  as at `5d5ca7e`), committed as a rename on its own (`7bbf0a4`).
- **New:**
  - `CHANGE-BRIEF.md`: the Assignment 6 template, headings only, for the author's text;
  - `docs/PARTICLE_RESEARCH.md`: facts from the code, published numbers and Godot 4.7.2's
    property names, for the author's brief. It is not the brief.
- **Changed:** `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` (#131–#138), `docs/DESIGN_DECISIONS.md`
  (C52) and this file.

**Tests:** none run. Only documents changed. Nothing in the game, tests or tools reads the
brief's contents; three checks name it in their labels only (`test_materials.gd:111`,
`test_night_dimming.gd:85`, `check_first_drive_art.py:136,247`). The Assignment 6 baseline is
run with the test runner change, after the brief.

**What the next run may rely on:**

- `CLAUDE.md` still imports `@CHANGE-BRIEF.md`, which is now the Assignment 6 template. Its other
  mentions of the old brief's sections now mean `docs/PHASE_BRIEF.md`. The assignment's Step 1
  rewrites `CLAUDE.md`.
- The property names in `docs/PARTICLE_RESEARCH.md` §7 come from Godot 4.7.2's own API dump
  (`--dump-extension-api`, run with a scratch home in Claude Code's scratch folder).

**Unverified:**

- Everything marked "estimate" or "suggestion" in `docs/PARTICLE_RESEARCH.md`.
- Whether the Visual Profiler shows GPU time on Metal (Run 17 found Godot's GPU timer at 0).

**Next, each step approved on its own:**

1. The author writes the brief and commits it as the author's own commit, before any agent
   prompt.
2. The test runner: `realtime` mode and a timeout argument added, keeping the scratch home and
   the save-folder check, and failing when the test file does not exist. Then the baseline.
3. The assignment's Step 1: `CLAUDE.md`, from the author's `claude -p` run.

**No tag yet (#139):** `a6` goes on the final submission commit only, after the film records
and a fresh clone of that commit passes every test.

## Phase 2, step 1b: missions in a row, and the progress file's version 2 (approved: #129)

**Files:**

- **New:**
  - `game/features/missions/the_wrong_cargo/the_wrong_cargo.gd` and its `.uid`: Mission 2's name,
    places, checkpoint check, start save and title scene. Nothing in it is playable yet;
  - `game/tests/test_mission_two.gd` and its `.uid`: 7 checks.
- **Changed:**
  - `game/shared/save/save_file.gd`: `read(valid, upgrade)`, the upgrade step;
  - the Night Freight mission script: version 2, `_upgrade()`, `handed_on`, Mission 2's check by
    name, and finishing into Mission 2's start;
  - `game/app/first_drive.gd`: `cargo`, `_mission`, `_pick_mission()` and `_has_progress()`. The
    title, Continue, pause, Recover van and the start follow the current mission;
  - `driving_hud.gd`: `_eyebrow` and `set_mission()`;
  - `test_save_rules.gd` (29 checks) and `test_collision.gd` (44), with the reasons in
    `CHANGE-BRIEF.md`.
- **Docs:** `CHANGE-BRIEF.md`, this file and #129.

**What the next run can rely on:**

- **Versions:** progress is version 2 (`PROGRESS_VERSION` in Mission 1); settings stay version 1.
- **Reading:** `SaveFile.read(valid, upgrade)` upgrades an older file in memory, one version at a
  time, then reads the version again. The file on disk is rewritten only at the next checkpoint.
- **Which mission runs:**
  - Mission 1 (`$DrivingTrial`) still reads the progress file;
  - a Mission 2 save leaves Mission 1 `complete`, with the file in `handed_on`;
  - the app then runs Mission 2 (`cargo`, the `TheWrongCargo` node), and `_mission` is whichever
    is current.
- **Mission 2's interface,** as the app uses it:
  - `MISSION`, `NAME`, `START`, `TITLE_EYE`, `TITLE_LOOK` and `TITLE_FOV`;
  - `stage`, `recovery_pose` and `fleeing`;
  - `configure(van, config)`, `recover()`, `place_reached()` and `place_next()`;
  - the `objective_changed` signal;
  - the static `valid_progress()` and `start_progress()`, which Mission 1 calls. Mission 2 must
    not preload Mission 1, which preloads it.
- **For now,** every Mission 2 checkpoint starts the van in the depot bay.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite before the build (`logs/phase_2/step1b/baseline/`) | all pass |
| the new and changed tests on the old code (`before/`) | `test_mission_two` 0/1, `test_save_rules` 26/29, `test_collision` 42/44; each exit 1 |
| the same three on the new code (in the agent's scratch folder) | 7/7 and 44/44; `test_save_rules` 28/29, because its launch check still expected version 1 |
| `test_save_rules.gd` once that check expected version 2 (scratch folder) | 29/29, exit 0 |
| `mutation_no_upgrade/`: Mission 1 reads without its upgrade step | 24/29, exit 1 |
| `mutation_name_unchecked/`: any `[cargo]` section taken as Mission 2 | 28/29, exit 1: "harbour_run" loads as Mission 2 |
| every suite (`suites/`) | all pass: 64/64, 0 failures, 92/92, 21/21, 12/12, 30/30 ×3, 25/25, 33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 15/15, 29/29, 13/13, 20/20, 7/7; art 0 failures; the real save folder never changed |
| `HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import` (`import/`) | exit 0, no errors or warnings; the two new `.uid` files; the real folder unchanged |

**Found, not changed:** `scripts/run-test.sh` exits 0 when the test file does not exist. The first
suite loop here ran under zsh, which gave every test a wrong name, and every run exited 0 with no
result line. Those logs were deleted and the suites run again with bash. A fix to the wrapper is
its own step.

**Not verified:**

- **Mission 2's title shot** was checked headless only, by the camera's place. It has not been
  seen in a window.
- **The author's checks** of saving and the keyboard (Assignment 10) are still to come.

## Run 34: the front door, design A (approved: #123; C50)

**Files:**

- **New:**
  - `game/features/ui/menus/front_menu.gd`: the title, pause, settings, credits and "ask first"
    screens;
  - `game/features/ui/menus/menu_blur.gdshader`: the blur behind every screen but the title;
  - `game/tests/test_menus.gd`: 20 checks;
  - `tools/captures/capture_menus.gd`.
- **Changed:**
  - `driving_hud.gd`: the old panel is gone. It builds the front menu and keeps the settings
    logic, and gains `show_title()`, `show_pause()` and `reveal()`;
  - `game/app/first_drive.gd`: the title camera and scene, the title's choices, back to the title
    in place, and the pause facts;
  - the mission script: `NAME`, `TITLE_EYE`, `TITLE_LOOK` and `TITLE_FOV`, `reload()`, and the new
    objective line;
  - `van_presentation.gd`: `settle()`;
  - `driving_audio.gd`: `title_ambience()`;
  - `test_collision.gd`: three checks, with the reasons in `CHANGE-BRIEF.md`.
- **Docs:** `CHANGE-BRIEF.md`, this file, C50, #122–#123 and `docs/AUDIO.md`.
- **Evidence:** `evidence/phase_1/menu/run34/` (`menu_sheet.png`). The mockups are on the private
  canvas https://claude.ai/artifact/KMksj4rmd9VUdFjXt7koKN.

**What the next run can rely on:**

- **Launch:** the app opens on the title, paused. `_resume()` and `resume_requested` still start the
  drive the old way, so the tests that skip the menu are unaffected.
- **The menu's API:**
  - `hud.menu` is the front menu. `screen()` names the open screen: "title", "pause", "settings",
    "credits", "confirm", or "" when it is closed.
  - Its signals are `continue_chosen`, `new_game_chosen`, `resume_chosen`, `recover_chosen`,
    `main_menu_chosen`, `quit_chosen` and `settings_left`.
- **Each mission's title scene** is `TITLE_EYE`, `TITLE_LOOK` and `TITLE_FOV`, around its
  `START`. Mission 2 needs the same three.
- **Back to the title:** `_back_to_title()` resets the session and calls the mission's `reload()`.
  The ending uses it too.
- **The volumes** move 5% per ← or →, through the menu's own handler. Godot 4.7's HSlider has no
  keyboard-step setting.
- **Windowed captures** of the menus draw each still themselves (`RenderingServer.force_draw`),
  because macOS stops drawing a covered Godot window.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite before the build (`logs/phase_1/run34/baseline/`) | all pass |
| `LOG_DIR=logs/phase_1/run34/before scripts/run-test.sh test_menus.gd 60` | 0/1, exit 1: the HUD had no front menu |
| `LOG_DIR=logs/phase_1/run34/suites scripts/run-test.sh test_menus.gd 60` | 20/20, exit 0 |
| `mutate_run34.py` (in the agent's scratch folder; logs in `logs/phase_1/run34/mutation_*`) | no focus 4/20; unnamed slider 19/20; Esc on the title starting the game 12/20; title camera not current 17/20; each exit 1 |
| every suite (`logs/phase_1/run34/suites/`) | all pass: 64/64, 0 failures, 92/92, 21/21, 12/12, 30/30 ×3, 25/25, 33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 15/15, 26/26, 13/13, 20/20; art 0 failures |
| `HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import` (`import/`) | exit 0, no errors or warnings; three new `.uid` files; the real folder unchanged |
| `HOME="$PWD/.scratch-home" Godot --path game --script ../tools/captures/capture_menus.gd -- ../evidence/phase_1/menu/run34` (windowed) | ten stills and `menu_sheet.png`; two earlier tries stalled while the window was covered |

**Not verified:**

- **The author's checks** (Assignment 10): start, play, pause and quit by keyboard alone, and what a
  screen reader announces, if tried. The save check (#110) is also still to come.
- **Frame rate:** not measured on the title or pause screens.
- **Fonts:** DIN Condensed and SF Pro are system fonts. They were seen in the windowed stills, but
  not on another Mac.

## Run 33, step 2: the passenger mirror turned toward the driver (approved: #120; C49)

**Files:**

- `van_presentation.gd`:
  - `MIRROR_HEAD`, `MIRROR_ARM`, `MIRROR_TURN` and `_turn_passenger_mirror()`;
  - the passenger holder's transform;
  - the mirror camera's pose turned into its holder's frame.
- `game/tests/test_mirrors.gd` (13 checks).
- `tools/captures/capture_mirrors.gd`, now with passenger views.
- Docs: `CHANGE-BRIEF.md`, this file, C49 and #120.
- Evidence: `evidence/phase_1/mirror/run33_step2_proposal/` and `run33_step2/`.

**What the next run can rely on:**

- **The door mesh:** `PassengerDoor`'s mesh is rebuilt when the van is built, without the mirror
  head. The head is `PassengerMirrorHead`, a sibling under the `Iveco` node, turned 25° about the
  arm's root (`_passenger_turn`).
- **Triangle counts** under the `Iveco` node are unchanged.
- **The passenger reflection's holder** (`PassengerMirror`) carries that turn. Mirror camera poses
  are built in their holder's frame, so any future turned holder works too.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `LOG_DIR=logs/phase_1/run33/step2_before scripts/run-test.sh test_mirrors.gd 60` | 11/12, exit 1: 48 of 101 in sight, 65° off its face |
| after the turn, aim check extended (`step2_aim_before/`) | 12/13, exit 1: the passenger mirror looked 29.7° into the van's side |
| after turning the view into the holder's frame (`step2_first/`) | 13/13: 62 of 101, 42°; passenger aim 4.7° inside to 10.6° outside |
| `mutation_passenger_not_turned`, `mutation_view_not_turned` | each 12/13, exit 1 |
| every suite (`step2_suites/`) | all pass, the same counts as step 1 with mirrors 13/13; art 0 failures |
| `capture_mirrors.gd -- ../evidence/phase_1/mirror/run33_step2` (windowed, on battery) | `passenger_mirror_sheet.png`; 70.2 FPS at the start, 75.3 FPS with a van behind |

**Not verified:** the author's look in play. At night the passenger mirror mostly reflects dark
forest; the van's lit right side, along its inner edge, is mostly behind the door frame.

## Run 33: real door mirrors and the yard gravel at real size (approved: #119; C48)

**Files:**

- `game/features/vehicles/freight_van/van_presentation.gd`:
  - `_mirrors()`, `_mirror()`, `_glass_piece()`, `_field()`, `_reflection()`,
    `_reflected_light()`: the reflections, their cameras and their lighting;
  - `_tail_glow_lights()`: the tail lamps' glow;
  - the mirror schedule in `update_vehicle()` (`MIRROR_RATES`, `REVERSE_RATE`,
    `mirror_updates`);
  - the reverse camera's cull mask (7);
  - removed: `MIRROR_CAMERA`, `MIRROR_GLASS` (the old position), `MIRROR_GLASS_SIZE`,
    `WIDE_GLASS`, `WIDE_GLASS_SIZE`, `MIRROR_UPDATES_PER_SECOND`, `_mirror_glass()`,
    `_mirror_timer` and `_mirror_turn`.
- New in the van's folder:
  - `mirror_glass.gdshader`, the glass;
  - `mirror_glass.gd`, the rule that finds the mirror glass in the model;
  - `art/iveco/mirror_glass_left.tres` and `mirror_glass_right.tres`, the glass it found.
- `game/features/environments/industrial_loop/industrial_loop.gd`: `MOON_LAYER`; the probe's cull
  mask; the yard and forecourt gravel projected in metres.
- New tools:
  - `tools/art/extract_mirror_glass.gd` makes the two `.tres` files;
  - `tools/captures/capture_mirrors.gd` takes the evidence.
- Tests:
  - new `game/tests/test_mirrors.gd` (11 checks);
  - `game/tests/test_cockpit.gd` (25) and `game/tests/test_dash_screen.gd` (15), with the reasons
    in `CHANGE-BRIEF.md`.
- Docs: `CHANGE-BRIEF.md`, this file, `PERFORMANCE.md`, C48 and #119.
- Evidence: `evidence/phase_1/mirror/run33_options/`, `run33_fix/` and `run33/`.

**What the next run can rely on:**

- **Viewports and cameras:** `mirrors` holds the two door-mirror viewports, driver's first. Each has
  one HDR camera with its own linear-tonemapped copy of the world's lighting. `mirror_cameras`
  holds the reverse camera first, then the two mirror cameras; each camera's pose follows its
  frame in `_mirror_frames`.
- **Glass and layers:** the reflections are `MainGlass` and `WideGlass` under `DriverDoorGlass`
  and `PassengerMirror`, on render layer 8 (`MIRROR_LAYER`). They are hidden while the van is not
  occupied. The driving camera's cull mask is 15.
- **The moon** is on render layer 4. A camera that should see moonlight must draw layer 4; the
  door-mirror cameras do not.
- **Rebuilding the glass:** if the Iveco model is converted again, rerun
  `Godot --headless --path game --script ../tools/art/extract_mirror_glass.gd` (with the scratch
  home). `test_mirrors.gd` fails if the saved glass no longer matches the model.
- **Spotlights on the van:** besides the headlights (forward), the reversing lamps (white, back)
  and the tail glow (red, back, `TailGlowLeft` and `TailGlowRight`).

**Commands and real results:**

| Command | Result |
| --- | --- |
| `HOME="$PWD/.scratch-home" Godot --headless --path game --script ../tools/art/extract_mirror_glass.gd` | 55 main and 46 wide-angle triangles per door, both saved |
| `LOG_DIR=logs/phase_1/run33/before scripts/run-test.sh test_mirrors.gd 60` | 0/11, exit 1 |
| the same after (`first/`, `check/`) | 11/11 |
| five mutations (`mutation_ldr_screen`, `mutation_straight_back`, `mutation_moon_in_mirrors`, `mutation_stretched_gravel`, `mutation_shown_from_outside`) | each 10/11, exit 1, failing only its own check |
| every suite (`suites/`) | 64/64, 0 failures, 92/92, 21/21, 12/12, 30/30 ×3, 25/25, 33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 15/15, 26/26, 11/11; art 0 failures; the real save folder unchanged |
| `HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import` (`import/`) | exit 0, no errors or warnings; only three new `.uid` files; the real folder unchanged |
| `HOME="$PWD/.scratch-home" Godot --path game --script ../tools/captures/capture_mirrors.gd -- ../evidence/phase_1/mirror/run33` (windowed, on battery) | 11 stills and `mirrors_sheet.png`; 69.8 FPS at the start, 74.8 FPS with a van behind |
| the prototypes' frame times, in one session on battery | today's mirrors 12.40 ms, the new ones 13.25 ms (+0.85); the driver's mirror every frame +3.7 ms |

**Not verified:**

- the author's look at the mirrors in play;
- the frame rate on mains power;
- the passenger mirror from the seat, which is mostly hidden: it sits just past the front edge of
  the passenger window (#120).

## Run 32: reversing lamps and a working reverse camera (approved: #118; C47)

**Files:**

- `van_presentation.gd`: `REVERSE_LENS`, `REVERSE_LAMP`, `REVERSE_ENERGY`, `REVERSE_RANGE`,
  `REVERSE_GAIN`, `_reversing_lamps()`, and the reverse camera's `CameraAttributesPractical`.
- `game/tests/test_dash_screen.gd` (15 checks) and `game/tests/test_headlights.gd`, which counts
  only forward-pointing lights as headlights.
- Evidence: `evidence/phase_1/dash/run32/`.

**What the next run can rely on:**

- In reverse with the engine running, `ReversingLenses` (on the van's body) glows, and two backward
  `SpotLight3D`s are visible. In drive both are hidden.
- The reverse camera's exposure is 3x.
- Tests that look for spotlights on the van must now tell headlights (pointing forward) from
  reversing lamps (pointing back).

**Commands and real results:**

| Command | Result |
| --- | --- |
| `LOG_DIR=logs/phase_1/run32/before scripts/run-test.sh test_dash_screen.gd 60` | 14/15, exit 1: 0 lamps, 1.0x |
| the same after (`first/`) | 15/15 |
| lamps kept off (`mutation_lamps_off/`) | 14/15, exit 1 |
| the first full run | `test_headlights.gd` 21/29 (it took all four spotlights for headlights); `test_cockpit.gd` 24/25 (the lens copy sat inside the converted model) |
| after moving the lens copy to the body and selecting forward lights; every suite (`suites/`) | 64/64, 0 failures, 92/92, 21/21, 12/12, 30/30 ×3, 25/25, 33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 15/15, 26/26; art 0 failures |
| `capture_dash_screen.gd -- evidence/phase_1/dash/run32` | the reverse picture's mean brightness 26.6 before, 45.0 after |

**Unverified:** the rear of the van in reverse seen from outside, in a window.

## Run 31: back onto the road, the van on the forecourt, bay 2, kerbs (approved: #117; C46)

**Files:**

- **`industrial_loop.gd`:**
  - `SHOULDER` and `_shoulder()`: the verge's sloping outer edge;
  - `FORECOURT`, `VAN_PARKING`, the forecourt's gravel and clearing;
  - the floodlight aimed at the van.
- **Mission `first_drive.gd`:** `START` on the forecourt (568, -0.02, 123.5), facing west; the run
  sheet says bay 2.
- **`navigation_display.gd`:** bay 2.
- **`driver.gd`:** `STEP_REACH`, `STEP_HOLD`, `_step_top` and `_hold_step()`.
- **Tests:** `test_ghat_road.gd` (33 checks) and `test_on_foot.gd` (49 checks).
- **Evidence:** `evidence/phase_1/start/run31/`.

**What the next run can rely on:**

- **The road's edge:** the shoulder slopes into the ground, so nothing gets stuck coming back onto
  the road on flat stretches.
- **The start:** the van starts on the forecourt, out of the lane. Every suite, both Assignment 5
  suites included, passes with it.
- **Ethan's step:** he climbs steps up to 30 cm in one rise; 50 cm stops him.
- **Next, waiting for the author's OK:**
  - **reverse camera:** white reversing lamps and a low-light camera;
  - **mirrors:** real reflections instead of self-lit screens.

**Commands and real results:**

| Command | Result |
| --- | --- |
| off-road probe at samples 40, 120, 330, 640 and 760, both sides (before) | stuck at 40 and 120, blocked by the verge strip with a level normal |
| `LOG_DIR=logs/phase_1/run31/before scripts/run-test.sh test_ghat_road.gd 60` | 31/32, exit 1: the van stays off the asphalt on both sides |
| the same after the shoulder (`first/`), and the probe | 32/32; back on the asphalt in 3.5–6 s at 40 and 120 |
| step probe at 10–30 cm, before and after `_hold_step()` | before: 20–30 cm bobbed; after: one rise each |
| `test_on_foot.gd`, with the step removed (`mutation_no_step/`) | 48/49, exit 1 |
| every suite, with `LOG_DIR=logs/phase_1/run31/suites` | 64/64, 0 failures, 92/92, 21/21, 12/12, 30/30 ×3, 25/25, 33/33, 12/12, 49/49, 21/21, 44/44, 12/12, 13/13, 12/12, 14/14, 26/26; art 0 failures |

**Unverified:** pulling out of the forecourt by hand in a window, and puddles under the street lamps
near the depot.

## Run 30: low beams reach about 40 m, high beams further (approved: #115; C45)

**Files:**

- **Changed:**
  - `tools/make_low_beam_pattern.py`: `CUTOFF_ABOVE_AXIS` 0.6, `STRAY` 0.02;
  - both beam images, regenerated;
  - `van_presentation.gd`:
    - `LOW_BEAM_RANGE` 70 and `HIGH_BEAM_RANGE` 260;
    - `LOW_BEAM_ENERGY` 650 and `HIGH_BEAM_ENERGY` 850, set by `_aim_beam()`;
  - `game/tests/test_headlights.gd`: `_check_reach()` and the high-beam check (21 checks).
- **Evidence:** `evidence/phase_1/beams/run30_options/` and `evidence/phase_1/beams/run30/`.

**What the next run can rely on:**

- **Low beams:** they light the road to about 37 m, measured where the light falls to a tenth, and
  fade out by 70 m.
- **High beams:** 850 against 650, with a reach of 260 m.
- **The road beyond 50 m** at the start straight reads 29.1 on low beams and 106.1 on high beams;
  lights off, it reads 24.6.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `LOG_DIR=logs/phase_1/run30/before scripts/run-test.sh test_headlights.gd 60` | 19/21, exit 1: 63 m and 120 m; 220 m with 650 against 650 |
| the same after (`logs/phase_1/run30/first/`) | 21/21: 37 m, fading out by 70 m; 260 m with 850 against 650 |
| the committed images and the 120 m reach put back (`mutation_old_reach/`) | 19/21, exit 1 |
| every suite, with `LOG_DIR=logs/phase_1/run30/suites` | 64/64, 0 failures, 92/92, 21/21, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 48/48, 21/21, 44/44, 12/12, 13/13, 12/12, 14/14, 26/26; art 0 failures |
| `capture_beams.gd -- evidence/phase_1/beams/run30` | low 80.8/29.1, high 144.1/106.1, off 18.3/24.6; white-out 0.00% |

**Unverified:** the author's look in motion, and the frame rate on mains power.

## Run 29: low beams shaped like real ones, and wet bark (approved: #113–#114; C44)

**Files:**

- **Changed:**
  - `tools/make_low_beam_pattern.py`: the new horizontal and vertical fades, and `STRAY` 0.03;
  - `game/features/vehicles/freight_van/art/low_beam_pattern.png` and `high_beam_pattern.png`,
    regenerated in that order;
  - `roadside_forest.gd`: `WET_BARK` 0.6 for the mature trunks;
  - `game/tests/test_headlights.gd`: `_check_low_beam_shape()` and `_check_wet_bark()` (19 checks).
- **Evidence:**
  - `evidence/phase_1/beams/run29_options/` (the options shown to the author);
  - `evidence/phase_1/beams/run29/` (the standard beam measurements);
  - `evidence/phase_1/collision/run29/` (the crossing, and the man in the road before and after).
- **Docs:** `CHANGE-BRIEF.md` (Run 29), `docs/DESIGN_DECISIONS.md` (C44) and the prompt log
  (#113–#114).

**What the next run can rely on:**

- **The low beam:**
  - at 20° to the side it gives 21% of its centre, and 6% on the ground just ahead;
  - the road on straights is as bright as before; on bends it is about a fifth dimmer;
  - after any change to the generator, regenerate the low pattern, then the high one, then run
    the headless import with `HOME="$PWD/.scratch-home"`.
- **The bark:** mature trunks are drawn at 60% for the rain.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `LOG_DIR=logs/phase_1/run29/before scripts/run-test.sh test_headlights.gd 60` | 17/19, exit 1: 50% at the side, 16% on the ground, bark 100% |
| `python3 -I tools/make_low_beam_pattern.py`, then `make_high_beam_pattern.py` | both images written; high beams 20.6x brighter at the horizon (it was 12.6x) |
| `HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import` | exit 0, no errors; the real save folder unchanged |
| the same test after (`logs/phase_1/run29/first/`) | 19/19, exit 0 |
| the old beam images put back (`logs/phase_1/run29/mutation_old_beam/`) | 18/19, exit 1 |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run29/suites` | 64/64, 0 failures, 92/92, 19/19, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 48/48, 21/21, 44/44, 12/12, 13/13, 12/12, 14/14, 26/26; art 0 failures |
| `capture_beams.gd -- evidence/phase_1/beams/run29` | low 88.4/42.8, high 133.0/102.3, off 18.1/25.4; white-out 0.00% |
| `capture_collision.gd -- evidence/phase_1/collision/run29` | the man in the road keeps his dark clothes |

**Unverified:**

- **The author's look in motion,** in a window.
- **The frame rate on mains power.**

## Run 28: Ethan steps up road edges and kerbs (approved: #112)

**Files:**

- **Changed:**
  - `driver.gd`: `STEP_HEIGHT` 0.3 m, `STEP_PROBE` 0.1 m, `_step_up()` before each
    `move_and_slide()`, and `floor_snap_length` 0.3 m;
  - `game/tests/test_on_foot.gd`: `ROUND_THE_FRONT` and `_check_walk_to_van()` (48 checks).
- **Docs:** `CHANGE-BRIEF.md` (Run 28, with the play-test's eight gaps) and the prompt log
  (#111–#112).

**What the next run can rely on:**

- **On foot:** Ethan walks from the office to the driver's door by keyboard, up the road's 11 cm
  gravel edge, and E from 4 m away walks him round with no teleport. The scripted walk's
  stuck-then-arrive fallback (`_route_direction()`) is still there as a safety net.
- **What still stops him:** walls, barriers, the van and anything steeper than 45°.
- **The play-test gaps,** listed in `CHANGE-BRIEF.md` Run 28, are waiting for the author's
  approval, one step at a time. The suggested order is lighting (white trunks), then the start
  (the van in the yard, the bay number, the puddles), then gears and the hillside texture. The
  prototype wording goes with the keyboard-only menu.
- **The scratch probes** (`probe_van_approach.gd`, `probe_playthrough.gd`,
  `capture_playthrough.gd`, `probe_boarding.gd`) are in the agent's scratch folder, not the
  repository.

**Commands and real results:**

| Command | Result |
| --- | --- |
| the approach probe from 17 directions, before | stopped 2.6 m short from 15 directions; blocked by the verge strip's collision (contact normal y 0.64) |
| a headless play-through by key presses | the whole drive completes; Ethan stuck 5.85 m from the door; E from 4.15 m, then a teleport |
| the same drive in a window (21 screenshots) | the eight gaps in `CHANGE-BRIEF.md` Run 28 |
| `LOG_DIR=logs/phase_1/run28/before scripts/run-test.sh test_on_foot.gd 60` | 47/48, exit 1: 5.85 m from the door |
| the same after the fix (`logs/phase_1/run28/first/`) | 48/48, exit 0: 0.30 m from the door after 9.1 s, up 0.11 m |
| with `_step_up()` removed (`logs/phase_1/run28/mutation_no_step/`) | 47/48, exit 1 |
| the approach probe after the fix; the boarding probe | the van's body reached from every direction; boarding from 4 m in 7.9 s, largest step 3.8 cm |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run28/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 48/48, 21/21, 44/44, 12/12, 13/13, 12/12, 14/14, 26/26; art 0 failures |

**Unverified:**

- **The author's checks:** walking to the van in a window, then the save check (quit at a
  checkpoint, relaunch, continue).
- **Other low edges** (the bus stop pad, plot edges) are covered by the same step height, but only
  the road's edge and the office were walked.

## Run 27: saving, built to the save rules (approved: #110; C43)

**Files:**

- **New:**
  - `game/shared/save/save_file.gd` (the rules: version first, whole-file check through the
    caller's `valid` callable, `.corrupt`, newer files locked, `.tmp` then rename) and its `.uid`;
  - `game/tests/test_save_rules.gd` (26 checks) and its `.uid`.
- **Changed:**
  - mission `first_drive.gd`: `checkpoint_path` empty by default, `playable_area`,
    `progress_read`, `MISSION`, `PROGRESS_VERSION`, `_valid_progress()`, `_save_finished()`;
    `SAVE_PATH` is gone;
  - `driving_hud.gd`: `settings_path`, `load_settings()`, `save_settings()` on leaving the menu
    and on quitting, `warn()` and `warning()`, `_sliders` and `_defaults`; `SETTINGS_PATH` is
    gone;
  - `game/app/first_drive.gd`: `PROGRESS_PATH` and `SETTINGS_PATH`, given only when
    `get_tree().current_scene == self`; `_warn_about_progress()`;
  - `van_presentation.gd`: `NO_CRACK`, the crack point and seed set when the glass is made;
  - `game/tests/test_collision.gd`: 44 checks (the continue check uses the save kept after the
    hit; a new check for the end-of-drive save);
  - `scripts/run-test.sh`: `HOME=.scratch-home` and the real-folder fingerprint;
  - `.gitignore`: `/.scratch-home/`.
- **Docs:**
  - `CHANGE-BRIEF.md` (Run 27);
  - `TEST-REPORT.md` (a dated final-project section);
  - `CLAUDE.md`: the runner, the `HOME` fact and the T key (#101);
  - `docs/DESIGN_DECISIONS.md` (C43);
  - the prompt log (#110).

**What the next run can rely on:**

- **The save files:**
  - the real files are `user://progress.cfg` and `user://settings.cfg`, used only when the app is
    the scene Godot launched. A game built by a test saves nothing unless the test sets
    `checkpoint_path` or the HUD's `settings_path`;
  - the old `driving_prototype.cfg` and `driving_audio.cfg` are never read or deleted.
- **The runner:** `scripts/run-test.sh` keeps every run out of the real save folder. Captures run
  by hand should use `HOME="$PWD/.scratch-home"` too.
- **Adding to a save file:** add the new values to the save's validator and raise its version
  (`PROGRESS_VERSION` or `SETTINGS_VERSION`). A file of the old version then needs an upgrade
  step in `save_file.gd`'s `read()`; today a version below the current one counts as damaged.
- **Mission 2:** today the mission's validator accepts only `night_freight`. The app must read
  `[save] mission` before choosing a mission, or an M2 save would be set aside as damaged.

**Commands and real results:**

| Command | Result |
| --- | --- |
| a script printing `OS.get_user_data_dir()`, with `HOME="$PWD/.scratch-home"` (`logs/phase_1/run27/home_check/`) | `user://` is `.scratch-home/Library/Application Support/Godot/app_userdata/Blackridge- No Way Back` |
| `test_wipers.gd` through the old runner, the real folder listed before and after (`logs/phase_1/run27/before_isolation/`) | Godot's logs in the real folder rotated; `driving_prototype.cfg` unchanged |
| every suite through the new runner on the unchanged game (`logs/phase_1/run27/baseline/`) | all pass, as in Run 26; no "REAL SAVE FOLDER CHANGED" |
| `LOG_DIR=logs/phase_1/run27/before scripts/run-test.sh test_save_rules.gd 60` | 4/26, exit 1 |
| the same after the build (`logs/phase_1/run27/first/`), with the regression suite | 26/26 and 64/64, exit 0 |
| three mutations of the save code (`logs/phase_1/run27/mutation_*`) | all exit 1: 24/26, 21/26, 21/26 |
| the first full run | `test_collision.gd` 41/42: its continue check read the save after the depot, which now holds the start |
| `test_collision.gd` after its change (`logs/phase_1/run27/collision_fix/`); with no end-of-drive save (`mutation_no_end_save/`) | 44/44, exit 0; 43/44, exit 1 |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run27/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 46/46, 21/21, 44/44, 12/12, 13/13, 12/12, 14/14, 26/26; art 0 failures; the only "ERROR:" lines are "resources still in use at exit" and the expected parse error |
| `HOME="$PWD/.scratch-home" Godot --headless --editor --path game --import` (`logs/phase_1/run27/import/`) | exit 0, no errors or warnings; only the two new `.uid` files; the real folder unchanged |
| the main scene launched headless with `--quit-after 30`, a damaged `progress.cfg` in the scratch home (`logs/phase_1/run27/real_launch/`) | set aside as `progress.cfg.corrupt`, with the warning |

**Unverified:**

- **The author's check:** drive to a checkpoint, quit, relaunch, continue.
- **The menu with a warning on it,** in a window: the panel grows downward, which may crowd a
  1280×800 window when both warnings show. The keyboard-only menu step will lay it out.
- **Settings on Cmd+Q:** saving on quit relies on Godot sending the close request, which the
  test sends directly.

## Run 26, step 2: the pedestrian scene waits for Maya's call (approved: #102; C41)

**Files:**

- **Changed:**
  - mission `first_drive.gd`: the encounter starts only when `not phone_call.active`;
  - mission `phone_call.gd`: `RINGS` 4 (was 6), `CALL_BACK` 2.0 (was 8.0);
  - `game/tests/test_maya_call.gd`: `_check_fits()`, `_check_scene_waits()` and `_coast()`
    (13 checks).
- **Docs:**
  - `CHANGE-BRIEF.md` (Run 26 step 2);
  - `docs/DESIGN_DECISIONS.md` (C41);
  - the prompt log (#102).
  - The Run 26 notes now give the old worst case as 80.3 s. The talk is 33.5 s, not 34 s.

**What the next run can rely on:**

- **The call's worst case:** a call ignored twice ends 59.5 s after its first ring. Flat out, the
  van cannot reach the encounter's first sample (680) in less than 62.0 s. `test_maya_call.gd`
  recomputes both numbers from the code, so any change to the call, the lines, the road or the
  van's top speed is checked.
- **The scene waits:** while any call is active, the encounter does not start.

**Commands and real results:**

| Command | Result |
| --- | --- |
| scratch probe, flat out from the lumber yard, never answering (`logs/phase_1/run26/step2/flat_out/before.log`) | call rang 18.0 s, picked up 64.8 s; encounter started 88.8 s with the call active |
| the same probe after the fix (`flat_out/after.log`) | call ended 77.6 s; encounter started 88.8 s with no call |
| `LOG_DIR=logs/phase_1/run26/step2/first scripts/run-test.sh test_maya_call.gd 60` | 13/13, exit 0 |
| two mutations (`logs/phase_1/run26/step2/mutation_*`) | both exit 1: the scene not waiting 12/13; the old pacing 12/13 (80.3 s against 62.0 s) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run26/step2/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 46/46, 21/21, 43/43, 12/12, 13/13, 12/12, 14/14; art 0 failures; only "resources still in use at exit" ERROR lines |

**Unverified:**

- **The new ring pacing in play:** whether four rings and a 2 s call-back feel right.

## Run 26: the dash screen, built into the van (approved: #99–#101; C40)

**Files:**

- **New:**
  - `game/features/vehicles/freight_van/parking_guides.gd`, the reverse camera's guide lines;
  - `game/tests/test_dash_screen.gd` (14 checks);
  - `tools/captures/capture_dash_screen.gd`;
  - `parking_guides.gd.uid` and `test_dash_screen.gd.uid`, which the import created.
- **Rewritten:**
  - `navigation_display.gd`, the final design at 768 × 400;
  - mission `phone_call.gd`: rings until answered, missed calls, the call-back and the third call
    answering itself.
- **Changed:**
  - `van_presentation.gd`:
    - the map's place and size, measured from the cab model (`MAP_SCREEN`, `MAP_SIZE`, `MAP_TURN`);
    - `MAP_PIXELS` and `REVERSE_PIXELS`;
    - `_cover_screen()` (the black cover) and `_screen_glass()` (the glass and the glow);
    - `_lcd()`, and the start-up fade (`_screen_power`, `BOOT_SECONDS`);
  - `cockpit_screen.gdshader` (in the van's folder): `power`, `border`, `black_level` and
    `view_falloff`, neutral by default, so the gauges and mirrors are unchanged;
  - `freight_van.gd`: `clock`, `clock_text()` and `reset_clock()`;
  - `instruments.gd`: the gauges show `clock_text()`;
  - mission `first_drive.gd`: no `destination` or `instruction` for the map; "New drive" resets
    the clock;
  - `game/app/first_drive.gd`: the map follows the road to the depot; the call's `missed` and
    `connected` signals; T answers; the hint "T  Answer the call";
  - `driving_audio.gd`: `stop_ringing()`;
  - `driving_hud.gd`: the pause menu lists "T   Answer a call";
  - `game/project.godot`: the `answer_call` action on T (#101);
  - tests: `test_maya_call.gd` (11 checks, 180 s limit) and `test_ghat_road.gd` (the map check).
- **Docs:**
  - `CHANGE-BRIEF.md` (Run 26);
  - `docs/DESIGN_DECISIONS.md` (C40);
  - the prompt log (#98–#101).

**What the next run can rely on:**

- **The map:**
  - `navigation.follow(road, depot, start)` once per world;
  - after that it reads only `vehicle` and the road.
  - **Its state is public:** `route_index`, `to_turn` (metres along the road),
    `seconds_left`, `next_hairpin` (−1 when none within 150 m), `wrong_way`, `arrived`,
    `progress`, `map_yaw`, `map_scale` and `drawn_road`.
- **The call** (`phone_call.gd`):
  - `answer()` works only while `can_answer()`;
  - `answers_itself()` is true on the third attempt;
  - signals: `ringing`, `missed`, `connected`, `line_started` and `ended`.
  - The map shows it through `ring()`, `talk()`, `miss()` and `end_call()`.
- **The screen:**
  - the presentation's `_map_screen` and `reverse_screen` share `MAP_SCREEN`;
  - `_screen_power` runs from 0 to 1 over 1.2 s after the ignition.
- **The clock:** `FreightVan.clock` is in seconds and starts at 23:42; `reset_clock()` sets it
  back.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run26/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 46/46, 21/21, 43/43, 12/12, 11/11, 12/12, 14/14; art 0 failures; only "resources still in use at exit" ERROR lines |
| five mutations (`logs/phase_1/run26/mutation_*`) | all exit 1: old screen place 12/14 (26.9 mm overhang); straight-line distance 13/14; north-up map 13/14 (80.4° behind); first call answers itself 9/11; no call-back 10/11 |
| `capture_dash_screen.gd` (windowed, on battery) | exit 0, no ERROR lines; 10 stills, `dash_captures.txt` and `dash_sheet.png` in `evidence/phase_1/dash/run26/` |
| `Godot --headless --editor --path game --import` (`logs/phase_1/run26/import/`) | exit 0, no ERROR or WARNING lines; it created only the two `.uid` files, and `project.godot` is unchanged |

**Unverified:**

- **The author's own look and drive:** the screen from the seat, answering with T, and letting
  the call ring out.
- **A late call at speed:** with both calls missed, the conversation ended 80.3 s after the first
  ring, and a driver averaging over 52.8 km/h could still be on the call when the encounter
  started. Fixed in step 2.
- **The glass:** it catches a small bright reflection of the cab's fill light in close-ups.
- **The frame rate on power.**

## Run 25: the hit holds up at any speed (approved: #97; C39)

**Files:**

- **New:** `game/tests/test_hit_speeds.gd` (12 checks).
- **Changed:**
  - mission `first_drive.gd`: `LOCK_LOOK`, `_lock_lane`; `_watch_lock()` steers the locked van
    along its lane; `_watch_crossing()` aims at the van's lane offset;
  - `freight_van.gd`: `lock_curvature`, which sets the locked van's yaw, and `recover()` clears it;
  - `game/tests/test_collision.gd`: the skid's wheel check measures the lane (`LANE_HOLD`,
    `_lane()`) instead of the heading;
  - `tools/captures/capture_collision.gd`: an optional run speed after the folder, and a side
    camera that follows the van.
- **Unchanged:** `pedestrian.gd`. Two changes to the hit itself were tried and dropped
  (`logs/phase_1/run25/hit_sweep/`).
- **Docs:**
  - `CHANGE-BRIEF.md` (Run 25);
  - `docs/DESIGN_DECISIONS.md` (C39);
  - the prompt log (#97).

**What the next run can rely on:**

- **The lock:**
  - while `FreightVan.locked` is set, its yaw is `speed * lock_curvature`. The mission sets
    `lock_curvature` each tick, and the player's steering is ignored;
  - the lock runs from his first step to the impact, about one second.
- **The aim:** the impact point is the van's lane offset at the step-out, plus `IMPACT_RIGHT`.
- **Tests:** `test_hit_speeds.gd` places the van 60 m short of the crossing and holds its
  speed. The full encounter is covered by `test_collision.gd` and `test_crossing.gd`.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `LOG_DIR=logs/phase_1/run25/before scripts/run-test.sh test_hit_speeds.gd 60`, on Run 24 step 3's code | exit 1, 7/12: at 45 km/h he ends 0.3 m behind the bumper; at 60 km/h no crack, 18.1 m behind |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run25/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 46/46, 21/21, 43/43, 12/12, 9/9, 12/12; art 0 failures; only "resources still in use at exit" ERROR lines |
| four mutations (`logs/phase_1/run25/mutation_*`) | all exit 1: straight lock 5/9; old aim 10/12; steering in the skid 18/40 (collision test); reversed limb limits 9/12 |
| hit sweep at 30–65 km/h, a scratch copy of the new test (`logs/phase_1/run25/hit_sweep/`) | before 18/32; push changes only 21/32 and 20/32; lane fix 28/32 with or without them (limb check only); final check 32/32 |
| encounter sweep, a scratch probe, approaches 5–18 m/s (`logs/phase_1/run25/encounter_sweep/`) | hits at 32–63 km/h, crack 1.00 every time, 0.93–1.07 s from step-out to hit, ahead of the van every time |
| `capture_collision.gd -- evidence/phase_1/collision/run25 15.3` (windowed, on battery) | exit 0, no ERROR lines; step-out 16.9 m ahead at 55 km/h, hit at 53 km/h, carried on the bonnet, lies 4.8 m ahead |

**Unverified:**

- **Limb spikes:** a knee or an elbow can still spike past its range for a single tick (up to
  −110° once). None lasts, and every resting pose is in range.
- **The author's own drive** at speed.
- **The frame rate on power.**

## Run 24, step 3: the crossing up the hill, the wheel given back, a checkpoint after the hit (approved: #96; C38)

**Files:**

- **New:** `game/features/audio/first_drive/skid.wav` and its `.import`.
- **Changed:**
  - `industrial_loop.gd`: `CROSSING_AT` is (64, -79), road sample 785;
  - mission `first_drive.gd`:
    - the encounter: `ENCOUNTER_STAGE` 3, `ENCOUNTER_SPAN`, `SPAWN_AT` 815, `MEETING_BEFORE`,
      `ETA_FLOOR`, `_entering_encounter()` (with the arrival check), `_time_the_meeting()`;
    - the step-out: `MIN_STEP_SPEED`, `STEP_HORIZON`, `IMPACT_RIGHT` and `_watch_crossing()`,
      which sets `vehicle.locked`;
    - the lock: `LOCK_PAST`, `_watch_lock()`, `_release_van()`;
    - after the hit: the post-hit checkpoint in `_save_checkpoint()` and `_load_checkpoint()`,
      and `vehicle.foot_on_brake` after the hold, a recovery and a load;
    - removed: C33's takeover (`_carry_on()`, `_stop_carrying()`, `CARRY_*`, `_stuck_for`);
  - `freight_van.gd`: `locked` with `LOCKED_GRIP`, and `foot_on_brake`, which `recover()` clears;
  - `pedestrian.gd`: `MIN_IMPACT`, `IN_PATH`, `_stop_at`, `lying_pose()`, `lie_as()`;
  - `van_presentation.gd`: `crack_state()`, `restore_crack()`;
  - `driving_audio.gd`: the skid (`skidding()`);
  - `game/app/first_drive.gd`: `_begin()` and `_continue_in_van()`;
  - `source_assets/audio/first_drive/synthesize.py`: `skid()`;
  - tests: `test_collision.gd`, `test_crossing.gd`, `test_oncoming_van.gd`,
    `game/tests/lane_keeper.gd`;
  - captures: `capture_collision.gd`, `capture_oncoming.gd`.
- **Docs:**
  - `CHANGE-BRIEF.md` (Run 24 step 3);
  - `docs/DESIGN_DECISIONS.md` (C38);
  - the prompt log (#96's outcome);
  - `docs/AUDIO.md` (19 sounds);
  - `CLAUDE.md` (the I key in the `project.godot` rule, #96).

**What the next run can rely on:**

- **The encounter:**
  - it runs in stage 3, from the second hairpin down;
  - the oncoming van starts at sample 815 and meets the player at sample 770;
  - he steps out at the crossing, sample 785, and the depot is 511 m on by road.
- **The lock:** `FreightVan.locked` is true from his first step until the impact, the stop, or
  10 m past the crossing.
- **Fleeing:** while `route.fleeing`, `FreightVan.foot_on_brake` keeps the van braked until a
  pedal, the handbrake or the wheel is touched.
- **The post-hit checkpoint:** it has the keys `recovery`, `body` and `crack` in section
  `drive`. The loader checks for them before reading.
- **Tests that drive to the crossing:**
  - set the stage to `Mission.ENCOUNTER_STAGE`;
  - start at sample 672 with `lane_keeper.gd`;
  - stay at about 8 m/s, where the hit holds up.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run24/step3/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 46/46, 21/21, 43/43, 12/12, 9/9; art 0 failures; only "resources still in use at exit" ERROR lines |
| seven mutations (`logs/phase_1/run24/step3/mutation_*`) | all exit 1: no lock 21/40; takeover back 1/5; steering in the skid 18/40; no post-hit checkpoint 40/42; continue on foot 42/43; spawn in view 7/8; no brake hold 40/43 |
| `capture_collision.gd -- evidence/phase_1/collision/run24_step3` (windowed, on battery) | exit 0, no ERROR lines; step-out at 36 km/h 21 m ahead, hit at 32 km/h, van held 4.7 m short of him after "DRIVE." |
| `capture_oncoming.gd -- evidence/phase_1/oncoming/run24_step3` (windowed, on battery) | exit 0, no ERROR lines; glare per lamp 0.38 at 110 m to 2.9 at 10 m; windshield brightness 98 to 157, then 44 |
| speed sweep (a scratch probe, `--fixed-fps 60`; `logs/phase_1/run24/step3/speed_sweep/`) | hits at 30–62 km/h; the crack at 30, 32, 37 and 46 km/h, none at 40, 54 and 62; under the van at 54 and 62 km/h; elbows past 30° the wrong way from 37 km/h |

**Superseded logs, kept:**

- `logs/phase_1/run24/step3/suites_before_loader_fix/`: the regression log shows the two
  checkpoint ERROR lines;
- `suites_before_brake_hold/`: the suites before the brake hold;
- `first/` and `first_hold/`: single-suite runs during the step.

**Unverified:**

- **Above about 36 km/h** the hit does not hold up:
  - an elbow flips from 37 km/h;
  - there is no crack at 40, 54 and 62 km/h;
  - from about 54 km/h he goes under the van.

  The tests run at 32 and 18 km/h.
- **The author's own drive** down the hill: how the lock and the skid feel, and whether 511 m is
  enough of a run.
- **The frame rate on power.**

## Run 24: fixes from the author's play test (approved: #95; C37)

**Files:**

- **New:**
  - `game/features/vehicles/freight_van/side_glass.gdshader` and `window_slide.gdshaderinc`;
  - `game/features/ui/driving_hud/van_guide.gd`;
  - `tools/captures/capture_play_fixes.gd`.
- **Changed:**
  - `van_presentation.gd`:
    - `_slide_into_door()`, the window drop and its uniforms;
    - the dome lamp: `_dome_lamp()`, `_light_the_cab()`, `cabin_lamp`;
    - `door_handle()`, `door_opening_toward()`;
    - `WINDOW_DROP` and `_window_rest` are gone;
  - `side_window_rain.gdshader`: the slide and the cut at the sill;
  - `freight_van.gd`: `cabin_light`, the I key, `door_handle()`, `door_opening_toward()`;
    `switch_off()` turns the lamp off;
  - `driver.gd`: `grip()`, `grip_point()` and the left-arm `TwoBoneIK3D`;
  - `game/app/first_drive.gd`:
    - the grip while getting in;
    - `_step_out()`, `_door_under_hand()`, `_clear()`;
    - `_guide_to_van()`;
  - `driving_hud.gd`: `van_guide`, and the controls list gains I;
  - `industrial_loop.gd`: `office_transform`;
  - `game/project.godot`: the `cabin_light` action on I, with the author's OK (#95);
  - tests:
    - `test_materials.gd`;
    - `tools/tests/first_drive_regression.gd`;
    - `tools/tests/first_drive_integration.gd`;
    - `test_on_foot.gd`.
- **Docs:** `CHANGE-BRIEF.md` (Run 24, the play-test fixes), `docs/DESIGN_DECISIONS.md` (C37),
  the prompt log (#95).

**What the next run can rely on:**

- **Lowering a window** sets `lowered` on the pane's `side_glass` material and its rain;
  the nodes stay where they are.
- **The exit:** E at a stop takes about 3.5 s through `_step_out()`. `_boarding` is true
  meanwhile, and tests wait for it to clear.
- **The cabin lamp:** it follows `vehicle.cabin_light` and the driver's door; `cabin_lamp` is
  the light.
- **The guide:** `hud.van_guide.shown()`, `distance()` and `label()` say what it shows.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run24/fixes/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 46/46, 21/21, 38/38, 12/12, 9/9; art 0 failures; only "resources still in use at exit" ERROR lines |
| five mutations (`logs/phase_1/run24/fixes/mutation_*`) | all exit 1: half drop 91/92; no grip 45/46; instant exit 42/46; lamp ignores door 44/46; no guide 45/46 |
| `capture_play_fixes.gd` (windowed) | exit 0; 14 stills in `evidence/phase_1/fixes/run24/` |

**Unverified:**

- How the exit and the hand on the handle look in the author's own play, from the third-person
  camera.
- `CLAUDE.md`'s `project.godot` rule does not yet name the I key. The wording is drafted for the
  author's OK.

## Run 24: the timber site office from Blender, and the yard floodlight (approved: #94; C36)

**Files:**

- **New:**
  - `tools/art/build_site_office.py` (Blender script);
  - `game/features/environments/industrial_loop/art/office/site_office.glb` and its `.import`;
  - five Poly Haven texture folders in `industrial_loop/polyhaven/textures/` (`weathered_plank_siding`
    2k; `corrugated_iron`, `rough_pine_door`, `stair_planks`, `brushed_concrete_03` 1k), with
    `.import` files set by `configure_imports.py`;
  - `tools/assets/site_office_assets.json`;
  - `tools/captures/capture_site_office.gd`.
- **Changed:**
  - `industrial_loop.gd`: `SiteOffice`, `OFFICE_TEXTURES`, `OFFICE_PAINT`, `LAMP_COLOR`,
    `FLOODLIGHT_COLOR`; `_site_office()`, `_office_material()`, `_office_lights()`; `_surface()`
    and `_texture()` take a resolution. `OFFICE_SIZE`, `OFFICE_RAISE` and `CLIPBOARD` are gone;
  - `tools/assets/fetch_polyhaven.py`: keeps the manifest's earlier rows;
  - `industrial_loop/polyhaven/POLYHAVEN.md`: five rows;
  - tests: `test_on_foot.gd` (5 checks), `tools/tests/check_first_drive_art.py` (office section).
- **Docs:** `CHANGE-BRIEF.md` (Run 24, the site office), `docs/DESIGN_DECISIONS.md` (C36), the
  prompt log (#94's outcome), `SOURCES.md` (five textures and the model).

**What the next run can rely on:**

- **Rebuilding the office:** `Blender -b --factory-startup --python-exit-code 1 --python
  tools/art/build_site_office.py` rebuilds the model to the same bytes.
- **Its parts:** the model's materials are named, and Godot replaces each one by name. Its
  markers are `RunSheet`, `NoticeLamp`, `Floodlight` and `WindowLight`. A light marker's local +Y
  in Blender is the light's -Z in Godot.
- **Placement:** the office stands at `SITE_OFFICE`, facing +Z (the road). In the game, the
  lights are its children `NoticeLight`, `FloodLight` and `WindowGlow`, and its collision is the
  bodies `Building` and `Landing`.
- **The run sheet:** `run_sheet_at` and `run_sheet_spot` keep their meaning: the clipboard, and
  where Ethan stands, on the ground.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Blender -b --factory-startup --python-exit-code 1 --python tools/art/build_site_office.py` ×3 | 3,448 triangles; the same SHA-256 each time (`4a056a5232ed...`) |
| `Godot --headless --editor --path game --import` | exit 0, no errors |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run24/office/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 36/36, 21/21, 38/38, 12/12, 9/9; art 0 failures; only "resources still in use at exit" ERROR lines |
| `test_on_foot.gd` with the office's collision removed | 35/36, exit 1 (`mutation_no_office_collision/`) |
| `test_on_foot.gd` with the floodlight turned away | 35/36, exit 1 (`mutation_floodlight_away/`) |
| `capture_site_office.gd` and `capture_on_foot.gd` (windowed) | both exit 0; `evidence/phase_1/start/run24_office/`; the van's brightness goes from 13.0 to 52.8 with the floodlight; no pure-white pixel |

**Unverified:**

- How the office and the floodlight look in the author's own play, on power.
- The driver's door is in the van's own shadow until the ignition. Whether that is too dark is
  the author's call.

## Run 24, step 2: the end-of-shift start and controls taught when needed (approved: #93; C35)

**Files:**

- **New:** `game/features/ui/driving_hud/drive_lessons.gd`.
- **Changed:**
  - `industrial_loop.gd`: `_site_office()`, `SITE_OFFICE`, `run_sheet_at`, `run_sheet_spot`;
  - the mission's `first_drive.gd`: `RUN_SHEET`, `RUN_SHEET_SIGNATURE`;
  - `driving_hud.gd`: `show_document()`, `sign_document()`, `hide_document()`,
    `document_visible()`, `document_text()`;
  - `game/app/first_drive.gd`: the start at the office, `_sign_run_sheet()`, `_needs_sheet()`,
    `_hint()`, `_teach_driving()`; `START_SPOT` and `START_FACING` are gone;
  - tests: `test_on_foot.gd`, `test_maya_call.gd`; capture: `capture_on_foot.gd`.
- **Docs:** `CHANGE-BRIEF.md` (Run 24, step 2), `docs/DESIGN_DECISIONS.md` (C35), the prompt log
  (#93 with the answers, the approved run sheet and the agreed list).

**What the next run can rely on:**

- **The start:** `_begin_on_foot()` puts Ethan at `world.run_sheet_spot`. `_needs_sheet()` is
  true only before the first boarding of a drive. Tests that start with `_resume()` skip it.
- **Hints:** `_hint()` decides each 0.2 s; lessons live in `DriveLessons` (`offer`, `learn`,
  `again`, `tick`). Hints are empty during boarding, the run sheet, the encounter, the hold,
  "DRIVE." and the ending.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run24/step2/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 31/31, 21/21, 38/38, 12/12, 9/9; art 0 failures; only "resources still in use at exit" ERROR lines |
| `test_on_foot.gd` with no run-sheet check at the van | exit 1 (`mutation_no_sheet_gate/`) |
| `test_on_foot.gd` with "14 pallets" changed to "12" | 29/31, exit 1 (`mutation_changed_sheet/`) |
| `capture_on_foot.gd` (windowed) | exit 0; `evidence/phase_1/start/run24_step2/start_sheet.png` |

**Unverified:**

- How dark the walk to the van feels in play (mean brightness 9 of 255 by the van).
- Whether the lessons appear at the right moments in a real drive (high beams, wipers, viewpoint).

## Run 24, step 1: Maya's call and the quiet ending (approved: #92 and its answers; C34)

**Files:**

- **New:**
  - `game/features/missions/night_freight/phone_call.gd`;
  - `game/tests/test_maya_call.gd`;
  - `tools/captures/capture_call.gd`;
  - `phone_ring`, `call_connect`, `call_end`, `breathing` and `engine_tick` WAVs with their
    `.import` files.
- **Changed:**
  - the mission's `first_drive.gd`: `MAYA_CALL` (the approved lines), `CALL_AT` 91,
    `CALL_SEARCH`, `phone_call`; the completion objective is empty; `_nearest_index()` takes a
    span;
  - `game/app/first_drive.gd`: the call wiring, the quiet ending (`ENDING_HOLD` 9 s,
    `ENDING_FADE` 3 s, `ENDING_BLACK` 2 s, a token against a new drive mid-ending), "Drive
    again"; `_exit_at_depot()` is gone;
  - `driving_hud.gd`: `show_subtitle()`, `clear_subtitle()`, `subtitle()`, `set_cinematic()`,
    `set_ended()`;
  - `navigation_display.gd`: `caller`, `call_seconds`, the call card;
  - `driving_audio.gd`: `ring()`, `answer()`, `hang_up()`, `breathe()`, `cool_down()`,
    `fade_out()`, `restore()`, the engine run-down;
  - `source_assets/audio/first_drive/synthesize.py`: the five sounds; the 13 older WAVs are
    byte-identical;
  - `test_collision.gd` (the depot part), `capture_collision.gd` (the ending stills).
- **Docs:** `CHANGE-BRIEF.md` (Run 24, step 1), `docs/DESIGN_DECISIONS.md` (C34), the prompt log
  (#91–#92 with the answers and Draft A verbatim), `docs/AUDIO.md` (18 sounds).

**What the next run can rely on:**

- **The call:** `route.phone_call` emits `ringing(caller)`, `connected`, `line_started(speaker,
  words)` and `ended`. `active` and `talking` say where it is; `elapsed` counts from the
  connection. The mission starts it once per drive in stage 0, at road sample 91.
- **The ending:** `drive_completed` now runs the quiet ending. While it plays, `_ending` is true;
  afterwards `_ended` is true, the tree is paused, and `_begin()` starts a new drive. Pause,
  recovery and E do nothing during or after it.
- **Pausing:** pause on a physics-frame boundary when code pauses from a timer, or a later
  resume during a physics step prints `Condition "p_elem->_root" is true`.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `python3 -I source_assets/audio/first_drive/synthesize.py` | 18 sounds; the 13 older WAVs byte-identical (SHA-256 compared) |
| the headless import | exit 0; 18 sound sidecars |
| every suite under "Test suite to rerun" plus `test_maya_call.gd`, with `LOG_DIR=logs/phase_1/run24/step1/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 25/25, 21/21, 38/38, 12/12, 8/8; art 0 failures; only "resources still in use at exit" ERROR lines |
| `test_maya_call.gd` with "Lock it anyway." changed | 7/8, exit 1 (`mutation_changed_line/`) |
| `test_collision.gd` with "DRIVE COMPLETE" back | 37/38, exit 1 (`mutation_old_banner/`) |
| `capture_call.gd`, `capture_collision.gd` (windowed, default folders) | both exit 0; the call at 3.2 s shows "MAYA 00:03"; the ending stills at the depot |

**Unverified:**

- How the call and the ending sound: the ring, beeps and breathing are synthesized placeholders,
  and the levels (ring −14 dB, breathing −11 dB) are untested by ear.
- Whether 9 s in the cab before the fade feels right in play.

## Run 23, step 4: blinded, carried on, and the fall onto the windshield (approved: #89, #90; C33)

**Files:**

- **Changed:**
  - `game/features/vehicles/oncoming_van/oncoming_van.gd`: rebuilt from `iveco_exterior.glb`,
    dark paint, own plates, high beams always on, `meet()` timing, Iveco-size box;
  - `game/features/missions/night_freight/first_drive.gd`: the encounter span and trigger
    (`ENCOUNTER_SPAN`, `ENCOUNTER_SPEED`), the takeover (`_carry_on()`, `CARRY_*`), the stuck
    abort, the half-second coast (`REACTION`), the step-out with the freeze counted; the 3 m/s²
    skid braking is gone;
  - `game/features/vehicles/freight_van/freight_van.gd`: `scripted`, `scripted_throttle`,
    `scripted_brake`, `scripted_steer`, `steering_for()`, `_steering_limit()`;
  - `game/features/vehicles/freight_van/van_presentation.gd`: the front shell (`FRONT_LAYER` 16,
    `FRONT_PROFILE`, `GLASS_PROFILE`), `watch_head()` (`HEAD_REACH`, `COWL`, `HEAD_WATCH`);
  - `game/features/characters/pedestrian/pedestrian.gd`: `SWEEP`, `SCOOP`, `VAN_FRONT_LAYER`,
    damping (`LINEAR_DAMP` 0.3, `ANGULAR_DAMP` 4, `LIMB_DAMP` 25), hinge limits from a straight
    limb (`_pose_bend()`), `head_body()`;
  - `game/app/first_drive.gd`: `_struck()` calls `watch_head()` instead of `crack_at()`;
  - `tools/make_number_plate.py`: `--registration`, `--width`, `--out` (default output
    unchanged, byte-identical);
  - tests: `test_collision.gd`, `test_crossing.gd`, `test_oncoming_van.gd`;
  - captures: `capture_collision.gd`, `capture_oncoming.gd`.
- **New:** `game/features/vehicles/oncoming_van/art/number_plate.png` and its `.import`
  (VRAM-compressed, mipmaps, both texture formats).
- **Docs:** `CHANGE-BRIEF.md` (Run 23, step 4), `docs/DESIGN_DECISIONS.md` (C33), the prompt log
  (#89 outcome), `SOURCES.md` (Iveco use, the new plate) and the Iveco `ATTRIBUTION.md` (second
  use).
- **Evidence:** `evidence/phase_1/collision/run23_step4/` and `evidence/phase_1/oncoming/run23_step4/`.
- **Unused now, kept in the repository:** `body.glb`, `door.glb` and `tire.glb` (the oncoming
  van no longer uses them), `cabin.glb`, `steering.glb` and the Honda cockpit files.

**What the next run can rely on:**

- **Encounter:** it starts only when the van drives forward through road samples 927–960, on the
  road, at 3 m/s or more, in stage 4. Tests and captures must give the van speed
  (`_van.set("speed", ...)`) or drive it there; placing it parked starts nothing.
- **Takeover:** while `vehicle.scripted` is true, the van ignores the player's brake, throttle
  and wheel. It ends at the impact (plus a 0.5 s coast), past the crossing (+5 samples), when
  the van leaves the driver's seat, on a stall (below 2 m/s for 1.5 s), on recovery or on a new
  drive. `_stop_carrying()` hands control back.
- **Speeds:** `CARRY_SPEED` 11.8–12.5 m/s (42–45 km/h). The hit is tuned for this range; the
  head reached the glass in all 12 probe hits at 42–45 km/h.
- **The van's front for the ragdoll:** `_front` in `van_presentation.gd`, layer 16, only in the
  ragdoll's mask. Nothing else should use layer 16.
- **The crack:** placed by `watch_head()` where his head meets the glass base, not at the moment
  of contact.
- **The oncoming van:** `high_beams` is always true; `meet(at_distance, in_seconds)` steers its
  speed; `meet(-INF, 0)` releases it. `BUMPERS` 5.04, `LENGTH` 5.53, `KEEP_RIGHT` 0.85,
  `CLEARANCE` 2.15.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `python3 -I tools/make_number_plate.py` | the player's plate unchanged (SHA-256 `5bf7ebdb…27c2` before and after) |
| `python3 -I tools/make_number_plate.py --registration "BR 731" --width 768 --out game/features/vehicles/oncoming_van/art/number_plate.png` | 768×160 |
| the headless import, `configure_imports.py` on `oncoming_van/art`, the import again | exit 0, no errors |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run23/step4/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 25/25, 21/21, 35/35, 12/12; art 0 failures; the only ERROR lines are "resources still in use at exit" |
| `test_collision.gd` with the takeover removed | 0/1, exit 1 (`mutation_no_takeover/`) |
| `test_collision.gd` with the brake working during the takeover | 2/5, exit 1 (`mutation_brake_works/`) |
| `test_collision.gd` with Run 20's bent-pose hinge limits | 33/35, exit 1, knees 177° (`mutation_bent_limits/`) |
| `test_collision.gd` with the old uniform push | head never at the glass, exit 1 (`mutation_old_push/`) |
| `test_oncoming_van.gd` with the oncoming van on low beams | 19/21, exit 1 (`mutation_low_beams/`) |
| `capture_collision.gd`, `capture_oncoming.gd` (windowed, default folders) | both exit 0; glare per lamp 0.27 at 84 m, 2.4 at 20 m; windshield 131 at 70 m, 33 as the vans pass; hit at 43 km/h |

**Unverified:**

- How the takeover feels in the author's own drive (about 12 s with no control).
- The frame rate on power.
- Rare ragdoll outliers: in 24 probe hits one elbow bent 51° the wrong way while tumbling.
- Driving on: the van does not collide with his body, so it can pass through it.

## Run 23, step 3: the Iveco in the game (approved: "proceed with step 3"; C32 from #88)

**Files:**

- **Changed:**
  - `game/features/vehicles/freight_van/van_presentation.gd`: rebuilt around
    `art/iveco/iveco_exterior.glb` and `iveco_cab.glb`;
  - `freight_van.tscn`: the Iveco-size collision box;
  - `windshield_wipe_map.gd`: the Iveco glass (1.77 × 1.0 m), pivots, arms and blades;
  - `game/app/first_drive.gd`: boarding and exit spots;
  - the mission's `first_drive.gd` (`BUMPER_AHEAD`), `pedestrian.gd` (`BUMPER_REACH`,
    `VAN_HALF_WIDTH`) and `oncoming_van.gd` (`BUMPERS`);
  - `tools/art/convert_iveco.py`: lamp lenses split, and the moon roof cut; the two `.glb` files
    and their textures re-exported and re-imported;
  - `tools/tests/check_first_drive_art.py`: the Iveco parts list;
  - tests: `test_cockpit.gd` (rewritten), `first_drive_regression.gd`,
    `first_drive_integration.gd`, `test_on_foot.gd`;
  - `tools/captures/capture_cockpit.gd`: Iveco view angles and a look up.
- **Docs:** `CHANGE-BRIEF.md` (Run 23, step 3), `docs/DESIGN_DECISIONS.md` (C32), the prompt log
  (#86–#88), `SOURCES.md` and the van's `ATTRIBUTION.md`.
- **Evidence:** `evidence/phase_1/cockpit/run23/`, `characters/run23/`, `beams/run23/`,
  `collision/run23_step3/` and `moon_roof/run23/`.
- **Unused now, kept in the repository:** `body.glb`, `door.glb`, `tire.glb`, `cabin.glb`,
  `steering.glb` and the Honda cockpit files. The oncoming van still uses `body.glb`,
  `door.glb` and `tire.glb`.

**What the next run can rely on** (the van's frame: front -Z, driver's side -X):

- **Placement:** the Iveco is placed at `IVECO_PLACE` (0, 0.16, 0.5); the road is at y 0.15–0.16.
  Its front bumper is 2.52 m ahead of the van's origin and its rear 3.01 m behind.
- **Eye:** `EYE` (-0.45, 1.88, -0.72). `LEAN` is (0, 0.05, -0.42).
- **Glass frame** (`WINDSHIELD_CENTRE`, `WINDSHIELD_RAKE`): (0, 1.8493, -1.3888), 0.7967 rad.
  `_windshield` is a mesh in that frame with UVs over `WipeMap.GLASS_SIZE`. `CRACK_AREA` is
  Rect2(-0.7, -0.42, 1.2, 0.82).
- **Nodes:**
  - `_door` is the Iveco `DriverDoor`, whose origin is its hinge;
  - `_door_glass` (cabin layer) holds the driver's window and mirror glass, and turns with it;
  - `_wheel` is the Iveco `SteeringWheel`, and `rotation.z` steers it;
  - `_tires` are the four Iveco wheel nodes: `rotation.y` steers and `rotation.x` rolls;
  - `_front_lenses`, `_rear_lamps` and `_indicators` are the Iveco lens meshes. Their
    `material_override` is set when lit and is null when off.
- **Screens:** `_powered_screens` are the cluster and the map, `_dark_screens` the matching dark
  faces, and `mirrors` the two door mirror viewports. There is no inside mirror.
- **Moon roof:** `MOON_ROOF` is Rect2(-0.52, -0.8, 1.04, 0.44) at `MOON_ROOF_HEIGHT` 2.226. The
  opening is cut in the `.glb` files themselves.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Blender -b --factory-startup --python-exit-code 1 --python tools/art/convert_iveco.py` | exit 0; moon roof cut 158 roof and 60 headliner faces; 88,428 triangles |
| the headless import, then `configure_imports.py` on `art/iveco`, then the import again | exit 0, no errors; 35 textures VRAM-compressed |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run23/step3/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 25/25, 31/31, 12/12, 25/25, 21/21, 30/30, 11/11; art 0 failures |
| `test_cockpit.gd` with the steering reversed | 23/25, exit 1 (`mutation_steering_sign/`) |
| `test_cockpit.gd` with the gauges sunk 3 cm | 24/25, exit 1 (`mutation_cluster_sunk/`) |
| `capture_cockpit.gd`, `capture_on_foot.gd`, `capture_beams.gd`, `capture_collision.gd`, `capture_moon_roof.gd` (windowed, `-- <run folder>`) | all exit 0, no "unpair" errors; beams low 88.7/44.7, high 134.9/103.9, off 18.6/24.8, white-out 0.00% |

**Unverified:**

- The frame rate on power (the captures ran on battery at 72.8–80.9 FPS).
- How the van feels in the author's own drive: the narrower body, the lower eye, the mirrors.
- Ethan's hand on the Iveco's handle, checked only in dark stills.
- The oncoming van is still the old code-built van.

## Run 23, step 2: the Iveco made ours (approved: "Yes, start step 2 (Recommended)")

**Files:**

- **New:**
  - `tools/art/convert_iveco.py`, the Blender converter;
  - `tools/make_number_plate.py` and `source_assets/artwork/number_plate.png`;
  - `game/features/vehicles/freight_van/art/iveco/`: `iveco_exterior.glb`, `iveco_cab.glb`,
    the 35 WebP textures Godot extracted, every `.import` sidecar, and `ATTRIBUTION.md`;
  - `game/tests/lane_keeper.gd.uid` and `game/tests/test_crossing.gd.uid`, which the import
    created for Run 22's scripts.
- **Changed:**
  - `tools/tests/check_first_drive_art.py`: the Iveco section (15 checks);
  - `tools/assets/configure_imports.py`: also treats `*_normal.webp` as normal maps;
  - `SOURCES.md` (two rows), `source_assets/sketchfab/iveco_daily_2014/README.md`,
    `CHANGE-BRIEF.md` (Run 23, step 2) and the prompt log #85.
- **Evidence:** `evidence/phase_1/van/run23_step2/`: `before_after_sheet.png`,
  `van_sheet.png` and the ten renders in them.
- **Blender:** the author's open Blender gained an `IvecoGame` scene with the exported files,
  a `Shot` camera, `Sun`, `CabLight` and `Ground`. The `IvecoInspection` scene is as it was:
  its root was turned for the "before" renders and turned back. Nothing was saved.
- **Nothing in the game uses the van yet.**

**What the next run can rely on** (Godot space: front -Z, driver's side -X, metres):

- **`iveco_exterior.glb`:**
  - `Body` and `Windshield` sit at the origin. The body spans x ±1.002, y 0.235–2.081 and
    z -3.021–2.512; the windshield glass spans y 1.345–1.987 and z -2.254 to -1.48;
  - `DriverDoor` has its hinge at (-0.962, 1.102, -1.909) and `PassengerDoor` at (0.978, 1.102,
    -1.910), each with its window as a child. The driver's door opens with a negative turn
    about its local Y;
  - the wheels are at (∓0.872, 0.359, -2.007) at the front and (∓0.872, 0.359, 1.497) at the
    rear. They have a radius of 0.359 and turn about local X.
- **`iveco_cab.glb`:** `Cab` sits at the origin. `SteeringWheel`'s hub is at (-0.476, 1.313,
  -1.642), and its local Z (0, 0.703, 0.711) points up the column at the driver. A right turn
  is a negative turn about local Z.
- **Rebuilding the van:**
  1. `/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup
     --python-exit-code 1 --python tools/art/convert_iveco.py`;
  2. the headless import;
  3. `python3 -I tools/assets/configure_imports.py game/features/vehicles/freight_van/art/iveco`;
  4. the import again.

  The converter gives the same bytes on every run.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `python3 -I tools/make_number_plate.py` | 1536×320 plate |
| the converter, above | exit 0; removed 318 grille-letter, 319 rear-door letter and 1,530 wiper faces; `iveco_exterior.glb` 5.5 MB, 56,107 triangles; `iveco_cab.glb` 1.9 MB, 31,630 triangles |
| `Godot --headless --editor --path game --import`, `configure_imports.py` on `art/iveco`, the import again | exit 0, no errors; 35 textures VRAM-compressed with mipmaps, 11 as normal maps |
| `Godot --headless --path game -s <scratch>/probe_iveco.gd` | both files load; positions as above (`logs/phase_1/run23/step2/probe_iveco_in_godot.log`) |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures, Iveco 87,737 triangles |
| the art check with the van exported facing +Z | 3 failures, exit 1 (`mutation_faces_plus_z/`) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run23/step2/suites` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 30/30, 11/11; art 0 failures |

**Unverified:**

- How the van looks in the game's night, rain and headlights, and its frame rate (step 3).
- **Two-sided materials:** every material is two-sided, as in the source. What that costs is
  unmeasured.
- **The plate:** "BLACKRIDGE" along its top is Claude Code's reading of "a Blackridge plate".
- **Max:** whether he replies.

## Run 23, step 1: the Iveco Daily inspected (approved: "I'll open Blender's add-on")

- **Nothing in the game changed.**
- **Raw model:** `source_assets/sketchfab/iveco_daily_2014/` holds Blender's glTF export of the
  imported model (37 files, 260 MB), kept out of Git; its README is tracked.
- **Measurements** are in that README and in `CHANGE-BRIEF.md`. Renders are in
  `evidence/phase_1/van/run23_step1/`.
- **Blender:** the author's open Blender, an unsaved default file, now has an `IvecoInspection`
  scene with the Iveco, today's van (`TodaysVan`) and a `DriverEye` camera. The original
  "Scene" is untouched, and nothing was saved.
- **Sketchfab:** the add-on's switch and key are stored per scene. The key was copied inside
  Blender and never printed. Sketchfab's own download API refused that key (401), so the raw
  copy is a Blender export.
- **Unverified:** whether Max replies; how the Iveco's textures look once shrunk for the game.

## Run 22, step 1: the bus stop and zebra crossing (approved: "Yes, start step 1 (Recommended)")

**Files:**

- **New:**
  - `game/features/environments/industrial_loop/bus_stop.gd` (with its `.uid`);
  - `game/tests/lane_keeper.gd` and `game/tests/test_crossing.gd` (with their `.uid` files).
- **Changed:**
  - `industrial_loop.gd`: `CROSSING_AT`, `crossing`, the stop built and painted, and its
    clearings;
  - `ghat_dressing.gd`: `_crossing_signs()`, the five-row atlas, the "flag" shape;
  - `wet_asphalt.gdshader`: `crossing_*` uniforms and `crossing_paint()`;
  - `tools/make_road_signs.py` and `art/road_signs.png` (fifth row);
  - `tools/art/convert_mixamo.py` and `pedestrian.glb` (Idle);
  - `pedestrian.gd`: `waiting`, `wait_at()`, the near-miss `_resume()`, `MAX_WALK`;
  - the mission's `first_drive.gd`: `crossing`, `ENCOUNTER_INDEX` 934, `MEETING_BEFORE` 8,
    `_watch_crossing()`, `_spawn_pedestrian()`;
  - `game/app/first_drive.gd`: `route.crossing`;
  - `test_collision.gd`, `test_oncoming_van.gd`, `capture_oncoming.gd`, `capture_collision.gd`.
- **Docs:** `CHANGE-BRIEF.md` (Run 22, step 1), `docs/DESIGN_DECISIONS.md` (C30),
  `game/features/characters/ATTRIBUTION.md` and the prompt log #80.

**What the next run can rely on:**

- **`world.crossing` (the bus stop node):** `index` (1002), `centre`, `forward`, `right`,
  `half_width`, `kerb` (where he waits) and `clearings`.
- **The pedestrian** exists from the encounter's start, `waiting` at the kerb until
  `_watch_crossing()` sends him.
- **Tests** that drive toward the crossing must steer: `LaneKeeper.new(road, start_index)`,
  then `steer(van, lateral)` every physics frame and `release()` at the end.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Blender -b --factory-startup --python tools/art/convert_mixamo.py` | exit 0; `pedestrian.glb` has HitByVan, Walk and Idle; `ethan.glb` byte-identical |
| `python3 -I tools/make_road_signs.py` | 20 cells; the 15 older faces pixel-identical |
| `Godot --headless --editor --path game --import` | exit 0; no errors |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run22/step1` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 30/30, 11/11; art 0 failures |
| `test_crossing.gd` with no crossing paint | 10/11, exit 1 (`mutation_no_paint/`) |
| `test_collision.gd` with the step-out 2 s early | fails, exit 1 (`mutation_early_step/`) |
| `capture_collision.gd -- evidence/phase_1/collision/run22` (windowed) | 19 stills, including both overviews, the approach at 44 m and 20 m, and the step-out at 57 km/h |

**Unverified:**

- How the crossing reads in play, and the pedestrian's waiting pose up close.
- **Below about 15 km/h,** an instantly braking driver can stop short; a human reaction time
  still hits at 10 km/h. Whether that edge case is acceptable is the author's call.
- Frame rate with the shelter and path (a few hundred triangles; no new lights).

## Run 21, step 2: the release export (approved: "Yes, start step 2 (Recommended)"; then "Switch to universal (Recommended)")

**Files:**

- **Changed:**
  - `game/export_presets.cfg`: `binary_format/architecture="universal"`;
  - `README.md`: the macOS export note and command;
  - `CLAUDE.md`: the `project.godot` rule includes the texture setting.
- **Outside the repository:** the macOS template in
  `~/Library/Application Support/Godot/export_templates/4.7.2.stable/` (`macos.zip` and
  `version.txt`).
- **Generated, ignored by Git:** `builds/macos/Blackridge.zip` and the unzipped
  `Blackridge- No Way Back.app`.
- **Evidence:** `evidence/phase_1/export/run21/release_export.txt` and both release logs.
- **Docs:** `CHANGE-BRIEF.md` (Run 21, step 2) and the prompt log #78.

**What the next run can rely on:**

- **Export command:** `Godot --headless --path game --export-release "macOS"
  ../builds/macos/Blackridge.zip`, exit 0 in about 20 s.
- **Official templates** ship universal macOS binaries only; an arm64-only preset fails.
- **The app's data folder** is `~/Library/Application Support/Godot/app_userdata/Blackridge-
  No Way Back/`, the same one the editor and tests use. Its log is written when the app
  quits.
- **An open Godot editor can undo outside edits.** On "Ignore external changes" it rewrote
  `project.godot` and re-imported the textures (#81). Check
  `grep -c import_etc2_astc=true game/project.godot` and the 160 `path.etc2` sidecars before
  an export.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `shasum -a 512` of the templates file against the official `SHA512-SUMS.txt` | match |
| `--export-release "macOS"` with the arm64 preset | exit 1: "Requested template binary "godot_macos_release.arm64" not found" |
| the same after switching to universal | exit 0, 20 s; 350,894,372 bytes; SHA-256 `a547b5ea…90ae7` |
| `open "builds/macos/Blackridge- No Way Back.app"` | the app starts and keeps running (process found) |

**Unverified:**

- How the exported game plays, and its frame rate (the author's check).
- The app's log, until the app quits.

## Run 21, step 1: the macOS export preset and pack listing (approved: "Yes, start step 1 (Recommended)")

**Files:**

- **New:** `game/export_presets.cfg` (one preset, "macOS").
- **Changed:**
  - `game/project.godot`: `rendering/textures/vram_compression/import_etc2_astc=true`, with
    the author's OK (#77);
  - 160 texture `.import` sidecars, rewritten by the import to list the ETC2/ASTC copy.
- **Evidence:** `evidence/phase_1/export/run21/` (listings, the difference, export logs).
- **Docs:** `CHANGE-BRIEF.md` (Run 21, step 1) and the prompt log #76–#77.

**What the next run can rely on:**

- **Preset:** "macOS": arm64, "Testing" distribution, built-in ad-hoc signing, no notarization,
  version 0.1.0, `../builds/macos/Blackridge.zip`, excluding `tests/*`, `experiments/*` and
  `app/visual_benchmark.*`.
- **Textures:** every compressed texture exists in both formats in `game/.godot/imported/`.
- **Templates:** the 4.7.2 templates file is in the agent's scratch folder,
  `godot-templates/Godot_v4.7.2-stable_export_templates.tpz` (1,281,349,702 bytes), with
  `SHA512-SUMS.txt`. They are not installed yet.
- **`CLAUDE.md`** still says `project.godot` changes only its renderer and MetalFX lines. The
  wording for the new texture line is for the author to approve.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | exit 0; 160 textures re-imported with an `.etc2.ctex` copy |
| `Godot --headless --path game --export-pack "macOS" <scratch>/pack_filtered.zip` | exit 0, 20 s; 703 entries, 482.7 MB; no tests, experiments or benchmark |
| the same with a temporary "macOS (no filters)" preset | exit 0; 737 entries; the 34 extra are tests, the hint experiment and the benchmark; the temporary preset was removed (`cmp` identical) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run21/step1` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 29/29; art 0 failures |

**Unverified:**

- Whether the release export succeeds and the app launches (step 2).
- How the app's file name treats the colon in "Blackridge: No Way Back".
- Whether the arm64 app uses the ASTC or the desktop copies of the textures.

## Run 20, step 3: the hood in the cab view (approved: "Yes, start step 3 (Recommended)")

**Files:**

- **Changed:**
  - `van_presentation.gd`: `_hood_from_cab()`, `_hood_faces()`, `HOOD`, `HOOD_LIFT`,
    `HOOD_LAYER`; the driving camera's cull mask is `5 | HOOD_LAYER` (13);
  - `test_collision.gd`: 29 checks; the sight lines use the driving camera's cull mask.
- **Docs:** `CHANGE-BRIEF.md` (Run 20, step 3) and the prompt log #75.

**What the next run can rely on:**

- **`HoodFromCab`:** a child of the presentation on render layer value 8, holding the body's
  hood triangles 3 mm outside the real hood. No other camera or light uses layer value 8.
- **The driving camera** draws layers 1 and 3 plus the hood copy, never the whole body.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run20/step3` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 29/29; art 0 failures; no script, shader or load errors |
| `test_collision.gd` with the hood left out of the cab view | 28/29, exit 1 (`mutation_no_hood/`) |
| `test_collision.gd` with `LEAN` zero | 27/29, exit 1 (`mutation_no_lean/`) |
| `capture_collision.gd -- evidence/phase_1/collision/run20_step3` (windowed) | 15 stills at 1280×800; leaning, the hood covers the ground and only a sliver of him shows 2.25 m past the bumper; seated views unchanged |

**Unverified:**

- How the hood looks in motion, and in the on-foot view (it sits 3 mm outside the real hood).
- Frame rate on power (the copy is 1,002 triangles with no shadow).

## Run 20, step 2: the van takes the hit (approved: "Yes, all of it (Recommended)"; crack: "Put it in anyway")

**Files:**

- **New:** `game/features/audio/first_drive/impact_body.wav` (with its `.import`).
- **Changed:**
  - `source_assets/audio/first_drive/synthesize.py`: `body_impact()`; the other 12 WAVs are
    byte-identical;
  - `driving_audio.gd`: `body_impact()`;
  - the mission's `struck(speed)` signal carries the impact speed, and the hit no longer
    emits the van's `collided`;
  - `game/app/first_drive.gd`: `_struck(speed)` plays the sound, jolts the cab and cracks the
    glass by impact speed (`IMPACT_SPEED`), and gives the presentation the body to look at;
    `_restart()` clears both;
  - `van_presentation.gd`: the rock spring (`ROCK_*`), `look_target_node`, `_lean_to_look()`
    (`LEAN`, `LEAN_RATE`, `LOOK_DOWN`, `CAMERA_TILT`), `crack_at()`, `clear_crack()`
    (`CRACK_AREA`, `CRACK_GROWTH`);
  - `windshield.gdshader` (the van's folder, not `game/shaders/`): `crack_point`,
    `crack_amount`, `crack_seed`, `crack_ray()` and `crack_lines()`;
  - `pedestrian.gd`: `hips_body()`, `head_position()`;
  - `test_collision.gd`: 28 checks;
  - `tools/captures/capture_collision.gd`: `leaning_over_the_wheel`, `drive_objective`,
    `sitting_back` and `driving_on_with_the_crack` stills, the eye's lean in each report line,
    and a 1280×800 window.
- **Docs:** `CHANGE-BRIEF.md` (Run 20, step 2), `docs/AUDIO.md` (13 WAVs) and the prompt log
  #73–#74.

**What the next run can rely on:**

- **Lean:** `look_target_node` is the pedestrian's hips body after a hit, and `null` after
  "New drive". The lean happens only while `vehicle.held` and nearly stopped.
- **Rock:** `_rock` is the cab's extra pitch in radians. Only `jolt()` kicks it, and only the
  hit calls `jolt()`.
- **Crack:** `crack_amount` on the windshield material is 0 until a hit, then the impact
  strength (0.3–1.0), and it stays until `clear_crack()`.
- **Hood:** the driving camera does not draw the van's body (layer 2), so the hood is
  invisible from the cab. Counting the hood, leaning shows 0 of 11 body parts when he lies
  1.6 m ahead, and 10 of 11 at 2.8 m. Drawing the whole body from the cab would put the body's
  solid roof over the moon roof.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | `impact_body.wav.import` created; exit 0 |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run20/step2` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 28/28; art 0 failures; no script, shader or load errors; only "resources still in use at exit" errors |
| `test_collision.gd` with `LEAN` zero | 27/28, exit 1 (`mutation_no_lean/`) |
| `test_collision.gd` with the crack at the glass's bottom edge | 27/28, exit 1 (`mutation_hidden_crack/`) |
| `python3 source_assets/audio/first_drive/synthesize.py` | 13 WAVs; all byte-identical to the run before the code tidy |
| `capture_collision.gd -- evidence/phase_1/collision/run20_step2` (windowed) | 15 stills at 1280×800; unbraked impact at 8.3 m/s; leaning shows him on the verge; the crack shows low on the right from the seat |

**Unverified:**

- How the shudder, the lean and the crack feel in motion.
- Frame rate on power, and the crack's cost (one more loop of 14 radial lines, only inside its
  circle).

## Run 20, step 1: the hit by physics (approved: "Yes, start step 1 (Recommended)")

**Files:**

- **Changed:**
  - `game/features/characters/pedestrian/pedestrian.gd`: the ragdoll (`BONES`,
    `_build_ragdoll()`, `_joint()`, `_shape()`), the freeze (`_freeze()`), the hit
    (`_go_limp()`) and the settling (`_settle()`); `frozen`, `settled`, `bones`,
    `simulating()`, `hips_position()`;
  - `tools/art/convert_mixamo.py` (`REAL_SIZE`, `real_size()`) and the re-exported
    `pedestrian.glb`, now at real size;
  - `game/tests/test_collision.gd`: the ragdoll checks, 22 in all;
  - `tools/captures/capture_collision.gd`: a side-on sequence, cameras aimed at his hips,
    output `evidence/phase_1/collision/run20`.
- **Docs:** `CHANGE-BRIEF.md` (Run 20), `game/features/characters/ATTRIBUTION.md` and the
  prompt log #72–#73.

**What the next run can rely on:**

- **Bodies:** `pedestrian.bones` maps "Hips", "Spine", "Head", "LeftArm", "LeftForeArm",
  "RightArm", "RightForeArm", "LeftUpLeg", "LeftLeg", "RightUpLeg" and "RightLeg" to
  `PhysicalBone3D`s.
- **Layers:** the bones are on layer 8 and collide with layer 1 only. The van ignores them.
- **Joint types:** knees and elbows are hinges with their limits as (−bend, +2°), because
  Godot measures the hinge angle with the opposite sign to the walk-clip axis. Other joints are
  6DOF. Cone joints and limits near 90° made the ragdoll blow up.
- **Build pose and push:** the ragdoll is built in the standing pose (Hit By Car at 1.6 s).
  Every body gets the same push; giving joined bodies different velocities blew it up.
- **Settling:** after settling the bodies are static (`settled`).

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Blender -b --factory-startup --python tools/art/convert_mixamo.py` | only `pedestrian.glb` changed; `ethan.glb` byte-identical |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run20` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 22/22; art 0 failures; only "resources still in use at exit" errors |
| `test_collision.gd` with no push | 20/22, exit 1 (`mutation_no_push/`) |
| `test_collision.gd` with the knee limits reversed | 21/22, exit 1 (`mutation_knees_backward/`) |
| `capture_collision.gd -- evidence/phase_1/collision/run20` (windowed) | 13 stills: impact at 8.1 m/s; he lands about 5.6 m down the road and rests about 2 m ahead of the stopped bumper, on the verge to the right |

**Unverified:**

- How it feels in play.
- Whether the author wants the body visible from the driver's seat. It lies in the cab-over
  blind spot.
- Frame rate with the ragdoll; it runs only after the hit.

## Run 19, step 4: the collision, the flight and the depot (approved: "Yes, unavoidable (Recommended)")

**Files:**

- **New:**
  - `game/features/characters/pedestrian/pedestrian.gd` (with its `.uid`);
  - `game/tests/test_collision.gd` (with its `.uid`);
  - `tools/captures/capture_collision.gd`.
- **Changed:**
  - mission `first_drive.gd`: `struck`, `pedestrian`, `fleeing`, `_physics_process()`,
    `_send_pedestrian()`, `_on_struck()`, `_restore_braking()`; "DRIVE." in
    `_update_objective()`; recovery keeps him after a hit;
  - `game/app/first_drive.gd`: `_struck()`, `_drive_completed()`, `_exit_at_depot()`, E blocked
    while fleeing, music back on "New drive";
  - `freight_van.gd`: `held`;
  - `van_presentation.gd`: `jolt()`; eye adaptation through the driving camera's
    `CameraAttributesPractical`;
  - `driving_audio.gd`: `silence_music()`, `play_music()`;
  - `driver.gd`: `play_clip(clip, facing, from, shift)`, `clip_finished()`, `finish_clip()`;
  - `test_oncoming_van.gd`: two adaptation checks.
- **Docs:** `CHANGE-BRIEF.md`, `docs/DESIGN_DECISIONS.md` (C29) and the prompt log #70.

**What the next run can rely on:**

- **Mission state:** `route.pedestrian.hit` says whether he was struck. `route.fleeing` is
  true from "DRIVE." until "New drive". `route.complete` after a hit triggers the depot exit.
- **The pedestrian:** his `struck(speed)` signal fires once.
- **Throw:** `THROW_BASE` 0.8 + `THROW_PER_SPEED_SQUARED` 0.16 × speed², at most 12 m.
- **The driving camera** now has a `CameraAttributesPractical`. Its `exposure_multiplier` is 1.0
  except while the glare adapts the eye.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run19/step4` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 21/21, 18/18; art 0 failures |
| the same, as the final run before the commit (the logs in that folder) | the same results. No "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line; the only "ERROR:" lines are the engine's "resources still in use at exit". The run before it showed one freed-object error from `_clear_oncoming()`, fixed before the commit |
| `test_collision.gd` with dry brakes (`SKID_BRAKING` 9.0) | 8/18, exit 1 (`mutation_dry_brakes/`) |
| `capture_collision.gd -- evidence/phase_1/collision/step4` (windowed, on battery) | 11 stills: step-out at 7.0 m/s, too late at 4 m, impact at 8.3 m/s, skid, he lies 8 m ahead of the bumper in the low beams, "DRIVE.", side views, getting out and shutting the door at the depot |

**Unverified:**

- How it plays and feels in motion. It was seen only in tests and stills, never driven by a
  person.
- Whether the darkened view after the glare makes him hard enough to see in normal play. In the
  capture the player stopped and was teleported, so the eyes had recovered.
- Frame rate on power.

## Run 19, step 3: the oncoming van and its glare (approved: "Yes, start step 3 (Recommended)")

**Files:**

- **New:**
  - `game/features/vehicles/oncoming_van/oncoming_van.gd` (with its `.uid`);
  - `game/tests/test_oncoming_van.gd` (with its `.uid`);
  - `tools/captures/capture_oncoming.gd`.
- **Changed:**
  - `game/features/missions/night_freight/first_drive.gd`: `road`, `oncoming`,
    `_send_oncoming()`, `_nearest_index()` and `_clear_oncoming()`;
  - `game/app/first_drive.gd`: `route.road = world.road`;
  - `van_presentation.gd`: `oncoming`, `_update_glare()`, `_on_windshield()`, `_hidden()`,
    `_oncoming_rain()`; `_light_the_rain()` also lights the rain with the oncoming lamps;
  - `windshield.gdshader`: `glare_points`, `glare_power`, `glare_colour`, `glare_veil()`,
    `arc_streak()`;
  - `beam_rain.gdshader`: the `oncoming_*` uniforms; `lamp_light()` takes a pattern and a
    range.
- **Docs:** `CHANGE-BRIEF.md` and the prompt log #69.

**What the next run can rely on:**

- **The trigger:** `ENCOUNTER` (98.7, 25.5), within 14 m, in stage 4, once per drive.
- **The van:** it starts between samples 1040 and 1090, meets the player near 1012, and is
  removed at 900. It emits `passed` once the player is behind it, which step 4 can use to send
  the pedestrian.
- **Numbers:** `OncomingVan.KEEP_RIGHT` 0.95, `BUMPERS` 4.7, `STOP_GAP` 2.5, `CRUISE`
  11.1 m/s.
- **Its body:** with `sync_to_physics` off, its transform is exact on the first frame.

**Commands and real results:**

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run19/step3` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25, 19/19; art 0 failures |
| `test_oncoming_van.gd`, never blocked | 18/19, exit 1 (`mutation_no_blocking/`) |
| `test_oncoming_van.gd`, no glare | 18/19, exit 1 (`mutation_no_glare/`) |
| `capture_oncoming.gd -- evidence/phase_1/oncoming/step3` (windowed, on battery) | 10 stills; glare 0.10 at 120 m to 0.89 at 10 m; windshield brightness 53 → 88 at 20 m |

**Unverified:**

- How the glare feels while driving; it was seen only in stills, parked.
- Frame rate with the second van on power. The stills ran at 46–61 FPS on battery.
- Whether two vans meeting in the hairpins themselves would fit. The van is removed before
  them.

## Run 19, step 2: start on foot and get into the van (approved: "Yes, lights on at ignition (Recommended)")

**Files:**

- **Changed:**
  - `game/app/first_drive.gd`: `_begin()`, `_new_drive()`, `_begin_on_foot()`,
    `_board_van()`, `_cancel_boarding()`, `_path_to()`, `_on_ground()` and the hints;
  - `game/features/characters/driver/driver.gd`: Ethan's model and clips, `walk_to()`,
    `play_clip()`;
  - `game/features/vehicles/freight_van/freight_van.gd`: `engine_on`, `driver_door`,
    `switch_off()`, `start_engine()`, `ignition_sweep()`, `engine_started`;
  - `van_presentation.gd`: `DOOR_ART`, `DOOR_HINGE`, `DOOR_SWING`, `_door`, `_door_glass`,
    `_power_screens()`, `_tail_off`;
  - `instruments.gd`: the sweep;
  - `driving_audio.gd`: the engine is silent while off;
  - `driving_hud.gd`: `fade()`, the controls line;
  - `tools/art/build_first_drive_art.py` and the regenerated `body.glb`.
- **New:** `art/door.glb`, `game/tests/test_on_foot.gd` (with its `.uid`) and
  `tools/captures/capture_on_foot.gd`.
- **Tests changed (recorded in `CHANGE-BRIEF.md`):** `first_drive_integration.gd` waits for
  boarding; `check_first_drive_art.py` expects five van models.
- **Docs:** `CHANGE-BRIEF.md`, `CLAUDE.md` (the ignition line), `SOURCES.md` and the prompt
  log #68.

**What the next run can rely on:**

- **Tests start in the van.** Suites that call `_resume()` start in the van with the engine
  running, as before. Only the HUD's "Begin / continue drive" (`_begin()`) and "New drive"
  (`_new_drive()`) start on foot.
- **The boarding spot** is van-local (-2.25, 0, -0.35), facing the van's +X. At clip time
  1.05 s his hand meets the handle at (-1.20, 1.05, -0.22).
- **The door** swings to 31° (`driver_door` 1.0) by 1.6 s, and the cut starts at 1.75 s.
- **Ignition:** 0.6 s after the cut, then a 1.4 s sweep, then the low beams and wipers.

**Commands and real results:**

| Command | Result |
| --- | --- |
| `python3 tools/art/build_first_drive_art.py` | only `body.glb` changed (9,838 → 9,278 triangles); new `door.glb` 1,172 |
| every suite before the two test changes (`logs/phase_1/run19/step2_before_test_changes/`) | all pass except "Nearby driver can reenter" (integration) and the art check's model count |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run19/step2` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12, 25/25; art 0 failures |
| `test_on_foot.gd` with the ignition call removed | 20/25, exit 1 (`logs/phase_1/run19/step2/mutation_no_ignition/`) |
| `capture_on_foot.gd -- evidence/phase_1/characters/step2` (windowed) | 8 stills: start (mean brightness 9.6/255), walking, reach, door open (third-person and side), in the cab with the engine off, gauge sweep, low beams and wipers on |

**Unverified:**

- How it looks and feels in motion: the walk, the reach and the cut were checked only in
  stills.
- Walking around the van from the far side (`_path_to()`), which no test covers.
- Whether the start is too dark to find the door. The objective and hint name it.

## Run 19, step 1: Mixamo characters imported (approved: "Go ahead, dark shirt (Recommended)")

**Files:**

- **New:**
  - `tools/art/convert_mixamo.py`;
  - `game/features/characters/ethan/ethan.glb` (6.5 MB), `pedestrian/pedestrian.glb`
    (3.2 MB), their `.import` files and six extracted WebP textures;
  - `game/features/characters/ATTRIBUTION.md`;
  - `tools/captures/capture_characters.gd`;
  - stills in `evidence/phase_1/characters/step1/`.
- **Changed:**
  - `tools/assets/configure_imports.py` also sets `*.webp` textures, and treats
    `*_Normal.webp` as normal maps;
  - `.gitignore` ignores `/source_assets/mixamo/*.fbx` (about 55 MB each);
  - `source_assets/mixamo/README.md`;
  - `SOURCES.md`.

**What the game can rely on:**

- **Ethan:** 54,938 triangles, 65 bones and 1.78 m tall. His clips are `Idle`, `Walk`,
  `WalkBack` and `Run`, which loop, plus `EnterVan` and `ExitVan`.
- **The pedestrian:** 42,818 triangles and 1.75 m tall. His clips are `HitByVan` and `Walk`
  (looping). His polo is charcoal, about sRGB (56, 58, 62).
- **Bones:** `mixamorig_*` in Godot, so either character can play the other's clips.
- **Walk and run play in place.** Ground speeds: `Walk` 1.705 m/s (a 1.033 s cycle),
  `WalkBack` 0.529 m/s, `Run` 4.535 m/s. The car and hit clips keep their own motion.
- **Looping** comes from Godot's "-loop" track-name hint, so the `.import` files stay at
  their defaults.
- **EnterVan does not fit the cab.** Seated, his hips are 0.83 m above his feet. The cab
  floor is 1.17 m above the van's base and the driver's eye 2.03 m, so seated hips would be
  about 0.6 m higher. The clip also ducks him into a low car door
  (`enter_van_2.5s_debug_light.png`).

**Commands and real results:**

| Command | Result |
| --- | --- |
| `Blender -b --factory-startup --python tools/art/convert_mixamo.py` | the two `.glb` files above, both under 25 MB |
| `Godot --headless --editor --path game --import`, then `configure_imports.py game/features/characters`, then the import again | VRAM-compressed textures with mipmaps; normal maps marked |
| `Godot --path game --resolution 1280x800 --script ../tools/captures/capture_characters.gd -- evidence/phase_1/characters/step1` (windowed) | 11 stills; pedestrian at 14 m against the road behind him: low beam 156.0 / 149.4, high 187.9 / 153.1, off 12.1 / 15.2 |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run19/step1` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12; art 0 failures |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

**Unverified:**

- Mixamo's normal-map convention.
- How the characters look in motion; only stills exist.
- Whether the art check should also cover `game/features/characters/`. Today it reads only
  the van and world art folders.

## Run 18 (committed)

The author tested Runs 15–18 ("everything is perfect"). Runs 1–16 are in `ef011b8`, and
Runs 17–18 are in the commit after it; `develop` is pushed to `origin`, and `main` is not.
Final logs: `logs/phase_1/run18/`.

## Files changed in Run 18

- `game/features/vehicles/freight_van/van_presentation.gd`: `LOW_BEAM_RAIN` and
  `HIGH_BEAM_RAIN`; `_light_the_rain()` sets the rain's glow and density by beam.
- `game/tests/test_headlights.gd`: the 3× check (17 in total).
- **Docs:** `CHANGE-BRIEF.md`, the prompt log (#56–#57), the development log and the
  captures README.

## Run 18 commands and real results

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run18` | 64/64, 0 failures, 92/92, 17/17, 12/12, 30/30 ×3, 29/29, 31/31, 12/12; art 0 failures |
| `test_headlights.gd` with equal rain for both beams | 16/17, exit 1 (`logs/phase_1/run18/mutation_same_rain/`) |
| `capture_beams.gd -- evidence/phase_1/beams/run18` (windowed) | near/far: low 91.4/41.2, high 133.8/98.6, off 18.8/27.2; white-out 0.00%; 24–28 FPS while charging from 8% |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## Unverified

- The frame rate with the beam rain, on power with a charged battery.
- The author's test of Runs 15–18.

## Files changed in Run 17

- `game/features/vehicles/freight_van/beam_rain.gdshader` (new, with its `.uid`).
- `van_presentation.gd`:
  - `BEAM_RAIN`, `RAIN_LAYERS`, `LAMP_FRONT`, `RAIN_SLANT` and `BODY_ROOF`;
  - `_rain_layers` and `_beam_rain_material`;
  - `_beam_rain()` and `_light_the_rain()`;
  - `MoonRoofOutside` in `_exterior()`.
- `game/features/environments/industrial_loop/industrial_loop.gd`: `GUIDE_GREEN`.
- `CLAUDE.md`: "cycled (low beam, high beam, off)".
- **Tests:**
  - `test_headlights.gd` (16), with `_check_beam_rain()`;
  - `test_cockpit.gd` (29);
  - `test_ghat_road.gd` (31).
- **Docs:**
  - `CHANGE-BRIEF.md` and `docs/DESIGN_DECISIONS.md` (C26);
  - the prompt log (#55), the development log and the captures README.

## Run 17 commands and real results

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | exit 0 (`logs/phase_1/run17_import.log`) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run17` | 64/64, 0 failures, 92/92, 16/16, 12/12, 30/30 ×3, 29/29, 31/31, 12/12; art 0 failures |
| headlight and ghat tests with the rain always shown and teal signs | 15/16 and 30/31, exit 1 each |
| `capture_beams.gd -- evidence/phase_1/beams/run17` (windowed) | near/far: low 97.3/48.1, high 120.7/82.3, off 18.2/28.6; white-out 0.00% |
| a scratch still script for the outside roof (windowed) | `evidence/phase_1/moon_roof/run17/` |
| `measure_performance.gd` and a GPU-time script (windowed) | not comparable: the Mac was on battery at 10% (about 60 FPS, 18 ms frames); the GPU timer reads 0 on Metal |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## Unverified

- The beam rain's frame-time cost; re-measure on power with `measure_performance.gd`.
- How the beam rain looks while driving fast. The layers ride with the van, so the drops
  fall but do not rush toward the driver.
- The author's verdicts on everything since Run 15, including the lumber-yard start and the
  landslide.

## Files changed in Run 16, step 5

- `game/features/vehicles/freight_van/van_presentation.gd`: `CENTRE_MIRROR`,
  `CENTRE_MIRROR_SIZE` and `CENTRE_MIRROR_TURN`; the inside view goes through
  `_dash_screen()` on the Honda mirror instead of `_screen()` beyond the windshield.
- `game/tests/test_cockpit.gd`: `_check_centre_mirror()`, two checks (28 in total).
- **Docs:** `CHANGE-BRIEF.md`, the prompt log (#54) and the development log.

## Run 16 step 5 commands and real results

| Command | Result |
| --- | --- |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run16/mirror` | 64/64, 0 failures, 92/92, 14/14, 12/12, 30/30 ×3, 28/28, 30/30, 12/12; art 0 failures |
| `test_cockpit.gd` with the old mirror put back | 26/28, exit 1 (`logs/phase_1/run16/mirror/mutation_old_mirror/`) |
| a scratch still script (windowed): forward, looking at the mirror, zoomed | `evidence/phase_1/mirror/run16/`; the first try timed out without a frame, the retry worked |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## Waiting on the author

- Their own drive with the wipers, beams, moon roof and mirror.
- Whether the `CLAUDE.md` project-context line "toggled by the `headlights` action" should
  say "cycled".
- Rain in the beams waits for Assignment 6's particles.

## Files changed in Run 16, step 4

- `game/features/vehicles/freight_van/art/cockpit/cockpit_roof.gltf`, `.bin` and
  `cockpit_shadow.glb`, re-exported from Blender with the plate inside the Honda's sunroof
  frame cut away; `ATTRIBUTION.md` lists the change. The 11 roof textures are unchanged.
- `van_presentation.gd`:
  - `MOON_ROOF`, `MOON_ROOF_HEIGHT`, `ROOF_SLOPE`, `ROOF_AIR` and `LOOK_UP`;
  - `roof_rain` and `_roof_water`;
  - `_moon_roof()` builds `MoonRoofGlass` and `MoonRoofRain`;
  - the mouse look limit uses `LOOK_UP`.
- **Tests:** `game/tests/test_cockpit.gd` (26 checks; triangle count 847,408).
- `tools/captures/capture_moon_roof.gd` (new).
- **Docs:**
  - `CHANGE-BRIEF.md`, `CLAUDE.md` (the approved L wording), `SOURCES.md`;
  - the prompt log (#53), the development log and the captures README.

## Run 16 step 4 commands and real results

| Command | Result |
| --- | --- |
| Blender (MCP): cut the plate inside the frame in three meshes; export roof (GLTF_SEPARATE) and static shadow (GLB) to `cockpit_fit/hookup/export_run16/` | roof 89,186 triangles, shadow 29,973 |
| `python3 -I postprocess.py export_run16 final_run16` (in `cockpit_fit/hookup/`) | 11 images; every texture byte-identical to the game's |
| `Godot --headless --editor --path game --import` | exit 0 (`logs/phase_1/run16/import_step4.log`); texture import settings unchanged |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run16/step4` | 64/64, 0 failures, 92/92, 14/14, 12/12, 30/30 ×3, 26/26, 30/30, 12/12; art 0 failures |
| `test_cockpit.gd` with the closed roof files put back | 23/26, exit 1 (`logs/phase_1/run16/step4/mutation_closed_roof/`) |
| `capture_moon_roof.gd -- evidence/phase_1/moon_roof/run16` (windowed) | three stills; the roof water flows backward |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## What the next run may rely on

- The Blender session holds the cut; a copy is `cockpit_fit/cockpit_fit_step4_moonroof.blend`
  in the agent's scratch folder (374 MB, not in Git). A future roof change re-exports with
  the same settings, runs `postprocess.py`, and copies only the changed `.gltf`, `.bin` and
  `.glb` files.
- `test_cockpit.gd` checks the moon roof by sight lines against the imported meshes, so a
  re-export that closes the roof fails it.

## Waiting on the author

- Their own drive: the wipers (step 2), the beams (step 3) and the moon roof (step 4).
- Commit approval for Runs 1–16.
- The rest of the backlog: the double rear-view mirror, rain in the beams (Assignment 6),
  and a played lap of the ghat road.

## Files changed in Run 16, step 3

- `game/features/vehicles/freight_van/freight_van.gd`: `high_beams`, and
  `_cycle_headlights()` behind the `headlights` action (low, high, off).
- `van_presentation.gd`: `HIGH_BEAM`, `LOW_BEAM_RANGE`, `HIGH_BEAM_RANGE`,
  `_high_beams_shown` and `_aim_beam()`.
- `art/high_beam_pattern.png` (new, with its `.import`), made by
  `tools/make_high_beam_pattern.py` (new).
- `instruments.gd`: `LAMP_BLUE` and `_high_beam_symbol()`.
- **Tests:**
  - `game/tests/test_headlights.gd`: 14 checks, the L cycle and the patterns;
  - `game/tests/test_night_dimming.gd`: `_switch_headlights()`;
  - `tools/tests/first_drive_integration.gd`: the L cycle.
- **Tools:**
  - `tools/captures/capture_beams.gd` (new);
  - `capture_forest_road.gd` (L twice for off; `WIPER_PARK`);
  - `capture_cockpit.gd` (L twice for off).
- **Docs:** `CHANGE-BRIEF.md`, `docs/DESIGN_DECISIONS.md` (C25), `SOURCES.md`,
  `PERFORMANCE.md`, the prompt log (#52), the development log and the captures README.

## Run 16 step 3 commands and real results

| Command | Result |
| --- | --- |
| `python3 -I tools/make_high_beam_pattern.py` | `art/high_beam_pattern.png` written |
| `Godot --headless --editor --path game --import` | exit 0 (`logs/phase_1/run16/import_step3.log`) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run16/step3` | 64/64, 0 failures, 92/92, 14/14, 12/12, 30/30 ×3, 22/22, 30/30, 12/12; art 0 failures |
| `test_headlights.gd` with L toggling again / with no high pattern | 11/14 and 13/14, exit 1 each (`logs/phase_1/run16/step3/mutation_*`) |
| `capture_beams.gd -- evidence/phase_1/beams/run16` (windowed) | road near/far: low 87.7/40.3, high 103.2/61.6, off 18.2/28.7; white-out 0.00%; about 60 FPS in each |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## What the next run may rely on

- `vehicle.headlights_on` is true while either beam is on, and `vehicle.high_beams` says
  which. Code that only cares whether the lights are on keeps reading `headlights_on`.
- To reach "off" from low beams, press L twice; tests use `_switch_headlights()`.

## Waiting on the author (as it stood after step 3)

- The `CLAUDE.md` wording for the L key: approved and applied in step 4 (#53).
- Step 4, the moon roof: done in step 4.

## Files changed in Run 16, step 2

- `game/features/vehicles/freight_van/wiper.gd` (new): builds one wiper from code-made
  parts (`PivotCap`, `SpringCover`, `Arm`, `Hook`, and `Blade` with `Spoiler`, `Rubber`,
  `EndCapInner`, `EndCapOuter`, `Adapter`); exposes `blade`.
- `windshield_wipe_map.gd`: `ARMS`, `BLADES` and `span()` replace `BLADE_INNER` and
  `BLADE_OUTER`; `REWET_SECONDS` 2.0 and `SPEED_REWET` 10.
- `windshield.gdshader` (feature folder): uniforms `blade_speed`, `stroke_progress`, `dump`,
  `wiper_cycles`, `wiper_park`, `wiper_sweep`, `wiper_pivots`, `wiper_spans`; functions
  `stroke_index()`, `wipe_seed()`, `blade_water()` and `blade_blur()`; the film floor 0.08.
- `van_presentation.gd`: `WIPER_PIVOTS` removed; `WINDSHIELD_CENTRE`, `DUMP_SECONDS`,
  `Wiper`; `_on_glass()`, `_wiper_uniforms()` and `_blade_water()`; `_last_wiper` starts
  from the van's wiper angle.
- `freight_van.gd`: `wiper_cycles()`.
- **Tests:** `game/tests/test_wipers.gd` (new, 12 checks); `test_ghat_road.gd` (the pivot
  check measures the built wipers).
- `tools/captures/capture_wipers.gd` (new).
- **Docs:** `CHANGE-BRIEF.md`, `PERFORMANCE.md`, the prompt log (#51), the development log
  and the captures README.

## Run 16 step 2 commands and real results

| Command | Result |
| --- | --- |
| `Godot --path game --resolution 1280x800 --script ../tools/captures/capture_wipers.gd -- <scratch>` (windowed, before the change) | the old wipers: plain sticks; the wiped glass indistinguishable (`evidence/phase_1/wipers/run16_before/`) |
| `Godot --headless --editor --path game --import` | exit 0 (`logs/phase_1/run16/import_step2.log`) |
| every suite under "Test suite to rerun", plus `test_wipers.gd 60`, with `LOG_DIR=logs/phase_1/run16/step2` | 64/64, 0 failures, 92/92, 12/12, 12/12, 30/30 ×3, 22/22, 30/30, 12/12; art 0 failures |
| `test_wipers.gd` with `_blade_water()` not called / with the end caps removed | 10/12 and 8/9, exit 1 each (`logs/phase_1/run16/step2/mutation_*`) |
| `measure_performance.gd -- evidence/phase_1/performance/run16_wipers` (windowed) | 76.0 FPS parked, 74.3 FPS driving |
| `capture_wipers.gd -- evidence/phase_1/wipers/run16` (windowed) | 16 frames and two stroke sheets |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## What the next run may rely on

- The wiper layout lives in `windshield_wipe_map.gd` (`PIVOTS`, `ARMS`, `BLADES`,
  `span()`); the presentation builds the wipers and feeds the shader from it.
- `test_wipers.gd` joins the suite to rerun.

## Remaining approved order (each step needs its own approval)

1. **Low and high beams on L.** The author: "when L is pressed once low beam should turn
   on, when pressed twice high beam, when thrice lights off." `headlights_on` keeps its
   meaning (any beam on), so the dimming, `LIGHTS` text and lamps still read it. The
   `CLAUDE.md` protection wording and the tests that press L change with this step, and
   are shown to the author first.
2. **Moon roof:** glass over the front seats, with the mouse look-up limit raised from 29°
   to about 60°. Needs Blender to open the roof.

## Unverified for step 2

- The author's own look in motion, on their display: the blur trail, the ridge, the dump
  and the refill are clearest moving, and the captures are 1280×800.
- The wipers on the fast setting, and turned off mid-stroke.

## Files changed in Run 16, step 1

- `game/features/environments/industrial_loop/industrial_loop.gd`:
  - new constants `DEPOT_YARD`, `DRIVEWAY`, `YARD_HEIGHT`, `YARD_GAP` and `DRIVEWAY_RAMP`;
  - new `_depot_ground()`, `_road_edge()` and `_edge_at()`; the two yard boxes are gone.
- `game/tests/test_ghat_road.gd`: the check "The depot yard stops at the road's edge" and
  its helper `_beyond_asphalt()`.
- **Docs:** `CHANGE-BRIEF.md`, the prompt log (#50) and the development log.

## Run 16 step 1 commands and real results

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | exit 0 (`logs/phase_1/run16/import.log`) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run16` | 64/64, 0 failures, 92/92, 12/12, 12/12, 30/30 ×3, 22/22, 30/30; art 0 failures (`logs/phase_1/run16/summary.txt`) |
| `test_ghat_road.gd` with the driveway pushed 3 m onto the road | 29/30, exit 1 (`logs/phase_1/run16/mutation_depot_yard/`) |
| a scratch still script at the author's spot (windowed, about 20 s) | `evidence/phase_1/depot/run16/depot_road_after.png`; the road is continuous |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit".

## What the next run may rely on

- `IndustrialLoop/DepotYard` is the depot's ground: one indexed mesh, visual only. The van
  drives on the levelled terrain and the road's own collision, as before.
- `_road_edge(extra)` gives the road's south edge at any offset beyond the asphalt, built
  the same way as `_road_strip()`.

## Approved order for the rest of Run 16, as it stood after step 1

1. **Wipers.** The author: "They look like sticks", "Water doesn't react". (Done in step 2.)
2. **Low and high beams on L.** The author: "when L is pressed once low beam should turn
   on, when pressed twice high beam, when thrice lights off." `headlights_on` keeps its
   meaning (any beam on), so the dimming, `LIGHTS` text and lamps still read it. The
   `CLAUDE.md` protection wording and the tests that press L change with this step, and
   are shown to the author first.
3. **Moon roof:** glass over the front seats, with the mouse look-up limit raised from 29°
   to about 60°. Needs Blender to open the roof.

## Unverified

- The depot driveway in a played drive: turning in, and the look at speed.

## Files changed in Run 15

- `game/features/environments/industrial_loop/ghat_road.gd` (rewritten):
  - `WAYPOINTS` (38), `_curve()`, `_resample()`, `_elevate()` and `_widen()`;
  - new `laybys` and `is_layby()`;
  - the interface is unchanged: `points`, `half_widths`, `sections`, `length`,
    `heading_at()`, `grade_at()` and `is_hairpin()`.
- `ghat_dressing.gd` (new, with its `.uid`):
  - `build()`;
  - the counts `guardrail_segments`, `wall_segments`, `delineator_count` and
    `mirror_count`, and `signs` (kind, position, road index);
  - the drop rule `DROP`, `DEEP_DROP`, `DROP_PROBE` and `RAIL_INSET`.
- `hill_ground.gdshader` (new, with its `.uid`), in the feature folder.
- `hill_terrain.gd`: the shape constants (`VALLEY_EDGE`, `PLATEAU_EDGE`, `PLATEAU`,
  `PASS_X`, `PEAKS`, `PEAK_WIDTH`), and the `lowest` road surface under the asphalt.
- `industrial_loop.gd`:
  - the constants `TERRAIN_AREA`, `PLAYABLE_AREA`, `LUMBER_YARD`, `VIEW_CLEARINGS`,
    `SKYLINE_*`, `GLOW_*`, `LANDSLIDE_AT`, `SIGN_SETBACK` and `TOWN_LAMPS`;
  - `dressing`, `_hill_material()`, `_direction_sign()`, `_lumber_yard()`,
    `_town_windows()` and `_town_glows()`;
  - Run 14's `_barriers()` and its constants are removed.
- `art/road_signs.png` (new, with its `.import`), made by `tools/make_road_signs.py` (new).
- `polyhaven/textures/rock_wall_02/` (2k) and `rustic_stone_wall/` (1k), new, with their
  `.import` files. `POLYHAVEN.md` and `tools/assets/forest_road_assets.json` list them.
- `game/features/missions/night_freight/first_drive.gd`: `TARGETS`, `HEADINGS`,
  `DIRECTIONS` and `START`.
- `game/app/first_drive.tscn`: the van starts at (560, 0.1, 130), facing west.
- `game/features/vehicles/freight_van/freight_van.gd`: `WIPER_PARK`, `WIPER_SWEEP` and
  `WIPER_CYCLES`.
- `van_presentation.gd`: `WIPER_PIVOTS` and `BLADE_FLIP`; the new wiper parts in
  `_windows_and_wipers()`, and the blade rock in `update_vehicle()`.
- `windshield_wipe_map.gd`: `PIVOTS`, `BLADE_INNER` and `BLADE_OUTER`.
- **Tests:**
  - `game/tests/test_ghat_road.gd`: 29 checks (was 22);
  - `tools/tests/first_drive_integration.gd`: the park check reads `WIPER_PARK`.
- `tools/captures/capture_ghat.gd`: the Run 15 shot list.
- **Docs:**
  - `CHANGE-BRIEF.md`, `docs/DESIGN_DECISIONS.md` (C24), `PERFORMANCE.md` and `SOURCES.md`;
  - the prompt log (#49), the development log and the captures README.

## Run 15 commands and real results

| Command | Result |
| --- | --- |
| `python3 -I tools/make_road_signs.py` | 16 cells written to `art/road_signs.png` |
| `python3 -I tools/assets/fetch_polyhaven.py tools/assets/forest_road_assets.json` | the two new texture sets fetched and MD5-checked; existing files skipped |
| `Godot --headless --editor --path game --import` | exit 0, no error lines (`logs/phase_1/run15/import.log`) |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run15` | 64/64, 0 failures, 92/92, 12/12, 12/12, 30/30 ×3, 22/22, 29/29; art 0 failures (`logs/phase_1/run15/summary.txt`) |
| `test_ghat_road.gd` with `WIPER_PARK` set back to −0.9 | 28/29, exit 1 (`logs/phase_1/run15/mutation_wiper_park/`) |
| `Godot --path game --resolution 1280x800 --script ../tools/captures/capture_ghat.gd -- evidence/phase_1/ghat/run15` (windowed) | 14 stills and one overview; 68–119 FPS; at most 0.05% pure white outside |
| `… measure_performance.gd -- evidence/phase_1/performance/run15_ghat` (windowed) | 74.9 FPS parked, 76.0 FPS driving |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The only
other "ERROR:" lines are the engine's "resources still in use at exit" (1–3 per log).

The climb sign's text was corrected ("3 MI" to "3/4 MI") after the capture. The import and
every suite were rerun after it; the results above are from that rerun.

## What the next run may rely on

- `IndustrialLoop.road` is still the one source for the road. `road.is_layby()` marks the
  viewpoint.
- `IndustrialLoop.dressing` exposes its counts and `signs` for tests.
- The drop rule lives in `ghat_dressing.gd`. `test_ghat_road.gd` reads the same constants,
  so a change to the rule changes both.
- `WIPER_PIVOTS` (presentation) and `WipeMap.PIVOTS` must match; a test checks it.
- The mission's `START` is the one start, recovery and restart pose.

## Backlog from the author (#48: "remember to implement all these")

- **A moon roof that shows the sky:** today the sunroof is a shut panel from step 2.
- **Low and high beams:** a new control, which the author asked for.
- **Windshield rain as convincing with the lights on as with them off.** Falling rain in
  the beams is a particle effect, which the plan keeps for Assignment 6, so ask first.
- **Everything realistic.** Known gaps:
  - two rear-view mirrors: the Honda's own, and the old code-built one just beyond the
    windshield, in the rain;
  - the bottoms of lit tree trunks near the van look pale in the low beams.
- **Run 16:** headlight and rain checks on the hill, and a full played lap. The view over
  the valley is measured: 118.8 FPS.

## Waiting on the author

- Commit approval for Runs 1–15.
- Verdicts on Run 15's own calls: the lumber-yard start and the landslide (C24).

## Unverified

- A full lap driven by a person: hairpin speeds, the barriers' feel, and whether the
  20 MPH plates suit the van.
- The wipers moving at both speeds in a played drive (the stills show mid-sweep and park).
- The blinking flashers and the town glows in motion.
- What the convex mirrors show at night.
- The far slopes beyond the trees' 280 m drawing range, seen from the summit.

## Files changed in Run 14

- `game/features/environments/industrial_loop/ghat_road.gd` (new): the road's 31 pieces,
  `points` (every 2 m), `half_widths`, `sections`, `heading_at()`, `grade_at()` and
  `is_hairpin()`.
- `hill_terrain.gd` (new):
  - `build()`, `height_at()` and `road_clearance()`, the distance beyond the verge;
  - the hillside follows the road within 20 m;
  - shoulders, cuts and fills, levelled plots, tiles and a scaled `HeightMapShape3D`.
- `industrial_loop.gd`:
  - `road`, `terrain` and `playable_area`;
  - `_road_strip()` with real normals, `_barriers()` and `_flat_plots()`;
  - moved buildings and signs, and invisible boundary walls.
- `roadside_forest.gd` and `forest_floor.gd`: they take the terrain; heights, clearance,
  density and counts.
- `game/features/missions/night_freight/first_drive.gd`: `TARGETS`, `HEADINGS` and
  `DIRECTIONS`.
- `game/app/first_drive.gd`: `world`; it gives the map the road; `playable_area` bounds.
- `freight_van.gd`: `slope_pull()`.
- `van_presentation.gd`: `_follow_ground()`, and the mirror cameras follow the tilted body.
- `navigation_display.gd`: draws the real road.
- **Tests:**
  - `game/tests/test_ghat_road.gd` (new);
  - `test_materials.gd`: the window measured in the cab's frame.
- `tools/captures/capture_ghat.gd` (new).
- **Docs:**
  - `docs/DESIGN_DECISIONS.md` (C23) and `CHANGE-BRIEF.md`;
  - `PERFORMANCE.md`, the prompt log (#46–#48) and the development log.

## Run 14 commands and real results

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | exit 0 |
| every suite under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run14` | 64/64, 0 failures, 92/92, 12/12, 12/12, 30/30 ×3, 22/22, 22/22; art 0 failures |
| `test_ghat_road.gd` with slope gravity removed, or with no barriers | 21/22, exit 1 each (`logs/phase_1/run14/mutation_*`) |
| `capture_ghat.gd -- evidence/phase_1/ghat/run14` (windowed) | stills and the frame rate on the hill: 69–84 FPS |
| `measure_performance.gd -- evidence/phase_1/performance/run14_ghat` (windowed) | 79.4 FPS parked, 78.2 FPS driving |

## What the next run may rely on

- `IndustrialLoop.road` is the one source for the road. Every system reads it: the hill,
  the forest, the barriers, the map and the test.
- `IndustrialLoop.terrain.height_at(x, z)` gives the ground height anywhere, and
  `road_clearance(x, z)` the distance beyond the road's verge, capped at 20 m.
- The checkpoints are constants in the mission script. `test_ghat_road.gd` checks that
  they sit on the road.

## Unverified

- A full lap driven by a person: hairpins at real speeds, and the barriers' feel.
- The far slopes beyond the trees' 280 m drawing range, seen from the summit at night.

## Files changed in Run 13

- `game/features/vehicles/freight_van/art/cockpit/cockpit_front.gltf` and `.bin`,
  re-exported. Only two parts moved: `Cockpit_SteeringColumn_FrontL` (−5 cm in x) and
  `Cockpit_Screen_Cluster` (−3.5 cm). The textures are unchanged.
- `van_presentation.gd`: `WHEEL_HUB` x −0.57 and `CLUSTER_SCREEN` x −0.5563.
- `game/tests/test_cockpit.gd`: the expected hub position.
- `CHANGE-BRIEF.md` and `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` (#46, #47).

## Run 13 commands and real results

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | exit 0; `cockpit_front.gltf` reimported |
| every suite listed under "Test suite to rerun", with `LOG_DIR=logs/phase_1/run13` | 64/64, 0 failures, 92/92, 12/12, 12/12, 30/30 ×3, 22/22; art 0 failures |
| `capture_cockpit.gd -- evidence/phase_1/cockpit/run13` (windowed) | 13 stills |

The re-export pipeline: Blender export (GLTF_SEPARATE, `textures/`, no tangents), then
`python3 -I postprocess.py <export> <final>` from the agent's scratch folder
(`cockpit_fit/hookup/`). Then copy only the changed `.gltf` and `.bin`.

## Next

The ghat road (#47: "real ghats i want"). It waits for the author's approval of the design.

## Files changed in Run 12

- **New art,** `game/features/vehicles/freight_van/art/cockpit/`:
  - `cockpit_front.gltf`, `cockpit_back.gltf`, `cockpit_roof.gltf` and `cockpit_wheel.gltf`,
    each with its `.bin`;
  - `textures/` (27 files, `configure_imports.py` settings);
  - `cockpit_shadow.glb` and `cockpit_wheel_shadow.glb`;
  - `ATTRIBUTION.md`;
  - the `.import` files.

  The wheel file is in its hub's frame, so it spins about its local Z axis.
- `game/features/vehicles/freight_van/van_presentation.gd`:
  - `COCKPIT_*`, `WHEEL_*`, `SCREEN_GAP`, `CLUSTER_*`, `MAP_*` and `MIRROR_SCREEN*`
    constants;
  - `_cockpit_part()`, `_shadow_stand_in()` and `_dash_screen()`;
  - the wheel's steering sign is fixed, and the door-mirror arms are shorter;
  - `CABIN_ART` and `STEERING_ART` are removed (the files stay).
- `game/features/vehicles/freight_van/cockpit_screen.gdshader` (new, with its `.uid`): a
  box-filtered, unshaded screen.
- **Tests:**
  - `game/tests/test_cockpit.gd` (new, with its `.uid`, 22 checks);
  - `tools/tests/check_first_drive_art.py`: a new cockpit section, the written exception.
- `tools/captures/capture_cockpit.gd` (new).
- **Docs:**
  - `SOURCES.md` (Alex Murias, CC BY 4.0), `CHANGE-BRIEF.md` and `PERFORMANCE.md`;
  - `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` (#45).

## Run 12 commands and real results

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` (then `python3 -I tools/assets/configure_imports.py game/features/vehicles/freight_van/art/cockpit`, then the import again) | exit 0; 27 textures VRAM-compressed with mipmaps, 9 as normal maps |
| `LOG_DIR=logs/phase_1/run12 scripts/run-test.sh first_drive_regression.gd 60` | 64/64, exit 0 |
| `… first_drive_integration.gd 60` | 0 failures, exit 0 |
| `… test_materials.gd 60` | 92/92, exit 0 |
| `… test_headlights.gd 60` | 12/12, exit 0 |
| `… test_rain_physics.gd 60` | 12/12, exit 0 |
| `… test_night_dimming.gd` 30 / 60 / 144 | 30/30 each, exit 0 |
| `… test_cockpit.gd 60` | 22/22, exit 0; with the old steering sign it fails 20/22, exit 1 (`logs/phase_1/run12/mutation/`) |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures; cockpit 847,364 triangles, stand-ins 31,533 |
| `Godot --path game --script ../tools/captures/capture_cockpit.gd -- evidence/phase_1/cockpit/run12` (windowed) | 13 stills; wheel ±2.20 rad; reverse and lights-off shots |
| `measure_performance.gd`, A/B/A/B against a throwaway Run 11 copy (windowed) | parked 71.1 / 69.0 / 71.0 / 68.9 FPS, driving 68.1 / 65.2 / 68.0 / 65.0 FPS |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. The engine's
"resources still in use at exit" lines are the same counts as at the start of the run.

## What the next run may rely on

- The cockpit is rebuilt in Blender by the scripts in the agent's scratch folder
  (`cockpit_fit/`), with the `.blend` copies (365 MB, so not in Git). The repository holds
  only the exported files. Re-exporting needs the same glTF settings (separate files,
  `textures/` folder, no tangents) and then the texture rename (`cockpit_<material>_<map>`).
- `test_cockpit.gd` locates screens by the viewport texture they show, so moving a screen
  keeps the test valid as long as it stays on its Honda screen.
- The cluster's own image and its night dimming are untouched, so the Assignment 5 cluster
  checks still read the same viewport.

## Unverified

- The author's own drive with the new cockpit (look, wheel feel, readability of the small
  cluster).
- From the driver's seat, about half of the right mirror screen is hidden behind the
  centre-screen housing.
- `CLAUDE.md` still says the cluster shows on "a QuadMesh with an unshaded
  StandardMaterial3D". It is now `cockpit_screen.gdshader` on the Honda driver display;
  the line waits for the author's OK to change.
- P9 (the 10-minute drive on a warm Mac).

## Files changed in Run 11

- `game/features/vehicles/freight_van/rain_drops.gdshaderinc`: `slip()` and `sky_view()`;
  `by_bin()` weights 45/30/17/8; `physical_layer()` with per-column pace and stick-slip.
- `windshield.gdshader`:
  - `runner()` events in 6 cm lanes, two phases, both directions;
  - the swept `track` that clears resting drops;
  - a `settled` layer, larger small drops, and the `sky_glow` uniform;
  - `runner_down` and `runner_up` replace `runner_travel`.
- `side_window_rain.gdshader`: uses `sky_view()`; `drop_radii` defaults are 1.6–3.8 mm.
- `rain_physics.gd`: `RADII` (1.6, 2.2, 3.0, 3.8) mm; `runner_down` and `runner_up`.
- `van_presentation.gd`: sends `drop_radii` (from `RainPhysics.RADII`), `runner_down` and
  `runner_up`.
- **Tests:** `test_materials.gd` (rain uniforms, runner counters);
  `test_rain_physics.gd` (12 checks).
- **Tools:** `tools/captures/capture_windshield_sequence.gd` (new): wipers off, then six
  frames 0.45 s apart.

## Run 11 results

- **Performance:** parked 71.1 FPS, driving 68.0 FPS.
- **Tests:** 64/64, 0 failures, 92/92, 12/12, 12/12, 30/30 ×3, art 0 failures.
- **Evidence:** `evidence/phase_1/rain/run11_runners/` (six frames and two debug frames).

## Files changed in Run 10

- `game/features/environments/industrial_loop/conifer_builder.gd`:
  - `MATURE_CROWN`, and a `crown` argument on `build()`;
  - a young-tree branch (under 6 m) in `trunk_radius()`, the stem length, whorl spacing,
    branch count, branch angle and top card.
  - Mature trees are unchanged.
- `roadside_forest.gd`: `SAPLINGS`, `SAPLING_*`, `EDGE_DEPTH`, `EDGE_BOOST`,
  `YOUNG_BARK_SHADE`, `_build_saplings()`, `_mark_edge()` and `_is_edge()`, and
  `sapling_count`. The blocked bitmap now uses value 2 for the road-edge band.
- `forest_floor.gd`: two clumped deep props and `PATCH_SEED`.
- `tools/captures/capture_forest_road.gd`: reports `saplings=`.
- `PERFORMANCE.md`: the Run 10 table.

## Run 10 results

- **Performance:** parked 71.7 FPS, driving 68.6 FPS (`PERFORMANCE.md`).
- **Forest:** 6,549 trees, 1,369 young firs and 14,430 ground props. The road reads 98.4
  with the lights on and 12.0 with them off.
- **Tests:** all suites pass (64/64, 0 failures, 92/92, 12/12, 11/11, 30/30 ×3, art 0
  failures).

## Next

The cockpit rebuild in Blender (C20). The author needs to commit the Sketchfab key in the
Blender panel by pressing Enter.

## Files changed in Run 9

- `game/features/environments/industrial_loop/roadside_forest.gd`: `NEAR_RANGE` 60;
  `SHADOW_RANGE` 50; `_multimesh()` and `_add_instance()`, with an explicit shadow
  setting.
- `forest_floor.gd`: `SHADOW_RANGE` 30, 24 m chunks, and `_instance()`.
- `industrial_loop.gd`: the moon's shadow reaches 40 m, orthogonal (one cascade).
- `game/features/vehicles/freight_van/van_presentation.gd`: `MIRROR_UPDATES_PER_SECOND`,
  `MIRROR_DISTANCE` and `MIRROR_LOD_THRESHOLD`; mirrors take turns.
- `game/project.godot`: `scaling_3d/mode.macos=4` and `scaling_3d/scale.macos=0.75`.
- `tools/captures/measure_performance.gd` (new); `PERFORMANCE.md` (new).
- `CLAUDE.md`: the `project.godot` rule notes the author's MetalFX approval.

## Run 9 results

- **Performance:** parked 73.4 FPS, driving 70.8 FPS (median 12.2 ms, slowest 5% 18.8 ms).
  The full table is in `PERFORMANCE.md`.
- **Tests:** suites as in Run 8; all pass (64/64, 0 failures, 92/92, 12/12, 11/11,
  30/30 ×3, art 0 failures).
- **Captures:** `evidence/phase_1/forest_road/perf_pass/`. The road reads 98.5 with the
  lights on and 12.1 with them off; white-out 0.00%.

## Next

The cockpit rebuild in Blender (C20). The Sketchfab Staria is imported as a local
reference only, and never committed.

## Files changed in Run 8

- `game/features/vehicles/freight_van/rain_physics.gd` (new, with its `.uid`):
  `drop_velocity()`, `film_velocity()` and `step()`.
- `rain_drops.gdshaderinc`: `physical_layer()`, `by_bin()`, and a `shape` argument on
  `drop_layer()`; `moving_layer()` removed.
- `windshield.gdshader`: uniforms `drop_radii`, `drop_travel`, `drop_speed`,
  `runner_radius`, `runner_travel`, `runner_speed` and `film_travel`; `water_flow` removed.
- `side_window_rain.gdshader`: uniforms `flow_dir`, `drop_radii`, `travel_x`, `travel_y`,
  `runner_radius`, `runner_travel` and `runner_speed`; `water_flow` removed.
- `van_presentation.gd`: `RainPhysics`, with two states (windshield and side windows)
  stepped each tick, and the constants `WINDSHIELD_RAKE`, `WINDSHIELD_AIR`, `SIDE_AIR` and
  `SIDE_AIR_DIRECTION`.
- **Tests:**
  - `game/tests/test_rain_physics.gd` (new, with its `.uid`).
  - `test_materials.gd`: rain uniforms `drop_radii` and `runner_travel`; the climb/slide
    check reads `runner_travel`.
- **Docs:**
  - `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` (new);
  - `docs/DESIGN_DECISIONS.md` (C16–C19);
  - a link in `SOURCES.md`;
  - `CHANGE-BRIEF.md` and the development log.

## Test suite to rerun

```sh
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh first_drive_regression.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh first_drive_integration.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_materials.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_headlights.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_rain_physics.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_night_dimming.gd 30   # also 60 and 144
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_cockpit.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_ghat_road.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_wipers.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_on_foot.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_oncoming_van.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_collision.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_crossing.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_maya_call.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_hit_speeds.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_dash_screen.gd 60
LOG_DIR=logs/phase_1/<run> scripts/run-test.sh test_save_rules.gd 60
python3 tools/tests/check_first_drive_art.py
```

Run 8 results: 64/64, 0 failures, 92/92, 12/12, 11/11, 30/30 ×3, and art 0 failures. No
log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. Read each
RESULT line: the wrapper exits 0 even when a test file is missing.

## Waiting on the author

- **Blender:** quit fully (Cmd+Q) and reopen, so the protocol 15 add-on loads. Then Start
  MCP Server, and switch on Sketchfab with the token. After that, Claude Code imports
  cockpit A (Sketchfab `d499b10731194ae0b122a76e099eb2b5`) and renders its interior.
- **Visual verdict:** on the physically sized drops (`evidence/phase_1/rain/run8_*`).

## Files changed in Run 7

- `game/features/vehicles/freight_van/rain_drops.gdshaderinc`: `moving_layer()`.
- `windshield.gdshader`: rewritten around `water_flow`, with diverging flow, sliding and
  streaming drop layers, runners that turn upward, and the sheet moving with the flow.
- `side_window_rain.gdshader`: `water_flow`, sliding drops, and a flow that goes backward
  and slightly up at speed.
- `van_presentation.gd`: `WINDSHIELD_LIFT` (8–17 m/s) and `SIDE_WIND` (3–15 m/s). It adds up
  `_windshield_flow` (−0.1 to +0.45 m/s) and `_side_flow` (0.1 to 0.9 m/s) each tick.
- `game/tests/test_materials.gd`: `water_flow` in `RAIN_UNIFORMS`, plus the up-at-speed
  check (90 checks in total).
- `tools/captures/capture_rain_speed.gd` (new).

## Run 7 commands and real results

| Command | Result |
| --- | --- |
| `LOG_DIR=logs/phase_1/run7 scripts/run-test.sh first_drive_regression.gd 60` | 64/64, exit 0 |
| `… first_drive_integration.gd 60` | 0 failures, exit 0 |
| `… test_materials.gd 60` | 90/90, exit 0; water +0.225 m at 65 km/h, −0.050 m parked (0.5 s each) |
| `… test_headlights.gd 60` | 12/12, exit 0 |
| `… test_night_dimming.gd` 30 / 60 / 144 | 30/30 each, exit 0 |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures |
| `Godot --path game --script ../tools/captures/capture_rain_speed.gd -- evidence/phase_1/rain/run7_speed` (windowed) | shots at 30.2, 45.4, 60.1 and 62.4 km/h; side window at 66.3 km/h; no "SHADER ERROR" |

The first `test_materials.gd` attempt hit a SCRIPT ERROR: it read `water_flow` before any
tick had set it. The test now runs one zero-length update first.

## Waiting on the author

- **Cockpit A (Hyundai Staria):** the licence risk was reported (see the development log),
  so the author must confirm before anything is downloaded.
- **Downloading needs one of two routes:**
  - the Blender add-on updated (`uvx mcp-for-blender install-addon`), with Sketchfab
    switched on and the token entered;
  - or a manual download from the model page into a folder the author names.

## Files changed in Run 6

- **Rain:**
  - `game/features/vehicles/freight_van/windshield_wipe_map.gd`: `REWET_SECONDS` 1.0, and
    faster with speed.
  - `windshield.gdshader`: a `fine` drop layer, denser medium and large drops, `rain` 1.0,
    and the water sheet.
  - `rain_drops.gdshaderinc`: `noise()`, and `wet_glass()` takes a `sheet` offset.
  - `side_window_rain.gdshader`: passes no sheet.
  - `van_presentation.gd`: `_water` starts at and settles to 0.6 with the wipers on.
- **Trees:**
  - `tools/make_conifer_cards.py`: rewritten to build both cards from the fir scan.
  - `art/conifer/conifer_branch_*` regenerated; `conifer_deadwood_diff.png` and
    `conifer_deadwood_nor_gl.png` are new, with `.import` files set by
    `tools/assets/configure_imports.py`.
  - `conifer_builder.gd`: `_crown_start()`, `build_deadwood()` and `_add_deadwood()`. Live
    crowns are unchanged.
  - `roadside_forest.gd`: a deadwood material and a 40 m deadwood layer without shadows.
- **Assets:**
  - `tools/assets/fetch_polyhaven.py`: a "maps" kind.
  - `tools/assets/conifer_scan_assets.json` (new).
  - `source_assets/polyhaven/` (new): three 2k JPEG maps, 3.6 MB, with `POLYHAVEN.md`.
- **Docs:** `SOURCES.md`, `CHANGE-BRIEF.md`, the development log and the captures README.

## Run 6 commands and real results

| Command | Result |
| --- | --- |
| `python3 -I tools/assets/fetch_polyhaven.py tools/assets/conifer_scan_assets.json` | 3.55 MB, MD5-checked |
| `python3 -I tools/make_conifer_cards.py` | branch: 7 sprays, coverage 0.244, mean colour (38, 49, 24); deadwood: coverage 0.068 |
| `Godot --headless --editor --path game --import` | exit 0 |
| `LOG_DIR=logs/phase_1/run6 scripts/run-test.sh first_drive_regression.gd 60` | 64/64, exit 0 |
| `… first_drive_integration.gd 60` | 0 failures, exit 0 |
| `… test_materials.gd 60` | 87/87, exit 0 |
| `… test_headlights.gd 60` | 12/12, exit 0 |
| `… test_night_dimming.gd` 30 / 60 / 144 | 30/30 each, exit 0 |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures |
| `capture_forest_road.gd -- evidence/phase_1/forest_road/run6_final` (windowed) | road on 97.6, off 11.3 (8.67×); white-out 0.01%; 6,549 trees |
| `capture_rain.gd -- evidence/phase_1/rain/run6_final` (windowed) | no "SHADER ERROR" |

Frame rate, measured with a scratch script at 1280×800 (vsync off, parked, driver's view,
6 s after a 4 s warm-up):

| Hidden | FPS | Frame time |
| --- | --- | --- |
| nothing | 20.7 | 48.4 ms |
| `RoadsideForest` | 116.6 | 8.6 ms |
| `ForestFloor` | 30.0 | 33.4 ms |
| both | 203.6 | 4.9 ms |

## What the next run may rely on

- `Conifer.build()` produces the same live crowns as before.
  `Conifer.build_deadwood(height, seed, material)` builds only the dead branches.
- Card textures can be regenerated at any time with the two commands above.
- The author has not picked a cockpit yet. The options are in the final message of Run 6:
  Sketchfab `d499b10731194ae0b122a76e099eb2b5` (Staria),
  `52f919aedaa1497a9c0395ec0ac63af1` (Transit) and `814cf3f8cfd64594b1c4f96e873c3cef`
  (Honda e).

## Run 6 is unverified for

- the rain in a long windowed drive, and how the ripple feels in motion;
- the dead branches' visibility-range fade at 40 m while driving;
- the forest frame rate in motion (the parked view already misses P9 by a wide margin).

## Files changed in Run 5

- `game/features/vehicles/freight_van/rain_drops.gdshaderinc` (new, with its `.uid`): the
  drop layers (`drop_layer`, `strongest`) and the wet-glass shading (`wet_glass`), moved
  out of `windshield.gdshader` unchanged. A shader that includes it must declare `rain`
  and `scene_color` first.
- `windshield.gdshader`: includes the shared file. Same maths, same look.
- `side_window_rain.gdshader`: rewritten on the shared file. It is lit, with new uniforms
  `wetness` (0.75), `water_roughness` (0.22) and `sky_glow`; `rain` is 0.8.
- `van_presentation.gd`: the side-window rain layers sit 12 mm outside their glass, with
  `sorting_offset` -0.05.
- `game/tests/test_materials.gd`: 11 new checks (87 in total).

## Run 5 commands and real results

| Command | Result |
| --- | --- |
| `Godot --headless --editor --path game --import` | exit 0; created `rain_drops.gdshaderinc.uid` |
| `LOG_DIR=logs/phase_1/run5 scripts/run-test.sh first_drive_regression.gd 60` | 64/64, exit 0 |
| `… first_drive_integration.gd 60` | 0 failures, exit 0 |
| `… test_materials.gd 60` | 87/87, exit 0. With the rain moved back inside the glass: 86/87, exit 1 (`logs/phase_1/run5/mutation/`) |
| `… test_headlights.gd 60` | 12/12, exit 0 |
| `… test_night_dimming.gd` 30 / 60 / 144 | 30/30 each, exit 0 |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures |
| `Godot --path game --script ../tools/captures/capture_side_window_rain.gd -- <folder>` (windowed) | `evidence/phase_1/side_window_rain/pass3` to `pass6`; no "SHADER ERROR" |
| `Godot --path game --script ../tools/captures/capture_rain.gd -- evidence/phase_1/rain/run5` (windowed) | windshield drops render as before; no "SHADER ERROR" |

`scripts/run-test.sh` exits 0 when the test file is not found, so read the RESULT line,
not only the exit code.

Run 5 is unverified for: the passenger window (same shader, not captured); drops
sparkling as the van passes lamps; and the frame-time cost of the lit side-window drops.

## Files changed in Run 2

- **Headlights:**
  - `game/features/vehicles/freight_van/van_presentation.gd`: `_mark_layer` now marks only
    meshes, so the lights stay visible to the driving camera. Low beams use energy 560,
    falloff 1.0, aim 2° down, a 35° half-angle, shadows on both lamps, and the pattern.
  - `art/low_beam_pattern.png`, made by `tools/make_low_beam_pattern.py`.
- **World:** `game/features/environments/industrial_loop/industrial_loop.gd`:
  - the road is 4.5 m wide (half-width 2.25) with gravel edges (3.4);
  - the centre dashes, roadside lamps and cone trees are gone;
  - building and prop footprints become clearings that the forest avoids;
  - moon 0.2, ambient 0.08, SSR on, AgX at exposure 1.3, fog `1f2b34` at 0.0045;
  - the sign reads "ONE LANE ROAD".
- **Road shader:** `wet_asphalt.gdshader` gains optional inputs (`aggregate_arm`,
  `arm_roughness`, `damp_gloss`, `texture_scale`, `crack_amount`). Their defaults keep
  the depot yard unchanged.
- **Forest:**
  - `roadside_forest.gd`: jittered placement, 48 m tiles with a near version (up to 90 m)
    and a far version (90–280 m), and trunk colliders inside the barriers;
  - `conifer_builder.gd`: trunk plus crossed branch cards;
  - `conifer_needles.gdshader`: alpha cut-out, wind sway, light through needles;
  - `art/conifer/`, made by `tools/make_conifer_cards.py`.
- **Textures:** `polyhaven/`, four CC0 sets fetched with
  `tools/assets/forest_road_assets.json`; `POLYHAVEN.md` lists checksums and authors.
- **Mission:** `game/features/missions/night_freight/first_drive.gd` and
  `game/app/first_drive.tscn`: start, checkpoints and recovery moved to the lane's centre
  line, and "Keep right." dropped.
- **Tools:**
  - `tools/assets/configure_imports.py` also handles `.png` files;
  - `tools/captures/capture_forest_road.gd` blocks real mouse and keys and measures
    projected road pixels.
- **Tests:** new `game/tests/test_headlights.gd`.
- **Documents:**
  - `CLAUDE.md`: scope;
  - `CHANGE-BRIEF.md`: revision;
  - `SOURCES.md`: credits;
  - the captures README and the development log.

## Commands and real results

Godot 4.7.2, macOS, Forward+. Logs are in `logs/phase_1/run2_final/`.

| Command | Result |
| --- | --- |
| `LOG_DIR=… scripts/run-test.sh first_drive_regression.gd 60` | 64/64, exit 0 |
| `… first_drive_integration.gd 60` | 0 failures, exit 0 |
| `… test_materials.gd 60` | 76/76, exit 0 |
| `… test_headlights.gd 60` | 12/12, exit 0. It was 7/12 before the fix, and 10/12 with the fix undone |
| `… test_night_dimming.gd` 30 / 60 / 144 | 30/30 each, exit 0 |
| `python3 tools/tests/check_first_drive_art.py` | 0 failures |
| `Godot --path game --script ../tools/captures/capture_forest_road.gd -- <folder>` (windowed) | 6,549 trees and 3,422 colliders. The road reads 62.6 with the lights on and 16.9 with them off (3.71×); white-out 0.00% |

No log has a "SCRIPT ERROR", "SHADER ERROR" or "Failed loading resource" line. Each still
has the engine's "resources still in use at exit" line, as at the Assignment 5 baseline.

## What the next run may rely on

- The forest is generated at start-up from a fixed seed. `IndustrialLoop.forest` exposes
  `tree_count` and `collider_count`.
- The branch cards can be swapped for baked ones by replacing the two files in
  `art/conifer/`. The tree builder does not change.

## Unverified

- Scan-quality tree cards: Blender was not connected ("Could not connect to Blender").
- The rain in motion at different speeds, which needs a windowed drive.

- Frame rate in a played, windowed drive on the M4 (P9). The forest adds about 6,500
  instanced trees.
- The look when driving: wind sway, LOD switching at 90 m, and collisions with trunks.
- The author's verdict on the forest road stills, and on the window fog under Forward+.

## 2026-11-22 — Assignment 7 finished while the author was away (#405-#406; Claude Code)

- **Asked:** #405, finish the shock, then Step 7, all four clips submitted; #406, the Brutalist
  film, every requirement, decide realistically, commit ("i am going away for sometime").
  Taken as: finish and commit on `develop`. Not taken as leave to push, tag, upload or submit, or
  to write the author's observations, verdicts or FRICTIONAL notes.
- **Done, in commit order:**
  - `bf69b24` the shock remade: 105 frames, hands by IK on the wheel's rim, seated at a bent-arm
    reach, the shot widened.
  - `107af78` Step 7 strip r0 and Claude Code's reading (`TUNING.md`).
  - `8be9bdb` the reload read-back (now on the mocap clip) and edges.
  - `8f618ee` r1: the cut 53 → 62 (Claude Code's decision, prediction written first);
    `c486789` strip r1 and the comparison; `2f91bc5` PIN2 re-pinned, as predicted.
  - `516c7f2` every earlier suite after r1.
  - `1379953`, `31cfa00`, `a692249`, `e8ea889`: TEST-REPORT, the brief's revision, SOURCES,
    README, SUBMISSION, FRICTIONAL.
  - `1e7765e` the film's capture scripts; `92f7810` the film; `1ae4e90` the `.uid` sidecars.
- **Tests, run through `scripts/run-test.sh` at 60 fps, real results:**
  - shock: read-back 9/9, state 3/3 (with the hold off, the grip check fails at 0.137 m), PIN4 3/3;
  - reload: read-back 12/12, edges 21/21 (17/22 first, a test fault), pins 3/3, hangar 9/9;
  - the pair after r1: rig read-back 14/14, states 8/8, edges 48/48, pins 3/3 (PIN2 failed as
    predicted before its re-pin); ring read-back 15/15, structure 13/13;
  - every earlier suite: 81/81 exit 0, no SCRIPT or SHADER ERROR, art check 0 failures
    (`logs/animation/final_suites`).
- **The film:** `youtube/claude-liam-blackridge-animation-gamedev/`.
  - `./art godot-gamedev --check`: PASS. GATE T: PASS. Gate V: 0 BLOCKER, 0 MAJOR.
  - Three frame-level QC passes (`_qc/VISUAL-QC.md`).
  - Master: `exports/landscape/Blackridge-Frame-by-Frame-4K.mp4`, 3840×2160, 439.9 s, SHA-256
    `f2626893f942e25f58a3282c8ec3a324fab406a83a117a2af190c799ccb51040`. Not in Git.
  - Open it with `open "/Users/narasimhareddyvalam/Desktop/Blackridge_No_Way_Back/youtube/claude-liam-blackridge-animation-gamedev/exports/landscape/Blackridge-Frame-by-Frame-4K.mp4"`.
- **The next run may rely on:**
  - `game/` unchanged since `1e7765e`, the film's revision;
  - every count above recorded in `TEST-REPORT.md`.
- **Open, the author's:**
  1. Watch the film; upload it to OneDrive; put the link in `README.md` and `SUBMISSION.md`.
  2. Play EnterVan at normal speed and at `--time-scale 0.25`: the verdict on r1 (keep, revert,
     revise). The handout's observation-driven revision must come from what you see
     (`TUNING.md`).
  3. The human checks (`TEST-REPORT.md`, "HUMAN CHECKS"): the ring's seam over five wraps, the
     ring on the dash at night, the phases reading in play, the reload and the shock in play.
  4. Your CLAUDE.md corrections (for example `rifle_carry.gd` and `push_gait.gd` as the driver's
     helpers; the importer key and the ring's process mode now confirmed), committed apart from
     the agent's draft.
  5. Your own notes in `FRICTIONAL.md`; check `SUBMISSION.md`'s drafted summary.
  6. Decide on the four Poly Haven `.import` files the empty-cache import rewrites (uncommitted).
  7. Then the OK to push `develop`, open the PR to `main`, tag `a7`, run the fresh-clone check,
     and submit the ZIP on Canvas.
- **Unverified:**
  - the motion reading and the seam: no headless run shows them;
  - how the film plays on another screen or after OneDrive re-encodes it;
  - the foot lift at clip 53 in r1, which this camera cannot show.

## 2026-11-22 — Assignment 7 submitted (#405-#434)

- **Submitted on Canvas by the author (#434):** the source ZIP
  `blackridge-no-way-back-a7-fb6aa82.zip`, a `git archive` of tag `a7` (3.0 GB, 22,062 files, no
  video, no `.godot` cache), with `SUBMISSION.md` and the note from `~/Desktop/A7-submission/`.
- **Tag `a7`:** `fb6aa82` on `develop`, pushed. PR #2 merged `develop` into `main` (`d6202ca`); its
  `game/` is identical to `a7`.
- **The film:** `Blackridge-Frame-by-Frame-4K.mp4`, SHA-256
  `9dbfd495e2411014449f8642ac4cce2134889a2a9aea42b0ecb168d4fa3d4ed4`, 442.8 s, on OneDrive.
  - The direct video link is in the submitted `SUBMISSION.md` and the note.
  - The repository at `a7` links the OneDrive folder that holds the same file.
- **Since the last entry:**
  - the author's look recorded (#417);
  - the three gaps fixed: the two clocks, Claude against the author, the EnterVan preview scene;
  - the film's three lines updated and re-exported;
  - the working tree cleaned (#409-#411): videos ignored, the rest committed, the 65 screenshots
    restored, six MP4s untracked before the first push (#414);
  - Claude Code's scratch and the Desktop ZIP deleted to free disk (#431).
- **Not done:** the handout's fresh-clone check of `a7`. The clone filled the disk and stopped
  (#428), and it was not redone. The same revision passed every suite locally (81/81, then the
  smoke check).
- **Open, the author's when they choose:**
  - the EnterVan improvement and its observation-driven revision (#417);
  - CLAUDE.md corrections and FRICTIONAL notes;
  - a VS Code window reload, to clear the three stale `a7-` repository entries.

## 2026-12-12 — Assignment 9's film built, and three debug-view fixes it found (Claude Code)

**Files changed:**
- **Game (each with a test that failed first):** `game/shared/ai/behaviour_tree/bt_node.gd` and
  both `teach/*/bt/bt_node.gd` (`reset()` keeps the last answer; `8fdba0a`);
  `game/features/ui/ai_debug/ai_debug_view.gd` (panels never cover each other, `105f199`; a
  stopped tree shows no answers, `849bcea`); tests `test_ai_stealth.gd` (9 checks),
  `test_ai_debug.gd` (4), `test_ai_combat.gd` (5).
- **Documents:** CHANGE-BRIEF.md (dated R16 revisions), `teach/DEBUGGING.md` entries 17-19,
  TEST-REPORT.md, README.md (film), SUBMISSION.md (Assignment 9's fields; the A7 one is at `a7`).
- **The film's reel:** `youtube/claude-liam-blackridge-ai-walkthrough/` (documents, sheet,
  `build/`, `capture/logs/`, `coverage.json`); capture player `tools/captures/film_ai_guards.gd`
  (longer holds after the hearing restart and the fight).
- **Toolkit checkout (`~/Desktop/brutalist.art`, not committed there):** `BehaviourTreeLesson.tsx`
  (sequence mode follows the Sequence's rule; heartbeat tree full size, its line in ink; list
  labels in ink).

**Commands and real results:**
- `LOG_DIR=logs/ai/step_down_rows scripts/run-test.sh <test>.gd 60 [timeout]` at `849bcea`:
  combat 5/5, structure 6/6, determinism 6/6, debug 4/4, stealth 9/9, pins 7/7, priority 2/2,
  escape 13/13, hangar 9/9. Earlier at `8fdba0a`: meter 8/8, escape route 1/1, ambush 5/5; teach
  solution 4/4 PASS, starter 4/4 FAIL on assertions (`logs/ai/step_reset_fix/`).
- Takes: `bash youtube/claude-liam-blackridge-ai-walkthrough/capture/scripts/run_captures.sh
  <scratch> m2 m2h m3 teach`: five 3840×2160 takes, every player RESULT ok.
- `./art godot-waikthrough --check <reel>`: PASS (13 features, 15 intervals, 5 captures).
- `./art final <reel> --height 2160 --fps 30 --out <reel>/exports/landscape`: GATE T PASS; Gate V
  (`runtime/qc/final_frame_check.py`) 66 frames, 0 BLOCKER, 0 MAJOR; loudness PASS −24.62 LUFS,
  −2.95 dBTP; sharpness PASS (median 475.6). Master 463.2 s, 171,505,333 bytes, SHA-256
  `8a13d27cb8dd2309e55d6877c61c277a7ea8700c14474dd5cfe037d8b5e9af9d` (not in Git).
- `bash logs/ai/final/run_suites.sh <scratch>` at `849bcea`: 2847/2847 in 106 runs, every exit 0;
  the only changes from `logs/ai/after/` (2844, `40c1af1`) are the three new checks;
  `python3 tools/tests/check_first_drive_art.py`: 0 failures.

**What the next run may rely on:**
- A node's `status` is its last answer and `last_tick` when it gave it; `reset()` changes neither.
- The debug view shows answers only while a guard's tree is ticked (two physics frames).
- The capture players and the takes' cut points (`build/segments.json`) are deterministic: the
  same guard ticks on every re-record.

**Unverified (open):**
- Whether the 16:9 capture crops the game's 16:10 (1280×800) canvas (objective text touches the
  bottom edge in every game take); needs a windowed probe.
- Everything a person must do: watch the film; play both missions with F3; the tutorial's prose;
  the tryout; the fresh-clone walkthrough; the FRICTIONAL notes; upload the film and add its
  link; push `develop`, tag `a9`, the zip, Canvas.

## 2026-12-12 — Assignment 9 built: the guards' behaviour tree and teach/ (Claude Code)

**Files changed:**
- **The tree core and meter:** `game/shared/ai/behaviour_tree/` (bt_node, selector, sequence,
  condition, action, wait) and `game/shared/ai/suspicion_meter.gd`.
- **The guards:** `game/features/characters/syndicate_man/armed_guard.gd` and
  `game/features/characters/patrol_guard/patrol_guard.gd`, both decided by the tree;
  `game/features/missions/the_wrong_cargo/escape.gd` reads the guards' meters.
- **The debug view:** `game/features/ui/ai_debug/ai_debug_view.gd`, built by
  `game/app/first_drive.gd`; `game/project.godot` gains `ai_debug` on F3.
- **Tests:** `game/tests/test_ai_{pins,meter,priority,stealth,combat,debug,determinism,structure}.gd`
  and `game/tests/cost_ai.gd`.
- **Tooling:** `scripts/run-test.sh` gains `GODOT_PROJECT`; `tools/teach/solve_up_to.sh`.
- **teach/:** `teach/` (starter, solution, README, LICENSE, DEBUGGING, a REPORT draft, a
  TUTORIAL scaffold with the author's prose still to write).
- **Documents:** CHANGE-BRIEF.md, CLAUDE.md, TEST-REPORT.md, README.md, SOURCES.md,
  FRICTIONAL.md, `.gitignore`.

**Commands and real results** (all from the repository root):
- `bash logs/ai/baseline/run_suites.sh <scratch>` at `f7565f2`: 2800/2800, every exit 0.
- `bash logs/ai/after/run_suites.sh <scratch>` at `40c1af1`: 2844/2844, every exit 0; every
  earlier count unchanged.
- `bash logs/ai/cost/run_cost.sh`: within the 0.1 ms budget in all three runs.
- `GODOT_PROJECT=teach/{solution,starter} scripts/run-test.sh check_{tree,meter,walk,priority}.gd 60`:
  solution all PASS, starter all FAIL on an assertion, with 0 script errors
  (`logs/ai/exercises/`).

**What the next run may rely on:**
- The pins (`test_ai_pins.gd`) hold the stand-ins' timing.
- The meter test runs at 60 and 30 physics ticks a second.
- The determinism test catches global random calls and a view that changes decisions.
- `teach/*/tests/` are identical in both projects. Keep them so.
- Never put an exercise's solution in `teach/starter/`.
- The Lily work waits in `stash@{0}` until `a9` is tagged.

**Unverified (human checks, all open):**
- the debug view in play;
- both missions in play;
- the author's walkthrough of the tutorial from a fresh clone;
- the tryout;
- the tutorial's prose;
- the film (its script first);
- the tag, the push and Canvas.
