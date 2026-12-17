extends SceneTree
## Rework Plan E, Part 6 (docs/superpowers/plans/2026-12-17-rework-e6-hit-replay.md; the design
## docs/superpowers/specs/2026-12-17-hit-replay-design.md, the author's "go with A, the replay"):
## Mission 1's hit replayed by the bus shelter's camera, the hit driven as test_hit_cut drives it.
## The tape (the app's own replay held off, so the test plays it):
## R1 the hit leaves a tape: from the man's appearing, its impact marked, to the van's stop.
## R2 shown 1 s before the impact, the man's hips show where they were then (3 cm); at the impact
##    the van stands where it stood (1 cm); at the span's start the van is 15 m or more back up the
##    road.
## R3 while shown, the live ragdoll's bodies don't move and the van drives nowhere by itself.
## R4 after stop() the van is where it stopped (1 mm) and the man's bodies where they were (1 cm);
##    once released the van drives again (W).
## In play:
## R5 at the van's stop the replay plays from the shelter camera's lens, the crossing in its view
##    with a clear line, in the CCTV look: no bars, "CAM 04", REC, and "THU  hh:mm:ss" within 4 s
##    of the van's clock at the impact.
## R6 then Ethan's shock, then "DRIVE.": never while a cutscene plays, the van held till then.
## R7 E in the replay ends it with the van and the man back at once; the shock still plays, then
##    "DRIVE.".
## R8 the shelter camera's head faces the crossing (within 15 degrees), and the cleanup's close-up
##    of it sees its front (within 50 degrees) with a clear line to the lens.
## R9 the van's rear doors carry "BR 048", facing back, lit by the scene, 0.12 m high or more.
## R10 Continue from the hit's checkpoint plays neither the replay nor the shock.

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _route: Node
var _man: Node3D
var _skeleton: Skeleton3D
var _hips_bone := -1
var _hips_seen := Vector3.INF
var _rested := false
var _rest_pose := Transform3D()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-hit-replay-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _tape_checks()
	await _play_checks()
	await _skip_checks()
	_finish()


## The app, Mission 1 at its encounter, driven into the man; what the test saw on the way.
func _drive_hit(own_replay: bool) -> Dictionary:
	_rested = false
	_forget_save()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await physics_frame
	if not own_replay:
		_route.disconnect("came_to_rest", Callable(_app, "_shock"))
	_route.connect("came_to_rest", func() -> void:
		_rested = true
		_rest_pose = _van.global_transform)
	_route.set("stage", Mission.ENCOUNTER_STAGE)
	_route.call("_spawn_pedestrian")
	_man = _route.get("pedestrian")
	await process_frame
	_skeleton = _man.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for bone in range(_skeleton.get_bone_count()):
		if _skeleton.get_bone_name(bone).ends_with("Hips"):
			_hips_bone = bone
	_skeleton.skeleton_updated.connect(_read_hips)
	var crossing: Node3D = _route.get("crossing")
	var start := int(crossing.get("index")) - RUN_IN
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", start))
	_van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var keeper := LaneKeeper.new(road, start)
	var hips_history: Array[Vector3] = []
	var waited := 0
	while not bool(_man.get("hit")) and waited < 720:
		hips_history.append(_hips_seen)
		_van.set("speed", KMH / 3.6)
		keeper.steer(_van, LANE)
		await physics_frame
		waited += 1
	keeper.release()
	return {"van": _van.global_transform, "clock": float(_van.get("clock")),
		"hips": hips_history[hips_history.size() - 61] if hips_history.size() > 61
			else Vector3.INF}


func _close() -> void:
	_app.queue_free()
	await process_frame
	await process_frame


func _tape_checks() -> void:
	var seen: Dictionary = await _drive_hit(false)
	var impact_frames := 0
	while not _rested and impact_frames < 900:
		await physics_frame
		impact_frames += 1
	var replay: Node = _route.get("replay")
	var taped := replay != null and bool(replay.call("has_tape"))
	var span: float = replay.call("span") if taped else 0.0
	var impact: float = replay.call("impact_at") if taped else 0.0
	_check(taped and _rested and impact >= 2.0 and span - impact >= impact_frames / 60.0 - 0.1,
		("R1: the hit leaves a tape (%s): the impact %.2f s in, %.2f s of it after the impact for "
		+ "the %.2f s the van took to stop") % [taped, impact, span - impact,
		impact_frames / 60.0])
	if taped:
		await _check_shown(replay, seen["van"], seen["hips"])
	await _close()


func _read_hips() -> void:
	if _hips_bone >= 0:
		var pose := _skeleton.get_bone_global_pose(_hips_bone)
		_hips_seen = (_skeleton.global_transform * pose).origin


func _check_shown(replay: Node, van_at_impact: Transform3D, hips_before: Vector3) -> void:
	var impact: float = replay.call("impact_at")
	var rest := _van.global_transform
	replay.call("show_at", impact - 1.0)
	var bodies := _bodies()
	await process_frame
	await process_frame
	var hips_shown := _hips_seen
	replay.call("show_at", impact)
	await physics_frame
	var van_shown := _van.global_position
	replay.call("show_at", 0.0)
	await physics_frame
	var van_back := _van.global_position.distance_to(van_at_impact.origin)
	_check(hips_shown.distance_to(hips_before) <= 0.03
		and van_shown.distance_to(van_at_impact.origin) <= 0.01 and van_back >= 15.0,
		("R2: shown 1 s before the impact his hips are %.3f m from where they were; at the impact "
		+ "the van %.3f m from where it stood; at the start the van %.1f m back up the road") % [
		hips_shown.distance_to(hips_before), van_shown.distance_to(van_at_impact.origin),
		van_back])
	var held := _van.global_transform
	for frame in range(30):
		await physics_frame
	var moved := 0.0
	var now := _bodies()
	for index in range(bodies.size()):
		moved = maxf(moved, bodies[index].distance_to(now[index]))
	var drifted := _van.global_position.distance_to(held.origin)
	_check(moved <= 0.001 and drifted <= 0.0001 and bool(_van.get("replaying")), ("R3: while "
		+ "shown his ragdoll's bodies move %.4f m and the van %.5f m by itself (replaying: %s)")
		% [moved, drifted, _van.get("replaying")])
	replay.call("stop")
	await physics_frame
	var back := _van.global_position.distance_to(rest.origin)
	var after := _bodies()
	var shifted := 0.0
	for index in range(bodies.size()):
		shifted = maxf(shifted, bodies[index].distance_to(after[index]))
	var waited := 0
	while not bool(_route.get("fleeing")) and waited < 1200:
		await physics_frame
		waited += 1
	Input.action_press("accelerate")
	for frame in range(60):
		await physics_frame
	Input.action_release("accelerate")
	var speed := float(_van.get("speed"))
	_check(back <= 0.001 and shifted <= 0.01 and not bool(_van.get("replaying")) and speed > 2.0,
		("R4: after the replay the van is %.4f m from where it stopped, his bodies %.4f m from "
		+ "where they lay; released, W takes the van to %.1f m/s") % [back, shifted, speed])


func _play_checks() -> void:
	var seen: Dictionary = await _drive_hit(true)
	_check_camera_and_number()
	var cutscene: Node = _app.get("cutscene")
	var film: Node = cutscene.get("film")
	var crossing: Node3D = _route.get("crossing")
	var names: Array[String] = []
	var shown := {}
	var early := false
	var loose := false
	var ended_at := -1
	var frame := 0
	while not bool(_route.get("fleeing")) and frame < 1800:
		await physics_frame
		frame += 1
		var playing := bool(cutscene.get("playing"))
		if playing:
			ended_at = -1
			var name := String((cutscene.call("shot_names") as Array)[int(cutscene.get("shot"))])
			if names.is_empty() or names[names.size() - 1] != name:
				names.append(name)
			loose = loose or not bool(_van.get("held"))
			if name == "shelter_camera" and shown.is_empty() and float(cutscene.get("_t")) > 0.6:
				shown = _cctv_frame(cutscene, film, crossing, float(seen["clock"]))
		elif ended_at < 0:
			ended_at = frame
		early = early or (playing and bool(_route.get("fleeing")))
	var settled_after := frame - ended_at if ended_at >= 0 else -1
	_check(not shown.is_empty() and bool(shown["ok"]), "R5: the replay from the shelter camera "
		+ "in the CCTV look: %s" % [shown.get("text", "never shown")])
	var order_ok := names.size() >= 2 and names[0] == "shelter_camera" \
		and names.has("shock") and names.find("shock") > 0
	_check(order_ok and not early and not loose and bool(_route.get("fleeing"))
		and settled_after >= 0 and settled_after <= 30, ("R6: the shots %s, then \"DRIVE.\" %d "
		+ "frames after the last ended (never during one: %s; the van held throughout: %s)") % [
		names, settled_after, not early, not loose])
	await _check_continue()
	await _close()


func _cctv_frame(cutscene: Node, film: Node, crossing: Node3D, clock: float) -> Dictionary:
	var camera := cutscene.get("camera") as Camera3D
	var lens: Vector3 = crossing.call("camera_point")
	var target: Vector3 = crossing.get("centre") + Vector3.UP * 0.5
	var line := PhysicsRayQueryParameters3D.create(camera.global_position, target, 3)
	var clear := _app.get_world_3d().direct_space_state.intersect_ray(line).is_empty()
	var texts: Array = film.call("cctv_texts") if film.has_method("cctv_texts") else []
	var stamp := String(texts[2]) if texts.size() > 2 else ""
	var parts := stamp.split(" ", false)
	var off := INF
	if parts.size() == 2 and parts[0] == "THU" and parts[1].length() == 8:
		var hms := parts[1].split(":")
		var shown := int(hms[0]) * 3600 + int(hms[1]) * 60 + int(hms[2])
		off = absf(shown - fmod(clock, 86400.0))
	var near := camera.global_position.distance_to(lens)
	var ok := near <= 0.5 and camera.is_position_in_frustum(target) and clear \
		and root.get_camera_3d() == camera and not bool(film.call("bars_shown")) \
		and texts.size() > 2 and String(texts[0]).contains("CAM 04") \
		and String(texts[1]).contains("REC") and off <= 4.0
	return {"ok": ok, "text": ("%.2f m from the lens, the crossing in view %s with a clear line "
		+ "%s, bars %s, texts %s (%.0f s off the clock at the impact)") % [near,
		camera.is_position_in_frustum(target), clear, film.call("bars_shown"), texts, off]}


func _check_camera_and_number() -> void:
	var crossing: Node3D = _route.get("crossing")
	var head := crossing.find_child("Head", true, false) as Node3D
	var aim := INF
	var front := INF
	var clear := false
	if head != null and crossing.has_method("camera_close_up"):
		var lens: Vector3 = crossing.call("camera_point")
		var to_crossing: Vector3 = crossing.get("centre") - head.global_position
		aim = rad_to_deg(head.global_basis.z.angle_to(to_crossing))
		front = 0.0
		clear = true
		for view: Transform3D in crossing.call("camera_close_up"):
			front = maxf(front, rad_to_deg(head.global_basis.z.angle_to(view.origin - lens)))
			var line := PhysicsRayQueryParameters3D.create(view.origin, lens, 3)
			clear = clear and _app.get_world_3d().direct_space_state.intersect_ray(line).is_empty()
	_check(aim <= 15.0 and front <= 50.0 and clear, ("R8: the shelter camera's head %.1f degrees "
		+ "off the crossing; the cleanup's close-up %.1f degrees off its front, a clear line to "
		+ "the lens %s") % [aim, front, clear])
	var number: Label3D = null
	for label: Label3D in _van.find_children("*", "Label3D", true, false):
		if label.text == "BR 048" and label.get_parent().name.begins_with("RearDoor"):
			number = label
	var high := number.font_size * number.pixel_size if number != null else 0.0
	var back := number.global_basis.z.dot(_van.global_basis.z) if number != null else 0.0
	_check(number != null and number.shaded and high >= 0.12 and back > 0.9, ("R9: \"BR 048\" on "
		+ "a rear door (%s), lit by the scene (%s), %.2f m high, facing back (%.2f)") % [
		number != null, number.shaded if number != null else false, high, back])


func _check_continue() -> void:
	_app.call("_back_to_title")
	for frame in range(10):
		await process_frame
	_app.call("_begin")
	var cutscene: Node = _app.get("cutscene")
	var played: Array[String] = []
	for frame in range(240):
		await physics_frame
		if bool(cutscene.get("playing")):
			var name := String((cutscene.call("shot_names") as Array)[int(cutscene.get("shot"))])
			if not played.has(name):
				played.append(name)
	var replay: Node = _route.get("replay")
	_check(not played.has("shelter_camera") and not played.has("shock")
		and not bool(replay.call("has_tape")), ("R10: Continue from the hit's checkpoint plays "
		+ "%s and keeps no tape (%s)") % [played if not played.is_empty() else "nothing",
		not bool(replay.call("has_tape"))])


func _skip_checks() -> void:
	await _drive_hit(true)
	var cutscene: Node = _app.get("cutscene")
	var skipped := false
	var back := INF
	var undone := false
	var names: Array[String] = []
	var frame := 0
	while not bool(_route.get("fleeing")) and frame < 1800:
		await physics_frame
		frame += 1
		if not bool(cutscene.get("playing")):
			continue
		var name := String((cutscene.call("shot_names") as Array)[int(cutscene.get("shot"))])
		if names.is_empty() or names[names.size() - 1] != name:
			names.append(name)
		if name == "shelter_camera" and not skipped and float(cutscene.get("_t")) > 1.3:
			skipped = true
			_press("interact")
			await process_frame
			await physics_frame
			back = _van.global_position.distance_to(_rest_pose.origin)
			undone = not bool(_van.get("replaying")) \
				and not bool((_route.get("replay") as Node).call("showing"))
	_check(skipped and back <= 0.001 and undone and names.has("shock")
		and bool(_route.get("fleeing")), ("R7: E in the replay brings the van back to where it "
		+ "stopped (%.4f m) and ends the replay (%s); then the shots %s and \"DRIVE.\" (%s)") % [
		back, undone, names, _route.get("fleeing")])
	await _close()


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)


func _bodies() -> Array[Vector3]:
	var found: Array[Vector3] = []
	var bones: Dictionary = _man.get("bones")
	for name: String in bones:
		found.append((bones[name] as Node3D).global_position)
	return found


func _timeout() -> void:
	_check(false, "The hit replay's checks finish within 400 s")
	_finish()


func _forget_save() -> void:
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)


func _finish() -> void:
	Input.action_release("accelerate")
	print("HIT REPLAY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	_forget_save()
	quit(1 if _failures > 0 else 0)
