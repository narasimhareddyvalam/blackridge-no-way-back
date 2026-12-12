# NARRATION: How Does a Guard Decide?

As built from build/plan.json; voiced by Kokoro `am_onyx` (Liam, in for Bear); 33 beats, 1591 words, 462.7 s measured. The script the author approved is SCRIPT.md (draft 2, `b85bc29`); BUILD-LOG.md lists where this follows the toolkit's laws instead.

## B00 · ASK · 14.9 s

Namaste. This is Liam, in for Bear. This is Blackridge: No Way Back, a crime thriller you play from a delivery van on a rainy night. The prompt on screen is a reconstruction; the real work began from the author's brief. Today, one question: how does a guard decide what to do?

## B01 · BLUF · 10.4 s

The guards decide for themselves. Six guards in two missions, and every tick, a fresh choice made by a behaviour tree. Here is how that works, and how you can build one.

## B02 · HOOK · 14.0 s

Mission Two, at night, in the rain. This guard is walking his round. Nobody wrote a line saying stop here. Watch the panel over his head. The moment he sees Ethan, he stops and turns. By the end of this video, you'll know exactly why, and you'll have fixed a guard yourself.

## B03 · FRAMEWORK · 14.8 s

Most of us start with if-statements, or a state machine: boxes with arrows between them. With five behaviours, you may need twenty arrows, and every new behaviour means rewiring the rest. A behaviour tree swaps the tangle for one priority list. Ask the most urgent thing first.

## B04 · FRAMEWORK · 13.1 s

A behaviour tree runs on a heartbeat. Sixty times a second, the game asks the guard one question, starting at the top of his tree: what do you do right now? Each heartbeat is called a tick. The guard doesn't remember a plan; he re-decides every tick.

## B05 · FRAMEWORK · 13.5 s

Every part of the tree answers with one of three words. Success: done, it worked. Failure: done, it didn't. And the clever one, Running: not done yet, ask me again next tick. Running is what lets an action take time. Walking ten metres takes hundreds of ticks.

## B06 · FRAMEWORK · 14.8 s

Two kinds of branch do the deciding. A Sequence is a checklist: walk to the point, and then wait, and then pick the next point. It stops at the first item that isn't finished. If an item is still running, the Sequence comes back to that same item next tick, instead of starting over.

## B07 · FRAMEWORK · 11.9 s

A Selector is a priority list: plan A, or else plan B. Every tick it starts at the top. Notice the player? No, that fails, so it falls through to Patrol, which is running. It stops at the first plan that doesn't fail.

## B08 · PAUSE AND GUESS · 12.6 s

Now the player walks into view. Which plan runs? Plan A, Notice. Because the tree starts from the top every tick, a higher plan takes over on the same tick it becomes true. Order is priority. Swap them, and the guard walks right past you.

## B09 · FRAMEWORK · 15.8 s

Seen or not seen is too blunt. Real guards squint first. So each guard has a suspicion meter from zero to one. Ten metres away, in plain sight, it fills in one second. Closer, or running, it fills faster. Out of sight, it drains. A glimpse makes him curious; a long look gets you caught.

## B10 · SOURCE · 17.6 s

This isn't just a student trick. In 2005, Damián Isla of Bungie described how Halo 2's enemies were organised: a hierarchy of about fifty behaviours, which he called a behaviour DAG. It's the example usually cited for behaviour trees in games. That's his description of his game. Ours is a small cousin.

## B11 · OBJECTIVES · 16.7 s

The practice kit is for anyone who knows a little Godot but has never written game AI. After the tutorial, you can make a tree from selectors and sequences; make the guard's meter rise and fall with what he sees; make him finish walking before he moves on; and set the priority so he stops patrolling when he notices you.

## B12 · SHOW · 14.2 s

Back in the game. Press F3, and every guard shows his mind. The panel over his head lists his tree, each row coloured by its answer on this tick. Under his name, the suspicion meter. On the ground, his sight cone. Same colours as before: green, red, gold.

## B13 · SHOW · 13.3 s

Watch the top row. The tick Ethan steps into the cone, Notice turns green, and Patrol below it isn't even asked any more. The guard stops and turns, on that same tick. His meter starts to climb, so Ethan backs away, out of the guard's sight.

## B14 · SHOW · 14.0 s

He's lost him, but the meter passed a third, so the next plan down takes over: Investigate. Walk to the last place he saw Ethan, running. Look left and right for four seconds. Then forget it, and walk back to his round. Every gold row is an action that isn't done yet.

## B15 · PAUSE AND GUESS · 14.1 s

Pause and guess. Ethan sprints after a guard, from behind, out of his sight. Does the guard know? He does. Running feet are heard within six metres. The guard turns to investigate, sees Ethan, and Ethan is caught. The escape fades and starts again. Sneak, don't sprint.

## B16 · SHOW · 13.9 s

Mission Three. Armed men, the same tree code, different branches. A glimpse is Alert: stop and face him. Once the meter passes half, he's sure, and Attack wins, because it sits above Alert. Ethan only fires back at a man who is already after him.

## B17 · CODE · 11.4 s

Three lines carry the whole idea. First, the Selector. It ticks each child from the top, and the moment a child doesn't fail, it returns. That return is priority. Anything below it isn't even asked this tick.

## B18 · RESULT · 16.8 s

Here's that return in action, replayed from the fight. The man glimpses Ethan: Alert. The tick his meter reaches a half, Attack takes over, because it sits higher. The priority test checks exactly this, by real key presses: Alert on the very tick he first sees Ethan, Attack on the tick the meter reaches a half.

## B19 · CODE · 11.9 s

Second, the Sequence. When a child says running, the Sequence returns running too, and remembers where it was. Next tick it resumes that same child. That's patience: the walk gets to finish before the wait begins.

## B20 · RESULT · 11.1 s

And here it is in the practice project. The walk stays running until the guard reaches the point. Only then does Wait start, for one second, and then the next point. Watch the panel: one gold row at a time.

## B21 · CODE · 12.5 s

Third, the meter. Each tick it adds the fill rate times delta. Delta is the length of this tick, in seconds. So the meter fills in one second whether the game runs sixty ticks a second or thirty. That's fairness, at any speed.

## B22 · FALSIFIABILITY · 16.7 s

Here's a real bug. Add a little every tick instead, and it looks perfect at sixty. Run physics at thirty, and the guard takes twice as long to spot you. The deeper trap: rendering at thirty frames doesn't change the physics. It still ticks sixty times. The author caught that, so the check changes the physics rate itself.

## B23 · EVIDENCE · 16.1 s

Before touching the old guards, every move they made was recorded. After the switch, that record caught three timing slips of a tick or two, fixed in the code. All two thousand eight hundred and forty-four checks pass. And the cost? About three hundredths of a millisecond per guard per frame, out of sixteen point seven.

## B24 · TRY · 13.3 s

Your turn. In the starter project, this guard is broken in a way you now understand. He takes one step, then waits a whole second, then one more step. Pause and guess: why? The walk says it's done after one step, so the checklist moves straight on to Wait.

## B25 · TRY · 12.5 s

Run the check. It plays the scene and watches the guard. It doesn't just say wrong. It says what he did: he stopped nine point nine eight metres short of the point. And it gives a hint: check if the action is returning success before reaching the point.

## B26 · TRY · 12.6 s

The fix is two lines. If he has arrived, return success. Otherwise return running. Run the check again, and both lines pass: he reaches the point, waits, and walks on. That moment, red to green, is the whole point of the kit.

## B27 · CHALLENGE · 14.9 s

Ready for more? Give the starter's guard the game's Investigate plan: when his meter is past a third and he loses sight of you, he walks to where he last saw you, looks around, and goes back. Where in the priority list does it belong, and why? The kit is in the repository, under teach.

## B28 · LIMITS · 13.2 s

Be honest about what a check proves. It proves your code makes the guard behave the way it measures. It can't prove you understood why. Only a real person trying it shows that. No one has tried the kit yet, so how well it teaches is still a prediction.

## B29 · CREDITS · 14.5 s

Who did what. The author chose the technique, wrote the four objectives and exercises, and caught the tick-rate trap. Claude Code wrote the code, the tests and the checks. Next step: pathfinding, so the guards stop walking in straight lines. The revision shown is on screen.

## B30 · VERDICT · 13.3 s

Let's recap with Claude. Working, and shown in tests: the tree in both missions, the meter, the F3 view, four checks that fail until you're right. Not shown yet: how it feels in play to a human, and pathfinding. Judgement on fun stays human.

## B31 · HANDOFF · 27.8 s

Your turn. Paste this into Claude. Please use Walker to help me add an Investigate branch to the starter's guard: when his suspicion is at least 0.3 and he loses sight of the player, he walks to where he last saw her, looks around for four seconds, and goes back. Write a check that fails before you add it. It makes the test come first. Judge the answer on one thing: does the check fail for the right reason before the branch exists? You now know how this guard decided to stop. Go build one that decides something new.

## B32 · OUTRO · 4.2 s

How Does a Guard Decide? At Nik Bear Brown.
