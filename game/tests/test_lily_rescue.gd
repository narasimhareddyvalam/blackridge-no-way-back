extends SceneTree
## Rework Plan B, Part 2, task 4 (C74, C70, the author's dislike of Ethan walking Lily by the hand;
## docs/superpowers/plans/2026-12-16-rework-b2-missions-three-four.md): Lily taken out without
## hand-holding. At the office door Ethan kneels by her and says the line (in the hangar office's
## scene since Plan D part 2, its last shot about 10 s in); then, after a fade, he is
## at the wheel by the hangar with Lily aboard (hidden until she can be seated), no hand held;
## GET LILY OUT to the service gate, her lines in the van; stopped at the gate, the gate scene
## begins with Lily already in Maya's car, not walking; and a stage 4 reload leaves her following
## no one.

const STAGE_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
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
	_scratch = OS.get_temp_dir().path_join("blackridge-lily-rescue-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	var lily := _run.get("lily") as Node3D
	_check(_objective() == "FIND LILY" and float(_driver.get("lead_pace")) == 0.0,
		"L6: from the stage 4 save, FIND LILY (%s), and no hand is led" % _objective())
	_app.call("_stand_ethan", lily.global_position + Vector3(0.0, 0.0, -1.2), lily.global_position)
	await _ticks(20)
	var offered := ((_hud.get("_hint") as Label).text)
	await _press("interact")
	var line := ""
	var waited := 0.0
	while waited < 15.0 and not line.contains("Your mom sent me"):
		line = String(_hud.call("subtitle"))
		await physics_frame
		waited += 1.0 / 60.0
	_check(offered.contains("Kneel") and line.contains("I'm your Uncle Ethan"),
		"L1: at the office door, E kneels by her (%s) and he says it (\"%s\")" % [offered, line])
	waited = 0.0
	while waited < 15.0 and not _van.occupied:
		await physics_frame
		waited += 1.0 / 60.0
	await _ticks(30)
	_check(_van.occupied and not lily.visible and float(_driver.get("lead_pace")) == 0.0
		and _objective() == "GET LILY OUT",
		"L2: after the fade he is at the wheel with Lily aboard, no hand held, GET LILY OUT (%s)"
		% _objective())
	var heard := false
	waited = 0.0
	while waited < 20.0 and not heard:
		heard = String(_hud.call("subtitle")).contains("really my uncle")
		await physics_frame
		waited += 1.0 / 60.0
	_check(heard, "L3: in the van Lily asks if he's really her uncle")
	var gate: Vector3 = (_run.get("airfield") as Node).get("service_gate")
	_van.call("recover", Transform3D(Basis.IDENTITY, gate + Vector3(0.0, 0.1, -6.0)))
	_hold("handbrake", true)
	waited = 0.0
	while waited < 10.0 and String(_run.get("story")) != "gate_scene":
		await physics_frame
		waited += 1.0 / 60.0
	_hold("handbrake", false)
	await _ticks(30)
	_check(String(_run.get("story")) == "gate_scene" and not lily.visible
		and not _van.occupied, "L4: stopped at the service gate, the gate scene begins, Ethan out, "
		+ "Lily already in Maya's car, not walking (story %s)" % _run.get("story"))
	_finish()


func _start() -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(20)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_hud = _app.get("hud")
	_run = _app.get("run")


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _hold(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _press(action: String) -> void:
	_hold(action, true)
	await process_frame
	_hold(action, false)
	await physics_frame


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The Lily rescue's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("LILY RESCUE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
