# Pedagogical report: teaching a guard's behaviour tree

**Status (2026-12-12):** the author's words: §1's "Author's review of the learner" and "Author's
choice of exercise order"; §3's learner challenges, fresh-clone walkthrough and "What I learned
from the implementation results"; §4; §5 (pasted as given). The rest is Claude Code's draft. The
learning objectives (`CHANGE-BRIEF.md` §3) and the exercise designs (§6) are the author's. The
tryout has not happened, so every claim about how well the teaching works is **predicted**, not
observed.

## 1. The learner, the objectives, and the order

**The learner** (`CHANGE-BRIEF.md` §2, Claude Code's draft, for the author to check): a student
who has finished this course's first seven assignments.
- **Knows:** GDScript in Godot 4, nodes and scenes, `_physics_process` and `delta`, signals, and
  running a headless test through a wrapper. They have built a state machine for the player
  (Assignment 7).
- **Does not know:** how to make a character decide for itself, what a behaviour tree is, what
  RUNNING means, or how to keep an AI deterministic enough to test.

### Author's review of the learner

I think this tutorial is suitable for someone who has completed the previous assignments. They already have some experience with Godot, GDScript and state machines. I wanted to focus more on how the guards make their own decisions instead of explaining the basics of Godot again.

**The objectives** (the author's words):

| # | After the tutorial, the learner can… | Exercise and check |
| :-- | :-- | :-- |
| O1 | make a behaviour tree using selector, sequence and the three return statuses. | E1, `check_tree.gd` |
| O2 | make the guard notice the player and increase or decrease the suspicion meter based on what the guard sees. | E2, `check_meter.gd` |
| O3 | make the guard finish walking to a point before moving on to the next action. | E3, `check_walk.gd` |
| O4 | set the priority of behaviours so the guard stops patrolling when it notices the player. | E4, `check_priority.gd` |

### Author's choice of exercise order

I decided to keep the exercises in order because I felt it would be easier for someone learning behaviour trees for the first time. The first exercise covers the basic tree, the second covers the suspicion meter, the third covers walking actions and the last covers behaviour priority.

I did not want to create separate folders for every exercise because I felt that would make things more complicated than needed. I wanted the learner to slowly build a working guard by completing one exercise at a time.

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

### Learner challenges

| # | Predicted | Automated test observations | Human observations |
|---|---|---|---|
| L1 | Mixing up Selector and Sequence | The guard did not stop correctly and E1b failed. | Not recorded. |
| L2 | Returning SUCCESS before finishing the walking action | The guard stopped 9.98 metres before reaching its destination. | Not recorded. |
| L3 | Forgetting to reset an interrupted action | No separate result was documented for this mistake. | Not recorded. |
| L4 | Updating suspicion without using delta | The incorrect implementation passed at 60 ticks but failed at 30 ticks. | Not recorded. |

The test results show that the checks can catch several common mistakes that someone might make while completing the exercises.

One thing I wanted was for the error messages to help the learner understand what went wrong instead of just saying the test failed. One of the original error messages incorrectly asked the learner to finish Exercise 1 when the actual problem was with the walking action. This was corrected.

The suspicion meter test was also changed to use different physics tick rates instead of just different frame rates. This makes it easier to catch an implementation that does not use delta correctly.

### Fresh-clone walkthrough

Claude Code tested the tutorial commands using a fresh clone. One problem found was that Godot was not available directly through the terminal on my Mac. The commands were updated to allow the Godot executable path to be set manually.

The updated commands were tested again. This confirms that the setup commands work, but it does not confirm how easy the tutorial is for a beginner to follow. A separate human walkthrough has not been recorded.

### What I learned from the implementation results

The results showed that writing proper tests is also an important part of building game AI. Some of the initial failures were caused by problems with the tests themselves rather than the guard's behaviour.

The existing tests also caught small timing differences after replacing the old guard logic with the behaviour tree. These were fixed without changing the original expected results.

All 2844 checks passed after the changes, and the performance measurements were below the budget.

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

### Status

A tryout with another person was not completed.

### What was checked

The starter and solution projects were checked using automated tests. Common incorrect implementations were also tested to see whether the checks detected the mistakes and provided useful error messages.

### Problems found and changes made

- The suspicion meter check was changed to test at 30 and 60 physics ticks per second.
- A misleading error message in the walking exercise was corrected.
- The Godot setup commands were updated after the fresh-clone rehearsal found a problem with the executable path.

### Limitations

The automated tests confirm that the exercises work and that incorrect implementations can be detected. However, they cannot confirm whether a beginner finds the explanations easy to understand.

No actual participant feedback was collected, so the predicted learner challenges remain predictions.

## 5. Conclusion

The goal of this assignment was to build a behaviour tree that works in my game and also create a tutorial that teaches someone how to build a smaller version of it.

The behaviour tree and suspicion meter were implemented in both missions, and the automated tests passed. The teaching project was kept simple so the learner could focus on the AI instead of dealing with the entire game.

The technical implementation has been verified through automated tests. The effectiveness of the tutorial has not been verified through a human tryout.

**AI disclosure:** AI assisted with the implementation, testing, documentation, exercise planning and wording of this report.
