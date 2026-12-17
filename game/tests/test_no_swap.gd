extends SceneTree
## Rework Plan B, Part 1, task 4 (C73; docs/superpowers/plans/2026-12-16-rework-b1-missions-one-two.md):
## no van swap. Sealed, his own van goes straight to the warehouse compound and docks at door 3;
## he hands his keys in at the dock office's hatch, can't drive off without them, waits in the
## drivers' room inside the east warehouse with a coffee from the machine by its window (rework
## Plan C part 2, spec §6.2 step 10), sees through the window and is seen (the window's scene,
## Plan D part 2), and the warning text comes: GET OUT OF THE DRIVERS' ROOM; the escape's patrols then hunt
## him (Assignment 9's guards and catch rules); caught, he is back in the drivers' room with his
## keys on the board; he takes them, boards, the gate opens and driving out of it saves stage 4. A
## reload at stage 3 starts at handing the keys in.
## The guards are held still while the test walks him to the board: the catch rules are tested in
## test_escape.gd and Assignment 9's tests, and this test is about the mission's steps.

const STAGE_ONE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=1\n"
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


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-no-swap-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_ONE)
	await _check_to_door_three()
	await _check_hand_in()
	await _check_wait_and_warning()
	await _check_caught()
	await _check_out()
	await _start(STAGE_THREE)
	_check_reload()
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


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _check_to_door_three() -> void:
	var first := _objective()
	_van.call("recover", AT_DOOR_THREE)
	_van.set("rear_doors_open", true)
	await _seconds(2.0)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	_check(first == "DRIVE TO THE WAREHOUSE COMPOUND" and int(_cargo.get("stage")) == 3
		and int(saved.get_value("cargo", "stage", -1)) == 3,
		"W7: sealed, his own van goes to the compound (%s), and docking at door 3 saves stage 3 "
		% first + "(%s in the file)" % saved.get_value("cargo", "stage", -1))


func _check_hand_in() -> void:
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	var asked := _objective()
	await _walk_to(_cargo.get("KEY_HATCH"))
	await _press("interact")
	await _seconds(0.3)
	_check(asked == "HAND IN YOUR KEYS" and bool(_cargo.get("keys_handed_in")),
		"W8: out of the van, HAND IN YOUR KEYS (%s), and E at the hatch hands them in" % asked)
	await _walk_to(_van.to_global(BY_THE_DOOR))
	await _press("interact")
	await _seconds(1.0)
	var notice := (_hud.get("_notice") as Label).text
	_check(not _van.occupied and not bool(_app.get("_boarding")) and notice.contains("keys"),
		"W9: with his keys handed in, E at the van does not board it (\"%s\")" % notice)


func _check_wait_and_warning() -> void:
	var asked := _objective()
	var room: Vector3 = _cargo.get("DRIVERS_ROOM")
	await _walk_to(Vector3(room.x, float(_cargo.get("ROOM_FLOOR")), room.z))
	await _walk_to(_cargo.get("COFFEE"))
	await _press("interact")
	var director := _app.get("cutscene") as Node
	var scene: Array = []
	var waited := 0.0
	while waited < 25.0 and String(_hud.call("text_message")).is_empty():
		if scene.is_empty() and bool(director.get("playing")):
			scene = director.call("shot_names")
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(0.5)
	var text := String(_hud.call("text_message"))
	_check(asked == "WAIT IN THE DRIVERS' ROOM" and scene.has("through_glass")
		and text.contains("They saw you") and _objective() == "GET OUT OF THE DRIVERS' ROOM"
		and _cargo.get("escape") != null,
		("W10: WAIT IN THE DRIVERS' ROOM (%s); in it, a coffee from the machine by the window; "
		+ "after the wait he sees the rifles through the window (the window's scene: %s), the "
		+ "warning comes (\"%s\"), GET OUT OF THE DRIVERS' ROOM (%s), and the patrols hunt") % [
		asked, scene, text, _objective()])


func _check_caught() -> void:
	var escape := _cargo.get("escape") as Node
	escape.emit_signal("caught")
	await _seconds(3.0)
	var room: Vector3 = _cargo.get("DRIVERS_ROOM")
	var apart := Vector2(_driver.global_position.x - room.x, _driver.global_position.z - room.z) \
		.length()
	_check(not _van.occupied and apart < 2.5 and not bool(_cargo.get("keys_taken"))
		and _objective() == "GET OUT OF THE DRIVERS' ROOM" and _van.global_position.distance_to(
		AT_DOOR_THREE.origin) < 0.5,
		"W11: caught, he is back in the drivers' room (%.1f m off), his keys still on the " % apart
		+ "board, GET OUT OF THE DRIVERS' ROOM (%s), the van at door 3" % _objective())


func _check_out() -> void:
	var escape := _cargo.get("escape") as Node
	escape.set_physics_process(false)
	for guard in escape.get("guards"):
		(guard as Node).set_physics_process(false)
	await _walk_to(_cargo.get("KEY_BOARD"))
	await _press("interact")
	await _seconds(0.3)
	var taken := bool(_cargo.get("keys_taken"))
	await _walk_to(_van.to_global(BY_THE_DOOR))
	await _press("interact")
	await _until(func() -> bool: return _van.occupied and not bool(_app.get("_boarding")), 15.0)
	await _seconds(0.5)
	var asked := _objective()
	var compound := _app.get_node("IndustrialLoop").get("compound") as Node
	await _until(func() -> bool: return bool(compound.call("gate_open")), 15.0)
	var opened := bool(compound.call("gate_open"))
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), Vector3(198.75, 0.1, 158.0)))
	await _seconds(1.0)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	_check(taken and _van.occupied and asked == "DRIVE OUT" and opened
		and int(saved.get_value("cargo", "stage", -1)) == 4,
		"W13: he takes his keys (%s), boards, DRIVE OUT (%s), the gate opens (%s), and out of " % [
		taken, asked, opened] + "it stage 4 is saved (%s)" % saved.get_value("cargo", "stage", -1))


func _check_reload() -> void:
	_check(_objective() == "HAND IN YOUR KEYS" and _van.global_position.distance_to(
		AT_DOOR_THREE.origin) < 0.5 and _cargo.get("escape") == null,
		"W12: a reload at stage 3 starts at HAND IN YOUR KEYS (%s), the van at door 3, no patrols "
		% _objective() + "yet")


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
	while not done.call() and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The no-swap checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("NO SWAP RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
