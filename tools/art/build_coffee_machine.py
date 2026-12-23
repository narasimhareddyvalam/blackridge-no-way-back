"""Build the drivers' room's coffee machine, in Blender (2026-12-20; the author: "the coffee
machine doesnt look like coffee machine, improve it"). Made for this game by Claude Code; nothing
in it is downloaded.

coffee_machine/coffee_machine.glb: a freestanding hot-drinks vending machine of the kind that
stands in a freight depot's drivers' room, after Necta's Kikko Max Classic (N&W Global Vending's
sheet L250F0,
https://newebcdn-necta.evocagroup.com/sites/necta/files/2019-06/KIKKO%20MAX%20CLASSIC_FRA_0.pdf):
"HAUTEUR 1830 MM" (on feet adjustable +10/-10 mm), "LARGEUR 540 MM", "PROFONDEUR 650 MM"; 16
selections and a sugar preselection ("16 + 1"); a tilted alphanumeric display of 4 lines of 20
characters; a coin changer or validator, a note reader and a cashless key or card reader; cups
70-71 mm across; the cup compartment's light (its "kit eclairage receptacle a gobelets"). Its
buttons are labelled with the sheet's 16 drinks for the espresso version (ES 6), in English:
espresso, long espresso, espresso with milk, macchiato, cappuccino, chocolate, strong chocolate,
chocolate with milk, decaf, decaf long, decaf with milk, decaf cappuccino, lemon tea, hot milk, cup
only, hot water. The layout follows the sheet's photograph: a black door on a grey cabinet with an
aluminium edge, two columns of eight lit drink labels each with its round button, the cup
compartment under them, a picture panel under that, and a narrow black column at the right with
the display, the coin slot and its reject button, the card reader, the sugar buttons and the round
coin return; a black plinth on four feet; a lock in the door.

Claude Code's choices, which the sheet does not give: the size and place of every part on the
front; the brand-free lit sign "COFFEE" over "HOT DRINKS" where the maker's picture and name are;
the steaming cup and "TAKE A BREAK" on the lower panel (the sheet's photograph has a cup and
"BREAK" there); the colours; the display's words and the price list's prices; the cup
compartment's size (0.26 x 0.22 m, 0.15 m deep, its floor 0.80 m up) with its drip grille and
three nozzles. Lettering is geometry, in Barlow Condensed SemiBold, the HUD's own font (ASSETS.md,
section 7), so the model carries no texture. Every lit part glows by emission; there is no light
in it.

Units are metres; z is up here (glTF's y in Godot), x stays x. The front faces -y (Godot's +z) and
the origin is on the floor under the footprint's middle. Its objects: CoffeeMachineCabinet,
CoffeeMachineSign, CoffeeMachinePanel (the drink labels and buttons), CoffeeMachineCupBay,
CoffeeMachinePayment and CoffeeMachineGraphic, each with its origin at the machine's.

Run from the repository root (it writes
game/features/environments/industrial_loop/art/coffee_machine/):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/build_coffee_machine.py
"""

import math
import pathlib

import bmesh
import bpy
from mathutils import Vector

OUT = pathlib.Path("game/features/environments/industrial_loop/art/coffee_machine")
FONT = pathlib.Path("game/features/ui/driving_hud/fonts/barlow_condensed_semibold.ttf")

# The sheet's size; the feet, the plinth's top, the door's face and the cabinet's front behind it.
HIGH = 1.83
WIDE = 0.54
DEEP = 0.65
HALF = WIDE / 2.0
FRONT = -DEEP / 2.0
BACK = DEEP / 2.0
FEET = 0.02
PLINTH = 0.10
FACE = FRONT + 0.008
BODY = FACE + 0.02
TOP = HIGH - 0.004
# The front's columns: the main panel's span (x) and the payment column's; the sign, the drink
# labels' rows, the cup compartment and the picture panel (z).
MAIN = (-0.248, 0.118)
COLUMN = (0.130, 0.264)
SIGN = (1.585, 1.800)
ROWS = (1.065, 1.565)
BAY_X = (-0.200, 0.060)
BAY_Z = (0.800, 1.020)
BAY_DEEP = 0.15
PICTURE = (0.130, 0.770)
DRINKS = (("ESPRESSO", "LONG ESPRESSO", "ESPRESSO WITH MILK", "MACCHIATO", "CAPPUCCINO",
           "CHOCOLATE", "STRONG CHOCOLATE", "CHOCOLATE WITH MILK"),
          ("DECAF", "DECAF LONG", "DECAF WITH MILK", "DECAF CAPPUCCINO", "LEMON TEA", "HOT MILK",
           "CUP ONLY", "HOT WATER"))
PRICES = ("ESPRESSO  $1.00", "CAPPUCCINO  $1.25", "CHOCOLATE  $1.25", "TEA  $0.90")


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


class Mesh:
    """One object built from boxes, prisms, discs, flat shapes and lettering, a material per face;
    each face wound to face out."""

    def __init__(self, name):
        self.name = name
        self.bm = bmesh.new()
        self.materials = []

    def slot(self, mat):
        if mat not in self.materials:
            self.materials.append(mat)
        return self.materials.index(mat)

    def face(self, points, mat):
        verts = [self.bm.verts.new(Vector(p)) for p in points]
        face = self.bm.faces.new(verts)
        face.material_index = self.slot(mat)
        return face

    def box(self, lo, hi, mat, skip=()):
        x0, y0, z0 = lo
        x1, y1, z1 = hi
        p = ((x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0),
             (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))
        sides = {"bottom": (0, 3, 2, 1), "top": (4, 5, 6, 7), "front": (0, 1, 5, 4),
                 "right": (1, 2, 6, 5), "back": (2, 3, 7, 6), "left": (3, 0, 4, 7)}
        for side, quad in sides.items():
            if side not in skip:
                self.face([p[i] for i in quad], mat)

    def front_quad(self, x0, x1, z0, z1, y, mat):
        """A flat rectangle facing the front (-y) at depth y."""
        self.face(((x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)), mat)

    def front_shape(self, outline, y, mat):
        """A flat shape facing the front, its outline (x, z) going anticlockwise as seen from the
        front."""
        self.face([(x, y, z) for x, z in outline], mat)

    def prism(self, outline, z0, z1, mat, open_last=False):
        """An upright prism over `outline` (x, y), anticlockwise from above, capped; with
        `open_last`, the side from its last point back to its first left open."""
        low = [self.bm.verts.new((x, y, z0)) for x, y in outline]
        high = [self.bm.verts.new((x, y, z1)) for x, y in outline]
        index = self.slot(mat)
        for i in range(len(outline) - (1 if open_last else 0)):
            j = (i + 1) % len(outline)
            self.bm.faces.new((low[i], low[j], high[j], high[i])).material_index = index
        self.bm.faces.new(list(reversed(low))).material_index = index
        self.bm.faces.new(high).material_index = index

    def disc(self, x, z, radius, y, depth, mat, sides=20, rim=None):
        """A round boss on the front: a short cylinder from depth y + depth out to y."""
        ring = [(x + math.cos(2.0 * math.pi * i / sides) * radius,
                 z + math.sin(2.0 * math.pi * i / sides) * radius) for i in range(sides)]
        outer = [self.bm.verts.new((px, y, pz)) for px, pz in ring]
        inner = [self.bm.verts.new((px, y + depth, pz)) for px, pz in ring]
        index = self.slot(rim or mat)
        for i in range(sides):
            j = (i + 1) % sides
            self.bm.faces.new((inner[i], inner[j], outer[j], outer[i])).material_index = index
        self.bm.faces.new(outer).material_index = self.slot(mat)

    def strip(self, points, width, y, mat):
        """A flat band `width` wide along the polyline `points` (x, z), facing the front."""
        for (ax, az), (bx, bz) in zip(points, points[1:]):
            dx, dz = bx - ax, bz - az
            length = math.hypot(dx, dz)
            nx, nz = -dz / length * width / 2.0, dx / length * width / 2.0
            self.front_shape(((ax - nx, az - nz), (bx - nx, bz - nz), (bx + nx, bz + nz),
                              (ax + nx, az + nz)), y, mat)

    def text(self, words, centre, height, mat, widest=None, right=(1.0, 0.0, 0.0),
             up=(0.0, 0.0, 1.0), detail=2):
        """`words` in capitals `height` tall (narrowed to `widest` if longer), centred on `centre`
        on a plane whose right and up are given (the front's by default), as flat letters."""
        curve = bpy.data.curves.new("Lettering", "FONT")
        curve.body = words
        curve.font = LETTERS[0]
        curve.size = 1.0
        curve.resolution_u = detail
        holder = bpy.data.objects.new("Lettering", curve)
        bpy.context.scene.collection.objects.link(holder)
        graph = bpy.context.evaluated_depsgraph_get()
        shape = bpy.data.meshes.new_from_object(holder.evaluated_get(graph))
        xs = [v.co.x for v in shape.vertices]
        ys = [v.co.y for v in shape.vertices]
        cx, cy = (min(xs) + max(xs)) / 2.0, (min(ys) + max(ys)) / 2.0
        scale = height / max(max(ys) - min(ys), 1e-6)
        if widest is not None and (max(xs) - min(xs)) * scale > widest:
            scale = widest / (max(xs) - min(xs))
        right, up, centre = Vector(right), Vector(up), Vector(centre)
        made = [self.bm.verts.new(centre + right * (v.co.x - cx) * scale
                                  + up * (v.co.y - cy) * scale) for v in shape.vertices]
        index = self.slot(mat)
        for poly in shape.polygons:
            face = self.bm.faces.new([made[i] for i in poly.vertices])
            face.material_index = index
        bpy.data.objects.remove(holder)
        bpy.data.curves.remove(curve)
        bpy.data.meshes.remove(shape)

    def finish(self, collection):
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        for mat in self.materials:
            mesh.materials.append(mat)
        obj = bpy.data.objects.new(self.name, mesh)
        collection.objects.link(obj)
        return obj


LETTERS = []


def rounded(x0, x1, y0, y1, radius, steps=4):
    """A rectangle's outline (x, y) with its corners rounded, anticlockwise from above."""
    corners = ((x1 - radius, y0 + radius, -90.0), (x1 - radius, y1 - radius, 0.0),
               (x0 + radius, y1 - radius, 90.0), (x0 + radius, y0 + radius, 180.0))
    outline = []
    for cx, cy, start in corners:
        for k in range(steps + 1):
            a = math.radians(start + 90.0 * k / steps)
            outline.append((cx + math.cos(a) * radius, cy + math.sin(a) * radius))
    return outline


def ellipse(cx, cz, rx, rz, sides=32, start=0.0, end=360.0):
    span = end - start
    count = sides if span >= 360.0 else sides + 1
    return [(cx + math.cos(math.radians(start + span * i / sides)) * rx,
             cz + math.sin(math.radians(start + span * i / sides)) * rz) for i in range(count)]


def cabinet(collection, m):
    shell = Mesh("CoffeeMachineCabinet")
    shell.prism(rounded(-HALF, HALF, BODY, BACK, 0.014), PLINTH, TOP, m["casing"],
                open_last=True)
    shell.prism(rounded(-HALF + 0.004, HALF - 0.004, BODY + 0.004, BACK - 0.004, 0.012), TOP,
                HIGH, m["casing"])
    shell.box((-HALF + 0.015, FACE + 0.02, FEET), (HALF - 0.015, BACK - 0.02, PLINTH),
              m["plinth"])
    for x in (-HALF + 0.05, HALF - 0.05):
        for y in (FACE + 0.06, BACK - 0.06):
            shell.prism([(x + math.cos(a) * 0.022, y + math.sin(a) * 0.022)
                         for a in (2.0 * math.pi * i / 12 for i in range(12))], 0.0, FEET,
                        m["plinth"])
    door = (-HALF + 0.002, HALF - 0.002)
    low, high = PLINTH + 0.004, TOP
    shell.box((door[0], FACE, low), (door[1], BODY, BAY_Z[0]), m["door"], skip=("top",))
    shell.box((door[0], FACE, BAY_Z[1]), (door[1], BODY, high), m["door"], skip=("bottom",))
    shell.box((door[0], FACE, BAY_Z[0]), (BAY_X[0], BODY, BAY_Z[1]), m["door"],
              skip=("right", "top", "bottom"))
    shell.box((BAY_X[1], FACE, BAY_Z[0]), (door[1], BODY, BAY_Z[1]), m["door"],
              skip=("left", "top", "bottom"))
    shell.box((-HALF, FACE - 0.004, low), (-HALF + 0.018, BODY, high), m["aluminium"])
    shell.box((COLUMN[0] - 0.008, FACE - 0.002, low), (COLUMN[0] - 0.003, FACE, high),
              m["aluminium"])
    shell.box((COLUMN[0], FACE - 0.001, low), (COLUMN[1], FACE, high), m["column"])
    shell.disc(-0.226, 0.920, 0.012, FACE - 0.005, 0.005, m["chrome"])
    shell.front_quad(-0.229, -0.223, 0.914, 0.926, FACE - 0.0055, m["ink"])
    shell.finish(collection)


def sign(collection, m):
    lit = Mesh("CoffeeMachineSign")
    x0, x1 = MAIN[0] + 0.006, MAIN[1] - 0.006
    z0, z1 = SIGN
    lit.box((x0 - 0.004, FACE - 0.003, z0 - 0.004), (x1 + 0.004, FACE, z1 + 0.004),
            m["aluminium"], skip=("back",))
    lit.front_quad(x0, x1, z0, z1, FACE - 0.0035, m["sign"])
    middle = (x0 + x1) / 2.0
    lit.text("COFFEE", (middle, FACE - 0.005, z0 + 0.128), 0.092, m["letters"], x1 - x0 - 0.04,
             detail=4)
    lit.text("HOT DRINKS", (middle, FACE - 0.005, z0 + 0.040), 0.030, m["letters"], detail=3)
    lit.finish(collection)


def panel(collection, m):
    lit = Mesh("CoffeeMachinePanel")
    z0, z1 = ROWS
    lit.box((MAIN[0], FACE - 0.002, z0 - 0.012), (MAIN[1], FACE, z1 + 0.010), m["bezel"],
            skip=("back",))
    pitch = (z1 - z0) / 8.0
    columns = ((MAIN[0] + 0.010, MAIN[0] + 0.150), (MAIN[0] + 0.186, MAIN[0] + 0.326))
    for column, (x0, x1) in enumerate(columns):
        for row, drink in enumerate(DRINKS[column]):
            top = z1 - row * pitch - 0.006
            bottom = top - pitch + 0.014
            lit.front_quad(x0, x1, bottom, top, FACE - 0.0025, m["label"])
            lit.text(drink, ((x0 + x1) / 2.0, FACE - 0.0032, (bottom + top) / 2.0), 0.017,
                     m["ink"], x1 - x0 - 0.016)
            lit.disc(x1 + 0.019, (bottom + top) / 2.0, 0.0115, FACE - 0.007, 0.005, m["chrome"])
            lit.disc(x1 + 0.019, (bottom + top) / 2.0, 0.004, FACE - 0.0075, 0.0005, m["led"])
    lit.finish(collection)


def cup_bay(collection, m):
    bay = Mesh("CoffeeMachineCupBay")
    x0, x1 = BAY_X
    z0, z1 = BAY_Z
    back = FACE + BAY_DEEP
    bay.face(((x0, back, z0), (x1, back, z0), (x1, back, z1), (x0, back, z1)), m["bay_light"])
    bay.face(((x0, FACE, z0), (x1, FACE, z0), (x1, back, z0), (x0, back, z0)), m["steel"])
    bay.face(((x0, back, z1), (x1, back, z1), (x1, FACE, z1), (x0, FACE, z1)), m["steel"])
    bay.face(((x0, back, z0), (x0, back, z1), (x0, FACE, z1), (x0, FACE, z0)), m["steel"])
    bay.face(((x1, FACE, z0), (x1, FACE, z1), (x1, back, z1), (x1, back, z0)), m["steel"])
    bay.face(((x0, FACE + 0.004, z1 - 0.012), (x1, FACE + 0.004, z1 - 0.012),
              (x1, FACE + 0.004, z1), (x0, FACE + 0.004, z1)), m["bay_light"])
    bay.box((x0 + 0.008, FACE + 0.01, z0), (x1 - 0.008, back - 0.01, z0 + 0.012), m["tray"])
    for k in range(9):
        x = x0 + 0.02 + k * (x1 - x0 - 0.04) / 8.0
        bay.box((x - 0.003, FACE + 0.012, z0 + 0.012), (x + 0.003, back - 0.012, z0 + 0.018),
                m["steel"])
    middle = (x0 + x1) / 2.0
    for k, dx in enumerate((-0.018, 0.0, 0.018)):
        bay.prism([(middle + dx + math.cos(a) * 0.005, back - 0.05 + math.sin(a) * 0.005)
                   for a in (2.0 * math.pi * i / 10 for i in range(10))], z1 - 0.05 - 0.008 * k,
                  z1, m["steel"])
    rim = 0.012
    bay.box((x0 - rim, FACE - 0.004, z0 - rim), (x1 + rim, FACE, z0), m["chrome"], skip=("back",))
    bay.box((x0 - rim, FACE - 0.004, z1), (x1 + rim, FACE, z1 + rim), m["chrome"], skip=("back",))
    bay.box((x0 - rim, FACE - 0.004, z0), (x0, FACE, z1), m["chrome"], skip=("back",))
    bay.box((x1, FACE - 0.004, z0), (x1 + rim, FACE, z1), m["chrome"], skip=("back",))
    bay.finish(collection)


def payment(collection, m):
    pay = Mesh("CoffeeMachinePayment")
    x0, x1 = COLUMN[0] + 0.012, COLUMN[1] - 0.012
    middle = (x0 + x1) / 2.0
    pay.front_quad(x0, x1, 1.585, 1.800, FACE - 0.0015, m["label"])
    pay.text("PRICES", (middle, FACE - 0.002, 1.775), 0.016, m["ink"])
    for k, line in enumerate(PRICES):
        pay.text(line, (middle, FACE - 0.002, 1.735 - k * 0.04), 0.012, m["ink"], x1 - x0 - 0.012)
    top, bottom = 1.520, 1.450
    pay.box((x0, FACE - 0.002, bottom - 0.01), (x1, FACE, top + 0.01), m["bezel"], skip=("back",))
    a = Vector((x0 + 0.006, FRONT + 0.0005, bottom))
    b = Vector((x1 - 0.006, FRONT + 0.0005, bottom))
    c = Vector((x1 - 0.006, FACE - 0.002, top))
    d = Vector((x0 + 0.006, FACE - 0.002, top))
    pay.face((a, b, c, d), m["display"])
    pay.face(((a.x, FACE - 0.002, bottom), (b.x, FACE - 0.002, bottom), b, a), m["bezel"])
    pay.face(((a.x, FACE - 0.002, bottom), a, d), m["bezel"])
    pay.face((b, (b.x, FACE - 0.002, bottom), c), m["bezel"])
    tilt = (d - a).normalized()
    centre = (a + c) / 2.0 + (b - a).cross(d - a).normalized() * 0.0006
    pay.text("SELECT DRINK", centre + tilt * 0.012, 0.010, m["ink"], right=(1.0, 0.0, 0.0),
             up=tuple(tilt))
    pay.text("CREDIT $0.00", centre - tilt * 0.014, 0.010, m["ink"], right=(1.0, 0.0, 0.0),
             up=tuple(tilt))
    pay.box((middle - 0.042, FACE - 0.004, 1.335), (middle + 0.004, FACE, 1.415), m["chrome"],
            skip=("back",))
    pay.front_quad(middle - 0.021, middle - 0.017, 1.355, 1.395, FACE - 0.0045, m["ink"])
    pay.disc(middle + 0.030, 1.375, 0.013, FACE - 0.007, 0.007, m["chrome"])
    pay.text("COINS", (middle - 0.019, FACE - 0.0015, 1.322), 0.009, m["white"])
    pay.box((middle - 0.040, FACE - 0.007, 1.205), (middle + 0.040, FACE, 1.290), m["reader"],
            skip=("back",))
    pay.front_quad(middle - 0.030, middle + 0.030, 1.276, 1.281, FACE - 0.0075, m["led"])
    for k in range(3):
        pay.strip(ellipse(middle, 1.228, 0.008 + k * 0.007, 0.008 + k * 0.007, 8, -50.0, 50.0),
                  0.0025, FACE - 0.0075, m["white"])
    pay.text("CARD", (middle, FACE - 0.0015, 1.192), 0.009, m["white"])
    pay.text("SUGAR", (middle, FACE - 0.0015, 1.150), 0.010, m["white"])
    for k, glyph in enumerate(("-", "+")):
        x = middle + (k - 0.5) * 0.05
        pay.box((x - 0.016, FACE - 0.006, 1.095), (x + 0.016, FACE, 1.135), m["chrome"],
                skip=("back",))
        pay.text(glyph, (x, FACE - 0.0065, 1.115), 0.014 if glyph == "+" else 0.003, m["ink"])
    for k in range(5):
        pay.front_quad(middle - 0.018 + k * 0.009, middle - 0.013 + k * 0.009, 1.078, 1.084,
                       FACE - 0.0015, m["led"] if k < 2 else m["ink"])
    pay.disc(middle, 0.540, 0.038, FACE - 0.008, 0.008, m["chrome"])
    pay.disc(middle, 0.540, 0.026, FACE - 0.0085, 0.0005, m["ink"])
    pay.text("COIN RETURN", (middle, FACE - 0.0015, 0.480), 0.009, m["white"])
    pay.finish(collection)


def graphic(collection, m):
    art = Mesh("CoffeeMachineGraphic")
    x0, x1 = MAIN[0] + 0.006, MAIN[1] - 0.006
    z0, z1 = PICTURE
    art.box((x0 - 0.004, FACE - 0.002, z0 - 0.004), (x1 + 0.004, FACE, z1 + 0.004),
            m["aluminium"], skip=("back",))
    art.front_quad(x0, x1, z0, z1, FACE - 0.0025, m["picture"])
    cx = (x0 + x1) / 2.0 - 0.012
    y = FACE - 0.003
    art.front_shape(ellipse(cx, 0.355, 0.125, 0.022), y, m["cup"])
    art.front_shape(ellipse(cx, 0.355, 0.085, 0.012), y - 0.0003, m["shade"])
    body = [(cx - 0.090, 0.545), (cx - 0.090, 0.430)] \
        + ellipse(cx, 0.430, 0.090, 0.068, 16, 180.0, 360.0)[1:-1] \
        + [(cx + 0.090, 0.430), (cx + 0.090, 0.545)]
    art.front_shape(body, y - 0.0005, m["cup"])
    art.front_shape(ellipse(cx, 0.545, 0.090, 0.022), y - 0.0007, m["cup"])
    art.front_shape(ellipse(cx, 0.545, 0.078, 0.016), y - 0.0009, m["crema"])
    art.front_shape(ellipse(cx, 0.546, 0.060, 0.010), y - 0.0011, m["coffee"])
    handle = ellipse(cx + 0.105, 0.475, 0.032, 0.040, 16, -90.0, 90.0)
    art.strip(handle, 0.014, y - 0.0005, m["cup"])
    for k, dx in enumerate((-0.040, 0.0, 0.040)):
        wisp = [(cx + dx + 0.012 * math.sin(t * 2.2 * math.pi + k), 0.585 + t * 0.130)
                for t in (i / 12.0 for i in range(13))]
        art.strip(wisp, 0.008, y - 0.0005, m["cup"])
    art.text("TAKE A BREAK", (cx + 0.012, y - 0.0012, 0.215), 0.042, m["cup"], x1 - x0 - 0.05,
             detail=3)
    art.text("FRESHLY MADE, CUP BY CUP", (cx + 0.012, y - 0.0012, 0.170), 0.014, m["crema"])
    art.finish(collection)


def build(collection):
    m = {
        "casing": material("CoffeeMachineCasing", (0.24, 0.25, 0.26), 0.45, 0.6),
        "door": material("CoffeeMachineDoor", (0.025, 0.025, 0.03), 0.3, 0.2),
        "column": material("CoffeeMachineColumn", (0.05, 0.05, 0.055), 0.35, 0.2),
        "bezel": material("CoffeeMachineBezel", (0.08, 0.08, 0.085), 0.4, 0.3),
        "aluminium": material("CoffeeMachineAluminium", (0.78, 0.79, 0.80), 0.3, 1.0),
        "chrome": material("CoffeeMachineChrome", (0.86, 0.87, 0.88), 0.15, 1.0),
        "steel": material("CoffeeMachineSteel", (0.62, 0.63, 0.64), 0.35, 0.9),
        "plinth": material("CoffeeMachinePlinth", (0.02, 0.02, 0.02), 0.85),
        "tray": material("CoffeeMachineTray", (0.04, 0.04, 0.045), 0.6),
        "reader": material("CoffeeMachineReader", (0.12, 0.12, 0.13), 0.5),
        "ink": material("CoffeeMachineInk", (0.04, 0.035, 0.03), 0.5),
        "white": material("CoffeeMachinePrint", (0.85, 0.85, 0.83), 0.5),
        "sign": material("CoffeeMachineSignPanel", (0.30, 0.12, 0.05), 0.4,
                         glow=(0.42, 0.16, 0.05), strength=1.2),
        "letters": material("CoffeeMachineSignLetters", (1.0, 0.93, 0.78), 0.3,
                            glow=(1.0, 0.90, 0.70), strength=3.0),
        "label": material("CoffeeMachineLabel", (0.97, 0.96, 0.92), 0.4,
                          glow=(1.0, 0.97, 0.90), strength=1.5),
        "led": material("CoffeeMachineLed", (0.2, 0.9, 0.4), 0.3, glow=(0.2, 1.0, 0.4),
                        strength=3.0),
        "display": material("CoffeeMachineDisplay", (0.30, 0.65, 0.80), 0.3,
                            glow=(0.40, 0.80, 1.0), strength=1.4),
        "bay_light": material("CoffeeMachineBayLight", (0.97, 0.94, 0.88), 0.4,
                              glow=(1.0, 0.95, 0.85), strength=2.0),
        "picture": material("CoffeeMachinePicture", (0.20, 0.10, 0.05), 0.4,
                            glow=(0.30, 0.13, 0.05), strength=1.0),
        "cup": material("CoffeeMachineCupArt", (0.97, 0.95, 0.90), 0.4,
                        glow=(1.0, 0.96, 0.88), strength=1.6),
        "shade": material("CoffeeMachineCupShade", (0.62, 0.58, 0.52), 0.4,
                          glow=(0.62, 0.58, 0.52), strength=1.0),
        "crema": material("CoffeeMachineCrema", (0.78, 0.52, 0.26), 0.4,
                          glow=(0.85, 0.55, 0.25), strength=1.3),
        "coffee": material("CoffeeMachineCoffee", (0.30, 0.14, 0.05), 0.3,
                           glow=(0.32, 0.14, 0.05), strength=1.0),
    }
    cabinet(collection, m)
    sign(collection, m)
    panel(collection, m)
    cup_bay(collection, m)
    payment(collection, m)
    graphic(collection, m)


def export(collection):
    OUT.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in collection.all_objects:
        obj.select_set(True)
    path = OUT / "coffee_machine.glb"
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_animations=False, export_cameras=False, export_lights=False)
    faces = sum(len(o.data.polygons) for o in collection.all_objects if o.type == "MESH")
    points = [o.matrix_world @ Vector(c) for o in collection.all_objects if o.type == "MESH"
              for c in o.bound_box]
    size = [max(p[i] for p in points) - min(p[i] for p in points) for i in range(3)]
    print("COFFEE MACHINE: %s, %d objects, %d faces, %.3f wide x %.3f deep x %.3f high" % (
        path, len(collection.all_objects), faces, size[0], size[1], size[2]))


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    LETTERS.append(bpy.data.fonts.load(str(FONT.resolve())))
    collection = bpy.data.collections.new("coffee_machine")
    bpy.context.scene.collection.children.link(collection)
    build(collection)
    export(collection)


if __name__ == "__main__":
    main()
