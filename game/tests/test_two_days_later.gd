extends SceneTree
## The playthrough's finding (logs/a10/playthrough/playthrough.md; spec §6.4: "TWO DAYS LATER, over
## ... the van parked in the gas station's truck lot before dawn. Ethan has been sleeping in it"):
## after the depot's confrontation and its TWO DAYS LATER card, play came back with the van still at
## the depot. Now Last Run opens in the gas station's lot, the van nose-in at the end of the
## parking before the closed shops, Ethan at the wheel: FIND WHAT'S BUZZING; and R brings the van
## back there.
## D1 after the scene, the van in the lot, Ethan in it, FIND WHAT'S BUZZING.
## D2 R (recover) puts the van back in the lot.

const STAGE_ONE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=1\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _run: Node


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-two-days-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_ONE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	await _frames(20)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_run = _app.get("run") as Node
	var meet: Vector3 = _run.get("depot_meeting")
	_van.call("recover", Transform3D(Basis.IDENTITY, meet + Vector3(0.0, 0.1, 7.0)))
	Input.action_press("handbrake")
	await _until(func() -> bool: return String(_run.get("story")) == "recording", 90.0)
	Input.action_release("handbrake")
	await _frames(30)
	var lot := _lot()
	var at_lot := lot != Vector3.INF and _flat(_van.global_position, lot) < 3.0
	var far_from_depot := _flat(_van.global_position, meet) > 50.0
	_check(at_lot and far_from_depot and _van.occupied and _objective() == "FIND WHAT'S BUZZING",
		("D1: after the depot's scene and TWO DAYS LATER, the van in the gas station's lot (%.1f m "
		+ "off it, %.0f m from the depot), Ethan in it (%s), %s") % [_flat(_van.global_position,
		lot) if lot != Vector3.INF else -1.0, _flat(_van.global_position, meet), _van.occupied,
		_objective()])
	_van.call("recover", Transform3D(Basis.IDENTITY, Vector3(726.0, 0.1, 60.0)))
	await _frames(10)
	await _press("recover")
	await _frames(20)
	_check(lot != Vector3.INF and _flat(_van.global_position, lot) < 3.0,
		"D2: R brings the van back to the lot (%.1f m off it)" % (_flat(_van.global_position, lot)
		if lot != Vector3.INF else -1.0))
	_finish()


func _lot() -> Vector3:
	var pose: Variant = _run.get("TRUCK_LOT")
	return (pose as Transform3D).origin if pose != null else Vector3.INF


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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
	_check(false, "The two-days-later checks finish within 240 s")
	_finish()


func _finish() -> void:
	Input.action_release("handbrake")
	print("TWO DAYS LATER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
