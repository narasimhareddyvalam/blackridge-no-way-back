extends SceneTree
## Rework Plan A, task 5 (design §9.1; docs/superpowers/plans/2026-12-15-rework-a-camera.md): the
## speed and gear readout. In third person at the wheel, where the dashboard is out of sight, the
## corner reads the van's speed and gear ("42 km/h  D", "0 km/h  R"); in first person the gauges do
## that and it is empty, as it is on foot and during a cutscene.

const START := 1000
const LANE := 1.0
const CRUISE := 30.0 / 3.6

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _road: RefCounted


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-view-readout-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await _ticks(5)
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", START))
	_van.call("recover", Transform3D(basis, points[START] + basis.x * LANE + Vector3.UP * 0.1))
	await _ticks(20)
	await _check_driving()
	await _check_reverse()
	await _check_cutscene()
	await _check_first_person()
	await _check_on_foot()
	_finish()


func _readout() -> String:
	return String(_hud.call("drive_readout")) if _hud.has_method("drive_readout") else "<none>"


func _check_driving() -> void:
	var keeper: RefCounted = preload("res://tests/lane_keeper.gd").new(_road, START)
	for tick in range(90):
		_van.set("speed", CRUISE)
		keeper.call("steer", _van, LANE)
		await physics_frame
	await process_frame
	await process_frame
	var said := _readout()
	var actual := absf(float(_van.get("actual_speed"))) * 3.6
	var parts := said.split(" ", false)
	var reading := int(parts[0]) if parts.size() == 3 else -100
	keeper.call("release")
	_check(parts.size() == 3 and parts[1] == "km/h" and parts[2] == "D" and absi(reading
		- roundi(actual)) <= 1 and said.contains("km/h  D"),
		"R1: in third person at about 30 km/h the corner reads the speed and gear (\"%s\", " % said
		+ "the van at %.1f km/h)" % actual)
	_van.set("speed", 0.0)
	await _ticks(40)


func _check_reverse() -> void:
	await _gear_to(-1)
	await _ticks(10)
	var said := _readout()
	await _gear_to(1)
	await _ticks(10)
	_check(said.ends_with("  R"), "R2: in reverse it reads R (\"%s\")" % said)


func _check_cutscene() -> void:
	var cutscene: Node = _app.get("cutscene")
	var at := _van.global_transform * Transform3D(Basis.IDENTITY, Vector3(4.0, 2.0, -6.0))
	var view := Transform3D(Basis.looking_at(_van.global_position - at.origin, Vector3.UP),
		at.origin)
	cutscene.call("play", [{"name": "probe", "seconds": 1.0, "fov": Vector2(50.0, 50.0),
		"from": view, "to": view}], _hud, _app.get("driver"), _van.call("get_camera"))
	await _ticks(10)
	var said := _readout()
	var waited := 0
	while bool(cutscene.get("playing")) and waited < 600:
		await physics_frame
		waited += 1
	await _ticks(5)
	_check(said.is_empty(), "R5: during a cutscene it is empty (\"%s\")" % said)


func _check_first_person() -> void:
	await _tap()
	await process_frame
	await process_frame
	var said := _readout()
	await _tap()
	_check(said.is_empty(), "R3: in first person, where the gauges read it, it is empty (\"%s\")"
		% said)


func _check_on_foot() -> void:
	await _press("interact")
	var waited := 0
	while (_van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await process_frame
	await process_frame
	var said := _readout()
	_check(not _van.occupied and said.is_empty(), "R4: on foot it is empty (\"%s\")" % said)


func _tap() -> void:
	var event := InputEventAction.new()
	event.action = "switch_view"
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventAction.new()
	event.action = "switch_view"
	event.pressed = false
	Input.parse_input_event(event)
	await _ticks(3)


## Moves the lever by the game's own gear key, a notch a press, until it is in `gear` (1 drive,
## 0 neutral, -1 reverse).
func _gear_to(gear: int) -> void:
	for press in range(3):
		if int(_van.get("gear")) == gear:
			return
		await _press("change_gear")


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


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The readout's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("VIEW READOUT RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
