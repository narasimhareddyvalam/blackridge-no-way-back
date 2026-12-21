extends SceneTree
## Lily's walk, rigged again (the author, 2026-12-19: "i want to do rig animation for lily walk ...
## i am not satisfied with lily walk animation"): her own body (Rocketbox's Female_Child_01) rigged
## by Mixamo's auto-rigger, so Mixamo's clips fit her proportions instead of an adult's walk bent
## onto her skeleton; the clips the author chose: Sad Idle, Sad Walk and Jogging.
## L1 her rig is Mixamo's (mixamorig_ bones, no Bip01 left), she stands 1.12 m tall: the top of
##    her head (HeadTop_End) 1.08-1.16 m up in her rest pose, her toes on the ground.
## L2 her clips Idle, Walk and Jog loop; the walk and the jog stay in place (the game moves her):
##    her hips stay within a 10 cm box across either clip (a child's hips sway a few centimetres
##    either way as she steps; a clip that still travels, or a walk start, goes far beyond it).
## L3 her pace never looks frantic: sent at 0.3 to 1.6 m/s (her fastest), no clip plays faster than
##    1.45 times or slower than 0.7; she walks at the slowest pace and jogs at the fastest; standing,
##    she idles.
## L4 seated in the epilogue's car (`epilogue_drive.gd`'s Seated), her legs fold as Maya's do: each
##    thigh points forward from the hip and each shin hangs down from the knee.
## L5 in the ending at home (`epilogue.gd`), running to the van at 1.2 and 1.6 m/s, her feet keep to
##    the ground: the clip she plays, at its rate, covers her pace within 10% (the fresh review of
##    2026-12-19: her sad walk at its own rate slid her feet 2.4 to 3.2 times, and was sad in the
##    hopeful ending).

const Lily = preload("res://features/characters/lily/lily.gd")
const LILY_MODEL = preload("res://features/characters/lily/lily.glb")
const MAYA_MODEL = preload("res://features/characters/maya/maya.glb")
const EpilogueDrive = preload("res://features/missions/last_run/epilogue_drive.gd")
const Epilogue = preload("res://features/missions/last_run/epilogue.gd")
const ENDING_PACES: Array[float] = [1.2, 1.6]
const BONES: Array[String] = ["mixamorig_Hips", "mixamorig_Head", "mixamorig_RightArm",
	"mixamorig_RightForeArm", "mixamorig_RightHand", "mixamorig_LeftUpLeg", "mixamorig_LeftLeg",
	"mixamorig_RightUpLeg", "mixamorig_RightLeg", "mixamorig_HeadTop_End", "mixamorig_LeftToe_End",
	"mixamorig_RightToe_End"]
const HEIGHT := 1.12
const PACES: Array[float] = [0.3, 0.55, 0.8, 1.0, 1.3, 1.6]
const FASTEST := 1.45
const SLOWEST := 0.7
const DRIFT := 0.10

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(120.0, true, false, true).timeout.connect(_timeout)
	var lily := Lily.new()
	lily.name = "Lily"
	root.add_child(lily)
	await process_frame
	await physics_frame
	var skeleton := lily.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var player := lily.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_check_rig(lily, skeleton)
	_check_clips(skeleton, player)
	await _check_pace(lily, player)
	lily.queue_free()
	await _check_seat()
	_check_ending()
	_finish()


func _check_rig(lily: Node3D, skeleton: Skeleton3D) -> void:
	var missing: Array[String] = []
	for bone in BONES:
		if skeleton.find_bone(bone) < 0:
			missing.append(bone)
	var rocketbox := skeleton.find_bone("Bip01 Pelvis") >= 0
	var top := -INF
	var toes := INF
	if missing.is_empty():
		var frame := lily.global_transform.affine_inverse() * skeleton.global_transform
		top = (frame * skeleton.get_bone_global_rest(skeleton.find_bone("mixamorig_HeadTop_End"))
			.origin).y
		for name in ["mixamorig_LeftToe_End", "mixamorig_RightToe_End"]:
			toes = minf(toes, (frame * skeleton.get_bone_global_rest(skeleton.find_bone(name))
				.origin).y)
	_check(missing.is_empty() and not rocketbox and top >= HEIGHT - 0.04 and top <= HEIGHT + 0.04
		and absf(toes) <= 0.05, ("L1: Lily on Mixamo's rig (missing %s; Rocketbox bones %s), the "
		+ "top of her head %.3f m up, her toes at %.3f m") % [missing, rocketbox, top, toes])


func _check_clips(skeleton: Skeleton3D, player: AnimationPlayer) -> void:
	var names := player.get_animation_list()
	var looping := true
	for clip in ["Idle", "Walk", "Jog"]:
		looping = looping and names.has(clip) \
			and player.get_animation(clip).loop_mode == Animation.LOOP_LINEAR
	var drift := {}
	var hips := skeleton.find_bone("mixamorig_Hips")
	for clip in ["Walk", "Jog"]:
		if not names.has(clip) or hips < 0:
			drift[clip] = INF
			continue
		player.play(clip)
		var length := player.get_animation(clip).length
		var low := Vector2(INF, INF)
		var high := Vector2(-INF, -INF)
		for step in range(0, 31):
			player.seek(length * step / 30.0, true)
			skeleton.force_update_all_bone_transforms()
			var at := (skeleton.global_transform * skeleton.get_bone_global_pose(hips)).origin
			low = Vector2(minf(low.x, at.x), minf(low.y, at.z))
			high = Vector2(maxf(high.x, at.x), maxf(high.y, at.z))
		drift[clip] = (high - low).length()
	_check(looping and drift.get("Walk", INF) <= DRIFT and drift.get("Jog", INF) <= DRIFT,
		("L2: her clips Idle, Walk and Jog, each looping (%s; she has %s), the walk and the jog "
		+ "in place (hips drift %.3f and %.3f m)") % [looping, names, drift.get("Walk", INF),
		drift.get("Jog", INF)])


func _check_pace(lily: Node3D, player: AnimationPlayer) -> void:
	var seen: Array[String] = []
	var widest := Vector2(INF, -INF)
	for pace in PACES:
		lily.global_position = Vector3.ZERO
		lily.call("go_to", Vector3(0.0, 0.0, 60.0), Vector3.ZERO, pace)
		for frame in range(45):
			await physics_frame
		seen.append("%.2f m/s %s x%.2f" % [pace, player.current_animation, player.speed_scale])
		widest = Vector2(minf(widest.x, player.speed_scale), maxf(widest.y, player.speed_scale))
	var slow_walks: bool = seen[0].contains(" Walk ")
	var fast_jogs: bool = seen[-1].contains(" Jog ")
	lily.call("go_to", lily.global_position, Vector3.ZERO)
	for frame in range(30):
		await physics_frame
	var idles := player.current_animation == "Idle"
	_check(widest.x >= SLOWEST - 0.001 and widest.y <= FASTEST + 0.001 and slow_walks and fast_jogs and idles,
		("L3: her pace never frantic (each clip at x%.2f to x%.2f, allowed %.2f to %.2f): %s; "
		+ "standing, %s") % [widest.x, widest.y, SLOWEST, FASTEST, ", ".join(seen),
		player.current_animation])


func _check_seat() -> void:
	var notes: Array[String] = []
	var folded := true
	for rig: Array in [[LILY_MODEL, "Lily", "mixamorig_%sUpLeg", "mixamorig_%sLeg",
			"mixamorig_%sFoot", ["Left", "Right"]], [MAYA_MODEL, "Maya", "Bip01 %s Thigh",
			"Bip01 %s Calf", "Bip01 %s Foot", ["L", "R"]]]:
		var person := (rig[0] as PackedScene).instantiate() as Node3D
		root.add_child(person)
		var player := person.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.play("Idle")
		var skeleton := person.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		skeleton.add_child(EpilogueDrive.Seated.new())
		var legs := {}
		var read := func() -> void:
			var frame := person.global_transform.affine_inverse() * skeleton.global_transform
			for side: String in rig[5]:
				var bones := [skeleton.find_bone(rig[2] % side), skeleton.find_bone(rig[3] % side),
					skeleton.find_bone(rig[4] % side)]
				if bones.has(-1):
					continue
				legs[side] = bones.map(func(bone: int) -> Vector3:
					return frame * skeleton.get_bone_global_pose(bone).origin)
		skeleton.skeleton_updated.connect(read)
		for frame in range(4):
			await process_frame
		skeleton.skeleton_updated.disconnect(read)
		for side: String in rig[5]:
			if not legs.has(side):
				folded = false
				notes.append("%s %s: no leg bones" % [rig[1], side])
				continue
			var thigh := ((legs[side][1] as Vector3) - (legs[side][0] as Vector3)).normalized()
			var shin := ((legs[side][2] as Vector3) - (legs[side][1] as Vector3)).normalized()
			folded = folded and thigh.z >= 0.8 and shin.y <= -0.8
			notes.append("%s %s thigh %.2f forward, shin %.2f down" % [rig[1], side, thigh.z,
				-shin.y])
		person.queue_free()
	_check(folded, "L4: seated in the epilogue's car, the legs fold (%s)" % ", ".join(notes))


func _check_ending() -> void:
	var lily := LILY_MODEL.instantiate() as Node3D
	root.add_child(lily)
	var ending := Epilogue.new()
	ending.set("_lily", lily)
	if not ending.has_method("_play_moving"):
		_check(false, "L5: in the ending her clip keeps to her pace (the ending plays everyone's "
			+ "walk at its own rate)")
		ending.free()
		lily.queue_free()
		return
	var player := lily.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var covers := {"Walk": Lily.WALK_CLIP, "Jog": Lily.JOG_CLIP}
	var kept := true
	var notes: Array[String] = []
	for pace in ENDING_PACES:
		ending.call("_play_moving", lily, pace)
		var clip := player.current_animation
		var covered := float(covers.get(clip, 0.0)) * player.speed_scale
		kept = kept and absf(covered - pace) <= pace * 0.1
		notes.append("%.1f m/s: %s x%.2f covers %.2f m/s" % [pace, clip, player.speed_scale,
			covered])
	ending.free()
	lily.queue_free()
	_check(kept, "L5: in the ending her clip keeps to her pace (%s)" % ", ".join(notes))


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("LILY WALK RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
