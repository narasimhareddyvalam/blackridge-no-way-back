# Debugging guide: the guard's behaviour tree

Every entry below happened while this teaching package and the game's guards were built
(2026-12-11 to 2026-12-12). Each gives the symptom, what showed it (a check's output or an
observation, with the log or commit), and the fix. None is invented. The tryout's failures will
be added once someone has worked an exercise (see `REPORT.md`).

The first part is the failures a learner is most likely to meet in the exercises. The second
part is the failures met while building the technique in the game and its checks; they show the
same ideas from the other side.

## Part 1: in the exercises

### 1. The guard never moves (Exercise 1 not done)

- **Symptom:** the guard stands at point A; every check fails; Exercises 3 and 4 say "Finish
  Exercise 1 first".
- **What showed it:** `check_tree.gd` on the untouched starter: "He walked 0.00 m in 20 s;
  reached B: never" (`logs/ai/exercises/starter/starter_check_tree_60fps.log`). `check_walk.gd`
  and `check_priority.gd`: "the guard's tree has not chosen a branch (he is 'idle')".
- **Why:** the Selector and the Sequence in `bt/` are stubs that never tick a child, so no action
  ever runs and the root never names a branch.
- **Fix:** write both `_run`s (Exercise 1). The check's hint: "Check when the selector and
  sequence should stop going through their children."

### 2. A Selector that does not stop: the guard notices you but keeps walking

- **Symptom:** in play, the guard turns his head to you but keeps walking his round.
- **What showed it:** a wrong answer tried on purpose, a Selector that ticks every child and
  keeps the last answer: E1a passes (he patrols), but E1b fails: "stops within 0.5 s (false) and
  faces her (18° off; 15° allowed)" (`logs/ai/exercises/typical_wrong/wrong_e1_check_tree_60fps.log`).
- **Why:** "Notice" answers SUCCESS, but the Selector goes on and ticks "Patrol" in the same
  tick, so both branches act. A Selector stops at the first child that does not fail.
- **Fix:** return as soon as a child answers SUCCESS or RUNNING.

### 3. The meter is right at 60 and wrong at 30 (counting ticks, not seconds)

- **Symptom:** the meter fills in 1 s in your game, so it looks right.
- **What showed it:** a meter that adds `rate / 60.0` each tick instead of `rate * delta`. At 60
  physics ticks a second, E2a and E2b pass. At 30, E2a fails: "It read 1.00 after 2.00 s", and
  E2b fails: "after 4.00 s" (`typical_wrong/wrong_e2_check_meter_60fps.log`). The same mistake
  made on purpose in the game's own meter passed at 60 and failed 4 of 4 at 30
  (`logs/ai/step6a_mutation/`).
- **Why:** a tick is not a fixed length of time. `delta` is the length of this tick in seconds.
- **Fix:** multiply by `delta`. The check's hint: "Check if delta is being used while updating
  the meter."
- **A trap in testing it:** running Godot with `--fixed-fps 30` does *not* catch this mistake.
  `--fixed-fps` fixes the rendered frame rate, but physics still ticks 60 times a second: probed
  2026-12-11, a meter adding 1/60 a tick and one adding `delta` both read 1.98 after 2 s at
  `--fixed-fps 30`. Only `Engine.physics_ticks_per_second = 30` separates them (0.50 against
  1.00). The author spotted this before the check was written.

### 4. The guard waits after one step (SUCCESS too early)

- **Symptom:** the guard creeps: one step, a one-second wait, one step, a wait.
- **What showed it:** `check_walk.gd` on the starter with Exercises 1 and 2 solved: "He stopped
  9.98 m short of it (0.2 m allowed)"
  (`logs/ai/exercises/starter_with_earlier_solved/starter_e3_check_walk_60fps.log`).
- **Why:** "Walk to the point" answered SUCCESS after its first step, so the Sequence went on to
  "Wait at the point".
- **Fix:** answer RUNNING until `step_toward` says he has arrived, then SUCCESS.

### 5. The guard never leaves point A (never done)

- **Symptom:** the guard stands at A forever, his branch "patrol".
- **What showed it:** a walk action that always answers RUNNING: "in 12 s the guard never set off
  from point A toward B. He stands at A, where he already is"
  (`typical_wrong/wrong_e3_check_walk_60fps.log`).
- **Why:** his first patrol point is where he stands, so he has already arrived; an action that
  is never done keeps the Sequence on it forever.
- **Fix:** answer SUCCESS once he is there. (The check first told this learner "Finish Exercise
  1 first", which was wrong: it took "never moved" to mean "Exercise 1 not done". It now looks at
  whether the tree chose a branch, and gives this case its own message.)

### 6. Patrol before Notice: the guard walks straight past you

- **Symptom:** you stand in front of him and he keeps walking.
- **What showed it:** `check_priority.gd` on the starter with Exercises 1 to 3 solved: "He was in
  'patrol'" on the tick he first saw the player
  (`starter_with_earlier_solved/starter_e4_check_priority_60fps.log`).
- **Why:** the Selector stops at the first branch that does not fail, and Patrol never fails, so
  a Notice placed after it is never reached.
- **Fix:** put Notice before Patrol. The order of a Selector's children is their priority.

## Part 2: while building the technique and its checks

### 7. Reading a few samples is not reading the run

- **Symptom:** the first recording of the Mission 3 men looked as if they never moved.
- **What showed it:** a probe printing one man's position each second: he walked
  (`87bbd6f`'s message).
- **Why:** only the first samples were read, and they fell inside the 2.5 s each man waits at
  his post.
- **Fix:** read every sample, or print the whole path. Counting is not watching.

### 8. The pins caught three tick-sized drifts

- **Symptom:** after the tree replaced the old guard code, three pins failed: the patrol a few
  ticks out of step, the first shot at tick 72 instead of 74, and one tick of "patrol" reported
  after a heard shot.
- **What showed it:** `test_ai_pins.gd`, recorded on the old code before the change (`6eed267`).
- **Why:**
  - the new Wait counted up with a small tolerance where the old code counted the time left
    down, and it did not switch the walk animation to idle;
  - "Shoot" began counting on the tick the attack began, one tick earlier than before;
  - `heard()` no longer reported the new state at once.
- **Fix:** match the old timing in the code (Wait counts time left; a "Stand still" action plays
  Idle; the first tick of an attack only aims; `heard()` reports at once). The pins were not
  changed. Recording behaviour before changing it is what made these visible.

### 9. "Arrived" must mean the same in the test and the code

- **Symptom:** the stealth test said the guard was not standing still while he looked around.
- **What showed it:** `test_ai_stealth.gd`, R9: "a 0° swing, standing: false".
- **Why:** the test took 0.6 m from the point as "arrived", while the guard walks on to 0.5 m.
- **Fix:** the test waits until he has stopped moving, within 0.5 m.

### 10. Angles wrap

- **Symptom:** the guard seemed to look around 359°.
- **What showed it:** `test_ai_stealth.gd`, R9: "a 359° swing".
- **Why:** the minimum and maximum of `rotation.y` were taken across the jump from π to -π.
- **Fix:** measure each look as `angle_difference` from where he started looking: -62° to 58°.

### 11. Where a sound comes from

- **Symptom:** the guard never "reached" the point he heard a shot from.
- **What showed it:** `test_ai_combat.gd`, R13: "runs to where it came from (false)".
- **Why:** the gun reports the muzzle's position, about half a metre in front of the player; the
  test measured from the player's feet.
- **Fix:** read the point the guard heard (`last_known`).

### 12. The same inputs need the same start

- **Symptom:** the determinism test said two identical runs differed on their first tick.
- **What showed it:** `test_ai_determinism.gd`: in Mission 2 with the debug view on, the guards
  were one tick of walking behind; in Mission 3, run B's meter began two ticks ahead.
- **Why:**
  - Pressing F3 waits on rendered frames, so the reset fell at a different point in the frame.
    `await physics_frame` resumes before the nodes' own physics step of that frame.
  - Run B began with the player still standing in front of the man from run A.
- **Fix:** each run starts the same way: the player placed first, the reset on a physics tick.
  Then 480 and 300 ticks were identical. Two broken versions proved the test works. A man
  drawing his hits from the global `randf()` failed at tick 72. A debug view drawing from a
  guard's generator failed only with the view on, at tick 138.

### 13. GDScript's parser has limits

- **Symptoms and output:**
  - "Parse Error: Expected closing ")" after call arguments" (multi-line lambdas inside
    `filter()` calls);
  - "Cannot infer the type of "seconds" variable" (`for hz in [60, 30]`: `hz` has no type).
- **Fix:** plain loops instead of multi-line lambdas; `for hz: int in [60, 30]`. A parse error
  is a script error, which a check must never fail on.

### 14. A check that passes by luck

- **Symptom:** none: the starter failed E1b, as it should, but for a weak reason.
- **What showed it:** reading the failure: the motionless guard faced the player "16° off; 15°
  allowed". At 14°, the starter would have passed a check about stopping.
- **Fix:** E1b also requires that he was walking before he saw her. A check must fail on the
  starter because the thing it tests is missing, not by a degree.

### 15. A grey screen: the camera looked at the sky

- **Symptom:** the patrol scene showed only its text, on grey.
- **What showed it:** the first frame captured for the film (2026-12-12). Every headless check had
  passed: a headless run draws nothing, so no check could see it.
- **Why:** the scenes' camera and sun were written as `Transform3D(1, 0, 0, 0, 0.342, -0.94, 0,
  0.94, 0.342, …)`. In a `.tscn` file the basis is written row by row, so this tilts the camera
  70° up, not down.
- **Fix:** the opposite sign, `0, 0.342, 0.94, 0, -0.94, 0.342`. Then look at a real frame. Only
  your eyes, or a captured frame, can check what a scene looks like (`768358f`).

### 16. The debug view's rows piled on top of each other

- **Symptom:** over a guard, the F3 rows overlapped into an unreadable block, and a far guard's
  rows covered a near guard's.
- **What showed it:** the film's 4K frames of Mission 2 (2026-12-12). `test_ai_debug.gd` passed:
  it checks that the rows exist, not that a person can read them.
- **Why:** each row was a 3D label 0.16 m above the last. Seen from above, or from 15 m away, 0.16
  m is only a few pixels. Two guards in a line put their labels in the same place on screen.
- **Fix:** the rows became one panel on screen, pinned above the guard's head, the same size at
  any distance. Panels show only for guards within 30 m of the camera. A check that something is
  there is not a check that it can be seen.

### 17. The panel said "Notice SUCCESS" over "Sees him? FAILURE"

- **Symptom:** in the debug view, while a guard noticed Ethan, his Notice row read SUCCESS but
  the two steps under it read FAILURE. A Sequence succeeds only if every step does, so the panel
  contradicted itself.
- **What showed it:** the film's second 4K take of Mission 2 (2026-12-12). Every test passed:
  the guard did the right thing; only what the view showed was wrong.
- **Why:** when a Sequence finishes, it resets its steps so the next tick starts from the first.
  `reset()` also set each step's remembered answer to FAILURE, which overwrote the SUCCESS it
  had given a moment earlier, on the same tick. The view reads those remembered answers.
- **Fix:** `reset()` puts a node back to the start but keeps its last answer; the tick it gave
  it already tells the view whether it is current. `test_ai_stealth.gd` now checks that, while
  the guard notices, every finished Sequence shows each step it ticked as SUCCESS. On the old
  code it failed: "in 18 finished Sequences, … (false)" (`logs/ai/step_reset_fix/before/`).
  Resetting state and remembering what happened are two jobs; mixing them hid the truth.

### 18. Two panels in one place

- **Symptom:** just out of the van, the F3 panel's text read doubled: "PATROLGUARD2: PATROLATROL",
  "0.00 0.00".
- **What showed it:** the film's second 4K take of Mission 2 (2026-12-12). Two guards were within
  30 m and almost in line with the camera, so their panels were pinned to nearly the same point on
  screen, one over the other.
- **Why:** entry 16's fix hid far guards' panels, but two near guards can still line up.
- **Fix:** the nearest guard's panel keeps its place; each farther one moves beside it (or above
  it, at the screen's edge). `test_ai_debug.gd` now checks that no two panels overlap. On the old
  view it failed: "no panel covers another (false; 2 panels shown at once)"
  (`logs/ai/step_panel_overlap/before/`). Fixing one case of a problem is not fixing the problem:
  ask what else puts two things in the same place.

### 19. A man who is down, still "attacking"

- **Symptom:** a man of Mission 3 lay down, his panel's header said DOWN, and his rows still said
  "Attack RUNNING, Shoot RUNNING".
- **What showed it:** the film's 4K Mission 3 take (2026-12-12). The headless check: with F3
  shown, the down man's rows read "Chase RUNNING, Run there and search RUNNING"
  (`logs/ai/step_down_rows/before/`).
- **Why:** a row shows an answer when the node's tick matches the guard's tick. Once a man is down
  his tree is never ticked again, so neither number changes, and his last answers still matched:
  they looked like this tick's.
- **Fix:** the view notes when each guard's tick last changed; if it has not changed for two
  physics frames, his tree is not running and no row shows an answer. A first try used -1 for
  "not running", which a node never ticked also carries, so "Give up" showed FAILURE: "no answer"
  must be a value no node can hold. `test_ai_combat.gd` now checks the down man's panel.
