# More sound effects (C85): Design

**Date:** 2026-12-18. **Status:** approved by the author in chat. The author asked to "add another 50-60 more sound effects. make sure they are nice and professional". Shown the list below, they answered "alright go ahead. do till our credits are over, how many ever we get do them". The details are Claude Code's calls.

## Intent

The game has 70 sounds: 40 generated with ElevenLabs (C80) and 30 made in code. Whole moments are still silent:
- the M16 the player carries has no shot of its own;
- the menus make no sound;
- the takedown, the bodies falling and the bullets' impacts are silent;
- the oncoming van and the SUVs make no sound;
- the quay has no water and the storm has no thunder;
- the sunny ending has only its music.

These sounds fill those silences with real, professional sound.

## Goals, non-goals, anti-goals

- **Goals:**
  - 57 sounds generated in the order they matter, until the author's credits run out.
  - Each one finished like the first 40 (mono, trimmed, seamless loops, levelled).
  - Each one placed where its source is, or hooked to its event in the script that owns the event.
  - Each one tested, listed in `ASSETS.md` as generated, and its prompt recorded in `docs/AUDIO.md`.
- **Non-goals:**
  - Voices (the October design keeps subtitles).
  - New audio buses or project settings.
  - Music.
- **Anti-goals:**
  - Touching the protected headlight switch click, the ending's music and its order, or Assignment 6's effects.
  - A sound in a place where its source isn't.
  - A loop with a seam.
  - Sounds so loud they bury the dialogue's subtitles' moments, or the rain.

## Approach

- **Generation:** extend `tools/make_sounds_elevenlabs.py` (its `NEW` table, `--new`). It is the same ElevenLabs sound generation and the same finishing, and it stops cleanly when the credits are spent.
- **The world's sounds:** placed with `life/place_sound.gd` (`PlaceSound.place`) on the Ambience bus, positional. A loop plays all the time; a one-shot repeats at a seeded random interval. One line each, in the environment's builder.
- **Event sounds:** played by the script that owns the event, from one player per sound:
  - the rifle's shots, reload and empty click by the rifle's owner;
  - menu sounds by the menu scripts (Master bus);
  - the van's sounds through `driving_audio.gd`'s helper (Vehicle bus);
  - the cutscenes' sounds by their cutscene scripts at their moments.
- **Levels and reach:** each is set against the sounds beside it, from the rain and the engine downwards. A world sound's reach is what a person would hear: water about 25 m, a buzzing lamp 8 m, thunder across the map.
- **Tests:**
  - a new suite, `game/tests/test_more_sounds.gd`, checks every generated sound loads, and for each one placed or hooked, that it is where it belongs and plays when its event happens;
  - `tools/tests/check_sound_loops.py` covers the new loops;
  - `check_assets.py` and `check_names.py` cover the files.

## The list, in generation order

1. **Combat:** rifle shot (2 takes), empty click, magazine out, magazine in, charging handle, casings, bullet on concrete, bullet on metal, takedown struggle, body fall.
2. **Menus and story:** menu move, select, back; pause; new objective; checkpoint saved; mission complete; caught; text message.
3. **Van and traffic:** gear change, cabin light, rear doors open and close, engine off, a vehicle on the wet road heard from outside (the oncoming van and the SUVs).
4. **Harbour and airfield:** water lapping, fender creak, crane hum, floodlight buzz, a distant container clank, chain-link rattle, windsock flutter, beacon motor, open-field wind.
5. **Town, forest, weather:** distant thunder (2 takes), a distant dog, gutter drip, drain gurgle, the forest at night, an owl, transformer hum.
6. **Interiors and cutscenes:** office fluorescent hum, coffee machine, fire-door bar, keypad beep, sliding-gate motor, crate pried open, stretch wrap cut, tarp.
7. **The ending:** afternoon birds, a distant mower, children far off, wind chimes, a screen door, a neighbour's dog.

## Left to the builder

- each sound's exact level and reach;
- the one-shots' intervals;
- the emitters' exact spots;
- which hook point owns each event sound.

A sound whose credits ran out is left out and listed in `HANDOFF.md`.
