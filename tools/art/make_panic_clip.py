"""Writes Ethan's panic at the wheel after the hit: game/animations/ethan_panic.tres, an
AnimationLibrary holding 'Panic', 240 frames at 30 fps (8 s), LOOP_LINEAR, which driver.gd's
panic() plays while he sits at the wheel in bay 2, in the shot "frozen" (the author, 2026-12-20:
"make sure ethan face looks terrfied and like hes getting anxeity attack").

His model has no face that moves (Mixamo's "Ch33": no blend shapes, no face bones), so the attack
is in his body. It starts from his seated pose, the first frame of Shock
(game/animations/ethan_shock.tres: the last frame of Mixamo's "Entering Car" with the shock's hunch
over the wheel), every one of its tracks keyed (a bone left out would fall to its rest pose), and
turns his chest, neck, head, shoulders and hands over it, from this phase table (frames at 30 fps):
    still    0-12    frozen as the shot opens on him
    gasp     12-42   a sharp breath in: his shoulders snap up, his head jerks back
    breaths  42-240  fast, shallow breaths, each lifting his shoulders and upper chest
    dip      50-95   his head drops toward the wheel, his back curling over it
    shake    95-132  his head shakes "no", still bowed
    up       130-165 a second gasp brings his head up and back
    stare    165-225 a fixed stare out through the glass, breathing fast
    settle   225-240 back to the seated pose, so the loop joins
Through it his hands tremble on the wheel (driver.gd's IK holds his wrists to the rim; the clip
turns the hands at the wrists) and his shoulders shiver.

Sources:
- American Psychiatric Association, Diagnostic and Statistical Manual of Mental Disorders, Fifth
  Edition (DSM-5, 2013), the panic attack specifier: an abrupt surge of intense fear that peaks
  within minutes, with four or more of 13 symptoms, among them palpitations, a pounding heart or an
  accelerated heart rate; trembling or shaking; sensations of shortness of breath or smothering;
  feelings of choking; chest pain or discomfort; fear of losing control; fear of dying. The clip
  shows those a body shows: short breath, trembling, and fear in his head's moves.
- ANZCOR Guideline 9.2.8, First Aid Management of Rapid Breathing (including Panic Attack), March
  2023: an adult breathes 10 to 15 times a minute at rest, and over 30 is significantly elevated
  (its Table 1); a panic attack's signs include rapid breathing and difficulty breathing, an
  increased heart rate and chest pain (its section 3.3).
- R. C. Freire and A. E. Nardi, "Panic disorder and the respiratory system: clinical subtype and
  challenge tests", Brazilian Journal of Psychiatry 34 (suppl. 1), 2012,
  doi:10.1590/S1516-44462012000500004: hyperventilating at 30 breaths a minute for 4 minutes brings
  on panic-like symptoms in many people with panic disorder.
- K. P. Bhatia et al., "Consensus Statement on the classification of tremors", Movement Disorders
  33(1), 2018: physiological tremor is not visible unless something enhances it, anxiety among
  the causes.

Claude Code's choices, which the sources don't give:
- the rate: about 60 breaths a minute (each breath 28 to 31 frames, 0.93 to 1.03 s; the last cut
  to 23 to close the loop), twice the guideline's "significantly elevated" and shallow, so it reads
  in a seven-second shot; a breath in takes a third of each breath, out the rest;
- the breaths' size: his shoulders lift 4.5 degrees with each (a gasp half as much again) over 2
  degrees of held tension; his upper chest opens 2 degrees and his lower back 1;
- the head: its dip (22 degrees of neck and head, with 3 of back), its shake (about two a second,
  9 degrees each way at first), its gasps (4 degrees back), and its small nod with each breath;
- the tremble: his hands turn at the wrists 2.5 degrees about his left-right axis and 1.5 about his
  up axis, 7.5 times a second (four frames a cycle, the fastest 30 fps keys can carry), under a
  slower sway, and his shoulders shiver half a degree.

Each turn is about Ethan's own axes, read from the seated pose as make_ethan_shock.gd reads them:
left-right from hip to hip (bends, forward and down positive), forward from his hips to his knees
(the shoulders' lift, up positive) and up (turns, to his left positive), each carried into the
bone's parent's space through the rig's joints (ethan.glb). Run from the repository root:
    python3 -I tools/art/make_panic_clip.py
"""

import json
import math
import pathlib
import re
import struct

FPS = 30
FRAMES = 240
RIG = pathlib.Path("game/features/characters/ethan/ethan.glb")
SEATED = pathlib.Path("game/animations/ethan_shock.tres")
TARGET = pathlib.Path("game/animations/ethan_panic.tres")
SKELETON = "Armature/Skeleton3D:"

## Each breath: its first frame, its length in frames, its size (1 a breath, more a gasp) and how
## far his head tips with it at its fullest (degrees, forward positive: a breath's small nod
## against his chest's rise, a gasp's jerk back).
BREATHS = [(12, 30, 1.6, -4.0), (42, 29, 1.0, 1.5), (71, 31, 0.95, 1.5), (102, 28, 1.05, 1.5),
           (130, 28, 1.5, -4.0), (158, 30, 1.0, 1.5), (188, 29, 1.05, 1.5), (217, 23, 0.9, 1.5)]
INHALE = 0.33
LIFT = 4.5
CHEST = {"mixamorig_Spine1": -1.0, "mixamorig_Spine2": -2.0}
NOD = {"mixamorig_Neck": 0.5, "mixamorig_Head": 1.0}
## Slow layers, (frame, degrees) keys eased between: the shoulders' held tension; his back curling
## over the wheel (each spine bone's share of it); the neck's and head's bends; the head's turns
## (the neck turning NECK_TURN of them).
TENSION = [(0, 0.0), (12, 0.0), (24, 2.0), (225, 2.0), (240, 0.0)]
CURL = [(0, 0.0), (50, 0.0), (85, 3.0), (130, 2.0), (160, 0.0), (240, 0.0)]
CURL_SHARE = {"mixamorig_Spine1": 0.8, "mixamorig_Spine2": 1.0}
BEND = {
    "mixamorig_Neck": [(0, 0.0), (12, 0.0), (50, 0.0), (80, 8.0), (95, 8.0), (130, 5.0),
                       (150, -2.0), (165, -1.0), (225, 0.0), (240, 0.0)],
    "mixamorig_Head": [(0, 0.0), (12, 0.0), (50, 0.0), (80, 14.0), (95, 13.0), (130, 9.0),
                       (150, -4.0), (165, -2.0), (225, -1.0), (240, 0.0)],
}
HEAD_TURN = [(0, 0.0), (95, 0.0), (99, 9.0), (106, -9.0), (113, 8.0), (120, -7.0), (126, 4.0),
             (132, 0.0), (170, 0.0), (195, 5.0), (222, 3.0), (240, 0.0)]
NECK_TURN = 0.45
## The tremble's strength over the clip (0 to 1); the hands' turns at the wrists (degrees, about
## his left-right axis and about his up axis) over CYCLE frames; each hand's slower sway (degrees,
## cycles a second, phase) and its frames of lag; the shoulders' shiver (degrees).
TREMBLE = [(0, 0.0), (12, 0.0), (22, 1.0), (225, 1.0), (240, 0.0)]
WRIST = (2.5, 1.5)
CYCLE = 4
SWAY = {"mixamorig_LeftHand": (0.8, 3.1, 1.3, 0), "mixamorig_RightHand": (0.8, 2.7, 0.4, 1)}
SHIVER = 0.5
SHOULDERS = {"mixamorig_LeftShoulder": 1.0, "mixamorig_RightShoulder": -1.0}
MOVED = set(CHEST) | set(BEND) | set(SWAY) | set(SHOULDERS)


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz)


def qconj(q):
    return (-q[0], -q[1], -q[2], q[3])


def qnorm(q):
    size = math.sqrt(sum(c * c for c in q))
    return tuple(c / size for c in q)


def qrot(q, v):
    return qmul(qmul(q, (v[0], v[1], v[2], 0.0)), qconj(q))[:3]


def qaxis(axis, degrees):
    half = math.radians(degrees) / 2.0
    return (axis[0] * math.sin(half), axis[1] * math.sin(half), axis[2] * math.sin(half),
            math.cos(half))


def add(a, b, s=1.0):
    return tuple(x + y * s for x, y in zip(a, b))


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def unit(v):
    size = math.sqrt(dot(v, v))
    return tuple(c / size for c in v)


def eased(keys, frame):
    """The value at `frame` between (frame, value) keys, eased in and out of each."""
    for (f0, v0), (f1, v1) in zip(keys, keys[1:]):
        if f0 <= frame <= f1:
            u = (frame - f0) / (f1 - f0)
            return v0 + (v1 - v0) * u * u * (3.0 - 2.0 * u)
    return keys[-1][1]


def breath(frame):
    """(size, head tip, fullness 0 to 1) of the breath at `frame`: in fast, out slower."""
    for start, length, size, tip in BREATHS:
        if start <= frame < start + length:
            u = (frame - start) / length
            if u < INHALE:
                return size, tip, math.sin(math.pi / 2.0 * u / INHALE)
            return size, tip, 0.5 * (1.0 + math.cos(math.pi * (u - INHALE) / (1.0 - INHALE)))
    return 0.0, 0.0, 0.0


def turns(bone, frame):
    """(bend, turn, lift) in degrees for `bone` at `frame`."""
    size, tip, full = breath(frame)
    tremble = eased(TREMBLE, frame)
    bend = turn = lift = 0.0
    if bone in CHEST:
        bend = eased(CURL, frame) * CURL_SHARE[bone] + CHEST[bone] * size * full
    if bone in BEND:
        bend = eased(BEND[bone], frame) + NOD[bone] * tip * full
        turn = eased(HEAD_TURN, frame) * (NECK_TURN if bone == "mixamorig_Neck" else 1.0)
    if bone in SHOULDERS:
        lift = (eased(TENSION, frame) + LIFT * size * full + SHIVER * tremble
                * math.sin(2.0 * math.pi * frame / CYCLE + 0.7)) * SHOULDERS[bone]
    if bone in SWAY:
        sway, rate, phase, lag = SWAY[bone]
        cycle = 2.0 * math.pi * (frame + lag) / CYCLE
        bend = tremble * (WRIST[0] * math.sin(cycle)
                          + sway * math.sin(2.0 * math.pi * frame * rate / FPS + phase))
        turn = tremble * WRIST[1] * math.sin(cycle + math.pi / 2.0)
    return bend, turn, lift


def read_rig():
    """Each joint's parent joint (None for the root), by Godot's bone name."""
    data = RIG.read_bytes()
    length, _kind = struct.unpack("<II", data[12:20])
    gltf = json.loads(data[20:20 + length])
    nodes = gltf["nodes"]
    joints = set(gltf["skins"][0]["joints"])
    name = {index: nodes[index]["name"].replace(":", "_").replace("/", "_") for index in joints}
    parents = {name[index]: None for index in joints}
    for index in joints:
        for child in nodes[index].get("children", []):
            if child in joints:
                parents[name[child]] = name[index]
    return parents


def read_seated():
    """The seated pose's tracks in order: (kind, bone, first value, the track's own lines)."""
    fields = {}
    for line in SEATED.read_text().splitlines():
        found = re.match(r"tracks/(\d+)/(\w+) = (.*)$", line)
        if found:
            fields.setdefault(int(found.group(1)), {})[found.group(2)] = found.group(3)
    tracks = []
    for index in sorted(fields):
        track = fields[index]
        kind = track["type"].strip('"')
        bone = re.match(r'NodePath\("([^"]+)"\)', track["path"]).group(1).split(":")[1]
        numbers = [float(n) for n in re.search(r"\((.*)\)", track["keys"]).group(1).split(",")]
        width = 6 if kind == "rotation_3d" else 5
        assert numbers[0] == 0.0 and len(numbers) % width == 0, bone
        tracks.append((kind, bone, tuple(numbers[2:width])))
    return tracks


def global_pose(parents, local_rotation, local_position, bones):
    """The rotation and position in the skeleton's space, in the seated pose, of each of `bones`
    and every bone above it."""
    rotation, position = {}, {}

    def solve(bone):
        if bone in rotation:
            return
        parent = parents[bone]
        here = local_position.get(bone)
        if parent is None:
            rotation[bone] = local_rotation[bone]
            position[bone] = here
            return
        solve(parent)
        rotation[bone] = qnorm(qmul(rotation[parent], local_rotation[bone]))
        position[bone] = None if here is None or position[parent] is None \
            else add(position[parent], qrot(rotation[parent], here))

    for bone in bones:
        solve(bone)
    return rotation, position


def floats(values):
    return ", ".join("%.9g" % value for value in values)


def track(index, kind, bone, keys):
    return (f'tracks/{index}/type = "{kind}"\ntracks/{index}/imported = false\n'
            f'tracks/{index}/enabled = true\n'
            f'tracks/{index}/path = NodePath("{SKELETON}{bone}")\n'
            f'tracks/{index}/interp = 1\ntracks/{index}/loop_wrap = true\n'
            f'tracks/{index}/keys = PackedFloat32Array({keys})\n')


def main():
    parents = read_rig()
    seated = read_seated()
    local_rotation = {bone: value for kind, bone, value in seated if kind == "rotation_3d"}
    local_position = {bone: value for kind, bone, value in seated if kind == "position_3d"}
    placed = ["mixamorig_Hips", "mixamorig_LeftUpLeg", "mixamorig_RightUpLeg", "mixamorig_LeftLeg",
              "mixamorig_RightLeg"]
    for bone in placed + sorted(MOVED):
        chain = bone
        while chain is not None:
            assert chain in local_rotation, f"{chain} has no rotation track"
            assert bone not in placed or chain in local_position, f"{chain} has no position track"
            chain = parents[chain]
    rotation, position = global_pose(parents, local_rotation, local_position,
                                     placed + sorted(MOVED))
    lateral = unit(add(position["mixamorig_LeftUpLeg"], position["mixamorig_RightUpLeg"], -1.0))
    knees = tuple(0.5 * c for c in add(position["mixamorig_LeftLeg"],
                                       position["mixamorig_RightLeg"]))
    forward = add(knees, position["mixamorig_Hips"], -1.0)
    forward = unit(add(forward, lateral, -dot(forward, lateral)))
    up = unit(cross(forward, lateral))
    body = []
    length = FRAMES / FPS
    for index, (kind, bone, value) in enumerate(seated):
        if kind == "rotation_3d" and bone in MOVED:
            inverse = qconj(rotation[parents[bone]])
            axes = [qrot(inverse, axis) for axis in (lateral, up, forward)]
            keys = []
            for frame in range(FRAMES + 1):
                turn = (0.0, 0.0, 0.0, 1.0)
                for axis, degrees in zip(axes, turns(bone, frame)):
                    if degrees != 0.0:
                        turn = qmul(qaxis(unit(axis), degrees), turn)
                keys.append(floats((frame / FPS, 1.0) + qnorm(qmul(turn, value))))
            body.append(track(index, kind, bone, ", ".join(keys)))
        else:
            body.append(track(index, kind, bone, ", ".join(
                floats((time, 1.0) + value) for time in (0.0, length))))
    text = ('[gd_resource type="AnimationLibrary" format=3]\n\n'
            '[sub_resource type="Animation" id="Animation_panic"]\n'
            'resource_name = "Panic"\n'
            f'length = {length:.9g}\n'
            'loop_mode = 1\n'
            'step = 0.0333333\n'
            + "".join(body)
            + '\n[resource]\n_data = {\n&"Panic": SubResource("Animation_panic")\n}\n')
    TARGET.write_text(text)
    print(f"{TARGET}: 'Panic', {FRAMES + 1} frames at {FPS} fps, {len(seated)} tracks "
          f"({len(MOVED)} moving: {', '.join(sorted(MOVED))}); {len(BREATHS)} breaths")


if __name__ == "__main__":
    main()
