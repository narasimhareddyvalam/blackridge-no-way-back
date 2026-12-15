# CHECKS-REPORT — How Does a Guard Decide?

Written before the first render (ai-explainer PROOF GATE); B15, B18 and the timing updated 2026-12-12 after the footage was recorded. Classification per beat (nopunt):
SHOW = the claim is enacted on screen; HOLD = a justified still; CARD = a pure judgement line.

**33 beats:** 31 SHOW / 2 justified HOLD (B01 hesitant writer, B30 verdict: locked bookends) / 0 PUNT.

| Beat | Act | Class | What the viewer watches |
| :-- | :-- | :-- | :-- |
| B00 | ASK | SHOW | the composer types the reconstructed Walker prompt (labelled), then three result lines |
| B01 | BLUF | HOLD (bookend) | the hesitant writer: "follow a script" corrected to "decide for themselves" |
| B02 | HOOK | SHOW | real gameplay: the guard walks, sees Ethan, his panel flips to NOTICE |
| B03 | FRAMEWORK | SHOW | arrows multiply between five behaviours (counter to 20), then one priority list |
| B04 | FRAMEWORK | SHOW | a heartbeat lights the tree's root; the tick counter climbs |
| B05 | FRAMEWORK | SHOW | the three answers land on their spoken words |
| B06 | FRAMEWORK | SHOW | a checklist: step 1 holds RUNNING, turns SUCCESS, the next lights |
| B07 | FRAMEWORK | SHOW | the tick falls through Notice (FAILURE) to Patrol (RUNNING) |
| B08 | GUESS | SHOW | pause-and-guess ring, then Notice succeeds and Patrol greys |
| B09 | FRAMEWORK | SHOW | the meter's curve rises in 1 s and drains over 2 s |
| B10 | SOURCE | SHOW | the citation, what it says, and how far ours goes |
| B11 | OBJECTIVES | SHOW | the author's four objectives tick in, verbatim |
| B12 | SHOW | SHOW | real gameplay with F3; cards name panel, meter, cone |
| B13 | SHOW | SHOW | real gameplay: Notice turns green; Ethan backs away |
| B14 | SHOW | SHOW | real gameplay: Investigate, look around, back to the round |
| B15 | GUESS | SHOW | real gameplay: Ethan sprints after the guard, is heard at 5.9 m, seen, caught; the escape starts again (recorded rather than shown as test output: every implemented feature needs footage) |
| B16 | SHOW | SHOW | real gameplay, Mission 3: Alert, then Attack |
| B17 | CODE | SHOW | selector.gd verbatim, the tick and return lines highlighted on their words |
| B18 | RESULT | SHOW | B16's take replayed (labelled), with the priority test's two real PASS lines on their words |
| B19 | CODE | SHOW | sequence.gd verbatim, the RUNNING return highlighted |
| B20 | RESULT | SHOW | teach/solution's guard walks the whole way, then waits |
| B21 | CODE | SHOW | suspicion_meter.gd verbatim, the delta line highlighted |
| B22 | FALSIFIABILITY | SHOW | two meters fill together at 60, split at 30; the trap card |
| B23 | EVIDENCE | SHOW | 7/7 pins, 2844/2844, the frame bar and the AI's sliver |
| B24 | TRY | SHOW | teach/starter's guard creeps; question, then answer card |
| B25 | TRY | SHOW | the check's real FAIL lines; what he did; the hint |
| B26 | TRY | SHOW | the fix, verbatim, two lines highlighted; PASS 2/2 note |
| B27 | CHALLENGE | SHOW | the priority list with an open slot for Investigate |
| B28 | LIMITS | SHOW | two columns: a check proves / can't prove; the tryout status |
| B29 | CREDITS | SHOW | who did what, next step, the revision |
| B30 | VERDICT | HOLD (bookend) | the locked ClaudeVerdictArtifact |
| B31 | HANDOFF | SHOW | the composer types the viewer's prompt, read aloud and discussed |
| B32 | OUTRO | — | the locked ClaudeTitleOutro, spoken, no music |

**Teaching arc:** FRAMEWORK ✓ (B03-B09 before the examples) | WORKED EXAMPLE ✓ (B12-B20, B24-B26) |
FALSIFIABILITY ✓ (B22: a real bug that passes at 60 and fails at 30; B28: what a check can't
prove) | SCAFFOLDED TASK ✓ (B24-B27: the broken guard, the failing check, the fix, a challenge) |
BOOKENDS ✓ (B00 ask, B01 BLUF, B30 verdict, B31 handoff, B32 outro) | NO-SOURCE-NO-VERDICT ✓ (B10
cites Isla, GDC 2005, and states how far the claim goes; every number on screen comes from a
log named on screen).

**The handout's film requirements:**
- Explain → Show → Try: B02-B11 / B12-B23 / B24-B27.
- Real captured play in Show: B02, B12-B16, B18 (replay), B20, B24.
- The key lines of the implementation, each followed by the behaviour it produces: B17→B18,
  B19→B20, B21→B22.
- A Try challenge a viewer can attempt from the repository: B27, B31.
- Sources and test limits: B10, B15, B22, B28.
- Contributions and the revision: B29.
- The tryout's status: B28.
- Walker opening and summary: B00, B01.
- Verdict → Your Turn → the regular outro: B30-B32.
- At most 15 minutes: 7.7 min measured (462.7 s of narration, NARRATION.md).
