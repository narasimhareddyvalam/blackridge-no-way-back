# Pedagogical report: teaching a guard's behaviour tree

**Status (2026-12-12):** draft by Claude Code, for the author to check and complete. The
learning objectives are the author's (`CHANGE-BRIEF.md` §3), and so are the exercise designs
(§6). The tryout has not happened yet. Until a real person works an exercise, every claim here
about how well the teaching works is **predicted**, not observed.

## 1. The learner, the objectives, and the order

**The learner** (`CHANGE-BRIEF.md` §2, Claude Code's draft, for the author to check): a student
who has finished this course's first seven assignments.
- **Knows:** GDScript in Godot 4, nodes and scenes, `_physics_process` and `delta`, signals, and
  running a headless test through a wrapper. They have built a state machine for the player
  (Assignment 7).
- **Does not know:** how to make a character decide for itself, what a behaviour tree is, what
  RUNNING means, or how to keep an AI deterministic enough to test.

**The objectives** (the author's words):

| # | After the tutorial, the learner can… | Exercise and check |
| :-- | :-- | :-- |
| O1 | make a behaviour tree using selector, sequence and the three return statuses. | E1, `check_tree.gd` |
| O2 | make the guard notice the player and increase or decrease the suspicion meter based on what the guard sees. | E2, `check_meter.gd` |
| O3 | make the guard finish walking to a point before moving on to the next action. | E3, `check_walk.gd` |
| O4 | set the priority of behaviours so the guard stops patrolling when it notices the player. | E4, `check_priority.gd` |

**The order** (Claude Code's reading of the author's choice A, for the author to confirm or
rewrite):
- **E1 first:** the Selector and the Sequence are what everything else runs on; until they work,
  nothing in the guard moves.
- **E2 stands alone:** the meter is perception, not decision, so it can be done before or after
  E1.
- **E3:** RUNNING only makes sense once a Sequence exists to wait on it.
- **E4 last:** priority is about how branches relate, so it needs whole branches that work.

The author chose to keep the exercises in order in one starter (choice A, 2026-12-11), so the
tutorial stays beginner-friendly and no code is duplicated. Each check still fails for its own
reason; §3 shows the evidence.

## 2. The implementation

### Architecture

```mermaid
flowchart LR
    subgraph guard["A guard, every physics tick (60 Hz)"]
        look["look: cone + ray to the chest"] --> meter["suspicion meter (delta)"]
        meter --> board["board: seen, distance, delta, tick"]
        board --> tree["behaviour tree, ticked from the root"]
        tree --> act["actions move, turn, play clips, fire"]
    end
    mission["the mission: escape.gd / hangar_encounter.gd"] -->|reads meter, state, shots| decide["caught? hurt? retry?"]
    guard -.->|reads only| debug["debug view (F3)"]
```

- **The core:** `game/shared/ai/behaviour_tree/` (base node, Selector, Sequence, Condition,
  Action, Wait) and `game/shared/ai/suspicion_meter.gd`, written from scratch. Godot 4.7.2 has
  no behaviour tree.
- **Two scenarios in the game:**
  - Mission 2's three unarmed patrol guards (Notice, Investigate, Patrol). The escape decides
    "caught" from their meters.
  - Mission 3's three armed men (Attack, Alert, Chase, Patrol). The encounter turns their shots
    into damage.
- **The debug view (F3):** for each guard, the branch path with this tick's answers, the meter,
  the cone, and the last-seen point. It only reads.
- **One clock:** perception, the meter and the tree tick together in each guard's
  `_physics_process`, the same tick as his movement and as the mission's catch.
- **Determinism:** each armed man draws from his own `RandomNumberGenerator`, seeded from his
  name, and there are no global random calls. The frame rate is pinned. The same inputs give the
  same run tick for tick, with or without the debug view (`test_ai_determinism.gd`).

### Measured cost

`game/tests/cost_ai.gd` uses the handout's method:
- an empty-scene baseline, then 60 warm-up and 300 timed frames per case, at `--fixed-fps 60`;
- three fresh processes; the debug view off;
- on the author's MacBook Air M4, headless, so only the CPU's share is measured.

| | Run 1 | Run 2 | Run 3 | Budget |
| :-- | --: | --: | --: | --: |
| Per man per frame, 3 men (the design's most) | 0.030 ms | 0.025 ms | 0.013 ms | 0.1 ms |
| Per man per frame, 24 men (stress; 11 attacking) | 0.028 ms | 0.029 ms | 0.026 ms | 0.1 ms |
| One man's own step, timed directly | 0.0073 ms | 0.0074 ms | 0.0072 ms | |

The frame figures include a man's animation and aiming arms; the direct step does not. With
3 men the difference from frozen men is close to the frame's own variation, which is why the
three runs spread from 0.013 to 0.030 ms. At 3 men, the AI costs well under 1% of a 16.7 ms frame.

### Limits

- **Movement:** the guards walk in straight lines and have no collision. There is no pathfinding
  (A* is left for the final project). A guard only walks to a sound he can reach in a straight
  line; otherwise he looks from where he stands.
- **Perception:** one ray to the player's chest. Light, cover height and noise other than running
  feet are not modelled.
- **The teaching project is smaller than the game:**
  - its guard has Notice and Patrol only; the game's Investigate branch is the tutorial's
    challenge;
  - it uses Godot primitives only.
- **Headless only so far:** no human has yet judged whether the debug view is readable, or whether
  the guards feel right in play (TEST-REPORT.md, HUMAN CHECK).
- **What the checks prove:** a passing check proves the learner's code makes the guard behave as
  the check measures. It does not prove the learner understood why.

## 3. Predicted against observed

### Learner challenges (CHANGE-BRIEF.md §7.1)

| # | Predicted | Observed in the tryout | Observed in the fresh-clone walkthrough |
| :-- | :-- | :-- | :-- |
| L1 | Mixing up Selector and Sequence ("or" and "and"), so patrol wins over chase | *not yet: no tryout* | *the author's walkthrough: not yet* |
| L2 | An action that returns SUCCESS while still walking, so the sequence moves on too early | *not yet* | |
| L3 | Forgetting to reset an interrupted running branch | *not yet* | |
| L4 | Filling the meter per frame instead of by `delta` | *not yet* | |

**What the checks showed about these mistakes, with no learner involved:** each predicted
mistake was made on purpose, and the message it produced was recorded
(`logs/ai/exercises/typical_wrong/`, `teach/DEBUGGING.md` entries 2 to 5):
- **L1:** a Selector that never stops fails E1b, "stops within 0.5 s (false)".
- **L2:** SUCCESS too early fails E3a, "stopped 9.98 m short of it".
- **L4:** counting ticks fails at 30 ticks a second, "It read 1.00 after 2.00 s".

One case had a misleading message and was corrected before any learner saw it: the
always-RUNNING walk was told "Finish Exercise 1 first". Whether a real learner reads these
messages correctly is exactly what the tryout must show.

**The fresh-clone rehearsal** (by Claude Code, 2026-12-12, at `f418b26`; not the author's
walkthrough): the commands work, except that the import command `godot --headless …` failed with
"command not found", because `godot` is not on the PATH on this Mac. The tutorial and the README
now use `"${GODOT:-godot}"` with `export GODOT=…`, re-checked in the clone. The author's own
walkthrough, following the tutorial's prose exactly, is still to come.

### Implementation failures (CHANGE-BRIEF.md §7.2)

| # | Predicted | What happened |
| :-- | :-- | :-- |
| F1 | A Sequence restarting from its first child every tick | Did not happen (the pins and the patrol test pass). |
| F2 | The meter counted per tick, not by `delta` | Made on purpose: passes at 60, fails 4 of 4 at 30 ticks a second (`logs/ai/step6a_mutation/`). |
| F3 | The debug view changing a decision | Made on purpose: the view drawing from a guard's generator fails R17 only, at tick 138 (`logs/ai/step6c_mutation_f3/`). |
| F4 | The tree writing game state | The structure test, T2, catches a guard setting the player's velocity (`logs/ai/step6d_mutation/`). |
| F5 | A Godot 3 name | None found (structure test T4). |
| F6 | An unseeded `randi()` in a decision | Made on purpose: the global `randf()` fails R5 at tick 72 (`logs/ai/step6c_mutation_f6/`). |

**Not predicted:** the pins caught three tick-sized timing drifts when the tree replaced the old
guard code (DEBUGGING.md entry 8). Several of the agent's own tests were wrong before they were
right (entries 9 to 14). Writing a check that fails for the right reason took more rounds than
writing the code it checks.

## 4. The tryout

*Not yet held.* To be recorded:
- who, and when;
- which exercise;
- where they got stuck;
- what the check told them;
- their actual words;
- the change made to the tutorial in response.

If no one tries it before submission, this section will say so, and every claim above about the
teaching's effect stays labelled **predicted**.
