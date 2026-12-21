extends SceneTree
## Rework Plan A, task 2 (C75, C77; docs/superpowers/plans/2026-12-15-rework-a-camera.md): B
## switches first and third person, and the choice holds. By real key presses: at the wheel a tap of
## B swaps the camera behind the van for the cockpit and back; in first person Ethan steps out and
## boards again still in first person; in first person reverse gives the rear camera, as before; a
## tap during a cutscene changes nothing and the cutscene hands back to the chosen view; holding B
## changes nothing (a hold is kept for the cinematic camera, Plan E).

const START := 1000
const LANE := 1.0

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _presentation: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-view-switch-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_presentation = _van.get_node("VanPresentation")
	await process_frame
	_app.call("_resume")
	await _ticks(5)
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", START))
	_van.call("recover", Transform3D(basis, points[START] + basis.x * LANE + Vector3.UP * 0.1))
	await _ticks(30)
	await _check_tap()
	await _check_hold()
	await _check_reverse()
	await _check_cutscene()
	await _check_out_and_in()
	_finish()


func _cockpit() -> Camera3D:
	return _van.call("get_cockpit_camera") as Camera3D


func _chase() -> Camera3D:
	return _presentation.get("chase_camera") as Camera3D


func _check_tap() -> void:
	await _tap()
	var first: bool = root.get_camera_3d() == _cockpit() and _app.get("view_mode") == "first"
	await _tap()
	var third: bool = root.get_camera_3d() == _chase() and _app.get("view_mode") == "third"
	_check(first and third, "V9: at the wheel a tap of B gives the cockpit, and another the camera "
		+ "behind the van")


func _check_hold() -> void:
	await _hold(0.6)
	_check(_app.get("view_mode") == "third" and root.get_camera_3d() == _chase(),
		"V13: holding B for 0.6 s changes nothing")


func _check_reverse() -> void:
	await _tap()
	await _gear_to(-1)
	await _ticks(20)
	var rear := _presentation.get("rear_camera") as Camera3D
	var reversing := root.get_camera_3d() == rear
	await _gear_to(1)
	await _ticks(20)
	var cockpit := root.get_camera_3d() == _cockpit()
	await _tap()
	await _gear_to(-1)
	await _ticks(20)
	var behind := root.get_camera_3d() == _chase()
	await _gear_to(1)
	await _ticks(20)
	_check(reversing and cockpit and behind, "V11: in first person reverse gives the rear camera "
		+ "and drive the cockpit; in third person reverse keeps the camera behind the van")


func _check_cutscene() -> void:
	var cutscene: Node = _app.get("cutscene")
	var at := _van.global_transform * Transform3D(Basis.IDENTITY, Vector3(4.0, 2.0, -6.0))
	var view := Transform3D(Basis.looking_at(_van.global_position - at.origin, Vector3.UP),
		at.origin)
	var shots := [{"name": "probe", "seconds": 1.5, "fov": Vector2(50.0, 50.0), "from": view,
		"to": view}]
	cutscene.call("play", shots, _app.get("hud"), _driver, _van.call("get_camera"))
	await _ticks(10)
	var during := bool(cutscene.get("playing"))
	await _tap()
	var unchanged: bool = _app.get("view_mode") == "third"
	var waited := 0
	while bool(cutscene.get("playing")) and waited < 600:
		await physics_frame
		waited += 1
	await _ticks(5)
	_check(during and unchanged and root.get_camera_3d() == _chase(),
		"V12: a tap of B during a cutscene changes nothing, and the cutscene hands back to the "
		+ "camera of the chosen view")


func _check_out_and_in() -> void:
	await _tap()
	await _press("interact")
	var waited := 0
	while (_van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await _ticks(10)
	var out_first: bool = not _van.occupied and _driver.get("view") == "first" \
		and root.get_camera_3d() == _driver.call("get_camera")
	await _press("interact")
	waited = 0
	while (not _van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await _ticks(10)
	_check(out_first and _van.occupied and root.get_camera_3d() == _cockpit(),
		"V10: in first person Ethan steps out still in first person, and boards again into the "
		+ "cockpit")


func _tap() -> void:
	await _hold(0.0)


func _hold(seconds: float) -> void:
	var event := InputEventAction.new()
	event.action = "switch_view"
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	await _ticks(int(seconds * 60.0))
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
	_check(false, "The view switch's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("VIEW SWITCH RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
