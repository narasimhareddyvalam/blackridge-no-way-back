extends SceneTree
## No tree on a road the van drives (the author, 2026-12-19: "make sure there are no trees on the
## road where van is suppose to be driven"). The roads are the mission map's (`industrial_loop.gd`'s
## `map_roads`, the roads its GPS route follows): the loop road at its own widths; the drives to
## the transfer shed's, the container yard's and the compound's gates; and the harbour flats' east
## road, coastal road, waterfront access, back lane and freight track.
## T1 no standing tree's trunk stands on a road's asphalt: the forest's trunks as it makes them
##    solid (every tree in the playable area), its species trees and its saplings as it records
##    them, each by its trunk's radius (TRUNK where none is given, SAPLING for a sapling). (The harbour bluff's trees stand 10 m or more
##    off the flats' roads by `harbour_flats.gd`'s own rule.)
## T2 no stump, fallen trunk or pile of dry branches lies on it: the forest floor's as it records
##    them (a stump by STUMP round its middle, a trunk or a pile by its whole footprint) and the
##    hill road's three piles on the verge (`ghat_dressing.gd`). Read from records
##    because a headless run keeps no multimesh's instances. Each road's half width: the loop road's own, the
## flats' east and coastal roads' ROAD_HALF, and HALF for the others (Claude Code's figure: a
## single-lane drive and its edge).

const HarbourFlats = preload("res://features/environments/harbour_flats/harbour_flats.gd")
const TRUNK := 0.35
const STUMP := 0.35
const SAPLING := 0.15
const HALF := 3.0
const CELL := 20.0
const TOLERANCE := 0.05

var _checks: int = 0
var _failures: int = 0
var _cells := {}


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(app)
	await process_frame
	await physics_frame
	var world := app.get_node("IndustrialLoop") as Node3D
	var road: RefCounted = world.get("road")
	var widths: Variant = road.get("half_widths") if road != null else null
	var roads: Array = world.call("map_roads")
	var flats := world.get("harbour_flats") as Node3D
	var wide: Array[PackedVector3Array] = []
	for points: Array[Vector3] in [HarbourFlats.EAST_ROAD, HarbourFlats.COASTAL]:
		wide.append(PackedVector3Array(points))
	for index in range(roads.size()):
		var line: PackedVector3Array = roads[index]
		var looped := index == 0
		for step in range(line.size() - (0 if looped else 1)):
			var a := line[step]
			var b := line[(step + 1) % line.size()]
			var half := HALF
			if looped and widths != null:
				half = maxf(float(widths[step]), float(widths[(step + 1) % line.size()]))
			elif wide.has(line):
				half = HarbourFlats.ROAD_HALF
			_add(Vector2(a.x, a.z), Vector2(b.x, b.z), half)
	var standing: Array[String] = []
	var lying: Array[String] = []
	var trees := 0
	var pieces := 0
	var forest := world.get("forest") as Node3D
	if forest != null:
		for body in forest.find_children("*", "StaticBody3D", false, false):
			for found in body.get_children():
				var shape := found as CollisionShape3D
				if shape == null or not (shape.shape is CylinderShape3D):
					continue
				trees += 1
				var at := shape.global_position
				var into := _into(Vector2(at.x, at.z), (shape.shape as CylinderShape3D).radius)
				if into > TOLERANCE:
					standing.append("a trunk at (%.1f, %.1f), %.2f m in" % [at.x, at.z, into])
		var kinds: Variant = forest.get("species")
		if kinds is Dictionary:
			for kind: String in kinds:
				for tree: Dictionary in kinds[kind]:
					var at := (tree["at"] as Transform3D).origin
					var into := _into(Vector2(at.x, at.z), TRUNK)
					if into > TOLERANCE:
						var said := "a %s at (%.1f, %.1f), %.2f m in" % [kind, at.x, at.z, into]
						if not standing.has(said):
							standing.append(said)
		var young: Variant = forest.get("sapling_spots")
		if young is PackedVector3Array:
			for at: Vector3 in young:
				trees += 1
				var into := _into(Vector2(at.x, at.z), SAPLING)
				if into > TOLERANCE:
					standing.append("a sapling at (%.1f, %.1f), %.2f m in" % [at.x, at.z, into])
		else:
			standing.append("no record of the saplings")
	var floor_node := world.get("forest_floor") as Node3D
	var record: Variant = floor_node.get("placed_pieces") if floor_node != null else null
	if record is Array:
		for piece: Array in record:
			pieces += 1
			var placed := piece[1] as Transform3D
			var box := piece[2] as AABB
			var into := -INF
			if String(piece[0]) == "tree_stump":
				var middle := placed * Vector3(box.get_center().x, box.position.y, box.get_center().z)
				into = _into(Vector2(middle.x, middle.z), STUMP)
			else:
				for corner in _corners(placed, box):
					into = maxf(into, _into(corner, 0.0))
			if into > TOLERANCE:
				lying.append("a %s at (%.1f, %.1f), %.2f m in" % [piece[0], placed.origin.x,
					placed.origin.z, into])
	_check(trees > 1000 and standing.is_empty(), ("T1: no standing tree on a road the van drives "
		+ "(%d trees, %d road segments): %s") % [trees, _segment_count(), "none on the asphalt"
		if standing.is_empty() else "%d on it: %s" % [standing.size(), ", ".join(standing.slice(0,
		12))]])
	var dressing := world.get("dressing") as Node3D
	var roadside: Variant = dressing.get("roadside") if dressing != null else null
	if roadside is Array:
		for item: Dictionary in roadside:
			if String(item.get("kind", "")) != "branch":
				continue
			pieces += 1
			var box := _box(item["node"] as Node3D)
			var into := -INF
			for x: float in [box.position.x, box.end.x]:
				for z: float in [box.position.z, box.end.z]:
					into = maxf(into, _into(Vector2(x, z), 0.0))
			if into > TOLERANCE:
				lying.append("the hill road's branches at sample %d, %.2f m in" % [item["index"],
					into])
	_check(record is Array and pieces > 100 and lying.is_empty(), ("T2: no stump, fallen trunk or "
		+ "pile of branches on those roads (%d pieces%s): %s") % [pieces, "" if record is Array
		else ", no record", "none on the asphalt" if lying.is_empty() else "%d on it: %s" % [
		lying.size(), ", ".join(lying.slice(0, 12))]])
	_finish()


func _box(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for found in node.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		var part := mesh.global_transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _corners(placed: Transform3D, box: AABB) -> Array[Vector2]:
	var corners: Array[Vector2] = []
	for x: float in [box.position.x, box.end.x]:
		for z: float in [box.position.z, box.end.z]:
			var at := placed * Vector3(x, box.position.y, z)
			corners.append(Vector2(at.x, at.z))
	var middle := placed * box.get_center()
	corners.append(Vector2(middle.x, middle.z))
	return corners


func _add(a: Vector2, b: Vector2, half: float) -> void:
	var reach := half + 2.0
	var low := Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2.ONE * reach
	var high := Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2.ONE * reach
	for column in range(floori(low.x / CELL), floori(high.x / CELL) + 1):
		for row in range(floori(low.y / CELL), floori(high.y / CELL) + 1):
			var key := Vector2i(column, row)
			if not _cells.has(key):
				_cells[key] = []
			(_cells[key] as Array).append([a, b, half])


## How far a circle of `radius` round `point` reaches onto the nearest road's asphalt (below 0:
## clear of every road).
func _into(point: Vector2, radius: float) -> float:
	var worst := -INF
	for segment: Array in _cells.get(Vector2i(floori(point.x / CELL), floori(point.y / CELL)), []):
		var nearest := Geometry2D.get_closest_point_to_segment(point, segment[0], segment[1])
		worst = maxf(worst, float(segment[2]) + radius - nearest.distance_to(point))
	return worst


func _segment_count() -> int:
	var seen := {}
	for key in _cells:
		for segment: Array in _cells[key]:
			seen[[segment[0], segment[1]]] = true
	return seen.size()


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("TREES OFF ROADS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
