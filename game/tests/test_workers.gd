extends SceneTree
## Rework Plan E, Part 4, task 2 (spec §9.4's people at work): the key workers in their places.
## P1 the gas station: a man fuelling his sedan at the first pump, the car solid beside him, he
##    looping Idle; both off the lane between the islands (test_town's N3 drives the van's box
##    through it).
## P2 the depot: a van backed to door 01, the mechanic crouched at its front wheel (his routine:
##    crouched a while, up, a stretch of standing, down again) under an emissive work lamp; at door
##    02 the loading driver checking his paperwork.
## P3 the wharf: the night watchman seated in the gatehouse (SitIdle), facing the gate, seen
##    through a glazed window from the access road as the van comes in.
## P5 no worker or his car, van or lamp within 4 m of the payphone, bay 2's marked bay or the spot
##    where Maya waits at the depot.
## P6 the watchman isn't one of the wharf's men: not a guard, not among the ambush's, not among the
##    app's guards.
## P7 a worker's animation runs within 60 m of the camera and stops beyond it.
## From the final review's fix pass:
## P9 the van's body swept along each place's ways meets no worker, car or van: the station's
##    drive path and out from the truck lot; the depot's driveway into bay 2 and on from Mission 2's
##    start to door 02; the wharf's access road through the gate.
## P10 the loading driver holds his paperwork on a clipboard in his hand.
## P11 the charter pilot sits in the PC-12's left seat while its engine runs (his head behind the
##     windshield), and isn't there while it doesn't.
## P12 the man fuelling's sedan isn't in Maya's car's paint (it is the same model).

const CUSTOMER_AT := Vector3(13.5, 0.0, 177.6)
const FUELLING_CAR := Vector3(12.6, 0.0, 176.1)
const DEPOT_VAN := Vector3(-45.0, 0.0, 109.1)
const MECHANIC_AT := Vector3(-46.6, 0.0, 107.1)
const LOADER_AT := Vector3(-25.5, 0.0, 111.3)
const GATEHOUSE := Vector3(835.5, 0.0, 192.5)
const GATEHOUSE_SIZE := Vector3(2.6, 2.6, 2.4)
const GATE := Vector3(840.0, 0.0, 200.0)
const APPROACH := Vector3(833.0, 1.6, 201.5)
const VAN_BOX := Vector3(2.0, 2.091, 5.533)
const WAYS: Array = [[Vector3(4.0, 0.0, 171.0), Vector3(4.0, 0.0, 181.4), Vector3(26.0, 0.0, 181.4),
	Vector3(26.0, 0.0, 171.0)], [Vector3(50.9, 0.0, 184.6), Vector3(50.9, 0.0, 171.0)],
	[Vector3(-28.0, 0.0, 76.0), Vector3(-28.0, 0.0, 93.0), Vector3(-28.0, 0.0, 109.3)],
	[Vector3(800.0, 0.0, 200.0), Vector3(850.0, 0.0, 200.0)]]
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
	var glass := _glass_toward(APPROACH)
	var seen := false
	if watchman != null and glass != null:
		var paint := glass.material_override as BaseMaterial3D
		if paint == null and glass.mesh != null:
			paint = glass.mesh.surface_get_material(0) as BaseMaterial3D
		var clear := paint != null and paint.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		var head := watchman.global_position + Vector3.UP * 1.25
		var local := glass.to_local(_crossing(APPROACH, head, glass))
		var extent := (glass.mesh as BoxMesh).size / 2.0 if glass.mesh is BoxMesh else Vector3.ZERO
		seen = clear and absf(local.y) <= extent.y and absf(local.z) <= extent.z
	var inside := watchman != null and Rect2(GATEHOUSE.x - GATEHOUSE_SIZE.x / 2.0, GATEHOUSE.z
		- GATEHOUSE_SIZE.z / 2.0, GATEHOUSE_SIZE.x, GATEHOUSE_SIZE.z).has_point(Vector2(
		watchman.global_position.x, watchman.global_position.z))
	var facing := false
	if watchman != null:
		var front := watchman.global_basis.z
		var to_gate := GATE - watchman.global_position
		var turn := Vector2(front.x, front.z).angle_to(Vector2(to_gate.x, to_gate.z))
		facing = absf(turn) < deg_to_rad(30.0)
	_check(inside and _clip(watchman) == "SitIdle" and seen and facing, ("P3: the watchman in the "
		+ "gatehouse (%s, %s) facing the gate (%s), seen through its glass from the access road "
		+ "(%s)") % [_where(watchman), _clip(watchman), facing, seen])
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
	_ways()
	var board := loader != null and loader.find_child("Clipboard", true, false) != null
	_check(board, "P10: the loader holds his clipboard (%s)" % board)
	_painted(car)
	await _pilot()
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


## P9: the van's body swept along each way, meeting nothing a worker brought (his body, his car,
## the depot's van).
func _ways() -> void:
	var space := _app.get_world_3d().direct_space_state
	var mine: Array[RID] = []
	for label in ["Stand", "FuellingCarBody", "DepotVanBody"]:
		for body: Node in root.find_children(label, "CollisionObject3D", true, false):
			mine.append((body as CollisionObject3D).get_rid())
	var hits: Array[String] = []
	for way: Array in WAYS:
		for index in range(1, way.size()):
			var from: Vector3 = way[index - 1]
			var to: Vector3 = way[index]
			var query := PhysicsShapeQueryParameters3D.new()
			var box := BoxShape3D.new()
			box.size = VAN_BOX
			query.shape = box
			var ahead := Basis.looking_at((to - from).normalized(), Vector3.UP)
			query.transform = Transform3D(ahead, from + Vector3.UP * (VAN_BOX.y / 2.0 + 0.25))
			query.motion = to - from
			var reached := space.cast_motion(query)
			if reached.size() == 2 and reached[0] < 1.0:
				query.transform.origin += (to - from) * reached[1]
				query.motion = Vector3.ZERO
				for hit: Dictionary in space.intersect_shape(query, 8):
					if mine.has(hit["rid"]):
						hits.append("%s to %s at %s" % [from, to, (hit["collider"] as Node).name])
	_check(hits.is_empty(), "P9: the van's ways clear of the workers (%s)" % [hits])


## P12: the fuelling sedan's body painted over, not left in the model's own paint (Maya's car's).
func _painted(car: Node3D) -> void:
	var over := 0
	var bodies := 0
	if car != null:
		for mesh: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
			for index in range(mesh.mesh.get_surface_count()):
				var own := mesh.mesh.surface_get_material(index)
				if own != null and own.resource_name.begins_with("Fairheaven_LT80_Body"):
					bodies += 1
					over += 1 if mesh.get_surface_override_material(index) != null else 0
	_check(bodies > 0 and over == bodies, ("P12: the fuelling sedan repainted (%d of %d body "
		+ "parts)") % [over, bodies])


## P11: the pilot in the left seat with the engine running, gone with it stopped.
func _pilot() -> void:
	var field := (_app.get("world") as Node).get("harbour_flats").get("airfield") as Node3D
	field.call("start_engine", true)
	await _frames(3)
	var pilot := _node("Pilot")
	var seat := Vector3(960.35, 0.0, -153.3)
	var seated := pilot != null and pilot.is_visible_in_tree() and _clip(pilot) == "SitIdle" \
		and Vector2(pilot.global_position.x - seat.x, pilot.global_position.z - seat.z).length() \
		< 0.6
	field.call("stop_engine")
	await _frames(3)
	var gone := pilot == null or not pilot.is_visible_in_tree()
	_check(seated and gone, "P11: the pilot in the left seat with the engine running (%s, %s), "
		% [seated, _where(pilot)] + "gone with it stopped (%s)" % gone)


## The gatehouse's glazed pane that the line from `eye` to the watchman's head crosses, if any.
func _glass_toward(eye: Vector3) -> MeshInstance3D:
	var watchman := _node("Watchman")
	if watchman == null:
		return null
	var head := watchman.global_position + Vector3.UP * 1.25
	for pane: MeshInstance3D in root.find_children("GatehouseGlass*", "MeshInstance3D", true,
			false):
		var local := pane.to_local(_crossing(eye, head, pane))
		var extent := (pane.mesh as BoxMesh).size / 2.0 if pane.mesh is BoxMesh \
			else Vector3.ZERO
		if absf(local.y) <= extent.y and absf(local.x) <= extent.x + 0.01 \
				and absf(local.z) <= extent.z:
			return pane
	return null


## Where the line from `eye` to `at` meets the plane of `pane`'s thinnest side.
func _crossing(eye: Vector3, at: Vector3, pane: MeshInstance3D) -> Vector3:
	var size := (pane.mesh as BoxMesh).size if pane.mesh is BoxMesh else Vector3.ONE
	var normal := pane.global_basis.x if size.x < size.z else pane.global_basis.z
	var gap := (pane.global_position - eye).dot(normal)
	var along := (at - eye).dot(normal)
	return eye if is_zero_approx(along) else eye + (at - eye) * (gap / along)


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
