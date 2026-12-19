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
- Still open: the author's check of the † values; the B1 price predictions,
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
  - **Still open:** the author's play of both missions with F3; the author's walkthrough of the
    tutorial; a real person's tryout; the tutorial's prose; the film (its script first); the tag
    and the push.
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
design decisions, prompt records, test reports and handoffs. It does not claim that the final
play checks, exported-build verification, third-party feedback, film recording, uploads or
final submission tag have been completed. Those items remain separate finalisation tasks and
must be updated only after they actually happen.

- **Trace:** `TEST-REPORT.md` (the HUMAN CHECK rows still pending); `HANDOFF.md`.
