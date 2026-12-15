# Teaching a guard to decide: a behaviour tree in Godot 4

### Who this is for

This tutorial is for someone who has completed the previous seven assignments and has some basic knowledge of Godot and GDScript. You don't need to know anything about behaviour trees before starting this tutorial.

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

### Starter observation

When you first run the starter project, you will notice that the guard just stands there and does nothing. If you press F3, you can see the behaviour tree, but none of the behaviours are active. This is because we haven't implemented the logic that tells the guard what to do yet. We will slowly build this through the next four exercises.

## 1. The idea: a tree that decides

A behaviour tree is basically a way to help a character decide what to do without the player controlling it. For example, our guard needs to decide if he should continue patrolling or stop and look at the player.

The tree gets updated every physics tick. Each node in the tree can return one of three statuses:

- SUCCESS: the task is completed successfully.
- FAILURE: the task failed or the condition was not met.
- RUNNING: the task is still happening.

A Condition checks if something is true, like whether the guard can see the player. An Action actually makes the guard do something, like walking or turning towards the player.

A Sequence is like saying "do this and then do this." It moves to the next child only when the current child returns SUCCESS.

A Selector is like saying "try this, or try something else." It moves to the next child if the current child returns FAILURE.

In Assignment 7, we used a state machine to manage different states. With a behaviour tree, we can break down the decisions into smaller parts and reuse them in different behaviours.

### Where games use it

One example of a similar approach is Halo 2. In his GDC 2005 talk, "Handling Complexity in the Halo 2 AI," Damián Isla explains how Halo 2 uses a hierarchical structure called a behavior DAG to organise its AI behaviours.

I found this interesting because instead of putting all the decisions in one place, behaviours can be organised into smaller parts.

Source: Damián Isla, Handling Complexity in the Halo 2 AI, GDC 2005.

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

### Explaining the diagram

In the diagram above, the guard first checks if he can see the player. If he cannot see the player, the Notice branch returns FAILURE.

The Selector then moves to the Patrol branch. The guard starts walking towards the patrol point and returns RUNNING because he hasn't reached the point yet.

The tree gets checked again on the next physics tick. This allows the guard to change what he is doing if the situation changes.

## 2. Exercise 1: the Selector and the Sequence (objective 1)

**You edit:** `teach/starter/bt/selector.gd` and `teach/starter/bt/sequence.gd` (`_run`).

In this exercise, we are going to make the basic behaviour tree work.

Start with the Selector. Think about when it should move to the next child and when it should stop checking the other children.

Then do the same for the Sequence. The main difference is that the Sequence needs its children to complete successfully before moving to the next one.

Once this works, the guard should be able to choose a behaviour. Press F3 to see which branches are being checked and which behaviour is currently active.

**Run the check:**

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_tree.gd 60
```

### Understanding the failing check

When you run the check before completing the exercise, you will see a message saying:

`He walked 0.00 m in 20 s`

This means the guard did not move at all during the test. This is expected because the Selector and Sequence are not implemented yet.

After completing the exercise, run the same check again to see if your implementation works.

## 3. Exercise 2: the suspicion meter (objective 2)

**You edit:** `teach/starter/ai/suspicion_meter.gd` (`update`).

```mermaid
xychart-beta
    title "Suspicion while seen at 10 m, then hidden"
    x-axis "seconds" [0, 0.5, 1, 1.5, 2, 2.5, 3]
    y-axis "meter" 0 --> 1
    line [0, 0.5, 1, 0.75, 0.5, 0.25, 0]
```

I wanted the guard to slowly notice the player instead of immediately detecting him. This is why we are using a suspicion meter instead of just checking if the player is visible or not.

The meter goes from 0 to 1. When the player is visible at 10 metres, it increases by 1 every second. It increases faster when the player is closer or running. When the guard loses sight of the player, it decreases by 0.5 every second.

We need to use delta because we want the meter to depend on how much time has passed, not how many times the function was called.

The graph above shows how the meter increases while the player is visible and slowly decreases when the player is hidden.

**Run the check:**

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_meter.gd 60
```

### Why we test at different physics tick rates

One thing I noticed while working on this was that changing the FPS does not necessarily change the physics tick rate in Godot.

If we increase the meter by a fixed amount every tick, it might work correctly at 60 physics ticks but take twice as long at 30 physics ticks.

This is why the check tests both 30 and 60 physics ticks per second. If we use delta correctly, the meter should take about the same amount of time to fill at both rates.

## 4. Exercise 3: walking until he gets there (objective 3)

**You edit:** `teach/starter/actors/walk_to_point.gd` (`_run`).

Walking to a point takes time. The guard cannot reach the point in just one physics tick.

While the guard is still walking, the action should return RUNNING. This tells the Sequence to wait instead of moving to the next action.

If we return SUCCESS too early, the guard will move on to the next action before reaching the point. If we keep returning RUNNING even after reaching the point, the guard will never move on to the next action.

Think about how you can check if the guard has reached the point before deciding which status to return.

**Run the check** (do Exercise 1 first):

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_walk.gd 60
```

## 5. Exercise 4: priority (objective 4)

**You edit:** `teach/starter/actors/guard_brain.gd` (`build`).

The order of the children in a Selector is important because it decides which behaviour gets priority.

If we put Patrol first, the guard might keep walking even when the player is standing in front of him. This happens because Patrol returns RUNNING and the Selector doesn't check the next behaviour.

We want noticing the player to be more important than patrolling. Think about how you can change the order of the branches to make this happen.

Once it works, the guard should stop patrolling when he notices the player.

**Run the check** (do Exercise 1 first):

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_priority.gd 60
```

## 6. The same tree in the game

The guard we built in this tutorial is a smaller version of the guards in my game, Blackridge.

In Mission 2, the guards have three main behaviours: Notice, Investigate and Patrol. They can notice the player, investigate where they last saw him and go back to patrolling.

In Mission 3, the guards are armed and have four main behaviours: Attack, Alert, Chase and Patrol.

Both missions use the same behaviour tree components from `game/shared/ai/behaviour_tree/`. The main difference is the behaviours we add to the tree and the order we put them in.

You can press F3 while playing either mission to see how the guards are making their decisions.

```mermaid
flowchart TD
    m3["Selector: Adrian's man"] --> atk["Attack: sure, in sight and in range? → Shoot"]
    m3 --> alr["Alert: a glimpse, not sure yet? → Stop and face him"]
    m3 --> chs["Chase: knows where he was? → Run there and search → Give up"]
    m3 --> pat["Patrol: Stand still → Wait → Walk to the point → Next point"]
```

## 7. Challenge

Now that you have a working guard, try adding another behaviour called Investigate.

When the suspicion meter is at least 0.3 and the guard loses sight of the player, make him walk to the last position where he saw the player. Once he reaches that position, make him look left and right for 4 seconds. If he cannot find the player, he should go back to patrolling.

You can reuse some of the things we already built in the previous exercises.

Think about where you should place Investigate in the Selector. Should it have more priority than Patrol? What should happen if the guard sees the player again while investigating?

Try using F3 to check if your new behaviour is working as expected.

## 8. When something goes wrong

See [DEBUGGING.md](DEBUGGING.md): every entry there happened while this was built.
