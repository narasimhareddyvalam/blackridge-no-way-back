extends SceneTree
## The playthrough's finding and the first-time reader's (logs/a10/playthrough/playthrough.md):
## once the guard has checked the run sheet, the prompt to hand it over came back while the shed's
## barrier rose, and at the compound the objective flicked back to STOP AT THE BOOTH as the gate
## began to open. A sheet the guard has checked is not offered again.
## P1 at the shed: after the check, all the while the barrier rises, no "Hand over the run sheet",
##    and WAIT FOR THE BARRIER.
## P2 at the compound: after the check, all the while the gate opens, no "Hand over the run sheet"
##    and never STOP AT THE BOOTH.

const STAGE_ZERO := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=0\n"
const STAGE_ONE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=1\n"
const EYE := Vector3(-0.45, 1.8, -0.72)
const CLOSE_GAP := 0.4

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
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
	_scratch = OS.get_temp_dir().path_join("blackridge-gate-prompts-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_ZERO)
	var shed := _app.get_node("IndustrialLoop").get("transfer_shed") as Node
	var seen := await _through_the_gate(shed.get("_booth_node") as Node3D,
		func() -> bool: return bool(shed.call("barrier_open")),
		func() -> bool: return bool(shed.call("checking")))
	_check(seen["handed"] and seen["offered"] == 0 and seen["titles"].has("WAIT FOR THE BARRIER"),
		("P1: at the shed, after the check, the sheet is offered again on %d frames while the "
		+ "barrier rises (objectives %s)") % [seen["offered"], seen["titles"]])
	await _start(STAGE_ONE)
	var compound := _app.get_node("IndustrialLoop").get("compound") as Node
	seen = await _through_the_gate(compound.get("booth") as Node3D,
		func() -> bool: return bool(compound.call("gate_open")),
		func() -> bool: return bool(compound.call("checking")))
	_check(seen["handed"] and seen["offered"] == 0 and not seen["titles"].has("STOP AT THE BOOTH"),
		("P2: at the compound, after the check, the sheet is offered again on %d frames while the "
		+ "gate opens, and the objectives were %s") % [seen["offered"], seen["titles"]])
	_finish()


## Parked level with `booth`'s window, E hands the sheet over; from the end of the guard's check
## (`checking` true, then false) until `open` says the way is clear, the frames that offered the
## sheet and the objectives shown.
func _through_the_gate(booth: Node3D, open: Callable, checking: Callable) -> Dictionary:
	await _park(booth)
	var handed := bool(_cargo.call("wants_interact"))
	await _press("interact")
	var time := 0.0
	while time < 3.0 and not bool(checking.call()):
		await physics_frame
		time += 1.0 / 60.0
	time = 0.0
	while time < 30.0 and bool(checking.call()):
		await physics_frame
		time += 1.0 / 60.0
	var offered := 0
	var titles: Array[String] = []
	time = 0.0
	while time < 30.0 and not bool(open.call()):
		if bool(_cargo.call("wants_interact")):
			offered += 1
		var title := _objective()
		if titles.is_empty() or titles[-1] != title:
			titles.append(title)
		await physics_frame
		time += 1.0 / 60.0
	return {"handed": handed, "offered": offered, "titles": titles}


func _park(booth: Node3D) -> void:
	var out := booth.global_basis.x.normalized()
	out.y = 0.0
	out = out.normalized()
	var forward := -out.cross(Vector3.UP)
	var opening: Vector3 = booth.call("opening_centre")
	var basis := Basis(out, Vector3.UP, out.cross(Vector3.UP))
	var origin := opening + out * (CLOSE_GAP + 1.0) + forward * EYE.z
	origin.y = booth.global_position.y - 0.25
	_van.call("recover", Transform3D(basis, origin))
	for frame in range(30):
		await physics_frame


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
	for frame in range(60):
		await physics_frame
	_cargo = _app.get("cargo")
	var opening := _app.get("cutscene") as Node
	if opening != null and bool(opening.get("playing")):
		opening.call("skip")
		for frame in range(10):
			await physics_frame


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


func _timeout() -> void:
	_check(false, "The gate prompt checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("GATE PROMPTS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
