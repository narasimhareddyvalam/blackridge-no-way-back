extends SceneTree
## Rework Plan A, task 1 (C75; docs/superpowers/plans/2026-12-15-rework-a-camera.md): third person
## behind the van by default. With Ethan at the wheel on the valley road, the game's view is a
## camera behind and above the van that follows it, pulls back with speed, holds a swing round
## the van and drifts back behind it, and recentres on F; in reverse it stays, and the door mirrors rest;
## in first person the cockpit, its rear camera in reverse and its mirrors are as they were; and
## an oncoming van's dazzle darkens both views alike.

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const START := 1000
const LANE := 1.0
const FAST := 20.0
const MIDDLE := 1.2

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _presentation: Node3D
var _road: RefCounted
var _rest_distance := 0.0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-view-camera-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_presentation = _van.get_node("VanPresentation")
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await _ticks(5)
	_place(START, LANE)
	await _ticks(30)
	_check_default()
	_check_rest()
	await _check_speed()
	await _check_orbit()
	await _check_reverse()
	await _check_mirrors_rest()
	await _check_first_person()
	_check_dazzle()
	_finish()


func _chase() -> Camera3D:
	return _presentation.get("chase_camera") as Camera3D


func _check_default() -> void:
	var current := root.get_camera_3d()
	var cockpit: Variant = _van.call("get_cockpit_camera") if _van.has_method(
		"get_cockpit_camera") else null
	_check(_van.get("view") == "third" and current == _van.call("get_camera")
		and current != cockpit and current != null,
		"V1: with no key pressed the van's view is third person and its camera is the one "
		+ "drawing, not the cockpit's")


func _check_rest() -> void:
	var camera := _chase()
	if camera == null:
		_check(false, "V2: at rest the camera is behind and above the van, looking at it")
		return
	var local := _van.to_local(camera.global_position)
	var middle := _van.global_position + Vector3.UP * MIDDLE
	var forward := -camera.global_basis.z
	var angle := rad_to_deg(forward.angle_to(middle - camera.global_position))
	_rest_distance = camera.global_position.distance_to(_van.global_position)
	_check(local.z > 5.5 and local.z < 8.5 and local.y > 2.2 and local.y < 3.8 and angle < 12.0,
		"V2: at rest the camera is behind and above the van, looking at it (%.2f m behind, "
		% local.z + "%.2f m up, %.1f degrees off its middle)" % [local.y, angle])


func _check_speed() -> void:
	var camera := _chase()
	if camera == null:
		_check(false, "V3: at speed the camera stays behind and pulls back")
		return
	var keeper := LaneKeeper.new(_road, START)
	for tick in range(120):
		_van.set("speed", FAST)
		keeper.steer(_van, LANE)
		await physics_frame
	keeper.release()
	var local := _van.to_local(camera.global_position)
	var distance := camera.global_position.distance_to(_van.global_position)
	_check(local.z > 4.5 and distance - _rest_distance >= 0.3,
		"V3: at %.0f km/h the camera stays behind the van (%.2f m) and pulls back " % [FAST * 3.6,
		local.z] + "(%.2f m farther than at rest)" % (distance - _rest_distance))
	_van.set("speed", 0.0)
	await _ticks(30)


## Headless Godot cannot capture the mouse (Input.mouse_mode stays visible, probed 2026-12-15),
## and the camera reads the mouse only while it is captured, as the cockpit and Ethan's own camera
## do; so the swing is given as the mouse would give it, and what follows from it is checked.
func _check_orbit() -> void:
	var camera := _chase()
	if camera == null:
		_check(false, "V4: a swing round the van drifts back behind, and F recentres it")
		return
	_swing(camera, Vector2(-0.8, 0.0))
	await _ticks(30)
	var swung: Vector2 = camera.get("orbit")
	var local := _van.to_local(camera.global_position)
	await _ticks(210)
	var drifted: Vector2 = camera.get("orbit")
	_swing(camera, Vector2(0.6, 0.16))
	await process_frame
	await _press("center_view")
	var centred: Vector2 = camera.get("orbit")
	_check(absf(swung.x) > 0.5 and absf(local.x) > 2.0 and absf(drifted.x) < 0.05
		and centred == Vector2.ZERO,
		"V4: swung round the van (%.2f rad, %.1f m to its side), the camera holds the " % [swung.x,
		local.x] + "swing a moment, drifts back behind within 4 s (%.3f), and F recentres " % drifted.x
		+ "it at once (%s)" % centred)


func _swing(camera: Camera3D, orbit: Vector2) -> void:
	camera.set("orbit", orbit)
	camera.set("_idle", 0.0)


func _check_reverse() -> void:
	await _gear_to(-1)
	await _ticks(20)
	var rear := _presentation.get("rear_camera") as Camera3D
	_check(int(_van.get("gear")) < 0 and root.get_camera_3d() == _chase()
		and root.get_camera_3d() != rear,
		"V5: in reverse in third person the camera behind the van stays; the rear camera "
		+ "does not take over")
	await _gear_to(1)
	await _ticks(10)


func _check_mirrors_rest() -> void:
	var before: Array = (_presentation.get("mirror_updates") as Array).duplicate()
	await _ticks(120)
	var after: Array = _presentation.get("mirror_updates")
	_check(after == before, "V6: in third person the door mirrors are not drawn (%s, then %s)"
		% [before, after])


func _check_first_person() -> void:
	_van.set("view", "first")
	(_van.call("get_cockpit_camera") as Camera3D).make_current()
	await _ticks(5)
	await _gear_to(-1)
	await _ticks(20)
	var rear := _presentation.get("rear_camera") as Camera3D
	var reversing := root.get_camera_3d() == rear
	await _gear_to(1)
	await _ticks(20)
	var cockpit: bool = root.get_camera_3d() == _van.call("get_cockpit_camera")
	var before: int = (_presentation.get("mirror_updates") as Array)[0]
	await _ticks(120)
	var after: int = (_presentation.get("mirror_updates") as Array)[0]
	_check(reversing and cockpit and after - before >= 10,
		"V7: in first person the rear camera takes over in reverse and the cockpit comes back "
		+ "in drive, and the driver's mirror is drawn (%d times in 2 s)" % (after - before))


func _check_dazzle() -> void:
	var camera := _chase()
	if camera == null or camera.attributes == null:
		_check(false, "V8: an oncoming van's dazzle darkens both views alike")
		return
	_presentation.set("_adapt", 1.0)
	_presentation.call("_update_glare", 0.0)
	var cockpit := (_van.call("get_cockpit_camera") as Camera3D).attributes
	var chase := camera.attributes
	_check(is_equal_approx(chase.exposure_multiplier, cockpit.exposure_multiplier)
		and chase.exposure_multiplier < 1.0,
		"V8: an oncoming van's dazzle darkens both views alike (%.3f and %.3f)" % [
		cockpit.exposure_multiplier, chase.exposure_multiplier])


func _place(index: int, right: float) -> void:
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", index))
	_van.call("recover", Transform3D(basis, points[index] + basis.x * right + Vector3.UP * 0.1))


## Moves the lever by the game's own gear key, a notch a press, until it is in `gear` (1 drive,
## 0 neutral, -1 reverse).
func _gear_to(gear: int) -> void:
	for press in range(3):
		if int(_van.get("gear")) == gear:
			return
		await _press("change_gear")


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
	_check(false, "The view camera's checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("VIEW CAMERA RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
