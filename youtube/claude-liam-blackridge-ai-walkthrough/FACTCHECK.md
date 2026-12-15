# FACTCHECK — How Does a Guard Decide?

Every narrated claim and on-screen number, with the record it comes from. Code is read verbatim
from the repository by `build/build_sheet.py` (file, first and last line); log lines are read
verbatim from the run logs it names. Footage is the 4K takes in `capture/` (`coverage.json`).

| Beat | Claim | Source |
| --- | --- | --- |
| B00 | A behaviour tree written from scratch; six guards in two missions; F3; four exercises that fail until right. The prompt is a reconstruction | `game/shared/ai/behaviour_tree/`; `escape.gd` (3 guards), `hangar_encounter.gd` (3 men); `project.godot` `ai_debug` (F3); `teach/*/tests/` (4 checks); the brief `e7577cc` |
| B01 | Six guards, two missions, a fresh choice every tick | `patrol_guard.gd`, `armed_guard.gd`: the tree ticked in `_physics_process` |
| B02 | The guard stops and turns the moment he sees Ethan | `capture/ai_m2.mp4` 68.9 s ("NOTICED at 15.0 m; state notice", `capture/logs/ai_m2.log`) |
| B03 | Five behaviours may need twenty arrows | 5 × 4 = 20 ordered pairs (a state machine with a transition from every state to every other); the guard's branches in `armed_guard.gd` |
| B04 | Asked sixty times a second | physics at 60 ticks a second (Godot default; the tree ticks in `_physics_process`) |
| B05 | Three answers; RUNNING means "ask again next tick" | `bt_node.gd` (`SUCCESS`, `FAILURE`, `RUNNING`) |
| B06 | A Sequence stops at the first child that isn't finished, resumes a RUNNING one | `sequence.gd:10-20` |
| B07, B08 | A Selector starts at the top every tick, stops at the first child that doesn't fail; a higher branch takes over the same tick | `selector.gd:13-26`; `test_ai_priority.gd` R4 2/2 |
| B09 | Full in 1 s at 10 m; faster closer or running; drains | `suspicion_meter.gd` (1.0/s from 5 m, 2.0/s at 0 m, ×1.5 running, drain 0.5/s); `test_ai_meter.gd` 8/8 |
| B10 | Isla, GDC 2005: Halo 2's AI as a hierarchy of about fifty behaviours, a "behavior DAG"; usually cited for behaviour trees | Game Developer (Gamasutra), "GDC 2005 Proceeding: Handling Complexity in the Halo 2 AI", 11 March 2005; checked 2026-12-12 (`SOURCES.md`). The film claims nothing more about Halo 2 |
| B11 | The four objectives | `CHANGE-BRIEF.md` §3, the author's words, verbatim on screen |
| B12 | F3 shows the tree's rows coloured by answer, the meter, the cone | `ai_debug_view.gd`; `test_ai_debug.gd` 3/3; `capture/ai_m2.mp4` |
| B13 | Notice turns green and Patrol is not asked; he stops and turns the same tick; Ethan backs away | `capture/ai_m2.mp4` 68.9-69.3 s; `test_ai_stealth.gd` R6 |
| B14 | Past a third, Investigate: walk there, look 4 s, back to the round | `patrol_guard.gd` (INVESTIGATE_AT 0.3, SEARCH_SECONDS 4.0); `capture/ai_m2.mp4` 69.3-95.1 s; `test_ai_stealth.gd` R8, R9 |
| B15 | Running heard within 6 m; investigate; seen; caught; the escape starts again | `patrol_guard.gd` (HEARING 6.0); `capture/ai_m2h.mp4` ("HEARD: true at 5.9 m … CAUGHT: true … the escape starts again", `capture/logs/ai_m2h.log`); `test_ai_stealth.gd` R10 |
| B16 | Alert, then Attack past half the meter, Attack above Alert; Ethan fires only at a man already after him | `armed_guard.gd` (ATTACK_AT 0.5, branch order); `capture/ai_m3.mp4` (`capture/logs/ai_m3.log`); the player's rule in `tools/captures/film_ai_guards.gd` |
| B17 | The Selector returns at the first child that doesn't fail | `selector.gd:13-26`, verbatim |
| B18 | Alert on the tick first seen; Attack on the tick the meter reaches 0.5 | `logs/ai/after/test_ai_priority_60fps.log`, verbatim |
| B19 | The Sequence returns RUNNING and resumes `_current` | `sequence.gd:10-20`, verbatim |
| B20 | The walk stays RUNNING until he arrives; then Wait, 1 s | `capture/ai_teach_solution.mp4`; `teach/solution/actors/walk_to_point.gd`, `guard_brain.gd` |
| B21 | The meter adds rate × delta; 1 s at 60 or 30 ticks | `suspicion_meter.gd:18-32`, verbatim; `test_ai_meter.gd` at 60 and 30 |
| B22 | Per tick: right at 60, twice as slow at 30; `--fixed-fps 30` leaves physics at 60; the author's catch | the mutation, `logs/ai/step6a_mutation/` (4/8: passes at 60, fails at 30); the probe of 2026-12-11 (`teach/DEBUGGING.md` entry 3); `SOURCES.md` contributions |
| B23 | Pins recorded before; three slips of a tick or two fixed in the code; 2844 checks pass; about 0.03 ms per guard per frame of 16.7 | `87bbd6f` (pins 7/7), `6eed267` (the three drifts); `logs/ai/after/SUMMARY.txt` (2844/2844); `logs/ai/cost/SUMMARY.txt` (0.013-0.030 ms at 3 men) |
| B24 | In the starter (Exercises 1-2 solved) he steps once, then waits a second | `capture/ai_teach_starter_e3.mp4`; the starter's `walk_to_point.gd` returns SUCCESS after one step |
| B25 | The check says he stopped 9.98 m short, with the hint | `logs/ai/exercises/starter_with_earlier_solved/starter_e3_check_walk_60fps.log`, verbatim |
| B26 | Two lines fix it; both lines pass | `teach/solution/actors/walk_to_point.gd:11-16`; `logs/ai/exercises/solution/solution_check_walk_60fps.log` (2/2) |
| B27 | The challenge: Investigate in the starter | `teach/TUTORIAL.md` §7; `patrol_guard.gd` |
| B28 | A check proves behaviour, not understanding; no tryout yet | the handout; `teach/REPORT.md` §4 |
| B29 | Who did what; next: pathfinding; the revision | `SOURCES.md` contributions; `teach/REPORT.md` limits; game and teach/ at `768358f` |
| B30 | The verdict | the rows above; `TEST-REPORT.md` HUMAN CHECKS open |
