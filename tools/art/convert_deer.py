"""Convert the deer on the hill road (Mission 1's switchbacks, spec §6.1: "a deer steps into the
lights and bounds away"): "Realistic Animated Doe 3D Model" by WildMesh 3D on Sketchfab (CC BY
4.0; source_assets/sketchfab/35_doe/), a white-tailed doe on her own 38-bone rig with 55 clips.

What it changes:
- the Sketchfab conversion's mirror is undone: an empty scaled -1 on every axis and turned half
  round, a flip from left to right that would turn her winding inside out in Godot. She is
  symmetric, and her triangles face outward without it;
- a stray, hidden 2 m icosphere at the origin is dropped (every mesh not on her rig);
- she is scaled to a real white-tailed doe's 0.90 m at the withers, standing (Idle), her
  hooves on the ground at the origin, facing -Y (a glTF model's front);
- twelve of her clips are kept, each named for what she does (the pack's "Stand_Idle_02" becomes
  Idle, "Stand_Breathing_01" Breathe, "Stand_Eating_01" Graze, "Trans_Stand_to_Sprint"
  SprintStart, "Trans_TurnL" and "Trans_TurnR" TurnLeft and TurnRight). The cycles end in "-loop"
  (WalkSlow, Walk, Trot, Run, Sprint, Idle, Breathe, Graze); JumpStand, SprintStart, TurnLeft and
  TurnRight play once. Their travel stays on RigRoot_01,
  her root-motion bone: the game moves her by it, so her hooves never slide. That bone's rest (from
  Blender's guess at her bind pose) is a half turn from the turn every clip gives it; root motion
  leaves the bone at its rest, so deer.gd holds it at the clips' turn;
- her textures are written as WebP.

Run from the repository root:
    /Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python-exit-code 1 \\
        --python tools/art/convert_deer.py
"""

import pathlib

import bpy
from mathutils import Matrix, Vector

SOURCE = pathlib.Path("source_assets/sketchfab/35_doe/scene.gltf")
TARGET = pathlib.Path("game/features/characters/deer/deer.glb")
WITHERS = 0.90
STANDING = "Stand_Idle_02"
STANDING_CLIP = "Idle"
CHEST = "RigChest_013"
ROOT = "RigRoot_01"
QUALITY = 90
CLIPS = {"WalkSlow": ("WalkSlow", True), "Walk": ("Walk", True), "Trot": ("Trot", True),
         "Run": ("Run", True), "Sprint": ("Sprint", True), "Stand_Idle_02": ("Idle", True),
         "Stand_Breathing_01": ("Breathe", True), "Stand_Eating_01": ("Graze", True),
         "JumpStand": ("JumpStand", False), "Trans_Stand_to_Sprint": ("SprintStart", False),
         "Trans_TurnL": ("TurnLeft", False), "Trans_TurnR": ("TurnRight", False)}


def evaluated_points(body):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    shown = body.evaluated_get(depsgraph)
    mesh = shown.to_mesh()
    points = [shown.matrix_world @ vertex.co for vertex in mesh.vertices]
    shown.to_mesh_clear()
    return points


def stand(armature):
    actions = bpy.data.actions
    armature.animation_data.action = actions.get(STANDING) or actions[STANDING + "-loop"]
    bpy.context.scene.frame_set(0)
    bpy.context.view_layer.update()


def withers(armature, body):
    stand(armature)
    points = evaluated_points(body)
    length = max(p.y for p in points) - min(p.y for p in points)
    chest = armature.matrix_world @ armature.pose.bones[CHEST].head
    reach = length * 0.05
    return max(p.z for p in points if abs(p.y - chest.y) < reach and abs(p.x - chest.x) < reach)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SOURCE))
    scene = bpy.context.scene
    armature = next(o for o in scene.objects if o.type == "ARMATURE")
    strays = [o for o in scene.objects if o.type == "MESH" and o.parent != armature]
    holders = {o.parent for o in strays if o.parent is not None and o.parent.type == "EMPTY"}
    for obj in strays:
        bpy.data.objects.remove(obj, do_unlink=True)
    for holder in holders:
        if not holder.children:
            bpy.data.objects.remove(holder, do_unlink=True)
    node = armature.parent
    while node is not None:
        if node.matrix_basis.to_3x3().determinant() < 0.0:
            turn = node.matrix_basis.to_3x3()
            assert node.matrix_basis.translation.length < 1e-6, "the mirror node moves her"
            assert abs(abs(turn.determinant()) - 1.0) < 1e-4, "the mirror node scales her"
            node.matrix_basis = Matrix.Identity(4)
        node = node.parent
    bpy.context.view_layer.update()
    assert armature.matrix_world.to_3x3().determinant() > 0.0, "a mirror is left over her rig"
    body = max((o for o in scene.objects if o.type == "MESH"), key=lambda o: len(o.data.polygons))
    roots = [o for o in scene.objects if o.parent is None]
    factor = WITHERS / withers(armature, body)
    for root in roots:
        root.scale = root.scale * factor
        root.location = root.location * factor
    bpy.context.view_layer.update()
    stand(armature)
    lowest = min(p.z for p in evaluated_points(body))
    for root in roots:
        root.location.z -= lowest
    bpy.context.view_layer.update()
    for action in list(bpy.data.actions):
        if action.name not in CLIPS:
            bpy.data.actions.remove(action)
    travel = {}
    for source, (name, loops) in CLIPS.items():
        action = bpy.data.actions[source]
        armature.animation_data.action = action
        first, last = int(action.frame_range[0]), int(action.frame_range[1])
        bpy.context.scene.frame_set(first)
        start = (armature.matrix_world @ armature.pose.bones[ROOT].head).copy()
        bpy.context.scene.frame_set(last)
        travel[name] = ((armature.matrix_world @ armature.pose.bones[ROOT].head) - start).length
        action.name = name + "-loop" if loops else name
    stand_action = bpy.data.actions.get(STANDING_CLIP + "-loop")
    armature.animation_data.action = stand_action
    bpy.context.scene.frame_set(0)
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(TARGET), export_format="GLB", use_selection=False,
                              export_animations=True, export_animation_mode="ACTIONS",
                              export_force_sampling=True, export_anim_slide_to_zero=True,
                              export_image_format="WEBP", export_image_quality=QUALITY,
                              export_apply=False, export_yup=True)
    fps = bpy.context.scene.render.fps
    print("DEER: withers %.3f m after scaling by %.4f, %d faces, written to %s" % (
        withers(armature, body), factor,
        sum(len(o.data.polygons) for o in scene.objects if o.type == "MESH"), TARGET))
    for name, metres in travel.items():
        action = bpy.data.actions.get(name + "-loop") or bpy.data.actions[name]
        seconds = (action.frame_range[1] - action.frame_range[0]) / fps
        print("DEER: %s %.2f m in %.2f s (%.2f m/s)" % (action.name, metres, seconds,
                                                         metres / max(seconds, 0.001)))


main()
