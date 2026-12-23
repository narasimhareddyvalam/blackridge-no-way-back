extends SceneTree
## Rework Plan E, Part 2, task 1 (spec §6.1 step 4: "Moment: the camera swings out over the valley,
## showing the road down to the depot."; §6.2 step 17: "Moment: the camera drops low outside the
## dark van as the beams sweep over it."; §7.4).
## V2 Mission 1, the van driven past the viewpoint at 12 m/s without stopping: no moment.
## V1 then stopped at the viewpoint: "the_valley" plays (3 s); at its end the road below in frame
##    and clear (at least 30 of the sampled points under the viewpoint), the camera's way out clear
##    of anything solid; the van stays where it stopped.
## V4 Mission 2's chase, the van stopped on the viewpoint's lay-by with its lights on, a chasing SUV
##    coming down the road: no moment.
## V3 (2026-12-20: GO DARK moved from the viewpoint's lay-by to the forest track at the author's
##    word) the van stopped dark deep in the forest track, an SUV coming up the road past it:
##    "the_dark" then "the_pass" play (the chase's pass, cut under a dip), the van in the first's
##    frame and clear, the SUV in its frame.
## From the final review's fix pass:
## V10 on the way to the viewpoint (stage 1) the objective asks him to stop there (spec §6.1
##     step 4); its title says it since the line under it gives no directions (C88).
## V12 back to the title and Continue at the viewpoint's checkpoint: placed there, no moment (he
##     didn't drive to that stop); driven up and stopped there, the valley's moment plays again
##     (once per load, not once per run of the game).
## V11 lit on the lay-by with the second SUV stopped at its gap behind, seeing him, then dark: no
##     moment while it knows where he is (no beams sweep past).
## V13 (2026-12-20, as V3) dark 10 m along the open lay-by (sample 409, 4 m out) as an SUV comes
##     down: no moment (he isn't hidden; the SUV comes back and finds him, test_chase.gd X5).
## V1's and V3's cameras also stand outside anything solid (the final review: a ray that starts
## inside a body sees no hit).

const STAGE_ONE := "[save]\nversion=2\nmission=\"night_freight\"\n\n[drive]\nstage=1\n"
const STAGE_FOUR := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=4\n"
const VIEWPOINT := Vector3(458.48, 43.6, -114.17)
const VIEWPOINT_HEADING := 0.2966
const SPACING := 2.0
const LAYBY := 404.0
const LAYBY_SIDE := -4.0

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _director: Node
var _road: RefCounted
var _rail := -1.0
var _rail_dir := 1
var _rail_speed := 0.0
var _rail_side := 0.0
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
	_scratch = OS.get_temp_dir().path_join("blackridge-moments-d-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	physics_frame.connect(_tick)
	await _valley()
	await _dark()
	_finish()


func _open(save: String) -> void:
	_rail = -1.0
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
	_road = (_app.get("world") as Node).get("road") as RefCounted
	_app.call("_begin")
	await _frames(10)
	await _until(func() -> bool: return not bool(_director.get("playing")), 30.0)


func _valley() -> void:
	await _open(STAGE_ONE)
	var hud := _app.get_node("DrivingHud") as Node
	var asked := ((hud.get("_objective") as Label).text + " " + (hud.get("_detail") as Label)
		.text).strip_edges()
	_check(asked.to_lower().contains("stop at the viewpoint"), ("V10: on the way to the viewpoint "
		+ "the objective asks him to stop there (%s)") % asked)
	_app.call("_enter_van")
	_van.call("start_engine")
	await _frames(30)
	var points: PackedVector3Array = _road.points
	var at := _nearest(VIEWPOINT)
	_rail_side = 1.6
	_rail_dir = 1 if _nearest(_van.global_position) < at else -1
	_rail_speed = 12.0
	_rail = float(at - _rail_dir * 20)
	var names: Array = []
	var time := 0.0
	while time < 8.0:
		if bool(_director.get("playing")) and names.is_empty():
			names = _director.call("shot_names")
		await physics_frame
		time += 1.0 / 60.0
	_rail = -1.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 4.0)
	_check(not names.has("the_valley"), ("V2: driven past the viewpoint at 12 m/s without "
		+ "stopping, no valley moment (shots %s)") % [names])
	_van.call("recover", Transform3D(Basis(Vector3.UP, VIEWPOINT_HEADING), VIEWPOINT
		+ Vector3.UP * 0.1))
	await _frames(20)
	var stopped_at := _van.global_position
	var played: Array = []
	var shot: Dictionary = {}
	var drift := 0.0
	time = 0.0
	while time < 8.0:
		if bool(_director.get("playing")):
			if played.is_empty():
				played = _director.call("shot_names")
				shot = (_director.get("_shots") as Array)[0]
			drift = maxf(drift, _van.global_position.distance_to(stopped_at))
		elif not played.is_empty():
			break
		await physics_frame
		time += 1.0 / 60.0
	var seen := 0
	var way_out := false
	if not shot.is_empty():
		var view: Transform3D = shot["to"]
		var space := _app.get_world_3d().direct_space_state
		for index in range(0, points.size(), 4):
			var point := points[index] + Vector3.UP * 0.5
			if point.y > VIEWPOINT.y - 12.0 or not _in_frame(view, shot["fov"].y, point):
				continue
			var query := PhysicsRayQueryParameters3D.create(view.origin, point, 1)
			var hit := space.intersect_ray(query)
			if hit.is_empty() or (hit["position"] as Vector3).distance_to(point) < 1.0:
				seen += 1
		var start := (shot["from"] as Transform3D).origin
		way_out = space.intersect_ray(PhysicsRayQueryParameters3D.create(start, view.origin, 1,
			[_van.get_rid()])).is_empty() and not _inside(start) and not _inside(view.origin)
	_check(played == ["the_valley"] and seen >= 30 and way_out and drift < 0.1, ("V1: stopped at "
		+ "the viewpoint the moment plays (%s); at its end %d road points below in frame and "
		+ "clear, its way out clear (%s); the van moved %.2f m") % [played, seen, way_out, drift])
	await _until(func() -> bool: return not bool(_director.get("playing")), 4.0)
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_begin")
	var placed := await _shots_for(4.0)
	_rail_speed = 12.0
	_rail = float(at - _rail_dir * 20)
	await _frames(150)
	_rail = -1.0
	_van.call("recover", Transform3D(Basis(Vector3.UP, VIEWPOINT_HEADING), VIEWPOINT
		+ Vector3.UP * 0.1))
	var again := await _shots_for(6.0)
	_check(not placed.has("the_valley") and again.has("the_valley"), ("V12: back to the title "
		+ "and Continue at the viewpoint: placed there, no moment (%s); driven up and stopped, it "
		+ "plays again (%s)") % [placed, again])


func _dark() -> void:
	await _open(STAGE_FOUR)
	_cargo = _app.get("cargo") as Node
	var lit := await _at_layby(true)
	_check(not (lit[0] as Array).has("the_dark"), ("V4: lights on at the lay-by as an SUV comes "
		+ "down, no moment (shots %s)") % [lit[0]])
	var dark := await _in_track()
	_check(dark[0] == ["the_dark", "the_pass"] and dark[1] and dark[2] and dark[3], ("V3: dark "
		+ "deep in the forest track as an SUV comes past, the pass plays (%s); the van in its "
		+ "first frame (%s) and clear (%s), the SUV in its frame (%s)") % dark)
	await _open(STAGE_FOUR)
	_cargo = _app.get("cargo") as Node
	var plain := await _in_plain_sight()
	_check(not plain.has("the_dark"), ("V11: dark in plain sight of the SUV stopped behind, no "
		+ "moment (shots %s)") % [plain])
	var along := await _at_layby(false, LAYBY + 5.0)
	_check(not (along[0] as Array).has("the_dark"), ("V13: dark 10 m along the open lay-by as an "
		+ "SUV comes down, no moment (shots %s)") % [along[0]])


## The van stopped on the lay-by's outer edge, lights `lit`, the chase's first SUV out and the
## second coming down the road from 80 m back, as test_chase.gd's X5; what played, and how.
func _at_layby(lit: bool, at: float = LAYBY) -> Array:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail_side = LAYBY_SIDE
	_rail_dir = -1
	_rail_speed = 0.0
	_rail = at
	_van.set("headlights_on", lit)
	var chasers := _chasers()
	var lead: Node = chasers[0]
	var tail: Node = chasers[1]
	lead.set("out", true)
	tail.set("_joining", false)
	tail.set("_dir", -1)
	tail.set("distance", (LAYBY + 40.0) * SPACING)
	tail.set("speed", 15.0)
	var names: Array = []
	var van_framed := false
	var van_clear := false
	var suv_framed := false
	var time := 0.0
	while time < 12.0 and is_instance_valid(tail):
		_cargo.set("chase_health", 100.0)
		if bool(_director.get("playing")) and names.is_empty():
			names = _director.call("shot_names")
			var shot: Dictionary = (_director.get("_shots") as Array)[0]
			var view: Transform3D = shot["from"]
			var suv := tail.get("suv") as Node3D
			van_framed = _in_frame(view, shot["fov"].x, _van.global_position + Vector3.UP)
			van_clear = _clear(view.origin, _van.global_position + Vector3.UP, _van) \
				and not _inside(view.origin)
			suv_framed = _in_frame(view, shot["fov"].x, suv.global_position + Vector3.UP * 0.8)
		await physics_frame
		time += 1.0 / 60.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 4.0)
	_rail = -1.0
	return [names, van_framed, van_clear, suv_framed]


## The van stopped dark at the forest track's hideout, nose in; 4.5 s on (the SUVs' memory of it at
## the gate gone) the chase's second SUV comes up the road from 80 m back past the track's mouth,
## the first out; what played, and how.
func _in_track() -> Array:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail = -1.0
	var track := _app.get_node("IndustrialLoop").get("forest_track") as Node3D
	var line: PackedVector3Array = track.get("centre_line")
	var hideout: Vector3 = track.get("hideout")
	var index := 0
	for at in range(line.size()):
		if line[at].distance_to(hideout) < line[index].distance_to(hideout):
			index = at
	var ahead := line[mini(index + 1, line.size() - 1)] - line[maxi(index - 1, 0)]
	ahead.y = 0.0
	_van.call("recover", Transform3D(Basis.looking_at(ahead.normalized(), Vector3.UP), hideout
		+ Vector3.UP * 0.3))
	_van.set("headlights_on", false)
	await _frames(270)
	var chasers := _chasers()
	var tail: Node = chasers[1]
	(chasers[0] as Node).set("out", true)
	tail.set("_joining", false)
	tail.set("_dir", -1)
	tail.set("distance", (int(track.get("MOUTH_SAMPLE")) + 40) * SPACING)
	tail.set("speed", 15.0)
	var names: Array = []
	var van_framed := false
	var van_clear := false
	var suv_framed := false
	var time := 0.0
	while time < 16.0:
		_cargo.set("chase_health", 100.0)
		if bool(_director.get("playing")):
			if names.is_empty():
				names = _director.call("shot_names")
				var camera := _director.get("camera") as Camera3D
				var view := camera.global_transform
				van_framed = _in_frame(view, camera.fov, _van.global_position + Vector3.UP)
				van_clear = _clear(view.origin, _van.global_position + Vector3.UP, _van) \
					and not _inside(view.origin)
			if is_instance_valid(tail) and int(_director.get("shot")) == 0:
				var suv := tail.get("suv") as Node3D
				var camera := _director.get("camera") as Camera3D
				suv_framed = suv_framed or _in_frame(camera.global_transform, camera.fov,
					suv.global_position + Vector3.UP * 0.8)
		await physics_frame
		time += 1.0 / 60.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 6.0)
	return [names, van_framed, van_clear, suv_framed]


## The van stopped lit on the lay-by, the chase's second SUV coming to its gap behind and seeing
## him; his lights off a second after it has stopped there: what played in the 6 s after.
func _in_plain_sight() -> Array:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail_side = LAYBY_SIDE
	_rail_dir = -1
	_rail_speed = 0.0
	_rail = LAYBY
	_van.set("headlights_on", true)
	var chasers := _chasers()
	var lead: Node = chasers[0]
	var tail: Node = chasers[1]
	lead.set("out", true)
	tail.set("_joining", false)
	tail.set("_dir", -1)
	tail.set("distance", (LAYBY + 24.0) * SPACING)
	tail.set("speed", 10.0)
	var time := 0.0
	while time < 12.0 and not (bool(tail.call("sees")) and absf(float(tail.get("speed"))) < 0.5):
		_cargo.set("chase_health", 100.0)
		await physics_frame
		time += 1.0 / 60.0
	await _frames(60)
	_van.set("headlights_on", false)
	var names: Array = []
	time = 0.0
	while time < 6.0:
		_cargo.set("chase_health", 100.0)
		if bool(_director.get("playing")) and names.is_empty():
			names = _director.call("shot_names")
		await physics_frame
		time += 1.0 / 60.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 4.0)
	_rail = -1.0
	return names


## The names of every shot the director plays in the next `seconds`.
func _shots_for(seconds: float) -> Array:
	var names: Array = []
	var time := 0.0
	while time < seconds:
		if bool(_director.get("playing")):
			for name: Variant in _director.call("shot_names"):
				if not names.has(name):
					names.append(name)
		await physics_frame
		time += 1.0 / 60.0
	return names


func _chasers() -> Array:
	var found: Array = []
	for chaser in _cargo.get("pursuers"):
		if is_instance_valid(chaser) and not (chaser as Node).is_queued_for_deletion():
			found.append(chaser)
	return found


func _tick() -> void:
	if _rail < 0.0 or _road == null:
		return
	_rail += _rail_dir * _rail_speed / 60.0 / SPACING
	_van.call("recover", _road_transform(_rail, _rail_dir, _rail_side))
	_van.set("speed", _rail_speed)


func _road_transform(at: float, dir: int, side: float) -> Transform3D:
	var points: PackedVector3Array = _road.points
	var index := clampi(floori(at), 1, points.size() - 3)
	var middle := points[index].lerp(points[index + 1], clampf(at - index, 0.0, 1.0))
	var ahead := (points[index + 1] - points[index]).normalized() * dir
	var basis := Basis.looking_at(ahead, Vector3.UP)
	return Transform3D(basis, middle + basis.x * side + Vector3.UP * 0.1)


func _nearest(at: Vector3) -> int:
	var points: PackedVector3Array = _road.points
	var best := 0
	for index in range(points.size()):
		if points[index].distance_squared_to(at) < points[best].distance_squared_to(at):
			best = index
	return best


## Whether the way from `eye` to `at` is clear of anything solid but `subject`'s own bodies.
func _clear(eye: Vector3, at: Vector3, subject: Node) -> bool:
	var skip: Array[RID] = []
	if subject is CollisionObject3D:
		skip.append((subject as CollisionObject3D).get_rid())
	for body: Node in subject.find_children("*", "CollisionObject3D", true, false):
		skip.append((body as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(eye, at, 1, skip)
	return _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Whether `at` lies inside anything solid (a ray that starts inside a body sees no hit).
func _inside(at: Vector3) -> bool:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = at
	return not _app.get_world_3d().direct_space_state.intersect_point(query, 1).is_empty()


func _in_frame(view: Transform3D, fov: float, at: Vector3) -> bool:
	var local := view.affine_inverse() * at
	if local.z >= -0.01:
		return false
	var half := tan(deg_to_rad(fov) / 2.0)
	return absf(local.y / -local.z) < half and absf(local.x / -local.z) < half * 16.0 / 9.0


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The dark's and the valley's moment checks finish within 500 s")
	_finish()


func _finish() -> void:
	print("MOMENTS DARK RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
