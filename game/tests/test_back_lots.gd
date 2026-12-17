extends SceneTree
## Rework Plan C, Part 4, task 3 (spec §6.4 steps 5-6: "you take the back lots"; "Block the road
## (the narrow stretch)"; §9.4 "Back lots ... the narrow stretch"): the lane through the back lots
## and the roadworks' one-lane chute on the coastal road, the app's world loaded.
## W1 the lane can be driven: every 4 m along it a ray down finds the flats (but on the port line's
##    crossing), nothing solid stands in it 0.3-2.5 m up, and no lamp post (they have no body); from
##    the coastal road at 1.5 m up, a ray towards the lane is stopped by the trailer lot's screen
##    every 10 m from z 20 to 130.
## W2 the chute is 5.0 ± 0.05 m wide at 0.3 m up (a 3.6 m lane and a shy distance to each barrier);
##    its barriers are solid; the taper's drums are not.
## W3 `passable_width`: the van across the taper < 1.0 m; in the chute facing south < 1.6 m; along
##    the east lane in the taper > 3.5 m; outside the stretch INF.
## W4 the van stopped in the chute's middle facing south, Ethan can get out by one of its doors (the
##    app's exit spots clear); found by the playthrough: in a 3.3 m chute both were obstructed.

const LANE: Array[Vector3] = [Vector3(729.3, 0.0, 151.7), Vector3(786.0, 0.0, 151.7),
	Vector3(786.0, 0.0, -40.0)]
const LINE_Z := -10.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _flats: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-back-lots-%d.cfg" % OS.get_process_id())
	root.add_child(_app)
	await process_frame
	_app.call("_resume")
	await _frames(3)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_van.set("held", true)
	_flats = (_app.get("world") as Node).get("harbour_flats")
	var works := _flats.get("roadworks") as Node3D if "roadworks" in _flats else null
	if works == null or _flats.get("back_lots") == null:
		for label in ["W1", "W2", "W3"]:
			_check(false, "%s: there are no back lots or roadworks on the flats" % label)
		_finish()
		return
	_lane()
	_chute()
	await _widths(works)
	await _doors()
	_finish()


func _lane() -> void:
	var worst := 0.0
	var blocked: Array[String] = []
	for leg in range(LANE.size() - 1):
		var a := LANE[leg]
		var b := LANE[leg + 1]
		var length := a.distance_to(b)
		var ahead := (b - a) / length
		var step := 2.0
		while step < length - 2.0:
			var at := a + ahead * step
			if absf(at.z - LINE_Z) > 5.5 or absf(at.x - 786.0) > 4.0:
				worst = maxf(worst, absf(_ground(at) + 0.12))
			var box := BoxShape3D.new()
			box.size = Vector3(3.8, 2.2, 4.6)
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = box
			query.transform = Transform3D(Basis(ahead, Vector3.UP, ahead.cross(Vector3.UP)),
				at + Vector3.UP * (-0.12 + 0.3 + 1.1))
			query.exclude = [_van.get_rid()]
			var hits := _app.get_world_3d().direct_space_state.intersect_shape(query, 4)
			if not hits.is_empty():
				blocked.append("(%.0f, %.0f) %s" % [at.x, at.z, (hits[0]["collider"] as Node).name])
			step += 4.0
	var poles: Array[String] = []
	for lamp: Node3D in _flats.get("lamps"):
		if _in_lane(lamp.global_position, 0.3):
			poles.append("(%.1f, %.1f)" % [lamp.global_position.x, lamp.global_position.z])
	var seen := 0
	for z in range(20, 131, 10):
		if not _hits(Vector3(726.0, 1.5, float(z)), Vector3(786.0, 1.5, float(z))):
			seen += 1
	_check(worst <= 0.05 and blocked.is_empty() and poles.is_empty() and seen == 0, ("W1: the "
		+ "lane on the flats (worst %.3f m off), clear 0.3-2.5 m up (blocked at %s), no lamp post "
		+ "in it (%s), seen from the coastal road at %d of 12 places") % [worst, blocked, poles,
		seen])


## Whether `at` (x, z) lies on the lane, within `margin` of its edges.
func _in_lane(at: Vector3, margin: float) -> bool:
	var half := 3.0 + margin
	var first := at.x >= LANE[0].x - margin and at.x <= LANE[1].x + half \
		and absf(at.z - LANE[0].z) <= half
	var second := absf(at.x - LANE[1].x) <= half and at.z <= LANE[1].z + half \
		and at.z >= LANE[2].z - margin
	return first or second


func _chute() -> void:
	var widest := 0.0
	var narrowest := INF
	for z in [-72.0, -85.0, -98.0]:
		var west := _hit_x(Vector3(724.4, 0.18, z), Vector3(718.5, 0.18, z))
		var east := _hit_x(Vector3(724.4, 0.18, z), Vector3(730.0, 0.18, z))
		widest = maxf(widest, east - west)
		narrowest = minf(narrowest, east - west)
	var solid := _hits(Vector3(720.0, 0.4, -85.0), Vector3(723.0, 0.4, -85.0)) \
		and _hits(Vector3(728.6, 0.4, -85.0), Vector3(725.8, 0.4, -85.0))
	var drums_soft := true
	for found in _flats.find_children("Drum*", "Node3D", true, false):
		var at := (found as Node3D).global_position
		if _hits(Vector3(at.x - 1.0, 0.4, at.z), Vector3(at.x + 1.0, 0.4, at.z)):
			drums_soft = false
	_check(absf(widest - 5.0) <= 0.05 and absf(narrowest - 5.0) <= 0.05 and solid and drums_soft,
		("W2: the chute %.2f-%.2f m wide at 0.3 m up (5.0 ± 0.05), its barriers solid (%s), the "
		+ "drums not (%s)") % [narrowest, widest, solid, drums_soft])


func _widths(works: Node3D) -> void:
	var across := await _width(works, Vector3(726.0, 0.0, -64.0), -PI / 2.0)
	var in_chute := await _width(works, Vector3(724.4, 0.0, -85.0), PI)
	var along := await _width(works, Vector3(727.6, 0.0, -64.0), 0.0)
	var out := await _width(works, Vector3(726.0, 0.0, -40.0), 0.0)
	_check(across < 1.0 and in_chute < 1.6 and along > 3.5 and out == INF, ("W3: passable beside "
		+ "the van across the taper %.2f (< 1.0), in the chute facing south %.2f (< 1.6), along "
		+ "the east lane %.2f (> 3.5), outside the stretch %s (INF)") % [across, in_chute, along,
		out])


func _doors() -> void:
	var at := Vector3(724.4, 0.0, -85.0)
	at.y = _ground(at) + 0.1
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), at))
	await _frames(3)
	var driver_side := bool(_app.call("_clear", _van.to_global(_app.get("EXIT_SPOT"))
		+ Vector3.UP * 0.2))
	var passenger := bool(_app.call("_clear", _van.to_global(_app.get("PASSENGER_EXIT"))))
	_check(driver_side or passenger, ("W4: stopped in the chute's middle facing south, a door to "
		+ "get out by: the driver's (%s), the passenger's (%s)") % [driver_side, passenger])


func _width(works: Node3D, at: Vector3, heading: float) -> float:
	at.y = _ground(at) + 0.1
	_van.call("recover", Transform3D(Basis(Vector3.UP, heading), at))
	await _frames(2)
	return float(works.call("passable_width", _van))


func _ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 30.0,
		at + Vector3.DOWN * 30.0, 1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else NAN


func _hits(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [_van.get_rid()])
	return not _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _hit_x(from: Vector3, to: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).x if not hit.is_empty() else to.x


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The back lots' checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("BACK LOTS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
