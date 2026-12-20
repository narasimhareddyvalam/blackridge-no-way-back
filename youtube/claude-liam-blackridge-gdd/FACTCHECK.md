# FACTCHECK: Why Blackridge Is Made This Way

Every narrated claim and on-screen number, with the record it comes from. Checked by Claude Code on
2026-12-19/20 by reading each file or log at the lines named; every document was committed and
unchanged at `50d18a33` (HEAD) when read for the first render; the rows changed for the
second render were read at `a10` and after it. The game shown is the export's revision, `318b6eb7`;
`game/` is identical at `c2b4f3f1` (the final suite and P9) and `50d18a33` (the clean clone)
(`git diff --stat c2b4f3f1 50d18a33 -- game/` is empty). GDD.md's SHA-256 is
`fb0f87052e9efb87ae33ab1bd5c889148ebe0085d8f815cd44b13a04324f7af9`. Copies or exact excerpts of
the small records are in `evidence/` with their hashes (`gdd-evidence.json`).

**Check** column: *verified* (read at the source), *pending* (a human check not yet done;
none remains in the second render), *update at tag* (true now, changes when
`a10` is tagged), *corrected* (differs from SCRIPT.md, evidence wins).

## Claims, beat by beat

| Beat | Claim (spoken or on screen) | Source | Check |
| --- | --- | --- | --- |
| B00 | The prompt is a reconstruction; the work began from the author's story and design documents | GDD.md lines 11-12 (`docs/GAME_STORY.md`, `docs/GAME_DESIGN.md`); AGENTS.md | verified |
| B00 | Result lines: 95 numbered features with statuses; four missions and an ending on build 318b6eb7; 183 test runs, 3,264 checks; a macOS export | `evidence/gdd_status_counts.txt`; GDD.md line 165; `logs/a10/night/suite/SUMMARY.txt`; TEST-REPORT.md line 45 | verified |
| B01 | The GDD is kept true to the game: four missions and an ending | GDD.md line 165 ("Four connected missions, each with one engaging thread (C71), then the ending") | verified |
| B01 | Every row says how it was tested and what the author decided | GDD.md lines 16-26 (the labels; line 23: none pending since 2026-12-20) | verified |
| B01 | Banner: submitted build 318b6eb7 | TEST-REPORT.md line 46; SUBMISSION.md line 13; `git diff 318b6eb7 a10 -- game teach` empty | verified |
| G1A | Ethan hits a man on a rainy night road, believes nobody saw; someone did; the recording pulls him into a crime boss's jobs; four missions end with Lily, Maya's daughter, rescued | GDD.md lines 36-40 (§2), F5.3 line 83 | verified |
| G1A | The core loop (excerpt) | GDD.md lines 107-108, verbatim | verified |
| G1A | Goal card: Lily safe, Adrian stopped, Ethan facing what he did; one ending, by design | GDD.md lines 122-124 (§8) | verified |
| G1A | The playthrough bot reaches the title (not a playtest) | `logs/a10/night/playthrough/run.out` ("PLAYTHROUGH RESULT: reached the title screen"); TEST-REPORT.md line 44 | verified |
| G1B | Five pillars of 2026-10-19 and their statuses | GDD.md lines 42-48 | verified; corrected (SCRIPT.md's pillar wording is not the GDD's) |
| G1B | Cockpit driving tested (cockpit, wipers, mirrors, collision); the feel approved by the author | GDD.md line 45, verbatim; `test_cockpit` 25/25, `test_collision` 44/44 (final suite); TEST-REPORT.md lines 52-54 (the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, so mark everything as complete") | verified |
| G2A | 2026-10-28: the 2D horror game of Assignments 2-4 replaced; "I wanted to challenge myself by making a 3D first-person game" | FRICTIONAL.md lines 16-28 (quote: line 20); commit `7385eb8` (2026-10-28 20:19) | verified |
| G2A | The repository carries this game's name | GDD.md lines 30-32 (§1); README.md lines 186-189 | verified |
| G2A | Tags a5 to a9 exist, and a10 marks this submission | `git tag -l` (`evidence/tags.txt`) | verified |
| G2A | The layers by tag (excerpt) | GDD.md lines 244-246, verbatim | verified |
| G2B | The dashboard dims when the headlights come on; the windshield fogs (Assignment 5, hand-written) | `git show a5:CHANGE-BRIEF.md` lines 7-8; GDD.md A14.2 line 213 | verified |
| G2B | The dimming test passes at 30, 60 and 144 fps; `test_materials` 92/92 | `logs/a10/night/suite/SUMMARY.txt` (`test_night_dimming` 30/30 at each) | verified |
| G2B | The four particle effects: wiper flick, roof spill, lamp rain, exhaust; the eight particle suites pass | GDD.md A14.4 line 215; final suite (`test_wiper_flick_*`, `test_roof_spill_*`, `test_lamp_rain_*`, `test_exhaust_vapour_*`) | verified |
| G2B | The rain refined since a6 at the author's asks (#330, #354, C89) | `git log a6..HEAD -- game/effects/`: 9 commits (`evidence/effects_since_a6.txt`); C89 line 104 | verified; corrected (an earlier draft said "changed once") |
| G2C | A7 clips: the ring, getting in, the shock, the reload | GDD.md A14.5 line 216; the walkthrough SCRIPT.md's ANIMATION · A7 row; final suite (`test_animation_*`, `test_reload_*`, `test_shock_*`) | verified |
| G2C | The guards decide in three missions; F3 shows branch, meter and sight | CHANGE-BRIEF.md lines 32-34; README.md lines 40-41 | verified |
| G2C | The teaching projects ship beside the game | README.md line 215 (`teach/`) | verified |
| G2D | Four missions and an ending; checkpoint saves; the export | GDD.md lines 165-173, S16.3, S16.4 | verified |
| G2D | 97 sound effects generated by the author with ElevenLabs | TEST-REPORT.md line 71 (the author's notes); 40 + 57 (C85, DESIGN_DECISIONS.md line 100) | verified |
| G2D | Props built from published standards (FAA L-807, USCG 5x11, MUTCD) | GDD.md F4.6 line 74; C84 line 99 | verified |
| G2D | A play screen picked from drawn designs | C90 line 105 ("of the seven on the canvas, 'go with G'"), C91 line 106 | verified |
| G2D | Looks and sound approved by the author | GDD.md A14.8 line 219, A15.4 line 228 | verified |
| G3A | 95 numbered rows; 88 tested; 93 built and played by the author; 14 the author's decisions; 2 proposed (F9.16 the jump, F6.7 voices) | `build/count_status.py` on GDD.md (`evidence/gdd_status_counts.txt`) | verified |
| G3B | Status rule (excerpt) | GDD.md lines 25-26, verbatim | verified |
| G3B | F9.2 a real neutral (C92) and F10.6 the van's health (C88-C90), both 2026-12-19; tested | GDD.md lines 134, 161; C92 line 107; `test_neutral_gear` 7/7, `test_van_health` 5/5 | verified |
| G3B | No power-ups, by design | GDD.md line 152 (§10) | verified |
| G3B | F13.1 tested by the author's hand; F9.16 proposed, left out; F7.7 approved by the author | GDD.md lines 198, 148, 118 | verified |
| G4 | Four missions, one thread each; the story "disconnected after loading the palette" (the author's words) | DESIGN_DECISIONS.md C71 line 86; GDD.md lines 165, 281 | verified |
| G4 | The ending's order tested; the watcher never named | GDD.md F3.8 line 61, F5.7 line 87; `test_ending` 6/6, `test_poster_end` 3/3 | verified |
| G4 | Final wording F6.6 and pacing M6 approved by the author | GDD.md lines 102, 174 | verified |
| G4 | The rework (excerpt) | GDD.md lines 91-93, verbatim | verified |
| G5A | The tree written from scratch, fed by a suspicion meter, decides for every guard | CHANGE-BRIEF.md lines 24-25; GDD.md S16.2 line 236 (excerpt) | verified |
| G5A | Order is priority: Notice, Investigate, Patrol; armed men Attack, Alert, Chase, Patrol | CHANGE-BRIEF.md lines 26-28 | verified |
| G5A | Tests only read a guard's state, never set it; 60 fixed fps; the meter also at 30 | CHANGE-BRIEF.md lines 48-52 | verified |
| G5A | A guard's own step 0.0074 ms, as at a9 | `logs/a10/sounds2/cost/RUN.txt`; `logs/ai/cost/SUMMARY.txt`; PERFORMANCE.md lines 131-135 | verified (measured at `3580266`, see G10A) |
| G5B | A searching guard is no physics body | CHANGE-BRIEF.md line 98 (A1) | verified |
| G5B | 5 searches; inside the warehouse 634 ticks (10.6 s) | `logs/a10/audit/audit_guard_search_60fps.log` (AUDIT RESULT line) | verified |
| G5B | R8: walk only as far as his body can go, stop 0.1 m short (`604f100`, `d522923`) | CHANGE-BRIEF.md lines 119-125 | verified |
| G5B | After the fix 0 ticks; the new test red 2/3, then 3/3 | `logs/a10/audit/after_fix/audit_guard_search_60fps.log`; TEST-REPORT.md line 27 | verified |
| G5B | The author played against the guards and approved it | TEST-REPORT.md line 29; TEST-REPORT.md lines 52-54 (the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, so mark everything as complete") | verified |
| G6 | Five rules written before any save code: version first, newer never overwritten, whole file validated first, warn and stay playable, temporary file then rename | CHANGE-BRIEF.md lines 54-62; GDD.md lines 178-181 (excerpt); `301c250` (2026-11-03), `b4650fd` (2026-11-04) | verified |
| G6 | Tests: round trip, missing, corrupt, newer, unwritable; `test_save_rules` 29/29; touching the real save fails a run | final suite; TEST-REPORT.md lines 929-934, 948-958 | verified |
| G6 | HOME override verified on macOS, 2026-11-03 | CHANGE-BRIEF.md line 65; TEST-REPORT.md lines 919-925 | verified |
| G6 | Quit and relaunch by hand (F12.6) tested by the author and approved; the five rules are the safe-save best practice | GDD.md line 190; TEST-REPORT.md line 31; CLAUDE.md "Best practices" | verified |
| G7 | Keyboard alone: start, play, pause, quit; focus set when the title shows; at least 18 controls named; `test_menus` 20/20, `test_mouse_menus` 5/5; no screen reader tried | TEST-REPORT.md line 32; final suite | verified |
| G7 | The controls card names each key | GDD.md lines 128-129 (Settings, Controls; `test_menus`) | verified |
| G8 | A fresh clone of the tag a10 from GitHub; imports of game/ and both teach/ projects exit 0; git status empty; main scene 120 frames exit 0, 0 bad lines; run-all-tests exit 0; "ALL CHECKS: 0 not as they should be" | `logs/a10/clean_clone_a10/CLEAN_CLONE.txt` (2026-12-20 22:17-22:42 UTC; `evidence/CLEAN_CLONE_a10.txt`) | verified |
| G8 | 183 runs of 181 suites, 3,264 of 3,264 checks; names 2,965 files, assets 1,139, 0 failures; the four teach checks fail on the starter on assertions only | `logs/a10/clean_clone_a10/run_all.out` (`evidence/clean_clone_a10_run_all.out`) | verified |
| G8 | The clone is of the tag a10 at `2b3f35c4`; the commits after it change records and film notes only | CLEAN_CLONE.txt lines 1-3; `git diff 318b6eb7 a10 -- game teach` empty | verified |
| G9A | Target macOS, Forward+ on Metal, decided in Phase 1's brief; the switch from Compatibility (C12) came before the effects; every A5 suite and look check rerun | CHANGE-BRIEF.md lines 67-75; `f39cbf9` (2026-10-30); DESIGN_DECISIONS.md C12 line 27 | verified |
| G9A | The preset excludes tests/, experiments/, previews/, the benchmark; no credentials | `game/export_presets.cfg` line 11 (`exclude_filter`); `git ls-files game/.godot/export_credentials.cfg` empty | verified |
| G9A | Pack listing: 2,488 files, none from tests or development, no Markdown, Python or Blender files | `logs/a10/night/export/pack_listing.txt` (last line "2488 files"; 0 matches, `evidence/export_pack_listing_summary.txt`); TEST-REPORT.md line 45 | verified |
| G9A | P6 held | CHANGE-BRIEF.md line 94 | verified |
| G9B | Release export with the installed 4.7.2 templates: `Blackridge.zip`, 854.2 MB (854,205,565 bytes), SHA-256 `ad9fc79d8fa58c6514cc8e4da083e076aeef212a36834dc2fffabd655feedf72`; universal, ad-hoc signed, not notarized | `logs/a10/night/export/RUN.txt`; `shasum -a 256 builds/macos/Blackridge.zip` re-run 2026-12-20, same hash; TEST-REPORT.md line 34 (signing) | verified |
| G9B | The exported app ran 600 frames headless, exit 0, no script, shader or loading errors | TEST-REPORT.md line 45; `logs/a10/night/export/exported_app_headless_run.log` (only the dummy renderer's leak note) | verified |
| G9B | Claimed export-ready for macOS; the author played the exported build and approved it | SUBMISSION.md line 11; CHANGE-BRIEF.md lines 74-75; TEST-REPORT.md line 47 | verified |
| G9B | The author's play of the exported build: done, approved | TEST-REPORT.md line 47; SUBMISSION.md line 11 | verified |
| G10A | A guard's own step 0.0074 ms at `3580266`, as at a9 (0.0073, 0.0074, 0.0072) | `logs/a10/sounds2/cost/RUN.txt`; `logs/ai/cost/SUMMARY.txt` | verified |
| G10A | Per guard per frame, 3 men: a9 0.013-0.030 ms; `3580266` 0.021-0.029 ms; budget 0.1 ms | same files; PERFORMANCE.md lines 113-115 (the figures), 147-149 (the budget) | verified |
| G10A | The effects in the rounds' spread at a6 and at `3580266` | TEST-REPORT.md line 401; `logs/a10/sounds2/cost/RUN.txt` | verified |
| G10A | The game with every effect off: 0.459 ms at a6, 1.460 ms at `3580266`; grown from one drive to four missions | PERFORMANCE.md lines 116, 125-126, 134; TEST-REPORT.md line 401 | verified |
| G10A | Run on 2026-12-18, before the last day's changes | RUN.txt ("start 2026-12-18T20:57:52Z, revision 35802661"); 223 files of `game/` changed from `3580266` to `c2b4f3f1` | verified; the cost was not rerun on the final game (stated on screen) |
| G10B | P9's wording | CHANGE-BRIEF.md line 97; PERFORMANCE.md lines 28-29 | verified |
| G10B | Before C89: 9.4 FPS on battery, 12.3 on power | `logs/a10/framerate/battery/frame_rate.txt`, `power/frame_rate.txt`; PERFORMANCE.md lines 41-50 | verified |
| G10B | Each lamp's rain collider redrew the forest every frame; trial with the colliders taken when moved: 64.3 FPS (60 s) | PERFORMANCE.md lines 71, 74-82; `logs/a10/framerate/trials/rainonce/frame_rate.txt` | verified |
| G10B | C89 | DESIGN_DECISIONS.md line 104; `1db35483` | verified |
| G10B | Final build `c2b4f3f1`, battery: 67.6 FPS on average; 576 of 600 s at 45 or more; lowest 32; not rerun on power | `logs/a10/framerate/at_c2b4f3f1/frame_rate.txt`; PERFORMANCE.md lines 84-90, 101-103 | verified |
| G10B | The GPU's share alone not measured | TEST-REPORT.md line 75 | verified |
| G11A | R8 after the audit; the colliders after the trials; Phase 1's gear check caught D reachable through N while rolling back, fixed so a gear against the roll needs a stop | `604f100`, `d522923`; `1db35483`; `1305701c` (the red test's message), `db0be0ec` | verified |
| G11A | Each revision's test failed first, then passed | TEST-REPORT.md line 27 (R8, red 2/3); `logs/a10/framerate/rain_red/`, `rain_green/` (C89); TEST-REPORT.md line 42 (G6 red at 5/6, then 6/6) | verified |
| G11A | 292 recorded rounds on how it looks, sounds and feels | FRICTIONAL.md lines 609-633 (counted by Claude Code from the record, through C87; includes faults Claude Code found itself, marked) | verified (qualified on screen) |
| G11B | Ad-hoc signed, not notarized; run only on this Mac | TEST-REPORT.md line 76; GDD.md line 254 (excerpt) | verified |
| G11B | P9 on battery only, in the window, not the exported app | TEST-REPORT.md line 75 | verified |
| G11B | The bot is not a playtest; no outside playtest; no screen reader | TEST-REPORT.md lines 77, 79 | verified |
| G11B | The author's own play tested everything, and the author approved it | TEST-REPORT.md lines 52-54 (the author, 2026-12-20: "i tested everything and everything is approved"; "i checked everything, so mark everything as complete") | verified |
| G12 | The four "will exist" items | `git show a8:pitch/PROJECT-BRIEF.md` lines 57-61 | verified |
| G12 | Changed, delivered, delivered, dropped, with reasons (2 / 1 / 1) | TEST-REPORT.md lines 87-92 (the ledger); SUBMISSION.md line 14 | verified |
| G12 | The changed item's FRICTIONAL entry (the frame rate) | FRICTIONAL.md, "2026-12-19, evening and night" | verified |
| V | PA: 2026-12-17, `66290b7`: "The route also looked too pink and too wide for the road." | FRICTIONAL.md lines 978-995 (quote: lines 984-985) | verified |
| V | PF: `2729c26` (2026-10-28 23:00), then `c055037` (2026-10-29 10:08): "I wrote the shader predictions and committed the brief before the shader implementation was committed." | FRICTIONAL.md lines 997-1014 (quote: 1001-1002); lines 47-52 (the correction: shaders drafted before the brief, committed after it) | verified; corrected wording |
| V | TO: 2026-11-04, `b4650fd`: "saving first, then the keyboard menu, then Mission 2, Mission 3, a playtest and polish" | FRICTIONAL.md lines 1016-1032 (quote: 1021-1022) | verified |
| V | IJ: `8cc458c`: the dock worker's father and the recording kept; a test "cannot determine whether the moment creates the right emotional connection" | FRICTIONAL.md lines 1034-1051 (quote: 1041-1042) | verified |
| V | EI: `7385eb8`, then tags a5 to a9: "I treated each assignment as another layer of the same game" | FRICTIONAL.md lines 1053-1075 (quote: 1065-1066) | verified |
| V | Claude Code wrote most of the code, tests and records at the author's direction; the purpose, approvals and judgment stay the author's | README.md lines 237-243 ("AI use") | verified |
| Y | The prompt: one row the author judged by play, a falsifiable claim, its test | the godot-gdd skill's Your Turn | (a suggestion, not a claim) |

## Updated for the second render (2026-12-20, evening)

The first render (12:31 EST) showed the author's play of the export, the tag `a10`, the quit and
relaunch by hand and the looks as pending. The author then tested and approved everything
(TEST-REPORT.md lines 52-54), `a10` was tagged and cloned (G8), and Film 2 was rendered again from
this repository's GDD.md: B01, G1B, G2C, G2D, G3A, G3B, G4, G5B, G6, G9B, G11B, G12 and Y narrated
again, B00, G1A, G2A and G8 redrawn, the rows above updated. The banner and every `318b6eb7` stand:
the game is unchanged.

## Corrections against SCRIPT.md (evidence wins; listed in RIFF.md too)

- G1's pillars: SCRIPT.md's "realistic night driving, stealth before force, one compact fight per
  place" are not in GDD.md; the five pillars of GDD.md §2 are used.
- G8: "183 suites" became "183 runs of 181 suites" (the night-dimming test runs three times).
- G10: the cost scripts ran at `3580266` (2026-12-18), before C86 to C93, not on the final game.
- Verdict PF: "written before the shaders" became the author's own sentence, "committed the brief
  before the shader implementation was committed" (FRICTIONAL.md lines 47-52 and 1001-1002).
- G11: "292 rounds" is Claude Code's count through C87 and includes faults Claude Code found.
- G2B: the A6 rain was refined after its tag (Phase 2, then C89), not changed only once.

## Inconsistencies found in the records (reported, not changed: outside this reel)

Found before the first render. Since then README and GDD were brought up to date (`24e3a9f6`), and
the changed ledger item has its FRICTIONAL.md entry ("2026-12-19, evening and night").

- README.md lines 140-152 and 169 still cite the export at `3580266` (SHA-256 `c2e74714…`); the
  latest export is at `318b6eb7` (TEST-REPORT.md line 45, SUBMISSION.md line 13).
- README.md line 44 cites "0.04 to 0.09 ms on the final build", the morning reading that
  PERFORMANCE.md lines 119-128 withdrew; the evening's reading is 0.016 to 0.033 ms.
- README.md lines 59 and 117 say "183 suites"; the run is 183 runs of 181 suites.
- GDD.md line 13 and line 259 say decisions run C01 to C83 (now C93); line 20 cites the suite of
  `f3656fd` (177 of 177); line 48 says 175 suites; S16.6 (line 240) and the risk row (line 252)
  predate the windowed run of 2026-12-19; S16.4 (line 238) cites the first export's folder.
- TEST-REPORT.md line 61 (the author's notes) says the save suite "passed all 26 checks"; tonight's
  suite has 29 (`test_save_rules` 29/29). The film shows 29 and does not quote the 26.
- The pitch ledger's first "Changed" item (the export measured on power and battery) has no
  FRICTIONAL.md entry; the brief asks each changed item to carry one. The story item does (lines
  503-529). Only the author may write FRICTIONAL.md.
- GDD.md line 31 says the game changed "before Assignment 4"; FRICTIONAL.md dates the change to
  2026-10-28. The film uses FRICTIONAL.md's date, as SCRIPT.md does.

## What the narration does not claim

That the game is fun, fair or accessible; that it runs on another Mac; that the playthrough bot is
a playtest; that any game frame shown is played by a person (they are scripted input); that the
GPU's share alone was measured; that P9 holds as worded.
