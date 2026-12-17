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
## R4 after stop() the van is where it stopped and the man's bodies where they were (1 cm each: at
##    rest the van may still creep under 0.05 m/s; 1.2 mm seen at 39 km/h, the final review);
##    once released the van drives again (W).
## In play:
## R5 at the van's stop the replay plays from the shelter camera's lens: the crossing, the impact's
##    place and the van's front plate as it comes (its number, as Mission 3's video reads it) in
##    its view with clear lines, the plate facing it, and no part of its own shelter across
##    its frame's middle or lower edge within 6 m (the roof's own shape, the final review's
##    finding 1); in the CCTV look: no bars, "CAM 04", REC, and the canon time, "THU  23:52:0x"
##    (Mission 3's "A bus shelter's camera, Thursday, 23:52"; the review's finding 2).
## R6 then Ethan's shock, then "DRIVE.": never while a cutscene plays, the van held till then; the
##    tape let go once played.
## R7 E in the replay after its first 1.5 s ends it with the van and the man back at once; the
##    shock still plays, then "DRIVE.".
## R8 the shelter camera's head faces the crossing (within 15 degrees), and the cleanup's close-up
##    of it sees its front (within 50 degrees) with a clear line to the lens.
## R9 the van shows its number once: its own "BR 048" plate on the left rear door, nothing
##    lettered beside it (the review's finding 3).
## R10 Continue from the hit's checkpoint plays neither the replay nor the shock, keeps no tape and
##    records nothing.
## R11 E in the replay's first moments doesn't skip it (E is a driver's first key after a crash).
## R12 in the replay the van's stop lamps and wheels are as they were on the road: no braking
##    shown before the impact, braking once Ethan brakes (REACTION after it) and before the van
##    reaches the camera, the wheels turning.
## R13 on the camera's last frame before the impact it sees him: his hips in its frame with a clear
##    line from its lens, the van's body counted (the author, on the first look: the shelter moved
##    past the crossing so the camera faces the oncoming van; it had stood behind the van, whose
##    body hid the hit). At the impact itself his hips are inside the van's box collider.
## R14 the footage ends as the van reaches the camera and holds there: through its last moment the
##    van shows its nose at or past the camera's plane across its way, by less than one camera
##    frame's travel, its wheels still, and the time is the held frame's; the van stopped further
##    on, out of its view (the first look's last 2 s went nearly black).
## R15 the footage's end is one of the camera's frames: on a tape whose van passes a point between
##    two of them, reaches() gives the first (15 a second from the impact) with its nose at or past
##    the point, the one before it short of it (the final review of task 4, finding 1).

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const HitReplay = preload("res://features/missions/night_freight/hit_replay.gd")
const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
## The van's front plate in its own frame, just off its face: the Iveco model sits at
## VanPresentation's IVECO_PLACE and its plate where oncoming_van.gd lays its own. Mission 3's video
## reads the van's number off it, so the footage sees it face on (within PLATE_SEEN degrees).
const FRONT_PLATE := Vector3(0.0, 0.578, -2.6)
const PLATE_SEEN := 60.0
## The van's nose, ahead of its centre (van_presentation.gd's FRONT_PROFILE).
const NOSE := 2.5
## The camera's frames a second; Ethan brakes this long after the impact (the mission's REACTION),
## the stop lamps checked from a little after.
const CAMERA_FPS := 15.0
const BRAKES_AFTER := 0.6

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
	_check_reach_on_frames()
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
		"struck": _man.call("hips_position"),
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
	_check(back <= 0.01 and shifted <= 0.01 and not bool(_van.get("replaying")) and speed > 2.0,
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
	var braked := false
	var braked_after := false
	var struck_checked := false
	var struck_seen := false
	var struck_note := "never checked"
	var span := 0.0
	var spun := 0.0
	var tyre: Node3D = (_van.get_node("VanPresentation").get("_tires") as Array)[0]
	var turned := tyre.rotation.x
	var replay: Node = _route.get("replay")
	var impact := 0.0
	var lens: Vector3 = crossing.call("camera_point")
	var reach := INF
	var stamps: Array[String] = []
	var ending := 0.0
	var held_stamp := ""
	var held_turn := INF
	var held_spun := 0.0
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
			var t := float(cutscene.get("_t"))
			if name == "shelter_camera" and impact <= 0.0 and bool(replay.call("has_tape")):
				impact = replay.call("impact_at")
				span = replay.call("span")
				ending = float(_route.get("_footage_end"))
				held_stamp = replay.call("stamp_at", ending)
			if name == "shelter_camera" and shown.is_empty() and t > 0.6:
				shown = _cctv_frame(cutscene, film, crossing, seen["struck"])
			if name == "shelter_camera" and t > 0.5 and t < impact - 0.3:
				braked = braked or bool(_van.get("braking"))
				spun = maxf(spun, absf(tyre.rotation.x - turned))
			var length := float(((cutscene.get("_shots") as Array)[int(cutscene.get("shot"))]
				as Dictionary)["seconds"])
			if name == "shelter_camera" and impact > 0.0 and t > impact + BRAKES_AFTER \
					and t < ending:
				braked_after = braked_after or bool(_van.get("braking"))
			if name == "shelter_camera" and span > 0.0 and t > length - 0.5:
				reach = (lens - _van.global_position).dot(-_van.global_basis.z) - NOSE
				var texts: Array = film.call("cctv_texts")
				if texts.size() > 2 and not stamps.has(String(texts[2])):
					stamps.append(String(texts[2]))
				if held_turn == INF:
					held_turn = tyre.rotation.x
				held_spun = maxf(held_spun, absf(tyre.rotation.x - held_turn))
			if name == "shelter_camera" and impact > 0.0 and t >= impact - 1.0 / CAMERA_FPS \
					and t < impact and not struck_checked:
				struck_checked = true
				var eye := cutscene.get("camera") as Camera3D
				var skip: Array[RID] = []
				for bone: Node3D in (_man.get("bones") as Dictionary).values():
					skip.append((bone as CollisionObject3D).get_rid())
				var line := PhysicsRayQueryParameters3D.create(eye.global_position, _hips_seen,
					3, skip)
				var met := _app.get_world_3d().direct_space_state.intersect_ray(line)
				struck_seen = met.is_empty() and eye.is_position_in_frustum(_hips_seen)
				struck_note = "nothing" if met.is_empty() \
					else String((met["collider"] as Node).name)
		elif ended_at < 0:
			ended_at = frame
		early = early or (playing and bool(_route.get("fleeing")))
	var settled_after := frame - ended_at if ended_at >= 0 else -1
	_check(not shown.is_empty() and bool(shown["ok"]), "R5: the replay from the shelter camera "
		+ "in the CCTV look: %s" % [shown.get("text", "never shown")])
	var order_ok := names.size() >= 2 and names[0] == "shelter_camera" \
		and names.has("shock") and names.find("shock") > 0
	var kept := bool(replay.call("has_tape"))
	_check(order_ok and not early and not loose and bool(_route.get("fleeing"))
		and settled_after >= 0 and settled_after <= 30 and not kept, ("R6: the shots %s, then "
		+ "\"DRIVE.\" %d frames after the last ended (never during one: %s; the van held "
		+ "throughout: %s); the tape let go after (%s)") % [names, settled_after, not early,
		not loose, not kept])
	_check(not braked and braked_after and spun > 0.5, ("R12: in the replay the stop lamps show "
		+ "braking before the impact: %s, and once Ethan brakes, before the van reaches the "
		+ "camera: %s; the wheels turn %.2f radians") % [braked, braked_after, spun])
	var stopped := (lens - _rest_pose.origin).dot(-_rest_pose.basis.z)
	var frame_travel := KMH / 3.6 / CAMERA_FPS + 0.05
	_check(reach <= 0.0 and reach > -frame_travel and stamps.size() == 1
		and stamps[0] == held_stamp and held_spun <= 0.01 and stopped < 0.0, ("R14: through "
		+ "the footage's last moment the van's nose is %.2f m past the camera's plane across its "
		+ "way (one camera frame's travel %.2f m), its wheels turning %.2f radians, the time on "
		+ "it %s (the held frame's %s); it stopped %.1f m past the camera") % [-reach,
		frame_travel, held_spun, stamps, held_stamp, -stopped])
	_check(struck_seen, ("R13: on the camera's last frame before the impact it sees him: the line "
		+ "from its lens to his hips meets %s") % struck_note)
	await _check_continue()
	await _close()


## R15: a tape of a van driving straight on at 0.2 m a physics frame, its impact at frame 40, past a
## point its nose reaches at frame 89, 49 frames on: between the camera's frames 12 and 13.
func _check_reach_on_frames() -> void:
	var tape := HitReplay.new()
	root.add_child(tape)
	var van := CharacterBody3D.new()
	var man := Node3D.new()
	root.add_child(van)
	root.add_child(man)
	var vans: Array[Transform3D] = []
	for frame in range(200):
		vans.append(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.2 * frame)))
	tape.set("_van", van)
	tape.set("_man", man)
	tape.set("_vans", vans)
	tape.set("_impact", 40)
	tape.set("_start", 0)
	var point := Vector3(0.0, 0.0, -0.2 * 88.5 - NOSE)
	var end := tape.reaches(point)
	var steps := (end - tape.impact_at()) * CAMERA_FPS
	var on_frames := absf(steps - roundf(steps)) < 0.001
	var frame := 40 + roundi(steps * HitReplay.PHYSICS_FPS / CAMERA_FPS)
	var past := (point - vans[frame].origin).dot(Vector3.FORWARD) <= NOSE
	var short_before := (point - vans[frame - 4].origin).dot(Vector3.FORWARD) > NOSE
	_check(on_frames and past and short_before, ("R15: the footage's end %.3f s, %.2f camera "
		+ "frames after the impact (on one: %s); its frame %d with the nose at or past the point: "
		+ "%s, the camera frame before short of it: %s") % [end, steps, on_frames, frame, past,
		short_before])
	tape.free()
	van.free()
	man.free()


func _cctv_frame(cutscene: Node, film: Node, crossing: Node3D, struck: Vector3) -> Dictionary:
	var camera := cutscene.get("camera") as Camera3D
	var lens: Vector3 = crossing.call("camera_point")
	var space := _app.get_world_3d().direct_space_state
	var seen := 0
	var missed: Array[String] = []
	var plate := _van.global_transform * FRONT_PLATE
	var targets := {"the crossing": crossing.get("centre") + Vector3.UP * 0.5,
		"the impact": struck + Vector3.UP * 0.3, "the van's front plate": plate}
	var facing := rad_to_deg((-_van.global_basis.z).angle_to(camera.global_position - plate))
	for name: String in targets:
		var target: Vector3 = targets[name]
		var line := PhysicsRayQueryParameters3D.create(camera.global_position, target, 3,
			[_van.get_rid()])
		var hit := space.intersect_ray(line)
		if target == plate and facing > PLATE_SEEN:
			missed.append("the van's front plate turned %.0f degrees from it" % facing)
		elif not camera.is_position_in_frustum(target):
			missed.append("%s out of frame (%.1f m off)" % [name,
				camera.global_position.distance_to(target)])
		elif not hit.is_empty():
			missed.append("%s behind %s" % [name, (hit["collider"] as Node).name])
		else:
			seen += 1
	var blocked := _shelter_in_frame(camera, crossing)
	var texts: Array = film.call("cctv_texts") if film.has_method("cctv_texts") else []
	var stamp := String(texts[2]) if texts.size() > 2 else ""
	var canon := stamp.begins_with("THU  23:52:0") and stamp.length() == 13 \
		and int(stamp.right(1)) >= 4
	var near := camera.global_position.distance_to(lens)
	var ok := near <= 0.5 and seen == targets.size() and blocked.is_empty() \
		and root.get_camera_3d() == camera and not bool(film.call("bars_shown")) \
		and texts.size() > 2 and String(texts[0]).contains("CAM 04") \
		and String(texts[1]).contains("REC") and canon
	return {"ok": ok, "text": ("%.2f m from the lens, %d of %d places in view with clear lines "
		+ "(the crossing, the impact, the van's front plate; missed %s), its shelter across the "
		+ "frame at %s, bars %s, texts %s") % [near, seen, targets.size(), missed, blocked,
		film.call("bars_shown"), texts]}


## Where the shelter's own roof crosses the camera's frame within 6 m: through its middle, its
## lower corners and its lower edge's middle (the roof's own box, collider or not).
func _shelter_in_frame(camera: Camera3D, crossing: Node3D) -> Array[String]:
	var found: Array[String] = []
	var size := root.get_visible_rect().size
	var points := {"middle": size / 2.0, "lower left": Vector2(1.0, size.y - 1.0),
		"lower right": Vector2(size.x - 1.0, size.y - 1.0),
		"lower middle": Vector2(size.x / 2.0, size.y - 1.0)}
	for mesh: MeshInstance3D in crossing.get_node("Shelter").find_children("*", "MeshInstance3D",
			false, false):
		var box := mesh.get_aabb()
		if box.size.x < 3.0 or box.size.y > 0.1:
			continue
		var roof := mesh.global_transform * box
		for name: String in points:
			var origin := camera.project_ray_origin(points[name])
			var hit: Variant = roof.intersects_ray(origin, camera.project_ray_normal(points[name]))
			if hit != null and origin.distance_to(hit as Vector3) < 6.0:
				found.append(name)
	return found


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
	var lettered: Array[String] = []
	for label: Label3D in _van.find_children("*", "Label3D", true, false):
		if label.get_parent().name.begins_with("RearDoor"):
			lettered.append(label.text)
	_check(lettered.is_empty(), ("R9: the van shows its number once, its own plate on the left "
		+ "rear door; lettered beside it: %s") % [lettered])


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
	var recording: bool = replay.call("recording") if replay.has_method("recording") else true
	_check(not played.has("shelter_camera") and not played.has("shock")
		and not bool(replay.call("has_tape")) and not recording, ("R10: Continue from the hit's "
		+ "checkpoint plays %s, keeps no tape (%s) and records nothing (%s)") % [played
		if not played.is_empty() else "nothing", not bool(replay.call("has_tape")),
		not recording])


func _skip_checks() -> void:
	await _drive_hit(true)
	var cutscene: Node = _app.get("cutscene")
	var skipped := false
	var tried := false
	var held := false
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
		if name == "shelter_camera" and not tried and float(cutscene.get("_t")) > 0.3:
			tried = true
			_press("interact")
			await process_frame
			await physics_frame
			held = bool(cutscene.get("playing")) and String((cutscene.call("shot_names") as Array)[
				int(cutscene.get("shot"))]) == "shelter_camera"
		if name == "shelter_camera" and not skipped and float(cutscene.get("_t")) > 1.7:
			skipped = true
			_press("interact")
			await process_frame
			await physics_frame
			back = _van.global_position.distance_to(_rest_pose.origin)
			undone = not bool(_van.get("replaying")) \
				and not bool((_route.get("replay") as Node).call("showing"))
	_check(tried and held, "R11: E 0.3 s into the replay doesn't skip it (still playing: %s)"
		% held)
	_check(skipped and back <= 0.001 and undone and names.has("shock")
		and bool(_route.get("fleeing")), ("R7: E in the replay after its first 1.5 s brings the "
		+ "van back to where it stopped (%.4f m) and ends the replay (%s); then the shots %s and "
		+ "\"DRIVE.\" (%s)") % [back, undone, names, _route.get("fleeing")])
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
