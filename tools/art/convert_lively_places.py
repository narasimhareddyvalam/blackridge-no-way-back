"""Convert the models downloaded for the livelier places (C87; the author, 2026-12-19: "make the
locations more lively, add lot of props ... download already existing old abondanded places or oil
rig places etc for those locations"; design: docs/superpowers/specs/2026-12-19-lively-places-design.md).

Each model, raw in source_assets/ (outside Git, fetched through Blender MCP), is sized to the real
thing with one scale, stood on its base with its origin under its middle, slimmed to a triangle
budget, its textures at most LARGEST pixels and each named for its material and role (Godot
extracts them as <model>_<name>.webp, so two images of one name would share a file; one ending
"_normal" is imported as a normal map), any emissive map dropped and its glow put out (only the site trailer
has one, a lamp lit on a trailer standing derelict; the rig's lights are the game's own, by
emission), its parts joined into one, and written to
game/features/environments/harbour_flats/art/<name>/<name>.glb:

- moored_rig: Benkos's "Oil Rig - Low Poly" (Sketchfab, CC BY 4.0), a semi-submersible drilling
  rig, 108 m from the foot of its columns to the top of its derrick, as Shell's semi-submersible
  Polar Pioneer, moored in Port Angeles harbour in 2015 (Peninsula Daily News: "the 355-foot-tall
  oil platform").
- plane_wreck: robertmasiboda's "Piaggio P-166 Portofino wrecked Airplane" (Sketchfab, CC BY
  4.0), a photoscan of the fuselage, its wings gone: 11.9 m long, the P.166's length.
- rusted_tank: ixMkc1's "Rusted Tank storage" (CC BY 4.0): a small fuel farm's vertical tank,
  5 m tall (Claude Code's choice).
- propane_tank: commonspence's "Propane Tank" (CC BY 4.0): a 500-gallon tank, 3.0 m long, as
  those are sold (about 10 ft); the model's tank is slimmer than a real one, 0.83 m across
  against about 0.95 m.
- site_trailer: SAWlauncher's "Trailer" (CC BY 4.0): a site office trailer, 6.5 m long with its
  drawbar (Claude Code's choice).
- car_trailer: vitaliikohut.2's "PSX Low-Poly Rusty Car Trailer" (CC BY 4.0): a car hauler, 5.5 m
  long (a car hauler's 16-20 ft deck).
- worn_shed: donnichols' "Worn Shed PBR Game-Ready" (CC BY 4.0): 2.4 m tall at its ridge (a garden
  shed's, Claude Code's choice).
- rusted_pipes: ittoKubashi7's "Old rusted hangar pipes" (CC BY 4.0): a pipe run 4 m long
  (Claude Code's choice).
- gas_bottles: step's "Gas Bottles Set" (CC BY 4.0): three household LPG bottles, two standing and
  one on its side, the standing ones 0.6 m tall (an 11-13 kg bottle's height, Claude Code's
  estimate).
- chemical_tanks: ixMkc1's "Chemical tank" (CC BY 4.0): two tanks on a skid, 3.66 m tall
  (Claude Code's choice).
- red_oil_drum, blue_oil_drum, barrel_stove: Poly Haven's Barrel 01 (Jorge Camacho), Barrel 03
  (Serhii Khromov) and Barrel Stove (MP), CC0, at Poly Haven's own sizes (a 55-gallon drum's).

Run from the repository root (names after "--" convert those alone):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/convert_lively_places.py [-- moored_rig plane_wreck ...]
"""

import pathlib
import sys

import bpy

ROOT = pathlib.Path.cwd()
SOURCE = ROOT / "source_assets"
TARGET = ROOT / "game/features/environments/harbour_flats/art"
QUALITY = 90
## name: (source under source_assets/, how it is sized ("height" or "length", the longest side
## across) and to what in metres (None keeps the source's size), triangle budget, largest texture).
MODELS = {
    "moored_rig": ("sketchfab/moored_rig/moored_rig.glb", "height", 108.0, 60000, 1024),
    "plane_wreck": ("sketchfab/plane_wreck/plane_wreck.glb", "length", 11.9, 16000, 1024),
    "rusted_tank": ("sketchfab/rusted_tank/rusted_tank.glb", "height", 5.0, 6000, 1024),
    "propane_tank": ("sketchfab/propane_tank/propane_tank.glb", "length", 3.0, 1000, 512),
    "site_trailer": ("sketchfab/site_trailer/site_trailer.glb", "length", 6.5, 12000, 1024),
    "car_trailer": ("sketchfab/car_trailer/car_trailer.glb", "length", 5.5, 2000, 512),
    "worn_shed": ("sketchfab/worn_shed/worn_shed.glb", "height", 2.4, 3000, 512),
    "rusted_pipes": ("sketchfab/rusted_pipes/rusted_pipes.glb", "length", 4.0, 8000, 1024),
    "gas_bottles": ("sketchfab/gas_bottles/gas_bottles.glb", "height", 0.6, 3000, 512),
    "chemical_tanks": ("sketchfab/chemical_tanks/chemical_tanks.glb", "height", 3.66, 9000, 1024),
    "red_oil_drum": ("polyhaven/barrel_01/barrel_01.glb", "height", None, 1500, 512),
    "blue_oil_drum": ("polyhaven/barrel_03/barrel_03.glb", "height", None, 1000, 512),
    "barrel_stove": ("polyhaven/barrel_stove/barrel_stove.glb", "height", None, 2000, 512),
}


def load(path: pathlib.Path) -> list:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    for obj in bpy.context.scene.objects:
        obj.select_set(obj in meshes)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.make_single_user(object=True, obdata=True)
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for obj in list(bpy.context.scene.objects):
        if obj.type != "MESH":
            bpy.data.objects.remove(obj)
    return [obj for obj in meshes if len(obj.data.polygons) > 0]


def triangles(objects: list) -> int:
    total = 0
    for obj in objects:
        obj.data.calc_loop_triangles()
        total += len(obj.data.loop_triangles)
    return total


def slim(meshes: list, budget: int) -> None:
    for kind in ("DISSOLVE", "COLLAPSE"):
        count = triangles(meshes)
        if count <= budget:
            return
        for obj in meshes:
            modifier = obj.modifiers.new("Slim", "DECIMATE")
            modifier.decimate_type = kind
            if kind == "DISSOLVE":
                modifier.angle_limit = 0.01
            else:
                modifier.ratio = max(0.02, budget / count)
            bpy.context.view_layer.objects.active = obj
            bpy.ops.object.modifier_apply(modifier=modifier.name)


def bounds(objects: list) -> tuple:
    points = [vertex.co for obj in objects for vertex in obj.data.vertices]
    low = [min(point[axis] for point in points) for axis in range(3)]
    high = [max(point[axis] for point in points) for axis in range(3)]
    return low, high


def stand(meshes: list, by: str, size: float | None) -> None:
    low, high = bounds(meshes)
    if size is None:
        scale = 1.0
    elif by == "height":
        scale = size / (high[2] - low[2])
    else:
        scale = size / max(high[0] - low[0], high[1] - low[1])
    middle = ((low[0] + high[0]) / 2.0, (low[1] + high[1]) / 2.0, low[2])
    for obj in meshes:
        for vertex in obj.data.vertices:
            for axis in range(3):
                vertex.co[axis] = (vertex.co[axis] - middle[axis]) * scale


def shrink_images(largest: int) -> None:
    for image in bpy.data.images:
        width, height = image.size
        while max(width, height) > largest:
            width, height = max(1, width // 2), max(1, height // 2)
        if (width, height) != tuple(image.size) and width > 0:
            image.scale(width, height)


ROLES = {"Base Color": "base_color", "Alpha": "base_color", "Metallic": "metal_rough",
         "Roughness": "metal_rough", "Normal": "normal", "Emission Color": "emissive",
         "Emission Strength": "emissive", "Occlusion": "occlusion"}


def role(node, depth: int = 0) -> str:
    for output in node.outputs:
        for link in output.links:
            target = link.to_node
            if target.type == "NORMAL_MAP":
                return "normal"
            if target.type == "BSDF_PRINCIPLED" or target.type == "GROUP":
                if link.to_socket.name in ROLES:
                    return ROLES[link.to_socket.name]
            if depth < 3:
                found = role(target, depth + 1)
                if found != "texture":
                    return found
    return "texture"


def tidy_images() -> None:
    taken = set()
    for index, mat in enumerate(bpy.data.materials):
        if not mat.use_nodes:
            continue
        for node in list(mat.node_tree.nodes):
            if node.type != "TEX_IMAGE" or node.image is None:
                continue
            if node.image.size[0] == 0 or role(node) == "emissive":
                for bsdf in mat.node_tree.nodes:
                    if bsdf.type == "BSDF_PRINCIPLED":
                        bsdf.inputs["Emission Strength"].default_value = 0.0
                mat.node_tree.nodes.remove(node)
                continue
            label = "m%d_%s" % (index, role(node))
            count = 2
            while label in taken and bpy.data.images.get(label) is not node.image:
                label = "m%d_%d_%s" % (index, count, role(node))
                count += 1
            node.image.name = label
            taken.add(label)


def convert(name: str) -> None:
    source, by, size, budget, largest = MODELS[name]
    meshes = load(SOURCE / source)
    slim(meshes, budget)
    stand(meshes, by, size)
    shrink_images(largest)
    tidy_images()
    for obj in bpy.context.scene.objects:
        obj.select_set(obj in meshes)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.join()
    model = bpy.context.view_layer.objects.active
    model.name = "".join(part.capitalize() for part in name.split("_"))
    low, high = bounds([model])
    path = TARGET / name / (name + ".glb")
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False,
                              export_image_format="WEBP", export_image_quality=QUALITY)
    sizes = sorted({tuple(image.size) for image in bpy.data.images if image.size[0] > 0})
    print("CONVERTED %s: %d triangles, %.2f x %.2f x %.2f m, %d materials, images %s, %.0f kB" % (
        name, triangles([model]), high[0] - low[0], high[1] - low[1], high[2] - low[2],
        len(model.material_slots), sizes, path.stat().st_size / 1e3))


ONLY = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
for name in MODELS:
    if not ONLY or name in ONLY:
        convert(name)
