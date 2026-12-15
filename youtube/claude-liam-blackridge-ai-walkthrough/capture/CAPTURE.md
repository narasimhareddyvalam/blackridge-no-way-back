# CAPTURE — How Does a Guard Decide?

Every take was recorded by Godot 4.7.2's Movie Maker (`--write-movie`, Theora `.ogv` at
`video_quality=1.0`, keyframe interval 64, `--fixed-fps 30`, a true 3840×2160 window) by
`capture/scripts/run_captures.sh`. That script:
- records from isolated APFS clones of the projects, each with an `override.cfg` that sets the 4K
  window. `project.godot`'s 1280-wide window override wins over `--resolution`, and
  `project.godot` itself is never touched;
- runs with an empty `HOME`, so no real save is read or written;
- decodes each `.ogv` once, start to finish, to H.264 (CRF 17, 30 fps, never retimed), then
  deletes it.

The MP4s are in `captures/ai/takes4k/`, ignored by git and hard-linked into `capture/` by
`build/coverage.py`. Their hashes are in `coverage.json`.

Source snapshot: game and teach/ at `849bcea`, plus the capture players committed with this
film. The debug view's 30 m panel range and the players' view turned 18° aside came from the
first 4K takes' frames, and so did `8fdba0a`'s fix to the panel's answers `105f199`'s to two panels in one place, and `849bcea`'s to a down man's stale rows (BUILD-LOG.md).

**What is real and what is scripted.** Every game take is scripted input on the real main scene
through the real controls (`tools/captures/film_kit.gd`): keys held and released, the view
turned as a mouse turns it, E. No one is moved by hand and no state is set. The players read the
guards' state to choose their keys, as a player watches the screen. They are not human
playtests, and the film labels them so. The teaching takes run the patrol scene with no keys
pressed but F3.

| Take | Player | What happens (from its log, `capture/logs/<take>.log`) |
| --- | --- | --- |
| `ai_m2` | `film_ai_guards.gd -- m2` | Mission 2's escape from its stage 3 checkpoint. Out by E, round the back of the east warehouse to the trailers, along to the cut. The guard by the cut walks back, sees Ethan at 15.0 m (Notice), and Ethan backs out of his sight at a meter of 0.34 and through the cut. The guard investigates, looks left and right, and walks back to his round. Never caught. |
| `ai_m2h` | `film_ai_guards.gd -- m2h` | The same checkpoint, round to the trailers. The guard walks past east. Ethan sprints after him, out of his sight, and is heard at about 6 m (Investigate). The guard turns, sees him (Notice), and Ethan is caught. The escape fades and starts again, Ethan in the van. |
| `ai_m3` | `film_ai_guards.gd -- m3` | Last Run's stage 3 checkpoint at the service gate. Out, to Maya, her rifle by E, then on foot toward the hangar. A man notices him (Alert), chases, attacks, and is put down. Ethan fires only at a man already after him. |
| `ai_teach_solution` | `film_teach.gd` on `teach/solution` | The patrol scene, F3 shown. The guard walks from A to B, waits 1 s, and walks on. |
| `ai_teach_starter_e3` | `film_teach.gd` on the starter with Exercises 1-2 solved (`tools/teach/solve_up_to.sh 3`) | The same scene with Exercise 3's bug: one step, a 1 s wait, one step. |
