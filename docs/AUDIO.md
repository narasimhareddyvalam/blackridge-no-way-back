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
- **Licence:** whether the sounds may be used commercially depends on the author's ElevenLabs plan
  (its terms give the free plan no commercial licence and ask it to credit ElevenLabs). The game's
  credits name ElevenLabs.
- **Re-running:** a sound whose original is already in `source_assets/audio/elevenlabs/` is not
  asked for again (`--again` asks again); it is only finished again from that original.
