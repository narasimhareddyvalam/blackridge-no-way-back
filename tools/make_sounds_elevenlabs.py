"""Generate the game's sounds with ElevenLabs (rework Plan G, task 4; C80: "ElevenLabs, as you
planned", the author's plan of 2026-10-18 in docs/AUDIO.md). Written for the game by Claude Code.

Each sound below is asked of ElevenLabs' sound generation with the prompt recorded here (and in
docs/AUDIO.md), then made ready for the game with ffmpeg: mono, 16-bit, 44.1 kHz; a one-shot's
leading silence trimmed, its tail faded; a loop's end crossfaded into its start so it loops without
a seam (a steady loop cut from its clip's steady middle, the join an equal-power cross-fade, so it
neither sags nor swells); each brought to a set peak. Files keep the names the game already plays,
so nothing in the game changes; the synthesised placeholders are replaced. Each sound as ElevenLabs
gave it is kept in source_assets/audio/elevenlabs/ (docs/AUDIO.md: preserve the generated
original), outside Git.

The second batch (C85, 2026-12-18; the author: "add another 50-60 more sound effects. make sure
they are nice and professional", then "do till our credits are over") adds NEW, in the order they
matter: the rifle and the fight, the menus and the story's cues, the van and the traffic, the
harbour and the airfield, the town and the weather, the interiors and the cutscenes, the sunny
ending. When the author's credits run out the run stops cleanly and keeps what it made.

The key is read from ~/.elevenlabs_key (never printed, never in the repository). Generation spends
the author's ElevenLabs credits. Run from the repository root:
    python3 tools/make_sounds_elevenlabs.py --list        # the plan, nothing sent
    python3 tools/make_sounds_elevenlabs.py               # every sound
    python3 tools/make_sounds_elevenlabs.py --new         # the second batch only
    python3 tools/make_sounds_elevenlabs.py step_wet_2    # named ones only
    python3 tools/make_sounds_elevenlabs.py --again ...   # ask again for sounds already generated
A sound whose original is already in source_assets/audio/elevenlabs/ is not asked for again (so
a run stopped partway costs nothing twice); it is only finished again from that original.
Afterwards, import (Godot --headless --path game --import) and run the sound checks.
"""

import json
import urllib.error
import numpy
import pathlib
import subprocess
import sys
import tempfile
import urllib.request

KEY = pathlib.Path.home() / ".elevenlabs_key"
RAW = pathlib.Path("source_assets/audio/elevenlabs")
ENDPOINT = "https://api.elevenlabs.io/v1/sound-generation"
FIRST = "game/features/audio/first_drive/"
FOLEY = "game/features/audio/foley/"
COMBAT = "game/features/audio/combat/"
UI = "game/features/audio/ui/"
LIFE = "game/features/audio/life/"
SCENES = "game/features/audio/scenes/"
RATE = 44100
PEAK_DB = -3.0
CROSSFADE = 0.5
## Loops that hold one steady sound: each is levelled, then cut from the longest stretch of its
## clip that stays within STEADY_RANGE dB of the clip's median level, so it never takes in the
## fade-in and fade-out ElevenLabs gives a clip's first and last moments (a loop made of those
## sagged at its seam, the wind 22 dB). The phone's ring and the breathing come and go, so they
## loop whole.
STEADY = {"engine", "rain", "cabin_rain", "tires", "wind", "skid", "horn", "vehicle_wet_road",
          "crane_hum", "sodium_buzz", "beacon_motor", "power_hum", "fluorescent_buzz",
          "gate_motor", "mower_distant"}
STEADY_RANGE = 10.0
WINDOW = 0.05
PHASE_SEARCH = 0.05
START_SEARCH = 0.3
## A steady loop is levelled first (ffmpeg's dynamic normaliser, its gain smoothed over about a
## second): the game sets its volume itself (the tyres by speed), and a clip that swells, as the
## tyres' did by 16 dB, sags at any join against its loud middle.
LEVELLER = "dynaudnorm=f=250:g=5"

# name: (file, prompt, seconds asked, loop, longest kept)
SOUNDS = {
    "engine": (FIRST + "engine.wav", "Diesel delivery van engine idling steadily, heard from inside "
               "the closed cab, low even rumble, no revving, constant", 8.0, True, 8.0),
    "rain": (FIRST + "rain.wav", "Heavy steady rain falling on a wet asphalt road at night, "
             "outdoors, no thunder, no wind gusts, constant", 12.0, True, 12.0),
    "cabin_rain": (FIRST + "cabin_rain.wav", "Heavy rain drumming on the metal roof of a van, heard "
                   "from inside the closed cab, muffled, constant", 12.0, True, 12.0),
    "tires": (FIRST + "tires.wav", "Van tyres rolling on a wet road, steady hiss and spray, heard "
              "from inside the cab, constant", 8.0, True, 8.0),
    "wind": (FIRST + "wind.wav", "Wind rushing past a moving van at road speed, steady, no gusts",
             8.0, True, 8.0),
    "skid": (FIRST + "skid.wav", "Van tyres skidding on wet asphalt, a sustained screech", 4.0,
             True, 4.0),
    "horn": (FIRST + "horn.wav", "A delivery van's horn pressed and held for three seconds, one "
             "long unbroken mid-pitched honk, no pauses, no repeated beeps", 3.0, True, 2.0),
    "wiper": (FIRST + "wiper.wav", "One windshield wiper sweep across wet glass, rubber squeak and "
              "a soft motor whir", 1.0, False, 0.6),
    "window": (FIRST + "window.wav", "A van's electric window motor running as the glass slides down",
               2.5, False, 2.0),
    "indicator_on": (FIRST + "indicator_on.wav", "One click of a car's turn signal relay, a single "
                     "crisp tick", 0.5, False, 0.12),
    "indicator_off": (FIRST + "indicator_off.wav", "One softer tock of a car's turn signal relay",
                      0.5, False, 0.1),
    "door_latch": (FIRST + "door_latch.wav", "A van's steel door shut firmly, a solid clunk as the "
                   "latch catches", 1.0, False, 0.8),
    "door_stay": (FIRST + "door_stay.wav", "A metal door stay catching a van's rear door folded back, "
                  "a hollow knock", 0.8, False, 0.6),
    "collision": (FIRST + "collision.wav", "A van bumping hard into a metal barrier, a crunch and a "
                  "thud", 1.5, False, 1.2),
    "engine_tick": (FIRST + "engine_tick.wav", "One metallic tick of a hot engine cooling down", 0.5,
                    False, 0.2),
    "phone_ring": (FIRST + "phone_ring.wav", "A basic mobile phone ringing, a simple repeating "
                   "electronic ring", 4.0, True, 4.0),
    "call_connect": (FIRST + "call_connect.wav", "A phone call connecting, a short electronic beep",
                     0.6, False, 0.4),
    "call_end": (FIRST + "call_end.wav", "A phone call ending, two short electronic beeps", 0.8,
                 False, 0.6),
    "breathing": (FIRST + "breathing.wav", "A man breathing hard after running, close, steady", 6.0,
                  True, 6.0),
    "ignition": (FOLEY + "ignition.wav", "A diesel van starting: the starter motor cranks briefly, "
                 "then the engine catches and settles to idle", 3.0, False, 2.5),
    "handbrake": (FOLEY + "handbrake.wav", "A car's handbrake lever pulled up, a quick run of ratchet "
                  "clicks", 1.0, False, 0.6),
    "cab_door_open": (FOLEY + "cab_door_open.wav", "A van's driver door handle pulled and the door "
                      "opening, latch click and a little hinge creak", 1.0, False, 0.8),
}
STEPS = {
    "wet": "One footstep of a work boot on wet asphalt in the rain, a small splash",
    "concrete": "One footstep of a work boot on a dry concrete floor, close",
    "metal": "One footstep of a work boot on a van's metal floor, a hollow clang",
    "gravel": "One footstep of a work boot on loose wet gravel, a crunch",
    "grass": "One footstep of a work boot on wet grass, a soft swish",
    "wood": "One footstep of a work boot on a wooden porch deck, a hollow knock",
}
for surface, prompt in STEPS.items():
    for take in (1, 2, 3):
        suffix = "" if take == 1 else "_%d" % take
        SOUNDS["step_%s%s" % (surface, suffix)] = (FOLEY + "step_%s%s.wav" % (surface, suffix),
                                                   prompt, 0.6, False, 0.45)


# The second batch, in the order it is generated (what matters most first).
NEW = {
    "rifle_shot": (COMBAT + "rifle_shot.wav", "A single M16 rifle shot fired outdoors at night, a "
                   "sharp loud crack with a short echo off concrete warehouses, close", 1.5, False,
                   1.2),
    "rifle_shot_2": (COMBAT + "rifle_shot_2.wav", "A single M16 rifle shot fired outdoors at night, a "
                     "sharp loud crack with a short echo off concrete warehouses, close", 1.5, False,
                     1.2),
    "rifle_empty": (COMBAT + "rifle_empty.wav", "The dry click of a rifle's trigger pulled on an empty "
                    "chamber, one small metallic click, close", 0.5, False, 0.25),
    "rifle_mag_out": (COMBAT + "rifle_mag_out.wav", "A rifle's magazine release pressed and the empty "
                      "magazine sliding out, a metallic click and scrape, close", 1.0, False, 0.7),
    "rifle_mag_in": (COMBAT + "rifle_mag_in.wav", "A full rifle magazine pushed up into the magazine "
                     "well and locking with a firm metallic click, close", 1.0, False, 0.6),
    "rifle_charge": (COMBAT + "rifle_charge.wav", "A rifle's charging handle pulled back and released, "
                     "the bolt slamming forward with a sharp metallic clack, close", 1.0, False, 0.7),
    "casing_drop": (COMBAT + "casing_drop.wav", "A few brass bullet casings falling and tinkling on wet "
                    "concrete, small bright metallic bounces", 1.0, False, 0.8),
    "impact_concrete": (COMBAT + "impact_concrete.wav", "A bullet striking a concrete wall, a sharp "
                        "chip and crack with a little debris falling", 0.8, False, 0.6),
    "impact_metal": (COMBAT + "impact_metal.wav", "A bullet striking a steel shipping container, a "
                     "sharp metallic ping and clang", 0.8, False, 0.6),
    "takedown_struggle": (COMBAT + "takedown_struggle.wav", "A brief violent struggle from behind: "
                          "clothing rustling, a body pulled backwards and held tight, heavy "
                          "movement, no voices", 2.0, False, 1.6),
    "body_fall": (COMBAT + "body_fall.wav", "A man's body collapsing onto wet concrete, a heavy dull "
                  "thud with a slap of clothing, no voice", 1.0, False, 0.8),
    "menu_move": (UI + "menu_move.wav", "A soft subtle user interface tick for moving between menu "
                  "items, a short clean digital click", 0.5, False, 0.12),
    "menu_select": (UI + "menu_select.wav", "A clean user interface confirm sound, a short soft "
                    "digital chime", 0.6, False, 0.4),
    "menu_back": (UI + "menu_back.wav", "A short soft user interface back sound, a gentle low digital "
                  "click", 0.5, False, 0.25),
    "pause_open": (UI + "pause_open.wav", "A soft muffled whoosh for opening a pause menu in a game, "
                   "low and smooth", 0.8, False, 0.6),
    "objective_chime": (UI + "objective_chime.wav", "A subtle tense notification tone for a new "
                        "objective in a crime thriller game, two soft low synth notes", 1.2, False,
                        1.0),
    "checkpoint_saved": (UI + "checkpoint_saved.wav", "A gentle quiet confirmation tone for a game "
                         "checkpoint saved, a soft single synth ping", 0.8, False, 0.6),
    "mission_complete": (UI + "mission_complete.wav", "A short dark cinematic sting for completing a "
                         "mission in a crime thriller game, a low synth swell and a soft impact",
                         3.0, False, 2.8),
    "caught_sting": (UI + "caught_sting.wav", "A sudden tense cinematic sting for being caught in a "
                     "stealth game, a sharp dissonant synth hit fading out", 2.0, False, 1.8),
    "text_message": (UI + "text_message.wav", "A simple mobile phone text message notification, two "
                     "short soft electronic tones", 0.8, False, 0.5),
    "gear_shift": (FOLEY + "gear_shift.wav", "A delivery van's manual gear lever moved into gear, a "
                   "firm mechanical clunk through the gate, inside the cab", 0.8, False, 0.5),
    "cabin_light_click": (FOLEY + "cabin_light_click.wav", "A car's interior dome light switch "
                          "pressed, a small plastic click, inside the cab", 0.5, False, 0.15),
    "rear_door_open": (FOLEY + "rear_door_open.wav", "The rear barn door of a cargo van unlatched and "
                       "swung open, a metal handle clunk and a hinge creak", 1.5, False, 1.2),
    "rear_door_close": (FOLEY + "rear_door_close.wav", "The rear barn door of a cargo van swung shut "
                        "and latched, a heavy metal slam", 1.2, False, 0.9),
    "engine_off": (FOLEY + "engine_off.wav", "A diesel van engine switched off, the idle shudders to a "
                   "stop with a short rattle, then silence", 2.0, False, 1.6),
    "vehicle_wet_road": (LIFE + "vehicle_wet_road.wav", "A delivery van driving on a wet road at "
                         "night heard from outside, steady engine and tyre spray hiss, constant",
                         6.0, True, 6.0),
    "water_lapping": (LIFE + "water_lapping.wav", "Small waves lapping against a concrete harbour "
                      "quay wall at night, gentle splashes and sloshing, constant, no gulls", 10.0,
                      True, 10.0),
    "fender_creak": (LIFE + "fender_creak.wav", "A large rubber dock fender squeaking and creaking as "
                     "it rubs against a quay wall, one slow creak", 2.5, False, 2.0),
    "crane_hum": (LIFE + "crane_hum.wav", "The low electric hum of a large harbour crane's machinery "
                  "house idling at night, steady, constant", 8.0, True, 8.0),
    "sodium_buzz": (LIFE + "sodium_buzz.wav", "The faint electrical buzz of a high-pressure sodium "
                    "floodlight's ballast, a steady hum, close, constant", 6.0, True, 6.0),
    "container_clank": (LIFE + "container_clank.wav", "A steel shipping container set down in a "
                        "distant container yard at night, a heavy metallic boom echoing", 3.0,
                        False, 2.5),
    "fence_rattle": (LIFE + "fence_rattle.wav", "A chain-link security fence rattling in a gust of "
                     "wind, brief metallic jangling", 2.0, False, 1.6),
    "windsock_flutter": (LIFE + "windsock_flutter.wav", "A fabric windsock flapping and fluttering in "
                         "strong wind at an airfield, continuous fabric snapping, constant", 8.0,
                         True, 8.0),
    "beacon_motor": (LIFE + "beacon_motor.wav", "The low whirring hum of an airport rotating "
                     "beacon's electric motor, a steady mechanical whir, constant", 6.0, True, 6.0),
    "airfield_wind": (LIFE + "airfield_wind.wav", "Strong wind blowing across an open airfield at "
                      "night in the rain, gusting, no thunder, constant", 10.0, True, 10.0),
    "thunder_distant": (LIFE + "thunder_distant.wav", "A distant rolling thunder rumble in a night "
                        "rainstorm, low and long, no rain", 6.0, False, 5.5),
    "thunder_distant_2": (LIFE + "thunder_distant_2.wav", "A distant rolling thunder rumble in a "
                          "night rainstorm, low and long, no rain", 6.0, False, 5.5),
    "dog_bark_distant": (LIFE + "dog_bark_distant.wav", "A dog barking a few times in the distance at "
                         "night in a small town, echoing", 2.5, False, 2.2),
    "gutter_drip": (LIFE + "gutter_drip.wav", "Rainwater spilling from a roof gutter downpipe onto "
                    "concrete, a steady splashing trickle, constant", 8.0, True, 8.0),
    "drain_gurgle": (LIFE + "drain_gurgle.wav", "Rainwater gurgling and rushing into a street storm "
                     "drain, steady flowing water, constant", 8.0, True, 8.0),
    "forest_night": (LIFE + "forest_night.wav", "A wet forest at night after rain, water dripping "
                     "from leaves, faint frogs and insects, no wind, constant", 12.0, True, 12.0),
    "owl_hoot": (LIFE + "owl_hoot.wav", "A barred owl hooting in a forest at night, distant, a few "
                 "hoots", 3.0, False, 2.8),
    "power_hum": (LIFE + "power_hum.wav", "The steady electric hum of a utility transformer on a pole, "
                  "close, constant", 6.0, True, 6.0),
    "fluorescent_buzz": (LIFE + "fluorescent_buzz.wav", "The steady buzz of fluorescent tube lights in "
                         "a quiet office at night, constant", 6.0, True, 6.0),
    "coffee_machine": (LIFE + "coffee_machine.wav", "An office coffee machine brewing, gurgling water "
                       "and a low pump hum, constant", 8.0, True, 8.0),
    "fire_door_bar": (SCENES + "fire_door_bar.wav", "A heavy steel fire exit door's push bar pressed, "
                      "a loud metallic clunk as the latch releases and the door swings", 1.5, False,
                      1.2),
    "keypad_beep": (SCENES + "keypad_beep.wav", "One short beep of an electronic security keypad "
                    "button press", 0.5, False, 0.15),
    "gate_motor": (SCENES + "gate_motor.wav", "An electric sliding security gate's motor running, a "
                   "steady mechanical hum with rollers rolling on a steel track, constant", 6.0, True,
                   6.0),
    "crate_pry": (SCENES + "crate_pry.wav", "A crowbar prying open the lid of a wooden crate, nails "
                  "squeaking and wood creaking and cracking", 3.0, False, 2.6),
    "wrap_cut": (SCENES + "wrap_cut.wav", "A utility knife slicing through tight plastic stretch wrap "
                 "on a pallet, a quick tearing slice", 1.5, False, 1.2),
    "tarp_rustle": (SCENES + "tarp_rustle.wav", "A plastic tarp thrown over something on the ground in "
                    "the rain, rustling and flapping, then settling", 2.0, False, 1.8),
    "birds_afternoon": (LIFE + "birds_afternoon.wav", "Songbirds chirping in a quiet suburban "
                        "neighbourhood on a warm late afternoon, gentle and varied, constant", 12.0,
                        True, 12.0),
    "mower_distant": (LIFE + "mower_distant.wav", "A lawn mower running far away in a suburban "
                      "neighbourhood, a faint steady engine drone, constant", 8.0, True, 8.0),
    "kids_distant": (LIFE + "kids_distant.wav", "Children playing and laughing far away in a "
                     "suburban street on a sunny afternoon, indistinct, constant", 10.0, True, 10.0),
    "wind_chimes": (LIFE + "wind_chimes.wav", "Metal wind chimes on a porch ringing gently in a light "
                    "breeze", 4.0, False, 3.6),
    "screen_door": (LIFE + "screen_door.wav", "A wooden screen door creaking open and slapping shut on "
                    "a house porch", 2.0, False, 1.8),
    "dog_bark_suburb": (LIFE + "dog_bark_suburb.wav", "A friendly dog barking twice in a neighbour's "
                        "backyard on a sunny afternoon", 2.0, False, 1.6),
}
SOUNDS.update(NEW)
## What ElevenLabs says when the account has no credits left for a request.
OUT_OF_CREDITS = ("quota_exceeded", "insufficient", "credits", "payment_required", "quota")


def ask(key, prompt, seconds):
    body = json.dumps({"text": prompt, "duration_seconds": seconds,
                       "prompt_influence": 0.45}).encode()
    request = urllib.request.Request(ENDPOINT, data=body, method="POST", headers={
        "xi-api-key": key, "Content-Type": "application/json", "Accept": "audio/mpeg"})
    with urllib.request.urlopen(request, timeout=120) as reply:
        return reply.read()


def ffmpeg(args):
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error"] + args, check=True)


def steady_span(source, longest):
    """The start and end, in seconds, of a steady loop's source. It lies inside the longest stretch
    of the clip whose 50 ms windows all stay within STEADY_RANGE dB of the clip's median window
    (never the fade-in or fade-out ElevenLabs gives a clip's first and last moments), and is the
    longest cut there, at most longest + CROSSFADE, whose CROSSFADE-long head and tail (the regions
    the join blends) each keep a mean within 1 dB of the stretch's median CROSSFADE-long level and
    no window more than 2 dB under its quietest tenth: a join of quieter edges sags, and a hole in
    it clicks. If no cut qualifies, the one whose quieter edge is loudest. Its end is then set,
    within one PHASE_SEARCH, where the tail runs in step with the head (an engine's firing pulse
    blended out of step cancels itself in the middle of the join), and of the starts up to
    START_SEARCH later that keep an even head, the one whose tail matches best is kept (a skid's
    wavering screech drifts out of step across the join less from some starts than others)."""
    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", str(source), "-ac", "1", "-ar", str(RATE),
                          "-f", "s16le", "-"], capture_output=True, check=True).stdout
    values = numpy.frombuffer(pcm, dtype="<i2").astype(numpy.float64)
    size = int(WINDOW * RATE)
    count = len(values) // size
    powers = (values[:count * size].reshape(count, size) ** 2).mean(axis=1) + 1e-9
    levels = 10 * numpy.log10(powers)
    steady = numpy.append(levels >= numpy.median(levels) - STEADY_RANGE, False)
    first, last, run = 0, 0, None
    for index, inside in enumerate(steady):
        if inside and run is None:
            run = index
        elif not inside and run is not None:
            if index - run > last - first:
                first, last = run, index
            run = None
    edge = int(round(CROSSFADE / WINDOW))
    total = numpy.concatenate(([0.0], numpy.cumsum(powers)))
    means = (total[edge:] - total[:-edge]) / edge
    lows = numpy.array([powers[at:at + edge].min() for at in range(count - edge + 1)])
    reference = numpy.median(means[first:last - edge + 1])
    quiet = numpy.percentile(powers[first:last], 10)
    even = (means >= reference * 10 ** -0.1) & (lows >= quiet * 10 ** -0.2)
    longest_windows = int(round((longest + CROSSFADE) / WINDOW))
    shortest = 3 * edge
    best, fallback = None, None
    for begin in range(first, last - shortest + 1):
        for stop in range(min(last, begin + longest_windows), begin + shortest - 1, -1):
            score = min(means[begin], means[stop - edge])
            if fallback is None or score > fallback[0]:
                fallback = (score, begin, stop)
            if even[begin] and even[stop - edge]:
                if best is None or stop - begin > best[1] - best[0]:
                    best = (begin, stop)
                break
    begin, stop = best if best else fallback[1:]
    choices = []
    for later in range(0, int(round(START_SEARCH / WINDOW)) + 1):
        start = begin + later
        if stop - start >= shortest and (best is None or even[start]):
            end, match = in_step(values, start * size, stop * size)
            choices.append((match, start, end))
    match, begin, end = max(choices)
    return begin * WINDOW, end / RATE


def in_step(values, begin, end):
    """The sample, at most PHASE_SEARCH before end, where the CROSSFADE-long tail ending there best
    matches the CROSSFADE-long head starting at begin, and that match (their normalised
    correlation)."""
    signal = numpy.asarray(values, dtype=numpy.float64)
    blend = int(CROSSFADE * RATE)
    search = int(PHASE_SEARCH * RATE)
    head = signal[begin:begin + blend]
    region = signal[end - blend - search:end]
    dots = numpy.correlate(region, head, mode="valid")
    energy = numpy.concatenate(([0.0], numpy.cumsum(region * region)))
    norms = numpy.sqrt((energy[blend:] - energy[:-blend]) * numpy.dot(head, head)) + 1e-9
    matches = dots / norms
    best = int(numpy.argmax(matches))
    return end - search + best, float(matches[best])


def finish(source, target, loop, longest, steady=False):
    ready = ["-ac", "1", "-ar", str(RATE), "-sample_fmt", "s16"]
    with tempfile.TemporaryDirectory() as scratch:
        flat = pathlib.Path(scratch) / "flat.wav"
        if loop:
            begin, end = 0.0, longest + CROSSFADE
            if steady:
                level = pathlib.Path(scratch) / "level.wav"
                ffmpeg(["-i", str(source), "-af", LEVELLER] + ready + [str(level)])
                source = level
                begin, end = steady_span(source, longest)
            span = min(end - begin, longest + CROSSFADE)
            ffmpeg(["-i", str(source), "-ss", "%f" % begin, "-t", "%f" % span] + ready
                   + [str(flat)])
            length = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries",
                                           "format=duration", "-of", "csv=p=0", str(flat)],
                                          capture_output=True, text=True,
                                          check=True).stdout.strip())
            x = CROSSFADE
            graph = ("[0]asplit=3[a][b][c];[a]atrim=%f:%f,asetpts=PTS-STARTPTS[body];"
                     "[b]atrim=%f:%f,asetpts=PTS-STARTPTS[tail];"
                     "[c]atrim=0:%f,asetpts=PTS-STARTPTS[head];"
                     "[tail][head]acrossfade=d=%f:c1=qsin:c2=qsin[join];"
                     "[body][join]concat=n=2:v=0:a=1,volume=0dB[out]"
                     % (x, length - x, length - x, length, x, x))
            shaped = pathlib.Path(scratch) / "shaped.wav"
            ffmpeg(["-i", str(flat), "-filter_complex", graph, "-map", "[out]"] + ready
                   + [str(shaped)])
        else:
            shaped = pathlib.Path(scratch) / "shaped.wav"
            ffmpeg(["-i", str(source), "-af", "silenceremove=start_periods=1:"
                    "start_threshold=-45dB,atrim=0:%f,afade=t=out:st=%f:d=0.03"
                    % (longest, max(longest - 0.03, 0.0))] + ready + [str(shaped)])
        peak = subprocess.run(["ffmpeg", "-i", str(shaped), "-af", "volumedetect", "-f", "null",
                               "-"], capture_output=True, text=True).stderr
        top = 0.0
        for line in peak.splitlines():
            if "max_volume" in line:
                top = float(line.split("max_volume:")[1].split("dB")[0])
        ffmpeg(["-i", str(shaped), "-af", "volume=%fdB" % (PEAK_DB - top)] + ready
               + [str(target)])


def main():
    wanted = [name for name in sys.argv[1:] if not name.startswith("--")]
    if "--new" in sys.argv:
        wanted = wanted or list(NEW)
    plan = {name: SOUNDS[name] for name in (wanted or SOUNDS)}
    if "--list" in sys.argv:
        for name, (path, prompt, seconds, loop, longest) in plan.items():
            print("%-18s %-44s %4.1fs %s  %s" % (name, path, seconds, "loop" if loop else "once",
                                                 prompt))
        print("%d sounds" % len(plan))
        return
    if not KEY.exists():
        sys.exit("No key: put the ElevenLabs key in ~/.elevenlabs_key (chmod 600) first.")
    key = KEY.read_text().strip()
    RAW.mkdir(parents=True, exist_ok=True)
    for name, (path, prompt, seconds, loop, longest) in plan.items():
        raw = RAW / (name + ".mp3")
        if raw.exists() and "--again" not in sys.argv:
            print("SOUND: %s kept (already generated: %s)" % (name, raw))
        else:
            try:
                raw.write_bytes(ask(key, prompt, seconds))
            except urllib.error.HTTPError as error:
                detail = error.read().decode("utf-8", "replace")
                if error.code in (401, 402, 429) and any(word in detail.lower()
                                                         for word in OUT_OF_CREDITS):
                    print("SOUND: stopped at %s: the account's credits are spent (%d)" % (
                        name, error.code))
                    return
                raise
        target = pathlib.Path(path)
        target.parent.mkdir(parents=True, exist_ok=True)
        finish(raw, target, loop, longest, name in STEADY)
        print("SOUND: %s -> %s (as generated: %s)" % (name, path, raw))


if __name__ == "__main__":
    main()
