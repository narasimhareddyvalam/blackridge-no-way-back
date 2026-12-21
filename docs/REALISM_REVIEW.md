# Animation and story realism review — December 13, 2026

## Scope and evidence

Requested by the author: check the game, improve animations and make the story
feel like real life, with particular attention to small details.

Read GAME_STORY.md, GAME_DESIGN.md and DESIGN_DECISIONS.md in full, along with
DEVELOPMENT.md and ARCHITECTURE.md. Reviewed the three mission controllers,
the principal story scenes, character movement, rifle presentation, vehicle
entry/exit, phone calls and the epilogue. Automated suites cover additional
mission, interaction, AI and save behavior. This is a broad code and behavior
review, not a completed manual playthrough or a visual inspection of every asset.

The repository is substantially beyond the setup stage described in AGENTS.md.
README and the decision register also retain superseded status statements.
No engine, renderer, dependency, input mapping or original story source changed.
The reunion now calculates its shot duration once instead of rebuilding camera
shots every physics tick. Vertical black-card camera poses use a non-collinear
up vector; earlier ending tests logged thousands of warnings from those poses.

## Implemented animation and feedback corrections

| Reproduced problem | Correction | Player-visible result |
| --- | --- | --- |
| Movement stops the rifle's raise, lower and recoil clips before their completion transitions. | Only the steady ready/aim upper-body poses yield to the walking animation. Transitional clips keep playing over the legs. | Ethan can finish raising his rifle while walking; releasing aim finishes lowering it, including after a shot. |
| A reload can be accepted during a raise/lower/flinch without the corresponding pose starting immediately. | Those states now recognize the active reload. | Reload hands begin when the reload starts instead of waiting for an unrelated pose. |
| Walking and running are chosen from input even when a wall stops the body. | Outside the existing stair behavior, animation uses actual horizontal travel and scales playback to ground speed. | Feet stop when movement is blocked and adjust to slowed movement along obstacles. |
| Shot sound and light use the hidden former pistol model's transform. | Both effects use the muzzle position supplied by the visible weapon. The light is no longer a child of the hidden model. | Flash and sound originate at the rifle; a retry clears the previous flash. |

The focused regression fixture initially reproduced seven failures in ten checks.
It now checks moving aim transitions, recoil interruption, reload interruption,
wall contact, resumed walking, shot origins and reset behavior. It does not
establish final animation quality or photorealism.

Two older animation tests pressed forward toward obstructing geometry and accepted
the walking clip without proving movement. Their fixtures now face clear ground,
retain the original pose checks, and additionally require actual displacement.
Their initial failures are retained in the review logs.

## Story findings and decisions

The broad arc is already grounded in work, guilt and family obligation. The
largest remaining weaknesses are cause and effect and what the player can verify.
Extra exposition or more combat would not resolve these gaps.

| Priority | Finding in the current game | Needed decision or revision |
| --- | --- | --- |
| High | N01/N02 remain open. The collision creates guilt, but the later plot still lacks an approved chain explaining how Adrian learns enough to exploit Ethan. | Decide the victim's significance and a limited, credible discovery chain. Establish what each character knows and when. Keep the initial collision free of immediate blackmail or an omniscient villain reveal. |
| High | The phone document presents a voice memo and dispatch records, then tells the player that the dates match. It supplies the conclusion more strongly than independent corroboration. | Resolve N03: how the recording is preserved and how Ethan authenticates it. Match evidence to a job/route detail the player actually experienced, once the author selects the evidence chain. |
| Addressed | Lily previously stayed beside Maya during the armed confrontation. | The author approved Maya leading Lily away before Adrian draws (C70). They now walk six metres down the approach beside the existing car, at 1.1 m/s. The camera follows their departure and the draw happens four seconds later. Pause freezes both actors; skipping restores them together at the destination. This staging is not a claim that the car is ballistic protection. |
| High | The statement card says Ethan told police everything, then the story cuts to six months later. Cooperation is shown; consequences are not yet addressed. | Resolve N05. Acknowledging an investigation is not the same as selecting a legal outcome. Choose the story's outcome before writing the bridge; do not imply the reunion absolves Ethan. |
| Medium | Five years of hidden family life must coexist with continuing sibling contact. | Decide what prevented Ethan from seeing this part of Maya's life. Preserve C01 and avoid inventing a new estrangement or explanatory backstory. |
| Medium | The 410 kg / 1,180 kg paperwork discrepancy is a useful concrete clue, but the opening dispatch already says both “do not open” and “do not inspect.” | Let ordinary freight procedure establish normality before the discrepancy becomes threatening. Any change to the dispatch wording needs author review. |
| Medium | Ethan's forgiveness is explicit almost immediately after discussing the recording. | Keep his forgiveness and the two-day separation, but give the reaction time and make clear that belief, forgiveness and rebuilt trust are different steps. |

The implementation's N03–N05 answers were previously authorized as **drafts** under
prompts 358–360, as documented in PHASE_BRIEF.md. They are not new decisions made
in this review. The original treatment remains intact. The register now records C69/C70 and marks
the approved departure choreography in N04; its earlier holding-location detail
remains a draft.

Maya bringing Adrian's rifle **was subsequently approved** in
AUTHOR_PROMPTS_AND_DECISIONS.md, prompts 469–470. Preserve that handover and its
reason: the guards recognize Maya. C68's remaining-open wording is older than
that approval. This review does not reopen the weapon choice.

## Approved dialogue polish — applied

The author approved these five revisions in this session (C69). They keep the
existing facts and emotional beats. The original source documents are preserved;
the changes are in the playable dialogue. They supply no answers to N01–N03 or N05.

| Moment | Current line | Proposed line |
| --- | --- | --- |
| Maya admits routing jobs | “I routed your jobs. Every one of them.” | “The jobs. The routes. They came through me.” |
| Ethan learns Lily's age | “Five years. And you never said a word.” | “She's five? You've had a daughter for five years?” |
| Maya admits considering Adrian's offer | “I thought about it. For a second, I thought about saying yes.” | “I thought about saying yes. I need you to know that.” |
| Ethan grants forgiveness | “I forgive you, Maya. Trusting you again will take longer.” | “I forgive you. But I can't just trust you like I did.” |
| Maya accepts that boundary | “That's fair.” | “I know.” |

Remaining staging proposal, not applied: hold Ethan's reaction after Lily's age instead of immediately
continuing the explanation; let Maya finish admitting her hesitation before he
answers. Subtitles need sufficient reading time and must finish before the scene
hands control back. Do not extend the accident call into the crossing encounter.
The final family's dialogue, watcher messages, black hold and title order stay
as authored.

## Remaining animation and small-detail work

| Area | Observed limitation | Next useful check |
| --- | --- | --- |
| Van boarding | The existing frame-driven door/grip coordination is documented as one frame behind the hand. Passenger-side emergency exit has no matching exit clip. | Capture hand/handle contact and the door edge frame by frame. Preserve cancellation, recovery and pause behavior when changing ownership/timing. |
| Reload | Existing edge checks tolerate completion at frame 98.5 for a clip ending at 99. A dropped magazine is removed when reload presentation ends. | Decide whether to tie completion to the clip rather than parallel timers; inspect both a full and partial magazine reload before changing ammunition semantics. |
| Lily | Her escort uses a walking clip up to 2.4 times its authored pace; her vertical position follows Ethan directly. The epilogue moves her up to 1.6 m/s while playing the walk at its default rate. | Inspect a full escort turn, threshold and stop. Match the epilogue gait to actual travel before adding new animation assets. |
| Family epilogue | All three actors disappear at 27 seconds to imply boarding; the visible van is an exterior model. | Review whether the shot hides that transition cleanly. Stage an intentional cut if boarding assets are unavailable. |
| Epilogue vehicle | Steering interpolation uses a fixed factor per frame, and the path follower defaults back to segment 1 after exhausting the path. | Check motion at multiple frame rates and stop explicitly at the final point before extending or retiming the shot. |
| Guards | Patrol/chase motion directly changes position; README acknowledges no collision or pathfinding. | Walk the player around actual cover and observe whether a guard cuts through it. Keep any correction local to the compact encounter. |
| Audio | The rifle still uses the existing pistol shot asset; dialogue is subtitle-led and final audio remains deferred by C06. | Select the final sound with the author. The muzzle-origin fix does not make the existing recording a realistic rifle recording. |
| Documents | Mission 1's run sheet says “14 pallets, sawn timber” for the Daily-sized van; the literal load is implausible for that vehicle. | Ask whether this describes a larger consignment or should be corrected. Do not silently change approved paperwork. |

## Validation

**Automated behavior:** 377/377 assertions across 21 suites, using the latest result
for each suite, plus 5/5 in the rescue skip variant. These cover animation states,
reload structure/edges, movement, stairs, loading, rear doors, the three mission
flows, the collision, shock, rescue, story evidence, ending, saves and guard AI.
`builds/realism_review/final_summary.txt` identifies the individual logs. This is
selected coverage, not every test file in the repository. The first failed runs
remain in the baseline, after and story folders.

**Rendered behavior:** the 10-check animation fixture also passed in a real
Forward+ window on the installed Godot 4.7.2, Metal, Apple M4. Inspected current
captures of walking aim and the family's departure. The full-scene capture shows
Maya and Lily leaving together and standing away before the draw. That review also
found the existing draw camera looking through the fence; it was moved toward the
open gate. Images are under `builds/realism_review/family_retreat/` and
`builds/realism_review/gate_view/`. These are scripted fixtures, not a manual
start-to-finish playthrough or a performance benchmark. A separate lit-pose capture
timed out after its first two snapshots; it is not counted as a completed test.

**Import and log limitations:** the headless editor import exits 0 and reports no
script parse or resource-loading failures, but cannot save the user's global
editor settings inside the sandbox. Sandboxed runs also report a macOS certificate
lookup error. Several existing fixtures report resource/RID leaks at shutdown;
the graphical capture reports a particle shader/texture shutdown leak and an
existing MetalFX/MSAA compatibility warning. These are not clean engine logs and
have not been represented as such. No renderer setting was changed to hide them.
The earlier vertical-camera warnings were reproduced in the baseline ending log
and are absent from the final story suites.

The import generated missing `.uid` sidecars for existing AI scripts and the new
test; they are retained under the repository's sidecar-preservation rule.
`git diff --check` passes. The tests use isolated checkpoint paths; the wrapper
reported no changes to real player saves. No commit, branch or publication was
made.

To repeat the focused checks from the repository root:

```sh
LOG_DIR=builds/realism_review/check scripts/run-test.sh test_animation_realism.gd 60 90
LOG_DIR=builds/realism_review/check scripts/run-test.sh test_rescue.gd 60 240
LOG_DIR=builds/realism_review/check scripts/run-test.sh test_proof.gd 60 240
LOG_DIR=builds/realism_review/check scripts/run-test.sh test_ending.gd 60 240
```

For an author playtest, walk into a wall and then along it; draw, fire and lower the
rifle while walking; reload while raising it. In Last Run, watch Maya and Lily
leave, pause during their departure, resume, then try skipping on another run.
Check the route to the car, their feet, the draw's visibility and the reunion's
camera handoff. Final visual acceptance, audible mix, export and sustained M1
performance remain unverified.

Animation behavior was cross-checked against Godot's
[AnimationPlayer reference](https://docs.godotengine.org/en/stable/classes/class_animationplayer.html).
Local execution uses the installed 4.7.2 editor; the online stable reference can
change independently of that installation.
