"""Render a still of a prop made for the game, for the author to look at without a Godot window
(2026-12-18, docs/superpowers/specs/2026-12-18-made-props-design.md). The GLB stands on a grey ground
(or, with "water", a dark sea at its origin, the waterline), a 1.8 m grey post beside it for scale,
under a sun and a grey-blue sky, seen from three-quarters in front, 1280 x 800. With
"close=<object>", the view frames that object and what hangs under it; with "turn=<degrees>",
the camera stands that far round from its usual place (-60 degrees, front right). Without
"close", the view frames the prop and the post together.

Run from the repository root:
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/render_prop_still.py -- <model.glb> <still.png> [water] [close=<object>] \\
        [turn=<degrees>]
"""

import math
import sys

import bpy
from mathutils import Vector


def material(name, colour, rough):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*colour, 1.0)
    bsdf.inputs["Roughness"].default_value = rough
    return mat


def bounds(objects):
    points = [o.matrix_world @ Vector(c) for o in objects for c in o.bound_box]
    lo = Vector((min(p.x for p in points), min(p.y for p in points), min(p.z for p in points)))
    hi = Vector((max(p.x for p in points), max(p.y for p in points), max(p.z for p in points)))
    return lo, hi


def engine(scene):
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT", "BLENDER_WORKBENCH"):
        try:
            scene.render.engine = name
            return name
        except TypeError:
            continue
    return scene.render.engine


def main():
    args = sys.argv[sys.argv.index("--") + 1:]
    model, still = args[0], args[1]
    water = "water" in args[2:]
    close = next((a.split("=", 1)[1] for a in args[2:] if a.startswith("close=")), None)
    turn = float(next((a.split("=", 1)[1] for a in args[2:] if a.startswith("turn=")), -60.0))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    bpy.ops.import_scene.gltf(filepath=model)
    meshes = [o for o in scene.objects if o.type == "MESH"]
    lo, hi = bounds(meshes)
    if close:
        part = scene.objects[close]
        lo, hi = bounds([part] + [o for o in part.children_recursive if o.type == "MESH"])
    size = hi - lo
    centre = (lo + hi) / 2.0
    reach = max(size.x, size.y, size.z, 1.0)

    bpy.ops.mesh.primitive_plane_add(size=reach * 40.0, location=(centre.x, centre.y, 0.0))
    ground = bpy.context.active_object
    ground.data.materials.append(material("Sea", (0.01, 0.025, 0.035), 0.08) if water
                                 else material("Ground", (0.3, 0.3, 0.29), 0.9))
    full_lo, full_hi = bounds(meshes)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.05, depth=1.8, location=(
        full_hi.x + 0.8, (full_lo.y + full_hi.y) / 2.0, 0.9))
    post = bpy.context.active_object
    post.data.materials.append(material("Post", (0.5, 0.5, 0.5), 0.6))
    if not close:
        lo, hi = bounds(meshes + [post])
        lo.z = min(lo.z, 0.0)
        size = hi - lo
        centre = (lo + hi) / 2.0

    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy = 3.5
    sun.rotation_euler = (math.radians(50.0), 0.0, math.radians(35.0))
    scene.collection.objects.link(sun)
    world = bpy.data.worlds.new("Sky")
    world.use_nodes = True
    background = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    background.inputs["Color"].default_value = (0.42, 0.48, 0.58, 1.0)
    background.inputs["Strength"].default_value = 0.8
    scene.world = world

    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    camera.data.lens = 50.0
    scene.collection.objects.link(camera)
    scene.camera = camera
    look = Vector((math.cos(math.radians(turn)), math.sin(math.radians(turn)), 0.32))
    radius = size.length / 2.0
    distance = radius / math.sin(math.radians(17.0)) * 1.05
    camera.location = centre + look.normalized() * distance
    camera.rotation_euler = (centre - camera.location).to_track_quat("-Z", "Y").to_euler()

    used = engine(scene)
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 800
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = still
    bpy.ops.render.render(write_still=True)
    print("STILL: %s (%s), %d meshes, %.2f x %.2f x %.2f m" % (still, used, len(meshes), size.x,
                                                              size.y, size.z))


if __name__ == "__main__":
    main()
