"""Write the clips of the props made for the harbour flats (2026-12-18; the author: "small
animations, props, lets do ourselves few things"; docs/superpowers/specs/2026-12-18-made-props-design.md):

- game/animations/windsock_fly.tres: an AnimationLibrary holding "fly", 6 s, looping. The windsock
  (tools/art/build_harbour_props.py) out straight in the storm's wind, as the FAA's Pilot's
  Handbook has a wind cone in strong gusty wind: it "extends out straighter in strong winds and
  tends to move back and forth when the wind is gusting". Its swivel swings with the gusts (5
  degrees on a 6 s gust and 2 on a 3 s one) and bobs a degree; the framed three-eighths of the sock
  (WindsockSock1) holds; down the four free segments a wave runs to the tail at 1.5 Hz, each
  turning a little more than the one before (1.5 to 6 degrees side to side, 0.75 to 2.25 up and
  down, each 0.9 rad behind the one ahead), so the tail flutters; each free segment droops half a
  degree.
- game/animations/channel_buoy_ride.tres: "ride", 8 s, looping. The channel buoy
  (build_harbour_props.py) on the harbour's chop, under its empty "BuoyBody": it heaves 0.1 m on a
  4 s swell and 0.04 m on an 8/3 s one, rolls 3.5 degrees a quarter period behind the heave (as a
  small buoy follows the waves' slope), pitches 2.5 degrees on the shorter swell and swings 4
  degrees on its mooring each 8 s. Its light shows "Fl G 4s" as Bowditch gives it, "0.4 second
  period of light followed by a 3.6 second eclipse": the lit lens (BuoyLensLit) and the lamp
  harbour_flats.gd hangs at the focal height (BuoyLamp) switch on at 0 and 4 s and off 0.4 s
  later, discrete, an LED's crisp flash. The source gives no periods for the motion; they are
  Claude Code's, sized for a sheltered harbour.

Every motion is a sum of sines whose periods divide the clip's length, so the loop closes on itself.
Keys every 1/15 s, cubic. The tracks key `rotation` on the model's own nodes, relative to the
AnimationPlayer's parent, the model's root (airfield.gd adds the player under it). Run from the
repository root:
    python3 -I tools/art/make_harbour_clips.py
"""

import math
import pathlib

STEP = 1.0 / 15.0
CUBIC = 2
CONTINUOUS = 0
NEAREST = 0
DISCRETE = 1


def vec(v):
    return "Vector3(%s)" % ", ".join("%.6g" % x for x in v)


def track(index, path, times, values, interp, update):
    """One value track in the .tres text form Godot writes."""
    return (f'tracks/{index}/type = "value"\ntracks/{index}/imported = false\n'
            f'tracks/{index}/enabled = true\ntracks/{index}/path = NodePath("{path}")\n'
            f'tracks/{index}/interp = {interp}\ntracks/{index}/loop_wrap = true\n'
            f'tracks/{index}/keys = {{\n"times": PackedFloat32Array('
            + ", ".join("%.6g" % t for t in times) + '),\n"transitions": PackedFloat32Array('
            + ", ".join("1" for _ in times) + f'),\n"update": {update},\n"values": ['
            + ", ".join(values) + ']\n}\n')


def sampled(index, path, length, motion):
    """A track keying `motion(t)` (a 3-tuple) every STEP from 0 to just before `length`."""
    times = [i * STEP for i in range(round(length / STEP))]
    return track(index, path, times, [vec(motion(t)) for t in times], CUBIC, CONTINUOUS)


def library(name, length, tracks):
    return ('[gd_resource type="AnimationLibrary" load_steps=2 format=3]\n\n'
            f'[sub_resource type="Animation" id="Animation_{name}"]\n'
            f'resource_name = "{name}"\nlength = {length:.6g}\nloop_mode = 1\n'
            f'step = {STEP:.6g}\n' + "".join(tracks)
            + f'\n[resource]\n_data = {{\n&"{name}": SubResource("Animation_{name}")\n}}\n')


def deg(d):
    return math.radians(d)


FLY = 6.0
SWING = (5.0, 2.0)
BOB = 1.0
FLUTTER = (1.5, 3.0, 4.5, 6.0)
LIFT = (0.75, 1.25, 1.75, 2.25)
LAG = 0.9
DROOP = -0.5


def windsock_fly():
    w = 2.0 * math.pi / FLY
    tracks = [sampled(0, "WindsockSwivel:rotation", FLY, lambda t: (
        0.0, deg(SWING[0]) * math.sin(w * t) + deg(SWING[1]) * math.sin(2.0 * w * t + 0.9),
        deg(BOB) * math.sin(3.0 * w * t + 0.4)))]
    path = "WindsockSwivel/WindsockSock1"
    for k in range(1, 5):
        path += "/WindsockSock%d" % (k + 1)
        side, lift = deg(FLUTTER[k - 1]), deg(LIFT[k - 1])
        tracks.append(sampled(k, path + ":rotation", FLY, lambda t, k=k, side=side, lift=lift: (
            0.0, side * math.sin(9.0 * w * t - LAG * k),
            deg(DROOP) + lift * math.sin(9.0 * w * t - LAG * k + 1.3))))
    return library("fly", FLY, tracks)


RIDE = 8.0
HEAVE = (0.10, 0.04)
ROLL = 3.5
PITCH = 2.5
SWING_ON_MOORING = 4.0
FLASH = ((0.0, True), (0.4, False), (4.0, True), (4.4, False))
LAMP_ON = 2.0


def buoy_ride():
    w = 2.0 * math.pi / RIDE
    lens = track(2, "BuoyBody/BuoyLensLit:visible", [t for t, _ in FLASH],
                 ["true" if on else "false" for _, on in FLASH], NEAREST, DISCRETE)
    lamp = track(3, "BuoyBody/BuoyLamp:light_energy", [t for t, _ in FLASH],
                 ["%.6g" % (LAMP_ON if on else 0.0) for _, on in FLASH], NEAREST, DISCRETE)
    return library("ride", RIDE, [
        sampled(0, "BuoyBody:position", RIDE, lambda t: (
            0.0, HEAVE[0] * math.sin(2.0 * w * t) + HEAVE[1] * math.sin(3.0 * w * t + 1.1), 0.0)),
        sampled(1, "BuoyBody:rotation", RIDE, lambda t: (
            deg(ROLL) * math.sin(2.0 * w * t + math.pi / 2.0),
            deg(SWING_ON_MOORING) * math.sin(w * t),
            deg(PITCH) * math.sin(3.0 * w * t + 2.0))),
        lens, lamp])


CLIPS = {
    "game/animations/windsock_fly.tres": (windsock_fly, "'fly', 6 s, 5 tracks"),
    "game/animations/channel_buoy_ride.tres": (buoy_ride, "'ride', 8 s, 4 tracks"),
}


def main():
    for target, (write, summary) in CLIPS.items():
        path = pathlib.Path(target)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(write())
        print(f"{target}: {summary}")


if __name__ == "__main__":
    main()
