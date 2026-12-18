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

Units are metres; z is up here (glTF's y in Godot), x stays x, and the sock flies toward +x. The
origin is on the ground at the mast's foot.

Run from the repository root (writes game/features/environments/harbour_flats/art/<prop>/; with
names after "--", only those props):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/build_harbour_props.py [-- windsock]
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
