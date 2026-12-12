extends SceneTree
## Assignment 9, rule R4 (CHANGE-BRIEF.md §4.1): the tree is walked from its root every tick, so a
## branch higher in it takes over from a lower one on the same tick its condition comes true. On
## Mission 3's airfield (Last Run, stage 3), the apron man stands at his post on his round
## (Patrol). Ethan, off to the side outside the man's cone, walks forward by key presses until
## he is in it. On the first tick the man sees him, his branch is Alert, not Patrol; on the first
## tick his meter reaches 0.5, it is Attack. Every tick is watched; no decision function is called.

const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	await _open_app(HANGAR_SAVE)
	var encounter := (_app.get("run") as Node).get("encounter") as Node
	await _out_of_van()
	_place_ethan(_driver.global_position + Vector3(0.0, 0.0, 60.0), _driver.global_position)
	encounter.call("reset")
	await _frames(3)
	var man := (encounter.get("guards") as Array)[1] as Node3D
	var board: Variant = man.get("board")
	if not board is Dictionary:
		_check(false, "P0: Mission 3's man keeps a board of what he perceives (none: `board` "
			+ "is missing)")
		_finish()
		return
	var ahead := -Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	var side := ahead.cross(Vector3.UP).normalized()
	var start := man.global_position + ahead * 1.5 + side * 9.0
	_place_ethan(start, start + ahead)
	await _frames(1)
	var before := String(man.get("state"))
	Input.action_press("accelerate")
	var first_seen := -1
	var state_then := ""
	var first_half := -1
	var state_at_half := ""
	for tick in range(240):
		await physics_frame
		var now: Dictionary = man.get("board")
		var meter: Object = man.get("meter")
		if first_seen < 0 and bool(now.get("seen", false)):
			first_seen = tick
			state_then = String(man.get("state"))
		if first_half < 0 and meter != null and float(meter.get("value")) >= 0.5:
			first_half = tick
			state_at_half = String(man.get("state"))
			break
	Input.action_release("accelerate")
	_check(before == "patrol" and first_seen >= 0 and state_then == "alert", ("R4: patrolling "
		+ "(%s), on the tick he first sees Ethan (tick %d) his branch is Alert (%s)")
		% [before, first_seen, state_then])
	_check(first_half >= 0 and state_at_half == "attack", ("R4: on the tick his meter reaches 0.5 "
		+ "(tick %d), his branch is Attack (%s)") % [first_half, state_at_half])
	_finish()


func _out_of_van() -> void:
	await _press("interact")
	var waited := 0.0
	while (not bool(_driver.get("active")) or bool(_app.get("_boarding"))) and waited < 10.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _frames(10)


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-priority-%d-%d.cfg" % [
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
	await _frames(20)
	_driver = _app.get("driver") as CharacterBody3D


func _place_ethan(at: Vector3, look: Vector3) -> void:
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
	print("AI PRIORITY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)
