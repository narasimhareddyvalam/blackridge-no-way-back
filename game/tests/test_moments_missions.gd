extends SceneTree
## Rework Plan E, Part 1, task 3 (spec §6.3: "Moment: every floodlight dies, one by one. The dark
## saves him."; §6.2: "Moment: the van bursts through the opening gate." "Moment: an SUV spins out
## on the wet road at the gas station."; §7.4).
## N4 Dead Freight's ambush (stopped at berth 2, the trap skipped, out of the van): as the first
##    floodlight dies the moment "the_floodlights" plays; most of the masts in its frame, clear.
## N5 Mission 2, keys taken and aboard, the compound's gate opening: driven at it, within 6 m the
##    moment "the_gate" plays, the van in its frame; the van holds its line through it.
## N6 Mission 2's chase (stage 4), driven west: as the first SUV starts its spin at the gas station
##    the moment "the_spin" plays, the SUV in its frame; the chase again (a retry) doesn't replay it.
## N5 and N6 also check the way from the shot's eye to its subject is clear of anything solid, the
## van included (the final review's I3).

const STAGE_ZERO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"
const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const STAGE_FOUR := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=4\n"
const SPACING := 2.0
const LANE := 1.8

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _director: Node
var _road: RefCounted
var _rail := -1.0
var _cargo: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-moments-m-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	await _floodlights()
	await _gate()
	await _spin()
	_finish()


func _open(save: String) -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_director = _app.get("cutscene") as Node
	_app.call("_begin")
	await _frames(10)


func _floodlights() -> void:
	await _open(STAGE_ZERO)
	var run := _app.get("run") as Node
	run.set("station_step", "drive")
	var front := _app.get_node("IndustrialLoop").get("harbour_flats").get("waterfront") as Node3D
	var berth: Vector3 = front.get("berth")
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), berth + Vector3.UP * 0.1))
	await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	await _frames(70)
	await _press("interact")
	await _until(func() -> bool: return String(run.get("_title")) == "GET TO COVER", 10.0)
	var ambush := run.get("ambush") as Node
	for man in (ambush.get("fight") as Node).get("guards"):
		(man as Node).set_physics_process(false)
	await _press("interact")
	var names: Array = []
	var framed := 0
	var clear := 0
	var count := int(front.call("flood_count"))
	var time := 0.0
	while time < 15.0:
		if bool(_director.get("playing")):
			names = _director.call("shot_names")
			if names == ["the_floodlights"]:
				var shot: Dictionary = (_director.get("_shots") as Array)[0]
				var eye := (shot["from"] as Transform3D).origin
				for lamp: SpotLight3D in front.get("floods"):
					if _in_frame(shot["from"], shot["fov"].x, lamp.global_position):
						framed += 1
					var query := PhysicsRayQueryParameters3D.create(eye, lamp.global_position, 1)
					var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
					if hit.is_empty() or (hit["position"] as Vector3).distance_to(
							lamp.global_position) < 1.5:
						clear += 1
				break
		await physics_frame
		time += 1.0 / 60.0
	_check(names == ["the_floodlights"] and framed * 4 >= count * 3 and clear * 4 >= count * 3,
		("N4: as the first floodlight dies the moment plays (%s); masts in frame %d of %d, clear %d")
		% [names, framed, count, clear])


func _gate() -> void:
	await _open(STAGE_THREE)
	_cargo = _app.get("cargo") as Node
	_cargo.set("keys_handed_in", true)
	_cargo.set("_texted", true)
	_cargo.set("keys_taken", true)
	_app.call("_enter_van")
	_van.call("start_engine")
	var compound := _app.get_node("IndustrialLoop").get("compound") as Node3D
	await _frames(30)
	var gate_x := float(compound.get("GATE_X"))
	var gate_z := float(compound.get("GATE_Z"))
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), Vector3(gate_x, 0.1, gate_z - 12.0)))
	await _until(func() -> bool: return bool(compound.call("gate_open")), 15.0)
	await _frames(5)
	_van.set("speed", 6.0)
	var names: Array = []
	var framed := false
	var clear := false
	var heading := _van.global_basis.z
	var worst_turn := 0.0
	var time := 0.0
	while time < 6.0:
		if bool(_director.get("playing")):
			if names.is_empty():
				names = _director.call("shot_names")
				var shot: Dictionary = (_director.get("_shots") as Array)[0]
				framed = _in_frame(shot["from"], shot["fov"].x, _van.global_position + Vector3.UP)
				clear = _clear((shot["from"] as Transform3D).origin, _van.global_position
					+ Vector3.UP, _van)
			worst_turn = maxf(worst_turn, rad_to_deg(heading.angle_to(_van.global_basis.z)))
		elif not names.is_empty():
			break
		await physics_frame
		time += 1.0 / 60.0
	_check(names == ["the_gate"] and framed and clear and worst_turn < 2.0, ("N5: driven at the "
		+ "opening gate the moment plays (%s), the van in its frame (%s) and clear (%s), its "
		+ "heading held (off %.2f°)") % [names, framed, clear, worst_turn])


func _spin() -> void:
	await _open(STAGE_FOUR)
	_cargo = _app.get("cargo") as Node
	_road = _cargo.get("road") as RefCounted
	physics_frame.connect(_tick)
	var played := await _watch_spin()
	_cargo.call("retry_chase")
	await _frames(5)
	var again := await _watch_spin()
	_check(played[0] == ["the_spin"] and played[1] and played[2] and again[0].is_empty(), ("N6: as "
		+ "the first SUV spins at the gas station the moment plays (%s), the SUV in its frame (%s) "
		+ "and clear (%s); the chase again, not replayed (%s)") % [played[0], played[1], played[2],
		again[0]])


## Driven west from road sample 1258 at 20 m/s until the first SUV is out; what played.
func _watch_spin() -> Array:
	_rail = 1258.0
	_van.set("headlights_on", true)
	var names: Array = []
	var framed := false
	var clear := false
	var lead: Node = (_cargo.get("pursuers") as Array)[0]
	var time := 0.0
	while time < 60.0 and not bool(lead.get("out")):
		_cargo.set("chase_health", 100.0)
		if bool(_director.get("playing")) and names.is_empty():
			names = _director.call("shot_names")
			var shot: Dictionary = (_director.get("_shots") as Array)[0]
			var suv := lead.get("suv") as Node3D
			framed = _in_frame(shot["from"], shot["fov"].x, suv.global_position + Vector3.UP * 0.8)
			clear = _clear((shot["from"] as Transform3D).origin, suv.global_position
				+ Vector3.UP * 0.8, suv)
		await physics_frame
		time += 1.0 / 60.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 4.0)
	_rail = -1.0
	return [names, framed, clear]


## Whether the way from `eye` to `at` is clear of anything solid but `subject`'s own bodies.
func _clear(eye: Vector3, at: Vector3, subject: Node) -> bool:
	var skip: Array[RID] = []
	if subject is CollisionObject3D:
		skip.append((subject as CollisionObject3D).get_rid())
	for body: Node in subject.find_children("*", "CollisionObject3D", true, false):
		skip.append((body as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(eye, at, 1, skip)
	return _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _tick() -> void:
	if _rail < 0.0 or _road == null:
		return
	_rail -= 20.0 / 60.0 / SPACING
	var points: PackedVector3Array = _road.points
	var index := clampi(floori(_rail), 1, points.size() - 3)
	var middle := points[index].lerp(points[index + 1], clampf(_rail - index, 0.0, 1.0))
	var ahead := -(points[index + 1] - points[index]).normalized()
	var basis := Basis.looking_at(ahead, Vector3.UP)
	_van.call("recover", Transform3D(basis, middle + basis.x * LANE + Vector3.UP * 0.1))


func _in_frame(view: Transform3D, fov: float, at: Vector3) -> bool:
	var local := view.affine_inverse() * at
	if local.z >= -0.01:
		return false
	var half := tan(deg_to_rad(fov) / 2.0)
	return absf(local.y / -local.z) < half and absf(local.x / -local.z) < half * 16.0 / 9.0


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The missions' moments checks finish within 500 s")
	_finish()


func _finish() -> void:
	print("MOMENTS MISSIONS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
