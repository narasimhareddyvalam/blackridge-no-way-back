extends SceneTree
## Rework Plan C, Part 1, task 1 (spec §6.4, task 12; §7: the game's one slow motion;
## docs/superpowers/plans/2026-12-16-rework-c1-set-pieces.md): the standoff at the service gate,
## played. After the gate scene's lines control comes back with Ethan aiming at Adrian, in his own
## camera; a round before Adrian draws is not fired; at the draw time slows (Engine.time_scale
## 0.3), a pause shows normal time while it lasts and gives the slow time back after; too slow, and
## Adrian fires first and the standoff begins again at normal time, without the cutscene; a hit
## in the window downs him, time is normal again, and after his fall the story is home.

const STAGE_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"
const SLOW := 0.3

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run: Node
var _adrian: Node3D
var _gun: Node


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-standoff-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	await _to_the_gate()
	_adrian = _run.get("adrian") as Node3D
	_gun = (_run.get("encounter") as Node).get("handgun") as Node
	var reached := await _until(func() -> bool: return _story() == "standoff", 60.0)
	await _ticks(10)
	var eyes := root.get_viewport().get_camera_3d()
	var own: bool = eyes == _driver.call("get_camera")
	_check(reached and bool(_driver.get("active")) and bool(_driver.get("aiming")) and own
		and not bool(_adrian.get("drawn")) and _objective() == "HOLD YOUR FIRE",
		("T1: after the gate scene's lines control comes back (story %s), Ethan aiming (%s) in "
		+ "his own camera (%s), Adrian not drawn (%s), HOLD YOUR FIRE (%s)") % [_story(),
		_driver.get("aiming"), own, _adrian.get("drawn"), _objective()])
	await _too_slow()
	await _early_round()
	await _in_time()
	_finish()


## T4: no round fired: at the draw time slows; paused, time is normal; unpaused, slow again; then
## Adrian fires first, and the standoff begins again at normal time, without the cutscene.
func _too_slow() -> void:
	var drew := await _until(func() -> bool: return bool(_adrian.get("drawn")), 10.0)
	var at_draw := Engine.time_scale
	await _ticks(2)
	paused = true
	await process_frame
	await process_frame
	var while_paused := Engine.time_scale
	paused = false
	await process_frame
	await _ticks(1)
	var after_pause := Engine.time_scale
	var shots_before := _number(_adrian, "shots")
	var restarted := await _until(func() -> bool: return _number(_run, "standoff_retries") >= 1,
		20.0)
	var played := bool((_app.get("cutscene") as Node).get("playing"))
	await _ticks(10)
	_check(drew and is_equal_approx(at_draw, SLOW) and is_equal_approx(while_paused, 1.0)
		and is_equal_approx(after_pause, SLOW) and restarted
		and _number(_adrian, "shots") == shots_before + 1 and is_equal_approx(Engine.time_scale,
		1.0) and _story() == "standoff" and not played and not bool(_adrian.get("drawn"))
		and not bool(_adrian.get("down")) and bool(_driver.get("aiming")),
		("T4: at the draw time slows (%.2f); paused it is normal (%.2f), unpaused slow again "
		+ "(%.2f); not firing, Adrian fires first (%d) and the standoff begins again (%s, %s) "
		+ "at normal time (%.2f), no cutscene (%s), him standing undrawn, Ethan aiming (%s)") % [
		at_draw, while_paused, after_pause, _number(_adrian, "shots") - shots_before, restarted,
		_story(), Engine.time_scale, played, _driver.get("aiming")])


## T2: before he draws, the rifle up and on him, a pull fires nothing: no round used, no hit.
func _early_round() -> void:
	await _until(func() -> bool: return bool(_driver.call("can_fire")), 3.0)
	var ready := bool(_driver.call("can_fire"))
	var magazine := int(_gun.get("magazine"))
	var fired := int(_gun.get("shots"))
	_driver.call("aim_toward", _chest())
	await _ticks(2)
	await _press("fire")
	await _ticks(10)
	_check(ready and not bool(_adrian.get("drawn")) and int(_gun.get("magazine")) == magazine
		and int(_gun.get("shots")) == fired and not bool(_adrian.get("down")),
		("T2: before Adrian draws, the rifle raised (%s), a pull fires nothing: magazine %d of "
		+ "%d, rounds fired %d, Adrian down %s") % [ready, int(_gun.get("magazine")), magazine,
		int(_gun.get("shots")) - fired, _adrian.get("down")])


## T3: at the draw, slow; a round at his chest in the window downs him; time is normal again;
## after the fall the story is home.
func _in_time() -> void:
	var fired := int(_gun.get("shots"))
	var drew := await _until(func() -> bool: return bool(_adrian.get("drawn")), 10.0)
	var slow := Engine.time_scale
	_driver.call("aim_toward", _chest())
	await _ticks(1)
	await _press("fire")
	var downed := await _until(func() -> bool: return bool(_adrian.get("down")), 2.0)
	await _ticks(2)
	var normal := Engine.time_scale
	var home := await _until(func() -> bool: return _story() == "home", 30.0)
	_check(drew and is_equal_approx(slow, SLOW) and downed and is_equal_approx(normal, 1.0)
		and home and int(_gun.get("shots")) == fired + 1,
		("T3: at the draw slow (%.2f); one round (%d) at his chest downs him (%s); time normal "
		+ "(%.2f); after the fall, home (%s)") % [slow, int(_gun.get("shots")) - fired, downed,
		normal, _story()])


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


## Lily found (C74): E kneels by her, he is at the wheel with her aboard; the van stopped at the
## service gate, the gate scene begins.
func _to_the_gate() -> void:
	var lily := _run.get("lily") as Node3D
	_app.call("_stand_ethan", lily.global_position + Vector3(0.0, 0.0, -1.2), lily.global_position)
	await _ticks(20)
	await _press("interact")
	await _until(func() -> bool: return _van.occupied, 15.0)
	var gate: Vector3 = (_run.get("airfield") as Node).get("service_gate")
	_van.call("recover", Transform3D(Basis.IDENTITY, gate + Vector3(0.0, 0.1, -6.0)))
	_hold("handbrake", true)
	await _until(func() -> bool: return _story() == "gate_scene", 10.0)
	_hold("handbrake", false)


func _chest() -> Vector3:
	return _adrian.global_position + Vector3.UP * 1.3


func _story() -> String:
	return String(_run.get("story"))


func _number(node: Object, property: String) -> int:
	var value: Variant = node.get(property)
	return int(value) if value != null else -1


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _until(done: Callable, limit: float) -> bool:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0
	return bool(done.call())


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
	_check(false, "The standoff's checks finish within 300 s")
	_finish()


func _finish() -> void:
	Engine.time_scale = 1.0
	print("STANDOFF RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
