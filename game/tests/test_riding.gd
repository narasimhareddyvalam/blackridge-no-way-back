extends SceneTree
## Rework Plan A, task 4 (C75, #355, C67; docs/superpowers/plans/2026-12-15-rework-a-camera.md):
## Ethan seated at the wheel while he drives. Boarded, he sits in the driver's seat, his hands on
## the wheel, and stays there as the van drives; his body is drawn for the camera behind the van
## and never for the cockpit's (the cab view stays bodiless); stepping out ends it; and the shock
## after the hit (C67) leaves him seated, not hidden.

const START := 1000
const LANE := 1.0
const RIDER_LAYER := 512
const NEAR_EYE := 0.45

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _presentation: Node3D
var _road: RefCounted
var _foot_layers: Array[int] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-riding-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(10)
	await _skip_opening()
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_presentation = _van.get_node("VanPresentation")
	_road = _app.get_node("IndustrialLoop").get("road")
	for mesh in _meshes():
		_foot_layers.append(mesh.layers)
	_place()
	await _ticks(10)
	_app.call("_enter_van")
	await _ticks(20)
	_check_seated()
	await _check_stays()
	_check_layers()
	await _check_step_out()
	await _check_shock()
	_finish()


func _meshes() -> Array[VisualInstance3D]:
	var found: Array[VisualInstance3D] = []
	for node in (_driver.get("_model") as Node3D).find_children("*", "VisualInstance3D", true,
			false):
		found.append(node as VisualInstance3D)
	return found


func _place() -> void:
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", START))
	_van.call("recover", Transform3D(basis, points[START] + basis.x * LANE + Vector3.UP * 0.1))


func _head() -> Vector3:
	var skeleton := _driver.get("_skeleton") as Skeleton3D
	var bone := skeleton.find_bone("mixamorig_Head")
	return (skeleton.global_transform * skeleton.get_bone_global_pose(bone)).origin


func _check_seated() -> void:
	var eye := _van.to_global(_presentation.get("EYE") as Vector3)
	var near := _head().distance_to(eye)
	var layered := true
	for mesh in _meshes():
		layered = layered and mesh.layers == RIDER_LAYER
	_check(bool(_driver.get("riding")) and _driver.visible and near < NEAR_EYE and layered,
		"S1: boarded, he sits in the driver's seat (his head %.2f m from the cab's eye) " % near
		+ "and his body is drawn on its own layer")


func _check_stays() -> void:
	var before := _van.global_transform.affine_inverse() * _driver.global_transform
	var keeper: RefCounted = preload("res://tests/lane_keeper.gd").new(_road, START)
	for tick in range(180):
		_van.set("speed", 15.0)
		keeper.call("steer", _van, LANE)
		await physics_frame
	keeper.call("release")
	_van.set("speed", 0.0)
	await process_frame
	var after := _van.global_transform.affine_inverse() * _driver.global_transform
	var moved := before.origin.distance_to(after.origin)
	_check(moved < 0.02 and _van.global_position.distance_to(_road.points[START]) > 20.0,
		"S2: as the van drives he stays in his seat (%.3f m off it)" % moved)
	await _ticks(60)


func _check_layers() -> void:
	var cockpit := _van.call("get_cockpit_camera") as Camera3D
	var chase := _presentation.get("chase_camera") as Camera3D
	_check(cockpit.cull_mask & RIDER_LAYER == 0 and chase.cull_mask & RIDER_LAYER != 0,
		"S3: the cockpit's camera never draws him (#355) and the camera behind the van does")


func _check_step_out() -> void:
	await _press("interact")
	var waited := 0
	while (_van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await _ticks(10)
	var restored := true
	var meshes := _meshes()
	for index in range(meshes.size()):
		restored = restored and meshes[index].layers == _foot_layers[index]
	var upright := _driver.global_basis.is_equal_approx(Basis.IDENTITY)
	_check(not _van.occupied and not bool(_driver.get("riding")) and restored and upright,
		"S4: stepping out ends it: he is on foot, upright and unturned, and drawn as before")


func _check_shock() -> void:
	await _press("interact")
	var waited := 0
	while (not _van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await _ticks(10)
	_app.call("_shock")
	await _ticks(30)
	var during := _driver.visible
	var director := _app.get("cutscene") as Node
	waited = 0
	while bool(director.get("playing")) and waited < 600:
		await physics_frame
		waited += 1
	await _ticks(10)
	_check(during and bool(_driver.get("riding")) and _driver.visible,
		"S5: the shock after the hit (C67) shows him, and after it he stays seated, not hidden")


func _skip_opening() -> void:
	var director := _app.get("cutscene") as Node
	var waited := 0
	while not bool(director.get("playing")) and waited < 60:
		await physics_frame
		waited += 1
	await _press("interact")
	waited = 0
	while bool(director.get("playing")) and waited < 300:
		await physics_frame
		waited += 1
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


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The riding checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("RIDING RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
