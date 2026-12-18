"""Build the family home of the game's ending, and the neighbours' houses, in Blender (C82, the
author: "maybe the new house we should build it manually with realistic house props ... you should
write own assets, shaders and props as well"). Made for this game by Claude Code; nothing in it is
downloaded.

A two-storey Pacific Northwest house with an attached garage, as a builder frames one:
- a concrete foundation standing 0.45 m out of the ground, the floors on it;
- walls of lap siding, each board its own overlapping wedge (its shadow line real), cut round the
  windows and doors, corner boards and a frieze at the eaves;
- double-hung windows set into the wall: casing, a projecting sill, two sashes with their rails and
  muntins, and glass (named "WindowGlass" for the game's own window shader: its UV's x runs
  2k..2k+1 across window k's panes, its y 0..1 up the lower sash and 2..3 up the upper, so the
  shader knows each window and sash); louvred shutters beside the street side's windows;
- a front porch on posts with a railing, steps down to the front walk, a ceiling and its own roof;
  a Craftsman front door (a three-pane lite over two raised panels, a shelf under the lite, a brass
  knob, deadbolt and kick plate) and a lantern beside it; an attached garage with a sectional door
  of raised panels at the drive's end and a side door;
- a gable roof of stepped shingle courses (named "Shingles", UV across the courses, for the game's
  shingle shader) with fascia, soffits, a ridge cap; gutters and downspouts; a brick chimney.

Units are metres. The house's front faces +Y here, which the glTF export turns to -Z in Godot (the
street's side); its origin is the main block's front wall at its middle, on the ground.

Run from the repository root (writes game/features/missions/last_run/art/house/built_house.glb):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/build_family_house.py
"""

import math
import pathlib

import bmesh
import bpy
from mathutils import Matrix, Vector

OUT = pathlib.Path("game/features/missions/last_run/art/house/built_house.glb")

# The main block: width (x), depth (y, toward the back), the floor's height above the ground, the
# wall's height from the floor to the eaves; the roof's pitch (8 in 12) and overhangs.
WIDTH = 13.0
DEPTH = 9.0
FLOOR = 0.45
WALL = 5.7
PITCH = math.atan(8.0 / 12.0)
EAVE_OUT = 0.45
GABLE_OUT = 0.3
# The garage, on the main block's left (-x): its width, depth, set back from the front, its wall.
GARAGE_W = 6.0
GARAGE_D = 7.2
GARAGE_BACK = 0.5
GARAGE_WALL = 2.9
GARAGE_PITCH = math.atan(6.0 / 12.0)
# The porch across the right of the front: from x, to x, depth; its posts and rail.
PORCH_FROM = 0.8
PORCH_TO = 6.5
PORCH_DEPTH = 1.5
PORCH_HIGH = 2.75
# Lap siding: each board's exposure, its butt's thickness; the trim's width and depth.
EXPOSURE = 0.15
BUTT = 0.018
TRIM = 0.1
TRIM_OUT = 0.025
# Windows: (wall, centre along it, sill height above the floor, width, height). Walls: front,
# back, left, right, garage_front, garage_side.
WINDOWS = [
    ("front", -4.6, 0.75, 1.2, 1.55), ("front", -2.2, 0.75, 1.2, 1.55),
    ("front", -4.6, 3.75, 1.0, 1.35), ("front", -1.4, 3.75, 1.0, 1.35),
    ("front", 2.0, 3.75, 1.0, 1.35), ("front", 5.0, 3.75, 1.0, 1.35),
    ("front", 2.2, 0.75, 1.1, 1.55),
    ("back", -4.0, 0.9, 1.2, 1.4), ("back", 0.0, 1.1, 1.6, 1.2), ("back", 4.0, 0.9, 1.2, 1.4),
    ("back", -3.5, 3.75, 1.0, 1.35), ("back", 3.5, 3.75, 1.0, 1.35),
    ("right", -2.2, 0.75, 1.1, 1.55), ("right", -6.6, 0.75, 1.1, 1.55),
    ("right", -2.2, 3.75, 1.0, 1.35), ("right", -6.6, 3.75, 1.0, 1.35),
    ("left", -7.6, 3.75, 1.0, 1.35),
    ("garage_side", -4.0, 0.95, 0.9, 1.1),
]
DOOR = (4.6, 0.95, 2.1)  # the front door: centre along the front (at the front walk), width, height
SHUTTER = 0.42  # each shutter's width, either side of the street side's windows
SLAT = 0.05  # the shutters' louvres, one every SLAT up them
GARAGE_DOOR = (4.9, 2.15)
SIDE_DOOR = (-5.6, 0.85, 2.05)  # the garage's side door, along its left wall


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

    def quad(self, corners, mat, uvs=None, flip=False):
        uvs = uvs or [(0, 0), (1, 0), (1, 1), (0, 1)]
        if flip:
            corners = list(reversed(corners))
            uvs = list(reversed(uvs))
        verts = [self.bm.verts.new(c) for c in corners]
        face = self.bm.faces.new(verts)
        face.material_index = self.slot(mat)
        for loop, uv in zip(face.loops, uvs):
            loop[self.uv].uv = uv
        return face

    def box(self, lo, hi, mat, scale=1.0, skip=()):
        """An axis-aligned box from corner lo to corner hi, its UVs in metres times `scale`."""
        x0, y0, z0 = lo
        x1, y1, z1 = hi
        faces = {
            "bottom": [(x0, y0, z0), (x0, y1, z0), (x1, y1, z0), (x1, y0, z0)],
            "top": [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)],
            "front": [(x0, y1, z0), (x0, y1, z1), (x1, y1, z1), (x1, y1, z0)],
            "back": [(x1, y0, z0), (x1, y0, z1), (x0, y0, z1), (x0, y0, z0)],
            "left": [(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)],
            "right": [(x1, y1, z0), (x1, y1, z1), (x1, y0, z1), (x1, y0, z0)],
        }
        for side, corners in faces.items():
            if side in skip:
                continue
            if side in ("bottom", "top"):
                uvs = [((c[0]) * scale, (c[1]) * scale) for c in corners]
            elif side in ("front", "back"):
                uvs = [((c[0]) * scale, (c[2]) * scale) for c in corners]
            else:
                uvs = [((c[1]) * scale, (c[2]) * scale) for c in corners]
            self.quad(corners, mat, uvs)

    def finish(self, collection, smooth=False):
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        for mat in self.materials:
            mesh.materials.append(mat)
        obj = bpy.data.objects.new(self.name, mesh)
        collection.objects.link(obj)
        return obj


def frame_of(wall):
    """A wall's frame: its origin (its left end on the floor, seen from outside), its run (unit,
    along it), its outward normal, its length."""
    half = WIDTH / 2.0
    if wall == "front":
        return Vector((-half, 0.0, FLOOR)), Vector((1, 0, 0)), Vector((0, 1, 0)), WIDTH
    if wall == "back":
        return Vector((half, -DEPTH, FLOOR)), Vector((-1, 0, 0)), Vector((0, -1, 0)), WIDTH
    if wall == "left":
        return Vector((-half, -DEPTH, FLOOR)), Vector((0, 1, 0)), Vector((-1, 0, 0)), DEPTH
    if wall == "right":
        return Vector((half, 0.0, FLOOR)), Vector((0, -1, 0)), Vector((1, 0, 0)), DEPTH
    gx = -half - GARAGE_W
    if wall == "garage_front":
        return Vector((gx, -GARAGE_BACK, FLOOR * 0.3)), Vector((1, 0, 0)), Vector((0, 1, 0)), \
            GARAGE_W
    if wall == "garage_side":
        return Vector((gx, -GARAGE_BACK - GARAGE_D, FLOOR * 0.3)), Vector((0, 1, 0)), \
            Vector((-1, 0, 0)), GARAGE_D
    if wall == "garage_back":
        return Vector((-half, -GARAGE_BACK - GARAGE_D, FLOOR * 0.3)), Vector((-1, 0, 0)), \
            Vector((0, -1, 0)), GARAGE_W
    raise ValueError(wall)


def openings_on(wall):
    """The openings in a wall, as (from, to) along it and (bottom, top) above its origin."""
    _, _, _, length = frame_of(wall)
    out = []
    for name, centre, sill, width, height in WINDOWS:
        if name == wall:
            along = centre + length / 2.0 if wall in ("front", "back", "garage_front") else \
                -centre if wall in ("right",) else centre + length
            if wall == "garage_side":
                along = centre + GARAGE_D
            out.append((along - width / 2.0, along + width / 2.0, sill, sill + height))
    if wall == "front":
        along = DOOR[0] + length / 2.0
        out.append((along - DOOR[1] / 2.0, along + DOOR[1] / 2.0, 0.0, DOOR[2]))
    if wall == "garage_front":
        out.append((GARAGE_W / 2.0 - GARAGE_DOOR[0] / 2.0, GARAGE_W / 2.0 + GARAGE_DOOR[0] / 2.0,
                    0.0, GARAGE_DOOR[1]))
    if wall == "garage_side":
        along = SIDE_DOOR[0] + GARAGE_D
        out.append((along - SIDE_DOOR[1] / 2.0, along + SIDE_DOOR[1] / 2.0, 0.0, SIDE_DOOR[2]))
    return out


def siding(mesh, wall, height, mat, gable=0.0):
    """Lap siding up a wall from its origin to `height`, each board a wedge whose butt stands BUTT
    out, cut round the openings (the boards that run past an opening's sill or head kept below and
    above it); with `gable`, up a gable's triangle of that rise above `height` instead, each row
    cut along the roof's slope."""
    origin, run, out, length = frame_of(wall)
    holes = [] if gable > 0.0 else openings_on(wall)
    rows = int(math.ceil((height + gable) / EXPOSURE))

    def inset(z):
        return (z - height) / gable * (length / 2.0)

    for row in range(rows):
        z0 = row * EXPOSURE
        z1 = z0 + EXPOSURE + 0.025
        if gable > 0.0:
            if z0 < height or inset(z0) >= length / 2.0 - 0.01:
                continue
            top = min(z1, height + gable)
            board(mesh, origin, run, out, (inset(z0), length - inset(z0)),
                  (inset(top), length - inset(top)), z0, z1, z0, top, mat)
            continue
        spans = [(0.0, length)]
        parts = []
        for a, b, bottom, top in holes:
            if z1 <= bottom or z0 >= top:
                continue
            cut = []
            for s0, s1 in spans:
                if b <= s0 or a >= s1:
                    cut.append((s0, s1))
                    continue
                if a > s0:
                    cut.append((s0, a))
                if b < s1:
                    cut.append((b, s1))
                lo, hi = max(a, s0), min(b, s1)
                if z0 < bottom:
                    parts.append((lo, hi, z0, bottom))
                if z1 > top:
                    parts.append((lo, hi, top, z1))
            spans = cut
        for s0, s1 in spans:
            if s1 - s0 >= 0.02:
                board(mesh, origin, run, out, (s0, s1), (s0, s1), z0, z1, z0, z1, mat)
        for lo, hi, zb, zt in parts:
            if hi - lo >= 0.02 and zt - zb >= 0.004:
                board(mesh, origin, run, out, (lo, hi), (lo, hi), z0, z1, zb, zt, mat)


def board(mesh, origin, run, out, bottom_span, top_span, z0, z1, zb, zt, mat):
    """One lap board's face from height zb to zt of its whole z0..z1 (its butt BUTT out at z0, all
    but flush at z1), along bottom_span of the wall at zb and top_span at zt; and its butt's edge
    where it shows, from z0."""
    def offset(z):
        return BUTT + (0.004 - BUTT) * (z - z0) / (z1 - z0)

    (b0, b1), (t0, t1) = bottom_span, top_span
    corners = [origin + run * b0 + Vector((0, 0, zb)) + out * offset(zb),
               origin + run * t0 + Vector((0, 0, zt)) + out * offset(zt),
               origin + run * t1 + Vector((0, 0, zt)) + out * offset(zt),
               origin + run * b1 + Vector((0, 0, zb)) + out * offset(zb)]
    mesh.quad(corners, mat, [(b0, zb), (t0, zt), (t1, zt), (b1, zb)])
    if zb == z0:
        p0 = origin + run * b0 + Vector((0, 0, z0))
        p1 = origin + run * b1 + Vector((0, 0, z0))
        mesh.quad([p0, p0 + out * BUTT, p1 + out * BUTT, p1], mat,
                  [(b0, z0), (b0, z0 + 0.02), (b1, z0 + 0.02), (b1, z0)])


def trim_box(mesh, wall, a, b, z0, z1, mat, depth=TRIM_OUT):
    origin, run, out, _ = frame_of(wall)
    p_lo = origin + run * a + Vector((0, 0, z0))
    p_hi = origin + run * b + Vector((0, 0, z1))
    lo = Vector((min(p_lo.x, p_hi.x), min(p_lo.y, p_hi.y), p_lo.z))
    hi = Vector((max(p_lo.x, p_hi.x), max(p_lo.y, p_hi.y), p_hi.z))
    if abs(out.x) > 0.5:
        if out.x > 0:
            lo.x, hi.x = lo.x, lo.x + depth + BUTT
        else:
            lo.x, hi.x = lo.x - depth - BUTT, lo.x
    else:
        if out.y > 0:
            lo.y, hi.y = lo.y, lo.y + depth + BUTT
        else:
            lo.y, hi.y = lo.y - depth - BUTT, lo.y
    mesh.box(tuple(lo), tuple(hi), mat)


def facing_quad(mesh, corners, mat, uvs, facing):
    """A quad whose face looks toward `facing`, whichever way its corners were listed."""
    a, b, c = (Vector(corners[i]) for i in range(3))
    mesh.quad(corners, mat, uvs, flip=(b - a).cross(c - a).dot(facing) < 0.0)


def shutter(mesh, wall, s0, s1, z0, z1, mat):
    """A louvred shutter on a wall's face from s0 to s1 along it, z0 to z1 up it: a backing board,
    stiles and rails round it, a middle rail, and louvres sloping down and out between them."""
    origin, run, out, _ = frame_of(wall)
    back = BUTT + 0.002
    deep = 0.03

    def at(s, z, o):
        return origin + run * s + Vector((0, 0, z)) + out * o

    _box_out(mesh, at(s0, z0, back), at(s1, z1, back), out, 0.006, mat)
    stile = 0.05
    rail = 0.065
    middle = (z0 + z1) / 2.0
    for p0, p1 in [((s0, z0), (s0 + stile, z1)), ((s1 - stile, z0), (s1, z1)),
                   ((s0, z0), (s1, z0 + rail)), ((s0, z1 - rail), (s1, z1)),
                   ((s0, middle - 0.03), (s1, middle + 0.03))]:
        _box_out(mesh, at(p0[0], p0[1], back), at(p1[0], p1[1], back), out, deep, mat)
    facing = (out + Vector((0, 0, 1))).normalized()
    for lo, hi in [(z0 + rail, middle - 0.03), (middle + 0.03, z1 - rail)]:
        count = max(1, int((hi - lo) / SLAT))
        step = (hi - lo) / count
        for i in range(count):
            z = lo + i * step
            a0, a1 = s0 + stile, s1 - stile
            corners = [at(a0, z, back + deep - 0.004), at(a1, z, back + deep - 0.004),
                       at(a1, z + step + 0.012, back + 0.008), at(a0, z + step + 0.012,
                                                                 back + 0.008)]
            facing_quad(mesh, corners, mat, [(a0, z), (a1, z), (a1, z + step), (a0, z + step)],
                        facing)


def window(parts, glass, wall, a, b, bottom, top, trim, sash, sill_mat, index, shutters=None):
    """A double-hung window in its opening: casing round it, a sill out under it, the opening's
    reveal, two sashes recessed in it with their meeting rails and muntins, and two glass panes
    (window `index`'s, its UVs as the module's docstring says); with `shutters` (a mesh and its
    material), a shutter either side of its casing."""
    origin, run, out, _ = frame_of(wall)
    recess = 0.09
    t = TRIM
    trim_box(parts, wall, a - t, a, bottom, top + t, trim)
    trim_box(parts, wall, b, b + t, bottom, top + t, trim)
    trim_box(parts, wall, a - t, b + t, top, top + t + 0.02, trim)
    base = origin + run * (a - t - 0.03) + Vector((0, 0, bottom - 0.05))
    far = origin + run * (b + t + 0.03) + Vector((0, 0, bottom))
    _box_out(parts, base, far, out, 0.06, sill_mat)
    for s0, s1, z0, z1 in [(a, a + 0.001, bottom, top), (b - 0.001, b, bottom, top),
                           (a, b, top - 0.001, top), (a, b, bottom, bottom + 0.001)]:
        p = origin + run * s0 + Vector((0, 0, z0))
        q = origin + run * s1 + Vector((0, 0, z1))
        _box_out(parts, p - out * recess, q, out, recess, trim)
    middle = (bottom + top) / 2.0
    rail = 0.045
    for z0, z1 in [(bottom, middle), (middle, top)]:
        for s0, s1, h0, h1 in [(a, a + rail, z0, z1), (b - rail, b, z0, z1),
                               (a, b, z0, z0 + rail), (a, b, z1 - rail, z1)]:
            p = origin + run * s0 + Vector((0, 0, h0)) - out * (recess - 0.01)
            q = origin + run * s1 + Vector((0, 0, h1)) - out * (recess - 0.01)
            _box_out(parts, p - out * 0.04, q, out, 0.04, sash)
        across = (a + b) / 2.0
        p = origin + run * (across - 0.012) + Vector((0, 0, z0)) - out * (recess - 0.015)
        q = origin + run * (across + 0.012) + Vector((0, 0, z1)) - out * (recess - 0.015)
        _box_out(parts, p - out * 0.02, q, out, 0.02, sash)
        pane0 = origin + run * (a + rail) + Vector((0, 0, z0 + rail)) - out * (recess - 0.005)
        pane1 = origin + run * (b - rail) + Vector((0, 0, z0 + rail)) - out * (recess - 0.005)
        up = Vector((0, 0, (z1 - z0) - rail * 2.0))
        u0 = index * 2.0
        v0 = 0.0 if z0 == bottom else 2.0
        glass.quad([pane0, pane0 + up, pane1 + up, pane1], glass.mat,
                   [(u0, v0), (u0, v0 + 1.0), (u0 + 1.0, v0 + 1.0), (u0 + 1.0, v0)])
    if shutters is not None:
        mesh, mat = shutters
        shutter(mesh, wall, a - t - SHUTTER, a - t, bottom, top + t, mat)
        shutter(mesh, wall, b + t, b + t + SHUTTER, bottom, top + t, mat)


def _box_out(mesh, p, q, out, depth, mat):
    lo = Vector((min(p.x, q.x), min(p.y, q.y), min(p.z, q.z)))
    hi = Vector((max(p.x, q.x), max(p.y, q.y), max(p.z, q.z)))
    if abs(out.x) > 0.5:
        if out.x > 0:
            hi.x = max(hi.x, lo.x + depth)
        else:
            lo.x = min(lo.x, hi.x - depth)
    else:
        if out.y > 0:
            hi.y = max(hi.y, lo.y + depth)
        else:
            lo.y = min(lo.y, hi.y - depth)
    mesh.box(tuple(lo), tuple(hi), mat)


def roof(mesh, x0, x1, y_front, y_back, eave_z, pitch, mat, fascia, soffit, along_x=True):
    """A gable roof over a rectangle: two planes of stepped shingle courses, fascia boards at the
    eaves and rakes, soffits under the overhangs, a ridge cap."""
    if along_x:
        half = (y_front - y_back) / 2.0
        ridge_y = (y_front + y_back) / 2.0
        rise = half * math.tan(pitch)
        lo_x, hi_x = x0 - GABLE_OUT, x1 + GABLE_OUT
        for side in (1.0, -1.0):
            edge_y = ridge_y + side * (half + EAVE_OUT)
            drop = EAVE_OUT * math.tan(pitch)
            z_edge = eave_z - drop
            run = half + EAVE_OUT
            slope = math.hypot(run, rise + drop)
            courses = int(slope / 0.14)
            for c in range(courses):
                k0 = c / courses
                k1 = (c + 1) / courses
                y0 = edge_y - side * run * k0
                y1 = edge_y - side * run * k1
                z0 = z_edge + (rise + drop) * k0
                z1 = z_edge + (rise + drop) * k1
                lift = 0.012
                mesh.quad([(lo_x, y0, z0 + lift), (hi_x, y0, z0 + lift), (hi_x, y1, z1),
                           (lo_x, y1, z1)], mat,
                          [(lo_x, c), (hi_x, c), (hi_x, c + 1), (lo_x, c + 1)], flip=side > 0)
                mesh.quad([(lo_x, y0, z0), (hi_x, y0, z0), (hi_x, y0, z0 + lift),
                           (lo_x, y0, z0 + lift)], mat,
                          [(lo_x, c), (hi_x, c), (hi_x, c + 0.08), (lo_x, c + 0.08)],
                          flip=side > 0)
            fy0, fy1 = sorted((edge_y, edge_y + side * 0.03))
            mesh.box((lo_x, fy0, z_edge - 0.2), (hi_x, fy1, z_edge + 0.02), fascia)
            sy0, sy1 = sorted((ridge_y + side * half, edge_y))
            mesh.box((lo_x, sy0, z_edge - 0.2), (hi_x, sy1, z_edge - 0.18), soffit)
            for x, inward in ((lo_x, Vector((1, 0, 0))), (hi_x, Vector((-1, 0, 0)))):
                rake(mesh, (x, edge_y, z_edge), (x, ridge_y, eave_z + rise), inward, GABLE_OUT,
                     fascia, soffit)
        mesh.box((lo_x, ridge_y - 0.13, eave_z + rise - 0.02), (hi_x, ridge_y + 0.13,
                                                               eave_z + rise + 0.05), mat)
        return rise
    half = (x1 - x0) / 2.0
    ridge_x = (x0 + x1) / 2.0
    rise = half * math.tan(pitch)
    lo_y, hi_y = y_back - GABLE_OUT, y_front + GABLE_OUT
    for side in (1.0, -1.0):
        edge_x = ridge_x + side * (half + EAVE_OUT)
        drop = EAVE_OUT * math.tan(pitch)
        z_edge = eave_z - drop
        run = half + EAVE_OUT
        slope = math.hypot(run, rise + drop)
        courses = int(slope / 0.14)
        for c in range(courses):
            k0 = c / courses
            k1 = (c + 1) / courses
            xa = edge_x - side * run * k0
            xb = edge_x - side * run * k1
            z0 = z_edge + (rise + drop) * k0
            z1 = z_edge + (rise + drop) * k1
            lift = 0.012
            mesh.quad([(xa, lo_y, z0 + lift), (xa, hi_y, z0 + lift), (xb, hi_y, z1),
                       (xb, lo_y, z1)], mat, [(lo_y, c), (hi_y, c), (hi_y, c + 1), (lo_y, c + 1)],
                      flip=side < 0)
            mesh.quad([(xa, lo_y, z0), (xa, hi_y, z0), (xa, hi_y, z0 + lift),
                       (xa, lo_y, z0 + lift)], mat,
                      [(lo_y, c), (hi_y, c), (hi_y, c + 0.08), (lo_y, c + 0.08)], flip=side > 0)
        fx0, fx1 = sorted((edge_x, edge_x + side * 0.03))
        mesh.box((fx0, lo_y, z_edge - 0.2), (fx1, hi_y, z_edge + 0.02), fascia)
        sx0, sx1 = sorted((ridge_x + side * half, edge_x))
        mesh.box((sx0, lo_y, z_edge - 0.2), (sx1, hi_y, z_edge - 0.18), soffit)
        for y, inward in ((lo_y, Vector((0, 1, 0))), (hi_y, Vector((0, -1, 0)))):
            rake(mesh, (edge_x, y, z_edge), (ridge_x, y, eave_z + rise), inward, GABLE_OUT,
                 fascia, soffit)
    mesh.box((ridge_x - 0.13, lo_y, eave_z + rise - 0.02), (ridge_x + 0.13, hi_y,
                                                           eave_z + rise + 0.05), mat)
    return rise


def rake(mesh, eave, ridge, inward, overhang, fascia, soffit):
    """A gable's rake: a board up the roof's slope at its gable edge from `eave` to `ridge` (points on
    the roof's surface there), its face looking away from `inward`, 0.2 deep; and the soffit closing
    the overhang under the roof from the board back `overhang` to the wall."""
    down = Vector((0, 0, -0.2))
    up = Vector((0, 0, 0.03))
    thick = inward * 0.03
    a, b = Vector(eave), Vector(ridge)
    facing_quad(mesh, [a + down, a + up, b + up, b + down], fascia, None, -inward)
    facing_quad(mesh, [a + down + thick, a + up + thick, b + up + thick, b + down + thick], fascia,
                None, inward)
    facing_quad(mesh, [a + down, b + down, b + down + thick, a + down + thick], fascia, None,
                Vector((0, 0, -1)))
    lift = Vector((0, 0, 0.02))
    facing_quad(mesh, [a + down + lift + thick, b + down + lift + thick,
                       b + down + lift + inward * overhang, a + down + lift + inward * overhang],
                soffit, None, Vector((0, 0, -1)))


def gable_infill(mesh, wall, base_z, rise, mat):
    """Siding up a gable's triangle above the wall's top (cut by `siding`)."""
    siding(mesh, wall, base_z, mat, gable=rise)


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    col = bpy.data.collections.new("BuiltHouse")
    scene.collection.children.link(col)
    siding_mat = material("Siding", (0.55, 0.62, 0.6), 0.65)
    trim_mat = material("Trim", (0.92, 0.91, 0.88), 0.5)
    sash_mat = material("Sash", (0.95, 0.95, 0.93), 0.45)
    found_mat = material("Foundation", (0.55, 0.54, 0.52), 0.9)
    shingle_mat = material("Shingles", (0.18, 0.18, 0.19), 0.85)
    glass_mat = material("WindowGlass", (0.08, 0.1, 0.12), 0.05)
    door_glass_mat = material("DoorGlass", (0.08, 0.1, 0.12), 0.05)
    door_mat = material("FrontDoor", (0.16, 0.025, 0.02), 0.4)
    shutter_mat = material("Shutter", (0.02, 0.025, 0.022), 0.55)
    brass_mat = material("Brass", (0.62, 0.44, 0.2), 0.3, 1.0)
    lamp_glass_mat = material("LampGlass", (0.85, 0.8, 0.66), 0.25)
    garage_mat = material("GarageDoor", (0.9, 0.9, 0.87), 0.55)
    deck_mat = material("PorchDeck", (0.42, 0.31, 0.22), 0.75)
    metal_mat = material("Gutter", (0.88, 0.88, 0.86), 0.35, 0.3)
    brick_mat = material("Brick", (0.42, 0.2, 0.15), 0.85)
    lamp_mat = material("PorchLamp", (0.15, 0.15, 0.14), 0.4, 0.6)
    half = WIDTH / 2.0
    gx0 = -half - GARAGE_W

    found = Mesh("Foundation")
    found.box((-half, -DEPTH, -0.3), (half, 0.0, FLOOR), found_mat)
    found.box((gx0, -GARAGE_BACK - GARAGE_D, -0.3), (-half, -GARAGE_BACK, FLOOR * 0.3),
              found_mat)
    found.finish(col)

    walls = Mesh("Walls")
    for wall in ("front", "back", "left", "right"):
        siding(walls, wall, WALL, siding_mat)
    eave_z = FLOOR + WALL
    for wall in ("garage_front", "garage_side", "garage_back"):
        siding(walls, wall, GARAGE_WALL, siding_mat)
    walls.finish(col)

    trim = Mesh("Trim")
    for wall in ("front", "back", "left", "right"):
        _, _, _, length = frame_of(wall)
        trim_box(trim, wall, 0.0, 0.14, 0.0, WALL, trim_mat)
        trim_box(trim, wall, length - 0.14, length, 0.0, WALL, trim_mat)
        trim_box(trim, wall, 0.0, length, WALL - 0.22, WALL, trim_mat)
        trim_box(trim, wall, 0.0, length, 2.85, 2.97, trim_mat)
    for wall in ("garage_front", "garage_side"):
        _, _, _, length = frame_of(wall)
        trim_box(trim, wall, 0.0, 0.14, 0.0, GARAGE_WALL, trim_mat)
        trim_box(trim, wall, length - 0.14, length, 0.0, GARAGE_WALL, trim_mat)
        trim_box(trim, wall, 0.0, length, GARAGE_WALL - 0.2, GARAGE_WALL, trim_mat)

    glass = Mesh("WindowGlass")
    glass.mat = glass_mat
    shutters = Mesh("Shutters")
    index = 0
    for name, centre, sill, width, height in WINDOWS:
        for a, b, bottom, top in openings_on(name):
            if abs((a + b) / 2.0 - _along(name, centre)) < 0.01 and abs(bottom - sill) < 0.01:
                window(trim, glass, name, a, b, bottom, top, trim_mat, sash_mat, trim_mat, index,
                       (shutters, shutter_mat) if name == "front" else None)
                index += 1
    glass.finish(col)
    shutters.finish(col)

    door = Mesh("Doors")
    origin, run, out, length = frame_of("front")
    along = DOOR[0] + length / 2.0
    a, b = along - DOOR[1] / 2.0, along + DOOR[1] / 2.0
    trim_box(trim, "front", a - TRIM, a, 0.0, DOOR[2] + TRIM, trim_mat)
    trim_box(trim, "front", b, b + TRIM, 0.0, DOOR[2] + TRIM, trim_mat)
    trim_box(trim, "front", a - TRIM, b + TRIM, DOOR[2], DOOR[2] + TRIM + 0.02, trim_mat)
    front_door(door, origin, run, out, a, b, door_mat, door_glass_mat, brass_mat, col)
    origin, run, out, length = frame_of("garage_front")
    ga = GARAGE_W / 2.0 - GARAGE_DOOR[0] / 2.0
    gb = GARAGE_W / 2.0 + GARAGE_DOOR[0] / 2.0
    for panel in range(4):
        z0 = panel * GARAGE_DOOR[1] / 4.0
        z1 = z0 + GARAGE_DOOR[1] / 4.0 - 0.012
        p = origin + run * ga + Vector((0, 0, z0)) - out * 0.08
        q = origin + run * gb + Vector((0, 0, z1)) - out * 0.03
        _box_out(door, p, q, out, 0.05, garage_mat)
        wide = (gb - ga) / 8.0
        for i in range(8):
            p = origin + run * (ga + i * wide + 0.05) + Vector((0, 0, z0 + 0.07)) - out * 0.03
            q = origin + run * (ga + (i + 1) * wide - 0.05) + Vector((0, 0, z1 - 0.07)) \
                - out * 0.03
            _box_out(door, p, q, out, 0.01, garage_mat)
    trim_box(trim, "garage_front", ga - TRIM, ga, 0.0, GARAGE_DOOR[1] + TRIM, trim_mat)
    trim_box(trim, "garage_front", gb, gb + TRIM, 0.0, GARAGE_DOOR[1] + TRIM, trim_mat)
    trim_box(trim, "garage_front", ga - TRIM, gb + TRIM, GARAGE_DOOR[1], GARAGE_DOOR[1] + TRIM,
             trim_mat)
    origin, run, out, length = frame_of("garage_side")
    along = SIDE_DOOR[0] + GARAGE_D
    p = origin + run * (along - SIDE_DOOR[1] / 2.0) - out * 0.05
    q = origin + run * (along + SIDE_DOOR[1] / 2.0) + Vector((0, 0, SIDE_DOOR[2])) - out * 0.01
    _box_out(door, p, q, out, 0.04, garage_mat)
    door.finish(col)

    porch = Mesh("Porch")
    porch.box((PORCH_FROM, 0.0, FLOOR - 0.12), (PORCH_TO, PORCH_DEPTH, FLOOR), deck_mat)
    porch.box((PORCH_FROM, PORCH_DEPTH - 0.05, -0.1), (PORCH_TO, PORCH_DEPTH, FLOOR - 0.12),
              found_mat)
    step_x = DOOR[0]
    for step in range(2):
        top = FLOOR - FLOOR / 3.0 * (step + 1)
        porch.box((step_x - 0.75, PORCH_DEPTH + step * 0.28, -0.05),
                  (step_x + 0.75, PORCH_DEPTH + (step + 1) * 0.28, top), deck_mat)
    for x in (PORCH_FROM + 0.1, step_x - 0.85, step_x + 0.85, PORCH_TO - 0.1):
        porch.box((x - 0.07, PORCH_DEPTH - 0.2, FLOOR), (x + 0.07, PORCH_DEPTH - 0.06,
                                                        FLOOR + PORCH_HIGH), trim_mat)
    for x0, x1 in ((PORCH_FROM + 0.17, step_x - 0.92), (step_x + 0.92, PORCH_TO - 0.17)):
        porch.box((x0, PORCH_DEPTH - 0.16, FLOOR + 0.9), (x1, PORCH_DEPTH - 0.1, FLOOR + 0.96),
                  trim_mat)
        porch.box((x0, PORCH_DEPTH - 0.16, FLOOR + 0.1), (x1, PORCH_DEPTH - 0.1, FLOOR + 0.16),
                  trim_mat)
        n = int((x1 - x0) / 0.12)
        for i in range(n):
            bx = x0 + (i + 0.5) * (x1 - x0) / n
            porch.box((bx - 0.018, PORCH_DEPTH - 0.145, FLOOR + 0.16), (bx + 0.018,
                                                                       PORCH_DEPTH - 0.115,
                                                                       FLOOR + 0.9), trim_mat)
    porch.box((PORCH_FROM, 0.0, FLOOR + PORCH_HIGH), (PORCH_TO, PORCH_DEPTH,
                                                     FLOOR + PORCH_HIGH + 0.2), trim_mat)
    porch.finish(col)
    porch_roof = Mesh("PorchRoof")
    low = FLOOR + PORCH_HIGH + 0.2
    rise = 0.55
    courses = 12
    for c in range(courses):
        k0, k1 = c / courses, (c + 1) / courses
        y0 = PORCH_DEPTH + 0.3 - (PORCH_DEPTH + 0.3) * k0
        y1 = PORCH_DEPTH + 0.3 - (PORCH_DEPTH + 0.3) * k1
        z0 = low + rise * k0
        z1 = low + rise * k1
        porch_roof.quad([(PORCH_FROM - 0.2, y0, z0 + 0.012), (PORCH_TO + 0.2, y0, z0 + 0.012),
                         (PORCH_TO + 0.2, y1, z1), (PORCH_FROM - 0.2, y1, z1)], shingle_mat,
                        [(PORCH_FROM, c), (PORCH_TO, c), (PORCH_TO, c + 1), (PORCH_FROM, c + 1)],
                        flip=True)
    porch_roof.box((PORCH_FROM - 0.2, PORCH_DEPTH + 0.27, low - 0.18),
                   (PORCH_TO + 0.2, PORCH_DEPTH + 0.3, low + 0.02), trim_mat)
    porch_roof.finish(col)

    roofs = Mesh("Roof")
    rise_main = roof(roofs, -half, half, 0.0, -DEPTH, eave_z, PITCH, shingle_mat, trim_mat,
                     trim_mat)
    garage_eave = FLOOR * 0.3 + GARAGE_WALL
    rise_garage = roof(roofs, gx0, -half, -GARAGE_BACK, -GARAGE_BACK - GARAGE_D, garage_eave,
                       GARAGE_PITCH, shingle_mat, trim_mat, trim_mat, along_x=False)
    roofs.finish(col)
    gables = Mesh("Gables")
    gable_infill(gables, "left", WALL, rise_main, siding_mat)
    gable_infill(gables, "right", WALL, rise_main, siding_mat)
    gables.finish(col)
    garage_gable = Mesh("GarageGable")
    siding(garage_gable, "garage_front", GARAGE_WALL, siding_mat, gable=rise_garage)
    garage_gable.finish(col)

    gutters = Mesh("Gutters")
    for side in (1.0, -1.0):
        y = -DEPTH / 2.0 + side * (DEPTH / 2.0 + EAVE_OUT)
        gutters.box((-half - GABLE_OUT, min(y, y + side * 0.12), eave_z - EAVE_OUT
                     * math.tan(PITCH) - 0.32), (half + GABLE_OUT, max(y, y + side * 0.12),
                                                eave_z - EAVE_OUT * math.tan(PITCH) - 0.2),
                    metal_mat)
    for x, y in ((half - 0.05, 0.25), (half - 0.05, -DEPTH - 0.25), (-half + 0.05, -DEPTH - 0.25)):
        gutters.box((x - 0.04, y - 0.04, 0.05), (x + 0.04, y + 0.04, eave_z - 0.3), metal_mat)
    gutters.finish(col)

    chimney = Mesh("Chimney")
    cx = -half + 1.2
    chimney.box((cx - 0.45, -DEPTH / 2.0 - 0.4, eave_z + rise_main * 0.4),
                (cx + 0.45, -DEPTH / 2.0 + 0.4, eave_z + rise_main + 0.9), brick_mat, scale=2.0)
    chimney.box((cx - 0.5, -DEPTH / 2.0 - 0.45, eave_z + rise_main + 0.9),
                (cx + 0.5, -DEPTH / 2.0 + 0.45, eave_z + rise_main + 1.0), found_mat)
    chimney.finish(col)

    lantern(col, DOOR[0] + 0.8, lamp_mat, lamp_glass_mat)
    trim.finish(col)
    return col


def front_door(mesh, origin, run, out, a, b, paint, glass_mat, brass, col):
    """A Craftsman front door in its opening from a to b along the front: a slab set back in the
    wall, its stiles and rails standing proud, a lite of three panes (its glass named "DoorGlass")
    over a shelf on small dentils, two tall raised panels under it, a brass knob, a deadbolt and a
    kick plate."""
    height = DOOR[2]

    def at(s, z, o):
        return origin + run * s + Vector((0, 0, z)) + out * o

    _box_out(mesh, at(a, 0.0, -0.06), at(b, height, -0.06), out, 0.045, paint)
    face = -0.015
    stile = 0.11
    middle = (a + b) / 2.0
    for s0, s1, z0, z1 in [(a, a + stile, 0.0, height), (b - stile, b, 0.0, height),
                           (a, b, 0.0, 0.22), (a, b, 1.24, 1.32), (a, b, height - 0.11, height),
                           (middle - 0.04, middle + 0.04, 0.22, 1.24)]:
        _box_out(mesh, at(s0, z0, face), at(s1, z1, face), out, 0.012, paint)
    for s0, s1 in [(a + stile, middle - 0.04), (middle + 0.04, b - stile)]:
        _box_out(mesh, at(s0 + 0.035, 0.255, face), at(s1 - 0.035, 1.205, face), out, 0.008,
                 paint)
    lite = Mesh("DoorLite")
    lo, hi = 1.32, height - 0.11
    p0, p1 = at(a + stile, lo, face + 0.002), at(b - stile, lo, face + 0.002)
    up = Vector((0, 0, hi - lo))
    lite.quad([p0, p0 + up, p1 + up, p1], glass_mat, [(0, 2), (0, 3), (1, 3), (1, 2)])
    lite.finish(col)
    third = (b - a - stile * 2.0) / 3.0
    for k in (1, 2):
        s = a + stile + third * k
        _box_out(mesh, at(s - 0.0125, lo, face), at(s + 0.0125, hi, face), out, 0.01, paint)
    _box_out(mesh, at(a + 0.05, 1.27, face), at(b - 0.05, 1.31, face), out, 0.05, paint)
    for k in range(7):
        s = a + stile + (b - a - stile * 2.0) * (k + 0.5) / 7.0
        _box_out(mesh, at(s - 0.015, 1.235, face), at(s + 0.015, 1.27, face), out, 0.03, paint)
    _box_out(mesh, at(a + 0.02, 0.01, -0.003), at(b - 0.02, 0.2, -0.003), out, 0.003, brass)
    knob = at(b - 0.075, 0.95, 0.0)
    _box_out(mesh, knob + Vector((0, 0, -0.035)) - run * 0.02, knob + Vector((0, 0, 0.035))
             + run * 0.02, out, 0.008, brass)
    sphere = bmesh.ops.create_uvsphere(mesh.bm, u_segments=10, v_segments=6, radius=0.028,
                                       matrix=Matrix.Translation(knob + out * 0.055))
    neck = bmesh.ops.create_cone(mesh.bm, cap_ends=True, segments=8, radius1=0.012,
                                 radius2=0.012, depth=0.05,
                                 matrix=Matrix.Translation(knob + out * 0.03)
                                 @ _turn_to(out))
    bolt = bmesh.ops.create_cone(mesh.bm, cap_ends=True, segments=10, radius1=0.022,
                                 radius2=0.02, depth=0.018,
                                 matrix=Matrix.Translation(at(b - 0.075, 1.12, 0.009))
                                 @ _turn_to(out))
    slot = mesh.slot(brass)
    for made in (sphere, neck, bolt):
        for face_ in {f for v in made["verts"] for f in v.link_faces}:
            face_.material_index = slot


def _turn_to(direction):
    """A rotation turning +z toward `direction` (for bmesh's cones, made along z)."""
    return Vector((0, 0, 1)).rotation_difference(direction).to_matrix().to_4x4()


def lantern(col, x, metal, glass_mat):
    """The porch's lantern on the front wall at x along it: a back plate, an arm, a cage of four
    posts round its seeded glass, a base and a stepped cap."""
    lamp = Mesh("PorchLamp")
    base = FLOOR + 1.7
    wall = BUTT
    lamp.box((x - 0.07, wall, base + 0.02), (x + 0.07, wall + 0.017, base + 0.32), metal)
    lamp.box((x - 0.015, wall + 0.017, base + 0.26), (x + 0.015, 0.1, base + 0.29), metal)
    cy = 0.17
    lamp.box((x - 0.08, cy - 0.08, base), (x + 0.08, cy + 0.08, base + 0.02), metal)
    for dx in (-0.068, 0.068):
        for dy in (-0.068, 0.068):
            lamp.box((x + dx - 0.007, cy + dy - 0.007, base + 0.02),
                     (x + dx + 0.007, cy + dy + 0.007, base + 0.25), metal)
    lamp.box((x - 0.064, cy - 0.064, base + 0.02), (x + 0.064, cy + 0.064, base + 0.25),
             glass_mat)
    lamp.box((x - 0.095, cy - 0.095, base + 0.25), (x + 0.095, cy + 0.095, base + 0.28), metal)
    lamp.box((x - 0.05, cy - 0.05, base + 0.28), (x + 0.05, cy + 0.05, base + 0.32), metal)
    lamp.finish(col)


def _along(wall, centre):
    _, _, _, length = frame_of(wall)
    if wall in ("front", "back", "garage_front"):
        return centre + length / 2.0
    if wall == "right":
        return -centre
    if wall == "garage_side":
        return centre + GARAGE_D
    return centre + length


def export(col):
    OUT.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in col.objects:
        obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_animations=False, export_cameras=False, export_lights=False)
    faces = sum(len(o.data.polygons) for o in col.objects if o.type == "MESH")
    print("HOUSE: %d objects, %d faces, written to %s" % (len(col.objects), faces, OUT))


if __name__ == "__main__":
    export(build())
