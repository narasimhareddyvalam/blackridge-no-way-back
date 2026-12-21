extends SceneTree
## Assignment 9, rules R5 and R17 (CHANGE-BRIEF.md §4.1): the same scenario, seeds and inputs give
## the same guards, tick for tick; the debug view on or off changes none of it. Each scenario runs
## three times in one game: A with the view hidden, B the same again, C with the view shown by a
## real F3 key event. Each take starts the same: Ethan placed where it begins before the reset,
## and the reset on a physics tick. Every tick, for every guard: his position, his meter, his
## branch, and (in Mission 3) his shots and Ethan's health. A must equal B, and A must equal C,
## exactly.
## Mission 2 (escape, stage 3): Ethan, placed in the open near the guards' rounds, stands 1 s,
##   walks 2 s, runs 1 s by key presses; 8 s recorded.
## Mission 3 (hangar, stage 3): Ethan, placed 12 m in front of the apron man, stands; 5 s recorded
##   (the man notices, attacks and fires, his hits drawn from his seeded generator).

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
const OPEN := Vector3(229.0, 0.02, 128.5)

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	await _open_app(ESCAPE_SAVE)
	var escape := (_app.get("cargo") as Node).get("escape") as Node
	await _frames(30)
	await _press("interact")
	await _frames(150)
	var runs: Array = []
	for take in range(3):
		runs.append(await _escape_take(escape, take == 2))
	_compare("Mission 2's escape", runs)
	await _close_app()
	await _open_app(HANGAR_SAVE)
	var encounter := (_app.get("run") as Node).get("encounter") as Node
	await _press("interact")
	await _frames(150)
	runs.clear()
	for take in range(3):
		runs.append(await _hangar_take(encounter, take == 2))
	_compare("Mission 3's hangar", runs)
	_finish()


func _escape_take(escape: Node, view_on: bool) -> Array:
	await _view(view_on)
	_place(OPEN, OPEN + Vector3.LEFT)
	await physics_frame
	escape.call("reset")
	_place(OPEN, OPEN + Vector3.LEFT)
	var trace: Array = []
	var guards: Array = escape.get("guards")
	for tick in range(480):
		if tick == 60:
			Input.action_press("accelerate")
		if tick == 180:
			Input.action_press("sprint")
		if tick == 240:
			Input.action_release("sprint")
			Input.action_release("accelerate")
		await physics_frame
		trace.append(_sample(guards, []))
	Input.action_release("sprint")
	Input.action_release("accelerate")
	await _view(false)
	return trace


func _hangar_take(encounter: Node, view_on: bool) -> Array:
	await _view(view_on)
	_place(_driver.global_position + Vector3(0.0, 0.0, 80.0), _driver.global_position)
	await physics_frame
	encounter.call("reset")
	await _frames(2)
	var guards: Array = encounter.get("guards")
	var man := guards[1] as Node3D
	var ahead := -Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	_place(man.global_position + ahead * 12.0, man.global_position)
	var trace: Array = []
	for tick in range(300):
		await physics_frame
		trace.append(_sample(guards, [float(encounter.get("health"))]))
	await _view(false)
	return trace


func _sample(guards: Array, extra: Array) -> Array:
	var row: Array = extra.duplicate()
	for guard: Node3D in guards:
		row.append_array([guard.global_position, float((guard.get("meter") as Object)
			.get("value")), String(guard.get("state"))])
		if guard.get("shots_fired") != null:
			row.append(int(guard.get("shots_fired")))
	return row


func _compare(what: String, runs: Array) -> void:
	var a: Array = runs[0]
	var b: Array = runs[1]
	var c: Array = runs[2]
	_check(a == b, "R5: %s, run twice with the same inputs: identical every tick (%s)"
		% [what, _first_difference(a, b)])
	_check(a == c, "R17: %s, with the debug view shown: identical every tick (%s)"
		% [what, _first_difference(a, c)])
	var changed := false
	for tick in range(1, a.size()):
		changed = changed or a[tick] != a[0]
	_check(changed, "R5: %s: the guards did something to compare (%s)" % [what, changed])


func _first_difference(a: Array, b: Array) -> String:
	if a.size() != b.size():
		return "%d ticks against %d" % [a.size(), b.size()]
	for tick in range(a.size()):
		if a[tick] != b[tick]:
			return "first differs at tick %d: %s against %s" % [tick, a[tick], b[tick]]
	return "%d ticks equal" % a.size()


func _view(on: bool) -> void:
	var view := _app.get("ai_debug") as Node3D
	if view == null or bool(view.get("shown")) == on:
		return
	var event := InputEventKey.new()
	event.physical_keycode = KEY_F3
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.physical_keycode = KEY_F3
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-determinism-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	if save == ESCAPE_SAVE:
		_start_escape_as_before()
	await _frames(20)
	_driver = _app.get("driver") as CharacterBody3D


func _close_app() -> void:
	_app.queue_free()
	await process_frame
	await process_frame
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)


func _place(at: Vector3, look: Vector3) -> void:
	var space := _driver.get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0,
		at + Vector3.DOWN * 5.0, 1))
	_driver.global_position = (hit["position"] as Vector3) if not hit.is_empty() else at
	_driver.velocity = Vector3.ZERO
	var facing := Vector3(look.x - at.x, 0.0, look.z - at.z).normalized()
	_driver.call("face", facing)
	_driver.call("look_toward", facing)


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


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
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("AI DETERMINISM RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)


## The escape as Assignment 9 met it (C73 moved its start after the keys and the warning): the
## mission brought there at once, Ethan still in the van at door 3, the van a trap again and the
## escape's own warning to come, so the guards' rules are tested as they were.
func _start_escape_as_before() -> void:
	var cargo := _app.get("cargo") as Node
	cargo.set("keys_handed_in", true)
	cargo.call("_begin_escape")
	var escape := cargo.get("escape") as Node
	escape.set("in_van_catch", true)
	escape.set("warned", false)
