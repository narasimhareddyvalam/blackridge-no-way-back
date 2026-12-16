extends SceneTree
## Rework Plan B's final review, C1 (Critical): Mission 2's sealed van could not open its rear doors
## at the warehouse compound (nothing in the game cut the seal) and door 3 counts "docked" only with
## them open, so stage 3 was never reached in play. As at a real consignee, the guard logs the
## seal's number and the driver cuts it at the door. From the stage 1 save, inside the compound:
## S1 CUT THE SEAL, and E at the back cuts it; S2 OPEN THE REAR DOORS, and E opens them (the test
## never sets them); S3 docked at door 3, stage 3 is saved; S4 a reload at stage 3 finds the seal
## cut and the doors open.

const STAGE_ONE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=1\n"
const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const AT_DOOR_THREE := Transform3D(Basis(Vector3.UP, PI), Vector3(248.0, 0.1, 134.67))
const IN_THE_YARD := Transform3D(Basis(Vector3.UP, PI), Vector3(248.0, 0.1, 140.5))
const BEHIND := Vector3(0.0, 0.0, 4.2)
const BY_THE_DOOR := Vector3(-2.0, 0.0, -0.5)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-seal-cut-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_ONE)
	_van.call("recover", IN_THE_YARD)
	await _seconds(1.0)
	var through := bool((_cargo.get("compound") as Node).call("vehicle_through"))
	var asked := _objective()
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	await _walk_to(_van.to_global(BEHIND))
	var offered := String(_cargo.call("foot_action", _driver.global_position))
	await _press("interact")
	await _seconds(0.5)
	_check(through and asked == "CUT THE SEAL" and offered == "Cut the seal"
		and not bool(_van.get("sealed")), ("S1: in the compound (%s), CUT THE SEAL (%s); behind "
		+ "the van E offers \"%s\" and cuts it (sealed %s)") % [through, asked, offered,
		_van.get("sealed")])
	asked = _objective()
	offered = String(_cargo.call("foot_action", _driver.global_position))
	await _press("interact")
	await _until(_doors_open_and_done, 30.0)
	_check(asked == "OPEN THE REAR DOORS" and offered == "Open the rear doors"
		and bool(_van.get("rear_doors_open")), ("S2: OPEN THE REAR DOORS (%s), and E (\"%s\") "
		+ "opens them by hand (%s)") % [asked, offered, _van.get("rear_doors_open")])
	await _walk_to(_van.to_global(BY_THE_DOOR))
	await _press("interact")
	await _until(func() -> bool: return _van.occupied, 10.0)
	_van.global_transform = AT_DOOR_THREE
	_van.velocity = Vector3.ZERO
	_van.reset_physics_interpolation()
	await _until(func() -> bool: return int(_cargo.get("stage")) == 3, 6.0)
	await _seconds(0.5)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	_check(_van.occupied and int(_cargo.get("stage")) == 3
		and int(saved.get_value("cargo", "stage", -1)) == 3, ("S3: back in and docked at door "
		+ "3 with the doors open, stage 3 is saved (stage %s, %s in the file)") % [
		_cargo.get("stage"), saved.get_value("cargo", "stage", -1)])
	await _start(STAGE_THREE)
	_check(not bool(_van.get("sealed")) and bool(_van.get("rear_doors_open")),
		"S4: a reload at stage 3 finds the seal cut (sealed %s) and the doors open (%s)" % [
		_van.get("sealed"), _van.get("rear_doors_open")])
	_finish()


func _start(save: String) -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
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


func _doors_open_and_done() -> bool:
	return bool(_van.get("rear_doors_open")) and not bool(_van.call("rear_doors_busy"))


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _walk_to(at: Vector3) -> void:
	_driver.global_position = Vector3(at.x, at.y + 0.05, at.z)
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)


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


func _timeout() -> void:
	_check(false, "The seal cut's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("SEAL CUT RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
