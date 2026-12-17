extends SceneTree
## Rework Plan C, Part 3b, task 1 (spec §6.4 step 11: "Adrian's SUV comes after you across the
## airfield"): the trail follower, which drives a scripted SUV on the van's own path, off the
## roads. The app's world loaded; the van held and set each frame along a rail, the follower set
## behind it:
## F1 after 10 s at 8 m/s along a curve across the apron (south of the hangar, then up its east
##    side) it follows the van's own path (within 1.5 m of it), the gap ± 3 m behind, its wheels on
##    the ground (within 0.15 m of the ground under it).
## F2 the van stopped, it stops 3.5 m or more short of it bumper to bumper (the plan's 4 m); the van
##    backing towards it at its own reverse speed (5 m/s), it backs off, never within 3 m.
## F3 stop_at(place) takes it to place (within 0.5 m and 10°), then `stopped`.
## F4 the van starting by the plane facing north and turning back west, round the hangar's west
##    side and east to the service gate (the final review's "west_gate"): the SUV is moving within
##    5 s, is within 40 m of the van from 12 s on, and never drives into the hangar.
## F5 the final review's "reverse_past" and "turn_back", on the curve across the apron: the van,
##    stopped 12 m ahead, backs at 5 m/s edging 2.5 m to the side past the SUV to 8 m beyond it;
##    then (a new SUV behind it) turns round and drives back past it 3 m to the side to 10 m beyond
##    it: the SUV's own move (place and heading) never takes its body nearer the van's while the
##    two are under 2 m apart.

const FOLLOWER := "res://features/vehicles/scripted_suv/trail_follower.gd"
const ScriptedSuv = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const PATH: Array[Vector3] = [Vector3(912.0, 0.0, -172.0), Vector3(930.0, 0.0, -150.0),
	Vector3(950.0, 0.0, -138.0), Vector3(975.0, 0.0, -134.0), Vector3(992.0, 0.0, -122.0),
	Vector3(1000.0, 0.0, -104.0), Vector3(998.0, 0.0, -88.0)]
const WEST: Array[Vector3] = [Vector3(960.0, 0.0, -140.0), Vector3(959.5, 0.0, -143.0),
	Vector3(956.0, 0.0, -146.0), Vector3(950.0, 0.0, -147.0), Vector3(943.0, 0.0, -145.0),
	Vector3(938.0, 0.0, -138.0), Vector3(936.0, 0.0, -128.0), Vector3(936.0, 0.0, -110.0),
	Vector3(938.0, 0.0, -96.0), Vector3(950.0, 0.0, -90.0), Vector3(970.0, 0.0, -89.0),
	Vector3(990.0, 0.0, -88.0)]
const HANGAR := Rect2(943.0, -126.0, 34.0, 28.0)
const GAP := 12.0
const VAN_FRONT := 2.52
const VAN_REAR := 3.01
const VAN_HALF_WIDTH := 1.0
const SUV_HALF := Vector2(1.02, 2.85)

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _rail := -1.0
var _rail_speed := 0.0
var _facing_back := false
var _side := 0.0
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
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	if not ResourceLoader.exists(FOLLOWER):
		for label in ["F1", "F2", "F3", "F4", "F5"]:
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
	physics_frame.connect(_tick)
	await _follow_and_stop()
	await _west()
	await _beside()
	_finish()


func _follow_and_stop() -> void:
	_lay_path(PATH)
	_rail = 16.0
	_rail_speed = 0.0
	await _frames(3)
	var pair := _pair(_at(0.0))
	var suv: Node3D = pair[0]
	var follower: Node = pair[1]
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
	_rail_speed = -5.0
	var backing := INF
	time = 0.0
	while time < 3.0:
		backing = minf(backing, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_rail_speed = 0.0
	_check(least >= 3.5 and backing >= 3.0, ("F2: the van stopped, at least %.1f m bumper to "
		+ "bumper (3.5); backing towards it at 5 m/s, at least %.1f m (3.0)") % [least, backing])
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
	_free(pair)


func _west() -> void:
	_lay_path(WEST)
	_rail = 0.0
	_rail_speed = 0.0
	_van.call("recover", Transform3D(Basis.IDENTITY, WEST[0] + Vector3.UP * 0.1))
	await _frames(3)
	var start := Vector3(930.0, 0.0, -138.0)
	start.y = _ground(start, null)
	var pair := _pair(Transform3D(Basis(Vector3.UP, -PI / 2.0), start + Vector3.UP * 0.1))
	var suv: Node3D = pair[0]
	_rail_speed = 7.0
	var moving_at := INF
	var far := 0.0
	var in_hangar := false
	var time := 0.0
	while _rail < _cumulative[-1] - 0.1 and time < 40.0:
		if moving_at == INF and _flat(suv.global_position, start) >= 3.0:
			moving_at = time
		if time >= 12.0:
			far = maxf(far, _flat(suv.global_position, _van.global_position))
		in_hangar = in_hangar or HANGAR.has_point(Vector2(suv.global_position.x,
			suv.global_position.z))
		await physics_frame
		time += 1.0 / 60.0
	_rail_speed = 0.0
	_check(moving_at <= 5.0 and far <= 40.0 and not in_hangar, ("F4: the van turning back west "
		+ "round the hangar: the SUV moving after %.1f s (5), within %.1f m of the van from 12 s "
		+ "(40), into the hangar %s") % [moving_at, far, in_hangar])
	_free(pair)


func _beside() -> void:
	var past := await _passing(false)
	var back := await _passing(true)
	_check(past == 0 and back == 0, ("F5: the SUV's own move closed on a van under 2 m away: "
		+ "backing past it, %d ticks; turning back past it, %d ticks") % [past, back])


## The van 12 m ahead on the apron curve, stopped, then backing past the SUV edging 2.5 m aside
## (or, `turned`, turned round and driving back past it 3 m aside): the ticks on which the SUV's
## own move took its body nearer the van's while they were under 2 m apart.
func _passing(turned: bool) -> int:
	_lay_path(PATH)
	_side = 0.0
	_facing_back = false
	_rail = 16.0
	_rail_speed = 0.0
	await _frames(3)
	var pair := _pair(_at(0.0))
	var suv: Node3D = pair[0]
	_rail_speed = 8.0
	await _seconds(10.0)
	_rail_speed = 0.0
	await _seconds(3.0)
	var beyond := _along(suv.global_position) - (10.0 if turned else 8.0) - 6.0
	_facing_back = turned
	_rail_speed = -6.0 if turned else -5.0
	var count := 0
	var was := Transform3D(suv.global_basis, suv.global_position)
	var time := 0.0
	while time < 14.0:
		_side = move_toward(_side, 3.0 if turned else 2.5, 0.05)
		if _rail <= beyond:
			_rail_speed = 0.0
		await physics_frame
		time += 1.0 / 60.0
		var now := Transform3D(suv.global_basis, suv.global_position)
		var gap_now := _gap(now)
		if gap_now < 2.0 and gap_now < _gap(was) - 0.0005:
			count += 1
		was = now
	_rail_speed = 0.0
	_side = 0.0
	_facing_back = false
	_free(pair)
	return count


## The gap between an SUV's body at `at` and the van's (m), 0 where they overlap.
func _gap(at: Transform3D) -> float:
	var own := _corners(at.origin, -at.basis.z, SUV_HALF.y, SUV_HALF.y, SUV_HALF.x)
	var van := _corners(_van.global_position, -_van.global_basis.z, VAN_FRONT, VAN_REAR,
		VAN_HALF_WIDTH)
	if _overlap(own, van):
		return 0.0
	var least := INF
	for pair in [[own, van], [van, own]]:
		for point: Vector2 in pair[0]:
			for index in range(4):
				var a: Vector2 = pair[1][index]
				var b: Vector2 = pair[1][(index + 1) % 4]
				var share := clampf((point - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
				least = minf(least, point.distance_to(a.lerp(b, share)))
	return least


func _corners(at: Vector3, ahead: Vector3, front: float, rear: float,
		half_width: float) -> PackedVector2Array:
	var f := Vector2(ahead.x, ahead.z).normalized()
	var r := Vector2(-f.y, f.x)
	var c := Vector2(at.x, at.z)
	return PackedVector2Array([c + f * front + r * half_width, c + f * front - r * half_width,
		c - f * rear - r * half_width, c - f * rear + r * half_width])


func _overlap(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for shape in [a, b]:
		for index in range(4):
			var edge: Vector2 = shape[(index + 1) % 4] - shape[index]
			var axis := Vector2(-edge.y, edge.x)
			var a_min := INF
			var a_max := -INF
			var b_min := INF
			var b_max := -INF
			for point in a:
				a_min = minf(a_min, point.dot(axis))
				a_max = maxf(a_max, point.dot(axis))
			for point in b:
				b_min = minf(b_min, point.dot(axis))
				b_max = maxf(b_max, point.dot(axis))
			if a_max < b_min or b_max < a_min:
				return false
	return true


func _pair(at: Transform3D) -> Array:
	var suv := ScriptedSuv.new()
	suv.name = "AdriansSuv"
	_app.add_child(suv)
	suv.call("set_lights", true)
	suv.call("place", at)
	var follower := (load(FOLLOWER) as GDScript).new() as Node
	_app.add_child(follower)
	follower.call("setup", suv, _van, GAP)
	return [suv, follower]


func _free(pair: Array) -> void:
	for node: Node in pair:
		node.get_parent().remove_child(node)
		node.queue_free()


func _lay_path(points: Array[Vector3]) -> void:
	_path.clear()
	_cumulative.clear()
	var total := 0.0
	for index in range(points.size()):
		var at := points[index]
		at.y = _ground(at, null)
		if index > 0:
			total += Vector2(at.x - _path[-1].x, at.z - _path[-1].z).length()
		_path.append(at)
		_cumulative.append(total)


## The place `along` metres down the path, `_side` metres to its right, facing its way (or back
## along it, `_facing_back`).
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
	var basis := Basis.looking_at(ahead, Vector3.UP)
	at += basis.x * _side
	at.y = _ground(at, null)
	if _facing_back:
		basis = basis.rotated(Vector3.UP, PI)
	return Transform3D(basis, at + Vector3.UP * 0.1)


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


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _ground(at: Vector3, skip: Node3D) -> float:
	var excluded: Array[RID] = [_van.get_rid()]
	if skip != null:
		excluded.append((skip as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, excluded)
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _tick() -> void:
	if _rail < 0.0 or _path.is_empty():
		return
	_rail = clampf(_rail + _rail_speed / 60.0, 0.0, _cumulative[-1])
	_van.call("recover", _at(_rail))


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _seconds(seconds: float) -> void:
	await _until(func() -> bool: return false, seconds)


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The trail follower's checks finish within 400 s")
	_finish()


func _finish() -> void:
	print("TRAIL FOLLOWER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
