"""Convert the black SUVs' model (the author, 2026-12-20: "download the cars from internet, nice
looking large suvs realistic cars"): David_Holiday's "2021 Cadillac Escalade" (Sketchfab, CC BY
4.0, https://sketchfab.com/3d-models/8330bdf5cbaf4e25a9031990ca8621de), raw in
source_assets/sketchfab/escalade/escalade.glb (outside Git, fetched through Blender MCP as
imported), for the scripted SUVs (game/features/vehicles/scripted_suv/scripted_suv.gd), in the
pattern of tools/art/convert_lively_places.py.

The real car, from GM's "2021 Escalade specifications chart" (Escalade, not ESV): overall length
211.9 in (5,382 mm), wheelbase 120.9 in (3,071 mm), overall width 81.0 in (2,059 mm), overall
height 76.6 in (1,948 mm), front track 68.5 in (1,737 mm), tyres P275/50R22 (834 mm across). The
model is sized by its length alone, one scale; its wheelbase, track and tyres then come out at
GM's within 1% (printed below).

What it does: turns the car to face Blender's +Y (Godot's -Z, as the game's vehicles face), stands
it on its tyres with its origin under its middle, and splits it into the parts the game reads:
- Body: the car, painted black (a black metallic paint; the shade and the gloss of every surface
  are Claude Code's choice, the model's own colours being flat);
- Mirrors: the door mirrors, apart, so the body's width can be read without them;
- Wheels: the four wheels (tyres and rims); the spare under the floor is dropped;
- HeadLampLeft/Right and TailLampLeft/Right: the lamps' lenses and the parts behind them, which
  the game lights (left is -X, the driver's side).
The cabin (seats, dash, screens, trim) is dropped and the windows made dark tinted glass, opaque,
so nothing shows through them (Claude Code's choice: a black SUV's limousine tint). Surfaces of
one look share one material; each part is slimmed to its triangle budget; its one image (the
plates) is at most LARGEST pixels, WebP, named for its material and role.

Run from the repository root:
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/convert_suv.py
"""

import math
import pathlib

import bmesh
import bpy

ROOT = pathlib.Path.cwd()
SOURCE = ROOT / "source_assets/sketchfab/escalade/escalade.glb"
TARGET = ROOT / "game/features/vehicles/scripted_suv/art/escalade/escalade.glb"
LENGTH = 5.382
QUALITY = 90
LARGEST = 1024
## Each part's triangle budget.
BUDGETS = {"Body": 60000, "Wheels": 16000, "Mirrors": 3000, "HeadLampLeft": 3500,
           "HeadLampRight": 3500, "TailLampLeft": 2500, "TailLampRight": 2500}
## The cabin and what hides under the floor (the spare's rim), dropped.
DROPPED = {"Misc_Interior", "Misc_Interior.001", "wood", "wood.001", "Fabric_Black_Speaker_Mesh",
           "FRONT_OLED_SCREEN", "BACK_SCREEN_MAIN_MENU", "front_hvac", "REAR_HVAC", "Screens",
           "Graphics_Yellow", "Graphics_Red", "Graphics_Grey.001", "Misc_Primer.002",
           "spare_rim"}
WHEELS = {"Tires", "Chrome_Bright_004", "WHL_Dark_Android1_001", "Chrome_Dark"}
HEAD_LAMPS = {"Headlight_Glass", "lights.001", "alpha_badges.002", "front_lamps_etched.001",
              "LED_Light_Pipe.002", "headlight_metal.001"}
TAIL_LAMPS = {"Tailights_Long", "Brakelight_Glass"}
## The look of each surface: sRGB colour, metallic, roughness, and the name it is exported under.
PAINT = ((0.045, 0.045, 0.05), 0.35, 0.25, "black_paint")
GLOSS = ((0.02, 0.02, 0.022), 0.0, 0.12, "gloss_black")
PLASTIC = ((0.025, 0.025, 0.025), 0.0, 0.55, "black_plastic")
RUBBER = ((0.03, 0.03, 0.03), 0.0, 0.9, "black_rubber")
CHROME = ((0.78, 0.78, 0.8), 1.0, 0.12, "chrome")
DARK_CHROME = ((0.16, 0.16, 0.17), 1.0, 0.3, "dark_chrome")
TINT = ((0.015, 0.016, 0.018), 0.2, 0.05, "tinted_glass")
LOOKS = {
    "Radiant_Silver_Metallic": PAINT, "paint_Black.001": PAINT,
    "Paint_Black_Gloss.002": GLOSS, "Paint_Black_Gloss_003": GLOSS,
    "Plastic_Black_Smooth.001": PLASTIC, "Misc_Blackout.001": PLASTIC,
    "Rubber_Black.001": RUBBER, "Tires": RUBBER,
    "Chrome_Bright_004": CHROME, "Chrome_Bright.001": CHROME, "galvano_chrome": CHROME,
    "Paint_Galvano_Silver.001": CHROME, "Metal_Steel_Stainless": CHROME,
    "headlight_metal.001": CHROME,
    "Chrome_Dark": DARK_CHROME, "WHL_Dark_Android1_001": DARK_CHROME,
    "Windows_Glass_1": TINT,
}
## The mirrors' place, in metres: any face reaching past the body's side by the A-pillars.
MIRROR_OUT = 1.045
MIRROR_ALONG = (1.6, 2.2)
MIRROR_HIGH = (1.1, 1.9)
## The lamps' places, in metres from the front or the rear bumper.
LAMP_DEPTH = 1.0
## Vertices this close are one (the model's faces come apart, as SketchUp exports them), and an
## edge this sharp (degrees) stays sharp.
WELD = 0.0002
SHARP = 40.0
## The spare wheel, under the floor at the rear: within this much of the middle, this low.
SPARE_ACROSS = 0.5
SPARE_HIGH = 0.7


def load() -> bpy.types.Object:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SOURCE))
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    for obj in bpy.context.scene.objects:
        obj.select_set(obj in meshes)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.make_single_user(object=True, obdata=True)
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for obj in list(bpy.context.scene.objects):
        if obj.type != "MESH" or len(obj.data.polygons) == 0:
            bpy.data.objects.remove(obj)
    meshes = list(bpy.context.scene.objects)
    for obj in meshes:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.join()
    return bpy.context.view_layer.objects.active


def bounds(objects: list) -> tuple:
    points = [vertex.co for obj in objects for vertex in obj.data.vertices]
    low = [min(point[axis] for point in points) for axis in range(3)]
    high = [max(point[axis] for point in points) for axis in range(3)]
    return low, high


def stand(car: bpy.types.Object) -> None:
    low, high = bounds([car])
    scale = LENGTH / (high[1] - low[1])
    middle = ((low[0] + high[0]) / 2.0, (low[1] + high[1]) / 2.0, low[2])
    for vertex in car.data.vertices:
        x, y, z = (vertex.co[axis] - middle[axis] for axis in range(3))
        vertex.co = (-x * scale, -y * scale, z * scale)


def part_of(face, material: str, front: float, rear: float) -> str:
    middle = face.calc_center_median()
    if material in DROPPED:
        return "Dropped"
    outer = max(abs(vertex.co.x) for vertex in face.verts)
    if outer > MIRROR_OUT and MIRROR_ALONG[0] < front - middle.y < MIRROR_ALONG[1] \
            and MIRROR_HIGH[0] < middle.z < MIRROR_HIGH[1]:
        return "Mirrors"
    if material in WHEELS:
        spare = abs(middle.x) < SPARE_ACROSS and middle.z < SPARE_HIGH and middle.y < 0.0
        return "Dropped" if spare else "Wheels"
    side = "Left" if middle.x < 0.0 else "Right"
    if material in HEAD_LAMPS and front - middle.y < LAMP_DEPTH:
        return "HeadLamp" + side
    if material in TAIL_LAMPS and middle.y - rear < LAMP_DEPTH:
        return "TailLamp" + side
    return "Body"


def split(car: bpy.types.Object) -> dict:
    low, high = bounds([car])
    names = [slot.material.name if slot.material else "" for slot in car.material_slots]
    bpy.context.view_layer.objects.active = car
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=WELD, use_sharp_edge_from_normals=True)
    bpy.ops.mesh.set_sharpness_by_angle(angle=math.radians(SHARP), extend=True)
    bpy.ops.object.mode_set(mode="OBJECT")
    if car.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.object.shade_smooth(keep_sharp_edges=True)
    bpy.ops.object.mode_set(mode="EDIT")
    order = ["Body", "Dropped"] + [name for name in BUDGETS if name != "Body"]
    mesh = bmesh.from_edit_mesh(car.data)
    layer = mesh.faces.layers.int.new("part")
    for face in mesh.faces:
        face[layer] = order.index(part_of(face, names[face.material_index], high[1], low[1]))
    bmesh.update_edit_mesh(car.data)
    for index, wanted in enumerate(order):
        if wanted == "Body":
            continue
        bpy.ops.mesh.select_all(action="DESELECT")
        mesh = bmesh.from_edit_mesh(car.data)
        layer = mesh.faces.layers.int.get("part")
        chosen = [face for face in mesh.faces if face[layer] == index]
        for face in chosen:
            face.select_set(True)
        bmesh.update_edit_mesh(car.data)
        if not chosen:
            continue
        before = {obj.name for obj in bpy.context.scene.objects}
        bpy.ops.mesh.separate(type="SELECTED")
        for obj in bpy.context.scene.objects:
            if obj.name not in before:
                obj.name = wanted
    bpy.ops.object.mode_set(mode="OBJECT")
    car.name = "Body"
    dropped = bpy.context.scene.objects.get("Dropped")
    if dropped is not None:
        bpy.data.objects.remove(dropped)
    return {obj.name: obj for obj in bpy.context.scene.objects}


def linear(value: float) -> float:
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def restyle() -> None:
    made = {}
    for mat in list(bpy.data.materials):
        look = LOOKS.get(mat.name)
        if look is None:
            continue
        colour, metallic, roughness, name = look
        if name not in made:
            fresh = mat.copy()
            fresh.name = name
            bsdf = next(node for node in fresh.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
            for link in list(bsdf.inputs["Base Color"].links):
                fresh.node_tree.links.remove(link)
            bsdf.inputs["Base Color"].default_value = (*[linear(c) for c in colour], 1.0)
            bsdf.inputs["Metallic"].default_value = metallic
            bsdf.inputs["Roughness"].default_value = roughness
            bsdf.inputs["Alpha"].default_value = 1.0
            fresh.surface_render_method = "DITHERED"
            made[name] = fresh
        for obj in bpy.context.scene.objects:
            for slot in obj.material_slots:
                if slot.material == mat:
                    slot.material = made[name]


def merge_slots(obj: bpy.types.Object) -> None:
    first = {}
    remap = {}
    for index, slot in enumerate(obj.material_slots):
        remap[index] = first.setdefault(slot.material, index)
    for face in obj.data.polygons:
        face.material_index = remap[face.material_index]
    bpy.context.view_layer.objects.active = obj
    for other in bpy.context.scene.objects:
        other.select_set(other is obj)
    bpy.ops.object.material_slot_remove_unused()


def triangles(obj: bpy.types.Object) -> int:
    obj.data.calc_loop_triangles()
    return len(obj.data.loop_triangles)


def slim(obj: bpy.types.Object, budget: int) -> None:
    for kind in ("DISSOLVE", "COLLAPSE"):
        count = triangles(obj)
        if count <= budget:
            return
        modifier = obj.modifiers.new("Slim", "DECIMATE")
        modifier.decimate_type = kind
        if kind == "DISSOLVE":
            modifier.angle_limit = math.radians(0.5)
            modifier.delimit = {"MATERIAL", "SEAM", "SHARP"}
        else:
            modifier.ratio = max(0.02, budget / count)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    for other in bpy.context.scene.objects:
        other.select_set(other is obj)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.set_sharpness_by_angle(angle=math.radians(SHARP), extend=True)
    bpy.ops.object.mode_set(mode="OBJECT")


def tidy_images() -> None:
    for mat in bpy.data.materials:
        if not mat.use_nodes:
            continue
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image is not None:
                if mat.name == "material.002":
                    mat.name = "number_plate"
                width, height = node.image.size
                while max(width, height) > LARGEST:
                    width, height = width // 2, height // 2
                if (width, height) != tuple(node.image.size):
                    node.image.scale(width, height)
                node.image.name = "%s_base_color" % mat.name.lower().replace(".", "_")


def measure(parts: dict) -> None:
    for name, obj in sorted(parts.items()):
        low, high = bounds([obj])
        print("PART %s: %d triangles, %d materials, x %.3f to %.3f, y %.3f to %.3f, z %.3f to %.3f"
              % (name, triangles(obj), len(obj.material_slots), low[0], high[0], low[1], high[1],
                 low[2], high[2]))
    low, high = bounds([parts["Wheels"]])
    across = high[2] - low[2]
    print("WHEELS: %.3f m across (834), wheelbase %.3f m (3,071), track %.3f m (1,737)"
          % (across, high[1] - low[1] - across, high[0] - low[0] - 0.275))


def convert() -> None:
    car = load()
    stand(car)
    parts = split(car)
    restyle()
    for name, obj in parts.items():
        merge_slots(obj)
        slim(obj, BUDGETS[name])
    tidy_images()
    measure(parts)
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    for obj in bpy.context.scene.objects:
        obj.select_set(obj.name in BUDGETS)
    bpy.ops.export_scene.gltf(filepath=str(TARGET), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False,
                              export_image_format="WEBP", export_image_quality=QUALITY)
    total = sum(triangles(obj) for obj in parts.values())
    print("CONVERTED escalade: %d triangles in %d parts, %.0f kB" % (
        total, len(parts), TARGET.stat().st_size / 1e3))


convert()
