"""Convert the models downloaded for the gas station's store and its cashier (the author,
2026-12-20, watching Mission 3 in the walkthrough film: "the drocery store is fake as fuck. get
already available assets where ethan can walk into and pay. add a new cashier character.").

Each store model, raw in source_assets/sketchfab/ (outside Git, fetched through Blender MCP from
Sketchfab, CC BY 4.0), goes through convert_lively_places.py's steps: sized to the real thing
with one scale, stood on its base with its origin under its middle, slimmed to a triangle budget,
its textures at most LARGEST pixels and named for their material and role, emissive maps dropped
(and the cooler's glass tint, an indexed-colour image Blender cannot write as WebP: the glass keeps
its own clear tint), its parts joined into one, and written to
game/features/environments/industrial_loop/art/store/<name>/<name>.glb:

- snack_shelf: qanitaarif0207's "Snack Aisle Shelf 3D Model" (Sketchfab, CC BY 4.0), a
  single-sided shelf unit stocked with chips, crackers and drinks; 1.52 m tall, the 60 in height
  of a convenience store's in-line gondola (store fixture makers sell 54 to 72 in; the shorter
  ones let the cashier see over them: Claude Code's choice of 60 in). Its width comes out at
  1.15 m, within 6% of a 48 in (1.22 m) gondola section.
- drinks_cooler: foon.'s "Commercial Fridge" (Sketchfab, CC BY 4.0), a one-door glass
  merchandiser with an unbranded "Icey Drinks" header; 2.0 m tall, a reach-in merchandiser's
  78 5/8 in (True Manufacturing's GDM-26 sheet: 30 in wide, 78 5/8 in tall). Its width comes out
  at 0.78 m, within 3% of the GDM-26's 30 in.
- shop_counter: gorzi90's "Counter" (Sketchfab, CC BY 4.0), a wooden counter with doors and a
  drawer on its staff side; 0.915 m tall, the 36 in that the 2010 ADA Standards, section 904.4.1,
  set as the most for a sales counter's accessible part (and the usual height of one).
- cash_register: wasabicats' "Cash Register" (Sketchfab, CC BY 4.0), an electronic cash register
  with its drawer; 0.42 m across its longest side (an electronic register's 14 to 17 in, as
  Sharp's and Casio's desktop models are sold: Claude Code's choice within them).

The cashier: Microsoft Rocketbox's Female_Adult_02 (MIT, source_assets/rocketbox/), converted by
convert_rocketbox.py's own steps (its `convert`, run here with this job) with the library's
standing idle, f_idle_breathe_01 (Idle-loop), and m_documents_take (Take, once), played as she
takes his money. Written to game/features/characters/cashier/cashier.glb.

Run from the repository root (names after "--" convert those alone; "cashier" for her):
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/convert_station_store.py [-- snack_shelf drinks_cooler ... cashier]
"""

import pathlib
import runpy
import sys

import bpy

ROOT = pathlib.Path.cwd()
SOURCE = ROOT / "source_assets/sketchfab"
TARGET = ROOT / "game/features/environments/industrial_loop/art/store"
QUALITY = 90
## name: (source under source_assets/sketchfab/, how it is sized ("height" or "length", the
## longest side across) and to what in metres, triangle budget, largest texture).
MODELS = {
    "snack_shelf": ("snack_shelf/snack_shelf.glb", "height", 1.52, 4000, 1024),
    "drinks_cooler": ("drinks_cooler/drinks_cooler.glb", "height", 2.0, 4000, 1024),
    "shop_counter": ("shop_counter/shop_counter.glb", "height", 0.915, 6000, 1024),
    "cash_register": ("cash_register/cash_register.glb", "length", 0.42, 600, 512),
}


def helpers(script: str, chosen: list) -> dict:
    saved = sys.argv
    sys.argv = [saved[0], "--"] + chosen
    try:
        return runpy.run_path(str(ROOT / "tools/art" / script))
    finally:
        sys.argv = saved


GLASS_TINT = (0.75, 0.82, 0.85, 1.0)
GLASS_ALPHA = 0.12


def drop_indexed() -> None:
    for mat in bpy.data.materials:
        if not mat.use_nodes:
            continue
        bsdf = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        for node in list(mat.node_tree.nodes):
            image = node.image if node.type == "TEX_IMAGE" else None
            if image is None or image.channels != 4 or image.depth != 8:
                continue
            fed = {link.to_socket.name for out in node.outputs for link in out.links}
            mat.node_tree.nodes.remove(node)
            if bsdf is None:
                continue
            if "Emission Color" in fed:
                bsdf.inputs["Emission Strength"].default_value = 0.0
            if "Base Color" in fed:
                bsdf.inputs["Base Color"].default_value = GLASS_TINT
                for link in list(bsdf.inputs["Alpha"].links):
                    mat.node_tree.links.remove(link)
                bsdf.inputs["Alpha"].default_value = GLASS_ALPHA


def convert(name: str, lively: dict) -> None:
    source, by, size, budget, largest = MODELS[name]
    meshes = lively["load"](SOURCE / source)
    drop_indexed()
    lively["slim"](meshes, budget)
    lively["stand"](meshes, by, size)
    lively["shrink_images"](largest)
    lively["tidy_images"]()
    for obj in bpy.context.scene.objects:
        obj.select_set(obj in meshes)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.join()
    model = bpy.context.view_layer.objects.active
    model.name = "".join(part.capitalize() for part in name.split("_"))
    low, high = lively["bounds"]([model])
    path = TARGET / name / (name + ".glb")
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(path), export_format="GLB", use_selection=True,
                              use_active_scene=True, export_apply=True, export_yup=True,
                              export_cameras=False, export_lights=False,
                              export_image_format="WEBP", export_image_quality=QUALITY)
    blends = sorted({getattr(mat, "surface_render_method", "?") for mat in bpy.data.materials})
    print("CONVERTED %s: %d triangles, %.2f x %.2f x %.2f m, %d materials %s, %.0f kB" % (
        name, lively["triangles"]([model]), high[0] - low[0], high[1] - low[1],
        high[2] - low[2], len(model.material_slots), blends, path.stat().st_size / 1e3))


## The library's image names, as the game's other people name theirs (check_names.py): her body's
## and head's colour and normal maps, and the hair and lashes' clipped colour map.
IMAGE_NAMES = {"f002_body_color": "body_base_color", "f002_body_normal": "body_normal",
               "f002_head_color": "head_base_color", "f002_head_normal": "head_normal",
               "f002_opacity_color": "hair_base_color"}


def cashier() -> None:
    rocketbox = helpers("convert_rocketbox.py", [])
    clips = rocketbox["CLIPS"]
    scope = rocketbox["convert"].__globals__
    export = scope["export"]

    def renamed_export(character, meshes, target):
        for image in bpy.data.images:
            stem = image.name[:-4] if image.name.lower().endswith(".tga") else image.name
            image.name = IMAGE_NAMES.get(stem, image.name)
        export(character, meshes, target)

    scope["export"] = renamed_export
    rocketbox["convert"]({
        "character": rocketbox["SOURCE"] / "Female_Adult_02",
        "fbx": "Female_Adult_02.fbx",
        "prefix": "f002",
        "clips": [("Idle-loop", clips / "f_idle_breathe_01.max.fbx"),
                  ("Take", clips / "m_documents_take.max.fbx")],
        "roughness": {"head": 0.5, "body": 0.72, "opacity": 0.6},
        "turn": False,
        "names": ("Cashier", "CashierBody"),
        "target": pathlib.Path("game/features/characters/cashier/cashier.glb"),
    })


ONLY = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
LIVELY = helpers("convert_lively_places.py", ["nothing"])
for model_name in MODELS:
    if not ONLY or model_name in ONLY:
        convert(model_name, LIVELY)
if not ONLY or "cashier" in ONLY:
    cashier()
