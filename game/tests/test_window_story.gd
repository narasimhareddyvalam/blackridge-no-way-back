extends SceneTree
## The window's cutscene tells its story in order (the author, 2026-12-20: "the cut scenes needs to
## build up the story, they cant be random. gun coming up and guard isnt even on the floor. the
## color on the screen is different than games etc."). From a stage 3 save, the keys handed in and
## the coffee taken by E in the drivers' room, the scene played through and sampled every physics
## frame:
## W1 the shots run in story order, by name, under one grade (every shot the same exposure and
##    gamma, so a cut never jumps in colour).
## W2 each man's feet within 5 cm of the floor throughout, and in the reverse shot nothing of the
##    opened pallet (its cartons, its case) between the camera and either man's feet.
## W3 the rifle projects inside the long lens's frame, in front of the camera, while that shot
##    plays.
## W4 by the reverse shot's end the first man faces the window with his pistol raised (it came up
##    from a lowered arm); the second has turned after him.
## W5 no camera of any shot is inside geometry (a small sphere at its eye touches no solid part).
## W6 each shot shows what it is for, read off its camera late in the shot: Ethan in his two shots;
##    through the glass the cup (under 15% of the frame's height, so it frames and does not fill
##    it), the pallet and both men; the case opened on the wrap; in the reverse both men, the window
##    and the pistol's muzzle; none of them behind a solid part of the world.

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const ORDER: Array[String] = ["ethan_window", "through_glass", "case_opened", "long_lens",
	"ethan_reacts", "reverse", "steps_back"]
const WINDOW := Vector3(238.3, 2.8, 129.4)
const FOOT_TOLERANCE := 0.05
const EYE_RADIUS := 0.12
const FRAME_LIMIT := 1500

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _director: Node
var _feet_worst := 0.0
var _feet_seen := 0
var _hidden_feet := 0
var _rifle_seen := 0
var _rifle_off := 0
var _inside: Array[String] = []
var _reverse_end := {}
var _reverse_start := {}
var _grades := {}
var _unseen: Array[String] = []
var _read := {}
var _cup_share := 1.0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(420.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-window-story-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_THREE)
	await _to_the_wait()
	var playing := await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	var names: Array = _director.call("shot_names") if playing else []
	var shots: Array = (_director.get("_shots") as Array).duplicate() if playing else []
	await _sample()
	_check_order(names, shots)
	_check_feet()
	_check_rifle()
	_check_reverse()
	_check_cameras()
	_check_shown()
	_finish()


## Every physics frame while the scene plays: the men's feet, the rifle in the long lens's frame,
## the camera against the world, and the men in the reverse shot's first and last moments.
func _sample() -> void:
	var staging := _cargo.get("_window") as Node3D
	var frames := 0
	while bool(_director.get("playing")) and frames < FRAME_LIMIT and staging != null:
		frames += 1
		await physics_frame
		if not bool(_director.get("playing")):
			break
		var names: Array = _director.call("shot_names")
		var index := int(_director.get("shot"))
		var name := String(names[index]) if index >= 0 and index < names.size() else ""
		_sample_feet(staging, name)
		_sample_camera(name)
		if name == "long_lens" and float(_director.get("_t")) > 0.8:
			_sample_rifle(staging)
		var span_now := float((_director.get("_shots") as Array)[index]["seconds"])
		if index >= 0 and float(_director.get("_t")) > span_now - 0.7 and not _read.has(name):
			_read[name] = true
			_sample_shown(staging, name)
		if name == "reverse":
			var span := float((_director.get("_shots") as Array)[index]["seconds"])
			var at := float(_director.get("_t"))
			if _reverse_start.is_empty():
				_reverse_start = _men_state(staging)
			if at > span - 0.15:
				_reverse_end = _men_state(staging)


func _floor_under(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.8, at + Vector3.DOWN * 1.5,
		1)
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return float(hit["position"].y) if not hit.is_empty() else NAN


## Where the soles of his boots are now: the lowest point of the model as built (its meshes'
## boxes) moved by how far each toe bone has moved from its rest, under each toe.
func _soles(man: Node3D) -> Array[Vector3]:
	var skeleton := man.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var lowest := INF
	for found in man.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		if mesh.skin != null:
			lowest = minf(lowest, (mesh.global_transform * mesh.get_aabb()).position.y)
	var points: Array[Vector3] = []
	for bone in ["mixamorig_LeftToeBase", "mixamorig_RightToeBase"]:
		var index := skeleton.find_bone(bone)
		if index < 0:
			continue
		var now := skeleton.global_transform * skeleton.get_bone_global_pose(index).origin
		var rest := skeleton.global_transform * skeleton.get_bone_global_rest(index).origin
		points.append(Vector3(now.x, lowest + now.y - rest.y, now.z))
	return points


func _sample_feet(staging: Node3D, name: String) -> void:
	for man: Node3D in staging.get("men"):
		var ground := _floor_under(man.global_position)
		var soles := _soles(man)
		if is_nan(ground) or soles.is_empty():
			_feet_worst = INF
			continue
		for sole in soles:
			_feet_worst = maxf(_feet_worst, absf(sole.y - ground))
		_feet_seen += 1
		if name == "reverse":
			for sole in soles:
				if _blocked(_director.get("camera").global_position, sole, staging):
					_hidden_feet += 1


## Whether the opened pallet's cartons or case stand between `from` and `to`.
func _blocked(from: Vector3, to: Vector3, staging: Node3D) -> bool:
	var opened := staging.get("opened") as Node3D
	if opened == null:
		return false
	for child in opened.get_children():
		var part := child as MeshInstance3D
		if part == null or not (part.name.begins_with("Carton") or part.name.begins_with("Case")):
			continue
		var box := part.global_transform * part.get_aabb()
		if box.intersects_segment(from, to) != null:
			return true
	return false


func _sample_rifle(staging: Node3D) -> void:
	var camera := _director.get("camera") as Camera3D
	var rifle := staging.get("rifle") as Node3D
	if camera == null or rifle == null:
		return
	var spot := camera.unproject_position(rifle.global_position)
	var inside := Rect2(Vector2.ZERO, camera.get_viewport().get_visible_rect().size).has_point(
		spot) and not camera.is_position_behind(rifle.global_position)
	_rifle_seen += 1
	if not inside:
		_rifle_off += 1


func _in_view(camera: Camera3D, point: Vector3) -> bool:
	return not camera.is_position_behind(point) and Rect2(Vector2.ZERO,
		camera.get_viewport().get_visible_rect().size).has_point(camera.unproject_position(point))


func _sample_shown(staging: Node3D, name: String) -> void:
	var camera := _director.get("camera") as Camera3D
	var men: Array = staging.get("men")
	var wanted := {}
	var head := _driver.global_position + Vector3.UP * 1.6
	match name:
		"ethan_window", "ethan_reacts":
			wanted["Ethan"] = head
		"through_glass":
			var cup := staging.find_child("CoffeeCup", true, false) as Node3D
			wanted["cup"] = cup.global_position
			wanted["pallet"] = (staging.get("opened") as Node3D).global_position \
				+ Vector3.UP * 0.9
			for man: Node3D in men:
				wanted[man.name] = man.global_position + Vector3.UP * 1.6
			var top := camera.unproject_position(cup.global_position + Vector3.UP * 0.1)
			var bottom := camera.unproject_position(cup.global_position)
			_cup_share = absf(top.y - bottom.y) / camera.get_viewport().get_visible_rect().size.y
		"case_opened":
			wanted["case"] = (staging.get("opened") as Node3D).global_position + Vector3(0.0, 0.3, 0.0)
		"reverse":
			for man: Node3D in men:
				wanted[man.name] = man.global_position + Vector3.UP * 1.6
			wanted["window"] = WINDOW
			var aims: Array = staging.get("_aims")
			wanted["muzzle"] = (aims[0] as Node3D).call("muzzle")
	var exclude: Array[RID] = [_driver.get_rid(), _van.get_rid()]
	var body := (staging.get("opened") as Node3D).get_node_or_null("OpenedPalletBody")
	if body != null:
		exclude.append((body as CollisionObject3D).get_rid())
	for label: String in wanted:
		if label == "Ethan":
			continue
		if not _in_view(camera, wanted[label]):
			_unseen.append("%s: %s" % [name, label])
			continue
		var query := PhysicsRayQueryParameters3D.create(camera.global_position, wanted[label], 1)
		query.exclude = exclude
		var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			_unseen.append("%s: %s behind %s" % [name, label, (hit["collider"] as Node).get_path()])


func _sample_camera(name: String) -> void:
	var camera := _director.get("camera") as Camera3D
	if camera == null:
		return
	var shape := SphereShape3D.new()
	shape.radius = EYE_RADIUS
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, camera.global_position)
	query.collision_mask = 0xFFFFFFFF
	query.exclude = [_driver.get_rid(), _van.get_rid()]
	var hits := _app.get_world_3d().direct_space_state.intersect_shape(query, 4)
	if not hits.is_empty():
		var who := str((hits[0]["collider"] as Node).get_path())
		var note := "%s at %s inside %s" % [name, camera.global_position.snappedf(0.01), who]
		if not _inside.has(note):
			_inside.append(note)


func _men_state(staging: Node3D) -> Dictionary:
	var state := {"faces": [], "aim": [], "pistol": false}
	var aims: Array = staging.get("_aims")
	var men: Array = staging.get("men")
	for index in range(men.size()):
		var man := men[index] as Node3D
		var ahead := man.global_basis.z
		var to := WINDOW - man.global_position
		(state["faces"] as Array).append(rad_to_deg(Vector2(ahead.x, ahead.z).angle_to(
			Vector2(to.x, to.z))))
		(state["aim"] as Array).append(float((aims[index] as Node).get("influence")))
	var pistol := (aims[0] as Node).get("pistol") as Node3D
	state["pistol"] = pistol != null and pistol.visible
	return state


func _check_order(names: Array, shots: Array) -> void:
	for each: Dictionary in shots:
		_grades["%s/%s" % [each.get("exposure"), each.get("gamma")]] = true
	var total := 0.0
	for each: Dictionary in shots:
		total += float(each["seconds"])
	_check(names == ORDER and _grades.size() == 1 and total < 20.0, ("W1: the shots %s in order "
		+ "%s, under one grade (%s), %.1f s in all") % [names, ORDER, _grades.keys(), total])


func _check_feet() -> void:
	_check(_feet_seen > 300 and _feet_worst <= FOOT_TOLERANCE and _hidden_feet == 0, ("W2: the "
		+ "men's feet on the floor in %d samples, the worst %.3f m off it (limit %.2f); feet hidden "
		+ "behind the pallet's cartons or case in the reverse: %d") % [_feet_seen, _feet_worst,
		FOOT_TOLERANCE, _hidden_feet])


func _check_rifle() -> void:
	_check(_rifle_seen > 20 and _rifle_off == 0, ("W3: the rifle inside the long lens's frame in "
		+ "%d of %d samples") % [_rifle_seen - _rifle_off, _rifle_seen])


func _check_reverse() -> void:
	var start_aim: Array = _reverse_start.get("aim", [1.0, 1.0])
	var faces: Array = _reverse_end.get("faces", [180.0, 180.0])
	var aim: Array = _reverse_end.get("aim", [0.0, 0.0])
	var lowered := not start_aim.is_empty() and float(start_aim[0]) < 0.1
	_check(lowered and absf(float(faces[0])) < 12.0 and float(aim[0]) > 0.9
		and bool(_reverse_end.get("pistol", false)) and absf(float(faces[1])) < 25.0,
		("W4: before the reverse his arm is lowered (aim %s), by its end the first man faces the "
		+ "window (%s deg) with his pistol raised (aim %s, drawn %s), the second turned (%s deg)")
		% [start_aim, faces, aim, _reverse_end.get("pistol"), faces])


func _check_shown() -> void:
	_check(_unseen.is_empty() and _read.size() >= 6 and _cup_share < 0.15, ("W6: each shot shows "
		+ "what it is for (not in frame: %s; shots read: %d; the cup %.0f%% of the frame's height)")
		% [_unseen, _read.size(), _cup_share * 100.0])


func _check_cameras() -> void:
	_check(_inside.is_empty(), "W5: no camera inside geometry (%s)" % [_inside])


func _start(save: String) -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	await process_frame
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(1.0)
	_driver = _app.get("driver")
	_cargo = _app.get("cargo")
	_director = _app.get("cutscene") as Node


func _to_the_wait() -> void:
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	_put(_cargo.get("KEY_HATCH"))
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)
	var room: Vector3 = _cargo.get("DRIVERS_ROOM")
	_put(Vector3(room.x, float(_cargo.get("ROOM_FLOOR")), room.z))
	await _seconds(0.3)
	_put(_cargo.get("COFFEE"))
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)


func _put(at: Vector3) -> void:
	_driver.global_position = Vector3(at.x, at.y + 0.05, at.z)
	_driver.velocity = Vector3.ZERO


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _until(done: Callable, limit: float) -> bool:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0
	return bool(done.call())


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The window story's checks finish within 420 s")
	_finish()


func _finish() -> void:
	print("WINDOW STORY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
