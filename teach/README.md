# teach/: a guard's behaviour tree, in four exercises

Two standalone Godot 4.7.2 projects (renderer: GL Compatibility). Each opens on its own, without
the rest of the game:

| Folder | What it is |
| :-- | :-- |
| `starter/` | The project a learner starts from. It opens and runs; five places are stubs (Exercises 1-4). |
| `solution/` | The same project with the exercises done. |

The tutorial is [`TUTORIAL.md`](TUTORIAL.md); the debugging guide is [`DEBUGGING.md`](DEBUGGING.md);
the report is [`REPORT.md`](REPORT.md). Everything here is under the MIT licence ([`LICENSE`](LICENSE)).
There are no third-party assets: every shape is a Godot primitive (boxes and capsules).

## The exercises and their checks

| Exercise | The learner edits | The check |
| :-- | :-- | :-- |
| 1. Selector and Sequence | `bt/selector.gd`, `bt/sequence.gd` | `tests/check_tree.gd` |
| 2. The suspicion meter | `ai/suspicion_meter.gd` | `tests/check_meter.gd` |
| 3. Walking until there | `actors/walk_to_point.gd` | `tests/check_walk.gd` |
| 4. The branches' order | `actors/guard_brain.gd` | `tests/check_priority.gd` |

Run a check from the repository's root. It needs Godot 4.7.2: as `godot` on your `PATH`, or the
`GODOT` variable pointing at it (on a Mac, `export GODOT=/Applications/Godot.app/Contents/MacOS/Godot`;
`scripts/run-test.sh` also finds that path by itself):

```sh
GODOT_PROJECT=teach/starter scripts/run-test.sh check_tree.gd 60
```

On the untouched starter every check fails, each on an assertion with a message saying what the
guard did and a hint. Exercises 3 and 4 build on Exercise 1, so do the exercises in order. On the
solution every check passes:

```sh
GODOT_PROJECT=teach/solution scripts/run-test.sh check_tree.gd 60
```

A fresh clone has no `.godot/` cache. Import each project once first, so Godot sets it up:

```sh
"${GODOT:-godot}" --headless --path teach/starter --import
"${GODOT:-godot}" --headless --path teach/solution --import
```

## Playing it

Open `starter/` or `solution/` in Godot 4.7.2 and press F5. The scene is `scenes/patrol.tscn`:
- the guard (blue) walks between two points;
- you (grey) start hidden behind the wall;
- W, A, S and D walk, Shift runs;
- F3 shows the guard's tree, his suspicion meter and his sight cone.

`scenes/watch.tscn` is Exercise 2's scene: a guard standing still.

`tools/teach/solve_up_to.sh` is not for learners. It copies the starter with the exercises before
a given one solved, to show that each check fails for its own reason.
