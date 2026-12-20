# FRICTIONAL — Development and Supervisory Record

The author's log of what they tried, expected, saw, checked and learned, with
human and AI work kept apart. Each entry is dated and points to a commit,
prompt, test log or capture. AI may organise these notes, but it does not
write the author's experiences. Entries marked "recorded by Claude Code"
contain facts only. Assignment 5's entries come first, as submitted at tag
`a5`; Assignment 6's begin under "Assignment 6" at the end.

Entry format used throughout this log: each dated entry records what I tried or expected, what
happened, what I checked or changed, what I learned or left unresolved, how I separated my decisions
from AI-assisted work, and the trace that supports the account. Entries labelled as recorded by
Claude Code are factual development records, not claims that I personally performed every
implementation or test.

## 2026-10-28 — Changing games for the final

I decided to change my game from Assignments 2–4 because I wanted to work on
something different for my final project. My previous game was a 2D horror
game, but I wanted to challenge myself by making a 3D first-person game with
better graphics and more interaction. I also wanted to build something that
feels more realistic and has an interesting atmosphere. That is why I chose
*Blackridge: No Way Back*. I felt this game would give me more opportunities to
work with lighting, weather, shaders, and the environment. I knew changing games
would mean more work, but I was more interested in this idea and wanted to try
something new.

- **Trace:** `7385eb8`; `docs/DEVELOPMENT_LOG.md`; project baseline recorded in the setup entry below.

## 2026-10-28 — Setup before the specification (recorded by Claude Code)

- Claude Code read the assignment brief and the project, and explained the
  requirements.
- At the author's request it initialized Git with a repo-only identity and made
  three commits:
  - `e81ec92`: the project as found;
  - `7385eb8`: the game-change note in `docs/DEVELOPMENT_LOG.md`;
  - `2b6b251`: the course wrapper `scripts/run-test.sh`, adapted for `game/`,
    with the baseline logs.
- Baseline at 60 fps through the wrapper: regression 64/64, integration 29/29.
- Claude suggested candidate effects (impact flash, night illumination, brake
  lamps) and textured objects. The author's choice is recorded in
  `CHANGE-BRIEF.md`.
- Claude created empty skeletons for `CHANGE-BRIEF.md`, `docs/LANGUAGE_NOTES.md`,
  `FRICTIONAL.md`, `TEST-REPORT.md`, `SOURCES.md` and `SUBMISSION.md`: headings
  and copied questions only.
- Correction recorded 2026-10-29: the line above said no shader content
  existed before `CHANGE-BRIEF.md`. That was true when it was written, but
  the author then drafted all three shaders from their own notes before
  writing the brief. The brief was committed (`2729c26`) before any shader
  was committed (`c055037`). No driver or test content existed before the
  brief.

## 2026-10-28 — My own notes (written 2026-10-29, looking back)

At first, I started working on the shaders before properly finishing my change
brief. I was trying to understand how shaders work in Godot, so I started
experimenting with the code instead of planning everything first. Later, I
realized that I should have written the brief first so I knew exactly what I
wanted to build and test.

I also changed some of my shader ideas. Initially, I was considering effects
like wet metal and rain, but I felt that they were not the best choice for my
game. Since my game is mainly from inside a van, I thought dashboard dimming
and foggy windows would make more sense. They would also be easier to notice
while playing.

I reviewed the CLAUDE.md draft and wanted the instructions to be more clear
about what Claude Code could and could not change. I wanted it to follow the
assignment requirements, avoid making unnecessary changes to my existing game,
and check the results properly. I also wanted the instructions to make it clear
which parts I would do myself and which parts Claude Code could help with.

- **Trace** (added by Claude Code): brief `2729c26`, committed before the
  first shader `c055037`; final choices in `CHANGE-BRIEF.md` §1; CLAUDE.md
  draft `ea88542` (`prompts/prompt-1.txt`, `sessions/session-1.jsonl`) and
  review `4bba9b2`.

## 2026-10-28 – 2026-10-29 — Agent work (recorded by Claude Code, facts only)

- **CLAUDE.md, session 1** (`ea88542`, review `4bba9b2`):
  - `claude -p` with the course's tool scope: success in 34 of 40 turns;
  - 4 Bash calls denied;
  - read-only `cat`/`grep` still ran outside the allowed list, so checksums of
    `game/shaders/` were the real guarantee: unchanged.
- **CLAUDE.md review** (`4bba9b2`): Claude listed the fixes; the author
  approved all of them ("yes, apply all fixes and commit"); Claude applied
  them.
- **Brief:** the author's `night_amount` default was 1.0 in the shader but
  0.0 in the brief. Claude flagged it. The author chose 0.0 and changed it
  themselves with a `!` command; Claude declined to edit the shader.
- **Driver and test** (`132a068`):
  - first run 29/30. The failure was a test bug: it counted one frame after
    the fade had finished. The test was fixed;
  - float rounding made the 60 fps fade land one frame late, so the driver
    now snaps within 1e-6;
  - then 30/30 at 30, 60 and 144 fps; existing suites 64/64 and 29/29.
- **Night cluster captures** (`5669a40`): the measured pixels at 0, 0.5 and
  1.0 equal the author's hand predictions exactly. At 2.0 the result differs
  from 1.0, so `hint_range` did not clamp a value set from code.
- **Hint experiment** (`5669a40`): under Compatibility both quads show
  64/128/192. Under a Forward+ comparison the data quad shows 137/188/225,
  which is the author's prediction. A diagnostic with a separate data-only
  texture gives the same split.
- **Fog** (`0b8fbb0`, `384e5b8`, `2204b55`):
  - textures written by code;
  - the first import defaulted to Detect, no mipmaps, and detect-3D on; all
    were set explicitly;
  - calibration GL 0.5792 / DX 1.4208, and `fog_normal.png` 0.0033 / 1.9967;
  - Claude made both materials from the brief's values and added the overlays.
- **Flagged:** the author's `foggy_windshield.gdshader` draft does not match
  CHANGE-BRIEF §5. It uses a screen texture, is unshaded, has `ALPHA = 1.0`
  and only one uniform group. It needs rewriting by the author.
- **Fog shader rewritten** (`3bac73e`): the author rewrote it. The audit
  (`fe625c4`) then found two differences from the brief, multiply instead of
  `mix()` and fixed ROUGHNESS and SPECULAR values. The author settled both
  with a dated brief revision (`a09eb4e`).

## 2026-10-29 — What I accepted, changed or rejected

I did not accept every idea Claude suggested. I decided not to use brake lamps
because I wanted to focus on effects that I could notice more while driving. I
changed impact flash to night dashboard dimming and wet metal to foggy glass
because I felt they suited my game better.

When Claude pointed out that my fog shader did not match my brief, I rewrote it.
I also chose to keep `night_amount` at 0.0 and corrected it myself. Later, I
changed my Q2 and Q7 answers after Claude pointed out that my explanations were
not fully accurate. I used AI for suggestions, checking, and the parts the
assignment let it write (the CLAUDE.md draft, driver, tests, texture script,
materials, overlays, captures and audit), but I made the final decisions about
what to keep and change.

- **Trace:** candidate effects in the setup entry above;
  final choices in `CHANGE-BRIEF.md` §1; `night_amount` default in the agent
  log above; fog shader rewrite `3bac73e`; revised Q2 and Q7 in
  `docs/LANGUAGE_NOTES.md` (`e72e9d9`).

## 2026-10-29 — My own notes on testing

The recorded shader captures show how the dashboard colour and brightness
changed with different `night_amount` values. They also show how the fog
settings affect the windows, including the fog around the edges and the clear
area in the middle. In the hint experiment, Compatibility showed the same three
grey bands with values 64, 128 and 192 on both quads. In Forward+, the data
quad showed 137, 188 and 225, which matched my prediction. From this, I learned
that the renderer can affect how texture colour values are handled, so I should
not assume the same results in every renderer.

For the gameplay test, I wanted to check whether the shader effects worked
together with the existing controls. The L key is supposed to toggle the
headlights and make the dashboard fade between normal and night lighting. I
also wanted to check that the LIGHTS text and click sound still worked. The J
key is supposed to lower the driver's side window, and the fog overlay should
move together with it. These are the things I used to check whether the effects
were properly connected to the game. I played the game to check them. When I
pressed L, the light on the dashboard changed, I heard the switch click, the
LIGHTS text changed, and the headlights turned off and on. When I pressed J,
the driver's window went down with the fog.

- **Trace** (added by Claude Code): `evidence/captures/night_cluster_*.png`
  and `night_cluster_samples.txt`; `evidence/captures/fog/`;
  `evidence/captures/hint_experiment_compatibility.png`,
  `hint_experiment_forward_plus.png` and `hint_diagnose_results.txt`; playtest
  screenshot `evidence/playtest/os_screenshot_cockpit_headlights_on.png`;
  results in `TEST-REPORT.md`.

## Assignment 6

## 2026-11-07 — From choosing the effects to the brief (recorded by Claude Code, facts only)

- Claude Code checked the project: nothing for Assignment 6 existed (no particle
  node, no `a6` tag).
- It offered effects tied to the game's own events. The author chose A1 the wiper
  flick and A2 the roof spill on hard braking as Effect A, and B1 rain in every
  lamp's light and B2 exhaust vapour as Effect B, all four graded (C52; prompt
  log #131–#141).
- It wrote `docs/PARTICLE_RESEARCH.md`, moved the old brief to
  `docs/PHASE_BRIEF.md` (`7bbf0a4`) and added a headings-only template
  (`c1ee48f`).
- Asked to write the brief, it declined, quoting the assignment ("You write:
  CHANGE-BRIEF.md, every prediction, every verdict and the process-shader
  notes"), and gave step-by-step instructions instead.
- The author then supplied a completed draft
  (`~/Downloads/CHANGE-BRIEF-completed.md`, 2026-11-07 17:18). How the draft was
  written is not recorded here; the author's own entry below says.
- Claude Code reviewed the draft against the assignment and the code, and listed
  8 must-fix and 10 should-fix items.
- At the author's request it then:
  - corrected 14 technical errors: the billboard mode, vertex colour, size
    units, exact Godot names, A1's summary keys and the Assignment 5 shader
    names;
  - wrote in the author's decisions, chosen from its questions: both B effects
    graded, B1's condition (within 65 m of a lamp) and feature (collision with
    splashes), rain that appears already falling, four realism fixes, A2 moving
    with the van, the spill at the hit, AI-generated textures (later drawn by a
    script instead, #142), and having Claude Code propose the exact values;
  - proposed 59 values, marked † in the brief, from the author's descriptions
    and the research, for the author to check: directions, colours, visibility
    boxes, the previews' second triggers, the splash emitter and collider, B1's
    lifetime and streak size, and A2's gravity. Four of B1's frame-strip
    expectations and the two retrigger lines it wrote are marked † too;
  - left the price predictions and the other predictions as the author wrote
    them, except the peak-particle arithmetic (†).
- Open at the time, complete by the submission (the author, 2026-12-20: "i checked everything, so mark everything as complete"): the author's check of the † values; the B1 price predictions,
  made for 160 drops per lamp; the textures' model and prompts; and three points
  that only a windowed run or Step 6 can confirm.
- Trace: `7bbf0a4`, `c1ee48f`; `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`
  #131–#141; C52; the brief's "How it was made" line.

## 2026-11-07 – 2026-11-08 — The build, the tuning and the world (recorded by Claude Code, facts only)

- **Tried / expected:** the four effects built from the author's brief, then tuned toward
  real-world physics so they could be seen at night (#142–#149).
- **What happened:** the author's play of r1 found three faults, which Claude Code fixed (#160);
  Claude Code found that B1's splashes had never fired (#156); the author kept all four effects
  (#164).
- **Learned / still unresolved:** with real materials the effects could hardly be seen at night,
  which led to the tuning (#144, #146); B2 stays over its GPU budget (#167).
- **The build (#142–#144).** Asked to finish its own parts and leave the author's tasks for the
  end, Claude Code:
  - built the four effects, drawing their textures with a script instead of generating them
    (`5913f81`);
  - wired them to the game's events (`0a76154`);
  - wrote the configuration and state tests, the six mutations (all exit 1, `16fcdc5`), the
    previews, the strip script and the cost script (`42772e1`).
- **Its own mistakes, caught in its windowed checks:**
  - the † value `LampSplash` `emitting = false` (brief revision 1);
  - camera-facing particles drawn at the quad's size, ignoring their own scale (revision 4,
    `ae928ff`);
  - B1's streaks a quarter of their quad's width (revision 5, `ed6b45f`).
- **With real materials the effects could hardly be seen at night.** The author asked: "make
  sure its clearly visible like in real world. all the four effects!" (#144), then "make them
  more realistic" (#146). Claude Code tuned all four toward real-world physics as revision r1
  (#146–#149). The author picked ideas on an options page
  (#147), then kept the effects as tuned (#153). r1 stayed uncommitted until the author's
  verdicts; its record and patch were committed first (`2a2d3a1`–`5d4112d`), and the author
  kept it after playing (#164), committed with its strips in `1c8447b`.
- **The world around the effects (#150–#158), at the author's requests.**
  - Each was done one step at a time, after the author approved it:
    - street lamps that light downward like real ones;
    - the depot lit from its wall;
    - the author's pasted brief for a photorealistic rainy road, in five steps (the wet road,
      an amber streetlight built in Blender, the lamps' rain and splashes, the roadside, the
      rendering).
  - Uncommitted until the author's verdict, with a committed patch (`89cd9a3`–`8889880`);
    kept after the author's play (#164) and committed after r1.
- **What the author caught:**
  - "those lights at shed looks so bad", which led to security lights on the depot's wall
    (#151);
  - "those lights shouldnt light up entire depot" (#152);
  - "the street light lits entire road" (#155).
- **What Claude Code found:**
  - B1's splashes had never fired: in Godot 4.7.2 a drop that vanishes on contact sets off no
    collision sub-emitter (#156);
  - its first bend guardrail stood on the curve's inside, because a helper it reused returns a
    curve's inside (#157);
  - new turf looked like snow under the moon (#157);
  - the moon's glint made wet surfaces silver and the pines look frosted (#158).
- **The submission's agent parts (#159):**
  - the F9 vsync key, approved by the author (`c5e307d`);
  - the Effect A mutations repeated on r1, all exit 1;
  - the previews rechecked;
  - `SUBMISSION.md`, `TEST-REPORT.md` and `README.md` brought up to date.
- **The author's play of r1 (#160)** found three faults, which Claude Code fixed:
  - the title screen showed frozen rain: the lamps' rain, paused with the title, now hidden;
  - "the hard break water falling down effect isnt working": the spill fired, but the wet
    glass drew over it, so it now draws after the glass;
  - "the right wiper isnt doing that effect": the passenger blade now leaves its water, which
    the driver's blade wipes.
- **The strips (#163).** The author asked Claude Code to run them ("can you run them for me";
  the handout has the student run them). Claude Code ran 22 and read each. Two of its #160
  predictions were wrong: A1's passenger line on frame 10, and A2's streams on frame 15. A shell
  mistake first made one wrongly named folder per round; the folders were deleted and the
  variants run again.
- **The verdicts (#164).** "i played and all look good proceed": all four effects kept, against
  two of Claude Code's readings (A1's passenger line too bright in the office floodlight, A2's
  streams too white). Committed in the handout's order: r0's strips (`2b9e327`), r1 with its
  strips and the verdict (`1c8447b`), the world changes (`1dfe865`).
- **"do everything for me please" (#165).** At the author's request, Claude Code:
  - wrote the brief's revisions 6–10 for the kept changes;
  - reviewed `CLAUDE.md`, correcting 18 line references that later commits had moved;
  - ran Effect A's mutations again (all exit 1) and the cost script;
  - measured the GPU price with Apple's Metal Performance HUD, since Godot's GPU timer reads 0
    on Metal.
- **Step 6 (#170–#171).** At the author's direction, Codex, in its own session, saved
  `game/shaders/particles_generated.gdshader` by Godot's conversion of a unique copy of
  `ExhaustPlume`'s process material, saved the scratch scene, and wrote line references and an
  explanation into `TEST-REPORT.md`, labelled by Codex as "AI-prepared technical reference notes,
  not an independently written student answer". Asked afterwards, Claude Code had declined Step 6,
  citing the handout. The author's account: "i told codex what to do exactly, i typed my code and
  gave and etc. so keep everything of codex work and mention that i pasted everything to codex what
  to do etc".
- **The author's decisions (#167, #168):** B2 kept over its GPU budget; the † values accepted;
  the lay-by walls kept for now; the human checks answered as "everything i asked for is
  delivered as it is."
- **Own notes:** added below at the author's request, with AI-assisted wording and attribution.
- **Trace:**
  - `8c3e636` to `1dfe865`, and the commits after it;
  - `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` #142–#171;
  - `docs/TUNING.md`, `HANDOFF.md`.

## 2026-11-07 — My own notes (added 2026-11-08)

AI-assisted wording based on the recorded work, added at the author's request.

- **Tried / expected:** I chose wiper flicks, roof spills, lamp rain and exhaust vapour to make the rainy driving scenes feel more realistic.
- **What happened:** During playtesting, I found frozen rain on the title screen, a hidden roof spill and missing passenger-wiper water.
- **Checked or changed in response:** I asked Claude to fix those problems, then played the revised game and accepted all four effects.
- **Learned / still unresolved:** The work showed that passing automated tests does not guarantee visible effects; exhaust remains over its GPU budget, and detailed visual checks are not individually documented.
- **Human vs AI:** I chose the effects and approved their appearance; AI helped with implementation, tuning, testing, and the process-shader conversion and notes.
- **Trace:** `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` #160, #164–#171; `docs/TUNING.md`; `TEST-REPORT.md`; this conversation's approval to add these notes.

## Assignment 7

## 2026-11-22 — The four clips (recorded by Claude Code, facts only)

- **The pair (#362-#376).**
  - The author chose "Phone ring + get in van" (#365). Claude Code drafted the brief, marked its
    own proposed values with †, and wrote the pins before any clip (PIN1-PIN3, 3/3).
  - The ring: a code-drawn sheet, a frame track and a read-back (15/15).
  - EnterVan's loop mode was set in its importer and proved from an empty cache: the read-back was
    red at 8/9, then 9/9. Mutating the importer setting failed it (7/9).
  - The boarding moments became the clip's frames, and every test and suite passed again.
  - The edge test found Esc during the fade seating Ethan behind the pause menu. The author ruled
    the code wrong (#374); the fix landed and the edges reached 48/48.
  - The four mutations, each from its own worktree: three failed their tests; the importer
    mutation passed by design (`TEST-REPORT.md`).
- **The third clip, the reload (#377-#403).**
  - The author asked for two more clips made by us (#381). Claude Code's hand-keyed pistol reload
    was rejected by the author: "hes not even holding gun realistically" (#386).
  - The author chose motion capture, downloaded the Mixamo clips, then switched to a rifle and
    chose jeandiz's M16 (C68).
  - From Claude Code's films the author corrected the hold six times: the right hand on the front
    of the gun, the draw's hand, the gun not in his hand, the reload's hands, the gun inverting at
    the charging handle, and the put-away. Each was fixed by measuring the hands against the
    rifle's parts and real handling (the grip in the fist; the rifle upright through the reload;
    the M16's charging handle pulled 8 cm; slung at the hip, where both captured clips put it).
  - Wired into Mission 3: the pins re-pinned as the brief predicted (3/3), the hangar 9/9, the
    reload read-back 12/12. The edges reached 21/21 after a test fault was fixed (17/22 first).
- **The fourth clip, the shock (#380, #403-#405).**
  - The first version was keyed over the Sitting Pose, which raised one leg; its base became
    EnterVan's last frame.
  - The author's look (#404): his hands were not on the wheel, and the fear did not read.
  - Claude Code found that the wheel mesh's origin sits 0.24 m off its rim's middle. It also
    found that the wheel was 0.67 m from his shoulders, against an arm of 0.48 m.
  - The shock was remade: 105 frames with a startle, a "no" shake, the drop and his mirrors; a
    hunch over the wheel; his seat moved forward to a bent-arm reach; and the shot widened to fit
    the letterbox.
  - Tests: read-back 9/9, state 3/3 (the wrists within 0.021 m of the rim), PIN4 3/3.
- **Step 7 (#405-#406).**
  - Strip r0 and Claude Code's reading (`docs/TUNING.md`): §9's frames run two early; the cut came
    before Ethan lifted a foot; the door runs one frame behind.
  - With the author away (#406), Claude Code made r1 itself: the cut moved from 53 to 62. It wrote
    the prediction first, captured r1 and compared it (five of six seen), then re-pinned PIN2.
  - Every earlier suite passed again: 81/81.
- **Open for the author:**
  - the verdict on r1 and an observation-driven revision;
  - the human checks;
  - the CLAUDE.md corrections;
  - their own notes below.
- **Trace:** `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` #362-#406; `docs/TUNING.md`; `TEST-REPORT.md`;
  commits from the brief to `516c7f2`.

## 2026-11-22 — My own notes (retrospective, written 2026-12-19)

*AI-assisted wording based on the recorded decisions, review comments and project traces.*

For Assignment 7, I wanted the short cinematics to feel like believable actions performed by
Ethan, rather than animations that simply moved a character from one state to another. The
reload clip made this especially clear. I rejected the first hand-keyed pistol version because
the way Ethan held the weapon did not look realistic. I chose motion-captured movement instead,
then selected an M16 rifle and reviewed the result closely.

I did not treat the first assembled animation as finished. I reviewed the recorded clips and
pointed out specific problems with the hands, weapon grip, charging handle, rifle orientation
during the reload, and how the weapon was put away. Those details mattered because the player
sees the character at close range, and an incorrect grip can make an otherwise polished
animation feel unconvincing. The corrections were checked against the rifle's actual parts and
handling rather than accepted only because the animation played.

I applied the same standard to the shock reaction in the van. The first version did not read
clearly: Ethan's hands were not convincingly placed on the steering wheel and his posture did
not communicate the intended reaction. The animation was revised around the wheel's actual
position, Ethan's reach and the timing of the reaction. The resulting checks included the
wrist-to-wheel relationship and the pinned animation frames.

The main lesson I took from this work is that animation quality depends on physical plausibility
and on how an action reads in the camera, not just on whether an animation file exists or a
state transition succeeds. I used AI assistance for implementation, capture and technical
measurement, but I made the visual judgments, rejected work that did not meet the realism bar,
and directed the corrections.

- **Trace:** `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` #362–#406; `docs/TUNING.md`;
  `TEST-REPORT.md`; commit history through `516c7f2`.

## Assignment 9

## 2026-12-11 – 2026-12-12 — The guards' behaviour tree and the teaching package (recorded by Claude Code, facts only)

- **Tried / expected:**
  - **The choice:** the author asked for the assignment done to every requirement, by best
    practice. Shown ten options, the author chose "behaviour tree with suspicion meter" for the
    guards D6 had set aside for this assignment.
  - **The plan:** Claude Code expected the tree to drop into both guard types without changing
    any earlier test, and predicted one re-pin (the escape-route bot).
  - **Clean start:** the author's unfinished Lily work was stashed first, so the work starts from
    `a8` (`stash@{0}`, `f7565f2`).
- **What happened:**
  - **The brief:** the author wrote the objectives and the four exercise designs (§3, §6). The
    brief was committed before any code (`e7577cc`).
  - **The author's catch:** the author noticed that `--fixed-fps 30` would not catch a meter that
    counts ticks. A probe showed physics stays at 60 ticks a second. E2's check, and the game's
    meter test, vary `Engine.physics_ticks_per_second` instead.
  - **The pins:** recorded before the change (`87bbd6f`). After the switch they caught three
    tick-sized drifts that nobody predicted (the patrol, the first shot, a reported state). The
    code was fixed to the old timing, not the pins (`6eed267`).
  - **The predicted re-pin** was not needed.
  - **Results:** all 2844 checks pass after the change; every earlier count is unchanged
    (`39afdd4`). Cost: 0.013-0.030 ms per man a frame against a 0.1 ms budget (`40c1af1`).
  - **The teaching projects** (`f418b26`): every check fails on the starter on an assertion and
    passes on the solution.
- **Checked or changed in response:**
  - **Tests that were wrong before they were right**, each fixed in the test, not in the rule
    (`teach/DEBUGGING.md` entries 9-14):
    - an "arrived" distance that differed between test and code;
    - an angle measured across its wrap;
    - a sound measured from the wrong point;
    - runs that did not start alike;
    - parse errors;
    - over-broad structure checks;
    - a starter check that failed only by a degree;
    - a misleading "Finish Exercise 1 first".
  - **A false claim:** the cost script first said every man looked at Ethan. Its states showed
    the 3 posted men did not, and the claim was corrected.
  - **The fresh-clone rehearsal** found that `godot` is not on the PATH. The commands now use
    `"${GODOT:-godot}"`.
- **Learned / still unresolved:**
  - **Open at the time:** the author's play of both missions with F3; the author's walkthrough of the
    tutorial; a real person's tryout; the tutorial's prose; the film (its script first); the tag
    and the push. **Later:** the tutorial's prose, the film, the tag and the push were done for
    `a9`; the author's checks were complete by the final project (the author, 2026-12-20: "i checked everything, so mark everything as complete"); no outside
    person took part in a tryout.
  - **The course's module material** on behaviour trees and the "show-tell" skill were not in
    the checkout. The Brutalist skill is spelled `godot-waikthrough` there.
- **Human vs AI:**
  - **The author's:**
    - the technique choice;
    - the objectives and exercise designs, and their hints;
    - choice A;
    - the `delta` insight;
    - the CLAUDE.md review;
    - the rule that the film's script is approved before any video;
    - "dont add therse in author prompts docs" (so this assignment's prompts are not in the
      prompt log).
  - **Claude Code's:** everything else, labelled in the commits and in SOURCES.md.
- **Done next:** Assignment 9 submitted (`a9`, 2026-12-12); then the story and camera rework (2026-12-14, below).
- **Trace:** `e7577cc`, `74ebc2e`, `08efd03`, `87bbd6f`, `6eed267`, `5fcba94`, `4050b34`,
  `d4603bf`, `40c1af1`, `39afdd4`, `f418b26`; logs under `logs/ai/`.

## 2026-12-12 — My own notes

*AI-assisted wording based on my recorded decisions and project logs.*

I decided to go with a behaviour tree and suspicion meter because I wanted the guards in my game to behave more realistically. Instead of the guards immediately detecting the player, I wanted them to notice the player slowly, investigate the area and go back to patrolling if they couldn't find him. I also wanted to improve the guards without changing how the existing missions work.

For the learning objectives and exercises, the goal was to keep everything simple and beginner friendly. I went with four exercises covering the behaviour tree, suspicion meter, walking actions and behaviour priority. Each exercise has a check to see if the learner implemented it correctly. I decided to keep the exercises in order instead of having separate folders for each exercise.

One important change was testing the suspicion meter at different physics tick rates instead of just changing the FPS. Changing the FPS does not necessarily change how often the physics code runs, so testing at 30 and 60 physics ticks makes more sense.

I accepted Claude's recommendation to use a behaviour tree with a suspicion meter. Claude helped with the implementation, tests and teaching projects. The test results show that all 2844 checks passed and the guards are within the performance budget. I also wanted to make sure none of the existing game features were broken.

I still need to play both missions with the debug view enabled and check how the guards behave during actual gameplay. I also need to go through the tutorial from a fresh clone and have someone else try an exercise. These checks will help me see if the tutorial is easy to follow and if anything needs to be changed.

- **Trace:** `e7577cc`, `87bbd6f`, `6eed267`, `39afdd4`, `40c1af1`, `f418b26`;
  `teach/DEBUGGING.md`; `TEST-REPORT.md`; `docs/CLAUDE_HANDOFF.md`.

## Final project — 2026-12-13 to 2026-12-18

The entries in this section bring the development record forward from the Assignment 9
implementation into the final project work. They distinguish my design choices, review
decisions and acceptance criteria from implementation and test work performed with AI
assistance. The wording is AI-assisted and is grounded in the dated design decisions, commit
history and project records listed in each trace.

- **Trace:** each entry's trace below; `docs/DESIGN_DECISIONS.md`.

## 2026-12-13 — Dialogue revisions (retrospective, written 2026-12-19)

- **Tried / expected:** I reviewed the dialogue as part of the story experience. I wanted the
  conversations to communicate the situation clearly and feel connected to the characters and
  events, rather than functioning as disconnected instructions.
- **What happened:** The dialogue was revised through a Codex-assisted session. The resulting
  decisions and changes are recorded as C69 and C70 in the design-decision record.
- **Checked or changed in response:** I reviewed the proposed dialogue changes and chose which
  revisions to keep. The accepted work was committed as `785a9ef`.
- **Learned / still unresolved:** Dialogue has to support both story comprehension and pacing.
  A line can be understandable but still feel out of place if it does not fit the character or
  moment. The dialogue work therefore remained subject to my review rather than being accepted
  solely because it had been generated or implemented.
- **Human vs AI:** I directed the revision and made the acceptance decisions. Codex assisted
  with carrying out the selected changes.
- **Trace:** C69 and C70 in `docs/DESIGN_DECISIONS.md`; `785a9ef` (committed as found on
  2026-12-15).

## 2026-12-14 to 2026-12-15 — Story and camera rework (retrospective, written 2026-12-19)

- **Tried / expected:** After the loading-pallet sequence, I felt that the story progression
  was not connected strongly enough to what came before. I wanted the next part of the game to
  feel like a continuation of the same story, not a sequence of unrelated gameplay tasks. I
  also wanted the camera and presentation to support emotional moments without taking control
  away from the player unnecessarily.
- **What happened:** I considered the professor's feedback about the camera and reviewed
  alternative story directions. I chose to keep the original story direction and develop it
  one mission at a time, rather than replace it with a completely different story. The design
  established four missions and clarified the roles of the pedestrian and the father.
- **Checked or changed in response:** I reviewed the story and camera proposal before it was
  treated as the implementation plan. I chose option C: preserve the original story, develop it
  mission by mission, and use third-person presentation by default. I retained the pedestrian
  and the father as important story elements and reviewed the resulting design before
  implementation proceeded.
- **Learned / still unresolved:** Story continuity and camera language need to be considered
  together. A camera change should support what the player needs to understand or feel at that
  moment; it should not be added only to make a scene look more cinematic. The design is a
  controlled direction for implementation, not evidence that every scene has passed a final
  playtest.
- **Human vs AI:** Claude Code proposed approaches and prepared the design for my approval. I
  chose the original-story direction, option C, third-person as the default camera, and the
  pedestrian/father story elements. I reviewed and directed the final design.
- **Trace:** C71–C77; `8cc458c`
  (`docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`);
  `14a0f92`.

## 2026-12-16 — Plans A to C and a first-time reader's report (retrospective, written 2026-12-19)

- **Tried / expected:** I wanted the approved story and camera direction to become a coherent
  playable structure. The goal was to build the planned work in a controlled sequence, with
  checks at each stage, rather than make a large unreviewed change.
- **What happened:** Plans A to C were built overnight under the standing approval recorded in
  C77. The work was committed as each step passed its tests. A first-time reader then reviewed
  the material and gave it a score of 6.5/10, raising four questions that I answered.
- **Checked or changed in response:** The implementation was checked through the recorded
  automated suites. The plan commits show that the work was separated into stages, and the
  handoff record captured the resulting state. I used the reader's report as feedback about
  clarity and presentation, rather than treating the score alone as proof of quality.
- **Learned / still unresolved:** A project can be technically complete in a narrow sense and
  still leave questions for someone encountering it for the first time. External reading is
  useful because it tests whether the story and instructions communicate without relying on
  the developer's knowledge of the project. The exact four questions and my full responses
  should be read from the corresponding review record, not reconstructed here.
- **Human vs AI:** Claude Code carried out the approved plans and committed each step after its
  tests passed. I provided the standing approval, reviewed the first-time reader's feedback
  and answered the questions.
- **Trace:** C78; `adb9d22` (121 suites green); `671c1a1` (HANDOFF).

## 2026-12-17 — Home environment, play screen and GPS route (retrospective, written 2026-12-19)

- **Tried / expected:** I reviewed the home environment and the player-facing route guidance.
  The house looked too much like a model house, so I wanted it to feel more like a believable
  place in the game world. I also wanted the route instructions to be easy to understand, with
  clear navigation cues suited to a driving game.
- **What happened:** The environment and route were presented for review. I identified that
  the route colour was too pink and that the route graphic was too wide relative to the road.
  I wanted the route to remain readable without looking wider than the surface the vehicle
  should follow. The play screen and related menu elements were also developed.
- **Checked or changed in response:** I directed the colour change from pink toward orange and
  clarified the width constraint: the route should be as wide as the navigation icon requires,
  but it should not exceed the road width. I reviewed the stills and resulting interface
  changes, including clickable menus and the help box.
- **Learned / still unresolved:** A navigation overlay is part of the world presentation, not
  just a UI line. Its colour, thickness and alignment affect whether it feels integrated with
  the road. The house review also reinforced that a technically correct model can still look
  artificial when its proportions or presentation do not fit the scene.
- **Human vs AI:** I set the visual direction and limits for the route and environment.
  Claude Code implemented the changes and supplied stills for review. I identified what did
  not look right and directed the revisions.
- **Trace:** C80–C83; `66290b7` (route); `997bbb6` (clickable menus);
  `b0ae3e0` (help box).

## 2026-12-17 to 2026-12-18 — Naming, audio, guard audit and export (retrospective, written 2026-12-19)

- **Tried / expected:** I reviewed the project naming against the professor's naming check and
  worked through the audio setup, including the ElevenLabs key and asset-licensing
  considerations. I also wanted the guard behaviour checked in the actual warehouse
  environment and wanted a distributable macOS build.
- **What happened:** The first key paste included unrelated text, so the input needed to be
  corrected before continuing. The asset naming pass renamed 364 textures, 17 assets and 7 clips.
  New sounds were generated and incorporated. The guard audit found that guards could walk through
  the warehouse, and a subsequent fix addressed that behaviour. The macOS export was produced.
- **Checked or changed in response:** I directed the naming cleanup, sound and licence decisions,
  top-level project cleanup and clip renames. The guard audit and fix were recorded separately so
  the defect and correction could be traced. The export's evidence was placed under
  `logs/a10/export/` for the later exported-build play check.
- **Learned / still unresolved:** Asset integration includes more than importing a file. Names,
  provenance, licence status, runtime behaviour and the exported build all matter. A guard
  behaviour that appears acceptable in a narrow test can still fail when observed against the
  actual level geometry. Producing an archive is not the same as verifying that the packaged
  game launches and plays correctly.
- **Human vs AI:** I generated the sounds with ElevenLabs on my own paid plan; Claude Code wrote the
  prompts and the script that sent them. Claude Code performed the recorded bulk rename, produced
  the guard audit, corrected the warehouse traversal issue and built the export. I chose the licence
  direction, top-level cleanup and clip renames, and reviewed the results. The record does not claim
  that the final exported-build play check has already been completed.
- **Trace:** `1881794`–`ca84874` (asset naming); `374b3ee` (sounds);
  `604f100` and `d522923` (guard audit and fix); `logs/a10/export/`.

## Iterations on how it looks, sounds and feels

*Recorded by Claude Code from the record, facts only; written 2026-12-19, retrospective, at the
author's request.*

This section counts the rounds in which the author looked at, played or watched the game (a still,
a film, a comparison page, a play session), judged how it looked, sounded or felt, and asked for a
change, chose between options or rejected something. It also counts the rounds in which Claude
Code or a reviewer agent found such a fault itself; those are marked. It was gathered from
`docs/AUTHOR_PROMPTS_AND_DECISIONS.md` (prompts #1 to #474), `docs/DESIGN_DECISIONS.md` (C11 to C87), `HANDOFF.md`, `docs/DEVELOPMENT_LOG.md`,
`docs/PHASE_BRIEF.md` and the commit messages. Every quotation below was checked word for word
against those files, and the author's spelling is kept. One round is one ask that led to a change;
a fault Claude Code found while carrying out the author's ask is folded into that round. How the
author felt and what the author learned are not written here: those are the author's to add.

From 2026-10-30 to 2026-12-19, besides the rounds already logged above for Assignments 5, 6 and 7,
there were 292 rounds:

| Subject | Rounds |
| :-- | --: |
| Props and places | 57 |
| The van and its cab | 51 |
| The camera, cutscenes and story | 45 |
| People and animation | 39 |
| Light, sky and weather | 30 |
| The play screen and menus | 23 |
| The family home and the ending | 15 |
| The course films and other | 15 |
| Moving vehicles and traffic | 10 |
| Sounds | 7 |

## 2026-10-30 to 2026-11-04 — Phase 1: the cab, the road, the light and the start (recorded by Claude Code, facts only; retrospective, written 2026-12-19)

- **Tried / expected:** on 2026-10-30 the author set the bar: "Near-photoreal, consistent" (C11),
  and "make sure we are doing a realistic and professional game" (C15). The first drive was rebuilt
  toward it, run by run.
- **What happened:** 76 rounds in six days.
  - **The van and its cab (31):** "i want the car interior to be different the ac vents,
    speedometer, sterrting wheel everything" and "the sterring wheel sucks" led to a new cabin and
    then the Honda e cockpit, after two others were dropped ("i like this more.", "move the steering
    wheel."). Rain on the glass went through runs 2 to 11 ("when wipper wipes them they should go
    and come back", "make sure the water is running up like in real life", "the water droplets on
    front windshiled reduced. increase them."). Wipers that "look like sticks" were replaced. "i want
    a moon roof, let users see into the sky." "maybe lets reduce the van size??" brought the Iveco
    Daily with its own cab. "that screen inside looks fake." became a dash screen from "i like B idea
    but i love details in C." "the side mirrors dont look nice" and "i like A but it doesnt look
    realistic." brought real mirrors, and the passenger mirror was turned toward the driver. Claude
    Code found three faults itself: drops drawn as specks and the wheel hiding the gauges; a wheel
    turning the wrong way and floating mirror arms; no glass on the outside of the roof.
  - **Props and places (14):** "i dont like the trees. they look fake" brought scanned fir branches.
    "make the road full of twists and turns like driving on ghats" and "dont make it a pattern. make
    sure its uniqque" gave an irregular hill road. "the floor of depot is coming onto road" rebuilt
    the yard. "its kind of weird hes coming out of jungle it doesnt feel natural" added a bus stop
    and a zebra crossing (C30). "the shed looks so fake, do it in blender" made a timber yard office
    built in Blender (C36). Claude Code found five more: bunched ferns and glare, embankments, bare
    drops and a blocked viewpoint, cyan signs, gravel stretched a hundred times.
  - **Light, sky and weather (12):** "headlights dont make any difference when switched on and off"
    and "terrible, cant see the road at all when light is on" started the lighting experiments and
    dropped the mist. "when lights are off road should be more darker". L came to cycle low, high
    and off (C25). Rain showed in the beams, and "when the low beam is turned on the falling rain
    should be less". "user shouldnt see much road ahead, higher beam should be little more" gave a
    shorter low beam (C45). Claude Code found two: tree trunks clipped white, a tail glow too strong.
  - **People and animation (7):** "hitting the user make it more realistic" and "make it look kind
    of like the pedestrian fell over the windshield." gave a ragdoll falling onto the glass; "Fix the
    hit at speed (Recommended)" followed Claude Code seeing him go under the van. "my hand is going
    off into the door" brought hand reaching and an exit clip. The pedestrian's shirt was darkened.
    Claude Code found Ethan bobbing on kerbs.
  - **The start and the camera (5):** "the start of the game is not so realistic." gave an on-foot
    start (C27). "we are taking away control too much maybe?" left control lost only in the last
    second (C34). "the game starting is too boring." gave a site-office start (C35). "move the
    crossing further back up the valley road" (C38). Claude Code found the van rolling onto the man.
  - **The play screen (3):** "i wasnt able to find the van in the start" added a minimap and a van
    marker. The menus took "A style with the image changing on the right" (C50). Claude Code found
    the title's van unlit and its text unreadable.
  - **The oncoming van, Mission 1's end, the renderer and the frame rate (4):** "the truck upcoming
    should blind us with their headlights" made the oncoming van a dark Iveco (C33). "Stay in the cab
    (Recommended)" ended Mission 1 quietly (C34). "the game is not as realstic as i want it to be"
    brought the switch to Forward+ (C12). "it feels like its kind of lagging." brought a pass to 60
    frames a second (C21).
- **Checked or changed in response:** each round ended in a change carried by the commits below.
  The choices marked "(Recommended)" were options Claude Code offered; the author picked one.
- **Learned / still unresolved:** found then, with no fix traced in the record: the engine sound, a
  repeating hillside texture and Ethan's suit (#111), and "with lights on its little less amazing"
  (#48).
- **Human vs AI:** the author judged every quoted round and made every choice. Claude Code built
  each change and found 13 of the 76 faults itself, in its own stills.
- **Done next:** Assignment 6's effects (2026-11-07, above), then Phase 2 (below).
- **Trace:** prompts #1 to #123; C11 to C50; commits `7d1ad14`, `ef011b8`, `3d257a2`, `b1e5785`,
  `573862b`, `c5d6858`, `31840c9`.

## 2026-11-11 to 2026-11-21 — Phase 2: the depot, the warehouse, the guards and the van's details (recorded by Claude Code, facts only; retrospective, written 2026-12-19)

- **Tried / expected:** Missions 2 and 3, "Realistic from the start" (C51), with the depot, the
  warehouse and the people who work there.
- **What happened:** 106 rounds.
  - **Props and places (29):** the guard booth from Claude Code's strips ("go with 3", "Move the
    booth (Recommended)"). "make it more like a depot" and "make it more bigger." gave layout B and
    a 50 by 30 m shed, then "use all of those props." "warehouse is empty compeltely", "nothing in
    warehouse no items" and "its empty." brought racking, a fit-out, a forklift and a yard. "i can
    see through the walls of the shed". "for the shed, i want it to look something like this" gave
    racking like the author's photo. "also add different types of trees instead of only one?"
    brought Pacific Northwest trees (C63). "i need a sliding window at security booth". "change the
    keyboard monitor with some already avilable assets". The gates were rebuilt as real ones; the
    containers got "darken and grime it first"; the docks got their door numbers. Claude Code found
    six more: a sign and a branch, a pendant facing away, a black floor, a STOP row, missing dock
    lights, the airfield's gates.
  - **The van and its cab (18):** "the doors of the van should be opened first by the user." made
    the rear doors open by hand. "the door appears to not be attached to van" and "looks disgusting."
    led to compact hinges painted the van's white, since "i dont want them to  be seen from outside
    the van." "there are also holes in the headlights of the van" lit the lenses, and the parking
    lines were "accurately projected onto the ground". "i dont like the particle effect of right
    side wiper". "the rain is falling inside the cabin" gave the moon roof a collider. The tail lamps
    took five rounds ("the tail lights dont look realistic", "its disgusting. it has gaps so
    stupid.", "something like this with the diamonds texture", "i liked what you gave before this",
    "add little bit of more details for indicator section"). "this is real life wipers, i want this
    kind of effect and physics." remade the windshield water, with two flaws Claude Code saw in its
    stills.
  - **People and animation (24):** "go with the male guard, render him". The push clips: "yes use it
    looks good". Climbing the stairs took five rounds ("not able to climb stairs smoothly", "the legs
    are becoming cross", "rod disappears and appears back again.", "just reverse animation of
    pushing it", "the legs are still weird when climing stairs."). "the security guard appears out
    of nowhere for the seal." seated the dock worker at a desk. "no one looks like patrol guards"
    dropped the Rocketbox men. The sealing took four rounds ("he was floating in sky for a second",
    "the hands of worker arent exactly where wes putting the seal", "the hand is going out of shape
    and proposition"). "the leg propositions are bad when hes stepping over that ledge" gave a
    walkway. The booth guard took three ("the window is slidiing without the guard reaching the
    window", "why is he looking at the same location", "the movement is not natural when hes looking
    at the van."). Ethan's hands were added at "maybe add hands to make it more realistic?" and
    removed at "no lets skip hands i dont like it."
  - **Light, sky and weather (17):** "the lighting inside the shed and overall in the game is not
    realistic", "the wet road shader isnt realistic", "the depot floor is still unreal and bad" and
    "nothing looks realistic for me" led to wet ground, puddles and reflections ("D. Rippled
    puddles, also add the shader of water v3", "4. Whole wet surface"). "also make the headlights
    more realistic with shaders" and "low beams shouldnt make that much road visible." (C60 to C62).
    "the light isnt realistic. use already available asset for that light" brought a real flood
    model. "none of what you showed me looks realistic and the level i want?" brought rain drawn in
    perspective, then denser. Claude Code found two: floodlights that lit no pool, and rain in the
    floodlight that read as snow.
  - **The camera and cutscenes (8):** "add cut scene type of thing when the worker is walking or
    coming." and "i want to focus on the paper as a scene" gave the seal its cutscene. The opening
    took three rounds ("C Neo-noir", "i dont like it, make it more intereesting and cinematic", "the
    scene to scene transition isnt smooth"). Claude Code found three: a camera gone black in the dock
    door, a camera inside the trailer, an opening too dark.
  - **The play screen (6):** the title and menus took five rounds ("adding text on top left isnt
    professional.", "i dont like the look and colors of the game.", "give more options", "its not
    gta 6 level style, worth, professional", "Still not there") and ended in "2 Frameless 3D".
    Claude Code found subtitles covering the objective.
  - **Vehicles and other (4):** "the sterring wheel isnt turning" gave the forklift rear steering.
    Claude Code lit the SUVs' dark lenses. Loading took "A real pendant and beep" (C65). The pallet
    jack was rebuilt as a real one after Claude Code's audit.
- **Checked or changed in response:** each round ended in the changes in the commits below. Before
  rebuilding the booth, the gates, the containers and the docks, Claude Code compared them with
  real photographs (#348 to #352).
- **Learned / still unresolved:** found, with no fix traced: the bay numbers overlapping (#215).
- **Human vs AI:** the author judged every quoted round. Claude Code built the changes and found 13
  faults itself in its stills and strips.
- **Done next:** Assignment 7's four clips (2026-11-22, above) and the pitch film (below).
- **Trace:** prompts #188 to #357; C51 to C66; commits `684f8d3`, `ea4ba00`, `fd2d28e`, `b83ca55`,
  `641ba57`, `52f4390`, `866fbab`, `2afcb81`, `7c0ba0b`, `fdde449`, `f611b6e`, `ab4666a`,
  `b6f21de`, `2890cc4`, `2ad3ffb`, `230ba34`, `e48bb2b`, `624a8b3`, `e6cd02c`, `8d0f104`,
  `5f25701`, `282ac7f`, `1553577`, `21abbed3`, `eda1036`, `3d9cb8f`, `55e4069`, `329311d`,
  `f5fb63b`.

## 2026-11-22 to 2026-12-13 — The pitch film and the course films (recorded by Claude Code, facts only; retrospective, written 2026-12-19)

- **Tried / expected:** Assignment 8's pitch film (submitted 2026-11-24) and Assignment 9's film,
  both recorded from the game, with the scenes they showed made believable.
- **What happened:** 27 rounds; Assignment 7's clips are logged above.
  - **The family home and the ending (2):** "these [Image #22] - looks so fake, so already
    avaialable assets and make it look super realisitic" was answered with a plan, approved at
    #470, to make the home realistic after the pitch was submitted. Claude Code found a second card
    hidden in the ending and put a black beat between the cards.
  - **Props, places and traffic (4):** "in the video 1:21, theres a tree in the middle of the road.
    fix it." fixed an offset fir and left out 72 overhanging trees. Filming, Claude Code found the
    van stopping dead at the harbour's seam, an untextured bench, and hidden convoy SUVs blocking the
    escape.
  - **The story (5):** "also why is maya giving gun? thats not real as well." became "Maya brings
    Adrian's gun", with her reason in her lines. A Codex session made the two dialogue revisions the
    author chose (C69, C70) and moved a camera when a fence hid Adrian. Claude Code turned the
    teaching scenes' camera down from the sky.
  - **The play screen (5):** in the 4K frames of Assignment 9's film, Claude Code found the debug
    panels collapsing, covering one another, keeping a stale answer and showing a downed man still
    attacking.
  - **The course films (10) and a sound (1):** "keep the preview, film update those two lines as
    well" re-voiced Assignment 7's film. "make sure we are following all best practices, explain
    our game like a creative movie director." rewrote the pitch's beat sheet. "change driven by
    script not by a person to driven by gamer himself(something like that). also end the video the
    game is still not done" gave honest wording and a closing card saying the game was still in
    progress. "is the van stuck?" fixed the film kit's loop seam, and Mission 1 was recorded again.
    "also the story isnt convinced nicely. make sure you give brief summary of each mission in the
    video." added mission summaries, approved but never in the submitted film. "make it as a simple
    video, clean to understand. rich in knowledge, deep in knowledge. explain it to like beginners"
    gave Assignment 9's script its second draft. Claude Code's frame checks fixed the films'
    layouts, green blocks in the 4K frames, and a narrated word the voice misread.
- **Checked or changed in response:** the pitch film was submitted (tag `a8`), and the home's
  remake was left until after it (#469, #470).
- **Learned / still unresolved:** the home's remake was left for later (it came on 2026-12-17,
  below).
- **Human vs AI:** the author judged the films and the scenes in them. Claude Code made the changes
  and found 15 faults itself in its recordings and frame checks; a Codex session made the dialogue
  revisions and found the fence.
- **Done next:** the story and camera rework (2026-12-14, below).
- **Trace:** prompts #417 to #474; C69, C70; commits
  `5ff34f1`, `7b54e72`, `0a1c50e`, `23cc4cf`, `6e4ed08`, `007d62c`, `785a9ef`, `768358f`,
  `0676a5e`, `8fdba0a`, `105f199`, `849bcea`, `92f7810`, `5aee61f`, `172bc68`, `1600fbc`,
  `05163d9`, `b85bc29`, `f694079`.

## 2026-12-14 to 2026-12-16 — The rework: the story and camera rounds, and the plans' reviews (recorded by Claude Code, facts only; retrospective, written 2026-12-19)

- **Tried / expected:** a story that was no longer "disconnected after loading the palette" and
  places "super realistic and not just plain, boring, not lively" (C71), with a camera answering
  the professor's feedback.
- **What happened:** 38 rounds; the author's own entry above gives the outline.
  - **The story and the camera (18):** "how can we take the wrong van?" and "stick onto the
    original story" rejected Claude Code's rewrites and kept the original story in four missions.
    "i dont like palette overweighing" removed the overweight paperwork. "split part 1 as mission 3
    and part 2 as mission 4". The dock worker's father "should kind of ask ethan about his son"
    (C72). "i am kind of confused with mission 2 story" ended the van swap (C73). "dead freight. now
    explain mission 4" (C74). "i want the user to be able to switch from fpp and tpp", "yeah
    everywhere" and "are you suggesting we will do that after we will build entire game??" had the
    view switch built first (C75). "i want most of it to be gamer playable, but where animations
    arent smooth make them into cut scenes" and "make sure to use cinematic camera shots as well.
    make sure everything is interesting and engaging" (C76). After a first-time reader's report
    (6.5/10): "Story + key cutscenes (Recommended)", "She pretended (Recommended)", "Memo dated 21
    NOV", "Say 'sister' early" and "Cut the confession card" (C78). The Plan A reviewer and Claude
    Code found three camera faults: the camera inside the van's hold, frozen mirror glass in
    cab-eye shots and play returning to the wrong camera; a held shot that did not fade.
  - **Places and the home (5):** "all this needs to happen in a large building with stairs etc,
    rooms etc" and "add strength meter,health meter,stealth meter" moved the escape into a two-floor
    office block with three meters (C73). The design gave each place its workers, machines and
    sound (built on 2026-12-17). Codex's realism review corrected the run sheet to two pallets. The
    walk with Lily became a cut, and the Plan B reviewer moved the van off Adrian's mark.
  - **Found by the plans' reviewers and Claude Code (15):** no still or film was made in these
    days; every run was headless. The chasing SUVs parked inside the van. Adrian's SUV swung 146
    degrees through him, and Adrian floated 1.89 m up. The train shoved a van 306 m along the
    crossing. The cleanup's van reversed at 36 m/s, and its men sat in the air. The roadblock's men
    vanished. Vale's crew stood frozen. The first shot through the cab's glass did not star it. The
    shelter camera's lamp lit the dark crossing. The play screen had four faults, among them the
    STEALTH bar running backwards and subtitles under the letterbox. The plane's whine clicked at
    its loop. And at "Hold C instead", crouch left Ctrl, which on macOS turned a click into an aim.
- **Checked or changed in response:** each plan ended with a fresh reviewer agent reading its whole
  branch, and its findings were fixed test-first before the next plan began.
- **Learned / still unresolved:** every run in these days was headless, so no one had yet looked at
  a still or a film of these scenes. A floating guard model was found but not fixed in the period.
- **Human vs AI:** the author made the story and camera decisions. Claude Code proposed approaches
  (its rewrites were rejected), built the plans and fixed what the reviewers found. 18 of the 38
  rounds began with the author's words; the other 20 came from reviewer agents, Claude Code or
  Codex's realism review, or, for one round, record the author's dislike without the words.
- **Done next:** the family home, the hit replay and the play screen (2026-12-17, below).
- **Trace:** C71 to C78; `docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`,
  section 4; commits `8cc458c`, `14a0f92`, `0e06208c`, `aa221130`, `b047cc70`, `9c102478`,
  `9f4cf960`, `e9957ff4`, `2d648e61`, `89758d6e`, `e67caab5`, `efe719cb`, `e0e729fa`, `bb3b74b1`,
  `46ddfd34`, `1d310ef2`, `c51206a7`, `d1d77abc`, `529f3e32`, `2fe24191`, `0361593a`.

## 2026-12-17 — The family home in ten rounds, the hit replay and the play screen (recorded by Claude Code, facts only; retrospective, written 2026-12-19)

- **Tried / expected:** the ending's home made believable (C80), the hit shown the way the author
  wanted (C79), and a play screen "clean meaning like gta 6 instructions" (C83).
- **What happened:** 34 rounds in one day.
  - **The family home and the ending (10):** "i dont like the ending house, make it more realistic
    add lot of realistic props" brought 57 props, from trees and a drive to neighbours' houses and
    power poles. "ending should stay at night." and "No dawn, house stays sunny". "Playable drive"
    made the drive with Maya and Lily playable. Claude Code turned the blue house to face the
    street. "the lighting and the sky is not realistic" and "the house looks like a modelhouse"
    brought a photographed sky, a matched sun, haze, mowed lawns and a worn drive (C81). "create
    props if you want to add in blender" and "cars should drive by" brought traffic and farms with a
    barn and silo built in Blender. Claude Code pushed back hills that looked like smooth mounds.
    "the house windows look fake, the house looks fake" and "build it manually" had the house built
    by our own Blender script with shaders of our own (C82). Claude Code's look at it fixed low
    trim, sky through the siding, stepped gables and open overhangs. And "fix whatever the review
    finds" sent back the Plan G reviewer's six faults: a silent drive, traffic trapping the van, the
    van through poles, the letterbox, a door's clunk, limping footsteps.
  - **The hit replayed, and the cameras (9):** "it should be seen from the van first" and "go with
    A, the replay" replayed the hit as night CCTV (C79). "Move the shelter past the crossing" came
    after the first footage. Claude Code cut its nearly black last two seconds. Reviewers found the
    CCTV camera looking along its own roof with a wrong clock, posts blocking the cleanup shot, and
    four other cameras badly placed: inside a convoy car, inside the depot for 227 frames, firing
    mid-turn 45.9 m away, and hiding its subjects in the hangar office.
  - **The play screen (4):** "i dont like how they look now" and "clean meaning like gta 6
    instructions" brought a dark help box with key caps. "the subtitles of call should replace this
    when someone is talking". "i want gps style guiding the user in the map" drew the route along
    the roads, then "make it orange", "as wider as the icon", "smooth and narrower" and "shouldnt be
    wider than the road on the map" made it orange, 5 m wide driving and 3 m on foot.
  - **Sounds (4):** "the rain sound should be different when on foot, and when in the van" muffled
    the rain in the cab. "ElevenLabs, as you planned" brought the first 40 generated sounds. Claude
    Code's measurements sent the horn back for a second take and re-finished sagging loops. A
    reviewer found rain loops dipping at each join.
  - **People, vehicles, places and the van (7):** "get a realistic animated one (I'd need to use
    your Blender)" brought an animated doe. Reviewers found the doe upside down under the road, a
    loader miming empty-handed and a watchman facing the fence, SUVs driving through container
    blocks, a bare patch where the shelter had stood, and a van rolling 1.76 m on a slope. Claude
    Code found the plane's propeller spinning out on a wing.
- **Checked or changed in response:** each plan's fresh reviewer read the branch, and its findings
  were fixed before the next plan. The house changed three times that day: props, then light and
  sky, then built by script.
- **Learned / still unresolved:** HANDOFF still lists as open the author's own look at the built
  house, the farms, the traffic, the play screen and the prop stills, and listening to the sounds.
- **Human vs AI:** the author judged the house, the hit, the play screen and the sounds. Claude Code
  built the changes and found 6 faults itself; reviewer agents found 12 more, and the author's "fix
  whatever the review finds" sent the Plan G reviewer's six back to be fixed.
- **Done next:** the props made for the game and the 57 more sounds (2026-12-18, below).
- **Trace:** C79 to C83; commits `4168d0f0`, `902c9fa6`, `7331f19b`, `e75735a3`, `c3741f12`,
  `78a19e55`, `35307bc8`, `fa33df9a`, `00ec4c5a`, `dd1f01b9`, `9ce3c568`, `d08e8a98`, `fb7f9c79`,
  `e7ea4bc1`, `9d3da9d0`, `e9a8b359`, `4626ed5a`, `3249acd9`, `761f4372`, `8645a2d3`, `7db88ffe`,
  `b0ae3e0b`, `8ae9c531`, `66290b79`, `a552eb8f`, `e057fdeb`, `374b3eef`, `56885e71`, `206dbc79`,
  `41ec01f4`, `29eff3c1`, `02955512`, `1a9a1715`, `389cb636`, `2d5ea767`, `c5410533`.

## 2026-12-18 to 2026-12-19 — Props made for the game and 57 more sounds (recorded by Claude Code, facts only; retrospective, written 2026-12-19)

- **Tried / expected:** "add few more animations, props ourselves in the game" (C84) and "add
  another 50-60 more sound effects. make sure they are nice and professional" (C85).
- **What happened:** 6 rounds.
  - **Props (4):** at "okay proceed", a windsock and a buoy with clips of their own, and eight
    cones. Claude Code found the harbour's pile lights swapped and, at "yes go ahead", set them red
    right returning. It rendered a cone still again after the first had cut off the cone's top. A
    fresh reviewer found a cone 0.85 m from Mission 3's cover point, and that side was left open.
  - **The play screen (1):** the weapon card drew a pistol though Ethan carries an M16; it now
    draws the rifle.
  - **Sounds (1):** at "alright go ahead", the author generated 57 more sounds with ElevenLabs,
    each placed where its source is; the game's credits name the author.
- **Checked or changed in response:** each change came with its test (`test_made_props`,
  `test_more_sounds`) and a full suite run, and the export was made again after each.
- **Learned / still unresolved:** the windsock's site and the container yard's keypad are to be
  fixed as the last step before the films ("fix them. do this as last step before film"). The
  author looked at the props and listened to the sounds in play, and approved them (2026-12-20).
- **Human vs AI:** the author asked for both and approved each step. Claude Code built them and
  found the swapped beacons and the cut-off still; a reviewer agent found the cone at the cover
  point.
- **Done next:** the two fixes, Lily's walk and the livelier places (2026-12-19, below).
- **Trace:** C84, C85; commits `60069b97`, `da001f78`, `69b2c1fd`, `f194f109`, `f3656fd2`,
  `8c31261c`, `cb45726e`, `d324a20b`, `acfc0f4c`.

## 2026-12-19 — Two fixes, Lily's walk and livelier places (recorded by Claude Code, facts only)

- **Tried / expected:** "alright fix them first" (the windsock's site and the container yard's
  keypad); "i want to do rig animation for lily walk ... i am not satisfied with lily walk
  animation" (C86); "make the locations more lively, add lot of props ... download already
  existing old abondanded places or oil rig places" and "i dont like airfield and the hanger
  office" (C87).
- **What happened:** 5 rounds.
  - **Fixes (2):** the windsock moved out of the runway's object-free area; the yard's dead keypad
    taken out.
  - **Lily (2):** at "lets do option A", the author rigged her on Mixamo and chose her clips.
    Female Walking was a walk start, so at "downloaded sad walk, use it" Sad Walk replaced it.
  - **Places (1):** the airfield's derelict corner, the hangar office furnished, a rig moored in
    the harbour, and props at the depot and the viewpoint. Claude Code found and fixed two drums
    sunk into a floor, the viewpoint's viewer set down before the road's edge was built, and a name
    clash with the roadworks' drums. It moved the rig out of the runway's landing path.
- **Checked or changed in response:** each change came with its test (`test_made_props` P8,
  `test_container_yard` C3, `test_lily_walk`, `test_lively_places`, `test_menus`) and a full suite
  run; the playthrough reached the title screen.
- **Learned / still unresolved:** how Lily walks and how the places look are the author's to judge.
- **Human vs AI:** the author asked for each, rigged Lily on Mixamo and chose her clips; Claude
  Code fixed, converted, placed and tested, and found the faults above.
- **Done next:** the frame rate, the play screen and the van's neutral (2026-12-19, evening, below).
- **Trace:** C86, C87; commits `cc34c63e`, `6893f50a`, `6c91904d`, `91514599`, `402efe1d`,
  `c2f7f630`, `4fab10ea`, `b0b11807`, `b8e8014d`, `11e646db`, `bc1094e7`.

## 2026-12-19, evening and night — The frame rate, the play screen and the van's neutral (recorded by Claude Code, facts only)

- **Tried / expected:** Phase 1's prediction P9 (`f39cbf9`): a 10-minute windowed drive at 1280×800
  stays at or above 45 FPS. The pitch (`a8`) promised "a current macOS export, measured on power and
  battery".
- **What happened:** the game, measured in its own window with the author's OK, ran at 9.4 FPS on
  average on battery and 12.3 on power. Trials (`--try=`) found the cost in the 55 lamp rain
  colliders taking their height fields every frame: 64.3 FPS with them taken when moved. After the
  change (C89) a drive at `e170630c` read 39.5 FPS (the cause not established) and the final build
  `c2b4f3f1` 67.6 on battery, 576 of its 600 seconds at 45 or more, the lowest 32. In the same
  evening, watching the game: the play screen trimmed and the van's health (C88), dial G (C90),
  the meters' icon strip (C91), a real neutral on Q (C92), the M16 named (C93).
- **Checked or changed in response:** at the author's word ("Yes, change it") one setting in each
  of Assignment 6's six lamp rain scenes (C89, §8's earlier layers, changed with the author's OK);
  each later change test-first; the full suite at `c2b4f3f1`, 183 runs, 3,264 of 3,264 checks; the
  export made again at `318b6eb7`.
- **Learned / still unresolved:** P9 holds nearly, not as worded. The pitch item is **changed**, not
  delivered: the frame rate was measured in the game's window, not in the exported app, and on the
  final build on battery only. Why the drive at `e170630c` read 39.5 is not established.
- **Human vs AI:** the author asked for the measurement, approved the windowed runs and the change to
  Assignment 6's scenes, and chose each look (G, H2, J2) from drawn options; Claude Code measured,
  ran the trials, found the cause, changed and tested.
- **Done next:** the films, at `c2b4f3f1`'s game source (`318b6eb7` for the records).
- **Trace:** C88 to C93; commits `3c6d08da`, `1db35483`, `b7131838`, `95e4e11e`, `221df2be`,
  `a72035c9`, `6ee397bf`, `2df486c8`, `c2b4f3f1`, `318b6eb7`, `50d18a33`; PERFORMANCE.md;
  `logs/a10/framerate/`.

## 2026-12-20 — The films, the author's corrections and the submission (recorded by Claude Code, facts only)

- **Tried / expected:** the two Brutalist films of the game at `318b6eb7`, then submission.
- **What happened:** watching both films, the author flagged 28 corrections
  (`logs/a10/corrections/LEDGER.md` on `develop`), among them "everything is checked and approved.
  so it shouldnt say pending anywhere", voices for every line, the oncoming van's lights, Ethan's
  panic at bay 2, the coffee machine and the chase. The author chose to submit the films already
  rendered and the game they show (version 1), and to carry the corrections on `develop` afterwards:
  "we already have backup videos that i can submit anyway".
- **Checked or changed in response:** the records were brought to the author's approval in the
  author's words ("i tested everything and everything is approved"; "i confirmed everything and
  everything is working, everything is done according to what i want"); Film 2, rendered before
  them, still shows "pending" and the ledger as 1 / 2 / 1, and the records say so. A clean clone of
  `a10` was imported and every documented check run (TEST-REPORT.md).
- **Learned / still unresolved:** the 28 corrections are not in `a10`; nine were built and tested on
  `develop` (C94 to C101 and the chase's SUVs), the rest unfinished when `a10` was tagged.
- **Human vs AI:** the author watched the films, flagged each correction and chose what to submit;
  Claude Code (from a second account, after the first reached its limit) brought the records to
  the approval, linked the films, tagged and ran the clean clone.
- **Done next:** the pull request into `main` (#6), for the author's approval.
- **Trace:** commits `5aa47cc3`, `e579fbb2`, `2b3f35c4`, `72bd5d1a`; tag `a10`; PR #6.

## What I learned from iterative supervision

Looking back at this project, the biggest lesson for me was that getting something implemented and getting it right are two different things.

Throughout development, I learned that describing what I wanted was not always enough. I often had to look at the actual result, identify exactly what felt wrong, and explain what needed to change. Sometimes that meant giving a more specific instruction. Other times, it meant rejecting an approach entirely, comparing alternatives, or changing the original plan. The van's interior, the warehouse, the character animations, the family home, and even the GPS route went through multiple rounds before I was satisfied with their direction.

I also learned not to treat AI output as automatically correct just because it was technically complete. A scene could load, an animation could play, and a feature could pass its tests while still looking unnatural or failing to communicate what I intended. The difference became particularly clear when working on character interactions, vehicle movement, lighting, and cinematic sequences. Technical validation was necessary, but it could not replace looking at the actual result and judging whether it worked as part of the game.

Another important lesson was learning when not to accept a solution. I rejected proposed story rewrites, discarded character assets that did not fit their roles, removed animations that did not look convincing, and postponed work when the available result did not meet the standard I wanted. I became more deliberate about making those decisions instead of accepting the first working implementation.

My approach to working with AI also became more structured over time. Rather than treating each request as an isolated task, I increasingly relied on documented decisions, design constraints, implementation plans, handoffs, tests, and independent reviews. This helped maintain continuity across a project that involved many systems and repeated changes. It also made it easier to identify whether a new implementation was consistent with decisions already made.

Most importantly, I learned that my contribution to an AI-assisted engineering project does not have to be measured only by the amount of code I personally write. Setting the direction, defining the quality bar, evaluating alternatives, identifying shortcomings, making design decisions, and accepting or rejecting implementations are also substantial engineering responsibilities. At the same time, those responsibilities require active involvement. Delegating implementation does not mean delegating judgment.

If I were approaching a similar project again, I would establish clearer visual and functional acceptance criteria earlier, capture more frequent comparisons between intended and actual results, and reserve dedicated time for personally inspecting the final experience. This project taught me that the quality of an AI-assisted system depends not only on what the AI can produce, but also on how carefully its work is directed, evaluated, and improved.

## Supervisory capacities

The following examples identify five different forms of supervision demonstrated during the
project. Each is tied to a recorded decision or implementation trace. The descriptions explain
why the decision mattered; they do not claim that an automated tool made the underlying
judgment.

### PA — Plausibility Auditing

**Moment:** reviewing the house and GPS route on 2026-12-17.

When I reviewed the home environment and route display, I did not accept them simply because
they appeared in the scene and the navigation feature worked. The house looked like a model
house rather than a believable lived-in location. The route also looked too pink and too wide
for the road. I asked for the route colour to move toward orange and set a clear proportional
limit: the route should communicate the intended path without becoming wider than the road
itself.

This mattered because the player's trust in a 3D world comes from small visual relationships.
A route that is too wide looks like an overlay pasted on top of the world, while an artificial
house can make the surrounding environment feel like a set. These issues are not necessarily
caught by a test that checks whether a route exists or whether a model loads. They require
looking at the result in context and judging whether it is plausible.

**Trace:** C80–C83; `66290b7`; `docs/AUTHOR_PROMPTS_AND_DECISIONS.md`.

### PF — Problem Formulation

**Moment:** defining the Assignment 5 shader predictions before implementation.

For Assignment 5, I wrote the shader predictions and committed the brief before the shader
implementation was committed. I had to decide what the night dashboard effect and foggy window
effect were supposed to do, what values I expected to observe, and how I would compare the
result with those predictions. I also changed the original effect ideas: rather than focusing
on wet metal or a general rain effect, I chose dashboard dimming and foggy glass because they
were more directly connected to the van-driving experience.

This was problem formulation because I defined the behaviour and expected result before the
implementation work. The later captures could then be compared against an explicit prediction.
The work also showed me that a brief is useful only when its values and explanations are
specific enough to be checked.

**Trace:** `2729c26` (Assignment 5 brief); `c055037` (shader implementation);
`CHANGE-BRIEF.md`; `docs/LANGUAGE_NOTES.md`.

### TO — Tool Orchestration

**Moment:** sequencing the work on 2026-11-04.

I organised the work into a sequence rather than asking an agent to change several unrelated
systems at once. The recorded order was to handle saving first, then the keyboard menu, then
Mission 2, Mission 3, a playtest and polish. This order gave each stage a clearer purpose and
made it easier to review the result before moving to the next part.

The handoff records were also important. They gave the next tool or session the current
project state, decisions already made and work still open. That reduced the risk of repeating
decisions or allowing a later session to make changes without the right context. The
orchestration decision was not simply choosing which AI tool to use; it was deciding what each
run should receive and what should be completed before the next run began.

**Trace:** `docs/AUTHOR_PROMPTS_AND_DECISIONS.md` #108–#109; `b4650fd` (the save rules, the
first step of that order, 2026-11-04); `docs/CLAUDE_HANDOFF.md`; `HANDOFF.md`.

### IJ — Interpretive Judgment

**Moment:** retaining the dock worker's father and the recording sent to Ethan.

During the story and dialogue work, I retained the idea of the dock worker's father asking
about his son and the recording being sent to Ethan. This was a narrative judgment about what
the events should mean to the player. A test can confirm that a dialogue line appears, that a
recording can be played, or that a mission advances. It cannot determine whether the moment
creates the right emotional connection or whether the character's concern feels meaningful.

I kept the watcher unidentified as well, preserving uncertainty rather than explaining every
part of the story immediately. The intention was to let the player connect the events and
develop questions about what is happening. This mattered because the story's tension depends
on what the player understands, what remains hidden and when information is revealed.

**Trace:** C71–C77; C72; `8cc458c`
(`docs/superpowers/specs/2026-12-15-story-camera-cinematics-design.md`);
`14a0f92`.

### EI — Executive Integration

**Moment:** changing the final-project game on 2026-10-28 and carrying the work forward.

I chose to move from the earlier 2D horror project to BLACKRIDGE: NO WAY BACK because I wanted
a 3D first-person driving experience that could bring together atmosphere, lighting, weather,
shaders, interaction and a larger environment. That decision increased the amount of work, but
it also gave the semester's technical assignments a shared project in which their results
could contribute to one coherent game.

The integration challenge continued across the later assignments. The shader work, particle
effects, cinematic animations, guard behaviour, story and player-facing interface needed to
coexist without breaking earlier systems. I treated each assignment as another layer of the
same game and kept earlier behaviour and tests in view while new work was added. The four-mission
story and camera rework was another integration decision: it connected individual gameplay
and presentation tasks to a single narrative direction.

This capacity mattered because the project was not just a collection of isolated technical
demonstrations. The goal was to deliver one game whose systems, visuals, interactions and
story supported the same experience.

**Trace:** `7385eb8`; tag a5; commits and records from a5 through the Assignment 10
work; C71–C83; `8cc458c`; `14a0f92`.

## Record status at 2026-12-19

This log records the development and review work supported by the available Git history,
design decisions, prompt records, test reports and handoffs. When written it did not claim that the final
play checks, exported-build verification, third-party feedback, film recording, uploads or
final submission tag had been completed.

**Updated 2026-12-20 (recorded by Claude Code, facts only):** the author's play checks and the
exported build were confirmed (the author, 2026-12-20: "i tested everything and everything is approved"; "i confirmed everything and everything is working, everything is done according to what i want"); both films were recorded and uploaded, and the
submission was tagged `a10`. No third-party feedback is recorded.

- **Trace:** `TEST-REPORT.md` (the HUMAN CHECK rows, done); `HANDOFF.md`.
