# FACTCHECK: Blackridge: No Way Back, the pitch

Every narrated claim and on-screen number, with the record it comes from (checked by Claude Code,
2026-11-24, revised after the author's notes #469). "Exists" means shown running in this film or recorded in the repository at the commit
named; "will" means not yet done.

| Beat | Claim | Source |
| --- | --- | --- |
| B00 | Real gameplay, played through the game's own controls by an automated player | `coverage.json` (every capture `scripted-input`, its run log); `tools/captures/film_kit.gd` presses the Input Map actions |
| B00 | Built in Godot with Claude Code | `README.md` (Godot 4.7.2); `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` |
| B01 | A crime thriller on one rainy night, from the cab; done: a macOS build, three missions, title to end | `docs/GAME_STORY.md`, `docs/GAME_DESIGN.md`; `pitch/PROJECT-BRIEF.md` §1 |
| B02 | Exists = shown running with its commit; Will = everything else | the assignment's honesty rule; `pitch/PROJECT-BRIEF.md` |
| B03 | Ethan drives freight; a call from his sister Maya; a man in his headlights; brakes too late, panics, drives away, tells himself nobody saw | `docs/GAME_STORY.md` (Prologue; Maya Cole, his younger sister); 4K takes of Mission 1 at `7b54e72` (the call, the hit, DRIVE.) |
| B03 | Mission 1 exists at the commit on screen | the 4K Mission 1 run at `7b54e72`; headless run to its end at `7b54e72` (2026-11-24) |
| B04 | A better-paid route from a new dispatcher; sealed loads, told never to open them; loads one at bay nine; swaps into a dark van at a fenced yard; contraband for a crime network; its guards come for him | `docs/GAME_STORY.md` (Act I, Act II); Mission 2's lines ("New dispatcher. Better money."; "The load stays sealed in it."; "They have come for the van."); 4K takes of its `load` and `yard` parts at `7b54e72` |
| B05 | The jobs were Maya's doing; married to Adrian Vale, who runs the network and holds Lily; she refuses to trade her brother for her child; at the airfield she gives Ethan Adrian's rifle because his men know her face; Ethan brings Lily out | `docs/GAME_STORY.md` (Acts III-V); Maya's lines at the gate (`last_run.gd` MAYA_GUN, `7b54e72`, the author's choice #469-#470); 4K take from the stage 3 save at `7b54e72` |
| B06 | The author has played GTA V and Euro Truck Simulator 2 | the author's answer (#450) |
| B07 | Generalist game developer; first sixty seconds as a will; the only export is from before Missions 2 and 3 | the author's answer (#450); `builds/macos/` dated 2026-11-01; Mission 2 added 2026-11-04 (`5d5ca7e`), Mission 1 on 2026-10-28 (`e81ec92`) |
| B08 | Shaders by hand at a5; particle effects measured at a6; animations with edge tests at a7 | tags `a5`, `a6`, `a7`; `game/shaders/` (CLAUDE.md: hand-written by the author); `git show a6:CHANGE-BRIEF.md`; `TEST-REPORT.md` (edges 48/48) |
| B09 | 94 headless tests | `git ls-tree -r 61cf104 game/tests`: 94 `test_*.gd` |
| B09 | Bugs fixed after a failing test; every prompt logged; agent never edits game/shaders/ | commit messages `23cc4cf`, `007d62c`, `6e4ed08`, `61cf104`; `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`; `CLAUDE.md` Ownership |
| B09 | The test run for this film: 29/29 | `scripts/run-test.sh test_save_rules.gd 60`, 2026-11-23 20:33, `logs/pitch/test_save_rules_60fps.log` |
| B10 | Slowest frames 17-19 ms against 16.7 ms; no export measured; acts two and three not played by the author | `PERFORMANCE.md:211` and `:87`; `pitch/PROJECT-BRIEF.md` §7; #456 |
| B11 | In, out, first | `docs/GAME_DESIGN.md` (minimum scope), `AGENTS.md`; `pitch/PROJECT-BRIEF.md` §7 |
| B12 | Mostly learning; all new this term; the epilogue's six months later | the author's answers (#455: "all new to me, i'm mostly learning"); 4K take `m3gate_4k_*` (the epilogue) |
| B13 | The recap: exists and will (incl. a more lifelike Lily and family home); the story still needs improvements | `pitch/PROJECT-BRIEF.md` 'Will exist'; the author (#458, #469) |
| B14 | The viewer's prompt; no answer shown | on screen only the prompt and its rubric |
| B15 | AI narration disclosed | `pitch/SOURCES.md` §1 (Kokoro `am_onyx`) |
