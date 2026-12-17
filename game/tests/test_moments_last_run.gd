extends SceneTree
## Rework Plan E, Part 1, task 2 (spec §6.4: "Moment: the barriers drop and the train thunders
## between you and the convoy." "Moment: across the flats, the plane's propeller spins up."; §7.4).
## From Last Run's stage 2 save, the van driven through the back lots as test_race.gd drives it:
## N1 as the train's front enters the coastal crossing the moment "the_train" plays, once: the train
##    at the crossing and the convoy's lead in its frame, nothing solid but the train between.
## N3 the race again (a retry): the train enters the crossing again and the moment isn't replayed.
## N2 from the roadblock's checkpoint, every man down and both boots searched: the moment
##    "the_propeller" plays as the PC-12's engine starts, the plane in its frame and clear.
## From the final review's fix pass (N1's ray no longer passes through the van):
## N4 the train's moment begins only with the van over the line (the race's story at "block"), not
##    while he is still racing the train to the back crossing.

const STAGE_TWO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=2\n"
const AT_ROADBLOCK := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=2\nat=\"roadblock\"\n"
const LINE_Z := -10.0
const COASTAL := Vector3(726.0, 0.0, LINE_Z)
const LOTS: Array[Vector3] = [Vector3(686.0, 0.0, 151.7), Vector3(782.0, 0.0, 151.7),
	Vector3(787.5, 0.0, 146.0), Vector3(787.5, 0.0, -34.0), Vector3(782.0, 0.0, -40.0),
	Vector3(730.0, 0.0, -40.0), Vector3(727.6, 0.0, -46.0)]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _director: Node
var _run_mission: Node
var _loaded := false
var _path: Array[Vector3] = []
var _lengths: Array[float] = []
var _rail := -1.0
var _shots_seen: Array = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-moments-run-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_save(STAGE_TWO)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_director = _app.get("cutscene") as Node
	physics_frame.connect(_tick)
	await _continue()
	await _past_the_call()
	await _check_train(true)
	_run_mission.call("retry_race")
	await _frames(10)
	await _past_the_call_if_ringing()
	await _check_train(false)
	_save(AT_ROADBLOCK)
	await _continue()
	await _check_propeller()
	_finish()


func _save(text: String) -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _continue() -> void:
	_rail = -1.0
	if _loaded:
		_app.call("_back_to_title")
		await _frames(5)
	_loaded = true
	_app.call("_begin")
	_run_mission = _app.get("run") as Node
	await _until(func() -> bool: return String(_run_mission.get("story")) != "" \
		and bool(_run_mission.get("active")), 8.0)
	await _frames(5)


func _past_the_call() -> void:
	var phone := (_app.get("route") as Node).get("phone_call") as Node
	await _until(func() -> bool: return bool(phone.get("ringing_now")), 8.0)
	phone.call("stop")
	_run_mission.call("call_ended")
	await _frames(2)


func _past_the_call_if_ringing() -> void:
	var phone := (_app.get("route") as Node).get("phone_call") as Node
	if bool(phone.get("ringing_now")):
		phone.call("stop")
		_run_mission.call("call_ended")
		await _frames(2)


## Through the back lots on the rail at 13 m/s; the moment watched for as the train's front enters
## the coastal crossing.
func _check_train(first: bool) -> void:
	var line := ((_app.get("world") as Node).get("harbour_flats") as Node).get("port_line") as Node
	var coastal := float(line.call("along_of", COASTAL.x))
	_drive(LOTS, 13.0)
	_shots_seen.clear()
	var framed := false
	var clear := false
	var story_then := ""
	var time := 0.0
	var entered := false
	while time < 60.0:
		await physics_frame
		time += 1.0 / 60.0
		if bool(_director.get("playing")):
			var names: Array = _director.call("shot_names")
			if not _shots_seen.has(names):
				_shots_seen.append(names)
				if names == ["the_train"]:
					var result := _train_framing()
					framed = result[0]
					clear = result[1]
					story_then = String(_run_mission.get("story"))
		var train := _run_mission.get("train") as Node3D
		if train != null and float(train.get("front_along")) >= coastal + 30.0:
			entered = true
		if entered and not bool(_director.get("playing")):
			break
	var played := _shots_seen.count(["the_train"])
	if first:
		_check(played == 1 and framed and clear, ("N1: as the train enters the coastal crossing "
			+ "the moment plays (%d time(s)); the train and the convoy's lead in frame (%s), nothing "
			+ "solid but the train between (%s); shots seen %s") % [played, framed, clear,
			_shots_seen])
		_check(played == 1 and story_then == "block", ("N4: the moment began with the van over the "
			+ "line (the race's story then: %s)") % story_then)
	else:
		_check(entered and played == 0, ("N3: the race again, the train through the crossing "
			+ "(%s), the moment not replayed (%d)") % [entered, played])
	_rail = -1.0
	_van.set("held", false)


## Whether the train at the crossing and the convoy's lead are in the moment's frame, and whether
## the way from its eye to the lead is clear of all but the train.
func _train_framing() -> Array:
	var shots: Array = _director.get("_shots")
	var shot: Dictionary = shots[0]
	var lead := ((_run_mission.get("convoy") as Node).get("suvs") as Array)[0] as Node3D
	var in_frame := _in_frame(shot["from"], shot["fov"].x, COASTAL + Vector3.UP * 2.0) \
		and _in_frame(shot["from"], shot["fov"].x, lead.global_position + Vector3.UP * 1.0)
	var skip: Array[RID] = []
	var train := _run_mission.get("train") as Node
	for body: Node in train.find_children("*", "CollisionObject3D", true, false):
		skip.append((body as CollisionObject3D).get_rid())
	skip.append((lead as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create((shot["from"] as Transform3D).origin,
		lead.global_position + Vector3.UP * 1.0, 1, skip)
	var free := _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	return [in_frame, free]


func _check_propeller() -> void:
	var roadblock := _run_mission.get("roadblock") as Node
	await _until(func() -> bool: return String(_run_mission.get("_title")) == "BLIND THEM", 40.0)
	for man: Node3D in roadblock.get("men"):
		man.call("shot", man.global_position + Vector3.UP * 1.65, man.global_position
			+ Vector3.FORWARD)
	await _until(func() -> bool: return String(_run_mission.get("_title")) == "SEARCH THE CARS",
		5.0)
	var suvs: Array = (_run_mission.get("convoy") as Node).get("suvs")
	var names: Array = []
	var framed := false
	var free := false
	for index in range(2):
		var suv := suvs[index] as Node3D
		_app.call("_stand_ethan", suv.global_transform * Vector3(0.0, 0.0, 3.85), suv.global_position)
		await _frames(3)
		await _press("interact")
		await _frames(5)
		if bool((_app.get("hud") as Node).call("document_visible")):
			await _press("interact")
			await _frames(3)
	var waited := 0.0
	while waited < 6.0:
		if bool(_director.get("playing")):
			names = _director.call("shot_names")
			if names == ["the_propeller"]:
				var shot: Dictionary = (_director.get("_shots") as Array)[0]
				var field := _run_mission.get("airfield") as Node
				var plane := field.get("plane") as Node3D
				var nose := plane.global_transform * Vector3(0.0, 2.0, -7.15)
				framed = _in_frame(shot["from"], shot["fov"].x, nose)
				var query := PhysicsRayQueryParameters3D.create((shot["from"] as Transform3D).origin,
					nose, 1, [_van.get_rid()])
				var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
				free = hit.is_empty() or (hit["position"] as Vector3).distance_to(nose) < 8.0
				break
		await physics_frame
		waited += 1.0 / 60.0
	_check(names == ["the_propeller"] and framed and free, ("N2: at the decoy the moment plays "
		+ "(%s), the plane in its frame (%s) and clear across the flats (%s)") % [names, framed,
		free])


func _in_frame(view: Transform3D, fov: float, at: Vector3) -> bool:
	var local := view.affine_inverse() * at
	if local.z >= -0.01:
		return false
	var half := tan(deg_to_rad(fov) / 2.0)
	return absf(local.y / -local.z) < half and absf(local.x / -local.z) < half * 16.0 / 9.0


func _drive(points: Array[Vector3], speed: float) -> void:
	_path.clear()
	_lengths.clear()
	var total := 0.0
	for index in range(points.size()):
		if index > 0:
			total += Vector2(points[index].x - points[index - 1].x, points[index].z
				- points[index - 1].z).length()
		_path.append(points[index])
		_lengths.append(total)
	_rail = 0.0
	set_meta("speed", speed)
	_van.set("held", true)


func _tick() -> void:
	if _rail < 0.0 or _path.is_empty():
		return
	_rail = minf(_rail + float(get_meta("speed", 13.0)) / 60.0, _lengths[-1])
	var index := 1
	while index < _path.size() - 1 and _lengths[index] < _rail:
		index += 1
	var span := maxf(_lengths[index] - _lengths[index - 1], 0.001)
	var at := _path[index - 1].lerp(_path[index], clampf((_rail - _lengths[index - 1]) / span,
		0.0, 1.0))
	var ahead := Vector3(_path[index].x - _path[index - 1].x, 0.0, _path[index].z
		- _path[index - 1].z).normalized()
	at.y = _ground(at)
	_van.call("recover", Transform3D(Basis.looking_at(ahead, Vector3.UP), at + Vector3.UP * 0.1))


func _ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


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


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "Last Run's moments checks finish within 500 s")
	_finish()


func _finish() -> void:
	print("MOMENTS LAST RUN RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
