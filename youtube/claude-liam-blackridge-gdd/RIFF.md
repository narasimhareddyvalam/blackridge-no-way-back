# RIFF: Why Blackridge Is Made This Way

Liam's narration for every beat, for the author's approval before any audio (CLAUDE.md: the author approves each step). Written by Claude Code on 2026-12-19/20 from the documents named in FACTCHECK.md. The game frames are PLANNED: the walkthrough's takes were being recorded while this was written, so no frame below has been seen yet, and each 'visible observation' is what the frame must show, to be confirmed on the take (SHOTLIST.md). Interpretations name their source; the next experiments are suggestions, not done.

Times are estimates at Kokoro am_onyx's measured pace on the A9 film (about 206 words a minute); audio is the clock, and build/make_reel.py --bind re-times every cue to the spoken word.

## Narration, beat by beat

**B00** (ASK, ClaudeComposerAsk, 56 words, about 16.5 s)

> Namaste. This is Liam, in for Bear. This is Blackridge: No Way Back, a crime thriller played from a delivery van on a rainy night. The prompt on screen is a reconstruction; the real work began from the author's own story and design documents. Today: why the game is specified this way, and what proves it.

**B01** (BLUF, BrutalistHesitantWriter, 31 words, about 10.2 s)

> The GDD is a record kept true to the game: four missions and an ending, and every row says how it was tested and what the author decided. Now, the evidence.

**G1A** (BODY, GodotDesignBoard, 56 words, about 16.0 s)

> Here is the game in one breath. Ethan Cole drives freight at night, hits a man on a rainy road, and believes nobody saw. Someone did. The recording pulls him into a crime boss's jobs, and four missions later, Lily, his sister's daughter, comes home. The loop on the left is the contract every mission keeps.

**G1B** (BODY, GodotDesignBoard, 61 words, about 18.4 s)

> The five pillars from October nineteenth still set the bar, and each one carries two answers. Cockpit driving is tested: the cockpit, the wipers, the mirrors and collisions all have checks. Whether it feels satisfying is the author's call, and the author played it and approved it. That pairing, a passing test beside the author's judgment, runs through the whole document.

**G2A** (BODY, GodotDesignBoard, 54 words, about 16.9 s)

> Every assignment since Five is a layer of this one game. On October twenty-eighth the author swapped the 2D horror game of Assignments Two to Four for this one: "I wanted to challenge myself by making a 3D first-person game." So the repository carries Blackridge's name, and each layer since has its own tag.

**G2B** (BODY, GodotDesignFigure, 57 words, about 18.5 s)

> Assignment Five's hand-written shaders still run: the dashboard dims when the headlights come on, and the windshield fogs. The dimming test passes at thirty, sixty and a hundred and forty-four frames a second. Assignment Six's four particle effects are all here: wiper flick, roof spill, lamp rain and exhaust, the rain refined since at the author's asks.

**G2C** (BODY, GodotDesignFigure, 55 words, about 16.9 s)

> Assignment Seven's clips are wired to the player: the phone ringing on the dash, Ethan climbing into the van, his shock after the hit, the rifle's reload. Assignment Nine's guards decide in Missions Two to Four, and F3 shows each guard's branch, meter and sight. The teaching projects from Assignment Nine ship beside the game.

**G2D** (BODY, GodotDesignFigure, 52 words, about 17.5 s)

> Then the final project's own layer: four missions and an ending, checkpoint saves, the export, ninety-seven sound effects generated with ElevenLabs, props built from published standards, livelier places, and a play screen picked from drawn designs. Each has its tests, and the author played it and approved how it looks and sounds.

**G3A** (BODY, ExecutedData, 44 words, about 14.3 s)

> How much is proven? Of ninety-five numbered rows, eighty-eight are tested. The author played all ninety-three built rows and approved them. Fourteen are judgments no test can make, and the author made each one. Two were proposed and left out: a jump, and voices.

**G3B** (BODY, GodotDesignBoard, 55 words, about 15.9 s)

> One of each. Tested: two of the newest, a real neutral on the gear lever and the van's health in the dial, both from December nineteenth; there are no power-ups, by design. Tested by the author's hand: smooth driving in rain. Proposed: a jump, left out. Approved by the author: whether the loop is fun.

**G4** (BODY, GodotDesignBoard, 67 words, about 20.0 s)

> Four missions, one thread each, as the GDD sets them out: Night Freight, The Wrong Cargo, Dead Freight and Last Run. They come from the author's play: the author found the story "disconnected after loading the palette," and gave each mission one engaging thread. The ending's order is tested: the family resolution, the watcher, the cut to black, then the title. The watcher stays unnamed, on purpose.

**G5A** (BODY, GodotDesignBoard, 55 words, about 18.4 s)

> Now the technique in the finished game. Assignment Nine's behaviour tree, written from scratch and fed by a suspicion meter, decides for every guard. Order is priority: notice before investigate, investigate before patrol. The tests only read a guard's state, never set it, at sixty fixed frames a second, and the meter again at thirty.

**G5B** (BODY, GodotDesignBoard, 60 words, about 17.7 s)

> Then a case no test covered. A searching guard isn't a physics body, so nothing stopped him at a wall. Over five searches, the audit found him inside the warehouse for six hundred thirty-four ticks. Rule R8 now stops him short of solid things; its new test failed first, then passed, and the author played against them and approved it.

**G6** (BODY, GodotDesignBoard, 70 words, about 21.2 s)

> Saving follows five rules written before any save code: the best practice for safe saves. Read the version first. Never overwrite a newer file. Check the whole file before anything changes. Warn, and stay playable. Write a temporary file, then rename it over the old, so a crash never leaves half a save. Tests cover round trip, missing, corrupt, newer and unwritable files; touching the real save fails a run.

**G7** (BODY, GodotDesignFigure, 51 words, about 15.2 s)

> The front door works by keyboard alone: start, play, pause and quit, with the focus already on the first button when the title appears. Every control a player can reach carries a name a screen reader could announce, though no screen reader was tried. And the controls card names each key.

**G8** (BODY, GodotDesignBoard, 58 words, about 19.1 s)

> Does it rebuild from scratch on this Mac? A fresh clone imported the game and both teaching projects from nothing, and git status stayed empty: every generated file is committed. Then every documented check ran inside it: one hundred eighty-three runs, three thousand two hundred sixty-four checks, all passing, the exercises failing on the starter only by assertion.

**G9A** (BODY, GodotDesignBoard, 56 words, about 17.3 s)

> Now the export. Phase One's brief fixed the target and renderer: macOS, Forward Plus on Metal. The switch from Compatibility came early, before the effects, and the earlier checks were rerun. The preset leaves out the tests and carries no credentials; the pack listing shows it: two thousand four hundred eighty-eight files, none of them tests.

**G9B** (BODY, GodotDesignBoard, 55 words, about 19.1 s)

> The release export used the installed 4.7.2 templates and wrote Blackridge dot zip; its fingerprint is on screen. The exported app launched and ran six hundred frames headless, with no script, shader or loading errors. So the claim is export-ready for macOS, ad-hoc signed, not notarized, and the author tested the game and approved it.

**G10A** (BODY, LectureEvidenceTable, 57 words, about 19.5 s)

> The frame budget, measured headless on the CPU. A guard's own step costs zero point zero zero seven four milliseconds, as at Assignment Nine's tag, inside the budget. The particle effects still cost nothing measurable. The game itself costs more, grown from one drive to four missions. These ran on December eighteenth, before the last day's changes.

**G10B** (BODY, ExecutedData, 59 words, about 21.6 s)

> Prediction P9, from Phase One: a ten-minute windowed drive stays at or above forty-five frames a second. The first drives managed nine and twelve. Trials found why: each lamp's rain collider redrew the forest every frame. Taking it once, decision C89, the final build averaged sixty-seven point six on battery, with twenty-four seconds below forty-five. Nearly, not as worded.

**G11A** (BODY, LectureEvidenceTable, 54 words, about 17.8 s)

> Verification, kept honest. Three revisions came from evidence, not taste: the audit changed rule R8, the frame-rate trials changed the colliders, and Phase One's own gear check caught the new neutral letting the lever reach drive while rolling backward. Around them sit two hundred ninety-two recorded rounds on how it looks, sounds and feels.

**G11B** (BODY, GodotDesignBoard, 51 words, about 14.9 s)

> And the limits, plainly. The app is ad-hoc signed, not notarized, and has only run on this Mac. P9 was measured on battery, in the game's window, not the exported app. The playthrough bot is a script, not a playtest; the author's own play tested everything, and the author approved it.

**G12** (BODY, LectureEvidenceTable, 62 words, about 19.6 s)

> Now the pitch ledger: Assignment Eight's four promises. A macOS export measured on power and battery: changed, since the final build was measured in its window, on battery only. The author's own play of the missions, and its fixes: delivered, for all four. A rerunnable test report: delivered. Voices for the story scenes: dropped; the game ships subtitles, as the design said.

**V** (VERDICT, ClaudeVerdictArtifact, 121 words, about 40.6 s)

> The verdict: five supervisory capacities, one moment each. Plausibility auditing: on December seventeenth, the author wouldn't accept a working GPS route that "looked too pink and too wide for the road." Problem formulation: for Assignment Five, the author "committed the brief before the shader implementation was committed." Tool orchestration: on November fourth, "saving first, then the keyboard menu," then the missions. Interpretive judgment: keeping the dock worker's father and the recording, because a test "cannot determine whether the moment creates the right emotional connection." Executive integration: moving to this game, and treating "each assignment as another layer of the same game." Claude Code wrote most of the code. The purpose, the approvals, and whether it's worth playing stay with the author.

**Y** (HANDOFF, ClaudeComposerAsk, 89 words, about 26.5 s)

> Your turn. Paste this into Claude. "Please use Walker to revise one design hypothesis in my game design document. Pick one row the author judged by play, rewrite it as a claim one play session could prove wrong, and name the test that would settle it: who plays, what we measure, and what result would change the design. Change nothing else." It turns a hope into a claim a player can disprove. Judge the answer on one thing: could that test actually fail? This is Liam, in for Bear.

**O** (OUTRO, ClaudeTitleOutro, 10 words, about 3.6 s)

> Why Blackridge Is Made This Way. At Nik Bear Brown.

## The riff table

| Beat | On screen (artifact) | What it must visibly show | Interpretation and source | Suggested next experiment |
| :-- | :-- | :-- | :-- | :-- |
| B00 | ClaudeComposerAsk | The composer with the reconstructed prompt, labelled RECONSTRUCTED PROMPT. | The prompt is illustrative, not a transcript; the game began from docs/GAME_STORY.md and docs/GAME_DESIGN.md (AGENTS.md). | Ask Claude the same prompt about your own GDD and compare its labels with yours. |
| B01 | BrutalistHesitantWriter | The overview typed, one phrase corrected; the banner names the build. | GDD.md line 165: 'Four connected missions, each with one engaging thread (C71), then the ending'; the status labels, GDD.md lines 16-26. | Rewrite your own GDD's first line as a record, not a plan, and see what changes. |
| G1A | GodotDesignBoard, GDD lines 107-108 | GDD §7's loop beside a held frame of the van in the rain. | The loop is what each mission must repeat; the bot proves the route, and the author's own playthrough judged the fun (GDD F7.7, approved by the author). | Time a first-time player through one loop and compare with the design's intent. |
| G1B | GodotDesignBoard, GDD line 45 | The pillar row for cockpit driving, verbatim, and four cards. | GDD §2 keeps a test and the author's judgment in one row; the film reads that as the document's method. | Pick one pillar and write the play session that would test its judged half. |
| G2A | GodotDesignBoard, GDD lines 244-246 | GDD §17's tag sentence and a four-step flow. | The author's reason in the author's words (FRICTIONAL.md line 20); the tags are in Git (git tag -l). | List your own assignments as layers and mark which still run in the final build. |
| G2B | GodotDesignFigure | Six held frames: dimming, fog, wiper flick, roof spill, lamp rain, exhaust. | The layers are seen in the same build the suites test; the A6 rain was refined after its tag, in Phase 2 (#330, #354) and by C89 (git log a6..HEAD -- game/effects/: 9 commits). | Turn the headlights through low, high and off and watch the dash's dimming. |
| G2C | GodotDesignFigure | Six held frames: the ring, getting in, the shock, the reload, and the armed men of Missions 2 and 3 with F3. | The clips play on player actions (A7); the guards decide in Missions 2 to 4 (CHANGE-BRIEF.md §1). | Press F3 near a guard and predict his next branch before he takes it. |
| G2D | GodotDesignFigure | Six held frames of the final project's additions. | Each addition has a suite (GDD F4.6, F4.7, A14.7, A15.5); how it looks and sounds the author approved (A14.8, A15.4). | Listen to one place with the sound on and off: what does each sound tell you? |
| G3A | ExecutedData | Four counted rows and the overlap note. | Counted by evidence/count_status.py from GDD.md; a passing check is not a verdict on fun (GDD 'Status labels'). | Count your own GDD's labels, and name who judged each one. |
| G3B | GodotDesignBoard, GDD lines 25-26 | The status rule at left, a cropped frame of dial G. | One row may carry a test and the author's judgment at once (GDD lines 25-26). | Find a row in your GDD that is built but has no check, and write the check. |
| G4 | GodotDesignBoard, GDD lines 91-93 | GDD §6 on the rework, and the watcher's frame. | The author's reason is quoted from C71; the order is pinned by test_ending and test_poster_end. | Play the ending once and say what you think the watcher wants. |
| G5A | GodotDesignBoard, GDD line 236 | S16.2 verbatim and one of Vale's men on patrol with his F3 panel, Ethan behind him. | The Selector's order is the priority; the contract is CHANGE-BRIEF §2. | Hide behind low cover and crouch: does his meter stop rising (C78)? |
| G5B | GodotDesignBoard, GDD line 289 | A four-step flow from prediction to test; no game frame. | The audit measured clearance every tick (CHANGE-BRIEF §7.1); the author tested it in play and approved it (TEST-REPORT.md, 2026-12-20). | Stand at the edge of a guard's sight, then reappear while he searches. |
| G6 | GodotDesignBoard, GDD lines 178-181 | §12's save sentence and the title offering Continue. | The rules came first (b4650fd); run-test.sh fingerprints the real save folder before and after each run (TEST-REPORT.md lines 929-934). | Make your save file read-only and try to save: does the game warn and play on? |
| G7 | GodotDesignFigure | The title with its first button focused and the controls card (planned frames). | test_menus checks focus and at least 18 named controls; no screen reader was tried (TEST-REPORT.md line 32). | Try the menus with a screen reader on and write down what it announces. |
| G8 | GodotDesignBoard, GDD line 273 | The definition-of-done row and four cards of the clone's results. | Read from CLEAN_CLONE.txt and the clone's SUMMARY.txt; it shows the build reproduces on this Mac and engine, not that it runs elsewhere. | Clone the tag into an empty folder and run scripts/run-all-tests.sh yourself. |
| G9A | GodotDesignBoard, GDD line 238 | S16.4 verbatim and a four-step flow. | The preset's exclude_filter and the listing's 0 matches for tests, experiments, previews, the benchmark, .md, .py, .blend and credentials. | Export a pack without the filters and diff the two listings. |
| G9B | GodotDesignBoard, GDD line 274 | The export row verbatim and four cards, the SHA-256 in full. | RUN.txt's hash matches the zip (re-hashed 2026-12-20); 'export-ready' needs the app to launch and play (CHANGE-BRIEF §4): it launched and ran headless; the author tested the game (TEST-REPORT.md, 2026-12-20). | Open the zip on a second Mac and record what macOS asks. |
| G10A | LectureEvidenceTable | Four measured rows against the tags. | cost_ai.gd in three fresh processes and cost_effects.gd at 3580266 (PERFORMANCE.md lines 131-135); the GPU's share is not in these numbers. | Rerun bash logs/a10/cost/run_cost.sh on the tagged build and compare. |
| G10B | ExecutedData | Four measured drives; the note gives the seconds below 45. | PERFORMANCE.md 2026-12-19; the trial is a 60 s drive with the colliders taken when moved (trials/rainonce). | Rerun the 600 s drive on power and see whether the 24 slow seconds remain. |
| G11A | LectureEvidenceTable | Four rows: three revisions and the rounds. | Commits 604f100/d522923, 1db35483, 1305701c/db0be0ec; FRICTIONAL.md 'Iterations on how it looks, sounds and feels' (292 rounds, some found by Claude Code and marked). | Pick a revision you made on taste alone and find the evidence it lacked. |
| G11B | GodotDesignBoard, GDD line 254 | The signing risk verbatim and four limitation cards. | TEST-REPORT.md's limitations and the author's words of 2026-12-20; SUBMISSION.md's limitations. | Hand the export to one player who has never seen it and write their words down. |
| G12 | LectureEvidenceTable | The four promises and what happened to each. | a8's PROJECT-BRIEF.md lines 57-61; TEST-REPORT.md lines 90-97; the rework's FRICTIONAL entry (2026-12-14 to 12-15). | Write your next pitch's 'will exist' list with the test that will prove each. |
| V | ClaudeVerdictArtifact | The verdict page, two capacities at a time. | FRICTIONAL.md 'Supervisory capacities' (lines 971-1075), quoted exactly; commits verified with git log. | Write one moment of your own for each capacity, with its commit. |
| Y | ClaudeComposerAsk | The composer with the viewer's prompt. | Bounded to one row, one hypothesis, one test (the skill's Your Turn). | Run it on your own GDD; reject any test that cannot fail. |
| O | ClaudeTitleOutro | The locked outro card. | OUTRO-LOCK.md. | None. |

## Where the build departs from SCRIPT.md, and why

- **Lettered parts.** G1, G2, G3, G5, G9, G10 and G11 are split (G1A, G1B, ...) so no body beat passes the toolkit's 45-70 word budget and each shows at most one exact GDD excerpt (verify_gdd.py allows one per beat). Order, content and evidence are SCRIPT.md's.
- **G1's pillars.** SCRIPT.md paraphrased the pillars as 'realistic night driving, stealth before force, one compact fight per place'. GDD.md §2 names five others (atmosphere, cockpit driving, narrative tension, a few polished missions, achievable systems); the film uses the GDD's words.
- **G8's clone.** The tag a10 does not exist yet. The clone checked is develop at 50d18a33 (game code as at 318b6eb7), from the local repository; the board says so.
- **G10's cost.** The cost scripts last ran at 3580266 (2026-12-18), before C86 to C93; the board and the narration say so. P9 was measured on the final build.
- **Verdict, PF.** FRICTIONAL.md says the author drafted the shaders before the brief, and the brief was COMMITTED before any shader (2729c26, then c055037). The film quotes the author's sentence, not 'written before the shaders'.
- **Verdict, EI.** 'a5 to a10' reads 'tags a5 to a9' until a10 exists.
- **G11A's rounds.** The 292 rounds include faults Claude Code found itself (marked in FRICTIONAL.md), counted through C87; the board says so.
- **Length.** At the measured Kokoro pace the narration runs about 7 minutes, not SCRIPT.md's 9 to 10; the toolkit sets length by coverage and measured speech.
