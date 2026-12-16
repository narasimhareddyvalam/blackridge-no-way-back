extends SceneTree
## Rework Plan B, Part 2, task 5 (C74; docs/superpowers/plans/2026-12-16-rework-b2-missions-three-four.md):
## the ending played. With Adrian down at the service gate (Last Run's "home", set as setup), the
## reunion waits for Ethan: CALL HIM, the number from the poster, by T; the call plays, "It was me.";
## E during the call does nothing; then PUT THE GUN DOWN, by E; and only then the reunion begins.

const STAGE_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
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
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-ending-call-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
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
	_hud = _app.get("hud")
	_run = _app.get("run")
	var gate: Vector3 = (_run.get("airfield") as Node).get("service_gate")
	_app.call("_stand_ethan", gate + Vector3(0.0, 0.0, 6.0), gate)
	_run.set("story", "home")
	await _ticks(30)
	var asked := _objective()
	var waiting := String(_run.get("_ending_phase")).is_empty()
	await _press("interact")
	await _ticks(10)
	_check(asked == "CALL HIM" and waiting and String(_run.get("_ending_phase")).is_empty(),
		"E1: Adrian down, the reunion waits: CALL HIM (%s), and E alone does nothing" % asked)
	await _press("answer_call")
	var said := ""
	var heard := false
	var during_e := true
	var waited := 0.0
	while waited < 25.0 and _objective() != "PUT THE GUN DOWN":
		said = String(_hud.call("subtitle"))
		heard = heard or said.contains("It was me.")
		if said.contains("It was me.") and during_e:
			await _press("interact")
			during_e = String(_run.get("_ending_phase")).is_empty()
		await physics_frame
		waited += 1.0 / 60.0
	_check(heard, "E2: T calls the number from the poster, and Ethan says it: \"It was me.\"")
	_check(during_e, "E3: E during the call does not put the gun down")
	var put := _objective()
	await _press("interact")
	await _ticks(20)
	_check(put == "PUT THE GUN DOWN" and String(_run.get("_ending_phase")) == "reunion",
		"E4: then PUT THE GUN DOWN (%s), and E begins the reunion (%s)" % [put,
		_run.get("_ending_phase")])
	_finish()


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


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
	_check(false, "The ending call's checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("ENDING CALL RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
