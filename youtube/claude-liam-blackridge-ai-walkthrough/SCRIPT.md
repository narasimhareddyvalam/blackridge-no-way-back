# SCRIPT (draft 2, for the author's approval): "How Does a Guard Decide?"

**Status:** draft 2 by Claude Code, 2026-12-12, rewritten to the author's direction: "make it as
a simple video, clean to understand. rich in knowledge, deep in knowledge. explain it to like
beginners but make sure its cool to understand, and visually, appealing, interesting for users
and also super engaging". **Nothing is captured or rendered until the author approves this
script** (the author, 2026-12-11).

## How it looks and sounds

**One idea per scene.** Every scene shows one picture or one piece of gameplay, never both
crowded together. Sentences are short.

**One colour code, used everywhere.** The same three colours mean the same thing in every
drawing, every code highlight and the game's own debug view (F3), so the viewer learns them once:
- 🟢 **green** = SUCCESS ("done, it worked");
- 🔴 **red** = FAILURE ("done, it didn't");
- 🟡 **yellow** = RUNNING ("still on it").

**The look:**
- The game's own night palette: blue-grey rain and warm sodium lamps.
- The drawn scenes are clean, flat diagrams on that dark background, built up piece by piece as
  Liam speaks.
- No stock footage and no invented gameplay. Every game shot is a real capture.

**Engagement devices:**
- A stealth question opens the film and comes back at the end.
- Three **"Pause and guess"** moments: a question, 2 seconds of silence with a countdown ring,
  then the answer.
- One **"Bug we actually hit"** segment: a real failure from DEBUGGING.md and the lesson it
  teaches.
- Every idea is shown first in a drawing, then in the real game, then in one highlighted line of
  real code.

**Workflow:** Brutalist `godot-waikthrough` (the toolkit's spelling), `walker` mode; Liam's
local Kokoro voice; 4K landscape.

**Captures:** windowed Movie Maker runs, one batch, only with the author's OK. The game shots are
driven by scripted key input and labelled "scripted-input capture" in a corner. The terminal shots
are real runs.

**Length:** about 11 minutes:
- Hook and opening: about 1 minute.
- Explain: about 3 minutes.
- Show: about 4 minutes (the longest).
- Try: about 2 minutes.
- Close: about 1 minute.

---

## OPENING

### B00: the ask (walker)

*On screen:* the Claude composer, labelled "illustrative reconstruction, not a transcript":

> Please use Walker to convert my game design document about Blackridge: No Way Back, a
> rainy-night crime thriller you play from a delivery van, into a playable Godot project. The
> guards in the warehouse escape and the airfield fight should decide for themselves.

**Liam:** "Here's a request. This film is about the hardest five words in it: decide for
themselves."

### B01: the hook

*On screen:* real gameplay, rain, Mission 2. A guard's torch sweeps a container yard. Ethan
slips behind a trailer (the game has no crouch; he only walks and runs). The guard stops and turns his head.

**Liam:** "This guard has no script. Nobody told him to stop right there. So how did he decide?
By the end of this video you'll know exactly. You'll know how to build one yourself, and you'll
have fixed one."

*On screen:* the title card: **How Does a Guard Decide?**

### B02: what was built (walker summary)

*On screen:* a clean card with four lines, appearing one by one.

**Liam:** "Here's what's real:
- six guards in two missions, each with a brain called a behaviour tree, written from scratch;
- a suspicion meter feeding it;
- a key, F3, that shows what every guard is thinking;
- a small practice project with four exercises.

And one honest limit: they still walk in straight lines. There's no pathfinding yet."

## EXPLAIN (beginner-first)

### B03: why not just if-statements?

*On screen (drawn):* five behaviour boxes (Patrol, Look, Search, Chase, Attack). Arrows appear
between every pair until the screen is a tangle; the count ticks up to 20.

**Liam:** "Most of us start with if-statements, or a state machine: boxes with arrows between
them. With five behaviours you can need twenty arrows, and every new behaviour means rewiring
the rest. That's the tangle a behaviour tree avoids."

### B04: the heartbeat

*On screen (drawn):* a pulse line, beating 60 times; each beat lights the top of a tree.

**Liam:** "A behaviour tree runs on a heartbeat. Sixty times a second, the game asks the guard
one question, starting at the top of his tree: what do you do right now? We call each heartbeat
a tick."

### B05: three answers

*On screen (drawn):* three tiles in the colour code, each with an everyday example.
- 🟢 SUCCESS: "I opened the door."
- 🔴 FAILURE: "It's locked."
- 🟡 RUNNING: "Still walking to it."

**Liam:** "Every part of the tree answers with one of three words. Success: done, it worked.
Failure: done, it didn't. And the clever one, Running: not done yet, ask me again next tick.
Running is what lets an action take time. Walking ten metres takes hundreds of ticks."

### B06: Sequence, a checklist

*On screen (drawn):* a checklist: walk to the point → wait → next point. Ticks walk down it; the
first item stays yellow for a while, then turns green, and the next lights up.

**Liam:** "A Sequence is a checklist: do this, and then this, and then this. It stops at the first
item that isn't finished. If an item is still running, the Sequence comes back to that same item
next tick. It doesn't start the list over."

### B07: Selector, plan A or plan B

*On screen (drawn):* a priority list: 1. Notice the player. 2. Patrol. A tick enters at the
top: Notice is red, so it falls to Patrol, which is yellow.

**Liam:** "A Selector is a priority list: plan A, or else plan B. It tries the first; if that
fails, it tries the next. It stops at the first one that doesn't fail."

### B08: ⏸ Pause and guess #1

*On screen:* the same Selector, but now the player is in view. A countdown ring runs for 2 s.

**Liam:** "The player walks into view. Which plan runs? … Plan A, Notice. Because the tree starts
from the top every tick, a higher plan takes over the same tick it becomes true. Order is
priority. Swap them, and the guard walks right past you."

### B09: the suspicion meter

*On screen (drawn):* a bar under a guard icon. It fills while he sees the player, faster when the
player is close or running, and drains when he doesn't.

**Liam:** "Seen or not seen is too blunt. Real guards squint first. So each guard has a meter
from zero to one:
- 10 metres away, it takes one second to fill;
- closer or running, it fills faster;
- out of sight, it drains.

A glimpse makes him curious. A long look gets you caught."

### B10: where real games do this

*On screen:* a citation card: Damián Isla, "Handling Complexity in the Halo 2 AI", GDC 2005.

**Liam:** "This isn't just a student trick. In 2005, Damián Isla of Bungie described how Halo 2's
enemies were organised: a hierarchy of about fifty behaviours, which he called a behaviour DAG.
It's the example usually cited for behaviour trees in games. That's his description of his game;
ours is a small cousin."

### B11: who this is for

*On screen:* the four objectives, word for word from the brief, ticking in one by one.

**Liam:** "The practice kit is for anyone who knows a little Godot but has never written game AI.
By the end, you can do four things." *(He reads the author's four objectives.)*

## SHOW (the real game, F3 on)

### B12: meet the guard's mind

*On screen:* Mission 2, F3 pressed. The debug view appears over a guard: his tree rows, the
meter bar, the sight cone on the ground. Callouts point to each part.

**Liam:** "Press F3, and every guard shows his mind:
- the tree, with each row coloured by its answer on this tick;
- his suspicion meter;
- his sight cone on the ground.

Same colours as before: green, red, yellow."

### B13: noticed

*On screen:* Ethan steps into the cone. The Notice row flips to green; the cone turns red; the
meter rises; the guard stops and turns. A slow-motion replay of the moment of the flip.

**Liam:** "Watch the top row. The tick Ethan enters the cone, Notice goes green, and Patrol below
it isn't even asked any more; it greys out. The guard stops and turns on that same tick."

### B14: lost him: investigate

*On screen:* Ethan ducks behind a container. The rows: Investigate turns yellow; "Walk there"
yellow; a marker on the ground where he was last seen. Then "Look left and right" yellow, the
guard sweeping, then back to Patrol.

**Liam:** "Now he's lost him. But the meter is past a third, so the next plan down, Investigate,
takes over:
- walk to the last place he saw Ethan: still running, yellow;
- look left and right for four seconds;
- forget it, and walk back to his round."

### B15: ⏸ Pause and guess #2

*On screen:* Ethan sprints behind a guard who is facing away. Countdown ring.

**Liam:** "He's behind the guard and out of sight. Does the guard know? … He does. Running feet
can be heard within six metres. Walking can't. Sneak, don't sprint."

### B16: the fight: same brain, new branches

*On screen:* Mission 3's airfield, F3 on. An armed man: Alert (yellow), then Attack (green) once
the meter passes half. A shot out of sight: Chase turns yellow; he runs, searches, returns.

**Liam:** "Mission 3. Armed men, the same tree code, different branches. A glimpse is Alert:
stop and face him. At half the meter he's sure, and Attack wins, because it sits above Alert. A
shot he can't see sends him running to the sound, to search for five seconds."

### B17: three lines that do the work

*On screen:* split screen, real code on the left (one line highlighted at a time), the matching
moment on the right.

| Line | Moment it causes |
| :-- | :-- |
| the Selector's `return` at the first child that doesn't fail (`selector.gd`) | B13's instant stop |
| the Sequence's `return RUNNING` (`sequence.gd`) | B14's walk that finishes before the look |
| `value + rate(distance, speed) * delta` (`suspicion_meter.gd`) | B09's bar filling in one second |

**Liam:** "Three lines carry the whole idea:
- the Selector returns at the first plan that doesn't fail; that's priority;
- the Sequence returns Running without moving on; that's patience;
- the meter multiplies by delta, the length of this tick in seconds; that's fairness, at any
  speed."

### B18: 🐞 a bug we actually hit

*On screen (drawn):* two meters side by side. "Per tick" and "times delta" fill together at 60
ticks a second, then split at 30: one fills in 1 second, the other takes 2. A small label:
"--fixed-fps 30: physics still 60 Hz".

**Liam:** "Here's a real one. If you add a little to the meter every tick, it looks perfect at
sixty ticks a second. Run the game at thirty, and the guard takes twice as long to spot you. And
here's the deeper trap: telling Godot to render at thirty frames doesn't change the physics. It
still ticks sixty times. So a lazy test passes the bug. The author caught that before the test
was written, and the check now changes the physics rate itself."

### B19: trust, but check

*On screen:* three quick cards:
- **"Before"**: the pins, recording the old guards' timing.
- **"After"**: 2,844 of 2,844 checks passing.
- **"Cost"**: a bar of a 16.7 ms frame, with a sliver showing a guard's 0.03 ms.

**Liam:** "Before touching the old guards, every move they made was recorded. After the switch,
that record caught three tiny timing slips, one or two ticks each, fixed in the code. All 2,844
older checks still pass. And the cost? About three hundredths of a millisecond per guard per
frame. A frame has sixteen point seven."

## TRY (your turn)

### B20: the broken guard

*On screen:* the starter project in Godot; the guard creeps: one step, a pause, one step.

**Liam:** "Your turn. Open the starter. This guard is broken in a way you now understand: he
takes one step, then waits. Why?"

### B21: ⏸ Pause and guess #3

*On screen:* the starter's `walk_to_point.gd`, the `return SUCCESS` line glowing. Countdown ring.

**Liam:** "The walk says it's done after one step, so the checklist moves on to wait. … It
should say Running until he gets there."

### B22: the check fails, and teaches

*On screen:* the terminal: `GODOT_PROJECT=teach/starter scripts/run-test.sh check_walk.gd 60`,
and its real FAIL line: "He stopped 9.98 m short of it … Hint: Check if the action is returning
SUCCESS before reaching the point."

**Liam:** "The check plays the scene and watches the guard. It doesn't just say wrong; it says
what he did, nine point nine eight metres short, and gives a hint."

### B23: the fix, the pass

*On screen:* the fix typed in (Running until arrived, then Success). Rerun: two green PASS lines.
The guard walks the whole way, waits, and walks on.

**Liam:** "Running while he's on his way, Success when he's there. Run it again. Green. That
feeling is the whole point."

### B24: a challenge

*On screen:* the starter's tree with an empty third slot, glowing.

**Liam:** "Ready for more? Give the starter's guard the game's Investigate plan. Where in the
priority list does it belong, and why? The kit is in the repository, under teach."

## CLOSE

### B25: what the checks prove, and what they don't

*On screen:* two columns, "A check proves" / "A check can't prove".

**Liam:** "A passing check proves your code makes the guard behave the way it measures. It can't
prove you understood why. Only a real person trying it shows that." *(The tryout line, from
teach/REPORT.md: who tried it, or "There was no tryout yet, so how well this teaches is
predicted.")*

### B26: who did what, and what's next

*On screen:* a credits-style card.

**Liam:** "The author chose the technique and wrote the objectives and the four exercises.
Claude Code wrote the code, the tests and the checks. Next: pathfinding, so the guards stop
walking in straight lines. Revision shown: `<game revision>`."

### B27: Verdict

*On screen:* two columns.
- **Working, shown in tests:** the tree in both missions, the meter, F3, the four checks.
- **Not yet shown:** how it feels in play; the tryout; pathfinding.

### B28: Your Turn

*On screen:* a Walker prompt, read aloud:

> Add an Investigate branch to the starter's guard: when his suspicion is at least 0.3 and he
> loses sight of the player, he walks to where he last saw her, looks around for four seconds,
> and goes back. Write a check that fails before you add it.

**Liam:** "Back to where we started: you now know how this guard decided to stop. Go build one
that decides something new."

### B29: the regular outro

`ClaudeTitleOutro`: the exact title, then `@NikBearBrown`. Liam reads the title, then "At Nik Bear
Brown". No music.
