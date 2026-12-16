extends SceneTree
## Rework Plan B, Part 2, task 2 (C74; docs/superpowers/plans/2026-12-16-rework-b2-missions-three-four.md):
## Dead Freight opens at the 24-hour gas station. Mission 3 starts at the pumps: FILL UP; PAY INSIDE;
## paying, the dispatcher's number sends the video (a document standing in for Plan D's clip) and
## its threat (berth 2, 01:40); CALL THE NUMBER ON THE POSTER at the payphone, where the father
## answers and Ethan can't speak; then Maya calls, and DRIVE TO THE WATERFRONT. A pause during the
## call holds it; a reload starts again at FILL UP.

const START_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"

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
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-gas-station-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	var pump: Vector3 = _run.get("PUMP_AT") if _run.get("PUMP_AT") != null else Vector3.INF
	_check(pump != Vector3.INF and _van.global_position.distance_to(pump) < 6.0
		and _objective() == "FILL UP", "D1: Mission 3 starts at the gas station's pumps (%.1f m " % (
		_van.global_position.distance_to(pump) if pump != Vector3.INF else -1.0) + "from the "
		+ "pump), FILL UP (%s)" % _objective())
	if pump == Vector3.INF:
		_finish()
		return
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")), 10.0)
	await _walk_to(pump)
	await _press("interact")
	await _ticks(10)
	_check(_objective() == "PAY INSIDE", "D2: E at the pump fills up, PAY INSIDE (%s)" % _objective())
	await _walk_to(_run.get("COUNTER_AT"))
	await _press("interact")
	await _ticks(30)
	var text := String(_hud.call("text_message"))
	var video := String(_hud.call("document_text"))
	_check(text.contains("berth 2") and text.contains("01:40") and video.contains("BR 048"),
		"D3: paying, the dispatcher's number sends the threat (\"%s\") and the video (%s)" % [text,
		video.replace("\n", " | ").left(80)])
	await _ticks(30)
	var asked := _objective()
	await _walk_to(_run.get("PAYPHONE_AT"))
	await _press("interact")
	var heard := ""
	var waited := 0.0
	while waited < 15.0 and not heard.contains("Is that you"):
		heard = String(_hud.call("subtitle"))
		await physics_frame
		waited += 1.0 / 60.0
	_check(asked == "CALL THE NUMBER ON THE POSTER" and heard.contains("Is that you"),
		"D4: CALL THE NUMBER ON THE POSTER (%s), and at the payphone the father answers (\"%s\")" % [
		asked, heard])
	var before := String(_hud.call("subtitle"))
	paused = true
	await create_timer(1.0, true).timeout
	var held := String(_hud.call("subtitle"))
	paused = false
	_check(held == before, "D5: a pause during the call holds it (\"%s\")" % held)
	var maya := false
	waited = 0.0
	while waited < 30.0 and not maya:
		maya = bool((_app.get("route") as Node).get("phone_call").get("active")) \
			or String(_hud.call("subtitle")).begins_with("MAYA")
		await physics_frame
		waited += 1.0 / 60.0
	await _ticks(30)
	var after := _objective()
	await _start()
	_check(maya and after == "DRIVE TO THE WATERFRONT" and _objective() == "FILL UP",
		"D6: then Maya calls (%s) and DRIVE TO THE WATERFRONT (%s); a reload starts again at " % [
		maya, after] + "FILL UP (%s)" % _objective())
	_finish()


func _start() -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(START_SAVE)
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


func _walk_to(at: Vector3) -> void:
	_driver.global_position = Vector3(at.x, at.y + 0.05, at.z)
	_driver.velocity = Vector3.ZERO
	await _ticks(20)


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


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The gas station's checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("GAS STATION RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
