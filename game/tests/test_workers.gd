extends SceneTree
## Rework Plan E, Part 4, task 2 (spec §9.4's people at work): the key workers in their places.
## P1 the gas station: a man fuelling his sedan at the first pump, the car solid beside him, he
##    looping Idle; both off the lane between the islands (test_town's N3 drives the van's box
##    through it).
## P2 the depot: a van backed to door 01, the mechanic crouched at its front wheel (his routine:
##    crouched a while, up, a stretch of standing, down again) under an emissive work lamp; at door
##    02 the loading driver checking his paperwork.
## P3 the wharf: the night watchman seated in the gatehouse (SitIdle), seen through its glazed east
##    window: the line from the gate lane to his head crosses the window's glass.
## P5 no worker or his car, van or lamp within 4 m of the payphone, bay 2's marked bay or the spot
##    where Maya waits at the depot.
## P6 the watchman isn't one of the wharf's men: not a guard, not among the ambush's, not among the
##    app's guards.
## P7 a worker's animation runs within 60 m of the camera and stops beyond it.

const CUSTOMER_AT := Vector3(13.5, 0.0, 177.6)
const FUELLING_CAR := Vector3(12.6, 0.0, 176.1)
const DEPOT_VAN := Vector3(-45.0, 0.0, 109.1)
const MECHANIC_AT := Vector3(-46.6, 0.0, 107.1)
const LOADER_AT := Vector3(-28.6, 0.0, 111.3)
const GATEHOUSE := Vector3(835.5, 0.0, 192.5)
const GATEHOUSE_SIZE := Vector3(2.6, 2.6, 2.4)
const KEEP_CLEAR: Array[Vector3] = [Vector3(-1.2, 0.0, 188.45), Vector3(-28.0, 0.0, 93.0),
	Vector3(-16.0, 0.0, 100.0)]

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-workers-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(10)
	var customer := _node("Customer")
	var car := _node("FuellingCar")
	_check(_at(customer, CUSTOMER_AT, 1.0) and _clip(customer) == "Idle" and _at(car, FUELLING_CAR,
		2.0) and car != null and not car.find_children("*", "StaticBody3D", true, false).is_empty(),
		"P1: the man fuelling (%s, %s) by his solid sedan (%s)" % [_where(customer),
		_clip(customer), _where(car)])
	var mechanic := _node("Mechanic")
	var loader := _node("Loader")
	var lamp := _node("WorkLamp")
	var lit := lamp != null and _emissive(lamp)
	_check(_at(_node("DepotVan"), DEPOT_VAN, 1.0) and _at(mechanic, MECHANIC_AT, 1.0)
		and _clip(mechanic) in ["CrouchIn", "CrouchOut", "Idle"] and lit and _at(loader, LOADER_AT,
		1.0) and _clip(loader) in ["Check", "Idle"], ("P2: the depot's van (%s); the mechanic (%s, "
		+ "%s) by his lamp (lit %s); the loader (%s, %s)") % [_where(_node("DepotVan")),
		_where(mechanic), _clip(mechanic), lit, _where(loader), _clip(loader)])
	var watchman := _node("Watchman")
	var glass := _node("GatehouseGlass") as MeshInstance3D
	var seen := false
	if watchman != null and glass != null:
		var paint := glass.material_override as BaseMaterial3D
		if paint == null and glass.mesh != null:
			paint = glass.mesh.surface_get_material(0) as BaseMaterial3D
		var clear := paint != null and paint.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		var head := watchman.global_position + Vector3.UP * 1.25
		var eye := glass.global_position + Vector3(6.0, 0.2, 0.5)
		var cross := eye.lerp(head, (eye.x - glass.global_position.x) / (eye.x - head.x))
		var local := glass.to_local(cross)
		var extent := (glass.mesh as BoxMesh).size / 2.0 if glass.mesh is BoxMesh else Vector3.ZERO
		seen = clear and absf(local.y) <= extent.y and absf(local.z) <= extent.z
	var inside := watchman != null and Rect2(GATEHOUSE.x - GATEHOUSE_SIZE.x / 2.0, GATEHOUSE.z
		- GATEHOUSE_SIZE.z / 2.0, GATEHOUSE_SIZE.x, GATEHOUSE_SIZE.z).has_point(Vector2(
		watchman.global_position.x, watchman.global_position.z))
	_check(inside and _clip(watchman) == "SitIdle" and seen, ("P3: the watchman in the gatehouse "
		+ "(%s, %s), seen through its glass from the lane (%s)") % [_where(watchman),
		_clip(watchman), seen])
	var close: Array[String] = []
	for each in [customer, car, mechanic, loader, lamp, _node("DepotVan")]:
		if each == null:
			close.append("missing")
			continue
		for spot in KEEP_CLEAR:
			var off := (each as Node3D).global_position - spot
			if Vector2(off.x, off.z).length() < 4.0:
				close.append("%s by %s" % [(each as Node).name, spot])
	_check(close.is_empty(), "P5: none within 4 m of the payphone, bay 2 or Maya's spot (%s)"
		% [close])
	var guards: Array = _app.call("_all_guards") if _app.has_method("_all_guards") else []
	var not_one := watchman != null and not ("state" in watchman) \
		and not guards.has(watchman) \
		and not (watchman.get_parent() != null and String(watchman.get_parent().name).contains(
		"Fight"))
	_check(not_one, "P6: the watchman isn't one of the men (%s)" % not_one)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.global_position = CUSTOMER_AT + Vector3(0.0, 3.0, -15.0)
	await _frames(3)
	var near_runs := _running(customer)
	var far_still := not _running(mechanic) and not _running(watchman)
	camera.global_position = CUSTOMER_AT + Vector3(0.0, 3.0, -90.0)
	await _frames(3)
	var away_still := not _running(customer)
	_check(customer != null and near_runs and far_still and away_still, ("P7: the man fuelling "
		+ "animates with the camera 15 m off (%s), not at 90 m (%s); the far workers still "
		+ "(%s)") % [
		near_runs, away_still, far_still])
	_finish()


func _node(label: String) -> Node3D:
	var found := root.find_children(label, "Node3D", true, false)
	return found[0] as Node3D if not found.is_empty() else null


func _at(node: Node3D, spot: Vector3, within: float) -> bool:
	if node == null:
		return false
	var off := node.global_position - spot
	return Vector2(off.x, off.z).length() <= within


func _where(node: Node3D) -> String:
	return "missing" if node == null else str(node.global_position.snapped(Vector3.ONE * 0.1))


func _clip(worker: Node3D) -> String:
	if worker == null or not ("player" in worker) or worker.get("player") == null:
		return "none"
	return String((worker.get("player") as AnimationPlayer).current_animation)


func _running(worker: Node3D) -> bool:
	return worker != null and "player" in worker and worker.get("player") != null \
		and (worker.get("player") as AnimationPlayer).active


func _emissive(node: Node3D) -> bool:
	for part: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		var paint := part.material_override as BaseMaterial3D
		if paint != null and paint.emission_enabled:
			return true
	return false


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The workers' checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("WORKERS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
