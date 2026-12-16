extends SceneTree
## Rework Plan C, Part 3b, task 2 (spec §6.4 step 11: "Adrian's SUV comes after you across the
## airfield"; §7.3 M4 the service gate: "Adrian's SUV slides in and he steps out, backlit by his
## own headlights"). On Last Run's stage 4 save (Lily in the hangar's office), the kneel played by
## E, Lily aboard, the van then driven on a rail to the service gate:
## A1 an SUV comes from the hangar's apron after the van, lit on high beams, behind it within 35 m
##    all the way and never within 1 m bumper to bumper.
## A2 at the gate scene the SUV stands stopped behind Adrian's mark, its lights on, and Adrian
##    starts at its driver's door, the SUV behind him from Ethan's side (backlit).
## A3 back to the title and Continue leave no such SUV (Lily is in the office again).

const STAGE_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"
const PATH: Array[Vector3] = [Vector3(960.0, 0.0, -140.0), Vector3(976.0, 0.0, -134.0),
	Vector3(990.0, 0.0, -122.0), Vector3(994.0, 0.0, -104.0), Vector3(990.0, 0.0, -88.0)]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _run_mission: Node
var _rail := -1.0
var _rail_speed := 0.0
var _path: Array[Vector3] = []
var _lengths: Array[float] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-adrians-suv-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(30)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_run_mission = _app.get("run") as Node
	var lily := _run_mission.get("lily") as Node3D
	_app.call("_stand_ethan", lily.global_position + Vector3(0.0, 0.0, -1.2),
		lily.global_position)
	await _frames(20)
	await _press("interact")
	await _until(func() -> bool: return bool(_van.get("occupied")) \
		and String(_run_mission.get("story")) == "out", 20.0)
	await _frames(10)
	_lay_path()
	_van.set("held", true)
	physics_frame.connect(_tick)
	_rail = 0.0
	_rail_speed = 6.0
	var found := false
	var lit := true
	var near := true
	var least := INF
	var time := 0.0
	while time < 30.0 and _rail < _lengths[-1] - 0.5:
		var suv := _suv()
		if suv != null:
			found = true
			lit = lit and bool(suv.get("lights_on")) and bool(suv.get("high_beams"))
			if time > 4.0:
				near = near and suv.global_position.distance_to(_van.global_position) <= 35.0
			least = minf(least, suv.global_position.distance_to(_van.global_position) - 2.85
				- 3.01)
		await physics_frame
		time += 1.0 / 60.0
	_check(found and lit and near and least >= 1.0, ("A1: with Lily aboard an SUV came after "
		+ "the van (%s), lit on high beams (%s), within 35 m (%s), at least %.1f m bumper to "
		+ "bumper") % [found, lit, near, least])
	_rail = -1.0
	Input.action_press("handbrake")
	await _until(func() -> bool: return String(_run_mission.get("story")) == "gate_scene", 10.0)
	Input.action_release("handbrake")
	await _seconds(6.0)
	var suv := _suv()
	var adrian := _run_mission.get("adrian") as Node3D
	var ethan: Vector3 = _run_mission.get("_ethan_at")
	var from_door := false
	var backlit := false
	var stopped := false
	if suv != null and adrian != null:
		var door := suv.global_transform * Vector3(-1.1, 0.0, -0.8)
		var start: Vector3 = _run_mission.get("_adrian_from")
		from_door = Vector2(start.x - door.x, start.z - door.z).length() < 1.5
		backlit = (adrian.global_position - ethan).dot(suv.global_position
			- adrian.global_position) > 0.0
		stopped = bool((_run_mission.get("_adrian_follower") as Node).get("stopped"))
	_check(suv != null and stopped and bool(suv.get("lights_on")) and from_door and backlit, (
		"A2: at the gate the SUV stopped (%s), lit (%s), Adrian from its driver's door (%s), the "
		+ "SUV behind him from Ethan (%s)") % [stopped, suv != null and bool(suv.get("lights_on")),
		from_door, backlit])
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_begin")
	await _seconds(2.0)
	_check(_suv() == null, "A3: back to the title and Continue: no SUV of Adrian's left (%s)" % [
		_suv()])
	_finish()


func _suv() -> Node3D:
	for found in root.find_children("*", "AnimatableBody3D", true, false):
		if String(found.name).begins_with("AdriansSuv") and not found.is_queued_for_deletion():
			return found as Node3D
	return null


func _lay_path() -> void:
	_path.clear()
	_lengths.clear()
	var total := 0.0
	for index in range(PATH.size()):
		if index > 0:
			total += Vector2(PATH[index].x - PATH[index - 1].x, PATH[index].z
				- PATH[index - 1].z).length()
		_path.append(PATH[index])
		_lengths.append(total)


func _at(along: float) -> Transform3D:
	var index := 1
	while index < _path.size() - 1 and _lengths[index] < along:
		index += 1
	var span := maxf(_lengths[index] - _lengths[index - 1], 0.001)
	var at := _path[index - 1].lerp(_path[index], clampf((along - _lengths[index - 1]) / span,
		0.0, 1.0))
	var ahead := Vector3(_path[index].x - _path[index - 1].x, 0.0, _path[index].z
		- _path[index - 1].z).normalized()
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		at.y = (hit.position as Vector3).y
	return Transform3D(Basis.looking_at(ahead, Vector3.UP), at + Vector3.UP * 0.1)


func _tick() -> void:
	if _rail < 0.0:
		return
	_rail = minf(_rail + _rail_speed / 60.0, _lengths[-1])
	_van.call("recover", _at(_rail))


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


func _seconds(seconds: float) -> void:
	var time := 0.0
	while time < seconds:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "Adrian's SUV's checks finish within 300 s")
	_finish()


func _finish() -> void:
	Input.action_release("handbrake")
	print("ADRIANS SUV RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
