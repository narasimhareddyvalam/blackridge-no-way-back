extends SceneTree
## Rework Plan E, Part 1, task 1 (spec §7.4: "1–3 seconds each. While driving, the van holds its
## line during the shot, then control is straight back."): a moment, played with Ethan at the wheel
## on the straight coastal road at 12 m/s.
## M1 a 2 s moment plays its shot; over it the van's speed stays within 2% and its heading within
##    2°; after it, W drives again.
## M2 a moment doesn't start while another scene plays.
## M3 skipped by E at 1.2 s: control back at once, the van keeping its speed.
## M4 R during a moment does nothing.
## From the final review's fix pass:
## M5 a moment begun mid-steer (the wheel turned, the key just let go): the van holds its heading,
##    within 2°.
## M8 the van's way ahead: a wall 17 m before its front at 12 m/s is in the way of a 2.5 s moment
##    (30 m and the margin), not of a 1 s one; stopped, nothing is.
## M6 a moment asked for as he steps out waits until he's out; when it ends his own camera is
##    current.

const SPEED := 12.0
const ROAD := Transform3D(Basis.IDENTITY, Vector3(726.0, 0.1, 100.0))

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _director: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-moments-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	await process_frame
	(_app.get_node("DrivingHud") as CanvasLayer).resume_requested.emit()
	await _seconds(0.5)
	await _press("interact")
	await _seconds(0.5)
	_director = _app.get("cutscene") as Node
	if not _app.has_method("play_moment"):
		for label in ["M1", "M2", "M3", "M4"]:
			_check(false, "%s: the app plays no moments (no play_moment)" % label)
		_finish()
		return
	_app.call("_enter_van")
	_van.call("start_engine")
	await _seconds(1.5)
	await _check_held_line()
	await _check_not_over_a_scene()
	await _check_skipped()
	await _check_no_recover()
	await _check_steering_held()
	await _check_clear_ahead()
	await _check_waits_for_step_out()
	_finish()


func _check_held_line() -> void:
	await _rolling()
	var speed := float(_van.get("speed"))
	var heading := _van.global_basis.z
	_app.call("play_moment", _shot(2.0))
	await process_frame
	var played := bool(_director.get("playing")) and (_director.call("shot_names") as Array) \
		== ["test_moment"]
	var worst_speed := 0.0
	var worst_turn := 0.0
	while bool(_director.get("playing")):
		worst_speed = maxf(worst_speed, absf(float(_van.get("speed")) - speed) / speed)
		worst_turn = maxf(worst_turn, rad_to_deg(heading.angle_to(_van.global_basis.z)))
		await physics_frame
	var before := float(_van.get("speed"))
	Input.action_press("accelerate")
	await _seconds(1.0)
	Input.action_release("accelerate")
	var drove := float(_van.get("speed")) > before + 0.3
	_check(played and worst_speed < 0.02 and worst_turn < 2.0 and drove, ("M1: the moment played "
		+ "(%s); the van held its line (speed off by %.1f%%, heading by %.2f°); after it W drives "
		+ "(%s)") % [played, worst_speed * 100.0, worst_turn, drove])


func _check_not_over_a_scene() -> void:
	await _rolling()
	_director.call("play", [_shot(3.0, "other_scene")], _app.get("hud"), _app.get("driver"),
		_van.call("get_camera"))
	await _seconds(0.3)
	_app.call("play_moment", _shot(2.0))
	await _seconds(0.3)
	var names: Array = _director.call("shot_names")
	_check(names == ["other_scene"], "M2: no moment over another scene (shots %s)" % [names])
	await _until(func() -> bool: return not bool(_director.get("playing")), 5.0)


func _check_skipped() -> void:
	await _rolling()
	var speed := float(_van.get("speed"))
	_app.call("play_moment", _shot(2.5))
	await _seconds(1.2)
	await _press("interact")
	await _seconds(0.1)
	var back := not bool(_director.get("playing")) and not bool(_van.get("holding_line"))
	var kept := absf(float(_van.get("speed")) - speed) / speed < 0.05
	_check(back and kept, ("M3: skipped by E, control back at once (%s), the van keeping its speed "
		+ "(%.1f of %.1f m/s)") % [back, float(_van.get("speed")), speed])


func _check_no_recover() -> void:
	await _rolling()
	_app.call("play_moment", _shot(2.0))
	await _seconds(0.5)
	var at := _van.global_position
	await _press("recover")
	await _seconds(0.3)
	var moved := _van.global_position.distance_to(at)
	_check(bool(_director.get("playing")) and moved < SPEED * 0.4 + 1.0, ("M4: R during a moment "
		+ "does nothing: still playing (%s), the van went on %.1f m, not recovered") % [
		_director.get("playing"), moved])
	await _until(func() -> bool: return not bool(_director.get("playing")), 5.0)


func _check_steering_held() -> void:
	await _rolling()
	Input.action_press("steer_left")
	await _seconds(0.2)
	Input.action_release("steer_left")
	var steer := float(_van.get("steering"))
	var heading := _van.global_basis.z
	_app.call("play_moment", _shot(2.5))
	await process_frame
	var played := bool(_director.get("playing"))
	var worst_turn := 0.0
	while bool(_director.get("playing")):
		worst_turn = maxf(worst_turn, rad_to_deg(heading.angle_to(_van.global_basis.z)))
		await physics_frame
	_check(played and absf(steer) > 0.2 and worst_turn < 2.0, ("M5: a moment begun mid-steer "
		+ "(steering %.2f) played (%s); the van held its heading (off by %.2f°)") % [steer, played,
		worst_turn])


func _check_clear_ahead() -> void:
	await _rolling()
	if not _van.has_method("clear_ahead"):
		_check(false, "M8: the van can't say whether its way ahead is clear (no clear_ahead)")
		return
	var front := _van.global_position - _van.global_basis.z * 3.0
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(10.0, 4.0, 2.0)
	shape.shape = box
	wall.add_child(shape)
	root.add_child(wall)
	wall.global_position = front - _van.global_basis.z * 18.0 + Vector3.UP * 2.0
	await physics_frame
	await physics_frame
	_van.call("recover", ROAD)
	_van.set("speed", SPEED)
	var long_one := bool(_van.call("clear_ahead", 2.5))
	var short_one := bool(_van.call("clear_ahead", 1.0))
	_van.set("speed", 0.0)
	var stopped := bool(_van.call("clear_ahead", 2.5))
	wall.queue_free()
	await physics_frame
	_check(not long_one and short_one and stopped, ("M8: a wall 17 m before its front at 12 m/s: "
		+ "in the way of 2.5 s (%s), not of 1 s (%s); stopped, clear (%s)") % [not long_one,
		short_one, stopped])


func _check_waits_for_step_out() -> void:
	_van.call("recover", ROAD)
	await _seconds(0.5)
	_app.call("_step_out")
	await process_frame
	_app.call("play_moment", _shot(2.0))
	var while_boarding := false
	var played := false
	var time := 0.0
	while time < 10.0:
		var playing := bool(_director.get("playing"))
		played = played or playing
		if playing and bool(_app.get("_boarding")):
			while_boarding = true
		if played and not playing:
			break
		await physics_frame
		time += 1.0 / 60.0
	await _seconds(0.2)
	var camera := _app.get_viewport().get_camera_3d()
	var own := (_app.get("driver") as Node).call("get_camera") as Camera3D
	_check(played and not while_boarding and camera == own, ("M6: asked for as he steps out, the "
		+ "moment played (%s), not while he was getting out (%s); after it his own camera is "
		+ "current (%s)") % [played, not while_boarding, camera == own])


## The van on the straight coastal road, rolling at SPEED, no key down.
func _rolling() -> void:
	_van.call("recover", ROAD)
	await _seconds(0.3)
	_van.set("speed", SPEED)
	await physics_frame


## A shot that looks at the van from beside the road.
func _shot(seconds: float, label: String = "test_moment") -> Dictionary:
	var eye := _van.global_position + Vector3(6.0, 2.0, -10.0)
	var view := Transform3D(Basis.looking_at(_van.global_position - eye, Vector3.UP), eye)
	return {"name": label, "seconds": seconds, "fov": Vector2(40.0, 40.0), "from": view,
		"to": view}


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
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The moments' checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("MOMENTS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
