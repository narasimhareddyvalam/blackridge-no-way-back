extends SceneTree
## Rework Plan E, Part 5 (spec §9.1: "Hold B while driving: a cinematic camera that cuts between
## roadside, low and high angles every few seconds. Let go to get your view back."), by real key
## presses at the wheel:
## D1 driving the town's straight at about 12 m/s, B held 0.6 s shows the drive camera; let go and
##    the camera behind the van is back, still third person; in first person, the cockpit back.
## D2 held 14 s along the straight, it cuts at least three times through all three angles
##    (roadside, low, high), no shot between the first and the last shorter than 2 s.
## D3 held from a standstill, the van still drives: W takes it past 3 m/s under the drive camera.
## D4 every frame of the holds along the straight, down the hill through the forest, backed onto
##    bay 9 under its shelter and stopped facing the depot's front, the camera is inside nothing
##    solid, not under the hillside, not inside the van, and has a clear line to the van's middle
##    and from it (the depot's walls are one-way trimesh: a line out from inside them meets
##    nothing, the final review's finding 1).
## D5 on foot, and in the van during a cutscene, holding B shows no drive camera; back at the wheel
##    with nothing playing, a hold shows it.
## D6 a moment starting mid-hold takes the camera; when it ends play's own camera is back though B
##    is still held, and letting go then changes nothing.
## D7 getting out while holding B ends the drive camera with the boarding: Ethan's camera current.
## D8 while Mission 1's man is out and not yet struck, holding B shows no drive camera (the glare
##    and the man stepping out too late stay in the player's own view, spec §9.1); once he is
##    struck it shows.
## D9 the holds in the forest, at the dock and facing the depot cut every few seconds too: no shot
##    between the first and the last shorter than 2 s (the final review's finding 2).

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Pedestrian = preload("res://features/characters/pedestrian/pedestrian.gd")
const STRAIGHT := 1150
const FOREST := 940
const STOP_AT := 1200
const LANE := 1.0
const PACE := 12.0
const DOCKED := Vector3(-47.75, 0.1, 23.16)
## Stopped 9.5 m short of the depot's front (its box from x -53.5 to -4.5, z 112.5 to 125.5),
## facing it: a roadside spot 12 m ahead and 5.5 m to a side falls 2.5 m inside it.
const FACING_DEPOT := Transform3D(Basis(Vector3.UP, PI), Vector3(-29.0, 0.1, 103.0))
const BODY := AABB(Vector3(-1.1, 0.0, -2.65), Vector3(2.2, 2.45, 5.8))
const MIDDLE := 1.2
const ANGLES: Array[String] = ["roadside", "low", "high"]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _presentation: Node3D
var _road: RefCounted
var _keeper: RefCounted
var _pace := 0.0
var _watching := false
var _angles: Array[String] = []
var _faults: Array[String] = []
var _fault_count := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-drive-camera-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_presentation = _van.get_node("VanPresentation")
	await process_frame
	_app.call("_resume")
	await _ticks(5)
	_road = _app.get_node("IndustrialLoop").get("road")
	_place(STRAIGHT)
	await _ticks(30)
	await _check_standstill()
	await _check_at_speed()
	var straight := await _watched_hold(14.0)
	_check_cuts(straight)
	_place(FOREST)
	_pace = 10.0
	await _ticks(240)
	var forest := await _watched_hold(14.0)
	_keeper = null
	_release_controls()
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), DOCKED))
	await _ticks(40)
	var dock := await _watched_hold(6.0)
	_van.call("recover", FACING_DEPOT)
	await _ticks(40)
	var depot := await _watched_hold(9.0)
	_check(_fault_count == 0 and straight.size() > 0 and forest.size() > 0 and depot.size() > 0,
		("D4: every frame of the drive camera clear (%d frames along the straight, %d in the "
		+ "forest, %d at the dock, %d facing the depot; %d faults: %s)") % [straight.size(),
		forest.size(), dock.size(), depot.size(), _fault_count, _faults])
	_check_short_shots({"forest": forest, "dock": dock, "depot": depot})
	_place(STOP_AT)
	_keeper = null
	_release_controls()
	await _ticks(30)
	await _check_mission_one()
	await _check_moment()
	await _check_getting_out()
	await _check_foot_and_cutscene()
	_finish()


func _drive_camera() -> Camera3D:
	return _app.get("drive_camera") as Camera3D


func _angle() -> String:
	var camera := _drive_camera()
	return "" if camera == null else String(camera.get("angle"))


func _showing() -> bool:
	return _drive_camera() != null and root.get_camera_3d() == _drive_camera()


func _cockpit() -> Camera3D:
	return _van.call("get_cockpit_camera") as Camera3D


func _chase() -> Camera3D:
	return _presentation.get("chase_camera") as Camera3D


func _place(index: int) -> void:
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", index))
	_van.call("recover", Transform3D(basis, points[index] + basis.x * LANE + Vector3.UP * 0.1))
	_keeper = LaneKeeper.new(_road, index)


func _check_standstill() -> void:
	_pace = 0.0
	await _hold(0.6)
	var shown := _showing()
	_pace = 4.0
	await _ticks(150)
	var speed := float(_van.get("speed"))
	var still := _showing()
	await _let_go()
	_check(shown and still and speed > 3.0, ("D3: held from a standstill the drive camera shows "
		+ "(%s) and W still drives the van under it: %.1f m/s (still shown: %s)") % [shown, speed,
		still])


func _check_at_speed() -> void:
	_pace = PACE
	var waited := 0
	while float(_van.get("speed")) < PACE - 0.5 and waited < 900:
		await _ticks(1)
		waited += 1
	var speed := float(_van.get("speed"))
	await _hold(0.6)
	var shown := _showing()
	await _let_go()
	var back: bool = root.get_camera_3d() == _chase() and _app.get("view_mode") == "third"
	await _tap()
	await _hold(0.6)
	var shown_first := _showing()
	await _let_go()
	var cockpit: bool = root.get_camera_3d() == _cockpit() and _app.get("view_mode") == "first"
	await _tap()
	_check(speed > 10.0 and shown and back and shown_first and cockpit
		and _app.get("view_mode") == "third", ("D1: at %.1f m/s a 0.6 s hold of B shows the drive "
		+ "camera (%s) and letting go gives the camera behind the van back (%s); in first person "
		+ "the same (%s), the cockpit back (%s)") % [speed, shown, back, shown_first, cockpit])


## Holds B for `seconds` with every frame of the drive camera checked; its angle each frame.
func _watched_hold(seconds: float) -> Array[String]:
	_angles.clear()
	_watching = true
	await _hold(seconds)
	_watching = false
	await _let_go()
	return _angles.duplicate()


## Each shot's length in frames, in order.
func _shots(frames: Array[String]) -> Array[int]:
	var shots: Array[int] = []
	for index in range(frames.size()):
		if index == 0 or frames[index] != frames[index - 1]:
			shots.append(0)
		shots[shots.size() - 1] += 1
	return shots


func _check_cuts(frames: Array[String]) -> void:
	var shots := _shots(frames)
	var seen := {}
	for angle in frames:
		seen[angle] = true
	var middle := shots.slice(1, shots.size() - 1)
	var shortest: int = middle.min() if not middle.is_empty() else 0
	var all := ANGLES.all(func(name: String) -> bool: return seen.has(name))
	_check(shots.size() >= 4 and all and shortest >= 120, ("D2: over a 14 s hold it cuts %d times "
		+ "through %s, the shortest shot between the first and the last %.2f s") % [
		maxi(shots.size() - 1, 0), seen.keys(), shortest / 60.0])


func _check_short_shots(holds: Dictionary) -> void:
	var short := false
	var lists: Array[String] = []
	for place: String in holds:
		var shots := _shots(holds[place])
		var middle := shots.slice(1, shots.size() - 1)
		short = short or middle.any(func(frames: int) -> bool: return frames < 120)
		lists.append("%s %s" % [place, shots.map(func(frames: int) -> String:
			return "%.2f" % (frames / 60.0))])
	_check(not short, ("D9: no shot between a hold's first and last shorter than 2 s (seconds: "
		+ "%s)") % ["; ".join(lists)])


func _check_mission_one() -> void:
	var route: Node = _app.get_node("DrivingTrial")
	var man := Pedestrian.new()
	route.set("pedestrian", man)
	await _hold(0.6)
	var hidden := not _showing()
	await _let_go()
	man.set("hit", true)
	await _hold(0.6)
	var shown := _showing()
	await _let_go()
	route.set("pedestrian", null)
	man.free()
	_check(_app.get("_mission") == route and hidden and shown, ("D8: in Mission 1 (%s), while the "
		+ "man is out a hold shows no drive camera (%s); once he is struck it does (%s)") % [
		_app.get("_mission") == route, hidden, shown])


func _check_moment() -> void:
	var cutscene: Node = _app.get("cutscene")
	await _hold(0.6)
	var shown := _showing()
	_app.call("play_moment", _probe_shot())
	await _ticks(5)
	var taken: bool = root.get_camera_3d() == cutscene.get("camera")
	var waited := 0
	while bool(cutscene.get("playing")) and waited < 600:
		await physics_frame
		waited += 1
	await _ticks(10)
	var back := root.get_camera_3d() == _chase()
	await _let_go()
	_check(shown and taken and back and root.get_camera_3d() == _chase()
		and _app.get("view_mode") == "third", ("D6: a moment mid-hold takes the camera (shown "
		+ "before: %s, taken: %s); when it ends, B still held, the camera behind the van is back "
		+ "(%s) and letting go leaves it") % [shown, taken, back])


func _check_getting_out() -> void:
	await _hold(0.6)
	var shown := _showing()
	await _press("interact")
	var waited := 0
	while (_van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await _ticks(10)
	var own: Camera3D = _driver.call("get_camera")
	var out: bool = not _van.occupied and root.get_camera_3d() == own and _angle().is_empty()
	await _let_go()
	_check(shown and out and root.get_camera_3d() == own, ("D7: getting out while holding B "
		+ "(shown before: %s) ends the drive camera with the boarding, Ethan's camera current "
		+ "(%s)") % [shown, out])


func _check_foot_and_cutscene() -> void:
	var own: Camera3D = _driver.call("get_camera")
	var foot_view: String = _driver.get("view")
	await _hold(0.6)
	var on_foot := root.get_camera_3d() == own
	await _let_go()
	on_foot = on_foot and root.get_camera_3d() == own and _driver.get("view") == foot_view
	await _press("interact")
	var waited := 0
	while (not _van.occupied or bool(_app.get("_boarding"))) and waited < 900:
		await physics_frame
		waited += 1
	await _ticks(10)
	var cutscene: Node = _app.get("cutscene")
	cutscene.call("play", [_probe_shot()], _app.get("hud"), _driver, _van.call("get_camera"))
	await _ticks(10)
	await _hold(0.6)
	var during: bool = root.get_camera_3d() == cutscene.get("camera")
	await _let_go()
	waited = 0
	while bool(cutscene.get("playing")) and waited < 600:
		await physics_frame
		waited += 1
	await _ticks(5)
	var after := root.get_camera_3d() == _chase()
	await _hold(0.6)
	var shown := _showing()
	await _let_go()
	_check(on_foot and during and after and shown, ("D5: on foot a hold keeps Ethan's own camera "
		+ "(%s); during a cutscene the cutscene's (%s), which hands back the camera behind the "
		+ "van (%s); then at the wheel a hold shows the drive camera (%s)") % [on_foot, during,
		after, shown])


func _probe_shot() -> Dictionary:
	var at := _van.global_transform * Transform3D(Basis.IDENTITY, Vector3(4.0, 2.0, -6.0))
	var view := Transform3D(Basis.looking_at(_van.global_position - at.origin, Vector3.UP),
		at.origin)
	return {"name": "probe", "seconds": 1.5, "fov": Vector2(50.0, 50.0), "from": view, "to": view}


## What is wrong with the camera standing at `at`, or nothing.
func _fault(at: Vector3) -> String:
	var space := _app.get_world_3d().direct_space_state
	var point := PhysicsPointQueryParameters3D.new()
	point.position = at
	point.collision_mask = 3
	var inside := space.intersect_point(point, 1)
	if not inside.is_empty():
		return "inside %s at %s" % [(inside[0]["collider"] as Node).name, at.round()]
	var over := space.intersect_ray(PhysicsRayQueryParameters3D.create(at,
		at + Vector3.UP * 80.0, 3))
	if not over.is_empty() and (over["collider"] as Node).name == "HillCollision":
		return "under the hillside at %s" % [at.round()]
	if BODY.has_point(_van.to_local(at)):
		return "inside the van at %s" % [_van.to_local(at)]
	var middle := _van.global_position + Vector3.UP * MIDDLE
	for line: Array in [[at, middle, "to"], [middle, at, "from"]]:
		var met := space.intersect_ray(PhysicsRayQueryParameters3D.create(line[0], line[1], 3,
			_own_bodies()))
		if not met.is_empty():
			return "the line %s the van meets %s at %s" % [line[2],
				(met["collider"] as Node).name, at.round()]
	return ""


func _own_bodies() -> Array[RID]:
	var bodies: Array[RID] = [_van.get_rid()]
	for body in _van.find_children("*", "CollisionObject3D", true, false):
		bodies.append((body as CollisionObject3D).get_rid())
	return bodies


func _watch() -> void:
	if not _watching or not _showing():
		return
	_angles.append(_angle())
	var fault := _fault(_drive_camera().global_position)
	if fault.is_empty():
		return
	_fault_count += 1
	if _faults.size() < 6:
		_faults.append("%s: %s" % [_angle(), fault])


func _drive() -> void:
	if _keeper == null:
		return
	_keeper.call("steer", _van, LANE)
	var speed := float(_van.get("speed"))
	if _pace > 0.0 and speed < _pace:
		Input.action_release("brake")
		Input.action_press("accelerate")
	elif _pace > 0.0:
		Input.action_release("accelerate")
	else:
		Input.action_release("accelerate")
		Input.action_press("brake")


func _release_controls() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right"]:
		Input.action_release(action)


func _b(pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = "switch_view"
	event.pressed = pressed
	Input.parse_input_event(event)


func _hold(seconds: float) -> void:
	_b(true)
	await process_frame
	await _ticks(int(seconds * 60.0))


func _let_go() -> void:
	_b(false)
	await _ticks(3)


func _tap() -> void:
	_b(true)
	await process_frame
	await _let_go()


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
		_drive()
		_watch()


func _timeout() -> void:
	_check(false, "The drive camera's checks finish within 400 s")
	_finish()


func _finish() -> void:
	_release_controls()
	print("DRIVE CAMERA RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
