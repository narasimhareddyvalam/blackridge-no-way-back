extends Node3D
## The forest track off the hill road (the author, 2026-12-20: "let ethan drive into small
## pathway in the forest and turn off lights so the suv wont recognise ... add lot of trees and
## small path in which only a van can fit and its super dark"): Mission 2's hideout. A dirt track
## WIDTH wide leaves the hill road's verge at road sample MOUTH_SAMPLE, on the right of the chase
## coming up to the viewpoint, and runs LENGTH m into the firs: TURN.x degrees off the road's
## heading, then round a bend (BEND, metres along it) to TURN.y, so its far end lies behind the
## trees, out of sight down its first leg from the road; it ends in a small landing TURNAROUND
## across, on the hillside, so the van backs out as it came. No lamp stands near it.
## Its trees are cleared after the forest's draws (`cleared_after`), so no other tree moves (the
## struck man's fall and the oncoming van's hiding rest on them); every tree within CLEAR of its
## middle goes. Conifers are planted close along both sides of it and round the turning place
## (`planted`), PLANT_EVERY apart, PLANT_OFF out from its middle, with a second row SCREEN_OFF out,
## where the forest has none within PLANT_ROOM, so it runs between trees all the way and they
## stand between the road and the van hidden on it.
## Sizes: a single-lane low-volume road's width starts at 3.0 m (Keller and Sherar, "Low-Volume
## Roads Engineering: Best Management Practices Field Guide", USDA Forest Service and USAID, 2003).
## The track's place, length and curve, its turning place and the planting are Claude Code's
## choice.

const GhatRoad = preload("ghat_road.gd")
const MOUTH_SAMPLE := 450
const WIDTH := 3.0
const LENGTH := 30.0
const TURN := Vector2(72.0, 18.0)
const BEND := Vector2(9.0, 19.0)
const STEP := 1.0
const CLEAR := 2.4
const TURNAROUND := 11.0
## Where along the track the van stands hidden (the hideout), and from how far along it the trees
## hide it from the road.
const HIDE_AT := 24.0
const HIDE_FROM := 16.0
const SURFACE_LIFT := 0.04
const PLANT_EVERY := 3.4
const PLANT_OFF := Vector2(2.95, 3.5)
## A second row each side, further out, closer set: the screen between the road and the hideout.
const SCREEN_EVERY := 2.8
const SCREEN_OFF := Vector2(5.0, 6.4)
const PLANT_ROOM := 1.4
const PLANT_FROM := 4.0
const PLANT_KINDS: Array[String] = ["young_fir", "mountain_hemlock", "western_red_cedar"]
const PLANT_SEED := 2026
const PLANT_RANGE := 70.0
const CLEAR_ROW := 1.0

var width := WIDTH
var length := 0.0
## The track's middle, from its mouth at the road's verge to its end, on the ground.
var centre_line := PackedVector3Array()
var mouth := Vector3.ZERO
var hideout := Vector3.ZERO
var turning_place := Vector3.ZERO
## Ground the forest clears after its draws: rows of the track and its turning place.
var cleared_after: Array[Rect2] = []
## The trees planted along it: [where, trunk radius].
var planted: Array = []


## The track's middle on the flat (x, z), from its mouth to its end: off the road's verge on the
## right of the way down its samples, TURN.x off the road's heading, round its bend to TURN.y.
static func line(road: RefCounted) -> PackedVector2Array:
	var points: PackedVector3Array = road.points
	var widths: PackedFloat32Array = road.half_widths
	var way := points[MOUTH_SAMPLE - 1] - points[MOUTH_SAMPLE + 1]
	var heading := Vector2(way.x, way.z).normalized()
	var right := Vector2(-heading.y, heading.x)
	var start := Vector2(points[MOUTH_SAMPLE].x, points[MOUTH_SAMPLE].z) + right * (
		widths[MOUTH_SAMPLE] + GhatRoad.VERGE)
	var flat := PackedVector2Array([start])
	var steps := int(LENGTH / STEP)
	var at := start
	for step in range(steps):
		var bent := clampf(((step + 0.5) * STEP - BEND.x) / (BEND.y - BEND.x), 0.0, 1.0)
		var angle := deg_to_rad(lerpf(TURN.x, TURN.y, smoothstep(0.0, 1.0, bent)))
		at += heading.rotated(angle) * STEP
		flat.append(at)
	return flat


## The turning place's middle on the flat: past the track's end along its last heading.
static func turning_middle(road: RefCounted) -> Vector2:
	var flat := line(road)
	var last := flat[flat.size() - 1]
	var ahead := (last - flat[flat.size() - 2]).normalized()
	return last + ahead * (TURNAROUND * 0.5 - 1.0)


## How far along the track `at` lies, or -1 when it isn't on it: within `reach` of its middle, or
## on its turning place (counted as its end and beyond).
static func along(road: RefCounted, at: Vector3, reach: float) -> float:
	var flat := line(road)
	var point := Vector2(at.x, at.z)
	var turning := turning_middle(road)
	if point.distance_to(turning) < TURNAROUND * 0.5:
		return LENGTH + point.distance_to(flat[flat.size() - 1])
	var best := INF
	var best_along := -1.0
	var travelled := 0.0
	for index in range(1, flat.size()):
		var near := Geometry2D.get_closest_point_to_segment(point, flat[index - 1], flat[index])
		var apart := near.distance_to(point)
		if apart < best:
			best = apart
			best_along = travelled + flat[index - 1].distance_to(near)
		travelled += flat[index - 1].distance_to(flat[index])
	return best_along if best <= reach else -1.0


## The point `distance` along the track's middle, on the flat.
static func point_along(road: RefCounted, distance: float) -> Vector2:
	var flat := line(road)
	var travelled := 0.0
	for index in range(1, flat.size()):
		var leg := flat[index - 1].distance_to(flat[index])
		if travelled + leg >= distance:
			return flat[index - 1].lerp(flat[index], (distance - travelled) / leg)
		travelled += leg
	return flat[flat.size() - 1]


## The ground the forest clears for the track (before the forest is built): rows CLEAR_ROW deep,
## each across the cells whose middles lie within CLEAR of the track's middle, or on its turning
## place.
static func clearing(road: RefCounted) -> Array[Rect2]:
	var flat := line(road)
	var turning := turning_middle(road)
	var low := turning - Vector2.ONE * TURNAROUND
	var high := turning + Vector2.ONE * TURNAROUND
	for point in flat:
		low = Vector2(minf(low.x, point.x), minf(low.y, point.y))
		high = Vector2(maxf(high.x, point.x), maxf(high.y, point.y))
	low -= Vector2.ONE * (CLEAR + 1.0)
	high += Vector2.ONE * (CLEAR + 1.0)
	var reach := CLEAR + CLEAR_ROW * 0.71
	var rows: Array[Rect2] = []
	var z := floorf(low.y)
	while z < high.y:
		var x := floorf(low.x)
		var run_from := INF
		while x <= high.x + CLEAR_ROW:
			var middle := Vector2(x + CLEAR_ROW * 0.5, z + CLEAR_ROW * 0.5)
			var inside := middle.distance_to(turning) < TURNAROUND * 0.5 + CLEAR_ROW * 0.71 \
				or _near_line(flat, middle, reach)
			if inside and run_from == INF:
				run_from = x
			elif not inside and run_from != INF:
				rows.append(Rect2(run_from, z, x - run_from, CLEAR_ROW))
				run_from = INF
			x += CLEAR_ROW
		z += CLEAR_ROW
	return rows


static func _near_line(flat: PackedVector2Array, point: Vector2, reach: float) -> bool:
	for index in range(1, flat.size()):
		if Geometry2D.get_closest_point_to_segment(point, flat[index - 1], flat[index]) \
				.distance_to(point) < reach:
			return true
	return false


## Lays the track on the ground (`terrain`'s heights) with `surface`, and plants its conifers from
## `forest`'s own models, clear of the forest's trees.
func build(road: RefCounted, terrain: Node3D, surface: Material, forest: Node3D) -> void:
	cleared_after = clearing(road)
	var flat := line(road)
	centre_line = PackedVector3Array()
	for point in flat:
		centre_line.append(Vector3(point.x, float(terrain.call("height_at", point.x, point.y)),
			point.y))
	length = 0.0
	for index in range(1, flat.size()):
		length += flat[index - 1].distance_to(flat[index])
	mouth = centre_line[0]
	var hidden := point_along(road, HIDE_AT)
	hideout = Vector3(hidden.x, float(terrain.call("height_at", hidden.x, hidden.y)), hidden.y)
	var turning := turning_middle(road)
	turning_place = Vector3(turning.x, float(terrain.call("height_at", turning.x, turning.y)),
		turning.y)
	_lay(flat, terrain, surface)
	_plant(road, flat, terrain, forest)


func _lay(flat: PackedVector2Array, terrain: Node3D, surface: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array = []
	var travelled := 0.0
	for index in range(flat.size()):
		var before := flat[maxi(index - 1, 0)]
		var after := flat[mini(index + 1, flat.size() - 1)]
		var across := (after - before).normalized().orthogonal() * (WIDTH * 0.5)
		if index > 0:
			travelled += flat[index - 1].distance_to(flat[index])
		var row: Array = []
		for side: float in [-1.0, 1.0]:
			var edge := flat[index] + across * side
			row.append(Vector3(edge.x, float(terrain.call("height_at", edge.x, edge.y))
				+ SURFACE_LIFT, edge.y))
		row.append(travelled)
		rows.append(row)
	for index in range(1, rows.size()):
		var a: Array = rows[index - 1]
		var b: Array = rows[index]
		for corner: Array in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]:
			var row: Array = corner[0]
			var side: int = corner[1]
			tool.set_normal(Vector3.UP)
			tool.set_uv(Vector2(side * WIDTH, float(row[2])) / 2.2)
			tool.add_vertex(row[side])
	var heading := (flat[flat.size() - 1] - flat[flat.size() - 2]).normalized()
	var centre := flat[flat.size() - 1] + heading * (TURNAROUND * 0.5 - 1.0)
	var radius := TURNAROUND * 0.5
	var parts := 20
	var hub := Vector3(centre.x, float(terrain.call("height_at", centre.x, centre.y))
		+ SURFACE_LIFT, centre.y)
	for part in range(parts):
		var points: Array[Vector3] = [hub]
		for step: int in [part, part + 1]:
			var angle := TAU * step / parts
			var rim := centre + Vector2(cos(angle), sin(angle)) * radius
			points.append(Vector3(rim.x, float(terrain.call("height_at", rim.x, rim.y))
				+ SURFACE_LIFT, rim.y))
		for point in [points[0], points[2], points[1]]:
			tool.set_normal(Vector3.UP)
			tool.set_uv(Vector2(point.x, point.z) / 2.2)
			tool.add_vertex(point)
	tool.generate_tangents()
	var instance := MeshInstance3D.new()
	instance.name = "TrackSurface"
	instance.mesh = tool.commit()
	instance.material_override = surface
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## Conifers close along both sides of the track and round its turning place, where the forest has
## no tree within PLANT_ROOM, each from the forest's own models; their trunks solid.
func _plant(road: RefCounted, flat: PackedVector2Array, terrain: Node3D, forest: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = PLANT_SEED
	var standing := _standing(forest)
	var spots: Array[Vector2] = []
	for row: Array in [[PLANT_EVERY, PLANT_OFF], [SCREEN_EVERY, SCREEN_OFF]]:
		var every: float = row[0]
		var out: Vector2 = row[1]
		var travelled := PLANT_FROM
		while travelled < LENGTH:
			var here := point_along(road, travelled)
			var ahead := (point_along(road, travelled + 0.5) - point_along(road, travelled
				- 0.5)).normalized()
			for side: float in [-1.0, 1.0]:
				var off := rng.randf_range(out.x, out.y)
				spots.append(here + ahead.orthogonal() * off * side + ahead * rng.randf_range(
					-0.6, 0.6))
			travelled += every
	var turning := turning_middle(road)
	var entry := (flat[flat.size() - 1] - turning).angle()
	var ring := TURNAROUND * 0.5 + PLANT_OFF.x - WIDTH * 0.5
	var steps := int(TAU * ring / PLANT_EVERY)
	for step in range(steps):
		var angle := TAU * step / steps
		if absf(angle_difference(angle, entry)) < 0.5:
			continue
		spots.append(turning + Vector2(cos(angle), sin(angle)) * (ring + rng.randf_range(0.0,
			0.5)))
	var groups := {}
	var body := StaticBody3D.new()
	body.name = "TrackTrunks"
	add_child(body)
	for spot in spots:
		if _crowded(standing, spot) or _near_line(flat, spot, CLEAR + 0.3):
			continue
		var kind := PLANT_KINDS[rng.randi_range(0, PLANT_KINDS.size() - 1)]
		var meshes: Array = forest.call("meshes_of", kind)
		if meshes.is_empty():
			continue
		var model := rng.randi_range(0, meshes.size() - 1)
		var size := rng.randf_range(0.85, 1.15)
		var turn := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * size)
		var ground := float(terrain.call("height_at", spot.x, spot.y)) - 0.05
		var key := "%s:%d" % [kind, model]
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(Transform3D(turn, Vector3(spot.x, ground, spot.y)))
		var radius := float(forest.call("trunk_of", kind, model)) * size
		var shape := CylinderShape3D.new()
		shape.radius = maxf(radius, 0.08)
		shape.height = 6.0
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = Vector3(spot.x, ground + 3.0, spot.y)
		body.add_child(collision)
		planted.append([Vector3(spot.x, ground, spot.y), shape.radius])
		standing.append(spot)
	for key: String in groups:
		var parts := key.split(":")
		var meshes: Array = forest.call("meshes_of", parts[0])
		var placed: Array = groups[key]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = meshes[int(parts[1])]
		multimesh.instance_count = placed.size()
		for index in range(placed.size()):
			multimesh.set_instance_transform(index, placed[index])
		var instance := MultiMeshInstance3D.new()
		instance.name = "Planted_%s_%s" % [parts[0], parts[1]]
		instance.multimesh = multimesh
		instance.visibility_range_end = PLANT_RANGE
		instance.visibility_range_end_margin = 6.0
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)


func _crowded(standing: Array[Vector2], spot: Vector2) -> bool:
	for other in standing:
		if other.distance_to(spot) < PLANT_ROOM:
			return true
	return false


## Where the forest's trees stand near the track (its trunks, species trees and saplings).
func _standing(forest: Node3D) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	var reach := Rect2(centre_line[0].x, centre_line[0].z, 0.0, 0.0)
	for point in centre_line:
		reach = reach.expand(Vector2(point.x, point.z))
	reach = reach.grow(TURNAROUND + 8.0)
	for found in forest.find_children("*", "CollisionShape3D", true, false):
		var at := (found as CollisionShape3D).global_position
		if reach.has_point(Vector2(at.x, at.z)):
			spots.append(Vector2(at.x, at.z))
	var young: Variant = forest.get("sapling_spots")
	if young is PackedVector3Array:
		for at: Vector3 in young:
			if reach.has_point(Vector2(at.x, at.z)):
				spots.append(Vector2(at.x, at.z))
	return spots
