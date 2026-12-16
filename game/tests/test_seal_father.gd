extends SceneTree
## Rework Plan B, Part 1, task 2 (C71, C72; docs/superpowers/plans/
## 2026-12-16-rework-b1-missions-one-two.md): the father at the seal, the seal log signed, and no
## overweight paperwork. On Mission 2's start save, the van loaded and its doors shut by setup (as
## test_sealing.gd does), the dock hand comes to seal it: over his round his lines play as
## subtitles (his son, "the hill road"); skipping the scene clears them; checking the seal brings up
## the seal log, signed "E. Cole"; and no bill of lading is asked for after.

const START_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=0\n"
const PULLED := Vector3(-47.75, 0.1, 26.2)
const AT_THE_DOORS := Vector3(0.0, 0.0, 4.2)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _shed: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-seal-father-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(START_SAVE)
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
	_shed = _app.get_node("IndustrialLoop").get("transfer_shed")
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), PULLED))
	_van.set("rear_doors_open", false)
	_shed.call("stow_load", _van)
	await _seconds(0.5)
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	await _seconds(0.5)
	_shed.call("call_dock_hand", _van, _cargo.get("SEAL_NUMBER"))
	await _check_lines_and_skip()
	await _check_seal_log()
	await _check_no_bill()
	_finish()


func _check_lines_and_skip() -> void:
	var seal := _app.get("seal_cutscene") as Node
	await _until(func() -> bool: return bool(seal.get("playing")), 5.0)
	var lines: Array = _cargo.get("FATHER_LINES") if _cargo.get("FATHER_LINES") != null else []
	var first := ""
	var hill := false
	var waited := 0.0
	while bool(seal.get("playing")) and waited < 40.0 and not hill:
		var said := String(_hud.call("subtitle"))
		if first.is_empty() and not said.is_empty():
			first = said
		hill = said.to_lower().contains("hill road")
		await physics_frame
		waited += 1.0 / 60.0
	_check(not lines.is_empty() and first.contains(String(lines[0][1])) and hill,
		"W1: over the dock hand's round his lines play (first \"%s\"), and he asks about the "
		% first + "hill road (%s)" % hill)
	await _press("interact")
	await _seconds(0.3)
	_check(String(_hud.call("subtitle")).is_empty() and not bool(seal.get("playing")),
		"W4: skipping the scene with E clears his lines (\"%s\")" % _hud.call("subtitle"))
	await _until(func() -> bool: return bool(_van.get("sealed")), 45.0)


func _check_seal_log() -> void:
	var at: Vector3 = _van.to_global(AT_THE_DOORS)
	_driver.global_position = Vector3(at.x, _van.global_position.y, at.z)
	_driver.call("look_toward", _van.global_position - _driver.global_position)
	await _seconds(0.3)
	var offered := String(_cargo.call("foot_action", _driver.global_position))
	var asked := (_hud.get("_objective") as Label).text
	await _press("interact")
	await _seconds(0.4)
	var shown := String(_hud.call("document_text"))
	await _seconds(2.0)
	var signed := String(_hud.call("document_text"))
	var number := String(_cargo.get("SEAL_NUMBER"))
	_check(shown.contains("SEAL LOG") and shown.contains(number) and signed.contains("E. Cole"),
		"W2: checking the seal brings up the seal log with its number, signed \"E. Cole\" within "
		+ "2 s, after the scene was skipped (%s; asked %s, offered \"%s\", sealed %s)" % [
		signed.replace("\n", " | ").left(160), asked, offered, _van.get("sealed")])


func _check_no_bill() -> void:
	var asked := false
	for tick in range(60):
		await physics_frame
		asked = asked or (_hud.get("_objective") as Label).text == "READ THE BILL OF LADING"
	_app.call("_enter_van")
	await _seconds(0.5)
	_check(not asked and not bool(_cargo.call("wants_interact")),
		"W3: after the seal no bill of lading is asked for, and E in the cab offers none")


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
	_check(false, "The seal's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("SEAL FATHER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
