"""Build the props made for the harbour flats, in Blender (2026-12-18; the author: "i feel like we just
add few more animations, props ourselves in the game ... lets do ourselves few things and add them";
docs/superpowers/specs/2026-12-18-made-props-design.md). Made for this game by Claude Code; nothing
in it is downloaded.

- windsock/windsock.glb: the airfield's wind cone, an FAA L-807 size 2, after Advisory Circular
  150/5345-27F (https://www.faa.gov/documentLibrary/media/Advisory_Circular/150-5345-27F-Wind-Cone.pdf):
  "Twelve feet ... in length and 36 inches ... in throat diameter", plain orange with no markings
  (sec. 3.2.3), "rigid position for three-eighths of its length" (sec. 3.3), fully out at 15 knots,
  its mast 16 ft to the frame's bearing (Fig. 5-2), the red obstruction light "at the highest
  point" (sec. 3.7). The frame's three rings, 36, 31.5 and 27 in, are ADB's L-807
  (https://www.manualslib.com/manual/3283699/Adb-L-807.html?page=56), evenly spaced over the rigid
  part (their spacing is not published); the 18 in tail is a 12 ft cotton cone's
  (https://www.aircraftspruce.ca/catalog/pspages/cottonduckwindcones.php); four floodlights 90
  degrees apart above the cone are the 1969 edition's drawing
  (https://rosap.ntl.bts.gov/view/dot/70627/dot_70627_DS1.pdf). A galvanised mast on a concrete
  pad, hinged low for lowering. The swivel ("WindsockSwivel", origin at the bearing) carries the
  yoke and the frame's rings and rods; the sock hangs from it in five segments chained from the
  throat ("WindsockSock1", the rigid three-eighths in the frame, under the swivel; the four free
  segments each under the one before, each origin at its front ring), so a clip turning the free
  ones makes the sock fly and its tail flutter while the framed part holds. The fabric is one
  surface seen from both sides.

- channel_buoy/channel_buoy.glb: the harbour's green channel buoy, a USCG 5x11 lighted buoy.
  The USCG's table (COMDTINST M16500.3A, as copied in a USCG Auxiliary workshop,
  https://www.uscga-district-7.org/pdf/navigation/D7NS%2030001%20%20%20%20%20%20NS%20Workshop%20ATON.pdf)
  gives a 5 ft (1.52 m) hull, 10 ft 8 5/8 in (3.27 m) overall without the lantern, a 3 ft 9 in
  (1.14 m) draft, the light 8 ft (2.44 m) above the water, 3,000 lb. Green for the left side
  coming in from sea, its number odd (33 CFR 62.43), white and reflective; its counterweight
  "completely below the water surface" and its LED lantern self-contained (Bowditch, ch. 7). The
  four-legged tower, its number panels, the radar reflector's corner plates, the lantern's solar
  block and bird spikes, and the black boot below the waterline are Claude Code's reading of
  such buoys; the sources give only the sizes. All of it hangs under one empty ("BuoyBody", at
  the waterline on the hull's axis), which its clip heaves and rolls; "BuoyLensLit" is the lens
  lit, shown only while it flashes.

- traffic_cone/traffic_cone.glb: a traffic cone for night work, as the MUTCD (11th edition, sec.
  6K.03, read in Indiana's adoption, https://www.in.gov/dA/b44cff10b1/IMUTCD-Part-6-11th-ed.pdf)
  has it: 28 in (0.711 m) high, predominantly orange, with "a 6-inch wide white band located 3 to
  4 inches from the top of the cone and an additional 4-inch wide white band located
  approximately 2 inches below" (here 3.5 in). Its body fluorescent orange PVC on a black base
  13.875 in (0.352 m) square, its top's opening 1.25 in, as JBC's 28 in cone
  (https://zips.com/files/attachments/attachment_2108.pdf). One mesh ("TrafficCone"), its bands
  built into the body as rings of their own material, so none floats over the orange.

Units are metres; z is up here (glTF's y in Godot), x stays x. The windsock's sock flies toward +x
and its origin is on the ground at the mast's foot; the buoy's origin is at its waterline; the
cone's is on the ground under its middle.

Run from the repository root (writes game/features/environments/harbour_flats/art/<prop>/; with
names after "--", only those props):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/build_harbour_props.py [-- windsock channel_buoy traffic_cone]
"""

import math
import pathlib
import sys

import bmesh
import bpy
from mathutils import Vector

ART = pathlib.Path("game/features/environments/harbour_flats/art")

# The windsock: the sock's length and tail (diameter); the frame's rings (distance from the throat,
# diameter) over its rigid three-eighths; the free segments after it; the bearing's height, the
# throat ring's centre out from the mast's axis; the mast pipe, the pad, the hinge's height.
SOCK = 3.66
TAIL = 0.457
RIGID = SOCK * 3.0 / 8.0
RINGS = ((0.0, 0.914), (RIGID / 2.0, 0.800), (RIGID, 0.686))
FREE = 4
SWIVEL_UP = 4.88
THROAT_OUT = 0.6
MAST = 0.114
PAD = 0.6
HINGE = 1.8
OVERLAP = 0.02
# The buoy: its hull, its freeboard and draft, the tower's top above the water (overall less the
# draft), the light's focal height, the tower's half-width at the deck and at the top.
HULL = 1.52
FREEBOARD = 0.35
DRAFT = 1.14
TOWER_TOP = 3.27 - DRAFT
FOCAL = 2.44
TOWER_FOOT = 0.42
TOWER_HEAD = 0.14
# The cone: its height, its base's side and thickness, the body's radius at the base and at the top,
# the top's opening; its two white bands as (top, bottom) heights.
INCH = 0.0254
CONE_TALL = 28.0 * INCH
CONE_BASE = 13.875 * INCH
BASE_THICK = 0.03
BODY_FOOT = 0.137
BODY_TOP = 0.029
OPENING = 1.25 * INCH / 2.0
BANDS = ((CONE_TALL - 3.5 * INCH, CONE_TALL - 9.5 * INCH),
         (CONE_TALL - 11.5 * INCH, CONE_TALL - 15.5 * INCH))


def linear(colour):
    """An sRGB colour (0-1) in the linear values Blender's shader inputs take."""
    return tuple(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in colour)


def material(name, srgb, rough=0.6, metallic=0.0, glow=None, strength=0.0):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*linear(srgb), 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metallic
    if glow is not None:
        bsdf.inputs["Emission Color"].default_value = (*linear(glow), 1.0)
        bsdf.inputs["Emission Strength"].default_value = strength
    return mat


def basis(axis):
    """Two unit vectors square to `axis` and to each other, the first of them `u`."""
    axis = Vector(axis).normalized()
    ref = Vector((0.0, 0.0, 1.0)) if abs(axis.z) < 0.9 else Vector((1.0, 0.0, 0.0))
    u = ref.cross(axis).normalized()
    return u, axis.cross(u)


class Mesh:
    """One object built from rings, tubes and boxes, with a material per face."""

    def __init__(self, name):
        self.name = name
        self.bm = bmesh.new()
        self.materials = []

    def slot(self, mat):
        if mat not in self.materials:
            self.materials.append(mat)
        return self.materials.index(mat)

    def face(self, verts, mat, smooth=False):
        face = self.bm.faces.new(verts)
        face.material_index = self.slot(mat)
        face.smooth = smooth
        return face

    def ring(self, centre, radius, sides, axis):
        u, v = basis(axis)
        centre = Vector(centre)
        return [self.bm.verts.new(centre + (u * math.cos(a) + v * math.sin(a)) * radius)
                for a in (2.0 * math.pi * i / sides for i in range(sides))]

    def tube(self, a, b, ra, rb, mat, sides=16, caps=(False, False), smooth=True):
        """A frustum from centre `a` (radius ra) to centre `b` (radius rb)."""
        axis = Vector(b) - Vector(a)
        lower = self.ring(a, ra, sides, axis)
        upper = self.ring(b, rb, sides, axis)
        for i in range(sides):
            j = (i + 1) % sides
            self.face([lower[i], lower[j], upper[j], upper[i]], mat, smooth)
        if caps[0]:
            self.face(list(reversed(lower)), mat)
        if caps[1]:
            self.face(upper, mat)
        return lower, upper

    def rod(self, a, b, radius, mat, sides=8):
        self.tube(a, b, radius, radius, mat, sides, (True, True))

    def torus(self, centre, axis, radius, thick, mat, around=32, sides=8):
        """A ring of round section `thick` (radius) whose middle runs `radius` round `centre`."""
        u, v = basis(axis)
        axis = Vector(axis).normalized()
        centre = Vector(centre)
        loops = []
        for i in range(around):
            b = 2.0 * math.pi * i / around
            out = u * math.cos(b) + v * math.sin(b)
            middle = centre + out * radius
            loops.append([self.bm.verts.new(middle + (out * math.cos(c) + axis * math.sin(c))
                                            * thick)
                          for c in (2.0 * math.pi * k / sides for k in range(sides))])
        for i in range(around):
            j = (i + 1) % around
            for k in range(sides):
                m = (k + 1) % sides
                self.face([loops[i][k], loops[j][k], loops[j][m], loops[i][m]], mat, True)

    def box(self, lo, hi, mat):
        x0, y0, z0 = lo
        x1, y1, z1 = hi
        v = [self.bm.verts.new(p) for p in ((x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
                                             (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))]
        for quad in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6),
                     (3, 0, 4, 7)):
            self.face([v[i] for i in quad], mat)

    def finish(self, collection, parent=None, at=(0.0, 0.0, 0.0)):
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        for mat in self.materials:
            mesh.materials.append(mat)
        obj = bpy.data.objects.new(self.name, mesh)
        collection.objects.link(obj)
        obj.parent = parent
        obj.location = at
        return obj


def sock_radius(x):
    """The sock's radius `x` metres back from the throat: through the frame's rings, then straight
    to the tail."""
    points = list(RINGS) + [(SOCK, TAIL)]
    for (x0, d0), (x1, d1) in zip(points, points[1:]):
        if x <= x1:
            return (d0 + (d1 - d0) * (x - x0) / (x1 - x0)) / 2.0
    return TAIL / 2.0


def windsock(collection):
    fabric = material("WindsockFabric", (0.93, 0.33, 0.06), 0.85)
    steel = material("WindsockSteel", (0.62, 0.63, 0.64), 0.45, 0.8)
    concrete = material("WindsockConcrete", (0.55, 0.55, 0.53), 0.9)
    housing = material("WindsockHousing", (0.12, 0.12, 0.13), 0.5, 0.3)
    lamp = material("WindsockLamp", (0.9, 0.88, 0.8), 0.2, glow=(1.0, 0.92, 0.8), strength=6.0)
    red = material("WindsockObstruction", (0.5, 0.03, 0.02), 0.25, glow=(1.0, 0.06, 0.02),
                   strength=8.0)

    mast = Mesh("WindsockMast")
    mast.box((-PAD / 2.0, -PAD / 2.0, -0.3), (PAD / 2.0, PAD / 2.0, 0.15), concrete)
    mast.box((-0.2, -0.2, 0.15), (0.2, 0.2, 0.175), steel)
    for x in (-0.15, 0.15):
        for y in (-0.15, 0.15):
            mast.tube((x, y, 0.175), (x, y, 0.215), 0.014, 0.014, steel, 6, (False, True))
    mast.tube((0.0, 0.0, 0.175), (0.0, 0.0, SWIVEL_UP - 0.15), MAST / 2.0, MAST / 2.0, steel, 16)
    mast.tube((0.0, 0.0, HINGE - 0.06), (0.0, 0.0, HINGE + 0.06), 0.1, 0.1, steel, 16,
              (True, True))
    mast.box((-0.025, -0.13, HINGE - 0.03), (0.025, 0.13, HINGE + 0.03), steel)
    mast.tube((0.0, 0.0, SWIVEL_UP - 0.15), (0.0, 0.0, SWIVEL_UP + 0.1), 0.085, 0.085, steel, 16,
              (True, True))
    mast.finish(collection)

    lights = Mesh("WindsockLights")
    lights.tube((0.0, 0.0, SWIVEL_UP + 0.1), (0.0, 0.0, SWIVEL_UP + 1.2), 0.03, 0.03, steel, 10)
    for quarter in range(4):
        a = math.radians(45.0 + 90.0 * quarter)
        tip = Vector((math.cos(a) * 0.55, math.sin(a) * 0.55, SWIVEL_UP + 0.9))
        lights.rod((0.0, 0.0, SWIVEL_UP + 0.9), tip, 0.015, steel)
        aim = Vector((-math.cos(a) * 0.35 + 1.0, -math.sin(a) * 0.35, -1.0)).normalized()
        lights.tube(tip, tip + aim * 0.12, 0.07, 0.08, housing, 12, (True, False))
        lights.tube(tip + aim * 0.12, tip + aim * 0.125, 0.08, 0.08, lamp, 12, (False, True))
    lights.tube((0.0, 0.0, SWIVEL_UP + 1.2), (0.0, 0.0, SWIVEL_UP + 1.26), 0.05, 0.05, housing,
                12, (True, True))
    lights.tube((0.0, 0.0, SWIVEL_UP + 1.26), (0.0, 0.0, SWIVEL_UP + 1.4), 0.055, 0.035, red, 12,
                (False, True))
    lights.finish(collection)

    swivel = Mesh("WindsockSwivel")
    swivel.tube((0.0, 0.0, -0.06), (0.0, 0.0, 0.06), 0.1, 0.1, steel, 16, (True, True))
    throat = RINGS[0][1] / 2.0
    swivel.rod((0.06, 0.0, 0.04), (THROAT_OUT, 0.0, throat), 0.016, steel)
    swivel.rod((0.06, 0.0, -0.04), (THROAT_OUT, 0.0, -throat), 0.016, steel)
    for x, diameter in RINGS:
        swivel.torus((THROAT_OUT + x, 0.0, 0.0), (1.0, 0.0, 0.0), diameter / 2.0,
                     0.014 if x == 0.0 else 0.01, steel)
    for angle in (0.0, 90.0, 180.0, 270.0):
        a = math.radians(angle)
        d = Vector((0.0, math.cos(a), math.sin(a)))
        for (x0, d0), (x1, d1) in zip(RINGS, RINGS[1:]):
            swivel.rod(Vector((THROAT_OUT + x0, 0.0, 0.0)) + d * d0 / 2.0,
                       Vector((THROAT_OUT + x1, 0.0, 0.0)) + d * d1 / 2.0, 0.008, steel, 6)
    parent = swivel.finish(collection, at=(0.0, 0.0, SWIVEL_UP))

    framed = Mesh("WindsockSock1")
    for (x0, d0), (x1, d1) in zip(RINGS, RINGS[1:]):
        framed.tube((x0, 0.0, 0.0), (x1 + OVERLAP, 0.0, 0.0), d0 / 2.0 - 0.004,
                    sock_radius(x1 + OVERLAP) - 0.004, fabric, 28)
    parent = framed.finish(collection, parent, (THROAT_OUT, 0.0, 0.0))
    step = (SOCK - RIGID) / FREE
    for index in range(FREE):
        segment = Mesh("WindsockSock%d" % (index + 2))
        start = RIGID + step * index
        reach = step + (OVERLAP if index < FREE - 1 else 0.0)
        segment.tube((0.0, 0.0, 0.0), (reach, 0.0, 0.0), sock_radius(start) - 0.004,
                     sock_radius(start + reach) - 0.004, fabric, 28)
        parent = segment.finish(collection, parent, (RIGID if index == 0 else step, 0.0, 0.0))


def figure_three(mesh, centre, out, across, mat):
    """A block figure "3" on a panel facing `out`, as white bars: `across` is the viewer's right
    (up x out), the upright on that side, the middle bar shorter and joined to it."""
    centre, out, across = Vector(centre), Vector(out), Vector(across)
    up = Vector((0.0, 0.0, 1.0))
    wide, high, stroke = 0.28, 0.45, 0.065

    def bar(middle, w, h):
        a = centre + across * middle[0] + up * middle[1]
        corners = [a + across * dx + up * dz for dx, dz in ((-w / 2, -h / 2), (w / 2, -h / 2),
                                                             (w / 2, h / 2), (-w / 2, h / 2))]
        face = [mesh.bm.verts.new(c + out * 0.006) for c in corners]
        mesh.face(face, mat)

    for z in (high / 2.0 - stroke / 2.0, -high / 2.0 + stroke / 2.0):
        bar((0.0, z), wide, stroke)
    bar((wide * 0.15, 0.0), wide * 0.7, stroke)
    bar((wide / 2.0 - stroke / 2.0, 0.0), stroke, high)


def buoy(collection):
    green = material("BuoyGreen", (0.06, 0.36, 0.17), 0.55)
    black = material("BuoyBlack", (0.04, 0.04, 0.045), 0.7)
    white = material("BuoyNumber", (0.95, 0.95, 0.93), 0.35)
    rubber = material("BuoyRubber", (0.03, 0.03, 0.03), 0.9)
    aluminium = material("BuoyAluminium", (0.7, 0.72, 0.74), 0.35, 0.8)
    solar = material("BuoySolar", (0.04, 0.05, 0.09), 0.2, 0.3)
    glass = material("BuoyGlass", (0.05, 0.25, 0.1), 0.1)
    light = material("BuoyLight", (0.2, 0.9, 0.4), 0.2, glow=(0.1, 1.0, 0.3), strength=6.0)

    body = bpy.data.objects.new("BuoyBody", None)
    collection.objects.link(body)
    r = HULL / 2.0
    hull = Mesh("BuoyHull")
    hull.tube((0.0, 0.0, -0.55), (0.0, 0.0, 0.0), r, r, black, 40)
    hull.tube((0.0, 0.0, 0.0), (0.0, 0.0, FREEBOARD), r, r, green, 40, (False, True))
    hull.tube((0.0, 0.0, -0.8), (0.0, 0.0, -0.55), 0.18, r, black, 40, (True, False))
    for quarter in range(3):
        a = math.radians(30.0 + 120.0 * quarter)
        x, y = math.cos(a) * 0.62, math.sin(a) * 0.62
        hull.box((x - 0.03, y - 0.01, FREEBOARD), (x + 0.03, y + 0.01, FREEBOARD + 0.07), green)
    hull.finish(collection, body)
    fender = Mesh("BuoyFender")
    fender.torus((0.0, 0.0, 0.16), (0.0, 0.0, 1.0), r + 0.005, 0.03, rubber, 48, 8)
    fender.finish(collection, body)
    weight = Mesh("BuoyCounterweight")
    weight.tube((0.0, 0.0, -1.1), (0.0, 0.0, -0.8), 0.1, 0.1, black, 16)
    weight.tube((0.0, 0.0, -DRAFT), (0.0, 0.0, -1.1), 0.18, 0.18, black, 24, (True, True))
    weight.finish(collection, body)

    tower = Mesh("BuoyTower")
    corners = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
    foot = [Vector((sx * TOWER_FOOT, sy * TOWER_FOOT, FREEBOARD)) for sx, sy in corners]
    head = [Vector((sx * TOWER_HEAD, sy * TOWER_HEAD, TOWER_TOP)) for sx, sy in corners]
    for a, b in zip(foot, head):
        tower.rod(a, b, 0.03, green)

    def leg(i, z):
        t = (z - FREEBOARD) / (TOWER_TOP - FREEBOARD)
        return foot[i].lerp(head[i], t)

    for z in (0.95, 1.7, TOWER_TOP - 0.02):
        for i in range(4):
            tower.rod(leg(i, z), leg((i + 1) % 4, z), 0.018, green)
    for i in range(4):
        tower.rod(leg(i, 0.95), leg((i + 1) % 4, 1.7), 0.012, green)
    tower.tube((0.0, 0.0, TOWER_TOP - 0.03), (0.0, 0.0, TOWER_TOP), 0.24, 0.24, green, 24,
               (True, True))
    numbers = Mesh("BuoyNumber")
    for out, across in (((1, 0, 0), (0, 1, 0)), ((-1, 0, 0), (0, -1, 0)), ((0, 1, 0), (-1, 0, 0)),
                        ((0, -1, 0), (1, 0, 0))):
        o, c = Vector(out), Vector(across)
        middle = o * 0.31 + Vector((0.0, 0.0, 1.32))
        panel = [middle + c * dx + Vector((0.0, 0.0, dz)) for dx, dz in
                 ((-0.26, -0.32), (0.26, -0.32), (0.26, 0.32), (-0.26, 0.32))]
        verts = [tower.bm.verts.new(p) for p in panel]
        back = [tower.bm.verts.new(p - o * 0.02) for p in panel]
        tower.face(verts, green)
        tower.face(list(reversed(back)), green)
        for k in range(4):
            m = (k + 1) % 4
            tower.face([back[k], back[m], verts[m], verts[k]], green)
        figure_three(numbers, middle, o, c, white)
    tower.finish(collection, body)
    numbers.finish(collection, body)

    reflector = Mesh("BuoyReflector")
    centre = Vector((0.0, 0.0, 1.98))
    half = 0.13
    for a, b in (((0, 1, 0), (0, 0, 1)), ((1, 0, 0), (0, 0, 1)), ((1, 0, 0), (0, 1, 0))):
        a, b = Vector(a), Vector(b)
        quad = [reflector.bm.verts.new(centre + a * sa * half + b * sb * half)
                for sa, sb in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        reflector.face(quad, aluminium)
    reflector.finish(collection, body)

    lantern = Mesh("BuoyLantern")
    lantern.box((-0.15, -0.15, TOWER_TOP), (0.15, 0.15, TOWER_TOP + 0.18), solar)
    lantern.box((-0.155, -0.155, TOWER_TOP), (0.155, 0.155, TOWER_TOP + 0.02), black)
    lantern.tube((0.0, 0.0, FOCAL + 0.13), (0.0, 0.0, FOCAL + 0.16), 0.11, 0.11, black, 20,
                 (True, True))
    for spike in range(6):
        a = math.radians(60.0 * spike)
        base = Vector((math.cos(a) * 0.07, math.sin(a) * 0.07, FOCAL + 0.16))
        lantern.rod(base, base + Vector((math.cos(a) * 0.04, math.sin(a) * 0.04, 0.12)), 0.003,
                    aluminium, 4)
    lantern.finish(collection, body)
    lens = Mesh("BuoyLens")
    lens.tube((0.0, 0.0, TOWER_TOP + 0.18), (0.0, 0.0, FOCAL + 0.13), 0.1, 0.1, glass, 24,
              (True, True))
    lens.finish(collection, body)
    lit = Mesh("BuoyLensLit")
    lit.tube((0.0, 0.0, FOCAL - 0.11), (0.0, 0.0, FOCAL + 0.11), 0.104, 0.104, light, 24,
             (True, True))
    lit.finish(collection, body)


def cone_radius(z):
    return BODY_FOOT + (BODY_TOP - BODY_FOOT) * (z - BASE_THICK) / (CONE_TALL - BASE_THICK)


def traffic_cone(collection):
    orange = material("ConeOrange", (1.0, 0.36, 0.04), 0.5)
    collar = material("ConeCollar", (0.92, 0.92, 0.9), 0.3)
    base = material("ConeBase", (0.03, 0.03, 0.03), 0.8)
    cone = Mesh("TrafficCone")
    half, cut = CONE_BASE / 2.0, 0.03
    outline = [(half, -half + cut), (half, half - cut), (half - cut, half), (-half + cut, half),
               (-half, half - cut), (-half, -half + cut), (-half + cut, -half), (half - cut, -half)]
    bottom = [cone.bm.verts.new((x, y, 0.0)) for x, y in outline]
    top = [cone.bm.verts.new((x, y, BASE_THICK)) for x, y in outline]
    cone.face(list(reversed(bottom)), base)
    cone.face(top, base)
    for i in range(len(outline)):
        j = (i + 1) % len(outline)
        cone.face([bottom[i], bottom[j], top[j], top[i]], base)
    marks = [BASE_THICK] + sorted(z for band in BANDS for z in band) + [CONE_TALL]
    white = {band[1] for band in BANDS}
    for z0, z1 in zip(marks, marks[1:]):
        cone.tube((0.0, 0.0, z0), (0.0, 0.0, z1), cone_radius(z0), cone_radius(z1),
                  collar if z0 in white else orange, 32)
    rim = cone.ring((0.0, 0.0, CONE_TALL), cone_radius(CONE_TALL), 32, (0.0, 0.0, 1.0))
    hole = cone.ring((0.0, 0.0, CONE_TALL), OPENING, 32, (0.0, 0.0, 1.0))
    for i in range(32):
        j = (i + 1) % 32
        cone.face([rim[i], rim[j], hole[j], hole[i]], orange)
    cone.tube((0.0, 0.0, CONE_TALL - 0.04), (0.0, 0.0, CONE_TALL), OPENING, OPENING, base, 16)
    cone.finish(collection)


def export(collection, folder, name):
    out = ART / folder
    out.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in collection.all_objects:
        obj.select_set(True)
    path = out / name
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_animations=False, export_cameras=False, export_lights=False)
    faces = sum(len(o.data.polygons) for o in collection.all_objects if o.type == "MESH")
    print("PROPS: %s, %d objects, %d faces" % (path, len(collection.all_objects), faces))


PROPS = {
    "windsock": (windsock, "windsock", "windsock.glb"),
    "channel_buoy": (buoy, "channel_buoy", "channel_buoy.glb"),
    "traffic_cone": (traffic_cone, "traffic_cone", "traffic_cone.glb"),
}


def main():
    wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(PROPS)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    for key in wanted:
        build, folder, name = PROPS[key]
        collection = bpy.data.collections.new(name)
        scene.collection.children.link(collection)
        build(collection)
        export(collection, folder, name)
        for obj in list(collection.all_objects):
            obj.select_set(False)
        scene.collection.children.unlink(collection)


if __name__ == "__main__":
    main()
