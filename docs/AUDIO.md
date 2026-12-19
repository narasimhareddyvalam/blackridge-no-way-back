# Prototype audio and final replacement

## Author decision — October 18, 2026

The author plans to choose or generate final audio in ElevenLabs at the end of
development. The current sounds may be reviewed and retained or replaced at their
discretion. No ElevenLabs API, account, purchase, dependency, or generation has
been used here. Preview approval and final selection remain open.

**2026-12-18:** the 40 sounds listed under Rework Plan G below were generated with ElevenLabs,
with the author's key. The author's listening (the preview approval) is still open.

## Current assets

All twenty-one WAV files in `game/features/audio/first_drive/` were synthesized for
this prototype with the original source
`source_assets/audio/first_drive/synthesize.py`. They are mono, 16-bit PCM at
22,050 Hz before Godot import. They are provisional synthesized effects, not
recordings of a real vehicle, and have no third-party asset source. Since 2026-12-18 nineteen of
them, all but `music.wav` and `impact_body.wav`, are ElevenLabs sounds (Rework Plan G, below).

| File | Role | Source duration | Playback intent |
| --- | --- | --- | --- |
| `engine.wav` | Engine pulse; pitch changes with speed | 4 s | Loop |
| `rain.wav` | Exposed exterior rain | 6 s | Loop |
| `cabin_rain.wav` | Muffled rain inside the van | 6 s | Loop |
| `tires.wav` | Rolling surface noise | 4 s | Loop |
| `wind.wav` | Wind; increases with speed and window opening | 4 s | Loop |
| `horn.wav` | Horn while H is held | 2 s | Loop while held |
| `music.wav` | Sparse prototype musical bed | 32 s | Loop |
| `indicator_on.wav` | Indicator relay, lit phase | 0.09 s | One shot |
| `indicator_off.wav` | Indicator relay, unlit phase | 0.07 s | One shot |
| `wiper.wav` | Wiper stroke | 0.44 s | One shot per half-cycle |
| `window.wav` | Window motor | 2 s | One shot per window operation |
| `collision.wav` | Simple impact feedback | 0.7 s | One shot |
| `impact_body.wav` | The pedestrian striking the van's front: a deep thud, a crunch, ticks of cracking plastic, the body landing at 0.42 s (added 2026-11-01, Run 20) | 1.4 s | One shot |
| `phone_ring.wav` | Maya's call ringing through the van's speakers: four soft tones, then a pause (added 2026-11-01, Run 24) | 2.2 s | Loop while ringing (two rings) |
| `call_connect.wav` | The hands-free call connecting | 0.12 s | One shot |
| `call_end.wav` | The call ending: two falling beeps | 0.36 s | One shot |
| `breathing.wav` | Ethan's shaky breathing in the quiet ending after the hit: three breaths with a tremble on each exhale | 9.9 s | Loop, fading in |
| `engine_tick.wav` | The hot engine ticking as it cools in the quiet ending | 0.06 s | One shot, twelve times at random gaps |
| `skid.wav` | Locked tyres skidding on the wet crossing paint: tyre hiss, rubber scrub and a squeal near 960 Hz (added 2026-11-01, Run 24 step 3) | 2.0 s | Loop while the locked wheels brake, louder with speed |
| `door_latch.wav` | A rear door's latch: a 96 Hz thud, the bolt's rattle, a metal ring near 1.9 and 2.7 kHz and the catch's second click (added 2026-11-12, step 2f part 1 B, #247) | 0.4 s | One shot as a door shuts; quieter as its handle frees the latch |
| `door_stay.wav` | A rear door's stay on the van's side: a softer 74 Hz knock and a click (added 2026-11-12, step 2f part 1 B, #247) | 0.35 s | One shot as the stay catches a door folded back; quieter as Ethan tugs it off |

### The loading sounds (Phase 2, step 4, #286)

The five WAV files in `game/features/audio/loading/` were synthesized on 2026-11-14 by
`source_assets/audio/loading/synthesize.py`, the same way and format as the first drive's: mono,
16-bit PCM at 22,050 Hz, no third-party source, provisional like the rest. Each plays from a 3D
player at its source, the lift's or the pallet jack's, on the Ambience bus with the rain.

| File | Role | Source duration | Playback intent |
| --- | --- | --- | --- |
| `lift_beep.wav` | The dock lift's motion alarm: a piezo beep at 2.8 kHz, 0.3 s on and 0.3 s off | 0.6 s | Loop while the lift moves (its import loops forward) |
| `jack_pump.wav` | One stroke of the pallet jack's handle: a creak, the piston's 95 Hz knock and the check valve's click | 0.5 s | One shot per stroke |
| `jack_lower.wav` | The jack's lowering valve opened: oil hissing back, dying away | 1.2 s | One shot as a load is let down |
| `strap_hook.wav` | A strap's steel hook snapped into a floor ring | 0.2 s | One shot per hook |
| `ratchet_click.wav` | One pull of a ratchet strap: its pawl over three teeth, each a little higher | 0.32 s | One shot per pull |

### The transfer shed's sounds (Phase 2, step 5 of #253, part G, #302)

The ten WAV files in `game/features/audio/shed/` were synthesized on 2026-11-16 by
`source_assets/audio/shed/synthesize.py`, the same way and format as the loading sounds, no
third-party source, provisional like the rest. Each plays from a 3D player at its source on the
Ambience bus; the looping ones loop by their imports (`loop_mode=2`). Under the shed's roof the
yard's rain falls away by 14 dB (`driving_audio.gd`'s `shelter`, from `shed_sounds.gd`).

| File | Role | Source duration | Playback intent |
| --- | --- | --- | --- |
| `forklift_motor.wav` | The electric forklift's traction motor: a whine near 880 Hz over the tyres' rumble | 2 s | Loop while it moves, pitch with speed |
| `forklift_pump.wav` | Its hydraulic pump as the forks lift: a whine near 420 Hz over a buzz | 1.5 s | Loop while lifting |
| `forklift_horn.wav` | Its horn: two notes a minor third apart | 0.4 s | One shot at an aisle's mouth |
| `reverse_alarm.wav` | A broadband ("white noise") reversing alarm, the author's choice (#302) | 1 s | Loop while it backs |
| `roof_rain.wav` | Heavy rain drumming on the steel roof from under it | 6 s | Loop, four places under the roof |
| `heater_run.wav` | A gas unit heater running: its fan's whoosh and the burner's roar | 4 s | Loop while on its thermostat |
| `heater_start.wav` | A heater lighting: the igniter's ticks and the gas catching | 1.5 s | One shot as it comes on |
| `fan_whoosh.wav` | A 20 ft fan turning at 15 rpm: a faint swish at 2 Hz over its gearbox's hum | 4 s | Loop at each fan |
| `radio.wav` | A small radio on the dock desk playing low, a stand-in for the author's choice | 8 s | Loop |
| `scanner_beep.wav` | The dock worker's handheld scanner reading a pallet's label | 0.12 s | One shot per scan |

These files can be opened individually for audition. The in-game mix has Master,
Vehicle, Ambience, and Music sliders under Settings, reached from the title screen or the pause
menu (Run 34). While the title screen waits, the rain and the music keep playing. Headless checks
confirm
that window opening changes mix parameters; they do not prove perceived realism
or audio quality. No subjective listening approval is recorded yet.

## How the code uses them

`driving_audio.gd` loads the WAVs when the application starts. Vehicle signals
trigger switches, indicator ticks, wiper strokes, window motors, and impacts.
Each update reads speed and window position to adjust engine pitch and the rain,
tire, and wind mix. The four audio buses allow independent volume adjustment.

Since Run 24:

- the engine winds down over about 0.6 s when switched off, instead of cutting out;
- Maya's call rings, connects and hangs up through these sounds, and the music dips
  13 dB while she talks;
- in the quiet ending the music stops, the breathing fades in over 1.5 s, the engine
  ticks, and every loop fades out with the picture;
- the tyres skid while the wheels are locked on the crossing paint and braking (step 3).

The current loader expects `AudioStreamWAV`. Simply changing an extension to MP3
or OGG will not work. Future replacements need compatible WAV exports or an
approved loader change. Final stereo/spatial design and levels remain open.

Initial validation found a loop-boundary bug: imported compressed byte counts were
mistaken for uncompressed sample frames, causing early repetition. The approved
fix derives sample frames from imported duration and sample rate. All seven
looping sounds now pass checks against the source WAV frame count; one-shot
sounds remain unlooped. See [VALIDATION.md](VALIDATION.md). Audible quality and
loop seam smoothness still require the [author's playtest](PLAYTEST.md).

## Future replacement workflow

Before replacement, agree on the intended sound, timing, looping, and game use
with the author. Preserve the generated original and provenance under
`source_assets/audio/`; export runtime audio to its feature owner. Record actual
generation details and applicable usage terms when assets are introduced.

After approval, replace or reconnect the specific runtime sound, preserve import
sidecars, check its duration and loop boundaries, then listen in context. Obtain
the author's verdict rather than marking a provisional sound final automatically.

The current synthesis source overwrites its nineteen runtime WAVs when run. Do not
rerun it over author-selected replacements. Its repository-root command is:

```sh
python3 source_assets/audio/first_drive/synthesize.py
```

It requires Python 3's standard library and is not needed to run the game.

## Rework Plan G: the sound's wiring and the ElevenLabs sounds (C80, 2026-12-17)

The author, 2026-12-17: "i dont want to just hear rain in the game. the rain sound should be
different when on foot, and when in the van. i need minute details like that alot", and for the
source, "ElevenLabs, as you planned". Built by Claude Code for the author.

**The wiring** (`driving_audio.gd`, `driver/footsteps.gd`; checked by `test_sound_states.gd`):

- The outside rain plays through its own bus, `RainOutside`, made at run time and sent to
  `Ambience`. Its low-pass closes to 750 Hz in the cab with the door and windows shut, and opens to
  20 kHz as the driver's door or a window opens, and on foot. The roof's drumming is loud inside.
  On foot, the rain drumming on the van's roof is heard beside it, from a 3D sound on its roof.
- On foot, the engine is heard from the van itself: a 3D sound at its engine bay, 20 dB down
  between 3 m and 30 m. The cab's own engine sound fades out as Ethan gets out and back in as he
  gets in.
- The driver's door: its latch as it opens, its clunk as it shuts, at the door. The starter as the
  engine starts. The handbrake's ratchet as it is pulled.
- Footsteps: one each time a foot comes down (walking, running, stairs, stepping out of the van),
  at that foot. The sound follows what the foot lands on:
  - a ground's own `surface` meta where it has one (gravel, grass, wood, metal);
  - the van's body: metal;
  - under a roof: dry concrete;
  - out in the rain: wet ground.
  Each step is a little different in pitch and loudness, louder when running. Up to three takes
  per surface (`step_wet.wav`, `step_wet_2.wav`, `step_wet_3.wav`), one picked at random.

**The placeholders.** Before the ElevenLabs sounds, the new events played sounds synthesised with
ffmpeg: `tools/audio/make_placeholder_foley.py` writes them to `game/features/audio/foley/`, over the
generated ones, so run it only to go back to the placeholders.

**The ElevenLabs sounds.** `tools/make_sounds_elevenlabs.py` generates them:
- 40 sounds: the van's 19 prototype sounds, the three new events, and three takes of each of the
  six footsteps;
- under the names the game already plays, so nothing else changes;
- each prompt is listed in the table below (the script's own table; `python3
  tools/make_sounds_elevenlabs.py --list` prints the same).

The prompts (files under `game/features/audio/`):

| Sound | File | Seconds asked | Plays | Prompt |
| --- | --- | --- | --- | --- |
| `engine` | `first_drive/engine.wav` | 8.0 | loop | Diesel delivery van engine idling steadily, heard from inside the closed cab, low even rumble, no revving, constant |
| `rain` | `first_drive/rain.wav` | 12.0 | loop | Heavy steady rain falling on a wet asphalt road at night, outdoors, no thunder, no wind gusts, constant |
| `cabin_rain` | `first_drive/cabin_rain.wav` | 12.0 | loop | Heavy rain drumming on the metal roof of a van, heard from inside the closed cab, muffled, constant |
| `tires` | `first_drive/tires.wav` | 8.0 | loop | Van tyres rolling on a wet road, steady hiss and spray, heard from inside the cab, constant |
| `wind` | `first_drive/wind.wav` | 8.0 | loop | Wind rushing past a moving van at road speed, steady, no gusts |
| `skid` | `first_drive/skid.wav` | 4.0 | loop | Van tyres skidding on wet asphalt, a sustained screech |
| `horn` | `first_drive/horn.wav` | 3.0 | loop | A delivery van's horn pressed and held for three seconds, one long unbroken mid-pitched honk, no pauses, no repeated beeps |
| `wiper` | `first_drive/wiper.wav` | 1.0 | once | One windshield wiper sweep across wet glass, rubber squeak and a soft motor whir |
| `window` | `first_drive/window.wav` | 2.5 | once | A van's electric window motor running as the glass slides down |
| `indicator_on` | `first_drive/indicator_on.wav` | 0.5 | once | One click of a car's turn signal relay, a single crisp tick |
| `indicator_off` | `first_drive/indicator_off.wav` | 0.5 | once | One softer tock of a car's turn signal relay |
| `door_latch` | `first_drive/door_latch.wav` | 1.0 | once | A van's steel door shut firmly, a solid clunk as the latch catches |
| `door_stay` | `first_drive/door_stay.wav` | 0.8 | once | A metal door stay catching a van's rear door folded back, a hollow knock |
| `collision` | `first_drive/collision.wav` | 1.5 | once | A van bumping hard into a metal barrier, a crunch and a thud |
| `engine_tick` | `first_drive/engine_tick.wav` | 0.5 | once | One metallic tick of a hot engine cooling down |
| `phone_ring` | `first_drive/phone_ring.wav` | 4.0 | loop | A basic mobile phone ringing, a simple repeating electronic ring |
| `call_connect` | `first_drive/call_connect.wav` | 0.6 | once | A phone call connecting, a short electronic beep |
| `call_end` | `first_drive/call_end.wav` | 0.8 | once | A phone call ending, two short electronic beeps |
| `breathing` | `first_drive/breathing.wav` | 6.0 | loop | A man breathing hard after running, close, steady |
| `ignition` | `foley/ignition.wav` | 3.0 | once | A diesel van starting: the starter motor cranks briefly, then the engine catches and settles to idle |
| `handbrake` | `foley/handbrake.wav` | 1.0 | once | A car's handbrake lever pulled up, a quick run of ratchet clicks |
| `cab_door_open` | `foley/cab_door_open.wav` | 1.0 | once | A van's driver door handle pulled and the door opening, latch click and a little hinge creak |
| `step_wet` | `foley/step_wet.wav` | 0.6 | once | One footstep of a work boot on wet asphalt in the rain, a small splash |
| `step_wet_2` | `foley/step_wet_2.wav` | 0.6 | once | One footstep of a work boot on wet asphalt in the rain, a small splash |
| `step_wet_3` | `foley/step_wet_3.wav` | 0.6 | once | One footstep of a work boot on wet asphalt in the rain, a small splash |
| `step_concrete` | `foley/step_concrete.wav` | 0.6 | once | One footstep of a work boot on a dry concrete floor, close |
| `step_concrete_2` | `foley/step_concrete_2.wav` | 0.6 | once | One footstep of a work boot on a dry concrete floor, close |
| `step_concrete_3` | `foley/step_concrete_3.wav` | 0.6 | once | One footstep of a work boot on a dry concrete floor, close |
| `step_metal` | `foley/step_metal.wav` | 0.6 | once | One footstep of a work boot on a van's metal floor, a hollow clang |
| `step_metal_2` | `foley/step_metal_2.wav` | 0.6 | once | One footstep of a work boot on a van's metal floor, a hollow clang |
| `step_metal_3` | `foley/step_metal_3.wav` | 0.6 | once | One footstep of a work boot on a van's metal floor, a hollow clang |
| `step_gravel` | `foley/step_gravel.wav` | 0.6 | once | One footstep of a work boot on loose wet gravel, a crunch |
| `step_gravel_2` | `foley/step_gravel_2.wav` | 0.6 | once | One footstep of a work boot on loose wet gravel, a crunch |
| `step_gravel_3` | `foley/step_gravel_3.wav` | 0.6 | once | One footstep of a work boot on loose wet gravel, a crunch |
| `step_grass` | `foley/step_grass.wav` | 0.6 | once | One footstep of a work boot on wet grass, a soft swish |
| `step_grass_2` | `foley/step_grass_2.wav` | 0.6 | once | One footstep of a work boot on wet grass, a soft swish |
| `step_grass_3` | `foley/step_grass_3.wav` | 0.6 | once | One footstep of a work boot on wet grass, a soft swish |
| `step_wood` | `foley/step_wood.wav` | 0.6 | once | One footstep of a work boot on a wooden porch deck, a hollow knock |
| `step_wood_2` | `foley/step_wood_2.wav` | 0.6 | once | One footstep of a work boot on a wooden porch deck, a hollow knock |
| `step_wood_3` | `foley/step_wood_3.wav` | 0.6 | once | One footstep of a work boot on a wooden porch deck, a hollow knock |

It reads the key from `~/.elevenlabs_key` (never printed, never in the repository). It keeps each
sound as generated in `source_assets/audio/elevenlabs/`, outside Git: the final project keeps MP3
files out of GitHub, so `.gitignore` leaves them on the author's disk only. It readies each one with ffmpeg: mono
44.1 kHz WAV, one-shots trimmed and faded, loops crossfaded end into start (the steady ones as
below), peaks at -3 dBFS.

**Run on 2026-12-18**, with the author's key: all 40 generated.
- **The horn was asked twice.** The first came back as two honks with silence between, so a held
  horn would have pulsed; its prompt now asks for one unbroken honk (above).
- **The steady loops** (engine, rain, cabin rain, tyres, wind, skid, horn) are finished with more
  care than first planned. On the first finish the wind sagged 22 dB at its seam (the clip's own
  fade-out crossfaded into its fade-in), the tyres' clip swelled 16 dB, and the engine's firing
  pulse cancelled itself in the join. Now each is:
  - levelled (ffmpeg's `dynaudnorm`; the game sets its volume itself);
  - cut from its clip's steady middle, never the fade-in or fade-out ElevenLabs gives a clip;
  - given an end where the tail runs in step with the head;
  - joined with an equal-power cross-fade.
  The phone's ring and the breathing come and go, so they loop whole.
- **Checked:** `tools/tests/check_sound_loops.py` now covers the game's nine loops: no jump where
  each wraps, no sag or hole at the join, and the steady ones hold their level all the way round.
  Then the sounds were imported, `test_sound_states` passed 7/7, and the full suite ran
  (`HANDOFF.md`).
- **Still open:** the author listens; a generated sound is not final until the author says so. The
  music and the body's impact are not in the list, so they stay as they are.
- **Licence:** settled on 2026-12-19. The author generated the sounds on a paid ElevenLabs plan,
  and ElevenLabs' help centre says sound effects made on a paid plan may be used commercially, with
  no credit required (`ASSETS.md`, section 1, with the links). The game's credits name ElevenLabs
  anyway.
- **Re-running:** a sound whose original is already in `source_assets/audio/elevenlabs/` is not
  asked for again (`--again` asks again); it is only finished again from that original.

## The second batch: 57 more sound effects (C85, 2026-12-18)

The author, 2026-12-18: "add another 50-60 more sound effects. make sure they are nice and
professional", and on the list, "alright go ahead. do till our credits are over, how many ever we
get do them". The credits held: all 57 were generated in one run of
`python3 -I tools/make_sounds_elevenlabs.py --new` and finished as the first 40 were. Design:
`docs/superpowers/specs/2026-12-18-more-sounds-design.md`.

**Where they play.**
- **The world's sounds** are placed with `life/place_sound.gd` on the Ambience bus: loops all the
  time, one-shots at seeded random intervals.
- **Event sounds** play from the script that owns each event.
- **The ending's sounds** play on the Master bus, because the ending mutes the night's buses. They
  are removed at the black, so the black and the title stay silent.
- **Borrowed sounds replaced:** the yard's and compound's gates used a forklift's pump pitched down,
  and the yard's keypad used a scanner's beep. Both now play the gate motor and keypad beep made for
  them. Ethan's M16 played the pistol's shot, and now has its own.
- **New loops** are set to loop on import (`loop_mode=2`), and `check_sound_loops.py` checks every
  one of them.

**Checked:**
- `game/tests/test_more_sounds.gd` (M1-M11): each sound loads, and each placed or hooked sound is
  where it belongs and plays on its event. The failure stings, the mission-complete sting and the
  crossing's tarp are checked by reading the app's source.
- `check_sound_loops.py`, `check_assets.py` and `check_names.py` pass.

**Claude Code's calls:**
- **The window's scene** shows the pallet already opened, so its wrap and crate are heard as the
  scene opens: what the men have just done.
- **The coffee machine** brews when Ethan gets his coffee, not on a timer.
- **The levels and reaches** are set by ear from the existing sounds.
- **Still open:** the author listens. The licence is settled as for the first batch: the author's
  paid plan (`ASSETS.md`, section 1).

| Sound | File (under `game/features/audio/`) | Seconds asked | Plays | Where | Prompt |
| --- | --- | --- | --- | --- | --- |
| `rifle_shot` | `combat/rifle_shot.wav` | 1.5 | once | Ethan's M16 (`handgun.gd`), the two takes in turn | A single M16 rifle shot fired outdoors at night, a sharp loud crack with a short echo off concrete warehouses, close |
| `rifle_shot_2` | `combat/rifle_shot_2.wav` | 1.5 | once | as above | A single M16 rifle shot fired outdoors at night, a sharp loud crack with a short echo off concrete warehouses, close |
| `rifle_empty` | `combat/rifle_empty.wav` | 0.5 | once | the trigger pulled on an empty magazine | The dry click of a rifle's trigger pulled on an empty chamber, one small metallic click, close |
| `rifle_mag_out` | `combat/rifle_mag_out.wav` | 1.0 | once | the reload, frame 14 (`rifle_carry.gd`) | A rifle's magazine release pressed and the empty magazine sliding out, a metallic click and scrape, close |
| `rifle_mag_in` | `combat/rifle_mag_in.wav` | 1.0 | once | the reload, frame 47 | A full rifle magazine pushed up into the magazine well and locking with a firm metallic click, close |
| `rifle_charge` | `combat/rifle_charge.wav` | 1.0 | once | the reload, frame 65 | A rifle's charging handle pulled back and released, the bolt slamming forward with a sharp metallic clack, close |
| `casing_drop` | `combat/casing_drop.wav` | 1.0 | once | 0.35 s after each shot, under the muzzle | A few brass bullet casings falling and tinkling on wet concrete, small bright metallic bounces |
| `impact_concrete` | `combat/impact_concrete.wav` | 0.8 | once | where a round strikes the world | A bullet striking a concrete wall, a sharp chip and crack with a little debris falling |
| `impact_metal` | `combat/impact_metal.wav` | 0.8 | once | where a round strikes the van or metal | A bullet striking a steel shipping container, a sharp metallic ping and clang |
| `takedown_struggle` | `combat/takedown_struggle.wav` | 2.0 | once | a takedown from behind (`first_drive.gd`) | A brief violent struggle from behind: clothing rustling, a body pulled backwards and held tight, heavy movement, no voices |
| `body_fall` | `combat/body_fall.wav` | 1.0 | once | an armed man's fall, 0.7 s in (`armed_guard.gd`) | A man's body collapsing onto wet concrete, a heavy dull thud with a slap of clothing, no voice |
| `menu_move` | `ui/menu_move.wav` | 0.5 | once | the focus moving in a menu (`front_menu.gd`) | A soft subtle user interface tick for moving between menu items, a short clean digital click |
| `menu_select` | `ui/menu_select.wav` | 0.6 | once | a menu button pressed | A clean user interface confirm sound, a short soft digital chime |
| `menu_back` | `ui/menu_back.wav` | 0.5 | once | going back in a menu | A short soft user interface back sound, a gentle low digital click |
| `pause_open` | `ui/pause_open.wav` | 0.8 | once | the pause menu opening | A soft muffled whoosh for opening a pause menu in a game, low and smooth |
| `objective_chime` | `ui/objective_chime.wav` | 1.2 | once | a new objective (`driving_hud.gd`) | A subtle tense notification tone for a new objective in a crime thriller game, two soft low synth notes |
| `checkpoint_saved` | `ui/checkpoint_saved.wav` | 0.8 | once | a checkpoint saved | A gentle quiet confirmation tone for a game checkpoint saved, a soft single synth ping |
| `mission_complete` | `ui/mission_complete.wav` | 3.0 | once | a drive's mission completed | A short dark cinematic sting for completing a mission in a crime thriller game, a low synth swell and a soft impact |
| `caught_sting` | `ui/caught_sting.wav` | 2.0 | once | every failure, before its fade | A sudden tense cinematic sting for being caught in a stealth game, a sharp dissonant synth hit fading out |
| `text_message` | `ui/text_message.wav` | 0.8 | once | a text message shown | A simple mobile phone text message notification, two short soft electronic tones |
| `gear_shift` | `foley/gear_shift.wav` | 0.8 | once | the gear lever (`freight_van.gd`, `driving_audio.gd`) | A delivery van's manual gear lever moved into gear, a firm mechanical clunk through the gate, inside the cab |
| `cabin_light_click` | `foley/cabin_light_click.wav` | 0.5 | once | the cabin light switched | A car's interior dome light switch pressed, a small plastic click, inside the cab |
| `rear_door_open` | `foley/rear_door_open.wav` | 1.5 | once | a rear door let go | The rear barn door of a cargo van unlatched and swung open, a metal handle clunk and a hinge creak |
| `rear_door_close` | `foley/rear_door_close.wav` | 1.2 | once | a rear door shut | The rear barn door of a cargo van swung shut and latched, a heavy metal slam |
| `engine_off` | `foley/engine_off.wav` | 2.0 | once | the engine switched off | A diesel van engine switched off, the idle shudders to a stop with a short rattle, then silence |
| `vehicle_wet_road` | `life/vehicle_wet_road.wav` | 6.0 | loop | the oncoming van and the black SUVs while they move (`road_sound.gd`) | A delivery van driving on a wet road at night heard from outside, steady engine and tyre spray hiss, constant |
| `water_lapping` | `life/water_lapping.wav` | 10.0 | loop | three points along the quay wall (`waterfront.gd`) | Small waves lapping against a concrete harbour quay wall at night, gentle splashes and sloshing, constant, no gulls |
| `fender_creak` | `life/fender_creak.wav` | 2.5 | once | a fender by berth 2, now and then | A large rubber dock fender squeaking and creaking as it rubs against a quay wall, one slow creak |
| `crane_hum` | `life/crane_hum.wav` | 8.0 | loop | the harbour crane's house | The low electric hum of a large harbour crane's machinery house idling at night, steady, constant |
| `sodium_buzz` | `life/sodium_buzz.wav` | 6.0 | loop | each high mast's foot | The faint electrical buzz of a high-pressure sodium floodlight's ballast, a steady hum, close, constant |
| `container_clank` | `life/container_clank.wav` | 3.0 | once | beyond the terminal's north fence, now and then | A steel shipping container set down in a distant container yard at night, a heavy metallic boom echoing |
| `fence_rattle` | `life/fence_rattle.wav` | 2.0 | once | the terminal's and the airfield's fences by their gates, now and then | A chain-link security fence rattling in a gust of wind, brief metallic jangling |
| `windsock_flutter` | `life/windsock_flutter.wav` | 8.0 | loop | the windsock (`airfield.gd`) | A fabric windsock flapping and fluttering in strong wind at an airfield, continuous fabric snapping, constant |
| `beacon_motor` | `life/beacon_motor.wav` | 6.0 | loop | the rotating beacon on the hangar | The low whirring hum of an airport rotating beacon's electric motor, a steady mechanical whir, constant |
| `airfield_wind` | `life/airfield_wind.wav` | 10.0 | loop | the middle of the airfield | Strong wind blowing across an open airfield at night in the rain, gusting, no thunder, constant |
| `thunder_distant` | `life/thunder_distant.wav` | 6.0 | once | far off to the north-west, now and then (`industrial_loop.gd`) | A distant rolling thunder rumble in a night rainstorm, low and long, no rain |
| `thunder_distant_2` | `life/thunder_distant_2.wav` | 6.0 | once | far off to the south-east, now and then | A distant rolling thunder rumble in a night rainstorm, low and long, no rain |
| `dog_bark_distant` | `life/dog_bark_distant.wav` | 2.5 | once | behind the town, now and then | A dog barking a few times in the distance at night in a small town, echoing |
| `gutter_drip` | `life/gutter_drip.wav` | 8.0 | loop | the compound warehouses' downpipes (`warehouse.gd`) | Rainwater spilling from a roof gutter downpipe onto concrete, a steady splashing trickle, constant |
| `drain_gurgle` | `life/drain_gurgle.wav` | 8.0 | loop | the transfer yard's slot drain | Rainwater gurgling and rushing into a street storm drain, steady flowing water, constant |
| `forest_night` | `life/forest_night.wav` | 12.0 | loop | four points along the ghat road (`ghat_dressing.gd`) | A wet forest at night after rain, water dripping from leaves, faint frogs and insects, no wind, constant |
| `owl_hoot` | `life/owl_hoot.wav` | 3.0 | once | deep in the woods near the top, now and then | A barred owl hooting in a forest at night, distant, a few hoots |
| `power_hum` | `life/power_hum.wav` | 6.0 | loop | the gas station's utility box (`town_station.gd`) | The steady electric hum of a utility transformer on a pole, close, constant |
| `fluorescent_buzz` | `life/fluorescent_buzz.wav` | 6.0 | loop | each of the office's ceiling fixtures (`office_block.gd`) | The steady buzz of fluorescent tube lights in a quiet office at night, constant |
| `coffee_machine` | `life/coffee_machine.wav` | 8.0 | loop | the office's coffee machine, as Ethan gets a coffee | An office coffee machine brewing, gurgling water and a low pump hum, constant |
| `fire_door_bar` | `scenes/fire_door_bar.wav` | 1.5 | once | the office's fire door opened | A heavy steel fire exit door's push bar pressed, a loud metallic clunk as the latch releases and the door swings |
| `keypad_beep` | `scenes/keypad_beep.wav` | 0.5 | once | Maya's code at the service gate (four beeps); also the container yard's keypad, which no mission uses yet | One short beep of an electronic security keypad button press |
| `gate_motor` | `scenes/gate_motor.wav` | 6.0 | loop | the sliding gates while they move (yard, compound, airfield) | An electric sliding security gate's motor running, a steady mechanical hum with rollers rolling on a steel track, constant |
| `crate_pry` | `scenes/crate_pry.wav` | 3.0 | once | the window's scene, 1.2 s in, through the glass (`window_scene.gd`) | A crowbar prying open the lid of a wooden crate, nails squeaking and wood creaking and cracking |
| `wrap_cut` | `scenes/wrap_cut.wav` | 1.5 | once | the window's scene, 0.3 s in | A utility knife slicing through tight plastic stretch wrap on a pallet, a quick tearing slice |
| `tarp_rustle` | `scenes/tarp_rustle.wav` | 2.0 | once | the crossing, as the tarp is laid (`crossing_cleanup.gd`) | A plastic tarp thrown over something on the ground in the rain, rustling and flapping, then settling |
| `birds_afternoon` | `life/birds_afternoon.wav` | 12.0 | loop | the ending's yard (`epilogue.gd`, Master bus) | Songbirds chirping in a quiet suburban neighbourhood on a warm late afternoon, gentle and varied, constant |
| `mower_distant` | `life/mower_distant.wav` | 8.0 | loop | the ending, far off | A lawn mower running far away in a suburban neighbourhood, a faint steady engine drone, constant |
| `kids_distant` | `life/kids_distant.wav` | 10.0 | loop | the ending, far off | Children playing and laughing far away in a suburban street on a sunny afternoon, indistinct, constant |
| `wind_chimes` | `life/wind_chimes.wav` | 4.0 | once | the ending's porch, now and then | Metal wind chimes on a porch ringing gently in a light breeze |
| `screen_door` | `life/screen_door.wav` | 2.0 | once | the ending's east neighbour, now and then | A wooden screen door creaking open and slapping shut on a house porch |
| `dog_bark_suburb` | `life/dog_bark_suburb.wav` | 2.0 | once | the ending's west neighbour, now and then | A friendly dog barking twice in a neighbour's backyard on a sunny afternoon |
