#!/usr/bin/env python3
"""Builds this reel's paperwork from one place: beat_sheet.json, gdd-evidence.json, RIFF.md,
SHOTLIST.md and GDD-COVERAGE.md, and copies the small evidence records into evidence/.

Film 2 of Assignment 10, the GDD defence (Brutalist godot-gdd, walker), for SCRIPT.md draft 2.
The beats below keep SCRIPT.md's order, content and evidence; a script beat whose narration would
pass the toolkit's 45-70 word budget for a body beat is split into lettered parts (G1A, G1B ...),
and each part shows at most one exact GDD excerpt (verify_gdd.py allows one per beat).

Before audio, durations and cue times are ESTIMATES at Kokoro am_onyx's measured pace on the A9
film (1,591 words in 462.7 s). After audio (generate_audio_kokoro.py, the leads and tail baked,
then align.py), run with --bind: durations come from each beat's actual_duration_s and every cue
from mp3/words.json, so highlights land on the spoken word. Runtime stamps already in
beat_sheet.json (audio, renders, build) are kept.

Usage, from the repository root:
  python3 youtube/claude-liam-blackridge-gdd/build/make_reel.py [--bind]
"""
import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
REPO = REEL.parents[1]
GDD = REPO / "GDD.md"
EVIDENCE = REEL / "evidence"
WPS = 1591 / 462.7
PAD = 0.6
FPS = 30
TITLE = "Why Blackridge Is Made This Way"
SLUG = "claude-liam-blackridge-gdd"
BUILD = "318b6eb7"
STILL = "blackridge-gdd/"
EST = "provisional: estimated at the A9 film's measured Kokoro pace; rebind after audio (--bind)"


def sha(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def stills_state() -> str:
    """How many of the stills and composites build/cut_stills.py has cut so far."""
    path = REEL / "media" / "stills" / "stills.json"
    done = json.loads(path.read_text()) if path.exists() else {}
    want = len(STILLS) + len(COMPOSITES)
    have = sum(1 for n in STILLS if n in done) + sum(
        1 for n in COMPOSITES if n.removesuffix(".png") in done)
    if have == want:
        return "Every still and composite is cut (build/cut_stills.py; times and hashes below)."
    return (f"{have} of {want} stills and composites are cut so far (build/cut_stills.py; the "
            "rest wait for their takes).")


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(REPO), *args], check=True, capture_output=True,
                          text=True).stdout


# ---------------------------------------------------------------- the beats

BEATS = [
    {
        "id": "B00", "act": "ASK",
        "role": "COLD OPEN LAW + walker bookend 1: the composer, a reconstructed Walker prompt "
                "(labelled), answered.",
        "narration": "Namaste. This is Liam, in for Bear. This is Blackridge: No Way Back, a crime "
                     "thriller played from a delivery van on a rainy night. The prompt on screen "
                     "is a reconstruction; the real work began from the author's own story and "
                     "design documents. Today: why the game is specified this way, and what "
                     "proves it.",
        "pattern": "ClaudeComposerAsk",
        "props": {
            "command": "Please use Walker to convert my game design document about Blackridge: No "
                       "Way Back, a rainy-night crime thriller you play from a delivery van, into a "
                       "playable Godot project. Keep every feature labelled: proposed, "
                       "implemented, tested, or decided by me.",
            "topic": "RECONSTRUCTED PROMPT · BLACKRIDGE",
            "segment": TITLE,
            "greeting": "Namaste, Liam",
            "runningText": "reading the GDD…",
            "output": [
                "GDD.md: 95 numbered features, each labelled with its status.",
                "Four missions and an ending, on build 318b6eb7.",
                "183 test runs, 3,264 checks; a macOS export; every human check made.",
            ],
            "folderLabel": "@NikBearBrown",
        },
        "show": [("Namaste", "the composer types the reconstructed Walker prompt"),
                 ("reconstruction", "the running line, then the three result lines")],
        "evidence": ["final_suite", "gdd_counts"],
        "riff": ("The composer with the reconstructed prompt, labelled RECONSTRUCTED PROMPT.",
                 "The prompt is illustrative, not a transcript; the game began from "
                 "docs/GAME_STORY.md and docs/GAME_DESIGN.md (AGENTS.md).",
                 "Ask Claude the same prompt about your own GDD and compare its labels with yours."),
    },
    {
        "id": "B01", "act": "BLUF", "lead": 0.8,
        "role": "EXECUTIVE-SUMMARY LAW, walker bookend 2: the hesitant writer. The misconception "
                "'the GDD is the plan we started from' becomes 'a record kept true to the game', "
                "the claim the body proves.",
        "narration": "The GDD is a record kept true to the game: four missions and an ending, "
                     "and every row says how it was tested and what the author decided. Now, the "
                     "evidence.",
        "pattern": "BrutalistHesitantWriter",
        "props": {
            "text": "The GDD is the plan we started from.\nFour missions and an ending, as "
                    "built.\nEvery row says how it was tested,\nand what the author decided.",
            "triggerWords": "the plan we started from",
            "replacementWords": "a record kept true to the game",
            "fontSize": 76, "mistakeRate": 2, "hesitateWithin": 2, "hesitateBetween": 8,
            "charMs": 30, "seed": SLUG, "contextTitle": TITLE,
            "banner": "SUBMITTED BUILD · 318b6eb7",
        },
        "show": [(0.8, "the writer types 'The GDD is the plan we started from.'"),
                 ("record", "deletes 'the plan we started from', types 'a record kept true to "
                            "the game'")],
        "evidence": ["gdd_counts"],
        "riff": ("The overview typed, one phrase corrected; the banner names the build.",
                 "GDD.md line 165: 'Four connected missions, each with one engaging thread "
                 "(C71), then the ending'; the status labels, GDD.md lines 16-26.",
                 "Rewrite your own GDD's first line as a record, not a plan, and see what changes."),
    },
    {
        "id": "G1A", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G1, part 1: the game in one breath (GDD §2, §7, §8) beside a real frame.",
        "narration": "Here is the game in one breath. Ethan Cole drives freight at night, hits a "
                     "man on a rainy road, and believes nobody saw. Someone did. The recording "
                     "pulls him into a crime boss's jobs, and four missions later, Lily, his "
                     "sister's daughter, comes home. The loop on the left is the contract every "
                     "mission keeps.",
        "pattern": "GodotDesignBoard",
        "excerpt": (107, 108),
        "props": {
            "title": "The Game in One Breath",
            "section": "§7 Gameplay: the core loop",
            "source": "GDD.md §2 Concept, §7, §8 Goal (at 318b6eb7) · the playthrough bot: "
                      "logs/a10/night/playthrough/",
            "status": "TESTED: the bot plays to the title · fun: APPROVED BY THE AUTHOR (F7.7)",
            "visualLabel": "Held frame · walkthrough take night_freight_t1 (beat 1.3) · scripted "
                           "input",
            "layout": "image", "image": STILL + "g1a_van_rain_night.png",
            "cards": [
                {"label": "The story (§2, explanation)",
                 "text": "A driver hits a man on a rainy night road, sure nobody saw. Someone "
                         "did."},
                {"label": "The goal (§8)",
                 "text": "Lily safe, Adrian stopped, Ethan facing what he did. One ending, by "
                         "design."},
            ],
        },
        "cues": [("Ethan Cole", 0), ("four missions later", 1)],
        "show": [("Ethan Cole", "card: the story"), ("four missions later", "card: the goal"),
                 ("The loop on the left", "the excerpt's border warms")],
        "stills": ["g1a_van_rain_night"],
        "evidence": ["playthrough", "gdd_excerpts"],
        "riff": ("GDD §7's loop beside a held frame of the van in the rain.",
                 "The loop is what each mission must repeat; the bot proves the route, and the "
                 "author's own playthrough judged the fun (GDD F7.7, approved by the author).",
                 "Time a first-time player through one loop and compare with the design's intent."),
    },
    {
        "id": "G1B", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G1, part 2: the October pillars, each with a test and the author's judgment "
                "(GDD §2's own pillar table; the script's paraphrase is replaced by the GDD's "
                "words).",
        "narration": "The five pillars from October nineteenth still set the bar, and each one "
                     "carries two answers. Cockpit driving is tested: the cockpit, the wipers, "
                     "the mirrors and collisions all have checks. Whether it feels satisfying is "
                     "the author's call, and the author played it and approved it. That pairing, "
                     "a passing test beside the author's judgment, runs through the whole "
                     "document.",
        "pattern": "GodotDesignBoard",
        "excerpt": (45, 45),
        "props": {
            "title": "The October Pillars, Today",
            "section": "§2 Concept: the pillars",
            "source": "GDD.md §2 pillar table (lines 42-48) · test_cockpit 25/25, test_collision "
                      "44/44 (logs/a10/night/suite/)",
            "status": "COMPARISON · tested, and approved by the author, kept apart in one row",
            "visualLabel": "The five pillars of 2026-10-19 and where each stands (GDD §2)",
            "layout": "cards",
            "cards": [
                {"label": "A believable industrial-town atmosphere",
                 "text": "tested in parts (rain, wet ground, lamps, fog, places) · looks: "
                         "approved"},
                {"label": "Satisfying cockpit driving",
                 "text": "tested (cockpit, wipers, mirrors, collision) · the feel: approved"},
                {"label": "Narrative tension and emotional stakes",
                 "text": "implemented (four missions, cutscenes, calls) · whether it lands: "
                         "approved"},
                {"label": "Polished missions · achievable systems",
                 "text": "tested: the bot plays all four to the title; the suites; an export "
                         "that runs"},
            ],
        },
        "cues": [("five pillars", 0), ("Cockpit driving", 1), ("feels satisfying", 1),
                 ("That pairing", 2)],
        "show": [("five pillars", "card: atmosphere"), ("Cockpit driving", "card: cockpit "
                  "driving, beside the excerpt"), ("That pairing", "card: narrative tension")],
        "evidence": ["final_suite", "gdd_excerpts"],
        "riff": ("The pillar row for cockpit driving, verbatim, and four cards.",
                 "GDD §2 keeps a test and the author's judgment in one row; the film reads that "
                 "as the document's method.",
                 "Pick one pillar and write the play session that would test its judged half."),
    },
    {
        "id": "G2A", "act": "BODY", "status": "observed",
        "role": "SCRIPT G2, part 1: the semester's layers by tag, and the game change of "
                "2026-10-28 (GDD §1, §17).",
        "narration": "Every assignment since Five is a layer of this one game. On October "
                     "twenty-eighth the author swapped the 2D horror game of Assignments Two to "
                     "Four for this one: \"I wanted to challenge myself by making a 3D "
                     "first-person game.\" So the repository carries Blackridge's name, and each "
                     "layer since has its own tag.",
        "pattern": "GodotDesignBoard",
        "excerpt": (244, 246),
        "props": {
            "title": "The Semester's Layers, by Tag",
            "section": "§17 Production plan · §1 Name of the game",
            "source": "FRICTIONAL.md 2026-10-28 (line 20) · 7385eb8 · git tags a5 to a9 · README "
                      "'Starting point and credits'",
            "status": "OBSERVED · tags a5 to a9 in Git · a10 marks this submission",
            "visualLabel": "Each assignment as a layer of one game",
            "layout": "flow",
            "cards": [
                {"label": "2026-10-28 · 7385eb8",
                 "text": "The 2D horror game of Assignments 2-4 replaced by this one"},
                {"label": "a5 · a6 · a7",
                 "text": "Hand-written shaders · GPU particles · animation wired to the player"},
                {"label": "a8 · a9",
                 "text": "The pitch · the guards' behaviour tree, taught in teach/"},
                {"label": "a10 (this submission)",
                 "text": "Four missions, saving, the export, 97 sounds, made props, livelier "
                         "places, the play screen"},
            ],
        },
        "cues": [("October twenty-eighth", 0), ("each layer", 1), ("has its own", 2), ("tag.", 3)],
        "show": [("October twenty-eighth", "card: the game change, the author's words"),
                 ("each layer", "card: a5, a6, a7"), ("has its own", "card: a8, a9"),
                 ("tag.", "card: a10, this submission")],
        "evidence": ["frictional_capacities", "readme_start", "tags"],
        "riff": ("GDD §17's tag sentence and a four-step flow.",
                 "The author's reason in the author's words (FRICTIONAL.md line 20); the tags are "
                 "in Git (git tag -l).",
                 "List your own assignments as layers and mark which still run in the final build."),
    },
    {
        "id": "G2B", "act": "BODY", "status": "observed",
        "role": "SCRIPT G2, part 2: Assignments 5 and 6 still in play (GDD A14.2, A14.4).",
        "narration": "Assignment Five's hand-written shaders still run: the dashboard dims when the "
                     "headlights come on, and the windshield fogs. The dimming test passes at "
                     "thirty, sixty and a hundred and forty-four frames a second. Assignment Six's "
                     "four particle effects are all here: wiper flick, roof spill, lamp rain and "
                     "exhaust, the rain refined since at the author's asks.",
        "pattern": "GodotDesignFigure",
        "props": {
            "title": "Assignments 5 and 6, Still in Play",
            "status": "TESTED · test_night_dimming 30/30 at 30, 60 and 144 fps · test_materials "
                      "92/92 · the eight particle suites pass",
            "image": STILL + "g2b_a5_a6_grid.png",
            "imageLabel": "Held frames from the walkthrough's takes, same build, each labelled",
            "source": "GDD.md A14.2, A14.4 · tags a5, a6 · logs/a10/night/suite/SUMMARY.txt · "
                      "the rain refined after a6: Phase 2 (#330, #354) and C89 (1db35483)",
            "cards": [
                {"label": "a5 shaders", "text": "night dimming · foggy glass"},
                {"label": "a6 particles", "text": "wiper flick · roof spill"},
                {"label": "a6 particles", "text": "lamp rain · exhaust vapour"},
                {"label": "Refined since a6", "text": "rain: #330, #354, C89"},
            ],
        },
        "cues": [("hand-written shaders", 0), ("four particle effects", 1), ("lamp rain", 2),
                 ("the rain refined", 3)],
        "show": [("hand-written shaders", "the A5 cells ringed: dimming, fog"),
                 ("four particle effects", "the A6 cells ringed"),
                 ("the rain refined", "card: refined since a6")],
        "stills": ["a5_dimming", "a5_foggy_windshield", "a6_wiper_flick", "a6_roof_spill",
                   "a6_lamp_rain", "a6_exhaust"],
        "evidence": ["final_suite", "effects_since_a6"],
        "riff": ("Six held frames: dimming, fog, wiper flick, roof spill, lamp rain, exhaust.",
                 "The layers are seen in the same build the suites test; the A6 rain was refined "
                 "after its tag, in Phase 2 (#330, #354) and by C89 (git log a6..HEAD -- "
                 "game/effects/: 9 commits).",
                 "Turn the headlights through low, high and off and watch the dash's dimming."),
    },
    {
        "id": "G2C", "act": "BODY", "status": "observed",
        "role": "SCRIPT G2, part 3: Assignments 7 and 9 in play (GDD A14.5, S16.2).",
        "narration": "Assignment Seven's clips are wired to the player: the phone ringing on the "
                     "dash, Ethan climbing into the van, his shock after the hit, the rifle's "
                     "reload. Assignment Nine's guards decide in Missions Two to Four, and F3 shows each "
                     "guard's branch, meter and sight. The teaching projects from Assignment Nine "
                     "ship beside the game.",
        "pattern": "GodotDesignFigure",
        "props": {
            "title": "Assignments 7 and 9, Still in Play",
            "status": "TESTED · test_animation_* · test_reload_* · test_shock_* · the eight "
                      "test_ai_* suites pass",
            "image": STILL + "g2c_a7_a9_grid.png",
            "imageLabel": "Held frames from the walkthrough's takes, same build, each labelled",
            "source": "GDD.md A14.5, S16.2 · tags a7, a9 · logs/a10/night/suite/SUMMARY.txt · "
                      "teach/ (README)",
            "cards": [
                {"label": "a7 clips", "text": "the ring · getting in"},
                {"label": "a7 clips", "text": "the shock · M16 reload"},
                {"label": "a9 guards", "text": "the office escape, F3 on"},
                {"label": "a9 guards", "text": "the wharf fight, F3 on"},
            ],
        },
        "cues": [("phone ringing", 0), ("his shock", 1), ("Assignment Nine's guards", 2),
                 ("branch, meter and sight", 3)],
        "show": [("phone ringing", "the A7 cells ringed in turn"),
                 ("Assignment Nine's guards", "the A9 cells ringed")],
        "stills": ["a7_ring", "a7_enter_van", "a7_shock", "a7_reload", "a9_patrol_guards_f3",
                   "a9_armed_men_f3"],
        "evidence": ["final_suite"],
        "riff": ("Six held frames: the ring, getting in, the shock, the reload, and the armed men "
                 "of Missions 2 and 3 with F3.",
                 "The clips play on player actions (A7); the guards decide in Missions 2 to 4 "
                 "(CHANGE-BRIEF.md §1).",
                 "Press F3 near a guard and predict his next branch before he takes it."),
    },
    {
        "id": "G2D", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G2, part 4: the final project's own layer (GDD F4.6, F4.7, A14.7, A15.5).",
        "narration": "Then the final project's own layer: four missions and an ending, checkpoint "
                     "saves, the export, ninety-seven sound effects "
                     "generated with ElevenLabs, props built from published standards, livelier "
                     "places, and a play screen picked from drawn designs. Each has its tests, and "
                     "the author played it and approved how it looks and sounds.",
        "pattern": "GodotDesignFigure",
        "props": {
            "title": "Assignment 10's Own Layer",
            "status": "TESTED · test_four_missions · test_more_sounds · test_made_props · "
                      "test_lively_places · looks, sound: APPROVED",
            "image": STILL + "g2d_a10_grid.png",
            "imageLabel": "Held frames from the walkthrough's takes, same build, each labelled",
            "source": "GDD.md F4.6, F4.7, A14.7, A15.4-A15.5 · C84-C93 · TEST-REPORT.md author's "
                      "notes ('I generated 97 sound effects')",
            "cards": [
                {"label": "Story", "text": "four missions, an ending"},
                {"label": "Sound", "text": "97 effects, ElevenLabs"},
                {"label": "Made for it", "text": "windsock, buoy, cones"},
                {"label": "Play screen", "text": "dial G, N, meters strip"},
            ],
        },
        "cues": [("four missions", 0), ("ninety-seven", 1), ("props built", 2),
                 ("play screen", 3)],
        "show": [("four missions", "card: story"), ("ninety-seven", "card: sound"),
                 ("props built", "card: made for it"), ("play screen", "card: play screen")],
        "stills": ["a10_mission_title", "a10_dial_g", "a10_meters_strip", "a10_made_prop",
                   "a10_derelict_corner", "a10_family_home"],
        "evidence": ["final_suite", "test_report_final"],
        "riff": ("Six held frames of the final project's additions.",
                 "Each addition has a suite (GDD F4.6, F4.7, A14.7, A15.5); how it looks and "
                 "sounds the author approved (A14.8, A15.4).",
                 "Listen to one place with the sound on and off: what does each sound tell you?"),
    },
    {
        "id": "G3A", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G3, part 1: how many rows carry each status label (counted from GDD.md).",
        "narration": "How much is proven? Of ninety-five numbered rows, eighty-eight are tested. "
                     "The author played all ninety-three built rows and approved them. Fourteen "
                     "are judgments no test can make, and the author made each one. Two were "
                     "proposed and left out: a jump, and voices.",
        "pattern": "ExecutedData",
        "props": {
            "title": "GDD.md: 95 Numbered Rows, by Status",
            "mode": "table",
            "columnLabels": ["Status label", "Rows"],
            "rows": [
                {"label": "tested", "value": 88},
                {"label": "played by the author", "value": 93},
                {"label": "author's decisions", "value": 14},
                {"label": "proposed", "value": 2},
            ],
            "note": "The author tested and approved everything, 2026-12-20",
        },
        "cues": [("eighty-eight", 0), ("all ninety-three", 1), ("Fourteen", 2),
                 ("Two were", 3)],
        "show": [("eighty-eight", "row: tested, 88"), ("all ninety-three", "row: played by the "
                  "author, 93"), ("Fourteen", "row: the author's decisions, 14"),
                 ("Two were", "row: proposed, 2")],
        "evidence": ["gdd_counts", "gdd_count_script"],
        "riff": ("Four counted rows and the overlap note.",
                 "Counted by evidence/count_status.py from GDD.md; a passing check is not a "
                 "verdict on fun (GDD 'Status labels').",
                 "Count your own GDD's labels, and name who judged each one."),
    },
    {
        "id": "G3B", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G3, part 2: one row of each status, and the newest rows (F9.2, F10.6).",
        "narration": "One of each. Tested: two of the newest, a real neutral on the gear lever "
                     "and the van's health in the dial, both from December nineteenth; there "
                     "are no power-ups, by design. Tested by the author's hand: smooth driving in "
                     "rain. Proposed: a jump, left out. Approved by the author: whether the loop "
                     "is fun.",
        "pattern": "GodotDesignBoard",
        "excerpt": (25, 26),
        "props": {
            "title": "One of Each, and the Newest Rows",
            "section": "Status labels",
            "source": "GDD.md F9.2, F10.6, F13.1, F9.16, F7.7, §10 · test_neutral_gear 7/7 · "
                      "test_van_health 5/5 (logs/a10/night/suite/)",
            "status": "TESTED F9.2, F10.6, F13.1 · PROPOSED F9.16 · APPROVED F7.7",
            "visualLabel": "Held frame, cropped to dial G · walkthrough take wrong_cargo_t5 (beat "
                           "2.2) · scripted input",
            "layout": "image", "image": STILL + "g3b_dial_g_crop.png",
            "cards": [
                {"label": "Newest, tested (C88-C92)",
                 "text": "F9.2 a real neutral on Q · F10.6 the van's health in dial G"},
                {"label": "The other three",
                 "text": "tested by hand F13.1 rain driving · proposed F9.16 jump, left out · "
                         "approved F7.7 fun and fair"},
            ],
        },
        "cues": [("Tested:", 0), ("by the author's hand", 1)],
        "show": [("Tested:", "card: newest, tested; the dial's N and heart"),
                 ("by the author's hand", "card: the other three")],
        "stills": ["g3b_dial_g_crop"],
        "evidence": ["final_suite", "gdd_excerpts"],
        "riff": ("The status rule at left, a cropped frame of dial G.",
                 "One row may carry a test and the author's judgment at once (GDD lines 25-26).",
                 "Find a row in your GDD that is built but has no check, and write the check."),
    },
    {
        "id": "G4", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G4: four missions and the ending; the rework's reason (C71); the watcher "
                "unnamed on purpose.",
        "narration": "Four missions, one thread each, as the GDD sets them out: Night Freight, The "
                     "Wrong Cargo, Dead Freight and Last Run. They come from the author's play: the "
                     "author found the story \"disconnected after loading the palette,\" and gave "
                     "each mission one engaging thread. The ending's order is tested: the family "
                     "resolution, the watcher, the cut to black, then the title. The watcher stays "
                     "unnamed, on purpose.",
        "pattern": "GodotDesignBoard",
        "excerpt": (91, 93),
        "props": {
            "title": "Four Missions, One Thread Each",
            "section": "§6 Story · §11 Levels and challenges",
            "source": "docs/DESIGN_DECISIONS.md C71 (line 86) · GDD §5, §11 · test_four_missions "
                      "3/3, test_ending 6/6, test_poster_end 3/3",
            "status": "TESTED M1-M5, F3.8, F5.7 · APPROVED F6.6 wording, M6 pacing",
            "visualLabel": "Held frame · walkthrough take last_run_t10 (beat 4.4): the watcher · "
                           "cutscene",
            "layout": "image", "image": STILL + "g4_watcher.png",
            "cards": [
                {"label": "One thread each (C71)",
                 "text": "The author found the story “disconnected after loading the "
                         "palette”; one thread per mission"},
                {"label": "By design",
                 "text": "The watcher is never named (F5.7); the title only after the cut to "
                         "black (F3.8)"},
            ],
        },
        "cues": [("found the story", 0), ("The ending's order", 1)],
        "show": [("found the story", "card: one thread each"), ("The ending's order", "card: by "
                  "design")],
        "stills": ["g4_watcher"],
        "evidence": ["decisions", "final_suite", "gdd_excerpts"],
        "riff": ("GDD §6 on the rework, and the watcher's frame.",
                 "The author's reason is quoted from C71; the order is pinned by test_ending and "
                 "test_poster_end.",
                 "Play the ending once and say what you think the watcher wants."),
    },
    {
        "id": "G5A", "act": "BODY", "status": "observed",
        "role": "SCRIPT G5, part 1: the technique in the finished game and its test contract "
                "(CHANGE-BRIEF §1-§2, S16.2).",
        "narration": "Now the technique in the finished game. Assignment Nine's behaviour tree, "
                     "written from scratch and fed by a suspicion meter, decides for every guard. "
                     "Order is priority: notice before investigate, investigate before patrol. The "
                     "tests only read a guard's state, never set it, at sixty fixed frames a "
                     "second, and the meter again at thirty.",
        "pattern": "GodotDesignBoard",
        "excerpt": (236, 236),
        "props": {
            "title": "Assignment 9's Technique, Now",
            "section": "§16 Technical description: S16.2",
            "source": "CHANGE-BRIEF.md §1, §2 · test_ai_stealth 9/9, test_ai_meter 8/8, "
                      "test_escape 12/12 · cost: PERFORMANCE.md",
            "status": "TESTED at 60 fixed fps, the meter also at 30 · a guard's step 0.0074 ms",
            "visualLabel": "Held frame, cropped · take wrong_cargo_t6b: Vale's man, F3 on · "
                           "scripted input",
            "layout": "image", "image": STILL + "g5a_patrol_guard_f3.png",
            "cards": [
                {"label": "Branches, in priority (§1)",
                 "text": "Guards: Notice, Investigate, Patrol · armed men: Attack, Alert, Chase, "
                         "Patrol"},
                {"label": "The test contract (§2)",
                 "text": "Read state, sight, positions, the board's seen · move Ethan by key "
                         "presses"},
            ],
        },
        "cues": [("Order is priority", 0), ("The tests only read", 1)],
        "show": [("Order is priority", "card: branches; the guard's panel"),
                 ("The tests only read", "card: the test contract")],
        "stills": ["g5a_patrol_guard_f3"],
        "evidence": ["change_brief", "final_suite", "cost_final"],
        "riff": ("S16.2 verbatim and one of Vale's men on patrol with his F3 panel, Ethan behind him.",
                 "The Selector's order is the priority; the contract is CHANGE-BRIEF §2.",
                 "Hide behind low cover and crouch: does his meter stop rising (C78)?"),
    },
    {
        "id": "G5B", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G5, part 2: the audit of a case the tests missed (A1), R8 revised, the "
                "author's play against the guards.",
        "narration": "Then a case no test covered. A searching guard isn't a physics body, so "
                     "nothing stopped him at a wall. Over five searches, the audit found him "
                     "inside the warehouse for six hundred thirty-four ticks. Rule R8 now stops "
                     "him short of solid things; its new test failed first, then passed, and "
                     "the author played against them and approved it.",
        "pattern": "GodotDesignBoard",
        "excerpt": (289, 289),
        "props": {
            "title": "The Audit: A Case the Tests Missed",
            "section": "Changes since October 19: R8",
            "source": "CHANGE-BRIEF.md A1, 'Revision 2026-12-18: rule R8' · logs/a10/audit/ · "
                      "TEST-REPORT.md 'My own audit', 'HUMAN CHECK: play against it'",
            "status": "TESTED · test_guard_search_clearance 3/3 · the author's play: done, "
                      "approved",
            "visualLabel": "Prediction, measurement, revision, test (no frame: the old walk is "
                           "not in the build)",
            "layout": "flow",
            "cards": [
                {"label": "A1, written first (2026-12-18)",
                 "text": "What does a searching guard walk through? He is no physics body."},
                {"label": "The audit (audit_guard_search.gd)",
                 "text": "5 searches; inside the warehouse for 634 ticks (10.6 s)"},
                {"label": "R8 revised (604f100, d522923)",
                 "text": "He walks only as far as his body can go, stopping 0.1 m short"},
                {"label": "After",
                 "text": "0 ticks inside · the new test red at 2/3, then 3/3"},
            ],
        },
        "cues": [("a case no test covered", 0), ("Over five searches", 1), ("Rule R8", 2),
                 ("failed first", 3)],
        "show": [("a case no test covered", "card: A1"), ("Over five searches", "card: the "
                  "audit, 634 ticks"), ("Rule R8", "card: R8 revised"),
                 ("failed first", "card: after")],
        "evidence": ["audit_before", "audit_after", "change_brief", "test_report_final"],
        "riff": ("A four-step flow from prediction to test; no game frame.",
                 "The audit measured clearance every tick (CHANGE-BRIEF §7.1); the author "
                 "tested it in play and approved it (TEST-REPORT.md, 2026-12-20).",
                 "Stand at the edge of a guard's sight, then reappear while he searches."),
    },
    {
        "id": "G6", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G6: the save rules written first (b4650fd) and their tests, isolated "
                "from the real save.",
        "narration": "Saving follows five rules written before any save code: the best practice "
                     "for safe saves. Read the version first. Never overwrite a newer file. Check "
                     "the whole file before anything changes. Warn, and stay playable. Write a "
                     "temporary file, then rename it over the old, so a crash never leaves half a "
                     "save. Tests cover round trip, missing, corrupt, newer and unwritable files; "
                     "touching the real save fails a run.",
        "pattern": "GodotDesignBoard",
        "excerpt": (178, 181),
        "props": {
            "title": "Save Rules, Written Before the Code",
            "section": "§12 Losing or restarting · S16.3",
            "source": "CHANGE-BRIEF.md §3 · TEST-REPORT.md 'Final project: saving' · "
                      "test_save_rules 29/29, test_session_reload 3/3 (logs/a10/night/suite/)",
            "status": "TESTED · best practice for safe saves · relaunched by the author "
                      "(F12.6)",
            "visualLabel": "Held frame · take night_freight_t4 (beat 1.6): relaunched, the "
                           "title offers Continue",
            "layout": "image", "image": STILL + "g6_continue_after_relaunch.png",
            "cards": [
                {"label": "Best practice, written first (b4650fd)",
                 "text": "Version first · never overwrite newer · validate all · warn · temp "
                         "file, rename"},
                {"label": "The tests",
                 "text": "Round trip, missing, corrupt, newer, unwritable · HOME at a scratch "
                         "folder"},
            ],
        },
        "cues": [("five rules", 0), ("Tests cover", 1)],
        "show": [("five rules", "card: the rules, each lit as it is said"),
                 ("Tests cover", "card: the tests")],
        "stills": ["g6_continue_after_relaunch"],
        "evidence": ["change_brief", "final_suite", "test_report_saving"],
        "riff": ("§12's save sentence and the title offering Continue.",
                 "The rules came first (b4650fd); run-test.sh fingerprints the real save folder "
                 "before and after each run (TEST-REPORT.md lines 929-934).",
                 "Make your save file read-only and try to save: does the game warn and play on?"),
    },
    {
        "id": "G7", "act": "BODY", "status": "observed",
        "role": "SCRIPT G7: the front door by keyboard, focus on start, named controls.",
        "narration": "The front door works by keyboard alone: start, play, pause and quit, with "
                     "the focus already on the first button when the title appears. Every control "
                     "a player can reach carries a name a screen reader could announce, though no "
                     "screen reader was tried. And the controls card names each key.",
        "pattern": "GodotDesignFigure",
        "props": {
            "title": "The Front Door, by Keyboard",
            "status": "TESTED · test_menus 20/20 · test_mouse_menus 5/5 · no screen reader tried "
                      "(optional)",
            "image": STILL + "g7_front_door_pair.png",
            "imageLabel": "Held frames · night_freight_t1: the title (beat 0.1), the controls "
                          "card (1.3)",
            "source": "GDD.md F3.1, F3.10, §20 · TEST-REPORT.md 'Menu' row · "
                      "logs/a10/night/suite/SUMMARY.txt",
            "cards": [
                {"label": "Keyboard alone", "text": "start, play, pause, quit"},
                {"label": "Focus", "text": "set when the title shows"},
                {"label": "Named", "text": "18+ controls, screen reader"},
                {"label": "Controls card", "text": "every key named"},
            ],
        },
        "cues": [("keyboard alone", 0), ("the focus", 1), ("carries a name", 2),
                 ("controls card", 3)],
        "show": [("keyboard alone", "card: keyboard alone"), ("the focus", "card: focus; the "
                  "first button ringed"), ("carries a name", "card: named"),
                 ("controls card", "card: controls card")],
        "stills": ["g7_title_focus", "g7_controls_card"],
        "evidence": ["final_suite", "test_report_final"],
        "riff": ("The title with its first button focused and the controls card (planned "
                 "frames).",
                 "test_menus checks focus and at least 18 named controls; no screen reader was "
                 "tried (TEST-REPORT.md line 32).",
                 "Try the menus with a screen reader on and write down what it announces."),
    },
    {
        "id": "G8", "act": "BODY", "status": "observed",
        "role": "SCRIPT G8: reproduction from a fresh clone (the clean-clone check of 2026-12-20).",
        "narration": "Does it rebuild from scratch on this Mac? A fresh clone imported the game and "
                     "both teaching projects from nothing, and git status stayed empty: every "
                     "generated file is committed. Then every documented check ran inside it: one "
                     "hundred eighty-three runs, three thousand two hundred sixty-four checks, all "
                     "passing, the exercises failing on the starter only by assertion.",
        "pattern": "GodotDesignBoard",
        "excerpt": (273, 273),
        "props": {
            "title": "Reproduction: A Fresh Clone",
            "section": "§20 Definition of done",
            "source": "logs/a10/clean_clone_a10/ (CLEAN_CLONE.txt, run_all.out), "
                      "2026-12-20 22:17-22:42 UTC",
            "status": "TESTED · the tag a10, cloned from GitHub (game code as at 318b6eb7)",
            "visualLabel": "What the clone did, from nothing",
            "layout": "cards",
            "cards": [
                {"label": "Import",
                 "text": "game/, teach/solution, teach/starter: exit 0 each · Godot "
                         "4.7.2.stable.official.ed1daf0bf"},
                {"label": "git status --short after import",
                 "text": "empty: every generated file is committed"},
                {"label": "Every documented check",
                 "text": "183 runs of 181 suites, 3,264 of 3,264 checks · art, names, sound "
                         "loops, assets: 0 failures"},
                {"label": "Assignment 9's teach/ · the main scene",
                 "text": "4 checks: pass on the solution, fail on the starter on assertions · "
                         "120 frames, exit 0"},
            ],
        },
        "cues": [("A fresh clone", 0), ("git status", 1), ("every documented check", 2),
                 ("the exercises", 3)],
        "show": [("A fresh clone", "card: import"), ("git status", "card: git status"),
                 ("every documented check", "card: the checks"),
                 ("the exercises", "card: teach/ and the main scene")],
        "evidence": ["clean_clone_a10", "clean_clone_a10_run"],
        "riff": ("The definition-of-done row and four cards of the clone's results.",
                 "Read from CLEAN_CLONE.txt and the clone's SUMMARY.txt; it shows the build "
                 "reproduces on this Mac and engine, not that it runs elsewhere.",
                 "Clone the tag into an empty folder and run scripts/run-all-tests.sh yourself."),
    },
    {
        "id": "G9A", "act": "BODY", "status": "observed",
        "role": "SCRIPT G9, part 1: the export target and renderer decided first; the preset and "
                "the pack listing (P6).",
        "narration": "Now the export. Phase One's brief fixed the target and renderer: macOS, "
                     "Forward Plus on Metal. The switch from Compatibility came early, before the "
                     "effects, and the earlier checks were rerun. The preset leaves out the tests "
                     "and carries no credentials; the pack listing shows it: two thousand four "
                     "hundred eighty-eight files, none of them tests.",
        "pattern": "GodotDesignBoard",
        "excerpt": (238, 238),
        "props": {
            "title": "The Export: Decided First, Then Inspected",
            "section": "§16 Technical description: S16.4",
            "source": "CHANGE-BRIEF.md §4, P6 · game/export_presets.cfg · "
                      "logs/a10/night/export/pack_listing.txt",
            "status": "TESTED · decided in Phase 1's brief (f39cbf9) · renderer unchanged since "
                      "C12",
            "visualLabel": "Decided, configured, inspected",
            "layout": "flow",
            "cards": [
                {"label": "Phase 1's brief (f39cbf9)",
                 "text": "macOS desktop · Forward+ on Metal since 2026-10-30 (C12)"},
                {"label": "The preset",
                 "text": "Excludes tests/, experiments/, previews/, the benchmark · no "
                         "credentials"},
                {"label": "Pack listing at 318b6eb7",
                 "text": "2,488 files · no tests or development files · no Markdown, Python, "
                         "Blender"},
                {"label": "P6", "text": "Predicted in Phase 1; held"},
            ],
        },
        "cues": [("Phase One's brief", 0), ("The preset", 1), ("the pack listing", 2),
                 ("none of them tests", 3)],
        "show": [("Phase One's brief", "card: the brief"), ("The preset", "card: the preset"),
                 ("the pack listing", "card: the listing"), ("none of them tests", "card: P6")],
        "evidence": ["change_brief", "preset", "pack_listing"],
        "riff": ("S16.4 verbatim and a four-step flow.",
                 "The preset's exclude_filter and the listing's 0 matches for tests, "
                 "experiments, previews, the benchmark, .md, .py, .blend and credentials.",
                 "Export a pack without the filters and diff the two listings."),
    },
    {
        "id": "G9B", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G9, part 2: the release export, its SHA-256, the exported app's run, and "
                "the claim export-ready, with the author's approval.",
        "narration": "The release export used the installed 4.7.2 templates and wrote Blackridge "
                     "dot zip; its fingerprint is on screen. The exported app launched and ran six "
                     "hundred frames headless, with no script, shader or loading errors. So the "
                     "claim is export-ready for macOS, ad-hoc signed, not notarized, and the "
                     "author tested the game and approved it.",
        "pattern": "GodotDesignBoard",
        "excerpt": (274, 274),
        "props": {
            "title": "Export-Ready, and Its Evidence",
            "section": "§20 Definition of done",
            "source": "TEST-REPORT.md 'Re-export after C88 to C93' and 'HUMAN CHECK: play the "
                      "exported build' · logs/a10/night/export/ · CHANGE-BRIEF.md P8",
            "status": "TESTED: built, and run headless · the author's checks: done, "
                      "approved",
            "visualLabel": "The release export at 318b6eb7, 2026-12-20 01:21 UTC",
            "layout": "cards",
            "cards": [
                {"label": "Release export, 4.7.2 templates",
                 "text": "Blackridge.zip, 854.2 MB · universal app, ad-hoc signed, not "
                         "notarized"},
                {"label": "SHA-256",
                 "text": "ad9fc79d8fa58c6514cc8e4da083e076\naeef212a36834dc2fffabd655feedf72"},
                {"label": "The exported app",
                 "text": "600 frames headless, scratch HOME · exit 0 · no script, shader or "
                         "loading errors"},
                {"label": "Claimed (CHANGE-BRIEF §4)",
                 "text": "Export-ready for macOS · the game approved by the author"},
            ],
        },
        "cues": [("installed 4.7.2 templates", 0), ("fingerprint", 1), ("The exported app", 2),
                 ("So the claim", 3)],
        "show": [("installed 4.7.2 templates", "card: the release export"),
                 ("fingerprint", "card: SHA-256"), ("The exported app", "card: the run"),
                 ("So the claim", "card: claimed, with the author's approval")],
        "evidence": ["export_run", "exported_app", "test_report_final", "change_brief"],
        "riff": ("The export row verbatim and four cards, the SHA-256 in full.",
                 "RUN.txt's hash matches the zip (re-hashed 2026-12-20); 'export-ready' needs "
                 "the app to launch and play (CHANGE-BRIEF §4): it launched and ran headless; "
                 "the author tested the game (TEST-REPORT.md, 2026-12-20).",
                 "Open the zip on a second Mac and record what macOS asks."),
    },
    {
        "id": "G10A", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G10, part 1: the frame budget against a6 and a9 (the cost scripts).",
        "narration": "The frame budget, measured headless on the CPU. A guard's own step costs "
                     "zero point zero zero seven four milliseconds, as at Assignment Nine's tag, "
                     "inside the budget. The particle effects still cost nothing measurable. The "
                     "game itself costs more, grown from one drive to four missions. These ran on "
                     "December eighteenth, before the last day's changes.",
        "pattern": "LectureEvidenceTable",
        "props": {
            "title": "The Cost, Against the Tags",
            "headers": ["Headless, CPU only", "At the tag", "18 Dec · 3580266"],
            "rows": [
                ["A guard's step", "0.0074ms · a9", "0.0074ms"],
                ["Per guard (3)", "0.013-0.030ms", "0.021-0.029ms"],
                ["Effects' share", "Within the spread · a6", "Within the spread"],
                ["Game, effects off", "0.459ms · a6", "1.460ms"],
            ],
            "note": "Budget 0.1ms per guard per frame · last taken 18 Dec",
        },
        "cues": [("A guard's own step", 0), ("inside the budget", 1), ("particle effects", 2),
                 ("The game itself", 3)],
        "show": [("A guard's own step", "row: a guard's own step"),
                 ("inside the budget", "row: per guard, against 0.1 ms"),
                 ("particle effects", "row: effects"), ("The game itself", "row: the game")],
        "evidence": ["cost_final", "cost_a9", "performance"],
        "riff": ("Four measured rows against the tags.",
                 "cost_ai.gd in three fresh processes and cost_effects.gd at 3580266 "
                 "(PERFORMANCE.md lines 131-135); the GPU's share is not in these numbers.",
                 "Rerun bash logs/a10/cost/run_cost.sh on the tagged build and compare."),
    },
    {
        "id": "G10B", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G10, part 2: P9 measured in the window; the cost found (C89); nearly, not "
                "as worded.",
        "narration": "Prediction P9, from Phase One: a ten-minute windowed drive stays at or above "
                     "forty-five frames a second. The first drives managed nine and twelve. Trials "
                     "found why: each lamp's rain collider redrew the forest every frame. Taking it "
                     "once, decision C89, the final build averaged sixty-seven point six on "
                     "battery, with twenty-four seconds below forty-five. Nearly, not as worded.",
        "pattern": "ExecutedData",
        "props": {
            "title": "P9: A 10-Minute Windowed Drive at 45 FPS or More",
            "mode": "table",
            "columnLabels": ["The drive, 1280×800 window", "FPS, average"],
            "rows": [
                {"label": "Before C89, battery", "value": 9.4},
                {"label": "Before C89, on power", "value": 12.3},
                {"label": "Trial: colliders once", "value": 64.3},
                {"label": "Final build, battery", "value": 67.6},
            ],
            "note": "576 of 600 s at 45+, lowest 32 · battery only",
        },
        "cues": [("nine and twelve", 0), ("and twelve", 1), ("Trials found why", 2),
                 ("sixty-seven point six", 3)],
        "show": [("nine and twelve", "rows: before C89, battery and power"),
                 ("Trials found why", "row: the trial, 64.3 (a 60 s drive)"),
                 ("sixty-seven point six", "row: the final build, 67.6"),
                 ("Nearly, not as worded", "the note: 576 of 600 s")],
        "evidence": ["fr_battery", "fr_power", "fr_trial", "fr_final", "performance"],
        "riff": ("Four measured drives; the note gives the seconds below 45.",
                 "PERFORMANCE.md 2026-12-19; the trial is a 60 s drive with the colliders taken "
                 "when moved (trials/rainonce).",
                 "Rerun the 600 s drive on power and see whether the 24 slow seconds remain."),
    },
    {
        "id": "G11A", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G11, part 1: revisions made from evidence, and the author's look, sound "
                "and feel rounds.",
        "narration": "Verification, kept honest. Three revisions came from evidence, not taste: "
                     "the audit changed rule R8, the frame-rate trials changed the colliders, and "
                     "Phase One's own gear check caught the new neutral letting the lever reach "
                     "drive while rolling backward. Around them sit two hundred ninety-two recorded "
                     "rounds on how it looks, sounds and feels.",
        "pattern": "LectureEvidenceTable",
        "props": {
            "title": "Revised Because of Evidence",
            "headers": ["OBSERVED", "REVISED", "EVIDENCE"],
            "rows": [
                ["GUARDS IN WALLS", "R8: STOP SHORT", "604f100 · d522923"],
                ["9-15 FPS", "C89: COLLIDERS", "1db35483"],
                ["LEVER INTO D", "STOP FIRST", "1305701c · db0be0ec"],
                ["292 ROUNDS", "LOOK, SOUND, FEEL", "FRICTIONAL.md"],
            ],
            "note": "Each test failed first, then passed · rounds counted by Claude Code",
        },
        "cues": [("the audit changed", 0), ("the frame-rate trials", 1),
                 ("Phase One's own gear check", 2), ("two hundred ninety-two", 3)],
        "show": [("the audit changed", "row: R8"), ("the frame-rate trials", "row: C89"),
                 ("Phase One's own gear check", "row: the gear rule"),
                 ("two hundred ninety-two", "row: the rounds")],
        "evidence": ["test_report_final", "frictional_rounds", "audit_after"],
        "riff": ("Four rows: three revisions and the rounds.",
                 "Commits 604f100/d522923, 1db35483, 1305701c/db0be0ec; FRICTIONAL.md "
                 "'Iterations on how it looks, sounds and feels' (292 rounds, some found by "
                 "Claude Code and marked).",
                 "Pick a revision you made on taste alone and find the evidence it lacked."),
    },
    {
        "id": "G11B", "act": "BODY", "status": "observed",
        "role": "SCRIPT G11, part 2: honest limitations, and the author's checks done (GDD "
                "§18-§19).",
        "narration": "And the limits, plainly. The app is ad-hoc signed, not notarized, and has "
                     "only run on this Mac. P9 was measured on battery, in the game's window, not "
                     "the exported app. The playthrough bot is a script, not a playtest; the "
                     "author's own play tested everything, and the author approved it.",
        "pattern": "GodotDesignBoard",
        "excerpt": (254, 254),
        "props": {
            "title": "What Is Not Proven",
            "section": "§18 Risks · §19 Open questions",
            "source": "TEST-REPORT.md 'Additional known limitations', 'Full session' · "
                      "SUBMISSION.md 'Known limitations' · GDD §19",
            "status": "APPROVED BY THE AUTHOR: play, relaunch by hand (F12.6), fun and "
                      "fairness (F7.7), looks and sound (A14.8, A15.4)",
            "visualLabel": "Each limitation as the records state it",
            "layout": "cards",
            "cards": [
                {"label": "Signing",
                 "text": "Ad-hoc, not notarized: macOS asks before opening it elsewhere · run only "
                         "on this Mac"},
                {"label": "Frame rate",
                 "text": "P9 on battery only, in the game's window, not the exported app · the "
                         "GPU's share alone not measured"},
                {"label": "Players",
                 "text": "No outside playtest · the bot is scripted input, not a playtest · no "
                         "screen reader tried"},
                {"label": "The author's checks",
                 "text": "“i tested everything and everything is approved” "
                         "(2026-12-20)"},
            ],
        },
        "cues": [("ad-hoc signed", 0), ("P9 was measured", 1), ("playthrough bot", 2),
                 ("author's own play", 3)],
        "show": [("ad-hoc signed", "card: signing"), ("P9 was measured", "card: frame rate"),
                 ("playthrough bot", "card: players"),
                 ("author's own play", "card: the author's checks")],
        "evidence": ["test_report_final", "submission"],
        "riff": ("The signing risk verbatim and four limitation cards.",
                 "TEST-REPORT.md's limitations and the author's words of 2026-12-20; "
                 "SUBMISSION.md's limitations.",
                 "Hand the export to one player who has never seen it and write their words down."),
    },
    {
        "id": "G12", "act": "BODY", "status": "comparison",
        "role": "SCRIPT G12: the pitch ledger, every Assignment 8 'will exist' item and what "
                "happened.",
        "narration": "Now the pitch ledger: Assignment Eight's four promises. A macOS export "
                     "measured on power and battery: changed, since the final build was measured "
                     "in its window, on battery only. The author's own play of the missions, and "
                     "its fixes: delivered, for all four. A rerunnable test report: delivered. "
                     "Voices for the story scenes: dropped; the game ships subtitles, as the design said.",
        "pattern": "LectureEvidenceTable",
        "props": {
            "title": "What the Pitch Said Would Exist",
            "headers": ["WILL EXIST (A8)", "STATUS", "EVIDENCE/REASON"],
            "rows": [
                ["MEASURED EXPORT", "CHANGED", "BATTERY ONLY"],
                ["AUTHOR'S PLAY", "DELIVERED", "4 MISSIONS"],
                ["TEST REPORT", "DELIVERED", "ANY CLONE"],
                ["VOICES", "DROPPED", "SUBTITLES"],
            ],
            "note": "git show a8:pitch/PROJECT-BRIEF.md · TEST-REPORT.md · 2 delivered, 1 "
                    "changed, 1 dropped",
        },
        "cues": [("A macOS export", 0), ("The author's own play", 1), ("rerunnable test report", 2),
                 ("Voices", 3)],
        "show": [("A macOS export", "row: the export, changed"),
                 ("The author's own play", "row: the play, delivered"),
                 ("rerunnable test report", "row: the report, delivered"), ("Voices", "row: voices, "
                  "dropped")],
        "evidence": ["pitch", "test_report_final", "frictional_rework"],
        "riff": ("The four promises and what happened to each.",
                 "a8's PROJECT-BRIEF.md lines 57-61; TEST-REPORT.md lines 90-97; the rework's "
                 "FRICTIONAL entry (2026-12-14 to 12-15).",
                 "Write your next pitch's 'will exist' list with the test that will prove each."),
    },
    {
        "id": "V", "act": "VERDICT", "lead": 0.5,
        "role": "Walker Verdict: the five Supervisory Capacities, each with one moment, cited by "
                "commit or tag, in the author's words (FRICTIONAL.md); what AI did, what the "
                "author owns.",
        "narration": "The verdict: five supervisory capacities, one moment each. Plausibility "
                     "auditing: on December seventeenth, the author wouldn't accept a working GPS "
                     "route that \"looked too pink and too wide for the road.\" Problem "
                     "formulation: for Assignment Five, the author \"committed the brief before "
                     "the shader implementation was committed.\" Tool orchestration: on November "
                     "fourth, \"saving first, then the keyboard menu,\" then the missions. "
                     "Interpretive judgment: keeping the dock worker's father and the recording, "
                     "because a test \"cannot determine whether the moment creates the right "
                     "emotional connection.\" Executive integration: moving to this game, and "
                     "treating \"each assignment as another layer of the same game.\" Claude Code "
                     "wrote most of the code. The purpose, the approvals, and whether it's worth "
                     "playing stay with the author.",
        "pattern": "ClaudeVerdictArtifact",
        "props": {
            "artifactTitle": "Verdict",
            "artifactHeading": "Five Supervisory Capacities",
            "lectureLayout": True,
            "artifactLines": [
                "Plausibility Auditing (PA) · 66290b7, 2026-12-17: “The route also looked "
                "too pink and too wide for the road.”",
                "Problem Formulation (PF) · 2729c26, then c055037: “I wrote the shader "
                "predictions and committed the brief before the shader implementation was "
                "committed.”",
                "Tool Orchestration (TO) · b4650fd, 2026-11-04: “saving first, then the "
                "keyboard menu, then Mission 2, Mission 3, a playtest and polish”",
                "Interpretive Judgment (IJ) · 8cc458c: a test “cannot determine whether "
                "the moment creates the right emotional connection”",
                "Executive Integration (EI) · 7385eb8, then tags a5 to a9: “I treated "
                "each assignment as another layer of the same game”",
                "Claude Code wrote most of the code, tests and records, at the author's "
                "direction; the purpose, the approvals and the judgment stay the author's.",
            ],
        },
        "pages": ["Plausibility auditing", "Tool orchestration", "Executive integration"],
        "show": [("Plausibility auditing", "page 1: PA and PF"),
                 ("Tool orchestration", "page 2: TO and IJ"),
                 ("Executive integration", "page 3: EI and who did what")],
        "evidence": ["frictional_capacities", "commits"],
        "riff": ("The verdict page, two capacities at a time.",
                 "FRICTIONAL.md 'Supervisory capacities' (lines 971-1075), quoted exactly; "
                 "commits verified with git log.",
                 "Write one moment of your own for each capacity, with its commit."),
    },
    {
        "id": "Y", "act": "HANDOFF",
        "role": "HANDOFF LAW + walker Your Turn: a bounded prompt to revise one design hypothesis "
                "and name its test, read aloud and discussed; Liam signs off.",
        "narration": "Your turn. Paste this into Claude. \"Please use Walker to revise one design "
                     "hypothesis in my game design document. Pick one row the author judged by "
                     "play, rewrite it as a claim one play session could prove wrong, "
                     "and name the test that would settle it: who plays, what we measure, and what "
                     "result would change the design. Change nothing else.\" It turns a hope into "
                     "a claim a player can disprove. Judge the answer on one thing: could that "
                     "test actually fail? This is Liam, in for Bear.",
        "pattern": "ClaudeComposerAsk",
        "props": {
            "command": "Please use Walker to revise one design hypothesis in my game design "
                       "document. Pick one row the author judged by play, rewrite it as "
                       "a claim one play session could prove wrong, and name the test that would "
                       "settle it: who plays, what we measure, and what result would change the "
                       "design. Change nothing else.",
            "topic": "YOUR TURN · BLACKRIDGE",
            "segment": TITLE,
            "greeting": "Your turn.",
            "runningText": "paste this into Claude…",
            "folderLabel": "@NikBearBrown",
        },
        "show": [("Your turn", "the composer types the viewer's prompt"),
                 ("Judge the answer", "the prompt held, typed in full")],
        "evidence": [],
        "riff": ("The composer with the viewer's prompt.",
                 "Bounded to one row, one hypothesis, one test (the skill's Your Turn).",
                 "Run it on your own GDD; reject any test that cannot fail."),
    },
    {
        "id": "O", "act": "OUTRO", "kind": "outro_voice", "tail": 1.0,
        "role": "OUTRO-LOCK: exact title, hardcoded handle, slug-seeded mascot, spoken title + "
                "handle, 1.0 s silent tail.",
        "narration": TITLE + ". At Nik Bear Brown.",
        "pattern": "ClaudeTitleOutro",
        "props": {"title": TITLE, "slug": SLUG, "handle": "@NikBearBrown"},
        "show": [],
        "evidence": [],
        "riff": ("The locked outro card.", "OUTRO-LOCK.md.", "None."),
    },
]

# ------------------------------------------------------- stills for SHOTLIST

STILLS = {
    "g1a_van_rain_night": ("night_freight_t1", "1.3", "Out of the depot behind the van at night "
                           "in the rain: the van, the wet road, the lamps", "full frame"),
    "a5_dimming": ("night_freight_t1", "1.3", "B for the driver's seat; headlights on (L): the "
                   "dashboard at its night dimming", "full frame"),
    "a5_foggy_windshield": ("night_freight_t1", "1.3", "The driver's view: the foggy windshield "
                            "and side window", "full frame"),
    "a6_wiper_flick": ("night_freight_t1", "1.3", "Wipers on fast (V): the flick's spray at the "
                       "blade's turn", "full frame"),
    "a6_roof_spill": ("night_freight_t1", "1.3", "The hard stop past the first hairpin: the "
                      "roof's water spilling onto the glass", "full frame"),
    "a6_lamp_rain": ("night_freight_t1", "1.3", "Leaving the yard: rain in a lamp's light",
                     "full frame"),
    "a6_exhaust": ("night_freight_t1", "1.3", "Behind the van leaving the depot: the exhaust "
                   "vapour", "full frame"),
    "a7_ring": ("night_freight_t1", "1.3", "Maya's call ringing on the dash, before T",
                "full frame"),
    "a7_enter_van": ("night_freight_t1", "1.2", "E by the door: Ethan getting into the van "
                     "(EnterVan)", "full frame"),
    "a7_shock": ("night_freight_t2", "1.4", "Ethan's shock after the hit", "full frame"),
    "a7_reload": ("last_run_t10", "4.3", "The hangar: the M16's reload (R); the wharf fight has "
                  "no reload", "full frame"),
    "a9_patrol_guards_f3": ("wrong_cargo_t6b", "2.4", "The office escape, F3 on: Vale's men's "
                            "panels as one notices Ethan (Alert: a glimpse, not sure yet); no "
                            "patrol guard is on screen with F3 on in any take", "full frame"),
    "a9_armed_men_f3": ("last_run_t8a", "3.2", "The wharf fight, F3 on: an armed man's panel "
                        "reading Alert or Attack (or last_run_t10, 4.3, the hangar)",
                        "full frame"),
    "a10_mission_title": ("last_run_t8b", "3.3", "The confrontation's end: the MISSION FOUR "
                          "card (or a mission title from night_freight_t1, 1.1)", "full frame"),
    "a10_dial_g": ("wrong_cargo_t5", "2.2", "Dial G in the corner: R, N, D under KM/H, the "
                   "heart and the van's health", "full frame"),
    "a10_meters_strip": ("last_run_t8a", "3.2", "On foot in the fight: the meters' icon strip "
                         "at the top right", "full frame"),
    "a10_made_prop": ("last_run_t8a", "3.2", "The traffic cones by the harbour crane, on foot "
                      "in the wharf fight (the windsock and the buoy are not in a take's frame)",
                      "full frame"),
    "a10_derelict_corner": ("last_run_t8a", "3.2", "Livelier places: the drilling rig moored in "
                            "the harbour, seen on the way to berth 2 (the airfield's derelict east "
                            "corner is unlit at night)", "full frame"),
    "a10_family_home": ("last_run_t10", "4.4", "Six months later: the family home", "full frame"),
    "g3b_dial_g_crop": ("wrong_cargo_t5", "2.2", "Backing out of the depot's bay: dial G with R "
                        "lit and the heart", "crop to the dial, labelled 'crop'"),
    "g4_watcher": ("last_run_t10", "4.4", "The watcher scene, before the cut to black",
                   "full frame"),
    "g5a_patrol_guard_f3": ("wrong_cargo_t6b", "2.4", "The office escape, F3 on: one of Vale's "
                            "men on patrol, his meter empty, Ethan behind him and the takedown "
                            "prompt up", "crop to the guard and his panel, labelled 'crop'"),
    "g6_continue_after_relaunch": ("night_freight_t4", "1.6", "Relaunched with Mission 1's save: "
                                   "the title offering CONTINUE", "full frame"),
    "g7_title_focus": ("night_freight_t1", "0.1", "From launch: the title, its first button "
                       "focused", "full frame"),
    "g7_controls_card": ("night_freight_t1", "1.3", "Esc, Settings, the CONTROLS tab: every key "
                         "named", "full frame"),
}

# GATE T (Brutalist's type_check.py) reads every pixel as typography; a held frame of the game's
# own screen (its HUD, F3 panels, dial and phone) is evidence, not this film's type. These beats
# declare their designed text blocks; the image box between them is left out, measured from the
# renders (figures: the image at y 0.231-0.778; boards: the right column's image box).
TYPE_REASON = ("Held frames of the game's own screen (HUD, F3 panels, dial, phone) are evidence, "
               "not this film's typography; every designed text block on the card is declared.")
_FIG = [{"label": "title", "box": [0.03, 0.005, 0.97, 0.125]},
        {"label": "status and image label", "box": [0.03, 0.128, 0.97, 0.226]},
        {"label": "cards", "box": [0.03, 0.786, 0.97, 0.895]},
        {"label": "source and handle", "box": [0.03, 0.898, 0.97, 0.995]}]


def _board(top_end: float, image_end: float) -> list:
    return [{"label": "title", "box": [0.03, 0.005, 0.97, 0.125]},
            {"label": "GDD excerpt panel", "box": [0.03, 0.128, 0.43, 0.93]},
            {"label": "status and image label", "box": [0.433, 0.128, 0.975, top_end]},
            {"label": "cards", "box": [0.433, image_end, 0.975, 0.93]},
            {"label": "source and handle", "box": [0.03, 0.93, 0.975, 0.995]}]


TYPE_REGIONS = {"G2B": _FIG, "G2C": _FIG, "G2D": _FIG, "G3B": _board(0.277, 0.628),
                "G4": _board(0.248, 0.599)}

COMPOSITES = {
    "g2b_a5_a6_grid.png": ("2 x 3", ["a5_dimming", "a5_foggy_windshield", "a6_wiper_flick",
                                     "a6_roof_spill", "a6_lamp_rain", "a6_exhaust"]),
    "g2c_a7_a9_grid.png": ("2 x 3", ["a7_ring", "a7_enter_van", "a7_shock", "a7_reload",
                                     "a9_patrol_guards_f3", "a9_armed_men_f3"]),
    "g2d_a10_grid.png": ("2 x 3", ["a10_mission_title", "a10_dial_g", "a10_meters_strip",
                                   "a10_made_prop", "a10_derelict_corner", "a10_family_home"]),
    "g7_front_door_pair.png": ("1 x 2", ["g7_title_focus", "g7_controls_card"]),
}

# ------------------------------------------------------------- the evidence

H = git("rev-parse", "--short=8", "HEAD").strip()


def excerpt_file(src: str, ranges: list[tuple[int, int]]) -> str:
    path = REPO / src
    if git("status", "--porcelain", "--", src).strip():
        raise SystemExit(f"{src} differs from HEAD; commit or restore it first")
    lines = path.read_text(encoding="utf-8").splitlines()
    out = [f"# Exact lines of {src} at {H} (the whole file: {path.stat().st_size} bytes, "
           f"SHA-256 {sha(path)})", ""]
    for a, b in ranges:
        out.append(f"## lines {a}-{b}")
        out.extend(lines[a - 1:b])
        out.append("")
    return "\n".join(out)


def status_counts() -> str:
    lines = GDD.read_text(encoding="utf-8").splitlines()
    labels = ["tested", "implemented", "proposed", "approved by the author"]
    rows = []
    for n, line in enumerate(lines, 1):
        m = re.match(r"^\| (F\d+\.\d+|M\d+|S\d+\.\d+|A\d+\.\d+) \|", line)
        if m:
            rows.append((m.group(1), n, [x for x in labels if f"**{x}**" in line]))
    approved = [r[0] for r in rows if "approved by the author" in r[2]]
    tested_any = [r[0] for r in rows if "tested" in r[2]]
    proposed = [r[0] for r in rows if "proposed" in r[2]]
    built = [r[0] for r in rows if "proposed" not in r[2]]
    return "\n".join([
        f"# Status labels in GDD.md at {H} (SHA-256 {sha(GDD)}), counted by "
        "evidence/count_status.py",
        "# A row is a table row whose first cell is an F, M, S or A ID; a label counts when it "
        "appears in bold. The author made every human decision on 2026-12-20.",
        f"numbered rows: {len(rows)}",
        f"rows carrying tested (an automated check, or the author by hand): {len(tested_any)}",
        f"rows built, every one tested by the author in play: {len(built)}",
        f"rows carrying the author's decision, approved by the author: {len(approved)} "
        f"({', '.join(approved)})",
        f"rows carrying implemented alone: {len([r for r in rows if r[2] == ['implemented']])}",
        f"rows carrying proposed: {len(proposed)} ({', '.join(proposed)})",
        f"rows with no label: {len([r for r in rows if not r[2]])}",
        "",
    ])


def pack_summary() -> str:
    src = REPO / "logs/a10/night/export/pack_listing.txt"
    lines = [x for x in src.read_text().splitlines() if x.strip()]
    names = [x.split(None, 3)[3] for x in lines[3:-2] if len(x.split(None, 3)) == 4]
    bad = re.compile(r"(^|/)(tests|experiments|previews)/|visual_benchmark|\.md$|\.py$|\.blend$|"
                     r"export_credentials")
    hits = [x for x in names if bad.search(x)]
    return "\n".join([
        "# Derived from logs/a10/night/export/pack_listing.txt (unzip -l of "
        "builds/pack/blackridge_pack.zip, exported at 318b6eb7)",
        f"# the whole listing: {src.stat().st_size} bytes, SHA-256 {sha(src)}; not copied, the "
        "disk being tight",
        f"listing's last line: {lines[-1].strip()}",
        f"file rows read: {len(names)}",
        "entries matching tests/, experiments/, previews/, visual_benchmark, .md, .py, .blend or "
        f"export_credentials: {len(hits)}",
        *hits,
        "",
    ])


def commits() -> str:
    out = [f"# git log -1 for each commit and tag the film cites (read at {H})"]
    for c in ["7385eb8", "2729c26", "c055037", "301c250", "b4650fd", "8cc458c", "14a0f92",
              "66290b7", "f39cbf9", "604f100", "d522923", "7e27dac", "3580266", "1db35483",
              "1305701c", "db0be0ec", "c2b4f3f1", "318b6eb7", "50d18a33"]:
        out.append(c + "  " + git("log", "-1", "--format=%ad  %s", "--date=iso", c).strip()[:220])
    out.append("")
    out.append("# tags: " + " ".join(git("tag", "-l").split()) + " (no a10 yet)")
    return "\n".join(out) + "\n"


EVIDENCE_ITEMS = {
    "clean_clone_a10": ("copy", "logs/a10/clean_clone_a10/CLEAN_CLONE.txt", "CLEAN_CLONE_a10.txt",
                        "Copied whole; written by the clean clone of the tag a10 from GitHub, "
                        "2026-12-20 22:17-22:42 UTC",
                        "G8: the clone, the imports exit 0, git status empty, the main scene 120 "
                        "frames, run-all-tests exit 0, 'ALL CHECKS: 0 not as they should be'"),
    "clean_clone_a10_run": ("copy", "logs/a10/clean_clone_a10/run_all.out",
                            "clean_clone_a10_run_all.out",
                            "Copied whole; the clone's run-all-tests output, one RESULT line per run",
                            "G8: 183 runs, 3,264 of 3,264 checks, the tools checks and the four "
                            "teaching checks as they should be"),
    "clean_clone": ("copy", "logs/a10/night/clean_clone/CLEAN_CLONE.txt", "CLEAN_CLONE.txt",
                    "Copied whole; written by the clean-clone run of 2026-12-20 02:11-02:29 UTC "
                    "(develop at 50d18a33, from the local repository)",
                    "G8: the clone, the imports exit 0, git status empty, the main scene 120 "
                    "frames, run-all-tests exit 0, 'ALL CHECKS: 0 not as they should be'"),
    "clean_clone_suite": ("copy", "logs/a10/night/clean_clone/suite/SUMMARY.txt",
                          "clean_clone_suite_SUMMARY.txt",
                          "Copied whole; the clone's run-all-tests summary, one RESULT line per run",
                          "G8: 183 runs of 181 suites, 3,264 of 3,264 checks, the tools checks and "
                          "the four teaching checks as they should be"),
    "final_suite": ("copy", "logs/a10/night/suite/SUMMARY.txt", "final_suite_SUMMARY.txt",
                    "Copied whole; the full suite at c2b4f3f1 (the game as exported at 318b6eb7)",
                    "Every suite count shown on a board (night dimming, materials, menus, save "
                    "rules, AI, neutral gear, van health, ...)"),
    "export_run": ("copy", "logs/a10/night/export/RUN.txt", "export_RUN.txt",
                   "Copied whole; the export run's record; the zip re-hashed 2026-12-20 and it "
                   "matches",
                   "G9B: export-pack and export-release exit 0 at 318b6eb7, Blackridge.zip "
                   "854,205,565 bytes, its SHA-256"),
    "exported_app": ("copy", "logs/a10/night/export/exported_app_headless_run.log",
                     "exported_app_headless_run.log",
                     "Copied whole; the exported app's headless run (only the dummy renderer's "
                     "leak note at exit)",
                     "G9B: the exported app launched and ran with no script, shader or loading "
                     "error"),
    "pack_listing": ("derived", pack_summary, "export_pack_listing_summary.txt",
                     "Derived by build/make_reel.py from the full listing, whose size and SHA-256 "
                     "it records",
                     "G9A: 2,488 files; 0 entries from tests, experiments, previews, the benchmark, "
                     "Markdown, Python, Blender or credentials"),
    "preset": ("copy", "game/export_presets.cfg", "export_presets.cfg",
               "Copied whole from the committed preset (no credentials in it)",
               "G9A: the macOS preset's exclude_filter"),
    "fr_final": ("copy", "logs/a10/framerate/at_c2b4f3f1/frame_rate.txt",
                 "frame_rate_final_c2b4f3f1.txt",
                 "Copied whole; measure_frame_rate.gd's summary, windowed, on battery",
                 "G10B: 67.6 FPS on average over 600 s, the slowest second 32"),
    "fr_battery": ("copy", "logs/a10/framerate/battery/frame_rate.txt",
                   "frame_rate_before_c89_battery.txt",
                   "Copied whole; before C89, on battery", "G10B: 9.4 FPS on average"),
    "fr_power": ("copy", "logs/a10/framerate/power/frame_rate.txt",
                 "frame_rate_before_c89_power.txt", "Copied whole; before C89, on power",
                 "G10B: 12.3 FPS on average"),
    "fr_trial": ("copy", "logs/a10/framerate/trials/rainonce/frame_rate.txt",
                 "frame_rate_trial_colliders_once.txt",
                 "Copied whole; the 60 s trial with the lamp rain colliders taken when moved",
                 "G10B: 64.3 FPS on average"),
    "cost_final": ("copy", "logs/a10/sounds2/cost/RUN.txt", "cost_3580266_RUN.txt",
                   "Copied whole; cost_ai.gd x3 and cost_effects.gd at 3580266 (2026-12-18)",
                   "G5A, G10A: a guard's own step 0.0074 ms; per guard 0.021-0.029 ms at 3 men; "
                   "effects in the spread; the game 1.460 ms"),
    "cost_a9": ("copy", "logs/ai/cost/SUMMARY.txt", "cost_a9_SUMMARY.txt",
                "Copied whole; Assignment 9's three cost runs",
                "G10A: a9's own step 0.0073/0.0074/0.0072 ms, per guard 0.013-0.030 ms at 3 men"),
    "audit_before": ("copy", "logs/a10/audit/audit_guard_search_60fps.log",
                     "audit_before_fix.log", "Copied whole; audit_guard_search.gd before R8",
                     "G5B: 5 searches, 634 ticks (10.6 s) inside something solid"),
    "audit_after": ("copy", "logs/a10/audit/after_fix/audit_guard_search_60fps.log",
                    "audit_after_fix.log", "Copied whole; the same audit after R8",
                    "G5B, G11A: 0 ticks inside"),
    "playthrough": ("copy", "logs/a10/night/playthrough/run.out", "playthrough_run.out",
                    "Copied whole; the scripted playthrough at c2b4f3f1 (not a playtest)",
                    "G1A: 'PLAYTHROUGH RESULT: reached the title screen'"),
    "pitch": ("git", ("a8", "pitch/PROJECT-BRIEF.md"), "a8_pitch_PROJECT-BRIEF.md",
              "git show a8:pitch/PROJECT-BRIEF.md, whole", "G12: the four 'will exist' items"),
    "gdd_counts": ("derived", status_counts, "gdd_status_counts.txt",
                   "Derived by build/make_reel.py (the same rule as evidence/count_status.py)",
                   "G3A, B00: 95 rows; 88 tested; 93 played by the author; 14 the author's "
                   "decisions; 2 proposed"),
    "gdd_count_script": ("copy", "youtube/claude-liam-blackridge-gdd/build/count_status.py",
                         "count_status.py", "The counting script itself",
                         "G3A: how the rows were counted"),
    "change_brief": ("lines", ("CHANGE-BRIEF.md", [(22, 117), (119, 125), (176, 185)]),
                     "CHANGE-BRIEF_excerpts.txt", "Exact lines, with the file's SHA-256",
                     "G5A-G5B (§1, §2, A1, R8), G6 (§3), G9A-G9B (§4, P6-P9)"),
    "test_report_final": ("lines", ("TEST-REPORT.md", [(20, 92)]), "TEST-REPORT_final_excerpts.txt",
                          "Exact lines, with the file's SHA-256",
                          "G2D, G5B, G7, G9B, G11A, G11B, G12: the final project's rows, the "
                          "author's notes, the limitations, the pitch ledger"),
    "test_report_saving": ("lines", ("TEST-REPORT.md", [(906, 970)]),
                           "TEST-REPORT_saving_excerpts.txt", "Exact lines, with the SHA-256",
                           "G6: the isolation check, verified on macOS, and the save tests"),
    "performance": ("lines", ("PERFORMANCE.md", [(26, 135)]), "PERFORMANCE_excerpts.txt",
                    "Exact lines, with the file's SHA-256",
                    "G10A, G10B: P9 on the final build, the trials, the cost against a6 and a9"),
    "frictional_capacities": ("lines", ("FRICTIONAL.md", [(16, 28), (1030, 1134)]),
                              "FRICTIONAL_capacities_excerpts.txt",
                              "Exact lines, with the file's SHA-256",
                              "G2A (the game change), V (the five capacities, quoted)"),
    "frictional_rounds": ("lines", ("FRICTIONAL.md", [(607, 636)]),
                          "FRICTIONAL_rounds_excerpts.txt", "Exact lines, with the SHA-256",
                          "G11A: 292 rounds, counted through C87, some found by Claude Code"),
    "frictional_rework": ("lines", ("FRICTIONAL.md", [(506, 532)]),
                          "FRICTIONAL_rework_excerpts.txt", "Exact lines, with the SHA-256",
                          "G12: the 'changed' story item's FRICTIONAL entry"),
    "decisions": ("lines", ("docs/DESIGN_DECISIONS.md", [(27, 27), (86, 87), (104, 108)]),
                  "DESIGN_DECISIONS_excerpts.txt", "Exact lines, with the file's SHA-256",
                  "G4 (C71, C72), G9A (C12), G10B (C89), G3B (C92), C93"),
    "readme_start": ("lines", ("README.md", [(185, 203)]), "README_start_excerpts.txt",
                     "Exact lines, with the file's SHA-256",
                     "G2A: the starting point and how the earlier layers are carried"),
    "submission": ("lines", ("SUBMISSION.md", [(9, 14), (36, 36)]), "SUBMISSION_excerpts.txt",
                   "Exact lines, with the file's SHA-256",
                   "G9B, G11B: the state claimed, the ledger counts, the known limitations"),
    "gdd_excerpts": ("lines", ("GDD.md", [(16, 26), (42, 48), (148, 148), (161, 161),
                                          (198, 198), (240, 240), (259, 263)]),
                     "GDD_context_excerpts.txt", "Exact lines, with the file's SHA-256",
                     "G1A-G1B, G3B, G10B, G11B: rows named on screen beside the displayed "
                     "excerpts"),
    "effects_since_a6": ("derived", lambda: "# git log a6..HEAD -- game/effects/ (read at "
                         + H + ")\n" + git("log", "--format=%h %ad %s", "--date=short",
                                            "a6..HEAD", "--", "game/effects/"),
                         "effects_since_a6.txt", "git log of game/effects/ since the a6 tag",
                         "G2B: 9 commits to game/effects/ since a6: Phase 2 (2026-11-11 to "
                         "11-21, the rain's among them, #330 and #354) and C89"),
    "commits": ("derived", commits, "commits_and_tags.txt", "git log -1 for each cited commit",
                "V and every board that cites a commit or a tag"),
    "tags": ("derived", lambda: "\n".join(f"{t} -> {git('rev-list', '-n1', t).strip()}  "
                                          + git("log", "-1", "--format=%ad %s", "--date=short",
                                                t).strip()[:160]
                                          for t in git("tag", "-l").split()) + "\n",
             "tags.txt", "git rev-list and git log for each tag", "G2A: tags a5 to a9 exist"),
}

SECTIONS = {
    "Status labels": (["G3A", "G3B"], "The four labels and their counts; one row can carry two "
                      "(lines 25-26, shown in G3B)."),
    "1. Name of the game": (["G2A"], "The game change from the 2D horror game, and why the "
                            "repository carries this game's name."),
    "2. Concept": (["G1A", "G1B"], "The concept in one breath (G1A); the five October pillars "
                   "and their statuses (G1B)."),
    "3. Game flow": (["G7", "G4"], "The front menu and pause by keyboard (F3.1, F3.10); the "
                     "missions and the ending's order (F3.2-F3.8)."),
    "4. Game elements and assets": (["G2D"], "The props made for the game (F4.6) and the "
                                    "livelier places (F4.7) as Assignment 10's layer."),
    "5. Main characters": (["G1A", "G4"], "Ethan, Maya and Lily in the concept; the dock worker "
                           "and the unnamed watcher in the story."),
    "6. Story": (["G4"], "The rework into four missions (C71-C77) and the order the design "
                 "requires; displayed excerpt lines 91-93."),
    "7. Gameplay": (["G1A", "G5A", "G3B"], "The core loop (displayed, lines 107-108); stealth "
                    "(F7.4) through the guards; fun and fairness approved by the author (F7.7)."),
    "8. Goal: why the player plays": (["G1A"], "The goal card: Lily safe, Adrian stopped, Ethan "
                                      "facing what he did; one ending."),
    "9. Game mechanics: what the player does": (["G3B", "G7"], "The newest mechanic row (F9.2, "
                                                "the neutral), the jump left out (F9.16), every "
                                                "key named on the controls card."),
    "10. Abilities and power-ups": (["G3B"], "No power-ups by design; the newest row, the van's "
                                    "health (F10.6)."),
    "11. Levels and challenges": (["B01", "G4"], "Four missions, one thread each (B01, G4), "
                                  "and the ending; pacing approved by the author (M6)."),
    "12. Losing or restarting": (["G6"], "Checkpoints and the save rules written first; "
                                 "displayed excerpt lines 178-181; F12.6 tested by the author."),
    "13. Player skills": (["G3B", "G11B"], "Rain driving tested by the author's hand (F13.1); "
                          "fairness against the guards approved (F13.3)."),
    "14. Graphics and styling": (["G2B", "G2C", "G2D"], "Shaders (A14.2), particles (A14.4), "
                                 "animation (A14.5) and the play screen (A14.7) in play; looks "
                                 "approved (A14.8)."),
    "15. Music and sound effects": (["G2D"], "97 sound effects, "
                                    "generated by the author with ElevenLabs; the sound approved "
                                    "(A15.4)."),
    "16. Technical description": (["G5A", "G6", "G8", "G9A", "G10B"], "S16.2 the tree "
                                  "(displayed), S16.3 saving, S16.5 the tests, S16.4 the export "
                                  "(displayed), S16.6 the frame budget, reconciled with the "
                                  "windowed run."),
    "17. Production plan": (["G2A"], "The tags in order; displayed excerpt lines 244-246."),
    "18. Risks and mitigations": (["G11B"], "The signing risk (displayed, line 254), the frame "
                                  "rate, the sounds' licence settled."),
    "19. Open questions and recorded decisions": (["G11B", "G4"], "The author's checks made; "
                                                  "decisions C71 onward."),
    "20. Definition of done": (["G8", "G9B", "G11B"], "The clean clone (displayed, line 272), "
                               "the export (displayed, line 273), the author's playthrough "
                               "done."),
    "Changes since October 19": (["G4", "G5B", "G10B", "G3B"], "Four missions, one thread each (C71), "
                                 "R8 (displayed, line 288), the colliders (C89), the neutral "
                                 "(C92)."),
}


# ------------------------------------------------------------- the builders

def anchor_index(text: str, phrase: str) -> int:
    pos = text.lower().find(phrase.lower())
    if pos < 0:
        raise SystemExit(f"anchor {phrase!r} not in narration: {text[:60]}...")
    return len(text[:pos].split())


def build(bind: bool) -> None:
    gdd_lines = GDD.read_text(encoding="utf-8").splitlines()
    old = {}
    sheet_path = REEL / "beat_sheet.json"
    if sheet_path.exists():
        old = {b["beat_id"]: b for b in json.loads(sheet_path.read_text())["beats"]}
    words = {}
    wpath = REEL / "mp3" / "words.json"
    if bind:
        if not wpath.exists():
            raise SystemExit("--bind needs mp3/words.json (run align.py after the audio)")
        doc = json.loads(wpath.read_text())
        words = {k: (v, doc.get("fps", FPS)) for k, v in doc["beats"].items()}

    beats, excerpts, summary = [], [], []
    for spec in BEATS:
        bid, text = spec["id"], spec["narration"]
        lead, tail = spec.get("lead", 0.0), spec.get("tail", 0.0)
        n = len(text.split())
        prev = old.get(bid, {})
        measured = prev.get("actual_duration_s") if bind else None
        dur = round(measured, 3) if measured else round(lead + n / WPS + PAD + tail + 0.049, 1)

        def at(phrase):
            i = anchor_index(text, phrase)
            if bind and bid in words and i < len(words[bid][0]):
                return round(words[bid][0][i]["startFrame"] / words[bid][1], 2)
            return round(lead + i / WPS, 2)

        props = json.loads(json.dumps(spec["props"]))
        pattern = spec["pattern"]
        if "excerpt" in spec:
            a, b = spec["excerpt"]
            exact = "\n".join(gdd_lines[a - 1:b])
            props = {**{k: props[k] for k in ("title", "section")}, "excerpt": exact,
                     **{k: v for k, v in props.items() if k not in ("title", "section")}}
            excerpts.append({"beat_id": bid, "start_line": a, "end_line": b, "text": exact})
        if pattern in ("GodotDesignBoard", "GodotDesignFigure"):
            props["cues"] = [{"at": at(p), "card": c} for p, c in spec.get("cues", [])]
            props["durationSeconds"] = dur
        elif pattern == "ExecutedData":
            for row, (p, _) in zip(props["rows"], spec["cues"]):
                row["at"] = at(p)
        elif pattern == "LectureEvidenceTable":
            props["cues"] = [round(at(p) / dur, 3) for p, _ in spec["cues"]]
            props["durationSeconds"] = dur
        elif pattern == "ClaudeVerdictArtifact":
            props["lecturePageFrames"] = [0] + [round(at(p) * FPS) for p in spec["pages"][1:]]
            props["durationSeconds"] = dur
        elif pattern in ("ClaudeComposerAsk", "ClaudeTitleOutro", "BrutalistHesitantWriter"):
            props["durationSeconds"] = dur

        shot = {"type": "GRAPHIC", "remotion": {"pattern": pattern, "props": props},
                "show": [{"at": p, "event": e} for p, e in spec.get("show", [])]}
        if prev.get("shot", {}).get("remotion", {}).get("rendered"):
            shot["remotion"]["rendered"] = prev["shot"]["remotion"]["rendered"]
        if spec.get("stills"):
            shot["visual_intent"] = "held frames from the walkthrough's takes, labelled"
            shot["evidence_media"] = [STILL + s + ".png" for s in spec["stills"]]
        beat = {"beat_id": bid, "act": spec["act"]}
        if spec.get("kind"):
            beat["kind"] = spec["kind"]
        if spec["act"] == "BODY":
            beat["design_status"] = spec["status"]
        beat["role_note"] = spec["role"]
        beat["narration_text"] = text
        if lead:
            beat["lead_silence_s"] = lead
        if tail:
            beat["tail_silence_s"] = tail
        beat["shot"] = shot
        if pattern in ("BrutalistHesitantWriter", "ClaudeVerdictArtifact"):
            beat["qc"] = {"sparse_by_design": True,
                          "sparse_reason": "Locked walker bookend (" + pattern + ")."}
        if spec["id"] in TYPE_REGIONS:
            beat["qc"] = {"typography_regions": TYPE_REGIONS[spec["id"]],
                          "typography_fill": "#F9F7F4", "typography_reason": TYPE_REASON}
        beat["voice"], beat["engine"] = "am_onyx", "kokoro"
        beat["words"] = n
        beat["estimated_duration_s"] = dur
        if not measured:
            beat["timing_note"] = EST
        beat["evidence_files"] = ["evidence/" + EVIDENCE_ITEMS[k][2] for k in spec["evidence"]]
        for key in ("audio_file", "actual_duration_s", "audio_notes", "render_duration_s",
                    "build"):
            if key in prev:
                beat[key] = prev[key]
        beats.append(beat)
        summary.append((bid, spec["act"], pattern, n, dur))

    metadata = {
        "title": TITLE, "slug": SLUG, "kind": "godot-gdd", "modifier": "walker",
        "assignment": "Assignment 10, Final Project: From Brief to Export (Film 2, the GDD "
                      "defence)",
        "game": "Blackridge: No Way Back", "game_project": "game/",
        "source_revision": BUILD + " (the export's revision; game/ is identical at c2b4f3f1 and "
                           "50d18a33)",
        "gdd": {"path": "GDD.md", "sha256": sha(GDD), "read_at": H,
                "header": "Revision: the final project (Assignment 10), 2026-12-18; rows "
                          "through C93 added 2026-12-19"},
        "brand": "claude-liam", "channel": "@NikBearBrown", "folderLabel": "@NikBearBrown",
        "greeting": "Namaste, Liam",
        "greeting_note": "hello lexicon: Namaste (Hindi), as in the author's earlier films",
        "persona": "Liam (in for Bear)", "presenter": "Liam (in for Bear)", "in_for_bear": True,
        "audience": "the course's grader and beginners who know a little Godot",
        "register": "Teardown, beginner-first", "engine": "kokoro", "voice": "am_onyx",
        "voice_kokoro": "am_onyx", "palette": "claude", "style_preset": "claude",
        "aspect_ratio": "16:9", "fit": "contain", "fps": FPS, "captions": False,
        "script": "SCRIPT.md draft 2 is the contract (given to this build as approved, "
                  "2026-12-19); script beats over the body-beat word budget are split into "
                  "lettered parts, order and evidence kept (RIFF.md)",
        "footage": "held frames from the walkthrough's 4K takes (captures/a10/takes4k/, scripted "
                   "input through the real controls, from the export's revision), named in "
                   "SHOTLIST.md; none cut yet",
        "approvals": {"narration": {"status": "approved", "reviewer_type": "human",
                                    "reviewed_by": "Narasimha Reddy Valam (the author)",
                                    "reviewed_at": "2026-12-20T10:50:00-05:00",
                                    "note": "the author approved RIFF.md's narration as written "
                                            "('Approve both', 2026-12-20, BUILD-LOG.md); "
                                            "informational, the toolkit does not gate on this "
                                            "record"}},
    }
    sheet_path.write_text(json.dumps({"metadata": metadata, "beats": beats}, indent=1,
                                     ensure_ascii=False) + "\n")

    EVIDENCE.mkdir(exist_ok=True)
    ledger_items = []
    for key, (kind, src, dest, method, supports) in EVIDENCE_ITEMS.items():
        target = EVIDENCE / dest
        if kind == "copy":
            data = (REPO / src).read_bytes()
            origin = src
        elif kind == "git":
            data = git("show", f"{src[0]}:{src[1]}").encode()
            origin = f"{src[0]}:{src[1]}"
        elif kind == "lines":
            data = excerpt_file(src[0], src[1]).encode()
            origin = f"{src[0]} lines " + ", ".join(f"{a}-{b}" for a, b in src[1])
        else:
            data = src().encode()
            origin = "derived"
        if not target.exists() or target.read_bytes() != data:
            target.write_bytes(data)
        ledger_items.append({"path": f"evidence/{dest}", "sha256": sha(target),
                             "source": origin, "method": method, "supports": supports})

    ledger = {
        "schema_version": 1,
        "document": {"path": "GDD.md", "sha256": sha(GDD), "read_at": H,
                     "header_revision": "2026-12-18 (rows through C93 on 2026-12-19)"},
        "sections": [{"heading": h, "beat_ids": ids, "how": how}
                     for h, (ids, how) in SECTIONS.items()],
        "excerpts": excerpts,
        "evidence": ledger_items,
    }
    (REEL / "gdd-evidence.json").write_text(json.dumps(ledger, indent=1, ensure_ascii=False)
                                            + "\n")
    write_docs(summary)
    total_w = sum(s[3] for s in summary)
    total_s = sum(s[4] for s in summary)
    for s in summary:
        print(f"{s[0]:5} {s[1]:8} {s[2]:24} {s[3]:4} words {s[4]:6.1f} s")
    print(f"TOTAL {len(summary)} beats, {total_w} words, {total_s:.1f} s ({total_s / 60:.2f} min)"
          f" at the measured pace; {total_w / 150:.2f} min at 150 wpm")


def write_docs(summary) -> None:
    by = {s[0]: s for s in summary}
    riff = ["# RIFF: " + TITLE, "",
            "Liam's narration for every beat, for the author's approval before any audio "
            "(CLAUDE.md: the author approves each step). Written by Claude Code on 2026-12-19/20 "
            "from the documents named in FACTCHECK.md. The game frames are PLANNED: the "
            "walkthrough's takes were being recorded while this was written, so no frame below "
            "has been seen yet, and each 'visible observation' is what the frame must show, to "
            "be confirmed on the take (SHOTLIST.md). Interpretations name their source; the "
            "next experiments are suggestions, not done.", "",
            "Times are estimates at Kokoro am_onyx's measured pace on the A9 film (about 206 "
            "words a minute); audio is the clock, and build/make_reel.py --bind re-times every "
            "cue to the spoken word.", "",
            "## Narration, beat by beat", ""]
    for spec in BEATS:
        bid = spec["id"]
        riff.append(f"**{bid}** ({by[bid][1]}, {by[bid][2]}, {by[bid][3]} words, about "
                    f"{by[bid][4]:.1f} s)")
        riff.append("")
        riff.append("> " + spec["narration"])
        riff.append("")
    riff += ["## The riff table", "",
             "| Beat | On screen (artifact) | What it must visibly show | Interpretation and "
             "source | Suggested next experiment |", "| :-- | :-- | :-- | :-- | :-- |"]
    for spec in BEATS:
        o, i, x = spec["riff"]
        ex = spec.get("excerpt")
        art = spec["pattern"] + (("" if not ex else f", GDD line {ex[0]}" if ex[0] == ex[1]
                                  else f", GDD lines {ex[0]}-{ex[1]}"))
        riff.append(f"| {spec['id']} | {art} | {o} | {i} | {x} |")
    riff += ["", "## Where the build departs from SCRIPT.md, and why", "",
             "- **Lettered parts.** G1, G2, G3, G5, G9, G10 and G11 are split (G1A, G1B, ...) so "
             "no body beat passes the toolkit's 45-70 word budget and each shows at most one "
             "exact GDD excerpt (verify_gdd.py allows one per beat). Order, content and evidence "
             "are SCRIPT.md's.",
             "- **G1's pillars.** SCRIPT.md paraphrased the pillars as 'realistic night driving, "
             "stealth before force, one compact fight per place'. GDD.md §2 names five others "
             "(atmosphere, cockpit driving, narrative tension, a few polished missions, "
             "achievable systems); the film uses the GDD's words.",
             "- **G8's clone.** The tag a10 does not exist yet. The clone checked is develop at "
             "50d18a33 (game code as at 318b6eb7), from the local repository; the board says so.",
             "- **G10's cost.** The cost scripts last ran at 3580266 (2026-12-18), before C86 to "
             "C93; the board and the narration say so. P9 was measured on the final build.",
             "- **Verdict, PF.** FRICTIONAL.md says the author drafted the shaders before the "
             "brief, and the brief was COMMITTED before any shader (2729c26, then c055037). The "
             "film quotes the author's sentence, not 'written before the shaders'.",
             "- **Verdict, EI.** 'a5 to a10' reads 'tags a5 to a9' until a10 exists.",
             "- **G11A's rounds.** The 292 rounds include faults Claude Code found itself "
             "(marked in FRICTIONAL.md), counted through C87; the board says so.",
             "- **Length.** At the measured Kokoro pace the narration runs about 7 minutes, not "
             "SCRIPT.md's 9 to 10; the toolkit sets length by coverage and measured speech.", ""]
    (REEL / "RIFF.md").write_text("\n".join(riff))

    shot = ["# SHOTLIST: " + TITLE, "",
            "Every beat, its scene and what it shows. Durations are estimates until the audio "
            "exists. Game frames are held frames from the walkthrough's 4K takes "
            "(`captures/a10/takes4k/<take>.mp4`, recorded by "
            "`youtube/claude-liam-blackridge-walkthrough/capture/scripts/run_captures.sh` from "
            "the export's revision, scripted input through the real controls) and are named "
            "below by take and by the walkthrough SCRIPT.md beat they come from. "
            + stills_state() + "", "",
            "| Beat | Act | s (est.) | Scene | What is shown |", "| --- | --- | --- | --- | --- |"]
    for spec in BEATS:
        bid, p = spec["id"], spec["props"]
        what = p.get("title") or p.get("artifactHeading") or p.get("segment") or ""
        if spec["pattern"] == "BrutalistHesitantWriter":
            what = ("typed: " + p["text"].replace("\n", " ") + f" (corrected on screen: "
                    f"'{p['triggerWords']}' to '{p['replacementWords']}'; banner '{p['banner']}')")
        if "excerpt" in spec:
            a, b = spec["excerpt"]
            what += f" · GDD line{'s' if b > a else ''} {a}{'-' + str(b) if b > a else ''} verbatim"
        if p.get("image"):
            what += f" · image `{p['image']}`"
        if spec["pattern"] == "ClaudeComposerAsk":
            what += " · composer: " + p["command"][:70] + "…"
        shot.append(f"| {bid} | {spec['act']} | {by[bid][4]:.1f} | {spec['pattern']} | {what} |")
    shot += ["", "## Stills to cut (one frame each, PNG at the take's native 3420x2148, never "
             "retimed)", "",
             "| Still | Take | Walkthrough beat | The moment | Framing | Cut at | SHA-256 |",
             "| --- | --- | --- | --- | --- | --- | --- |"]
    cut_path = REEL / "media" / "stills" / "stills.json"
    cut = json.loads(cut_path.read_text()) if cut_path.exists() else {}
    for name, (take, wbeat, moment, framing) in STILLS.items():
        got = cut.get(name)
        at = f"{got['take_s']:.2f} s" if got else "not cut yet"
        digest = f"`{got['sha256']}`" if got else ""
        shot.append(f"| `{STILL}{name}.png` | `{take}` | {wbeat} | {moment} | {framing} | {at} "
                    f"| {digest} |")
    shot += ["", "## Composites (built from the stills above; each cell carries a small label: "
             "the layer, 'held frame', the take and time)", "",
             "| Composite | Grid | Cells, in reading order | SHA-256 |", "| --- | --- | --- | --- |"]
    for name, (grid, cells) in COMPOSITES.items():
        got = cut.get(name.removesuffix(".png"))
        digest = f"`{got['sha256']}`" if got else "not built yet"
        shot.append(f"| `{STILL}{name}` | {grid} | " + ", ".join(cells) + f" | {digest} |")
    shot += ["", "Cut by build/cut_stills.py from the takes as padded (their SHA-256 in the "
             "walkthrough's capture/logs/pad_takes.log and coverage.json), the padding cropped "
             "away, nothing scaled or retimed; media/stills/stills.json keeps each image's take, "
             "time, size and hash."]
    shot += ["", "Rules for the cut: pick each frame from the take's log (its FILM and STATE "
             "lines) and record the take time in this table when cut; keep the take's SHA-256 in "
             "the walkthrough's coverage record; label any crop 'crop'; a frame that does not "
             "show its moment is replaced or its cell dropped, never staged. The images go to "
             "`~/Desktop/brutalist.art/runtime/remotion/public/blackridge-gdd/` for the render "
             "and stay listed here with their hashes.", ""]
    (REEL / "SHOTLIST.md").write_text("\n".join(shot))

    cov = ["# GDD-COVERAGE: " + TITLE, "",
           f"Every top-level section of GDD.md (SHA-256 `{sha(GDD)}`, read at `{H}`; its header "
           "says revision 2026-12-18, and rows through C93 were added on 2026-12-19) mapped to "
           "the beats whose narration explains it. No section is excluded. Structural coverage "
           "only: whether the explanation is right is the author's review, and FACTCHECK.md's.",
           "", "| GDD section | Beats | How the narration covers it |", "| --- | --- | --- |"]
    for h, (ids, how) in SECTIONS.items():
        cov.append(f"| {h} | {', '.join(ids)} | {how} |")
    cov += ["", "## The exact excerpts on screen", "",
            "| Beat | GDD lines | Excerpt (start) |", "| --- | --- | --- |"]
    gl = GDD.read_text(encoding="utf-8").splitlines()
    for spec in BEATS:
        if "excerpt" in spec:
            a, b = spec["excerpt"]
            cov.append(f"| {spec['id']} | {a}{'-' + str(b) if b > a else ''} | "
                       f"{gl[a - 1][:70].replace('|', '/')}… |")
    cov += ["", "## The document's own drift, reconciled on screen or in FACTCHECK.md", "",
            "- The status-label definition (line 20) cites the suite of `f3656fd` (177 of 177); "
            "S16.5 (line 239) says 183 of 183; the final suite at `c2b4f3f1` ran 183 runs of 181 "
            "suites. The film cites the final suite.",
            "- Line 13 and §19 say decisions run C01 to C83; DESIGN_DECISIONS.md now runs to C93. "
            "The film cites C84 to C93 where they apply.",
            "- S16.6 (line 240) and the risk row (line 252) predate the windowed frame-rate run of "
            "2026-12-19; G10B shows that run and says what is still not measured (the GPU's share "
            "alone).",
            "- S16.4 (line 238) points at the first export (`logs/a10/export`); G9A and G9B show "
            "the latest, at `318b6eb7` (`logs/a10/night/export/`).",
            "- Line 48 counts 175 suites, an older figure.", ""]
    (REEL / "GDD-COVERAGE.md").write_text("\n".join(cov))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--bind", action="store_true", help="time cues from mp3/words.json")
    build(ap.parse_args().bind)
