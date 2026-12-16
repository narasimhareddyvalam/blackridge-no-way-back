extends SceneTree
## Rework Plan C, Part 3b, task 1 (spec §6.4 step 11: "Adrian's SUV comes after you across the
## airfield"): the trail follower, which drives a scripted SUV on the van's own path, off the
## roads. The app's world loaded; the van held and set each frame along a curve across the
## airfield's apron (south of the hangar, then up its east side), the follower set behind it:
## F1 after 10 s at 8 m/s it follows the van's own path (within 1.5 m of it), the gap ± 3 m behind,
##    its wheels on the ground (within 0.15 m of the ground under it).
## F2 the van stopped, it stops 1 m or more short of it bumper to bumper; the van backing towards
##    it, it backs off or waits, never within 1 m.
## F3 stop_at(place) takes it to place (within 0.5 m and 10°), then `stopped`.

const FOLLOWER := "res://features/vehicles/scripted_suv/trail_follower.gd"
const ScriptedSuv = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const PATH: Array[Vector3] = [Vector3(912.0, 0.0, -172.0), Vector3(930.0, 0.0, -150.0),
	Vector3(950.0, 0.0, -138.0), Vector3(975.0, 0.0, -134.0), Vector3(992.0, 0.0, -122.0),
	Vector3(1000.0, 0.0, -104.0), Vector3(998.0, 0.0, -88.0)]
const GAP := 12.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _rail := -1.0
var _rail_speed := 0.0
var _cumulative: Array[float] = []
var _path: Array[Vector3] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	if not ResourceLoader.exists(FOLLOWER):
		for label in ["F1", "F2", "F3"]:
			_check(false, "%s: there is no trail follower (%s)" % [label, FOLLOWER])
		_finish()
		return
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-trail-%d.cfg" % OS.get_process_id())
	root.add_child(_app)
	await process_frame
	_app.call("_resume")
	await physics_frame
	_van = _app.get_node("FreightVan")
	_van.set("held", true)
	_lay_path()
	physics_frame.connect(_tick)
	_rail = 16.0
	_rail_speed = 0.0
	await _frames(3)
	var suv := ScriptedSuv.new()
	suv.name = "AdriansSuv"
	_app.add_child(suv)
	suv.call("set_lights", true)
	suv.call("place", _at(0.0))
	var follower := (load(FOLLOWER) as GDScript).new() as Node
	_app.add_child(follower)
	follower.call("setup", suv, _van, GAP)
	_rail_speed = 8.0
	var worst_off := 0.0
	var worst_ground := 0.0
	var time := 0.0
	while time < 10.0:
		if time > 3.0:
			worst_off = maxf(worst_off, _off_path(suv.global_position))
			worst_ground = maxf(worst_ground, absf(suv.global_position.y
				- _ground(suv.global_position, suv)))
		await physics_frame
		time += 1.0 / 60.0
	var gap := _rail - _along(suv.global_position)
	_check(worst_off <= 1.5 and absf(gap - GAP) <= 3.0 and worst_ground <= 0.15, ("F1: on the "
		+ "van's path (at most %.2f m off it), %.1f m behind (gap %.0f ± 3), wheels on the "
		+ "ground (%.2f m)") % [worst_off, gap, GAP, worst_ground])
	_rail_speed = 0.0
	var least := INF
	time = 0.0
	while time < 4.0:
		least = minf(least, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_rail_speed = -3.0
	var backing := INF
	time = 0.0
	while time < 3.0:
		backing = minf(backing, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_rail_speed = 0.0
	_check(least >= 1.0 and backing >= 1.0, ("F2: the van stopped, at least %.1f m bumper to "
		+ "bumper; backing towards it, at least %.1f m") % [least, backing])
	var place := Transform3D(Basis(Vector3.UP, 0.6), suv.global_position + Vector3(6.0, 0.0,
		-4.0))
	place.origin.y = _ground(place.origin, suv)
	follower.call("stop_at", place)
	await _until(func() -> bool: return bool(follower.get("stopped")), 12.0)
	var there := suv.global_position.distance_to(place.origin)
	var turned := rad_to_deg(absf(wrapf(suv.global_rotation.y - 0.6, -PI, PI)))
	_check(bool(follower.get("stopped")) and there <= 0.5 and turned <= 10.0, ("F3: stop_at: "
		+ "stopped (%s) %.2f m from its place, %.1f° off") % [follower.get("stopped"), there,
		turned])
	_finish()


func _lay_path() -> void:
	_path.clear()
	_cumulative.clear()
	var total := 0.0
	for index in range(PATH.size()):
		var at := PATH[index]
		at.y = _ground(at, null)
		if index > 0:
			total += Vector2(at.x - _path[-1].x, at.z - _path[-1].z).length()
		_path.append(at)
		_cumulative.append(total)


## The place `along` metres down the path, facing its way.
func _at(along: float) -> Transform3D:
	var index := 1
	while index < _path.size() - 1 and _cumulative[index] < along:
		index += 1
	var span := maxf(_cumulative[index] - _cumulative[index - 1], 0.001)
	var share := clampf((along - _cumulative[index - 1]) / span, 0.0, 1.0)
	var at := _path[index - 1].lerp(_path[index], share)
	at.y = _ground(at, null)
	var ahead := Vector3(_path[index].x - _path[index - 1].x, 0.0, _path[index].z
		- _path[index - 1].z).normalized()
	return Transform3D(Basis.looking_at(ahead, Vector3.UP), at + Vector3.UP * 0.1)


func _along(at: Vector3) -> float:
	var best := INF
	var found := 0.0
	for index in range(1, _path.size()):
		var a := Vector2(_path[index - 1].x, _path[index - 1].z)
		var b := Vector2(_path[index].x, _path[index].z)
		var p := Vector2(at.x, at.z)
		var share := clampf((p - a).dot(b - a) / maxf((b - a).length_squared(), 0.001), 0.0, 1.0)
		var near := a.lerp(b, share)
		if p.distance_to(near) < best:
			best = p.distance_to(near)
			found = _cumulative[index - 1] + share * (b - a).length()
	return found


func _off_path(at: Vector3) -> float:
	var along := _along(at)
	var on := _at(along).origin
	return Vector2(at.x - on.x, at.z - on.z).length()


func _bumper(suv: Node3D) -> float:
	return suv.global_position.distance_to(_van.global_position) - 2.85 - 3.01


func _ground(at: Vector3, skip: Node3D) -> float:
	var excluded: Array[RID] = [_van.get_rid()]
	if skip != null:
		excluded.append((skip as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, excluded)
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _tick() -> void:
	if _rail < 0.0:
		return
	_rail = clampf(_rail + _rail_speed / 60.0, 0.0, _cumulative[-1])
	_van.call("recover", _at(_rail))


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The trail follower's checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("TRAIL FOLLOWER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
