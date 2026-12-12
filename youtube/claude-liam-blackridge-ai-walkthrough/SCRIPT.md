# SCRIPT (draft for the author's approval): "Blackridge: Teaching a Guard to Decide"

**Status:** draft by Claude Code, 2026-12-12. **Nothing is captured or rendered until the author
approves this script** (the author, 2026-12-11).

**Workflow:** Brutalist `godot-waikthrough` (the toolkit's spelling) with the `walker` modifier;
narrator Liam (local Kokoro voice, as in Assignments 7 and 8); 4K landscape. The `show-tell`
skill the handout suggests for Explain is not in the toolkit checkout. Explain uses the toolkit's
`ai-explainer` drawn beats instead, unless the course's version arrives.

**Length:** about 11 minutes, within the 15-minute limit. Explain about 2.5 min; Show about 5 min
(the longest); Try about 2.5 min; the close about 1.5 min.

**Captures (windowed Movie Maker runs, only with the author's OK, one batch):**
- Mission 2's escape and Mission 3's hangar, F3 on, driven by scripted key input. Each is
  labelled on screen "scripted-input capture", not a human playtest.
- The terminal running the checks. These are real runs; their text is shown as captured.

Code shown on screen is read from the files at the shown revision, never retyped.

---

## B00: the ask (walker opening)

*On screen:* the Claude composer with this prompt, labelled "illustrative reconstruction, not a
transcript":

> Please use Walker to convert my game design document about Blackridge: No Way Back, a rainy-night
> crime thriller you play from a delivery van, into a playable Godot project. The guards in
> Mission 2's warehouse escape and Mission 3's airfield fight should decide for themselves:
> patrol, notice, search, chase, attack.

**Liam:** "This is what was asked for. And this film is about one piece of the answer: how a
guard decides."

## B01: what was built

*On screen:* the plain summary card.

**Liam:** "Here's what exists. Six guards in two missions, each one run by a behaviour tree
written from scratch and fed by a suspicion meter. Press F3 and you see what each guard is
thinking. And there's a teaching kit: a starter project, a solution, and four exercises whose
checks fail until you get them right. What it doesn't have: the guards walk in straight lines.
There's no pathfinding yet."

## EXPLAIN

### B02: the problem

*On screen (drawn):* a guard, a player, a question mark.

**Liam:** "A guard the player doesn't control has to choose, many times a second: keep walking,
turn and look, go check, or shoot. One long list of if-statements turns into a tangle the moment
you add a behaviour."

### B03: a tree that answers

*On screen (drawn):* a root, with ticks pulsing down.

**Liam:** "A behaviour tree asks the same question every tick, from the top. Every node answers
one of three words. Success: done, it worked. Failure: done, it didn't. Running: not done yet,
ask me again next tick. That third answer is the whole trick. It lets an action take time."

### B04: Selector and Sequence

*On screen (drawn):* a Selector with Notice above Patrol; a Sequence of walk, wait, next point.

**Liam:** "Two kinds of branch do the deciding. A Sequence means 'and then': walk to the point,
and then wait, and then pick the next one. It stops at the first child that doesn't succeed. A
Selector means 'or', in priority order: notice the player, or else patrol. It stops at the first
child that doesn't fail. So the order of a Selector's children is their priority."

### B05: where games use it

*On screen:* the citation card. Damián Isla, "Handling Complexity in the Halo 2 AI", GDC 2005.

**Liam:** "This isn't new. At GDC in 2005, Damián Isla described how Halo 2's AI was organised:
a hierarchy of behaviours he called a behaviour DAG, about fifty of them. It's the example usually
cited for behaviour trees in games. That's his description of his game. Ours is much smaller."

### B06: the suspicion meter

*On screen (drawn):* a bar filling while the guard sees, draining when he doesn't.

**Liam:** "Seen or not seen is too blunt. So each guard has a meter from zero to one. In sight,
it rises: one second to fill at ten metres, faster when you're close or running. Out of sight, it
drains. The tree reads the meter. A glimpse makes him look. A long look gets you caught."

### B07: the learner and the objectives

*On screen:* the four objectives, word for word from the brief.

**Liam:** "The teaching kit is for someone who has finished this course's first seven
assignments and has never written game AI. Afterwards they can do four things." *(He reads the
four objectives as the author wrote them.)*

## SHOW

### B08: Mission 2, noticed

*On screen:* the escape, F3 on (scripted-input capture). Ethan steps into a patrol guard's cone.
The Notice row turns green, the meter bar rises, the cone turns red.

**Liam:** "Mission 2. The debug view is on. Watch the cone. The moment he steps into it, the top
branch, Notice, answers success. The guard stops and turns, on that same tick. That's priority in
action."

### B09: Mission 2, investigate and search

*On screen:* Ethan slips behind cover. Investigate goes yellow (RUNNING). The guard walks to the
marker, looks left and right, then returns to his round.

**Liam:** "He's gone, but the meter passed a third, so Investigate takes over. Walk there, running.
Look left and right for four seconds, running. Then forget it and go back to the round. Every
yellow row is an action that isn't done yet."

### B10: Mission 2, heard

*On screen:* Ethan runs behind a guard. The meter jumps; the guard turns toward the sound.

**Liam:** "Running near a guard makes noise, even out of sight. Walking doesn't."

### B11: Mission 3, alert to attack

*On screen:* the hangar, F3 on. One of Adrian's men glimpses Ethan: Alert, then Attack at half a
meter.

**Liam:** "Mission 3, the armed men. Same tree code, different branches. A glimpse is Alert: stop
and face him. At half a meter he's sure, and Attack wins, because it sits above Alert in the
Selector."

### B12: Mission 3, a shot heard

*On screen:* a shot from out of sight; Chase goes yellow; the man runs, searches, returns.

**Liam:** "A shot carries across the whole airfield. He runs to where he heard it, searches for
five seconds, then walks his round again."

### B13: the key lines, and what they do

*On screen:* `selector.gd`'s loop beside the B08 moment; `sequence.gd`'s RUNNING return beside
the walk in B09; `suspicion_meter.gd`'s `value + rate * delta` beside the filling bar.

**Liam:** "Three lines carry most of it. The Selector returns at the first child that doesn't fail.
That's why noticing beats patrolling. The Sequence returns RUNNING without moving on. That's why
he finishes walking before he waits. And the meter multiplies by delta, seconds, not ticks. That's
why it fills in one second at sixty ticks or thirty."

### B14: the evidence

*On screen:* the test report's lines: 2,844 of 2,844; the pins; the budget table.

**Liam:** "Before changing anything, the old guards' timing was recorded. Afterwards the pins
caught three drifts of a tick or two, which were fixed in the code, not the tests. Every earlier
test still passes. The cost is about three hundredths of a millisecond per guard per frame,
against a budget of a tenth."

## TRY

### B15: the starter

*On screen:* `teach/starter` open in Godot; the guard creeps (one step, a wait, one step).

**Liam:** "Your turn, in the starter. This is Exercise 3. The guard's walk action says it's done
after one step, so the Sequence moves on and he waits after every step."

### B16: the check fails, and teaches

*On screen:* the terminal: `GODOT_PROJECT=teach/starter scripts/run-test.sh check_walk.gd 60`
and its real FAIL line: "He stopped 9.98 m short of it… Hint: Check if the action is returning
SUCCESS before reaching the point."

**Liam:** "The check plays the scene and watches. It tells you what the guard did, nine point
nine eight metres short, and gives you a hint."

### B17: the fix, the pass

*On screen:* `walk_to_point.gd`: answer RUNNING until arrived, then SUCCESS. The check rerun:
PASS on both lines.

**Liam:** "Running while he's on his way, success when he's there. Run it again. He reaches the
point, waits, and walks on."

### B18: a challenge

*On screen:* the starter's tree with a blank third branch.

**Liam:** "Then try one beyond the exercises: give the starter's guard the game's Investigate
branch. Where in the Selector does it belong, and why?"

## CLOSE

### B19: what the checks prove, and what they don't

**Liam:** "A passing check proves your code makes the guard behave the way the check measures.
It doesn't prove you understood why. Only a real person trying it shows that." *(The tryout line
is filled from teach/REPORT.md: who tried it, or "There was no tryout, so how well this teaches
is predicted.")* "Next step: pathfinding, so the guards stop walking in straight lines. The
author chose the technique and wrote the objectives and exercises. Claude Code wrote the code,
the tests and the checks. Shown: revision `<game revision>`."

### B20: Verdict

*On screen:* two columns.
- **Working, observed in tests:** the tree in both missions; the meter; F3; the checks.
- **Untested or open:** how it feels in play; the tryout; pathfinding.

### B21: Your Turn

*On screen:* a Walker prompt.

> Add an Investigate branch to the starter's guard: when his suspicion is at least 0.3 and he
> loses sight of the player, he walks to where he last saw her, looks around for four seconds,
> and returns. Write a check that fails before you add it.

**Liam:** reads it and invites the viewer to try it from the repository.

### B22: the regular outro

`ClaudeTitleOutro`: the exact title, then `@NikBearBrown`. Liam reads the title, then "At Nik Bear
Brown". No music.
