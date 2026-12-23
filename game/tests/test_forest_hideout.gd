extends SceneTree
## Mission 2's hideout and the chase's shots (the author, 2026-12-20: "let ethan drive into
## small pathway in the forest and turn off lights so the suv wont recognise ... add lot of trees
## and small path in which only a van can fit and its super dark, guide the gamer to drive to that
## point";
## "make sure the cars chasing ethan van should be nice cut scenes, smooth and realistic cinematic
## shots").
## H1 the forest track: a dirt track about 3 m wide and 25 to 40 m long off the hill road, the van's
##    box clear of anything solid all along it, trees within 2.5 m of both its edges all along it,
##    no lamp within 40 m of it, and from the road where an SUV passes, at least two trees across
##    every line to the van hidden in it.
## H2 no tree from before the track moved: the forest built again without the track's plots stands
##    every tree where the world's does, but for the trees on the track itself.
## H3 the chase's objective leads to the track: its marker stands at the track's mouth, the map's
##    route ends there, and near it GO DARK asks for the forest track and the lights (L).
## H4 an SUV coming up the road past the track doesn't find the van stopped dark deep in it (the
##    chase is lost: PULL OVER AT THE BUS STOP); it finds the van with its lights on there (it
##    knows where he is; GO DARK stays), and the van stopped dark on the viewpoint's open lay-by
##    (it comes back past and finds him; GO DARK stays).
## H5 the chase's shots: as the SUVs appear behind the van ("the_hunt"), as the first closes in
##    beside it ("the_closing") and as one passes the hideout ("the_dark", then "the_pass", cut
##    under a dip), each a few seconds, its camera framing an SUV through most of it and never
##    inside anything solid or under the ground.
## Mission 1's sensitive suites (the struck man's fall, the oncoming van's hiding) are rerun on
## their own (test_hit_replay, test_opening, test_crossing, test_deer, test_town).

const STAGE_FOUR := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=4\n"
const SPACING := 2.0
const LANE := 1.4
const EDGE_REACH := 2.5
const LAMP_REACH := 40.0
const STRETCH := 8.0
const SCREEN := 1.5
const VAN_BOX := Vector3(2.2, 1.2, 5.6)
const SHOT_SECONDS := Vector2(1.5, 6.0)
## Long enough after the retry's start at the gate (where the SUVs see the van) for their memory of
## it to fade (the pursuer's MEMORY, 4 s), so what they know at the hideout is new.
const MEMORY_FRAMES := 270

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _world: Node3D
var _van: CharacterBody3D
var _cargo: Node
var _director: Node
var _road: RefCounted
var _hud: CanvasLayer
var _track: Node3D
var _line := PackedVector3Array()
var _rail := -1.0
var _rail_dir := -1
var _rail_speed := 0.0
var _rail_side := LANE


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(560.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-hideout-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	physics_frame.connect(_tick)
	await _open()
	_h1()
	_h2()
	await _h3()
	await _h4()
	await _h6()
	await _h5()
	_finish()


func _open() -> void:
	_rail = -1.0
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_world = _app.get_node("IndustrialLoop") as Node3D
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_director = _app.get("cutscene") as Node
	_road = _world.get("road") as RefCounted
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	await _frames(10)
	await _until(func() -> bool: return not bool(_director.get("playing")), 30.0)
	_cargo = _app.get("cargo") as Node
	if not bool(_van.get("occupied")):
		_app.call("_enter_van")
	_van.set("held", true)
	await _frames(5)
	var found: Variant = _world.get("forest_track")
	_track = found as Node3D if found is Node3D else null
	var line: Variant = _track.get("centre_line") if _track != null else null
	_line = line if line is PackedVector3Array else PackedVector3Array()


func _h1() -> void:
	if _line.size() < 2:
		_check(false, "H1: the world has a forest track with its centre line (none)")
		return
	var length := 0.0
	for index in range(1, _line.size()):
		length += _flat(_line[index - 1]).distance_to(_flat(_line[index]))
	var width := float(_track.get("width"))
	var blocked: Array[String] = []
	var space := _world.get_world_3d().direct_space_state
	var skip := _terrain_bodies()
	var box := BoxShape3D.new()
	box.size = VAN_BOX
	var along := 0.0
	for index in range(1, _line.size()):
		along += _flat(_line[index - 1]).distance_to(_flat(_line[index]))
		if along < 4.0:
			continue
		var ahead := _line[index] - _line[index - 1]
		ahead.y = 0.0
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = box
		query.transform = Transform3D(Basis.looking_at(ahead.normalized(), Vector3.UP),
			_line[index] + Vector3.UP * (VAN_BOX.y * 0.5 + 0.45))
		query.exclude = skip
		query.collision_mask = 1
		for hit: Dictionary in space.intersect_shape(query, 4):
			blocked.append("%s at %.0f m" % [(hit["collider"] as Node).name, along])
	var trees := _tree_spots()
	var sides := [[], []]
	for tree: Vector3 in trees:
		var near := _nearest_on_line(tree)
		var off: float = near[1]
		if near[0] < 3.0 or absf(off) < width * 0.5 or absf(off) > width * 0.5 + EDGE_REACH:
			continue
		(sides[0 if off < 0.0 else 1] as Array).append(float(near[0]))
	var gaps := [_largest_gap(sides[0], length), _largest_gap(sides[1], length)]
	var lamps := 0
	for light in _world.find_children("*", "Light3D", true, false):
		if light is DirectionalLight3D:
			continue
		for point in _line:
			if (light as Light3D).global_position.distance_to(point) < LAMP_REACH:
				lamps += 1
				break
	var hideout: Vector3 = _track.get("hideout")
	var worst := 99
	var mouth_index := _nearest_sample(_line[0])
	var points: PackedVector3Array = _road.points
	for index in range(mouth_index - 30, mouth_index + 31, 3):
		var eye := points[index] + Vector3.UP * 1.5
		if _flat(eye).distance_to(_flat(hideout)) > 60.0:
			continue
		var count := 0
		for tree: Vector3 in trees:
			var flat := _flat(tree)
			var middle := Geometry2D.get_closest_point_to_segment(flat, _flat(eye), _flat(hideout))
			if middle.distance_to(flat) < SCREEN and middle.distance_to(_flat(hideout)) > 3.5 \
					and middle.distance_to(_flat(eye)) > 3.5:
				count += 1
		worst = mini(worst, count)
	_check(width >= 2.8 and width <= 3.4 and length >= 25.0 and length <= 40.0
		and blocked.is_empty() and gaps[0] <= STRETCH and gaps[1] <= STRETCH and lamps == 0
		and worst >= 2, ("H1: the forest track is %.1f m wide and %.1f m long, the van's box clear "
		+ "all along it (%s); trees within %.1f m of its edges with at most %.1f and %.1f m "
		+ "between them along each side (%d, %d trees); %d lamps within %.0f m; from the road, "
		+ "at least %d trees across every line to the hideout") % [width, length, "clear"
		if blocked.is_empty() else ", ".join(blocked.slice(0, 6)), EDGE_REACH, gaps[0], gaps[1],
		(sides[0] as Array).size(), (sides[1] as Array).size(), lamps, LAMP_REACH, worst])


func _h2() -> void:
	var plots: Variant = _world.get("forest_plots")
	var cleared: Variant = _track.get("cleared_after") if _track != null else null
	if not (plots is Array) or not (cleared is Array) or (cleared as Array).is_empty():
		_check(false, "H2: the world records the forest's plots and the track's (none)")
		return
	var without: Array[Rect2] = []
	for plot: Rect2 in plots:
		if not (cleared as Array).has(plot):
			without.append(plot)
	var forest := _world.get("forest") as Node3D
	var again := (forest.get_script() as GDScript).new() as Node3D
	root.add_child(again)
	again.call("build", _world.get("road_points"), _world.get("FOREST_CLEARANCE"),
		_world.get("clearings"), (_world.get("TERRAIN_AREA") as Rect2).grow(-4.0),
		_world.get("PLAYABLE_AREA"), 42019, _world.get("terrain"), without)
	var now := _trunks_of(forest)
	var before := _trunks_of(again)
	var moved: Array[String] = []
	var off_track := 0
	var on_track := 0
	for key: Vector2i in before:
		var spot: Vector3 = before[key]
		var on := (cleared as Array).any(func(plot: Rect2) -> bool:
			return plot.has_point(Vector2(spot.x, spot.z)))
		if on:
			on_track += 1
			if now.has(key):
				moved.append("one left on the track at (%.1f, %.1f)" % [spot.x, spot.z])
			continue
		off_track += 1
		if not now.has(key):
			moved.append("(%.1f, %.1f) gone" % [spot.x, spot.z])
	for key: Vector2i in now:
		if not before.has(key):
			moved.append("a new one at (%.1f, %.1f)" % [now[key].x, now[key].z])
	var saplings_now: PackedVector3Array = forest.get("sapling_spots")
	var saplings_before: PackedVector3Array = again.get("sapling_spots")
	again.queue_free()
	_check(moved.is_empty() and off_track > 1000 and on_track > 0
		and saplings_before.size() >= saplings_now.size(), ("H2: built again without the track, "
		+ "the forest's %d trees off the track stand where the world's do and its %d on the track "
		+ "are left out (%s); saplings %d -> %d") % [off_track, on_track, "none moved"
		if moved.is_empty() else ", ".join(moved.slice(0, 8)), saplings_before.size(),
		saplings_now.size()])


func _h3() -> void:
	if _line.size() < 2:
		_check(false, "H3: no track to lead to")
		return
	var mouth := _line[0]
	var far: Vector3 = _cargo.call("objective_target")
	var map := _hud.get("mission_map") as Control
	await _frames(40)
	var route: PackedVector3Array = map.call("route_points") if map != null \
		and map.has_method("route_points") else PackedVector3Array()
	var route_end := route[route.size() - 1] if not route.is_empty() else Vector3.INF
	var approach := _road_transform(float(_nearest_sample(mouth) + 30), -1, LANE)
	_van.call("recover", approach)
	await _frames(30)
	var title := _objective()
	var detail := _detail().to_lower()
	var near: Vector3 = _cargo.call("objective_target")
	await _frames(40)
	route = map.call("route_points") if map != null else PackedVector3Array()
	var near_end := route[route.size() - 1] if not route.is_empty() else Vector3.INF
	_check(_flat(far).distance_to(_flat(mouth)) < 2.0 and _flat(near).distance_to(_flat(mouth))
		< 2.0 and _flat(route_end).distance_to(_flat(mouth)) < 3.0 and _flat(near_end).distance_to(
		_flat(mouth)) < 3.0 and title == "GO DARK" and detail.contains("forest track")
		and detail.contains("(l)"), ("H3: the marker at the track's mouth from the gate (%.1f m) "
		+ "and near it (%.1f m); the route ends %.1f and %.1f m from it; near it %s: \"%s\"") % [
		_flat(far).distance_to(_flat(mouth)), _flat(near).distance_to(_flat(mouth)),
		_flat(route_end).distance_to(_flat(mouth)), _flat(near_end).distance_to(_flat(mouth)),
		title, _detail()])


func _h4() -> void:
	if _line.size() < 2:
		_check(false, "H4: no track to hide in")
		return
	var dark := await _pass_the(_hideout_pose(), false)
	var lit := await _pass_the(_hideout_pose(), true)
	var points: PackedVector3Array = _road.points
	var down := Basis.looking_at(points[403] - points[405], Vector3.UP)
	var layby := Transform3D(down, points[404] - down.x * 4.0 + Vector3.UP * 0.1)
	var open := await _pass_the(layby, false, 45.0)
	_check(dark["passed"] and dark["lost"] and not dark["found"] and not dark["fired"]
		and lit["found"] and not lit["lost"] and open["found"] and not open["lost"], ("H4: dark deep "
		+ "in the track the SUV passed (%s) and lost him (%s) without finding him (%s) or firing "
		+ "(%s); lit there it found him (%s), GO DARK staying (%s); dark on the open lay-by it "
		+ "found him (%s), GO DARK staying (%s)") % [dark["passed"], dark["lost"], dark["found"],
		dark["fired"], lit["found"], not lit["lost"], open["found"], not open["lost"]])


func _h5() -> void:
	if _line.size() < 2:
		_check(false, "H5: no track to pass")
		return
	await _open()
	var dark: Dictionary = await _pass_the(_hideout_pose(), false)
	var pass_ok := _shots_ok(dark["shots"], ["the_dark", "the_pass"])
	await _open()
	var hunt := await _the_hunt()
	var hunt_ok := _shots_ok(hunt, ["the_hunt"])
	await _open()
	var closing := await _the_closing()
	var close_ok := _shots_ok(closing, ["the_closing"])
	_check(pass_ok[0] and hunt_ok[0] and close_ok[0], ("H5: the chase's shots: passing the "
		+ "hideout %s; the SUVs appearing %s; closing in %s") % [pass_ok[1], hunt_ok[1],
		close_ok[1]])


## The van stopped at `pose` with its lights `lit`, the chase's first SUV out and the second coming
## up the road from 80 m back past the track's mouth: whether it passed, lost him, found him or
## fired, and the shots the director played (each with what its camera saw, frame by frame).
func _pass_the(pose: Transform3D, lit: bool, seconds: float = 22.0) -> Dictionary:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail = -1.0
	_van.call("recover", pose)
	_van.set("headlights_on", lit)
	await _frames(MEMORY_FRAMES)
	var chasers := _chasers()
	var result := {"passed": false, "lost": false, "found": false, "fired": false, "shots": {}}
	if chasers.size() < 2:
		return result
	var lead: Node = chasers[0]
	var tail: Node = chasers[1]
	lead.set("out", true)
	tail.set("_joining", false)
	tail.set("_dir", -1)
	var start := float(_nearest_sample(_line[0]) + 40) * SPACING
	if _flat(pose.origin).distance_to(_flat(_line[0])) > 80.0:
		start = float(_nearest_sample(pose.origin) + 40) * SPACING
	tail.set("distance", start)
	tail.set("speed", 15.0)
	var fired := [false]
	tail.connect("fired", func(_at: Vector3, _normal: Vector3, _glass: bool) -> void:
		fired[0] = true)
	var van_at := float(_nearest_sample(pose.origin)) * SPACING
	var shots := {}
	var time := 0.0
	var gone_dark := false
	while time < seconds:
		_cargo.set("chase_health", 100.0)
		for chaser in _chasers():
			if chaser != lead and bool(chaser.call("knows")):
				result["found"] = true
		if is_instance_valid(tail):
			result["passed"] = result["passed"] or float(tail.get("distance")) < van_at - 30.0
		gone_dark = gone_dark or _objective() == "PULL OVER AT THE BUS STOP"
		if bool(_director.get("playing")):
			_record(shots)
		await physics_frame
		time += 1.0 / 60.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 6.0)
	result["lost"] = gone_dark
	result["fired"] = fired[0]
	result["shots"] = shots
	return result


## The chase as it starts: the van driven out of the gate and west on the valley road at 12 m/s,
## the SUVs after it; the shots played in the first 14 s.
func _the_hunt() -> Dictionary:
	_cargo.call("retry_chase")
	await _frames(5)
	var start := _nearest_sample(_van.global_position) - 2
	_rail_side = LANE
	_rail_dir = -1
	_rail_speed = 12.0
	_rail = float(start)
	_van.set("headlights_on", true)
	var shots := {}
	var time := 0.0
	while time < 14.0:
		_cargo.set("chase_health", 100.0)
		if bool(_director.get("playing")):
			_record(shots)
		await physics_frame
		time += 1.0 / 60.0
	_rail = -1.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 6.0)
	return shots


## The first SUV closing in beside the van on the valley road's straight: the van driven west at
## 14 m/s, the SUV placed 30 m behind it, pulling alongside.
func _the_closing() -> Dictionary:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail_side = LANE
	_rail_dir = -1
	_rail_speed = 14.0
	_rail = 1262.0
	_van.set("headlights_on", true)
	await _frames(5)
	var chasers := _chasers()
	if chasers.size() < 2:
		return {}
	var lead: Node = chasers[0]
	lead.set("_joining", false)
	lead.set("_dir", -1)
	lead.set("distance", (_rail + 15.0) * SPACING)
	lead.set("speed", 14.0)
	(chasers[1] as Node).set("out", true)
	var shots := {}
	var time := 0.0
	while time < 16.0:
		_cargo.set("chase_health", 100.0)
		if bool(_director.get("playing")):
			_record(shots)
		await physics_frame
		time += 1.0 / 60.0
	_rail = -1.0
	await _until(func() -> bool: return not bool(_director.get("playing")), 6.0)
	return shots


## Notes what the director's camera sees this frame: per shot name, frames, frames framing an SUV,
## frames inside something solid or under the ground, and the shot's length.
func _record(shots: Dictionary) -> void:
	var names: Array = _director.call("shot_names")
	var index := int(_director.get("shot"))
	if index < 0 or index >= names.size():
		return
	var name := String(names[index])
	var camera := _director.get("camera") as Camera3D
	var view := camera.global_transform
	if not shots.has(name):
		var each: Dictionary = (_director.get("_shots") as Array)[index]
		shots[name] = {"frames": 0, "framed": 0, "buried": 0, "seconds": float(each["seconds"]),
			"dip": index > 0}
	var entry: Dictionary = shots[name]
	entry["frames"] = int(entry["frames"]) + 1
	for chaser in _chasers():
		var suv := chaser.get("suv") as Node3D
		if is_instance_valid(suv) and _in_frame(view, camera.fov, suv.global_position
				+ Vector3.UP * 0.9):
			entry["framed"] = int(entry["framed"]) + 1
			break
	if _inside(view.origin) or view.origin.y < _ground(view.origin) + 0.15:
		entry["buried"] = int(entry["buried"]) + 1


func _shots_ok(shots: Dictionary, expected: Array) -> Array:
	var words: Array[String] = []
	var ok := not shots.is_empty()
	for name: String in expected:
		if not shots.has(name):
			ok = false
			words.append("%s missing" % name)
			continue
		var entry: Dictionary = shots[name]
		var share := float(entry["framed"]) / maxf(float(entry["frames"]), 1.0)
		var seconds := float(entry["seconds"])
		var good := share >= 0.6 and int(entry["buried"]) == 0 and seconds >= SHOT_SECONDS.x \
			and seconds <= SHOT_SECONDS.y
		if expected.find(name) > 0:
			good = good and bool(entry["dip"])
		ok = ok and good
		words.append("%s %.1f s, an SUV framed %d of %d frames, %d inside or under%s" % [name,
			seconds, entry["framed"], entry["frames"], entry["buried"], ", after a dip"
			if bool(entry["dip"]) else ""])
	return [ok, "; ".join(words) if not words.is_empty() else "none played"]


## The van stopped dark deep in the track, its nose in.
## H6 (2026-12-20, the lead's review of the hideout): a van stopped dark only part way in, 8 m
## along the track, still in the beams of an SUV coming past, is found; only deep in is he hidden.
func _h6() -> void:
	if _line.size() < 2:
		_check(false, "H6: no track")
		return
	var shallow := await _pass_the(_pose_along(8.0), false)
	_check(shallow["found"] and not shallow["lost"], ("H6: dark 8 m into the track the SUV found "
		+ "him (%s), GO DARK staying (%s)") % [shallow["found"], not shallow["lost"]])


## The van's pose standing on the track `metres` along it, facing on along it.
func _pose_along(metres: float) -> Transform3D:
	var along := 0.0
	var index := 1
	while index < _line.size() - 1:
		along += _flat(_line[index - 1]).distance_to(_flat(_line[index]))
		if along >= metres:
			break
		index += 1
	var ahead := _line[mini(index + 1, _line.size() - 1)] - _line[index - 1]
	ahead.y = 0.0
	var spot := _line[index]
	var at := Vector3(spot.x, _ground(spot) + 0.15, spot.z)
	return Transform3D(Basis.looking_at(ahead.normalized(), Vector3.UP), at)


func _hideout_pose() -> Transform3D:
	var hideout: Vector3 = _track.get("hideout")
	var index := 0
	for at in range(_line.size()):
		if _flat(_line[at]).distance_to(_flat(hideout)) < _flat(_line[index]).distance_to(
				_flat(hideout)):
			index = at
	var ahead := _line[mini(index + 1, _line.size() - 1)] - _line[maxi(index - 1, 0)]
	ahead.y = 0.0
	var at := Vector3(hideout.x, _ground(hideout) + 0.15, hideout.z)
	return Transform3D(Basis.looking_at(ahead.normalized(), Vector3.UP), at)


## Every standing tree the world has, as spots: the forest's trunks, species trees and saplings,
## and any the track plants.
func _tree_spots() -> Array[Vector3]:
	var spots: Array[Vector3] = []
	var forest := _world.get("forest") as Node3D
	for spot: Vector3 in _trunks_of(forest).values():
		spots.append(spot)
	var young: Variant = forest.get("sapling_spots")
	if young is PackedVector3Array:
		for spot: Vector3 in young:
			spots.append(spot)
	var planted: Variant = _track.get("planted") if _track != null else null
	if planted is Array:
		for tree: Array in planted:
			spots.append(tree[0])
	return spots


func _trunks_of(forest: Node3D) -> Dictionary:
	var spots := {}
	for body in forest.find_children("*", "StaticBody3D", false, false):
		for found in body.get_children():
			var shape := found as CollisionShape3D
			if shape != null and shape.shape is CylinderShape3D:
				var at := shape.position
				spots[Vector2i(roundi(at.x * 100.0), roundi(at.z * 100.0))] = at
	var kinds: Variant = forest.get("species")
	if kinds is Dictionary:
		for kind: String in kinds:
			for tree: Dictionary in kinds[kind]:
				var at := (tree["at"] as Transform3D).origin
				spots[Vector2i(roundi(at.x * 100.0), roundi(at.z * 100.0))] = at
	return spots


## [how far along the track the point nearest `at` lies, how far `at` is off it (left below 0)].
func _nearest_on_line(at: Vector3) -> Array:
	var best := INF
	var along := 0.0
	var best_along := 0.0
	var side := 0.0
	for index in range(1, _line.size()):
		var a := _flat(_line[index - 1])
		var b := _flat(_line[index])
		var near := Geometry2D.get_closest_point_to_segment(_flat(at), a, b)
		var apart := near.distance_to(_flat(at))
		if apart < best:
			best = apart
			best_along = along + a.distance_to(near)
			var leg := b - a
			side = signf(leg.x * (_flat(at).y - a.y) - leg.y * (_flat(at).x - a.x))
		along += a.distance_to(b)
	return [best_along, best * side]


func _largest_gap(spots: Array, length: float) -> float:
	var sorted := spots.duplicate()
	sorted.sort()
	var last := 3.0
	var gap := 0.0
	for spot: float in sorted:
		gap = maxf(gap, spot - last)
		last = spot
	return maxf(gap, length - last)


func _terrain_bodies() -> Array[RID]:
	var skip: Array[RID] = [_van.get_rid()]
	var terrain := _world.get("terrain") as Node
	for body in terrain.find_children("*", "CollisionObject3D", true, false):
		skip.append((body as CollisionObject3D).get_rid())
	return skip


func _ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 30.0, at + Vector3.DOWN * 60.0,
		1, [_van.get_rid()])
	var hit := _world.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit["position"] as Vector3).y if not hit.is_empty() else -INF


## Whether `at` lies inside anything solid (a ray that starts inside a body sees no hit).
func _inside(at: Vector3) -> bool:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = at
	return not _world.get_world_3d().direct_space_state.intersect_point(query, 1).is_empty()


func _in_frame(view: Transform3D, fov: float, at: Vector3) -> bool:
	var local := view.affine_inverse() * at
	if local.z >= -0.01:
		return false
	var half := tan(deg_to_rad(fov) / 2.0)
	return absf(local.y / -local.z) < half and absf(local.x / -local.z) < half * 16.0 / 9.0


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


func _nearest_sample(at: Vector3) -> int:
	var points: PackedVector3Array = _road.points
	var best := 0
	for index in range(points.size()):
		if _flat(points[index]).distance_squared_to(_flat(at)) \
				< _flat(points[best]).distance_squared_to(_flat(at)):
			best = index
	return best


func _flat(at: Vector3) -> Vector2:
	return Vector2(at.x, at.z)


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _detail() -> String:
	return (_hud.get("_detail") as Label).text


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The hideout's and the chase shots' checks finish within 560 s")
	_finish()


func _finish() -> void:
	print("FOREST HIDEOUT RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
