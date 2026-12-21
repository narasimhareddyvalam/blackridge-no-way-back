# Mission 1's hit, replayed by the shelter camera — Design

**Date:** 2026-12-17. **Status:** approach chosen by the author ("go with A, the replay"); the details below
are Claude Code's calls, for the author's look.

## Intent

The author, 2026-12-17: "i think i want the gamer to hit the the pedestrian, it should be seen from the van
first and then it should be a cinematic shot soon after showing him hitting or a cctv camera shot or
something like that kind of giving a hint to user someone recorded it".

The player already drives into the man (it is played, not a cutscene). What is new is a hint, soon after the
impact, that the hit was recorded, which the player sees and Ethan doesn't (C72: "ethan believes no one saw
him but he doesnt know people are watching").

## Approaches

The approaches were offered in chat on 2026-12-17:

- **A, a replay of the hit through the bus shelter's camera** (chosen). The game records the van and the man
  through the encounter and plays the last seconds back from the shelter camera's lens, as security footage.
  Watching footage is what says "recorded". It is the most work: the man's ragdoll and the van are recorded,
  then put back exactly as they were.
- **B, slow motion, live.** Time slows at the impact and the view cuts to the shelter camera while he is
  thrown. It is cheaper, but reads as an action camera, not footage.
- **C, the aftermath only.** The shelter camera shows the body and the stopped van after the impact. It is
  the cheapest, but doesn't show the hit.

## The design

1. **Seen from the van first, as built.** The man steps out too late to stop, the van is held to its lane,
   and the impact is seen through the windshield: the 2-second cut in third person, the view itself in first
   person.
2. **Recording.** From the moment the man appears (the oncoming van sent) until the van comes to rest, every
   physics frame records three things:
   - the van's transform and its clock (the dash's time, 23:42 on);
   - every bone of the man in the world, read after his ragdoll, so his walk, the impact and the fall are
     all on the tape.
3. **As the van comes to rest: the replay.** The tape plays back through the bus shelter's solar camera:
   - It runs from 2.5 s before the impact until the van reaches the camera (or to its stop, if it stops
     short). The van comes down the hill road at the camera, its lights full on; he steps out onto the
     crossing in its beams; the impact; the van comes on and passes beneath the camera. The camera's
     first frame with the van there then holds a moment, still, fading to black: the van stops out of
     its view (Mission 3's "It does not stop").
   - The live van and man are held still while it plays. The van's own physics pauses, and the man's ragdoll
     bodies are frozen. Both are driven from the tape, then put back exactly where they were. Nothing is
     shoved: the van moves only by its pose.
   - **Its look** is security footage:
     - black and white with heavy grain, no letterbox bars, the tape shown at 15 frames a second;
     - a label, "CAM 04  HILL RD / BUS SHELTER";
     - a blinking red "● REC";
     - the time, "THU  23:52:07". Thursday is canon (Mission 3's "A bus shelter's camera, Thursday, 23:52"),
       and so is the time (point 8).
   - E, Enter or Space skips it, as every cutscene.
4. **Then Ethan's shock** (C67, the clip as built), from outside through the cracked windshield.
5. **Then "DRIVE."** It comes when both shots have played. The van is held until then, where it used to be
   held 4.0 s after the stop.
6. **The shelter camera faces what it records: the oncoming van.** The shelter stands 10 m past the
   crossing, the way the van comes down (the author, on seeing the first footage, where the camera stood
   behind the van and the van's body hid the impact: "Move the shelter past the crossing"). Its camera is on
   the roof's road-side corner nearer the crossing, so its own roof is behind it, and its head turns on its
   arm toward the crossing, where it had looked straight across the road.
   - The shelter's first place, 10 m before the crossing, stays a clearing. The forest's random trees, on
     which the man's fall and the oncoming van's hiding depend, are as they were; the new place is cleared
     after the forest's draw.
   - The BUS STOP flag moves with it, two road samples (4 m) beyond it.
   - The cleanup's close-up of its red light (§7.3, shot 5) moves round to the head's front.
7. **The van's number:** its own front plate reads "BR 048" (as its rear door's does), facing the camera as
   the van comes: Mission 3's video says "The van: BR 048", and the cleanup reads it ("BR zero four eight").
   Nothing is added.
8. **Its clock is canon's:** the impact's frame reads 23:52:07, whatever the dash said.

## Constraints kept

- The shock clip, the A5 shaders, the A6 effects and the A7 clips stay as built. No new lights, no new
  controls, no shader in `game/shaders/`.
- The CCTV look is the cutscenes' own grade with other values (`film_grade.gdshader`'s saturation, contrast,
  grain, tint and vignette).
- One writer each:
  - the van moves only through `freight_van.gd` (`show_replay` / `end_replay`);
  - the man's pose only through `pedestrian.gd` (its own pose layer after his ragdoll);
  - the camera only through the cutscene director.
- It plays once, at the hit. Continuing from the hit's checkpoint doesn't replay it (C38, C67).
- E skips it only after its first 1.5 s: E is a driver's first key after a crash.

## Changes to what was decided

- **C67's timing:** "DRIVE." came 4.0 s after the stop and now comes after the replay and the shock. This
  re-pins Assignment 7's PIN4 (`test_shock_pins`) and `test_shock_state` for the reason this design
  requires. The clip itself is unchanged.

## Left to the builder

The lens, framing and exact grade values, the replay's lead time and end hold, the number's size and place
on the doors.
