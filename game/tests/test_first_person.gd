extends SceneTree
## Rework Plan A, task 3 (C75; docs/superpowers/plans/2026-12-15-rework-a-camera.md): first person
## on foot. On foot on the valley road, a tap of B puts the camera at Ethan's eyes, his head hidden
## while it draws and shown again for any other camera (a cutscene's); walking, the view stays
## steady; the view can look farther up and down than the camera behind him; and his body turns to
## face where he looks.

const START := 1000
const ROADSIDE := 2.0
const HEAD := "mixamorig_Head"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _driver: CharacterBody3D
var _skeleton: Skeleton3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-first-person-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(10)
	await _skip_opening()
	_driver = _app.get("driver")
	_skeleton = _driver.get("_skeleton")
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", START))
	_driver.global_position = points[START] + basis.x * ROADSIDE + Vector3.UP * 0.1
	_driver.call("look_toward", -basis.z)
	_driver.call("face", -basis.z)
	await _ticks(30)
	await _check_eyes()
	await _check_head()
	await _check_steady()
	_check_limits()
	await _check_other_camera()
	await _check_body_follows()
	_finish()


func _head_scale() -> float:
	await _skeleton.skeleton_updated
	var bone := _skeleton.find_bone(HEAD)
	return _skeleton.get_bone_global_pose(bone).basis.get_scale().x


func _head_point() -> Vector3:
	var bone := _skeleton.find_bone(HEAD)
	return (_skeleton.global_transform * _skeleton.get_bone_global_pose(bone)).origin


func _check_eyes() -> void:
	await _tap()
	var camera := _driver.call("get_camera") as Camera3D
	var spring := _driver.get("_camera") as Camera3D
	var height := camera.global_position.y - _driver.global_position.y
	var head := _head_point()
	var across := Vector2(camera.global_position.x - head.x,
		camera.global_position.z - head.z).length()
	_check(root.get_camera_3d() == camera and camera != spring and height > 1.5 and height < 1.8
		and across < 0.25, "F1: a tap of B on foot puts the camera at his eyes (%.2f m up, " % height
		+ "%.2f m from his head across)" % across)


func _check_head() -> void:
	var hidden := await _head_scale()
	await _tap()
	var shown := await _head_scale()
	await _tap()
	_check(hidden < 0.05 and absf(shown - 1.0) < 0.01, "F2: in first person his head is hidden "
		+ "(scale %.3f) and in third person it is shown (%.3f)" % [hidden, shown])


func _check_steady() -> void:
	var camera := _driver.call("get_camera") as Camera3D
	var low := INF
	var high := -INF
	_hold_action("accelerate", true)
	await _ticks(30)
	for tick in range(150):
		await physics_frame
		low = minf(low, camera.global_position.y - _driver.global_position.y)
		high = maxf(high, camera.global_position.y - _driver.global_position.y)
	_hold_action("accelerate", false)
	await _ticks(20)
	_check(high - low < 0.06, "F3: walking, the view stays steady (its height varies %.3f m)"
		% (high - low))


func _check_limits() -> void:
	var first: Vector2 = _driver.call("pitch_limits")
	_driver.set("view", "third")
	var third: Vector2 = _driver.call("pitch_limits")
	_driver.set("view", "first")
	_check(first.x <= -1.3 + 0.001 and first.y >= 1.2 - 0.001 and third == Vector2(-0.5, 0.6),
		"F4: in first person he looks farther down and up (%s) than behind him (%s); the mouse "
		% [first, third] + "itself is a human check, as headless Godot cannot capture it")


func _check_other_camera() -> void:
	var probe := Camera3D.new()
	root.add_child(probe)
	probe.global_position = _driver.global_position + Vector3(3.0, 1.6, 3.0)
	probe.make_current()
	var shown := await _head_scale()
	(_driver.call("get_camera") as Camera3D).make_current()
	var hidden := await _head_scale()
	probe.queue_free()
	_check(absf(shown - 1.0) < 0.01 and hidden < 0.05, "F5: when another camera draws, as a "
		+ "cutscene's does, his head is shown (%.3f); back at his eyes it hides (%.3f)" % [shown,
		hidden])


func _check_body_follows() -> void:
	var pivot := _driver.get("_pivot") as Node3D
	var ahead := -pivot.global_basis.z
	var right := Vector3(-ahead.z, 0.0, ahead.x).normalized()
	_driver.call("look_toward", right)
	_hold_action("accelerate", true)
	await _ticks(60)
	_hold_action("accelerate", false)
	await _ticks(10)
	var model := _driver.get("_model") as Node3D
	var facing := Vector3(sin(model.rotation.y), 0.0, cos(model.rotation.y))
	var view := -pivot.global_basis.z
	view.y = 0.0
	var angle := rad_to_deg(facing.angle_to(view.normalized()))
	_check(angle < 20.0, "F6: turned 90 degrees and walking, his body faces where he looks "
		+ "(%.1f degrees off)" % angle)


## A fresh start plays Mission 1's opening; E skips it, as a player would, before play.
func _skip_opening() -> void:
	var director := _app.get("cutscene") as Node
	var waited := 0
	while not bool(director.get("playing")) and waited < 60:
		await physics_frame
		waited += 1
	_hold_action("interact", true)
	await process_frame
	_hold_action("interact", false)
	waited = 0
	while bool(director.get("playing")) and waited < 300:
		await physics_frame
		waited += 1
	await _ticks(20)


func _tap() -> void:
	_hold_action("switch_view", true)
	await process_frame
	_hold_action("switch_view", false)
	await _ticks(3)


func _hold_action(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The first-person checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("FIRST PERSON RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
