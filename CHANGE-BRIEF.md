# CHANGE-BRIEF.md: Game AI, taught (Assignment 9)

**Date:** 2026-12-11
**Status:** DRAFT, not committed. Claude Code drafted every section except §3 and §6, which are the
author's to write in their own words (the handout: "You write the learning objectives, the exercise
designs, and the tutorial's explanations, in your own words"). The author reviews the whole brief,
then it is committed before any build step. Later changes go only in dated revisions at the end.
Assignment 7's brief stays in history at tag `a7` (`git show a7:CHANGE-BRIEF.md`).

**The choice, the author's (2026-12-11):** "go with your recommendation, behaviour tree with
suspicion meter". Values marked † are Claude Code's proposals for the author to check.

**Relation to Assignment 8:** the pitch (`pitch/PROJECT-BRIEF.md`) was the game itself, not a
teaching package or an AI system. This assignment delivers the pitch's "one compact fight" and the
guards D6 set aside for it (`docs/PHASE_BRIEF.md:3870`, `docs/ROADMAP.md:67`).

**The repository:** `blackridge-no-way-back`, not `walker-…`. Games changed before Assignment 4
(FRICTIONAL.md, "2026-10-28 — Changing games for the final"; `docs/ROADMAP.md` §12). The game is in
`game/`, not the handout's `godot/`.

## 1. The technique

**What it is.** A behaviour tree, written from scratch in GDScript (Godot 4.7.2 has none built in),
fed by a suspicion meter.

- **The tree** decides what a guard does. Every tick it is walked from the root, and each node
  answers with one of three results: SUCCESS, FAILURE, or RUNNING (still working, ask me again next
  tick).
  - A **Selector** tries its children in priority order until one does not fail.
  - A **Sequence** runs its children in order until one does not succeed.
  - **Conditions** check something ("do I see him?").
  - **Actions** do something over time ("walk to the next patrol point").
  - Because the tree is walked from the top every tick, a higher-priority branch (he is seen) takes
    over from a lower one (patrol) the tick it becomes true.
- **The suspicion meter** turns what a guard perceives into a number from 0 to 1. It rises while
  Ethan is in the guard's sight cone with nothing solid between them, faster when he is near or
  running, and drains when he is out of sight. The tree's conditions read the meter, never the raw
  raycast, so "a glimpse" and "a long look" lead to different branches.

**Why it is worth teaching.** Behaviour trees are a standard way games organise NPC decisions; Halo 2
is the case usually cited (Isla, GDC 2005: to be checked against the source before the film or the
tutorial quotes it). They make priorities visible and scale better than one state machine with a
transition from every state to every other. A learner who finished Assignment 7 has built a state
machine for the player; this is the next step: a character the player does not control, deciding
for itself.

**Where it does real work.** It replaces the guards' decision code, not their places, routes, models
or the missions' rules (D6):

| Scenario | Guards | What decides today | What the tree adds |
| :-- | :-- | :-- | :-- |
| **Mission 2, the escape (stealth)** | 3 unarmed patrol guards (`patrol_guard.gd`), placed by `escape.gd` | Nothing: they only walk and turn; `escape.gd:107-121` counts how long each one sees Ethan and decides "caught" | The meter moves into the guard; a guard who glimpses Ethan stops and turns to him, and if he slips out of sight, goes to where he was last seen, searches, then walks back to his round |
| **Mission 3, the hangar (combat)** | 3 armed men (`armed_guard.gd`), placed by `hangar_encounter.gd` | A flat string state machine, `armed_guard.gd:203-221` (patrol, alert, chase, attack, down) | The same five behaviours as a tree, fed by the meter instead of an instant "seen" |

Who decides what stays as now: the guards decide only what they do; the missions still decide when
Ethan is caught (`escape.gd`) or hurt (`hangar_encounter.gd`), from what the guards report.

## 2. The learner

**Draft for the author to check:** a student who has finished this course's first seven assignments.
- **Knows:** GDScript in Godot 4, nodes and scenes, `_physics_process` and `delta`, signals, running
  a headless test through a wrapper, and a hand-written state machine (Assignment 7's player).
- **Does not know:** how to make a character decide for itself, what a behaviour tree is, what
  RUNNING means, or how to keep an AI deterministic enough to test.
- **Has:** Godot 4.7.2 on a laptop and the repository; no other part of the game is needed
  (`teach/` opens on its own).

## 3. Learning objectives (the author's)

Written by the author (2026-12-11), pasted as given. The author asked for each to start "After the
tutorial, the learner can…", so "Making"/"Setting" became "make"/"set"; no other word is changed.
The check files' names are Claude Code's. Agents do not edit this section.

| # | After the tutorial, the learner can… | Exercise | Check |
| :-- | :-- | :-- | :-- |
| O1 | make a behaviour tree using selector, sequence and the three return statuses. | E1 | `check_tree.gd` |
| O2 | make the guard notice the player and increase or decrease the suspicion meter based on what the guard sees. | E2 | `check_meter.gd` |
| O3 | make the guard finish walking to a point before moving on to the next action. | E3 | `check_walk.gd` |
| O4 | set the priority of behaviours so the guard stops patrolling when it notices the player. | E4 | `check_priority.gd` |

## 4. The implementation specification

### 4.1 Observable rules

Each rule is measurable; "one tick" is one physics tick (1/60 s, §8.2). Distances are flat (x, z).

**Both guard types**
- **R1 Patrol.** With suspicion at 0 and nothing heard, a guard walks his route at 1.4 m/s and waits
  at its ends (Mission 2: each guard's `wait` in `escape.gd`'s `GUARDS`; Mission 3: 2.5 s), as now.
- **R2 The meter rises.** While Ethan's chest is inside a guard's cone with nothing solid between
  them, suspicion rises by `rate × delta` each tick. `rate` is 1.0 per second from 5 m out to the
  cone's edge, rising to 2.0 per second at 0 m†, and × 1.5 while Ethan moves faster than 2.5 m/s
  (running)†.
  - Cones as now: Mission 2 15 m and 50° either side; Mission 3 25 m and 60°.
  - At 10 m, standing, a full meter takes 1.0 s: the same as Mission 2's `CATCH_AFTER` today, so
    `test_escape.gd` E4 and E14 hold unchanged.
- **R3 The meter falls.** Out of sight, suspicion falls by 0.5 per second to 0, as Mission 2's
  `FORGET_RATE` does today.
- **R4 Priority.** The tree is walked from the root every tick; a branch higher in it takes over
  from a lower one on the same tick its condition becomes true.
- **R5 Determinism.** The same scenario, seed and inputs give the same guard positions, meters and
  branches, tick for tick, on two runs; the debug view on or off changes none of them.

**Mission 2's patrol guards (stealth; the guards are unarmed, C51)**
- **R6 Notice.** Suspicion above 0: within one tick the guard stops and turns toward Ethan.
- **R7 Caught, as now.** `escape.gd` reads each guard's meter: full (1.0 s of sight at 10 m) or Ethan
  within 1.5 m, he is caught. The mission keeps that rule; the guard only reports.
- **R8 Investigate.** Suspicion at or above 0.3† and Ethan out of sight: within one tick the guard
  leaves his route and walks to the point where he last saw Ethan.
- **R9 Search.** There, he stands and looks left and right for 4 s†, then walks back to the
  nearest point of his route and resumes it (R1).
- **R10 Hear.** Ethan running (faster than 2.5 m/s) within 6 m† of a guard who cannot see him: the
  heard point becomes the place to investigate (R8), with suspicion raised to 0.3†.

**Mission 3's armed men (combat)**
- **R11 Alert.** Suspicion above 0: within one tick the man stops and turns toward Ethan (as now,
  `alert`).
- **R12 Attack.** Suspicion at or above 0.5 (0.5 s at 10 m, as `NOTICE` is today), Ethan seen and
  within 18 m: he stands and fires every 1.1 s, the first shot 0.7 s after (as now).
- **R13 Chase and search.** Seen but beyond 18 m, or a shot heard within 150 m, or Ethan lost for
  1.2 s: he runs to the last known point, searches 5 s, then walks back to his round (as now).
- **R14 Down.** Two body hits or one to the head: down, and the tree never runs for him again
  (as now).
- **R15 The words stay.** `state` still reads "patrol", "alert", "chase", "attack" or "down", taken
  from the running branch, so `hangar_encounter.gd`'s `on_them()` and `test_hangar.gd` read it
  unchanged.

**The debug view**
- **R16 Toggle.** A new input action, `ai_debug` on F3†, shows and hides it; it starts hidden. Over
  each guard: the path of running nodes (green SUCCESS, red FAILURE, yellow RUNNING), the meter as a
  bar, the sight cone, and a marker at the last known or heard point.
- **R17 It only reads.** The view reads the tree and the meter and writes nothing (R5 covers it).

### 4.2 Boundaries

Unchanged: Ethan's movement and his animations' one writer (`driver.gd`, Assignment 7), collision
layers and shapes, every existing input action, the guards' models, places and routes (D6), the
missions' rules and numbers (`CATCH_AFTER`, `NEAR`, the warning, health, damage, the hit chances,
`FIRE_EVERY`), the save rules, the Assignment 5 shaders (`game/shaders/`), the Assignment 6 effects,
and every existing test and its expectations, apart from predicted re-pins (§4.5), each in its own
commit.

The only changes outside the new files: the guards' decision code is replaced by the tree;
`escape.gd` reads each guard's meter instead of counting sight itself; `project.godot` gains
`ai_debug` (a new control, needing the author's OK, which approving this brief gives); and
`scripts/run-test.sh` gains `GODOT_PROJECT` (default `game`), so the same wrapper runs the starter
and the solution.

Each guard's `AnimationPlayer` has one writer: the guard's own script, through its actions.

### 4.3 The evidence split

| Rule | Checked by | How |
| :-- | :-- | :-- |
| R1 | headless | the patrol test: a guard left alone walks his route and waits at its ends, measured over time |
| R2, R3 | headless | the meter test: Ethan placed at set distances, standing and running, at 60 and at 30 physics ticks per second (`Engine.physics_ticks_per_second`, set in the test; `--fixed-fps` alone leaves physics at 60, probed 2026-12-11, §6 E2); the meter's fill time within one tick of the rule; out of sight it drains |
| R4 | headless | the priority test: a patrolling guard sees Ethan; the branch changes on the same tick |
| R5 | headless | the determinism test: a scripted scenario run twice, and once with the debug view on; per-tick positions, meters and branches identical |
| R6, R8, R9 | headless | the stealth test: by real key presses (`Input.parse_input_event`), Ethan steps into a cone and out again; the guard turns, walks to the last-seen point, searches, returns |
| R7 | headless | `test_escape.gd` unchanged (E4, E5, E6, E14) |
| R10 | headless | the hearing test: Ethan sprints behind a guard by key presses; the guard investigates |
| R11-R15 | headless | `test_hangar.gd` unchanged (H4, H6), plus the combat test: alert, attack, chase from a heard shot, search, return, down |
| R16 | headless + human | headless: F3 by a real key event shows and hides the view. Human: does the view show the decision the tests assert? (TEST-REPORT, HUMAN CHECK) |
| R17 | headless | the determinism test (R5) |
| All | human | the author plays both missions several times: does it do its job, and do the boundaries hold? |

No test calls a guard's tree or decision function directly: every test runs the real game loop,
moves Ethan by key presses where the player acts (or places him, as `test_escape.gd` does, where
the test is about a guard's perception, labelled so), pins the frame rate, and seeds every random
number generator.

### 4.4 The budget

- **Agents:** the design allows 3 guards at once (each encounter has 3). The price is also taken at
  24 guards, a stress case, to show how it scales.
- **Budget:** at 60 fps (16.7 ms a frame), the tree and the meter together take at most
  **0.10 ms per guard per tick**†, so 0.3 ms at 3 guards, under 2% of the frame. Animation and
  drawing are not counted.
- **How it is measured (the handout's method, Assignment 6's script as the model):** an empty-scene
  baseline, then each case after 60 warm-up frames for 300 timed frames, three repeats in three
  fresh processes, all at `--fixed-fps 60`, the debug view off. Cases: empty scene; the encounter
  with its guards frozen; the same with them thinking. Per-guard cost = (thinking − frozen) ÷ guards,
  cross-checked by timing the tree's tick directly.

### 4.5 Predicted re-pins

- **`test_escape_route.gd` R1** (the test bot that wins the escape by keys) may now be noticed and
  investigated (R8). If so, the bot's route changes, not the rule, in its own commit.
- Every other existing test is predicted unchanged. A change anywhere else is a failure to explain,
  not to re-pin.

## 5. Pins before the change

Before the guards change, a pin test records what they do today, committed on its own:
- a Mission 2 guard's round over 60 s (positions every second);
- a Mission 3 man's patrol, alert, attack and chase from set scenarios (state and position per
  tick).

The change then shows exactly which numbers moved, and the re-pin, if needed, is its own commit.

## 6. The exercise plan (the author's)

Written by the author (2026-12-11), pasted as given. Lines marked **[Claude Code]** are not the
author's words: the author asked Claude Code to choose E1's measurable scenario and to make E2's
check catch a wrong use of `delta`. Agents do not edit the author's lines.

**E1 — Behaviour tree (O1)**
- Starter gives: A guard with patrol points and incomplete selector and sequence functions.
- Learner writes: How selector and sequence go through their children and return the correct
  status.
- Check: The guard picks the correct behaviour based on the situation.
  - **[Claude Code]** Measured as: the guard walks from point A to point B, waits there 1 s and walks
    back; when the player steps into his sight 8 m ahead, within 0.5 s he stops and turns to face
    her within 15°; when she steps out of sight, within 0.5 s he walks his round again. E1's scene
    uses a ready-made "can see the player" condition, not the meter, so E1 does not depend on E2.
- Error hint: Check when the selector and sequence should stop going through their children.

**E2 — Suspicion meter (O2)**
- Starter gives: A guard that can see the player but the suspicion meter doesn't change.
- Learner writes: How the meter increases when the guard sees the player and decreases when it
  doesn't.
- Check: The meter fills in one second at 10 metres and goes back to zero after two seconds out of
  sight.
  - **[Claude Code]** Run twice, at 60 and at 30 physics ticks per second (set inside the check with
    `Engine.physics_ticks_per_second`). `--fixed-fps` alone does not catch the mistake: probed on
    2026-12-11, at `--fixed-fps 30` physics still ticks 60 times a second, so a meter adding 1/60
    per tick and one adding `delta` both read 1.98 after 2 s; with physics at 30 ticks per second
    they read 0.50 and 1.00.
- Error hint: Check if delta is being used while updating the meter.

**E3 — Walking action (O3)**
- Starter gives: A guard that starts its next action even before reaching the patrol point.
- Learner writes: When the action should return RUNNING and when it should return SUCCESS.
- Check: The guard reaches the patrol point before starting to wait.
- Error hint: Check if the action is returning SUCCESS before reaching the point.

**E4 — Behaviour priority (O4)**
- Starter gives: A guard with all the behaviours working but in the wrong order.
- Learner writes: The order in which the behaviours should be checked.
- Check: The guard stops patrolling and turns towards the player within one physics tick.
- Error hint: Check if patrolling has higher priority than noticing the player.

**Order: the author's choice A (2026-12-11).** The exercises are done in order, E1 to E4, in one
starter project, so the tutorial stays beginner-friendly and no code is duplicated. A later check
whose earlier exercise is not done yet first says so ("Finish E1 first: …"), as an assertion.

**Proof that each check fails for its own reason ([Claude Code], verified against the handout: it
requires a failure "on an assertion" with a teaching message, "a script error is the wrong reason",
and does not require independent exercises).** Each check gets three recorded runs in
`logs/ai/exercises/`:
1. the untouched starter: FAIL;
2. a temporary copy of the starter with only the earlier exercises solved, never committed to
   `teach/starter/`: FAIL, on the check's own assertion;
3. the solution: PASS.

## 7. Predictions

### 7.1 Predicted learner challenges (compared with the tryout in `teach/REPORT.md`)

| # | Challenge | Why we expect it |
| :-- | :-- | :-- |
| L1 | Mixing up Selector and Sequence ("or" and "and"), so patrol wins over chase | Both just "run children in order"; the difference is when they stop |
| L2 | An action that returns SUCCESS instead of RUNNING while still walking, so the sequence moves on too early and the guard skips ahead | RUNNING has no equivalent in code they have written before |
| L3 | Forgetting that a higher branch interrupting a running one must reset it, so the guard resumes a stale walk afterwards | Interruption is invisible until it goes wrong |
| L4 | Filling the meter per frame instead of by `delta`, so it fills at a different speed at another frame rate | Assignment 7 timed in frames; this one times in seconds |

### 7.2 Predicted failures in the implementation

| # | Failure | The check that catches it |
| :-- | :-- | :-- |
| F1 | A Sequence that restarts from its first child every tick instead of resuming the running one: a patrol guard jitters at his first point | the patrol test (R1): distance walked over 20 s |
| F2 | The meter counted per tick or per frame instead of by `delta`: fill time changes with the tick rate | the meter test at 60 and 30 physics ticks per second (R2) |
| F3 | The debug view changes a decision (an extra raycast, an extra draw from a random generator) | the determinism test, view on and off (R5, R17) |
| F4 | The tree writes game state (sets "caught" itself, or moves Ethan) | the structure test: no tree script writes outside its guard; `escape.gd` alone emits `caught` |
| F5 | A Godot 3 name (`deg2rad`, `PoolVector2Array`, `yield`) | a failing check, or the class reference |
| F6 | An unseeded `randi()` in a decision: runs differ | the determinism test (R5) |

## 8. Questions from the handout

1. **Is the technique built into Godot?** No. Godot 4.7.2 has no behaviour tree; every node class is
   ours, in GDScript, so the tutorial shows the whole mechanism, not a wrapper around a built-in.
   The guards' movement stays straight-line steering as now; Godot's navigation is not used.
2. **On which clock does the AI decide, and at what cost?** Every physics tick (60 Hz): perception,
   the meter and the tree tick together in the guard's `_physics_process`, the same clock as their
   movement and as `escape.gd`'s catch, so nothing reads a value a tick old. A tree a few nodes deep
   ticked 60 times a second for 3 guards is small; §4.4's budget is 0.1 ms per guard and the price
   is measured, not assumed. The guards' `AnimationPlayer`s run on the process tick as Assignment
   7's players do; the tree only asks for a clip, so a clip change lands on the next process frame,
   at most one frame later.
3. **What makes it deterministic enough to test?** A pinned frame rate (`--fixed-fps`), the physics
   tick as the only clock, each guard's own `RandomNumberGenerator` seeded from its name (as
   `armed_guard.gd` does now) and no global `randi()`, fixed spawn points and routes, and Ethan
   moved by key events or placed at fixed points.
4. **Which objectives can a headless check verify, and which only a learner?** A check can verify
   that the learner's code makes a guard behave as the rule says. Only a real learner can show that
   they understood why: that they can explain why a branch won, predict what a changed tree will do,
   or design a tree for a behaviour the tutorial never showed (the challenge). The tryout and the
   fresh-clone walkthrough carry those.

## 9. What gets built (file plan)

- `game/shared/ai/behaviour_tree/`: the node classes (base, Selector, Sequence, Condition, Action)
  and the meter, used by both guard types.
- `game/features/characters/patrol_guard/` and `syndicate_man/`: each guard's tree and its leaf
  conditions and actions beside the guard.
- `game/features/ui/ai_debug/`: the debug view.
- `game/tests/`: the pins, one test per rule group (§4.3), and the cost script `cost_ai.gd`.
- `teach/solution/` and `teach/starter/`: two standalone Godot projects, greybox only (boxes and
  capsules), one scene per scenario (stealth, combat), the technique and its checks in `tests/`;
  `teach/TUTORIAL.md` (the author), `teach/DEBUGGING.md`, `teach/REPORT.md`, a licence for `teach/`.
- `logs/ai/`: every run's log, both projects' check logs kept.

## 10. The film

Explain → Show → Try, at most 15 minutes, made with the course's Brutalist godot-walkthrough
workflow (walker modifier) for Show. **Its script is approved by the author before anything is
captured or rendered** (the author, 2026-12-11). Windowed captures only with the author's OK.

## 11. Open items

- The learner (§2): the author's check.
- Every † value.
- Where the course's module material on behaviour trees and the Walker examples are, if the author
  has them locally.
- Who does the tryout, and when.
- The due date.

## Revisions

**2026-12-12, R16 (the debug view), from the film's 4K frames (Claude Code's decision while
building the film the author approved; `teach/DEBUGGING.md` entry 16).**
- **What the frames showed:** the rows over a guard were 3D labels and overlapped at a distance,
  and a far guard's rows covered a near guard's.
- **R16 now reads:** over each guard within 30 m of the camera, a panel on screen pinned above
  his head shows his name and branch, his meter and his tree's rows coloured by this tick's
  answers; guards farther away show only their cone and marker.
- **The test:** `test_ai_debug.gd` checks exactly that: a panel over every near guard, none over
  a far one, the rows and the cones. R17 (the view changes no decision) is unchanged:
  `test_ai_determinism.gd` 6/6.

**2026-12-12, R16 again, from the film's second 4K takes (Claude Code's decision; `teach/DEBUGGING.md`
entry 18).** Two near guards in line with the camera put their panels in the same place, and the
text read doubled. R16 adds: no panel covers another; the nearest guard's panel keeps its place
and a farther one moves beside it. `test_ai_debug.gd` checks it (failed on the old view, 4/4 now).
The same takes showed a man who was down with his panel still reading "Attack RUNNING": his tree
had stopped, so its last answers looked current. R16 adds: once a guard's tree stops running, his
rows show no answers. `test_ai_combat.gd` checks it with F3 shown (failed on the old view, 5/5
now; `teach/DEBUGGING.md` entry 19).
