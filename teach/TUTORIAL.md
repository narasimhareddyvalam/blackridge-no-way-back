# Teaching a guard to decide: a behaviour tree in Godot 4

<!--
SCAFFOLD, 2026-12-12. Claude Code laid out the sections the handout asks for, the exact commands,
and the diagrams (CHANGE-BRIEF.md §3, §6; recorded in SOURCES.md). Every explanation is the
author's to write, in their own words: each "✍️" block marks one. Agents never write or edit those
blocks (CLAUDE.md, Ownership). Delete this comment and each ✍️ line once the block is written.
Restructure freely: the sections only make sure nothing the handout requires is missing.
-->

**Who this is for:** ✍️ *(the learner, in your words: CHANGE-BRIEF.md §2)*

**What you will be able to do afterwards** (the objectives, as written in CHANGE-BRIEF.md §3):

1. After the tutorial, the learner can make a behaviour tree using selector, sequence and the
   three return statuses. *(Exercise 1)*
2. After the tutorial, the learner can make the guard notice the player and increase or decrease
   the suspicion meter based on what the guard sees. *(Exercise 2)*
3. After the tutorial, the learner can make the guard finish walking to a point before moving on
   to the next action. *(Exercise 3)*
4. After the tutorial, the learner can set the priority of behaviours so the guard stops
   patrolling when it notices the player. *(Exercise 4)*

## 0. Set up

You need Godot 4.7.2 and a clone of this repository. Tell the shell where Godot is (on a Mac,
inside the app; skip this if `godot` already runs in your terminal):

```sh
export GODOT=/Applications/Godot.app/Contents/MacOS/Godot
```

From the repository's root, import both projects once:

```sh
"${GODOT:-godot}" --headless --path teach/starter --import
"${GODOT:-godot}" --headless --path teach/solution --import
```

Open `teach/starter/` in Godot and press F5. W A S D walk, Shift runs, F3 shows the guard's tree.

✍️ *What the learner should notice the first time they play the starter (the guard stands still,
F3 shows his tree but nothing in it lights up), and why.*

## 1. The idea: a tree that decides

✍️ *The theory, at your learner's level: what problem a behaviour tree solves for a character the
player does not control; ticks; the three answers (SUCCESS, FAILURE, RUNNING); Conditions and
Actions; Sequence ("and then") and Selector ("or", priority). How it differs from Assignment 7's
state machine.*

✍️ *Where games use it, with a source. Damián Isla's GDC 2005 talk, "Handling Complexity in the
Halo 2 AI", describes Halo 2's AI as a hierarchical structure he calls a "behavior DAG" (see
SOURCES.md). Say what the source says, not more.*

The guard in this project:

```mermaid
flowchart TD
    root["Selector: Guard"] --> notice["Sequence: Notice"]
    root --> patrol["Sequence: Patrol"]
    notice --> see{{"Condition: Can see the player?"}}
    notice --> face["Action: Face the player"]
    patrol --> walk["Action: Walk to the point"]
    patrol --> wait["Wait at the point (1 s)"]
    patrol --> next["Action: Next point"]
```

One tick, from the root (the answers the debug view colours):

```mermaid
sequenceDiagram
    participant G as Guard (_physics_process)
    participant S as Selector "Guard"
    participant N as Sequence "Notice"
    participant P as Sequence "Patrol"
    G->>G: look for the player, update the meter, fill the board
    G->>S: tick(guard, board)
    S->>N: tick
    N-->>S: FAILURE (cannot see the player)
    S->>P: tick
    P-->>S: RUNNING (still walking)
    S-->>G: RUNNING; winner = Patrol
```

✍️ *Walk the learner through this diagram in words.*

## 2. Exercise 1: the Selector and the Sequence (objective 1)

**You edit:** `teach/starter/bt/selector.gd` and `teach/starter/bt/sequence.gd` (`_run`).

✍️ *What to write and why, without giving the code away. What the learner should see in play and
in the debug view once it works.*

**Run the check:**

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_tree.gd 60
```

✍️ *What the failure looks like on the untouched starter, and how to read it. (The real output is
in `logs/ai/exercises/starter/starter_check_tree_60fps.log`.)*

## 3. Exercise 2: the suspicion meter (objective 2)

**You edit:** `teach/starter/ai/suspicion_meter.gd` (`update`).

✍️ *Why a meter instead of "seen / not seen"; why `delta`; the rule (1.0 a second at 10 m, faster
near or running, draining at 0.5 a second).*

```mermaid
xychart-beta
    title "Suspicion while seen at 10 m, then hidden"
    x-axis "seconds" [0, 0.5, 1, 1.5, 2, 2.5, 3]
    y-axis "meter" 0 --> 1
    line [0, 0.5, 1, 0.75, 0.5, 0.25, 0]
```

**Run the check:**

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_meter.gd 60
```

✍️ *Why the check runs at 60 and at 30 physics ticks a second (your own observation: `--fixed-fps`
does not change the physics rate; DEBUGGING.md, entry 3).*

## 4. Exercise 3: walking until he gets there (objective 3)

**You edit:** `teach/starter/actors/walk_to_point.gd` (`_run`).

✍️ *RUNNING, in your words: what it tells the Sequence, and what goes wrong with SUCCESS too early
or never.*

**Run the check** (do Exercise 1 first):

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_walk.gd 60
```

## 5. Exercise 4: priority (objective 4)

**You edit:** `teach/starter/actors/guard_brain.gd` (`build`).

✍️ *Why order is priority in a Selector; what happens with Patrol first.*

**Run the check** (do Exercise 1 first):

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_priority.gd 60
```

## 6. The same tree in the game

✍️ *Connect the exercises to Blackridge: Mission 2's patrol guards
(`game/features/characters/patrol_guard/patrol_guard.gd`: Notice, Investigate, Patrol) and
Mission 3's armed men (`game/features/characters/syndicate_man/armed_guard.gd`: Attack, Alert,
Chase, Patrol), both built on `game/shared/ai/behaviour_tree/`. Press F3 in the game to see them.*

```mermaid
flowchart TD
    m3["Selector: Adrian's man"] --> atk["Attack: sure, in sight and in range? → Shoot"]
    m3 --> alr["Alert: a glimpse, not sure yet? → Stop and face him"]
    m3 --> chs["Chase: knows where he was? → Run there and search → Give up"]
    m3 --> pat["Patrol: Stand still → Wait → Walk to the point → Next point"]
```

## 7. Challenge

✍️ *A challenge beyond the exercises, in your words. A suggestion to accept or replace: add an
"Investigate" branch to the starter's guard, as Mission 2's guards have. When the meter is at
0.3 or more and he loses sight of the player, he walks to where he last saw her, looks left and
right for 4 s, and goes back to his round. Where should it sit in the Selector, and why?*

## 8. When something goes wrong

See [DEBUGGING.md](DEBUGGING.md): every entry there happened while this was built.
