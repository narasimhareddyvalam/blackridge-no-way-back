"""Build the farm buildings along the drive Lily was promised, in Blender (C81, the author: "add props
more props, i want realistic things. create props if you want to add in blender"; C82: props made
for the game where that serves realism). Made for this game by Claude Code; nothing in it is
downloaded.

- barn.glb: a Pacific Northwest dairy barn: walls of vertical boards on a concrete foundation (named
  "BarnBoards", its UV turned so the game's painted-wood shader lays its boards upright), white
  corner boards and rakes ("BarnTrim"); a gambrel roof of standing-seam metal ("BarnRoof"), its ribs
  real; a sliding door on its track at the gable with a white frame and cross-brace, a hayloft door
  over it, small windows along the sides ("BarnGlass"); a louvred cupola on the ridge with a
  weathervane.
- silo.glb: a concrete stave silo ("SiloConcrete") bound by steel hoops ("SiloSteel"), its
  galvanised dome, and the chute down its side.

Units are metres. Each faces +Y here (the glTF export turns it to -Z in Godot); its origin is on the
ground, the barn's at the middle of its front wall, the silo's at its middle.

Run from the repository root (writes game/features/missions/last_run/art/farm/):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/build_farm.py
"""

import math
import pathlib

import bmesh
import bpy
from mathutils import Matrix, Vector

OUT = pathlib.Path("game/features/missions/last_run/art/farm")

# The barn: width (x), depth (y, back), the walls' height, the gambrel's knee and ridge, overhangs.
WIDE = 11.0
DEEP = 16.0
WALL = 4.2
KNEE = (3.7, 7.1)  # the knee: its distance from the middle, its height
RIDGE = 8.7
OVER = 0.35
FOUND = 0.3
SEAM = 0.45  # the roof's standing seams, one every SEAM
DOOR = (3.8, 3.9)  # the sliding door: width, height
LOFT = (1.6, 1.7, 5.3)  # the hayloft door: width, height, its sill's height
# The silo: radius, height, its hoops' spacing.
SILO_R = 2.3
SILO_HIGH = 13.0
HOOP = 0.75


def material(name, colour, rough=0.6, metallic=0.0):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*colour, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metallic
    return mat


class Mesh:
    """One object built face by face, with a material per face and UVs."""

    def __init__(self, name):
        self.name = name
        self.bm = bmesh.new()
        self.uv = self.bm.loops.layers.uv.new("UVMap")
        self.materials = []

    def slot(self, mat):
        if mat not in self.materials:
            self.materials.append(mat)
        return self.materials.index(mat)

    def quad(self, corners, mat, uvs=None, facing=None):
        """A face through `corners` (three or four); with `facing`, turned to look that way."""
        corners = [Vector(c) for c in corners]
        uvs = uvs or [(0, 0), (1, 0), (1, 1), (0, 1)][:len(corners)]
        if facing is not None:
            normal = (corners[1] - corners[0]).cross(corners[2] - corners[0])
            if normal.dot(Vector(facing)) < 0.0:
                corners = list(reversed(corners))
                uvs = list(reversed(uvs))
        face = self.bm.faces.new([self.bm.verts.new(c) for c in corners])
        face.material_index = self.slot(mat)
        for loop, uv in zip(face.loops, uvs):
            loop[self.uv].uv = uv
        return face

    def box(self, lo, hi, mat, upright=False):
        """An axis-aligned box from corner lo to corner hi, its UVs in metres (with `upright`, its
        sides' UVs turned, up first, so boards run upright)."""
        x0, y0, z0 = lo
        x1, y1, z1 = hi
        sides = [
            ([(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)], (0, 0, -1), 0, 1),
            ([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], (0, 0, 1), 0, 1),
            ([(x0, y1, z0), (x1, y1, z0), (x1, y1, z1), (x0, y1, z1)], (0, 1, 0), 0, 2),
            ([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], (0, -1, 0), 0, 2),
            ([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], (-1, 0, 0), 1, 2),
            ([(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)], (1, 0, 0), 1, 2),
        ]
        for corners, facing, u, v in sides:
            if upright and v == 2:
                u, v = v, u
            self.quad(corners, mat, [(c[u], c[v]) for c in corners], facing)

    def strut(self, p, q, wide, out, deep, mat):
        """A board from p to q lying on a wall whose outward normal is `out`, `wide` across, standing
        `deep` out of it."""
        p, q, out = Vector(p), Vector(q), Vector(out)
        side = (q - p).cross(out).normalized() * (wide / 2.0)
        lift = out * deep
        a, b, c, d = p - side, q - side, q + side, p + side
        self.quad([a + lift, b + lift, c + lift, d + lift], mat, None, out)
        for e, f in ((a, b), (b, c), (c, d), (d, a)):
            middle = (e + f) / 2.0 - (p + q) / 2.0
            self.quad([e, f, f + lift, e + lift], mat, None, middle)

    def finish(self, collection):
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        for mat in self.materials:
            mesh.materials.append(mat)
        obj = bpy.data.objects.new(self.name, mesh)
        collection.objects.link(obj)
        return obj


def gambrel(x):
    """The roof's height over a point x across the barn (from its middle), outside its overhang."""
    x = abs(x)
    kx, kz = KNEE
    eave_x = WIDE / 2.0
    if x >= kx:
        return WALL + (eave_x - x) / (eave_x - kx) * (kz - WALL)
    return kz + (kx - x) / kx * (RIDGE - kz)


def profile():
    """The gambrel's outline across the barn, eave to eave, with its overhangs: (x, z) points."""
    eave_x = WIDE / 2.0
    drop = OVER * (KNEE[1] - WALL) / (eave_x - KNEE[0])
    return [(-eave_x - OVER, WALL - drop), (-KNEE[0], KNEE[1]), (0.0, RIDGE),
            (KNEE[0], KNEE[1]), (eave_x + OVER, WALL - drop)]


def barn(collection):
    boards = material("BarnBoards", (0.42, 0.07, 0.05), 0.7)
    trim = material("BarnTrim", (0.9, 0.89, 0.85), 0.55)
    roof_mat = material("BarnRoof", (0.5, 0.52, 0.53), 0.4, 0.8)
    glass = material("BarnGlass", (0.02, 0.025, 0.03), 0.1)
    found_mat = material("BarnFoundation", (0.52, 0.51, 0.49), 0.9)
    dark = material("BarnIron", (0.08, 0.08, 0.08), 0.5, 0.6)
    half = WIDE / 2.0
    walls = Mesh("BarnWalls")
    front, back = 0.0, -DEEP

    def upright(corners):
        """UVs for a wall's corners with the boards upright: u up the wall, v along it."""
        return [(c[2], c[0] + c[1]) for c in corners]

    for y, facing in ((front, (0, 1, 0)), (back, (0, -1, 0))):
        outline = [(-half, 0.0), (half, 0.0), (half, WALL)] + [(x, gambrel(x)) for x in
                                                               (KNEE[0], 0.0, -KNEE[0])]
        outline.append((-half, WALL))
        centre = Vector((0.0, y, WALL))
        ring = [Vector((x, y, z)) for x, z in outline]
        for i in range(len(ring)):
            a, b = ring[i], ring[(i + 1) % len(ring)]
            walls.quad([centre, a, b], boards, upright([centre, a, b]), facing)
    for x, facing in ((-half, (-1, 0, 0)), (half, (1, 0, 0))):
        corners = [(x, front, FOUND), (x, back, FOUND), (x, back, WALL), (x, front, WALL)]
        walls.quad(corners, boards, upright(corners), facing)
    walls.box((-half - 0.02, back - 0.02, 0.0), (half + 0.02, front + 0.02, FOUND), found_mat)
    walls.finish(collection)

    parts = Mesh("BarnTrim")
    for x in (-half, half):
        for y, sy in ((front, 1), (back, -1)):
            parts.box((x - 0.08 if x < 0 else x - 0.1, y - 0.1 if sy < 0 else y - 0.08, FOUND),
                      (x + 0.1 if x > 0 else x + 0.08, y + 0.1 if sy > 0 else y + 0.08, WALL),
                      trim)
    points = profile()
    for y, out in ((front + 0.04, (0, 1, 0)), (back - 0.04, (0, -1, 0))):
        for i in range(len(points) - 1):
            (x0, z0), (x1, z1) = points[i], points[i + 1]
            parts.strut((x0, y, z0 - 0.1), (x1, y, z1 - 0.1), 0.2, out, 0.04, trim)
    door_w, door_h = DOOR
    y = front + 0.06
    out = (0, 1, 0)
    parts.box((-door_w / 2.0, front, FOUND), (door_w / 2.0, y, door_h), boards, upright=True)
    for p, q in [((-door_w / 2.0, y, FOUND), (-door_w / 2.0, y, door_h)),
                 ((door_w / 2.0, y, FOUND), (door_w / 2.0, y, door_h)),
                 ((-door_w / 2.0, y, door_h), (door_w / 2.0, y, door_h)),
                 ((-door_w / 2.0, y, FOUND + 0.08), (door_w / 2.0, y, FOUND + 0.08)),
                 ((0.0, y, FOUND), (0.0, y, door_h)),
                 ((-door_w / 2.0, y, FOUND), (0.0, y, door_h)),
                 ((0.0, y, FOUND), (-door_w / 2.0, y, door_h)),
                 ((0.0, y, FOUND), (door_w / 2.0, y, door_h)),
                 ((door_w / 2.0, y, FOUND), (0.0, y, door_h))]:
        parts.strut(p, q, 0.16, out, 0.035, trim)
    parts.box((-door_w - 0.4, front, door_h + 0.12), (door_w + 0.4, front + 0.12,
                                                       door_h + 0.24), dark)
    loft_w, loft_h, loft_z = LOFT
    parts.box((-loft_w / 2.0, front, loft_z), (loft_w / 2.0, front + 0.04, loft_z + loft_h),
              boards, upright=True)
    y = front + 0.04
    for p, q in [((-loft_w / 2.0, y, loft_z), (-loft_w / 2.0, y, loft_z + loft_h)),
                 ((loft_w / 2.0, y, loft_z), (loft_w / 2.0, y, loft_z + loft_h)),
                 ((-loft_w / 2.0, y, loft_z), (loft_w / 2.0, y, loft_z)),
                 ((-loft_w / 2.0, y, loft_z + loft_h), (loft_w / 2.0, y, loft_z + loft_h)),
                 ((-loft_w / 2.0, y, loft_z), (loft_w / 2.0, y, loft_z + loft_h)),
                 ((loft_w / 2.0, y, loft_z), (-loft_w / 2.0, y, loft_z + loft_h))]:
        parts.strut(p, q, 0.12, out, 0.03, trim)
    for x, out_x in ((-half, -1.0), (half, 1.0)):
        for k in range(4):
            y0 = -2.5 - k * 3.6
            for p, q in [((x, y0 - 0.45, 2.0), (x, y0 - 0.45, 2.9)),
                         ((x, y0 + 0.45, 2.0), (x, y0 + 0.45, 2.9)),
                         ((x, y0 - 0.45, 2.9), (x, y0 + 0.45, 2.9)),
                         ((x, y0 - 0.45, 2.0), (x, y0 + 0.45, 2.0))]:
                parts.strut(p, q, 0.1, (out_x, 0, 0), 0.03, trim)
            lo = (x + out_x * 0.012, y0 - 0.4, 2.05)
            hi = (x + out_x * 0.012, y0 + 0.4, 2.85)
            parts.quad([lo, (lo[0], hi[1], lo[2]), hi, (lo[0], lo[1], hi[2])], glass,
                       None, (out_x, 0, 0))
    parts.finish(collection)

    roof = Mesh("BarnRoof")
    y0, y1 = back - OVER, front + OVER
    for i in range(len(points) - 1):
        (x0, z0), (x1, z1) = points[i], points[i + 1]
        up = Vector((0, 0, 1))
        normal = Vector((-(z1 - z0), 0.0, x1 - x0))
        if normal.dot(up) < 0:
            normal = -normal
        normal.normalize()
        roof.quad([(x0, y0, z0), (x1, y0, z1), (x1, y1, z1), (x0, y1, z0)], roof_mat, None,
                  normal)
        roof.quad([(x0, y0, z0 - 0.04), (x1, y0, z1 - 0.04), (x1, y1, z1 - 0.04),
                   (x0, y1, z0 - 0.04)], trim, None, -normal)
        for y, out in ((y1, (0, 1, 0)), (y0, (0, -1, 0))):
            roof.quad([(x0, y, z0 + 0.04), (x1, y, z1 + 0.04), (x1, y, z1 - 0.16),
                       (x0, y, z0 - 0.16)], trim, None, out)
        y = y0 + SEAM
        while y < y1 - 0.05:
            a = Vector((x0, y, z0)) + normal * 0.001
            b = Vector((x1, y, z1)) + normal * 0.001
            roof.strut(a, b, 0.025, normal, 0.035, roof_mat)
            y += SEAM
    roof.box((-0.12, y0, RIDGE - 0.02), (0.12, y1, RIDGE + 0.06), roof_mat)
    roof.finish(collection)

    cupola = Mesh("BarnCupola")
    cy = -DEEP / 2.0
    cupola.box((-0.6, cy - 0.6, RIDGE - 0.3), (0.6, cy + 0.6, RIDGE + 0.9), trim)
    for side in ((0, 1, 0), (0, -1, 0), (1, 0, 0), (-1, 0, 0)):
        out = Vector(side)
        for k in range(5):
            z = RIDGE + 0.05 + k * 0.15
            centre = Vector((0.0, cy, z)) + out * 0.605
            along = out.cross(Vector((0, 0, 1))) * 0.42
            cupola.quad([centre - along, centre + along, centre + along + Vector((0, 0, 0.1))
                         + out * 0.03, centre - along + Vector((0, 0, 0.1)) + out * 0.03], dark,
                        None, out + Vector((0, 0, 1)))
    top = RIDGE + 0.9
    apex = Vector((0.0, cy, top + 0.55))
    corners = [Vector((-0.75, cy - 0.75, top)), Vector((0.75, cy - 0.75, top)),
               Vector((0.75, cy + 0.75, top)), Vector((-0.75, cy + 0.75, top))]
    for i in range(4):
        a, b = corners[i], corners[(i + 1) % 4]
        middle = (a + b) / 2.0
        cupola.quad([a, b, apex], roof_mat, None, (middle - Vector((0.0, cy, top))) + Vector(
            (0, 0, 0.6)))
    cupola.quad(corners, trim, None, (0, 0, -1))
    cupola.box((-0.015, cy - 0.015, top + 0.5), (0.015, cy + 0.015, top + 1.3), dark)
    cupola.box((-0.4, cy - 0.01, top + 1.1), (0.4, cy + 0.01, top + 1.2), dark)
    cupola.finish(collection)


def silo(collection):
    concrete = material("SiloConcrete", (0.6, 0.58, 0.53), 0.9)
    steel = material("SiloSteel", (0.2, 0.2, 0.2), 0.5, 0.7)
    dome_mat = material("SiloDome", (0.62, 0.64, 0.65), 0.35, 0.9)
    chute_mat = material("SiloChute", (0.42, 0.07, 0.05), 0.7)
    body = Mesh("Silo")
    segments = 32
    for i in range(segments):
        a0 = i / segments * math.tau
        a1 = (i + 1) / segments * math.tau
        p0 = Vector((math.cos(a0) * SILO_R, math.sin(a0) * SILO_R, 0.0))
        p1 = Vector((math.cos(a1) * SILO_R, math.sin(a1) * SILO_R, 0.0))
        u0, u1 = a0 * SILO_R, a1 * SILO_R
        up = Vector((0, 0, SILO_HIGH))
        body.quad([p0, p1, p1 + up, p0 + up], concrete, [(u0, 0), (u1, 0), (u1, SILO_HIGH),
                                                         (u0, SILO_HIGH)], (p0 + p1) / 2.0)
        z = HOOP
        while z < SILO_HIGH - 0.2:
            for r0, r1, h0, h1 in ((SILO_R + 0.03, SILO_R + 0.03, z, z + 0.05),):
                q0 = Vector((math.cos(a0) * r0, math.sin(a0) * r0, h0))
                q1 = Vector((math.cos(a1) * r1, math.sin(a1) * r1, h0))
                lift = Vector((0, 0, h1 - h0))
                body.quad([q0, q1, q1 + lift, q0 + lift], steel, None, (q0 + q1) / 2.0
                          - Vector((0, 0, h0)))
                inner0 = Vector((math.cos(a0) * SILO_R, math.sin(a0) * SILO_R, h1))
                inner1 = Vector((math.cos(a1) * SILO_R, math.sin(a1) * SILO_R, h1))
                body.quad([q0 + lift, q1 + lift, inner1, inner0], steel, None, (0, 0, 1))
            z += HOOP
    body.finish(collection)
    dome = Mesh("SiloDome")
    rings = 6
    for i in range(segments):
        a0 = i / segments * math.tau
        a1 = (i + 1) / segments * math.tau
        for k in range(rings):
            t0 = k / rings * (math.pi / 2.0)
            t1 = (k + 1) / rings * (math.pi / 2.0)
            r = SILO_R + 0.08

            def at(a, t):
                return Vector((math.cos(a) * r * math.cos(t), math.sin(a) * r * math.cos(t),
                               SILO_HIGH + r * 0.55 * math.sin(t)))

            corners = [at(a0, t0), at(a1, t0), at(a1, t1), at(a0, t1)]
            if k == rings - 1:
                corners = corners[:3]
            dome.quad(corners, dome_mat, None, sum(corners, Vector()) / len(corners)
                      - Vector((0, 0, SILO_HIGH - 1.0)))
    dome.finish(collection)
    chute = Mesh("SiloChute")
    chute.box((-0.35, SILO_R - 0.1, 0.0), (0.35, SILO_R + 0.55, SILO_HIGH + 0.3), chute_mat)
    chute.box((-0.45, SILO_R + 0.5, SILO_HIGH + 0.2), (0.45, SILO_R + 0.65, SILO_HIGH + 0.5),
              steel)
    chute.finish(collection)


def export(collection, name):
    OUT.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in collection.objects:
        obj.select_set(True)
    path = OUT / name
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_animations=False, export_cameras=False, export_lights=False)
    faces = sum(len(o.data.polygons) for o in collection.objects if o.type == "MESH")
    print("FARM: %s, %d objects, %d faces" % (path, len(collection.objects), faces))


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    for name, build in (("barn.glb", barn), ("silo.glb", silo)):
        collection = bpy.data.collections.new(name)
        scene.collection.children.link(collection)
        build(collection)
        export(collection, name)
        for obj in list(collection.objects):
            obj.select_set(False)
        scene.collection.children.unlink(collection)


if __name__ == "__main__":
    main()
