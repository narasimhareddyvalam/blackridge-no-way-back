extends SceneTree
## Rework Plan C, Part 1, task 2 (spec §9.2, §9.3; docs/superpowers/plans/2026-12-16-rework-c1-set-pieces.md):
## crouch (Left Ctrl, held; C75, C77) and strength. On Mission 2's stage 3 save, its patrols begun
## as the Assignment 9 tests begin them, Ethan out of the van, the escape's catching and its guards
## held (the catch rules are test_escape.gd's):
## S1 holding Ctrl crouches him: slower than 0.6 of his walk, his capsule 1.3 m, his eyes under
##   1.2 m.
## S2 a guard 10 m away sees a standing Ethan over a 1.1 m crate, but not a crouched one.
## S3 sprinting drains his strength below 10 within 6 s, after which he can't sprint; it refills
##   when he stops.
## S4 Ctrl let go under a low roof, he stays crouched until there is room, then stands.

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const POST := Vector3(215.0, 0.02, 120.0)
const WEST := PI / 2.0
const OPEN := Vector3(240.0, 0.02, 120.0)
const ROAD := Vector3(198.75, 0.1, 160.0)
const WALK := 1.705

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D
var _escape: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	await _open_app()
	await _check_crouch()
	await _check_cover()
	await _check_strength()
	await _check_low_roof()
	_finish()


func _check_crouch() -> void:
	_place(OPEN, OPEN + Vector3.RIGHT)
	await _frames(5)
	var walked := await _walk_for(60)
	Input.action_press("crouch")
	await _frames(40)
	_place(OPEN, OPEN + Vector3.RIGHT)
	await _frames(3)
	var crept := await _walk_for(60)
	var crouched := _flag("crouched")
	var capsule := _capsule()
	var eye := _amount("_eye")
	Input.action_release("crouch")
	await _frames(20)
	_check(crouched and walked > 1.4 and crept < 0.6 * walked and is_equal_approx(capsule, 1.3)
		and eye < 1.2, ("S1: Ctrl held, he crouches (%s): %.2f m in a second against %.2f m "
		+ "walking, his capsule %.2f m, his eyes at %.2f m") % [crouched, crept, walked, capsule,
		eye])


func _check_cover() -> void:
	var guard := (_escape.get("guards") as Array)[2] as Node3D
	var none: Array[Vector3] = []
	guard.call("setup", Transform3D(Basis(Vector3.UP, WEST), POST), none, 0.0, 0.0)
	guard.set_physics_process(true)
	var crate := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 1.1, 1.6)
	shape.shape = box
	crate.add_child(shape)
	_app.add_child(crate)
	crate.global_position = POST + Vector3(-8.5, 0.55, 0.0)
	_place(POST + Vector3(-10.0, 0.0, 0.0), POST)
	await _frames(3)
	var standing := false
	for tick in range(10):
		await physics_frame
		standing = standing or _seen(guard)
	Input.action_press("crouch")
	await _frames(20)
	var crouched := false
	for tick in range(40):
		await physics_frame
		crouched = crouched or _seen(guard)
	Input.action_release("crouch")
	guard.set_physics_process(false)
	crate.queue_free()
	await _frames(20)
	_check(standing and not crouched, ("S2: a guard 10 m off sees him standing over a 1.1 m crate "
		+ "(%s), not crouched behind it (seen %s)") % [standing, crouched])


func _check_strength() -> void:
	_place(ROAD, ROAD + Vector3.RIGHT)
	await _frames(5)
	var full := _amount("strength")
	Input.action_press("sprint")
	Input.action_press("accelerate")
	var least := full
	for tick in range(360):
		await physics_frame
		least = minf(least, _amount("strength"))
	var start := _driver.global_position
	await _frames(60)
	var last_second := _flat(start, _driver.global_position)
	Input.action_release("sprint")
	Input.action_release("accelerate")
	var stopped := _amount("strength")
	await _frames(120)
	var rested := _amount("strength")
	_check(is_equal_approx(full, 100.0) and least < 10.0 and last_second < WALK * 1.2
		and rested > stopped + 20.0, ("S3: strength %.0f; sprinting, down to %.1f within 6 s; "
		+ "then %.2f m in a second (no sprint); stopped, %.1f -> %.1f in 2 s") % [full, least,
		last_second, stopped, rested])


func _check_low_roof() -> void:
	_place(ROAD, ROAD + Vector3.RIGHT)
	Input.action_press("crouch")
	await _frames(30)
	var roof := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 0.2, 3.0)
	shape.shape = box
	roof.add_child(shape)
	_app.add_child(roof)
	roof.global_position = _driver.global_position + Vector3(0.0, 1.45, 0.0)
	await _frames(5)
	Input.action_release("crouch")
	await _frames(30)
	var held_down := _flag("crouched") and is_equal_approx(_capsule(), 1.3)
	roof.queue_free()
	await _frames(30)
	var stood := not _flag("crouched") and is_equal_approx(_capsule(), 1.8)
	_check(held_down and stood, ("S4: let go under a low roof he stays crouched (%s), and stands "
		+ "once there is room (%s)") % [held_down, stood])


func _open_app() -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-crouch-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(ESCAPE_SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	var cargo := _app.get("cargo") as Node
	cargo.set("keys_handed_in", true)
	cargo.call("_begin_escape")
	await _frames(30)
	_driver = _app.get("driver") as CharacterBody3D
	_escape = cargo.get("escape") as Node
	await _press("interact")
	await _frames(150)
	_escape.set_physics_process(false)
	for guard in _escape.get("guards"):
		(guard as Node).set_physics_process(false)


func _walk_for(ticks: int) -> float:
	var start := _driver.global_position
	Input.action_press("accelerate")
	await _frames(ticks)
	Input.action_release("accelerate")
	var went := _flat(start, _driver.global_position)
	await _frames(5)
	return went


func _flag(property: String) -> bool:
	var value: Variant = _driver.get(property)
	return bool(value) if value != null else false


func _amount(property: String) -> float:
	var value: Variant = _driver.get(property)
	return float(value) if value != null else -1.0


func _seen(guard: Node3D) -> bool:
	return bool((guard.get("board") as Dictionary).get("seen", false))


func _capsule() -> float:
	var collision := _driver.get("_collision") as CollisionShape3D
	return (collision.shape as CapsuleShape3D).height


func _place(at: Vector3, look: Vector3) -> void:
	_driver.global_position = at
	_driver.velocity = Vector3.ZERO
	var facing := Vector3(look.x - at.x, 0.0, look.z - at.z).normalized()
	_driver.call("face", facing)
	_driver.call("look_toward", facing)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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
	_check(false, "The crouch and strength checks finish within 300 s")
	_finish()


func _finish() -> void:
	for action in ["crouch", "sprint", "accelerate"]:
		if InputMap.has_action(action):
			Input.action_release(action)
	print("CROUCH STRENGTH RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
