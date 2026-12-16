extends SceneTree
## Rework Plan D, Part 1, task 3 (C78; spec §6.1, §7.3; C72): meanwhile at the crossing. Mission 1
## ended after the hit (Ethan seated by the app's own _enter_van, the hit as the hit's own tests
## drive it, the descent and bay 2 placed):
## C1 after the black, the cutscene plays the spec's seven shots in order (far, boots,
##    through_glass, doors, camera, phone, rise), the dark van and two men at the crossing by the
##    man on the road; "BR zero four eight." is said; the shelter camera's light, on at first, is
##    out by its end; the man on the road is gone after.
## C2 then the title screen.
## C3 skipped, the title screen follows, the staging is freed, and the man on the road is gone.
## C4 Continue into Mission 2 doesn't play it again; the shelter's camera stands there, lit.
## C5 and Mission 2 starts without an engine error: the title came on a physics frame, so the pause
##    left no body waiting in the physics server's query list for its first step after Continue.

const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const SEVEN: Array[String] = ["far", "boots", "through_glass", "doors", "camera", "phone", "rise"]

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _route: Node
var _road: RefCounted
var _hud: CanvasLayer
var _cutscene: Node
var _crossing: Node3D
var _scratch: String
var _catcher := Catcher.new()


class Catcher extends Logger:
	var caught: Array[String] = []
	var watching := false
	var _lock := Mutex.new()

	func watch(on: bool) -> void:
		_lock.lock()
		watching = on
		_lock.unlock()

	func _log_error(function: String, file: String, line: int, code: String, _rationale: String,
			_notify: bool, _type: int, _traces: Array[ScriptBacktrace]) -> void:
		_lock.lock()
		if watching:
			caught.append("%s (%s:%d, %s)" % [code, file, line, function])
		_lock.unlock()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	OS.add_logger(_catcher)
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-cleanup-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _open()
	await _hit_and_park()
	var lit_first := _camera_lit()
	await _until(func() -> bool: return _shot_name() == "far", 40.0)
	var shots: Array[String] = []
	var said := false
	var staged := false
	var out_in_scene := false
	var time := 0.0
	while time < 80.0 and bool(_cutscene.get("playing")):
		var name := _shot_name()
		if shots.is_empty() or shots[-1] != name:
			shots.append(name)
		said = said or String(_hud.call("subtitle")).contains("BR zero four eight")
		out_in_scene = out_in_scene or (name == "rise" and not _camera_lit())
		var cleanup := _app.get_node_or_null("CrossingCleanup")
		if cleanup != null and cleanup.get("van") != null:
			var near := (cleanup.get("van") as Node3D).global_position.distance_to(
				_crossing.get("centre")) < 40.0
			staged = staged or (near and (cleanup.get("men") as Array).size() == 2)
		await physics_frame
		time += 1.0 / 60.0
	var body := _route.get("pedestrian") as Node3D
	var gone := body == null or not body.is_visible_in_tree()
	_check(shots == SEVEN and said and staged and lit_first and out_in_scene and gone, ("C1: the "
		+ "shots %s, the van and two men by the man on the road (%s), \"BR zero four eight.\" "
		+ "(%s), the camera's light on (%s) then out (%s), the man gone after (%s)") % [shots,
		staged, said, lit_first, out_in_scene, gone])
	await _until(func() -> bool: return bool(_app.get("_on_title")), 20.0)
	_check(bool(_app.get("_on_title")), "C2: then the title screen")
	await _open()
	await _hit_and_park()
	await _until(func() -> bool: return _shot_name() == "far", 40.0)
	await _frames(90)
	await _press("interact")
	await _until(func() -> bool: return bool(_app.get("_on_title")), 20.0)
	await _frames(5)
	var body_now := _route.get("pedestrian") as Node3D
	_check(bool(_app.get("_on_title")) and _app.get_node_or_null("CrossingCleanup") == null
		and (body_now == null or not body_now.is_visible_in_tree()), ("C3: skipped, the title "
		+ "screen (%s), the staging freed (%s), the man on the road gone") % [
		_app.get("_on_title"), _app.get_node_or_null("CrossingCleanup") == null])
	_catcher.watch(true)
	_app.call("_begin")
	var replayed := false
	time = 0.0
	while time < 20.0:
		replayed = replayed or SEVEN.has(_shot_name())
		await physics_frame
		time += 1.0 / 60.0
	_catcher.watch(false)
	_check(not replayed and _camera_lit(), ("C4: Continue into Mission 2 doesn't play it again "
		+ "(%s); the shelter's camera is lit (%s)") % [not replayed, _camera_lit()])
	_check(_catcher.caught.is_empty(), "C5: Mission 2 starts without an engine error (%d: %s)" % [
		_catcher.caught.size(), _catcher.caught.slice(0, 2)])
	_finish()


func _open() -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	_road = _app.get_node("IndustrialLoop").get("road")
	_crossing = _app.get_node("IndustrialLoop").get("crossing") as Node3D
	await process_frame
	_app.call("_resume")
	await physics_frame
	_hud = _app.get("hud")
	_cutscene = _app.get("cutscene")
	_app.call("_enter_van")
	await _frames(5)


func _hit_and_park() -> void:
	_route.set("stage", Mission.ENCOUNTER_STAGE)
	_route.call("_spawn_pedestrian")
	var pedestrian: Node3D = _route.get("pedestrian")
	var start := int(_crossing.get("index")) - RUN_IN
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", start))
	_van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var keeper := LaneKeeper.new(_road, start)
	var waited := 0.0
	while not bool(pedestrian.get("hit")) and waited < 12.0:
		_van.set("speed", KMH / 3.6)
		keeper.steer(_van, LANE)
		await physics_frame
		waited += 1.0 / 60.0
	keeper.release()
	await _until(func() -> bool: return bool(_route.get("fleeing")), 30.0)
	var targets: Array = Mission.TARGETS
	var headings: Array = Mission.HEADINGS
	_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[3])),
		(targets[3] as Vector3) + Vector3.UP * 0.1))
	await _until(func() -> bool: return int(_route.get("stage")) == 4, 5.0)
	_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[4])),
		(targets[4] as Vector3) + Vector3.UP * 0.1))
	Input.action_press("handbrake")
	await _until(func() -> bool: return bool(_route.get("complete")), 10.0)
	Input.action_release("handbrake")


func _camera_lit() -> bool:
	return _crossing.has_method("camera_lit") and bool(_crossing.call("camera_lit"))


func _shot_name() -> String:
	if not bool(_cutscene.get("playing")):
		return ""
	var shots: Array = _cutscene.get("_shots")
	var index := int(_cutscene.get("shot"))
	return String((shots[index] as Dictionary).get("name", "")) if index >= 0 \
		and index < shots.size() else ""


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The cleanup's checks finish within 500 s")
	_finish()


func _finish() -> void:
	OS.remove_logger(_catcher)
	Input.action_release("handbrake")
	print("CLEANUP RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
