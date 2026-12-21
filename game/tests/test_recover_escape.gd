extends SceneTree
## Rework Plan B's final review, I2: R (recover) during Mission 2's escape. After the warning, R put
## Ethan in the van with its engine running while his keys hung on the board, and left the
## compound's gate open if it was letting him out. R in the escape is now the escape's retry, as
## being caught is: on foot in the drivers' room, the keys on the board, the van at door 3, the
## gate shut. The guards are held still: the catch rules are test_escape.gd's. The drivers' room is
## inside the east warehouse, and the warning comes once he has a coffee from the machine by its
## window (rework Plan C part 2, spec §6.2 step 10).
## V1: after the warning, R stands him in the drivers' room, his keys still on the board.
## V2: keys taken, aboard, the gate opening for him: R brings him back to the room, the keys back
## on the board, the gate shut and no longer letting him out.

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const AT_DOOR_THREE := Transform3D(Basis(Vector3.UP, PI), Vector3(248.0, 0.1, 134.67))
const BY_THE_DOOR := Vector3(-2.0, 0.0, -0.5)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _compound: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-recover-escape-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	await _walk_to(_cargo.get("KEY_HATCH"))
	await _press("interact")
	await _seconds(0.3)
	var room: Vector3 = _cargo.get("DRIVERS_ROOM")
	await _walk_to(Vector3(room.x, float(_cargo.get("ROOM_FLOOR")), room.z))
	await _walk_to(_cargo.get("COFFEE"))
	await _press("interact")
	await _until(func() -> bool: return String(_hud.call("text_message")).contains("They saw you"),
		25.0)
	_hold_guards()
	var warned := String(_hud.call("text_message")).contains("They saw you")
	await _press("recover")
	await _seconds(1.5)
	_check(warned and not _van.occupied and _from_room() < 2.5 and bool(_cargo.call("keys_away"))
		and _van.global_position.distance_to(AT_DOOR_THREE.origin) < 0.5,
		("V1: after the warning (%s), R leaves him on foot (in the van: %s) in the drivers' room "
		+ "(%.1f m off), his keys still on the board (%s), the van at door 3") % [warned,
		_van.occupied, _from_room(), _cargo.call("keys_away")])
	_hold_guards()
	await _walk_to(_cargo.get("KEY_BOARD"))
	await _press("interact")
	await _seconds(0.3)
	var taken := bool(_cargo.get("keys_taken"))
	await _walk_to(_van.to_global(BY_THE_DOOR))
	await _press("interact")
	await _until(func() -> bool: return _van.occupied and not bool(_app.get("_boarding")), 15.0)
	await _until(func() -> bool: return bool(_compound.get("_letting_out")), 5.0)
	var letting := bool(_compound.get("_letting_out"))
	await _press("recover")
	await _seconds(1.5)
	_check(taken and letting and not _van.occupied and _from_room() < 2.5
		and bool(_cargo.call("keys_away")) and not bool(_compound.get("_letting_out"))
		and bool(_compound.call("gate_shut")), ("V2: keys taken (%s), aboard with the gate "
		+ "letting him out (%s), R: on foot (%s) in the drivers' room (%.1f m off), the keys back "
		+ "on the board (%s), the gate shut (%s), not letting out (%s)") % [taken, letting,
		not _van.occupied, _from_room(), _cargo.call("keys_away"), _compound.call("gate_shut"),
		not bool(_compound.get("_letting_out"))])
	_finish()


func _start() -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_THREE)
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
	_compound = _app.get_node("IndustrialLoop").get("compound") as Node


func _hold_guards() -> void:
	var crew := _cargo.get("crew") as Node
	if crew != null:
		for man: Node in crew.get("men"):
			man.set_physics_process(false)
		crew.set_physics_process(false)
	var escape := _cargo.get("escape") as Node
	if escape == null:
		return
	escape.set_physics_process(false)
	for guard in escape.get("guards"):
		(guard as Node).set_physics_process(false)


func _from_room() -> float:
	var room: Vector3 = _cargo.get("DRIVERS_ROOM")
	return Vector2(_driver.global_position.x - room.x, _driver.global_position.z - room.z).length()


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


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The recover-in-the-escape checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("RECOVER ESCAPE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
