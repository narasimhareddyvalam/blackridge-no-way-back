"""Synthesises the places' sounds (rework Plan E part 3; spec §9.4's "Life in it") into
game/features/audio/life/, as the shed's are made (source_assets/audio/shed/synthesize.py): mono,
22,050 Hz, 16 bit, provisional until the author chooses final audio (docs/AUDIO.md).

tin_roof_rain: rain on the lumber yard site office's corrugated iron roof, heard close by: brighter
    and denser knocks than the shed's steel deck, each ringing a little longer; looped.
canopy_rain: rain on the gas station's canopy deck heard from under it: a duller drumming, low
    knocks over a soft hiss, and the drip off its fascia; looped.
station_radio: the gas station shop's radio, a pop station: a brisker beat and brighter chords than
    the shed's, with a ticking hi-hat, through a small speaker; looped.
depot_radio: the depot dock's radio between songs: a talk show's voice (a buzzing voice in
    syllables and pauses through the speaker's narrow band) over a quiet bed of chords; looped.
reversing_beeper: a truck backing somewhere behind the depot: a tonal 1.2 kHz alarm, 0.5 s on and
    0.5 s off, six beeps; played in bursts by the game.
reefer_hum: a row of refrigerated containers running: their compressors' 60 Hz hum and harmonics,
    two units beating slowly against each other, under the condenser fans' whoosh; looped.
foghorn: a ship's horn far out over the harbour: a low diaphone note that drops into its grunt at
    the end, about 4.5 s, dulled by the distance.

Loops cross-fade their last 0.25 s into their start, so they repeat without a click (the rain at
equal power, so its loudness doesn't dip at the join). The same
every run (seeded noise). Usage, from the repository root:
    python3 -I source_assets/audio/life/synthesize.py
"""

from array import array
from pathlib import Path
import math
import random
import wave

RATE = 22050
TAU = math.tau
FADE = 0.25
OUTPUT = Path(__file__).resolve().parents[3] / "game/features/audio/life"


def write(name, values):
    data = array("h", (round(max(-0.94, min(0.94, value)) * 32767) for value in values))
    with wave.open(str(OUTPUT / (name + ".wav")), "wb") as stream:
        stream.setnchannels(1)
        stream.setsampwidth(2)
        stream.setframerate(RATE)
        stream.writeframes(data.tobytes())


def render(name, seconds, sample, loop=False, power=False):
    """`power`: the loop's cross-fade keeps its loudness (equal power), for noise, whose start
    and continuation don't match; a linear one, for tones that do, would sag by 3 dB."""
    total = int(seconds * RATE)
    extra = int(FADE * RATE) if loop else 0
    values = [sample(i / RATE, i) for i in range(total + extra)]
    if loop:
        for i in range(extra):
            mix = i / extra
            into, out = (math.sqrt(mix), math.sqrt(1.0 - mix)) if power else (mix, 1.0 - mix)
            values[i] = values[i] * into + values[total + i] * out
        values = values[:total]
    write(name, values)


def band(seed, low, high):
    """Noise between two one-pole filters: a crude band-pass."""
    rng = random.Random(seed)
    a = 1.0 - math.exp(-TAU * high / RATE)
    b = 1.0 - math.exp(-TAU * low / RATE)
    state = [0.0, 0.0]

    def sample():
        state[0] += (rng.uniform(-1, 1) - state[0]) * a
        state[1] += (state[0] - state[1]) * b
        return state[0] - state[1]

    return sample


def knocks(seed, slots, chance, pitch, ring, length, loud):
    """Raindrops: each sample a drop may land (`chance`), a short knock at a drawn pitch that rings
    down at `ring` per second for `length` seconds."""
    rng = random.Random(seed)
    level = [0.0] * slots
    landed = [-1.0] * slots
    tone = [0.0] * slots

    def sample(t):
        if rng.random() < chance:
            slot = rng.randrange(slots)
            level[slot] = rng.uniform(*loud)
            landed[slot] = t
            tone[slot] = rng.uniform(*pitch)
        total = 0.0
        for slot in range(slots):
            since = t - landed[slot]
            if 0.0 <= since < length:
                total += level[slot] * math.exp(-since * ring) * math.sin(TAU * tone[slot] * since)
        return total

    return sample


TIN_DECK = band(401, 800, 9000)
TIN = knocks(402, 8, 0.12, (1800.0, 5200.0), 90.0, 0.05, (0.2, 0.6))


def tin_roof_rain(t, i):
    return 0.26 * TIN_DECK() + 0.45 * TIN(t)


CANOPY_HISS = band(403, 200, 3000)
CANOPY = knocks(404, 6, 0.10, (300.0, 1100.0), 200.0, 0.03, (0.2, 0.55))
DRIP = random.Random(405)
DRIP_AT = [0.2]
DRIP_PITCH = [900.0]


def canopy_rain(t, i):
    if t >= DRIP_AT[0] + 0.08 and DRIP.random() < 1.0 / (0.5 * RATE):
        DRIP_AT[0] = t
        DRIP_PITCH[0] = DRIP.uniform(700.0, 1100.0)
    since = t - DRIP_AT[0]
    drip = 0.0
    if 0.0 <= since < 0.08:
        drip = math.exp(-since * 60) * math.sin(TAU * DRIP_PITCH[0] * since * (1.0 + since * 4))
    return 0.3 * CANOPY_HISS() + 0.4 * CANOPY(t) + 0.25 * drip


STATION_SPEAKER = [0.0, 0.0]
STATION_CHORDS = [(261.6, 329.6, 392.0), (196.0, 246.9, 293.7), (220.0, 261.6, 329.6),
                  (174.6, 220.0, 261.6)]
STATION_BASS = [130.8, 98.0, 110.0, 87.3]
HAT = band(406, 4000, 9000)
# The loop's seam falls mid-beat, where the hi-hat has died away, never on a pluck, a bass note
# or a chord's change.
STATION_OFFSET = 0.33


def station_radio(t, i):
    t += STATION_OFFSET
    bar = int(t // 1.5) % len(STATION_CHORDS)
    beat = t % 0.375
    pluck = math.exp(-beat * 9)
    tone = sum(math.sin(TAU * f * t) for f in STATION_CHORDS[bar]) * 0.16 * (0.5 + 0.5 * pluck)
    tone += math.sin(TAU * STATION_BASS[bar] * t) * 0.28 * math.exp(-(t % 0.75) * 4)
    tick = t % 0.1875
    tone += HAT() * 0.35 * math.exp(-tick * 60)
    STATION_SPEAKER[0] += (tone - STATION_SPEAKER[0]) * 0.4
    STATION_SPEAKER[1] += (STATION_SPEAKER[0] - STATION_SPEAKER[1]) * 0.025
    return (STATION_SPEAKER[0] - STATION_SPEAKER[1]) * 0.8


TALK = random.Random(407)
WORDS = []
DEPOT_SPEAKER = [0.0, 0.0]
DEPOT_CHORDS = [(233.1, 293.7, 349.2), (207.7, 261.6, 311.1)]
VOICE_PHASE = [0.0]
# The bed's chords change mid-loop, never at its seam.
DEPOT_OFFSET = 2.5


def _talk_plan(seconds):
    """Syllables (start, length) in words with pauses between, over the loop's length; the last
    half second and the cross-fade after it stay silent, so the loop joins in a pause."""
    at = 0.3
    while at < seconds - 0.6:
        for _ in range(TALK.randint(2, 5)):
            length = TALK.uniform(0.12, 0.24)
            if at + length > seconds - 0.5:
                return
            WORDS.append((at, length, TALK.uniform(0.6, 1.0)))
            at += length + TALK.uniform(0.03, 0.08)
        at += TALK.uniform(0.15, 0.6)


def depot_radio(t, i):
    loud = 0.0
    for start, length, level in WORDS:
        since = t - start
        if 0.0 <= since < length:
            loud = level * math.sin(math.pi * since / length)
            break
    pitch = 118.0 + 14.0 * math.sin(TAU * 0.4 * t) + 6.0 * math.sin(TAU * 2.3 * t)
    VOICE_PHASE[0] = (VOICE_PHASE[0] + pitch / RATE) % 1.0
    voice = (VOICE_PHASE[0] * 2.0 - 1.0) * loud
    bed_t = t + DEPOT_OFFSET
    chord = DEPOT_CHORDS[int(bed_t // 5.0) % 2]
    bed = sum(math.sin(TAU * f * bed_t) for f in chord) * 0.04
    DEPOT_SPEAKER[0] += (0.5 * voice + bed - DEPOT_SPEAKER[0]) * 0.3
    DEPOT_SPEAKER[1] += (DEPOT_SPEAKER[0] - DEPOT_SPEAKER[1]) * 0.03
    return (DEPOT_SPEAKER[0] - DEPOT_SPEAKER[1]) * 0.9


def reversing_beeper(t, i):
    phase = t % 1.0
    if phase >= 0.5:
        return 0.0
    edge = min(1.0, phase / 0.01, (0.5 - phase) / 0.01)
    wave_ = math.sin(TAU * 1200 * t)
    return 0.32 * edge * (0.75 * wave_ + 0.25 * math.copysign(1.0, wave_))


FANS = band(408, 150, 2500)


def reefer_hum(t, i):
    unit_a = sum(math.sin(TAU * 60.0 * k * t) / k ** 1.4 for k in (1, 2, 3, 4))
    unit_b = sum(math.sin(TAU * 60.4 * k * t) / k ** 1.4 for k in (1, 2, 3))
    return 0.12 * unit_a + 0.09 * unit_b + 0.3 * FANS()


HORN_PHASE = [0.0]
HORN_AIR = [0.0, 0.0]


def foghorn(t, i):
    pitch = 120.0 if t < 3.0 else 120.0 - 25.0 * min(1.0, (t - 3.0) / 0.4)
    HORN_PHASE[0] = (HORN_PHASE[0] + pitch / RATE) % 1.0
    phase = HORN_PHASE[0]
    raw = sum(math.sin(TAU * k * phase) / k for k in range(1, 9))
    envelope = min(1.0, t / 0.3) * (1.0 if t < 3.4 else max(0.0, 1.0 - (t - 3.4) / 1.1))
    HORN_AIR[0] += (raw * envelope - HORN_AIR[0]) * 0.08
    HORN_AIR[1] += (HORN_AIR[0] - HORN_AIR[1]) * 0.08
    return 0.55 * HORN_AIR[1]


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    _talk_plan(10.0)
    render("tin_roof_rain", 8.0, tin_roof_rain, True, True)
    render("canopy_rain", 8.0, canopy_rain, True, True)
    render("station_radio", 12.0, station_radio, True)
    render("depot_radio", 10.0, depot_radio, True)
    render("reversing_beeper", 6.0, reversing_beeper)
    render("reefer_hum", 5.0, reefer_hum, True)
    render("foghorn", 4.5, foghorn)
    for path in sorted(OUTPUT.glob("*.wav")):
        print("Wrote", path.name)


if __name__ == "__main__":
    main()
