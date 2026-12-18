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


CLIPS = {
    "game/animations/windsock_fly.tres": (windsock_fly, "'fly', 6 s, 5 tracks"),
}


def main():
    for target, (write, summary) in CLIPS.items():
        path = pathlib.Path(target)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(write())
        print(f"{target}: {summary}")


if __name__ == "__main__":
    main()
