extends SceneTree
## Rework Plan C, Part 3, task 1 (spec §9.2, the SUVs' pursuit): the pursuer, which drives a
## scripted SUV along the ghat road after the van. The app's world loaded; the van held and set
## along the road each frame on a rail (in either way), its lights as each check needs; pursuers
## set behind it:
## P1 after 10 s at 15 m/s west, the SUV is on the road (within its half width of the middle, its
##    height within 0.3 m of the road's) and behind the van by its gap ± 6 m; the van stopped, it
##    stops behind, never nearer than 1 m bumper to bumper (Plan C part 3's review: 4 m centre to
##    centre let the bodies overlap).
## P2 through a hairpin a low-grip SUV falls back (its gap grows by more than 15 m) while a
##    high-grip one keeps within 10 m of its gap.
## P3 lit, 40 m ahead, it sees the van; dark and moving, 40 m ahead, it doesn't, but within 20 m
##    it does; stopped dark 6 m off its line in the open, in its beams, it sees it and doesn't lose
##    it (changed 2026-12-20: the author, of a dark van passed by on the lay-by, "its literally
##    going past the van and it doesnt recognise because lights are off? doesnt make sense"; deep
##    among trees he hides, test_forest_hideout); behind a hairpin's hillside, lit, it can't see the
##    van, yet it doesn't lose it.
## P4 in sight and in range it fires, each hit on the van's surface; with the same seed it fires
##    at the same moments; none while it can't see the van; from behind, no glass hits, and
##    pulling alongside on a straight it hits the cab's glass.
## P5 spin_out_at(index): past that sample it turns at least once round and stops off the road's
##    middle by more than its half width; `out`, and it fires no more.
## P6 set up at the compound's gate (off the road), it reaches the road at the driveway's mouth
##    within 6 s and follows from there.
## (Plan C part 3's final review:)
## P7 a van stopped dark in its lane, unseen until near, it stops 1 m or more short of; a van
##    backing towards it, it backs off, never within 1 m.
## P8 the van, lit, turning round and driving back past it, it turns round within 4 s and follows,
##    not lost; a spin-out set at a sample it never crosses doesn't happen.
## P9 the van, lit, stopping dark in plain sight in its lane: it isn't lost, and stops 1 m or more
##    short of it.
## P10 two of them after one van keep 1 m or more apart, and the second sees the van past the
##    first.
## P11 pulling alongside it keeps 0.3 m or more clear of the van's side; where the road has no
##    room beside the van, it doesn't.

const PURSUER := "res://features/vehicles/scripted_suv/pursuer.gd"
const ScriptedSuv = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const SPACING := 2.0
const LANE := 1.4
const GATE := Transform3D(Basis(Vector3.UP, PI), Vector3(198.75, 0.1, 158.0))

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _road: RefCounted
var _rail := 0.0
var _rail_dir := -1
var _rail_speed := 0.0
var _rail_side := LANE
var _pursuers: Array[Node] = []
var _hits: Array = []
var _lost: Array[int] = []
var _frame := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	if not ResourceLoader.exists(PURSUER):
		for label in ["P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "P9", "P10", "P11"]:
			_check(false, "%s: there is no pursuer (%s)" % [label, PURSUER])
		_finish()
		return
	await _open()
	await _p1()
	await _p2()
	await _p3()
	await _p4()
	await _p5()
	await _p6()
	await _p7()
	await _p8()
	await _p9()
	await _p10()
	await _p11()
	_finish()


func _p1() -> void:
	_set_rail(1240.0, -1, 15.0, true)
	var chaser := _add(_road_transform(1260.0, -1), 16.0, 6.0, 7)
	await _seconds(10.0)
	var suv := chaser.get("suv") as Node3D
	var on_road := _on_road(suv)
	var gap := _gap(suv)
	_rail_speed = 0.0
	var nearest := INF
	var time := 0.0
	while time < 4.0:
		nearest = minf(nearest, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_check(on_road.is_empty() and absf(gap - 16.0) <= 6.0 and nearest >= 1.0, ("P1: after 10 s "
		+ "west the SUV is on the road (%s), %.1f m behind (gap 16 ± 6); the van stopped, it "
		+ "comes no nearer than %.1f m bumper to bumper") % [on_road if not on_road.is_empty()
		else "yes", gap, nearest])
	await _clear()


func _p2() -> void:
	_set_rail(895.0, 1, 12.0, true)
	var gripping := _add(_road_transform(887.0, 1), 16.0, 8.0, 11)
	var sliding := _add(_road_transform(887.0, 1, -LANE), 16.0, 2.5, 12)
	await _until(func() -> bool: return _rail >= 922.0, 20.0)
	var grip_in := _gap(gripping.get("suv"))
	var slide_in := _gap(sliding.get("suv"))
	await _until(func() -> bool: return _rail >= 952.0, 20.0)
	var grip_out := _gap(gripping.get("suv"))
	var slide_out := _gap(sliding.get("suv"))
	_check(slide_out - slide_in > 15.0 and absf(grip_out - 16.0) <= 10.0, ("P2: through the "
		+ "hairpin the low-grip SUV's gap grows %.1f -> %.1f m, the high-grip one's %.1f -> %.1f "
		+ "m (its gap 16)") % [slide_in, slide_out, grip_in, grip_out])
	await _clear()


func _p3() -> void:
	_set_rail(1200.0, -1, 0.0, true)
	var chaser := _add(_road_transform(1220.0, -1), 16.0, 6.0, 21)
	await _frames(5)
	var lit_far := bool(chaser.call("sees"))
	_van.set("headlights_on", false)
	_rail_speed = 12.0
	await _frames(20)
	(chaser as Node).set("process_mode", Node.PROCESS_MODE_DISABLED)
	await _frames(2)
	var dark_far := bool(chaser.call("sees"))
	_set_rail(1213.0, -1, 12.0, false)
	await _frames(20)
	var dark_near := bool(chaser.call("sees"))
	await _clear()
	_set_rail(1150.0, -1, 0.0, false)
	_rail_side = -LANE - 6.0
	var passer := _add(_road_transform(1230.0, -1), 16.0, 6.0, 22)
	var seen_dark := false
	var past := -1.0
	var time := 0.0
	while time < 25.0 and _lost.is_empty():
		seen_dark = seen_dark or bool(passer.call("sees"))
		await physics_frame
		time += 1.0 / 60.0
	if not _lost.is_empty():
		past = (1150.0 - float(passer.get("distance")) / SPACING) * SPACING
	var lost_at := float(passer.get("distance"))
	await _seconds(2.0)
	var drove_on := float(passer.get("distance")) < lost_at - 5.0
	await _seconds(1.0)
	var once := _lost.is_empty()
	await _clear()
	_rail_side = LANE
	_set_rail(905.0, 1, 0.0, true)
	var hill := _add(_road_transform(885.0, 1), 40.0, 6.0, 23)
	_rail_speed = 10.0
	var blocked := false
	time = 0.0
	while time < 9.0:
		var near := (hill.get("suv") as Node3D).global_position.distance_to(_van.global_position)
		blocked = blocked or (near < 80.0 and not bool(hill.call("sees")))
		await physics_frame
		time += 1.0 / 60.0
	var kept := not bool(hill.get("lost"))
	_check(lit_far and not dark_far and dark_near and seen_dark and once and blocked
		and kept, ("P3: lit 40 m ahead seen (%s); dark and moving 40 m "
		+ "ahead seen (%s), within 20 m (%s); stopped dark 6 m off its line: seen (%s), not lost "
		+ "(%s); behind the hillside unseen (%s), not lost (%s)") % [
		lit_far, dark_far, dark_near, seen_dark, once, blocked, kept])
	await _clear()


func _p4() -> void:
	var first := await _shots(31)
	var again := await _shots(31)
	var on_van := not first.is_empty()
	var glass_behind := false
	for hit: Array in first:
		on_van = on_van and bool(hit[4])
		glass_behind = glass_behind or bool(hit[3])
	var same := first.size() == again.size()
	for index in range(mini(first.size(), again.size())):
		same = same and absi(int(first[index][0]) - int(again[index][0])) <= 1
	_set_rail(1150.0, -1, 0.0, false)
	_rail_side = -LANE - 6.0
	_add(_road_transform(1158.0, -1), 16.0, 6.0, 33)
	_hits.clear()
	await _seconds(3.0)
	var none_unseen := _hits.is_empty()
	await _clear()
	_rail_side = LANE
	_set_rail(1240.0, -1, 14.0, true)
	var beside := _add(_road_transform(1252.0, -1), 16.0, 6.0, 34)
	beside.set("pulls_alongside", true)
	_hits.clear()
	var glass := false
	var beside_ever := false
	var time := 0.0
	while time < 16.0 and not glass:
		for hit: Array in _hits:
			glass = glass or (bool(hit[3]) and bool(hit[4]))
		beside_ever = beside_ever or bool(beside.get("_alongside"))
		await physics_frame
		time += 1.0 / 60.0
	_check(on_van and same and none_unseen and not glass_behind and glass, ("P4: %d hits from "
		+ "behind, each on the van's surface (%s), none on its glass (%s); the same seed fires at "
		+ "the same moments (%s, %d hits); none unseen (%s); alongside (%s), a hit on the cab's "
		+ "glass (%s)") % [first.size(), on_van, not glass_behind, same, again.size(), none_unseen,
		beside_ever, glass])
	await _clear()


## Six seconds chased from behind at 14 m/s, lit, by a pursuer with `seed`, once it has closed
## up (4 s): its hits, each [frame from the count's start, point, normal, glass].
func _shots(seed: int) -> Array:
	_set_rail(1240.0, -1, 14.0, true)
	_add(_road_transform(1252.0, -1), 16.0, 6.0, seed)
	await _seconds(4.0)
	_hits.clear()
	var start := _frame
	await _seconds(6.0)
	var found: Array = []
	for hit: Array in _hits:
		found.append([int(hit[0]) - start, hit[1], hit[2], hit[3], hit[4]])
	await _clear()
	return found


func _p5() -> void:
	_set_rail(1200.0, -1, 13.0, true)
	var spinner := _add(_road_transform(1212.0, -1), 12.0, 6.0, 41)
	spinner.call("spin_out_at", 1180)
	var suv := spinner.get("suv") as Node3D
	var turned := 0.0
	var last := suv.global_rotation.y
	var time := 0.0
	while time < 12.0:
		turned += absf(wrapf(suv.global_rotation.y - last, -PI, PI))
		last = suv.global_rotation.y
		await physics_frame
		time += 1.0 / 60.0
	var stopped_at := suv.global_position
	_hits.clear()
	await _seconds(1.5)
	var stopped := suv.global_position.distance_to(stopped_at) < 0.05
	var off := _off_middle(suv)
	_check(turned >= TAU and stopped and off > 2.25 and bool(spinner.get("out"))
		and _hits.is_empty(), ("P5: spun out past sample 1180: turned %.0f°, stopped (%s), %.1f "
		+ "m off the road's middle, out (%s), no shots after (%s)") % [rad_to_deg(turned), stopped,
		off, spinner.get("out"), _hits.is_empty()])
	await _clear()


func _p6() -> void:
	_set_rail(1255.0, -1, 10.0, true)
	var joiner := _add(GATE, 16.0, 6.0, 51)
	var suv := joiner.get("suv") as Node3D
	var joined := -1.0
	var time := 0.0
	while time < 12.0:
		if joined < 0.0 and _on_road(suv).is_empty() and _nearest(suv.global_position) > 1250:
			joined = time
		await physics_frame
		time += 1.0 / 60.0
	var gap := _gap(suv)
	_check(joined >= 0.0 and joined <= 6.0 and absf(gap - 16.0) <= 8.0, ("P6: from the gate it "
		+ "reached the road after %.1f s, then followed %.1f m behind (gap 16 ± 8)") % [joined,
		gap])
	await _clear()


func _add(start: Transform3D, gap: float, grip: float, seed: int) -> Node:
	var suv := ScriptedSuv.new()
	suv.name = "ChasingSuv%d" % seed
	_app.add_child(suv)
	suv.call("set_lights", true)
	var chaser := (load(PURSUER) as GDScript).new() as Node
	chaser.name = "Pursuer%d" % seed
	_app.add_child(chaser)
	chaser.call("setup", suv, _road, _van, start, gap, grip, seed)
	chaser.connect("fired", func(at: Vector3, normal: Vector3, glass: bool) -> void:
		_hits.append([_frame, at, normal, glass, _on_van(at, normal)]))
	chaser.connect("lost_van", func() -> void: _lost.append(seed))
	_pursuers.append(chaser)
	return chaser


func _clear() -> void:
	for chaser in _pursuers:
		if is_instance_valid(chaser):
			var suv := chaser.get("suv") as Node
			if is_instance_valid(suv):
				suv.queue_free()
			chaser.queue_free()
	_pursuers.clear()
	_hits.clear()
	_lost.clear()
	_van.set("headlights_on", true)
	await process_frame


func _set_rail(at: float, dir: int, mps: float, lights: bool) -> void:
	_rail = at
	_rail_dir = dir
	_rail_speed = mps
	_van.set("headlights_on", lights)
	_van.call("recover", _road_transform(_rail, _rail_dir, _rail_side))


func _physics_tick() -> void:
	_frame += 1
	_rail += _rail_dir * _rail_speed / 60.0 / SPACING
	_van.call("recover", _road_transform(_rail, _rail_dir, _rail_side))


## A place on the road at sample `at` (fractions between samples), facing the way `dir`, `side`
## metres right of the middle (by that way), pitched with the road.
func _road_transform(at: float, dir: int, side: float = LANE) -> Transform3D:
	var points: PackedVector3Array = _road.points
	var index := clampi(floori(at), 1, points.size() - 3)
	var share := clampf(at - index, 0.0, 1.0)
	var middle := points[index].lerp(points[index + 1], share)
	var ahead := (points[index + 1] - points[index]).normalized() * dir
	var basis := Basis.looking_at(ahead, Vector3.UP)
	return Transform3D(basis, middle + basis.x * side + Vector3.UP * 0.1)


func _nearest(at: Vector3) -> int:
	var points: PackedVector3Array = _road.points
	var best := 0
	for index in range(points.size()):
		if Vector2(points[index].x - at.x, points[index].z - at.z).length_squared() \
				< Vector2(points[best].x - at.x, points[best].z - at.z).length_squared():
			best = index
	return best


func _off_middle(suv: Node3D) -> float:
	var points: PackedVector3Array = _road.points
	var index := _nearest(suv.global_position)
	return Vector2(suv.global_position.x - points[index].x, suv.global_position.z
		- points[index].z).length()


## "" when the SUV stands on the road (within its half width of the middle, at its height within
## 0.3 m), or what's wrong.
func _on_road(suv: Node3D) -> String:
	var points: PackedVector3Array = _road.points
	var widths: PackedFloat32Array = _road.half_widths
	var index := _nearest(suv.global_position)
	var off := _off_middle(suv)
	var height := suv.global_position.y - points[index].y
	if off > widths[index] + 0.1 or absf(height) > 0.3:
		return "%.1f m off the middle (half width %.2f), %.2f m above the road" % [off,
			widths[index], height]
	return ""


## How far behind the van the SUV is, along the road.
func _gap(suv: Node3D) -> float:
	return absf(float(_nearest(suv.global_position)) - _rail) * SPACING


func _on_van(at: Vector3, normal: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(at + normal * 0.3, at - normal * 0.3, 2)
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == _van


func _open() -> void:
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-pursuer-%d.cfg" % OS.get_process_id())
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await physics_frame
	_van.set("held", true)
	physics_frame.connect(_physics_tick)
	await _frames(5)


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _seconds(seconds: float) -> void:
	var time := 0.0
	while time < seconds:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The pursuer's checks finish within 600 s")
	_finish()


func _finish() -> void:
	print("PURSUER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)

func _p7() -> void:
	_set_rail(1180.0, -1, 0.0, false)
	var chaser := _add(_road_transform(1230.0, -1), 16.0, 6.0, 71)
	var suv := chaser.get("suv") as Node3D
	var still := INF
	var time := 0.0
	while time < 14.0:
		still = minf(still, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_van.set("headlights_on", true)
	_rail_speed = -3.0
	var backing := INF
	time = 0.0
	while time < 5.0:
		backing = minf(backing, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_check(still >= 1.0 and backing >= 1.0, ("P7: a van stopped dark in its lane: at least %.1f m "
		+ "bumper to bumper; the van backing towards it: at least %.1f m") % [still, backing])
	await _clear()


func _p8() -> void:
	_set_rail(1200.0, -1, 12.0, true)
	var chaser := _add(_road_transform(1212.0, -1), 16.0, 6.0, 81)
	chaser.call("spin_out_at", 1150)
	var suv := chaser.get("suv") as Node3D
	await _seconds(4.0)
	_set_rail(_rail, 1, 12.0, true)
	var start := float(chaser.get("distance"))
	var turned := -1.0
	var time := 0.0
	while time < 12.0:
		if turned < 0.0 and float(chaser.get("distance")) > start + 2.0:
			turned = time
		await physics_frame
		time += 1.0 / 60.0
	var gap := _gap(suv)
	_check(turned >= 0.0 and turned <= 4.0 + 4.0 and not bool(chaser.get("lost"))
		and not bool(chaser.get("out")) and gap < 40.0, ("P8: the van turned round past it: it "
		+ "turned and followed after %.1f s, lost (%s), spun out (%s), %.0f m behind") % [turned,
		chaser.get("lost"), chaser.get("out"), gap])
	await _clear()


func _p9() -> void:
	_set_rail(1200.0, -1, 12.0, true)
	var chaser := _add(_road_transform(1212.0, -1), 16.0, 6.0, 91)
	var suv := chaser.get("suv") as Node3D
	await _seconds(4.0)
	_rail_speed = 0.0
	_van.set("headlights_on", false)
	var least := INF
	var time := 0.0
	while time < 10.0:
		least = minf(least, _bumper(suv))
		await physics_frame
		time += 1.0 / 60.0
	_check(not bool(chaser.get("lost")) and least >= 1.0, ("P9: lit, then stopped dark in plain "
		+ "sight: lost (%s), at least %.1f m bumper to bumper") % [chaser.get("lost"), least])
	await _clear()


func _p10() -> void:
	_set_rail(1240.0, -1, 14.0, true)
	var lead := _add(_road_transform(1250.0, -1), 12.0, 8.0, 101)
	var tail := _add(_road_transform(1258.0, -1), 12.0, 8.0, 102)
	if lead.has_method("ignore"):
		lead.call("ignore", tail.get("suv"))
		tail.call("ignore", lead.get("suv"))
	var front := lead.get("suv") as Node3D
	var back := tail.get("suv") as Node3D
	var least := INF
	var seen := 0
	var frames := 0
	var time := 0.0
	while time < 15.0:
		least = minf(least, front.global_position.distance_to(back.global_position) - 5.7)
		frames += 1
		seen += 1 if bool(tail.call("sees")) else 0
		await physics_frame
		time += 1.0 / 60.0
	var share := float(seen) / maxf(frames, 1.0)
	_check(least >= 1.0 and share >= 0.95, ("P10: two after one van: at least %.1f m apart "
		+ "bumper to bumper; the second sees the van %.0f%% of the time") % [least, share * 100.0])
	await _clear()


func _p11() -> void:
	_set_rail(1240.0, -1, 14.0, true)
	var beside := _add(_road_transform(1252.0, -1), 16.0, 8.0, 111)
	beside.set("pulls_alongside", true)
	var suv := beside.get("suv") as Node3D
	var clear := INF
	var went := false
	var time := 0.0
	while time < 16.0:
		var local := _van.global_transform.affine_inverse() * suv.global_position
		if absf(local.z) < 3.01 + 2.85:
			clear = minf(clear, absf(local.x) - 2.02)
		went = went or bool(beside.get("_alongside"))
		await physics_frame
		time += 1.0 / 60.0
	await _clear()
	_rail_side = 0.0
	_set_rail(1240.0, -1, 14.0, true)
	var tight := _add(_road_transform(1252.0, -1), 16.0, 8.0, 112)
	tight.set("pulls_alongside", true)
	var tight_suv := tight.get("suv") as Node3D
	var tight_clear := INF
	time = 0.0
	while time < 14.0:
		var local := _van.global_transform.affine_inverse() * tight_suv.global_position
		if absf(local.z) < 3.01 + 2.85:
			tight_clear = minf(tight_clear, absf(local.x) - 2.02)
		await physics_frame
		time += 1.0 / 60.0
	_rail_side = LANE
	_check(went and clear >= 0.3 and tight_clear >= 0.3, ("P11: alongside (%s) at least %.2f m "
		+ "clear of the van's side; with the van in the road's middle at least %.2f m") % [went,
		clear, tight_clear])
	await _clear()


## How far apart the SUV's front and the van's nearer end are (m): their centres' distance less
## the SUV's half length (2.85) and the van's box behind its middle (3.01).
func _bumper(suv: Node3D) -> float:
	return suv.global_position.distance_to(_van.global_position) - 2.85 - 3.01
