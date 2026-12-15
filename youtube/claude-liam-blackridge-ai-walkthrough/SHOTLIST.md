# SHOTLIST: How Does a Guard Decide?

| Beat | Act | s | Scene | What is shown |
| --- | --- | --- | --- | --- |
| B00 | ASK | 14.9 | ClaudeComposerAsk | composer: Please use Walker to convert my game design document about Blackridge: No Way Back, a rain… |
| B01 | BLUF | 10.4 | BrutalistHesitantWriter | typed: The guards follow a script. Six guards, two missions, every tick a fresh choice, made by a behaviour tree. (corrected on screen: follow a script → decide for themselves) |
| B02 | HOOK | 14.0 | GodotEngineEvidence | Mission 2 · scripted-input capture (not a human playtest) · F3 on · the guard by the cut, on his round (ai_m2.mp4 +61.5 s) · card 'Watch' · card 'His branch' |
| B03 | FRAMEWORK | 14.8 | BehaviourTreeLesson | tangle: The tangle. |
| B04 | FRAMEWORK | 13.1 | BehaviourTreeLesson | heartbeat: Asked every tick. |
| B05 | FRAMEWORK | 13.5 | BehaviourTreeLesson | answers: Three answers. |
| B06 | FRAMEWORK | 14.8 | BehaviourTreeLesson | sequence: And then. |
| B07 | FRAMEWORK | 11.9 | BehaviourTreeLesson | selector: Or else. |
| B08 | PAUSE AND GUESS | 12.6 | BehaviourTreeLesson | selector: Order is priority. |
| B09 | FRAMEWORK | 15.8 | BehaviourTreeLesson | meter: Suspicion. |
| B10 | SOURCE | 17.6 | BehaviourTreeLesson | list: A real game. |
| B11 | OBJECTIVES | 16.7 | BehaviourTreeLesson | list: Four objectives. |
| B12 | SHOW | 14.2 | GodotEngineEvidence | Mission 2 · scripted-input capture · F3 on · the guard by the cut, on his round (ai_m2.mp4 +58.5 s) · card 'Watch' · card 'The panel' · card 'The meter' · card 'The cone' |
| B13 | SHOW | 13.3 | GodotEngineEvidence | Mission 2 · scripted-input capture · F3 on · he sees Ethan at the edge of his sight (ai_m2.mp4 +66.3 s) · card 'Watch' · card 'Notice' · card 'Patrol' · card 'The meter' |
| B14 | SHOW | 14.0 | GodotEngineEvidence | Mission 2 · scripted-input capture · F3 on · the guard walks to where he saw Ethan (ai_m2.mp4 +73 s) · card 'Watch' · card 'Investigate' · card 'Look left and right' · card 'Patrol' |
| B15 | PAUSE AND GUESS | 14.1 | GodotEngineEvidence | Mission 2 · scripted-input capture · F3 on · Ethan sprints after the guard by the cut (ai_m2h.mp4 +88.6 s) · card 'Watch' · card 'Pause and guess' · card 'Heard' · card 'Caught' |
| B16 | SHOW | 13.9 | GodotEngineEvidence | Mission 3 · scripted-input capture · F3 on · one of Adrian's men on the apron (ai_m3.mp4 +39.65 s) · card 'Watch' · card 'Alert' · card 'Attack' |
| B17 | CODE | 11.4 | GodotDevWorkbench | game/shared/ai/behaviour_tree/selector.gd lines 13+ verbatim; tick each child, return |
| B18 | RESULT | 16.8 | GodotEngineEvidence | Mission 3 · B16's take, replayed · F3 on · Alert, then Attack (replay) (ai_m3.mp4 +39.75 s) · card 'Watch' · card 'test_ai_priority.gd' · card 'test_ai_priority.gd' |
| B19 | CODE | 11.9 | GodotDevWorkbench | game/shared/ai/behaviour_tree/sequence.gd lines 10+ verbatim; return RUNNING, _current += 1 |
| B20 | RESULT | 11.1 | GodotEngineEvidence | teach/solution · engine capture · F3 on · teach/solution, scenes/patrol.tscn (ai_teach_solution.mp4 +3 s) · card 'Watch' · card 'Walk to the point' · card 'Wait at the point' |
| B21 | CODE | 12.5 | GodotDevWorkbench | game/shared/ai/suspicion_meter.gd lines 18+ verbatim; rate × delta, drain × delta |
| B22 | FALSIFIABILITY | 16.7 | BehaviourTreeLesson | tickrate: A bug we hit. |
| B23 | EVIDENCE | 16.1 | BehaviourTreeLesson | cost: Trust, but check. |
| B24 | TRY | 13.3 | GodotEngineEvidence | teach/starter, Exercises 1-2 solved · engine capture · F3 on · teach/starter: one step, then a wait (ai_teach_starter_e3.mp4 +1 s) · card 'Watch' · card 'Pause and guess' · card 'The answer' |
| B25 | TRY | 12.5 | GodotEngineEvidence | real output · GODOT_PROJECT=<starter, Exercises 1-2 solved> scripts/run-test.sh check_walk.gd 60 · real output: logs/ai/exercises/starter_with_earlier_solved/starter_e3_check_walk_60fps.log · card 'What he did' · card 'The hint' |
| B26 | TRY | 12.6 | GodotDevWorkbench | teach/solution/actors/walk_to_point.gd lines 11+ verbatim; SUCCESS, RUNNING |
| B27 | CHALLENGE | 14.9 | BehaviourTreeLesson | list: A challenge. |
| B28 | LIMITS | 13.2 | BehaviourTreeLesson | columns: What a check proves. |
| B29 | CREDITS | 14.5 | BehaviourTreeLesson | list: Who did what. |
| B30 | VERDICT | 13.3 | ClaudeVerdictArtifact | ClaudeVerdictArtifact |
| B31 | HANDOFF | 27.8 | ClaudeComposerAsk | composer: Please use Walker to help me add an Investigate branch to the starter's guard: when his su… |
| B32 | OUTRO | 4.2 | ClaudeTitleOutro | ClaudeTitleOutro |
