# CAPTURE: Blackridge: No Way Back, Played

**What is real and what is scripted.** Every take is scripted input on the real main scene of the
submitted game (`game/`, revision `c2b4f3f1`, the export's game source) through the real controls:
keys held and released as Input actions or key events (W, A, S, D, E, Q, T, B, V, L, C, R, F3, Esc,
the arrows, Enter) and the mouse buttons to aim and fire. No one is moved by hand, no state is set,
no guard is held still, and no test-only shortcut is called. Two things are done as the earlier
films' player did them (`tools/captures/film_kit.gd`): the view is turned by easing the camera's
yaw toward a heading (`turn_view`), as a mouse turns it, and the aim is pointed at a seen man
(`aim_toward`), as a mouse aims; neither moves anyone or changes the game's state. The players read
the game's state (positions, objectives, a guard's facing) to choose their keys, as a player
watches the screen. These are not playtests, and the film labels every play shot
GAMEPLAY · SCRIPTED INPUT.

## How each take was recorded

- **Godot 4.7.2's Movie Maker** (`--write-movie`, Theora `.ogv`, `video_quality=1.0`, keyframe
  interval 64, `--fixed-fps 30`, so physics ticks 60 times a second), by
  `capture/scripts/run_captures.sh`, from an isolated APFS clone of `game/` whose `override.cfg`
  sets the window. `game/` and its `project.godot` are never touched.
- **The native size on this Mac.** Its display holds no 3840×2160 window. A 4K window is clamped to
  the screen, and Movie Maker then scales the clamped frame up to fill 3840×2160 and crops the 16:10
  game's top and bottom, cutting the HUD's objective, map and dial (probed 2026-12-19; the probes'
  frames were compared with the game's own viewport image). So the display was set to 1710×1112
  points (3420×2224 pixels, the author's choice "More Space"), the game opened fullscreen, and
  Movie Maker recorded at the fullscreen window's own size, **3420×2148, unscaled** (the game's
  16:10 picture is 3420×2137 in it). The take's frame was checked against the game's viewport image:
  the same picture, every HUD element whole.
- **Padded, never scaled.** Brutalist's walkthrough check takes only 16:9 captures at least 2160
  pixels tall, so `capture/scripts/pad_takes.sh` puts each take's native frame in a 3840×2160 frame
  with black bars (210 px at each side, 6 px above and below): every pixel the game drew is kept as
  drawn. Its log, `capture/logs/pad_takes.log`, gives each take's hash before and after.
- Each `.ogv` was decoded once, start to finish, to H.264 (CRF 17, then CRF 16 when padded; 30 fps,
  never retimed) with the game's own sound kept as AAC; the `.ogv` was then deleted to keep the
  disk free. The takes are in `captures/a10/takes4k/` (ignored by Git), hard-linked into
  `capture/` by `build/coverage.py`, their hashes in `coverage.json`.
- **Each take with its own empty HOME**, so no real save was read or written (the real save
  folder's `progress.cfg` is dated 2026-11-08). The pointer was parked in the screen's top-right
  corner before each take, and no one touched the Mac while it recorded.
- **Every take was first run headless** (`logs/a10/films/dryrun/`), and passed with `RESULT ok`, no
  script error, before it was recorded; the recorded takes repeat the dry runs frame for frame
  (deterministic at fixed fps).

## The players and the takes

| Take | Player | Starts from | Game time |
| --- | --- | --- | --- |
| `night_freight_t1` | `tools/captures/film_a10_night_freight.gd -- t1` | no save: the title, then New game | 198.3 s |
| `night_freight_t1b` | `film_a10_night_freight.gd -- t1b` | Mission 1's stage 1 save (the switchbacks) | 110.9 s |
| `night_freight_t2` | `film_a10_night_freight.gd -- t2` | stage 3 (the pass) | 98.4 s |
| `night_freight_t3` | `film_a10_night_freight.gd -- t3` | the save the game wrote after the hit | 126.1 s |
| `night_freight_t4` | `film_a10_night_freight.gd -- t4` | the save Mission 1's end leaves: the game launched again (recorded twice: the second holds the title 6 s before Continue, so the film has clean frames of it; the first is kept as `night_freight_t4.first`) | 33.6 s |
| `wrong_cargo_t5` | `tools/captures/film_a10_wrong_cargo.gd -- t5` | Mission 2's stage 0 | 364.5 s |
| `wrong_cargo_t6a` | `film_a10_wrong_cargo.gd -- t6a` | stage 1 (the shed, loaded and sealed) | 201.3 s |
| `wrong_cargo_t6b` | `film_a10_wrong_cargo.gd -- t6b` | stage 3 (docked at door 3) | 163.3 s |
| `wrong_cargo_t7` | `film_a10_wrong_cargo.gd -- t7` | stage 4 (out of the compound) | 402.7 s |
| `last_run_t8a` | `tools/captures/film_a10_last_run.gd -- t8a` | Missions 3 and 4's stage 0, with its opening | 558.4 s |
| `last_run_t8b` | `film_a10_last_run.gd -- t8b` | stage 1 | 706.7 s |
| `last_run_t9` | `film_a10_last_run.gd -- t9` | stage 2 | 355.2 s |
| `last_run_t10` | `film_a10_last_run.gd -- t10` | stage 3 (the airfield's service gate), to Quit | 322.8 s |

Each take starts from the game's own checkpoint and Continue, as a player resumes; the film marks
the stretches between takes TIME CUT. Each log (`capture/logs/<take>.log`) holds every key pressed
(INPUT, with its physics frame), what the game showed (FILM) and what was on screen for the corner
label (STATE, written by `tools/captures/film_labels.gd`, which reads and never writes).

## Found while filming (not fixed: the films show the submitted game)

The players' authors (Claude Code agents) found these in the game; none is changed for the film.
- Armed men can chase into solid things (a car, a wall) and stand inside them while they shoot.
- An armed man's Attack never ends: the tree's sequence keeps resuming its running Shoot action
  without checking again whether he can attack, so the documented give-up after losing sight never
  happens.
- The hill road's solid verge can stop the van dead on an uphill rise at speed.
- Going dark from the SUVs works only if the lights go off while still rolling.
- The escape's patrol guards can hear Ethan inside the drivers' room.
- The escape's objective says "Ctrl crouches"; crouch is C.
- The van does not collide with the struck man's body (the player backs up and drives round him).
- When the title offers Continue on a fresh launch, a band of green blocks shows across its lower
  left for about its first 2 s, in every take recorded that way (Movie Maker, 3420x2148); the title
  without a save shows none. The film's beats start after it. Whether it shows on a screen outside
  Movie Maker was not established.
