extends SceneTree
## Rework Plan H, step 2: the GPS route on the map (C83, the author: "i want gps style guiding the
## user in the map like how we see in google maps", with a GTA VI minimap: a bright route along
## the roads, a pin at its end, the distance in its corner). On the map alone, given a small road
## network (an L of two roads and a branch off the first that leads away):
## R1 with an objective, a route runs from the player along the roads to the objective: it starts
##    by the player, ends by the objective, every point between on a road, never down the branch,
##    about as long as the roads it takes; it is drawn on the map (a "Route" mesh in its world), and
##    its length is shown ("330 m").
## R2 as the player goes, the route starts again from where he is.
## R3 with no objective, no route.

const MissionMap = preload("res://features/ui/driving_hud/mission_map.gd")
const ON_ROAD := 1.0

var _checks: int = 0
var _failures: int = 0
var _map: Control
var _roads: Array[PackedVector3Array] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(holder)
	_map = MissionMap.new()
	holder.add_child(_map)
	await _frames(2)
	_roads = [_line(Vector3(0, 0, 0), Vector3(200, 0, 0)), _line(Vector3(200, 0, 0),
		Vector3(200, 0, 200)), _line(Vector3(100, 0, 0), Vector3(100, 0, -150))]
	if not _map.has_method("route_points"):
		_check(false, "R1: the map draws no route (route_points)")
		_finish()
		return
	_map.call("set_world", _roads, [])
	_map.call("follow", Vector3(20.0, 0.0, 2.0), 0.0, 0.0, false, 0.016)
	_map.call("set_target", Vector3(196.0, 0.0, 150.0))
	await _frames(40)
	var route: PackedVector3Array = _map.call("route_points")
	var off_road := 0
	var branch := false
	for index in range(1, route.size() - 1):
		if _to_road(route[index]) > ON_ROAD:
			off_road += 1
		branch = branch or route[index].z < -1.0
	var start := route[0].distance_to(Vector3(20.0, 0.0, 2.0)) if not route.is_empty() else INF
	var end := route[-1].distance_to(Vector3(196.0, 0.0, 150.0)) if not route.is_empty() else INF
	var length := float(_map.call("route_length"))
	var drawn := _map.find_child("Route", true, false) as MeshInstance3D
	var shown := drawn != null and drawn.visible and drawn.mesh != null
	var said := String(_map.call("route_label"))
	_check(route.size() > 3 and start < 3.0 and end < 6.0 and off_road == 0 and not branch
		and length > 300.0 and length < 360.0 and shown and said == "%d m" % roundi(length),
		("R1: a route of %d points from %.1f m off the player to %.1f m off the objective, %d "
		+ "points off the roads, down the branch %s, %.0f m long; drawn %s, labelled \"%s\"")
		% [route.size(), start, end, off_road, branch, length, shown, said])
	_map.call("follow", Vector3(150.0, 0.0, -2.0), 0.0, 0.0, false, 0.016)
	await _frames(40)
	route = _map.call("route_points")
	var again := route[0].distance_to(Vector3(150.0, 0.0, -2.0)) if not route.is_empty() else INF
	var shorter := float(_map.call("route_length")) < length - 100.0
	_check(again < 3.0 and shorter, ("R2: moved on, the route starts %.1f m off him again and is "
		+ "shorter (%.0f m) %s") % [again, float(_map.call("route_length")), shorter])
	_map.call("set_target", Vector3.INF)
	await _frames(40)
	var gone := (_map.call("route_points") as PackedVector3Array).is_empty() \
		and (drawn == null or not drawn.visible)
	_check(gone, "R3: with no objective, no route (%s)" % gone)
	_finish()


func _line(from: Vector3, to: Vector3) -> PackedVector3Array:
	var points := PackedVector3Array()
	var steps := int(from.distance_to(to) / 10.0)
	for index in range(steps + 1):
		points.append(from.lerp(to, float(index) / steps))
	return points


func _to_road(point: Vector3) -> float:
	var best := INF
	for road in _roads:
		for index in range(road.size() - 1):
			var a := road[index]
			var b := road[index + 1]
			var along := clampf((point - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			best = minf(best, Vector2(point.x, point.z).distance_to(Vector2(a.x, a.z).lerp(
				Vector2(b.x, b.z), along)))
	return best


func _frames(count: int) -> void:
	for frame in range(count):
		await process_frame


func _finish() -> void:
	print("MAP ROUTE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
