extends SceneTree
## Rework Plan C, Part 3, task 3 (spec §6.2 steps 15-17, §9.2, §9.3): Mission 2's chase. On
## Mission 2's stage 3 save, his keys taken, Ethan in the van and the van out of the gate
## (stage 4):
## X1 two SUVs on the valley road behind it, lit, high beams on; LOSE THEM: "West on the valley
##    road to the Hill Road, and up the switchbacks."; HEALTH shows, the other meters don't.
## X2 a shot through the cab's glass costs 20 health and the HUD shows it; a shot into the body
##    costs none; both leave holes.
## X3 at 0 health, a fade, then the van at the gate with health 100, its holes cleared, two SUVs
##    behind it again, and LOSE THEM; R during the chase does the same, its health kept.
## X4 driven west, the first SUV spins out at the gas station and is out; the second falls back on
##    the Hill Road's hairpins. (Health is topped up on this run, as cost_ai.gd does, so a death
##    doesn't start the chase again.)
## X5 (2026-12-20: GO DARK moved from the viewpoint's lay-by to the forest track at the author's
##    word) deep in the forest track, stopped, lights off, out of its sight: the second SUV
##    passes, high beams on, they lose him, and PULL OVER AT THE BUS STOP follows; lights on
##    there, it finds him, and GO DARK stays; stopped dark on the viewpoint's open lay-by, it finds
##    him (since 2026-12-20 in its beams as it comes, not only on coming back: the author, of the
##    old lay-by, "its literally going past the van and it doesnt recognise because lights are
##    off? doesnt make sense"), and GO DARK stays.
## X6 the title and Continue at stage 4 leave no SUV behind and start one chase from the gate.
## X7 with the poster read, the chase's SUVs are gone.
## (Plan C part 3's final review:)
## X5 also: stopped dark in the road's middle at the viewpoint, the SUV stops behind without
##    touching him and finds him, GO DARK staying; the GO DARK marker stands at the forest track's
##    mouth (2026-12-20, as above).
## X8 driven out of the gate in the lane a van really uses (x 201), then west: both SUVs chase it
##    west, not lost, not spun out before the gas station.
## X9 holes on the van before the title are gone after Continue (and a windshield hit stars it
##    again), and after a New game.
## X10 on Continue at stage 4 no SUV stands in the yard behind the shut gate.
## X11 the lead's real shots from alongside star the windshield.
## The shots and placements here go through the mission's own pursuers (their aim and driving are
## test_pursuer.gd's).

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const OUTSIDE := Transform3D(Basis(Vector3.UP, PI), Vector3(198.75, 0.1, 160.0))
const SPACING := 2.0
const LANE := 1.4
const WEST := "West on the valley road to the Hill Road, and up the switchbacks."

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _road: RefCounted
var _rail := -1.0
var _rail_dir := -1
var _rail_speed := 0.0
var _rail_side := LANE
var _top_up := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(700.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-chase-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	await _out_of_the_gate()
	if not _cargo.has_method("retry_chase"):
		for label in ["X1", "X2", "X3", "X4", "X5", "X6", "X7"]:
			_check(false, "%s: Mission 2 has no chase (stage %d, objective %s)" % [label,
				int(_cargo.get("stage")), _objective()])
		_finish()
		return
	await _x1()
	await _x2_x3()
	await _x4()
	await _x5()
	await _x6()
	await _x10()
	await _x7()
	await _x8()
	await _x11()
	await _x9()
	_finish()


func _x1() -> void:
	_set_rail(1258.0, -1, 12.0, true)
	await _seconds(6.0)
	var chasers := _chasers()
	var lit := chasers.size() == 2
	var behind := chasers.size() == 2
	for chaser in chasers:
		var suv := chaser.get("suv") as Node3D
		lit = lit and bool(suv.get("lights_on")) and bool(suv.get("high_beams"))
		behind = behind and _nearest(suv.global_position) > floori(_rail)
	var meters: Vector3 = _hud.call("meters")
	_check(lit and behind and _objective() == "LOSE THEM" and _detail() == WEST
		and meters.is_equal_approx(Vector3(100.0, -1.0, -1.0)), ("X1: out of the gate, %d SUVs "
		+ "behind (%s), lit on high beams (%s); %s: %s; meters %s") % [chasers.size(), behind,
		lit, _objective(), _detail(), meters])


func _x2_x3() -> void:
	_rail = -1.0
	var look := _van.get_node("VanPresentation")
	look.call("clear_holes")
	var chaser: Node = _chasers()[0]
	var holes := int(look.call("holes"))
	chaser.emit_signal("fired", _van.global_transform * Vector3(-1.0, 1.5, -1.6),
		_van.global_basis * Vector3(-1.0, 0.0, 0.0), true)
	var after_glass := float(_cargo.get("chase_health"))
	await _frames(2)
	var shown: Vector3 = _hud.call("meters")
	chaser.emit_signal("fired", _van.global_transform * Vector3(-1.0, 1.0, 1.5),
		_van.global_basis * Vector3(-1.0, 0.0, 0.0), false)
	var after_body := float(_cargo.get("chase_health"))
	var marked := int(look.call("holes")) == holes + 2
	_check(is_equal_approx(after_glass, 80.0) and is_equal_approx(shown.x, 80.0)
		and is_equal_approx(after_body, 80.0) and marked, ("X2: through the glass health 100 -> "
		+ "%.0f (the HUD %.0f); into the body %.0f; two holes (%s)") % [after_glass, shown.x,
		after_body, marked])
	var before := _chasers()
	for shot in range(4):
		chaser.emit_signal("fired", _van.global_transform * Vector3(-1.0, 1.5, -1.6),
			_van.global_basis * Vector3(-1.0, 0.0, 0.0), true)
	await _until(func() -> bool: return _black() > 0.9, 4.0)
	var faded := _black() > 0.9
	await _until(func() -> bool: return _black() < 0.5, 6.0)
	var fresh := _chasers()
	var at_gate := _van.global_position.distance_to(OUTSIDE.origin) < 3.0
	var whole := is_equal_approx(float(_cargo.get("chase_health")), 100.0)
	var clean := int(look.call("holes")) == 0
	var new_ones := fresh.size() == 2 and not before.has(fresh[0])
	var again := faded and at_gate and whole and clean and new_ones and _objective() == "LOSE THEM"
	var parts := "at the gate %s, health whole %s, holes gone %s, new SUVs %s, %s" % [at_gate,
		whole, clean, new_ones, _objective()]
	chaser = fresh[0]
	for shot in range(2):
		chaser.emit_signal("fired", _van.global_transform * Vector3(-1.0, 1.5, -1.6),
			_van.global_basis * Vector3(-1.0, 0.0, 0.0), true)
	_set_rail(1240.0, -1, 0.0, true)
	await _frames(5)
	_rail = -1.0
	_app.call("_recover")
	await _seconds(2.0)
	var kept := is_equal_approx(float(_cargo.get("chase_health")), 60.0)
	var back := _van.global_position.distance_to(OUTSIDE.origin) < 3.0 and _chasers().size() == 2
	for each in _chasers():
		back = back and (each.get("suv") as Node3D).global_position.distance_to(
			OUTSIDE.origin) < 60.0
	_check(again and kept and back, ("X3: at 0 health a fade (%s), then %s; R at 60: health "
		+ "%.0f, at the gate with the SUVs near (%s)") % [faded, parts,
		float(_cargo.get("chase_health")), back])


func _x4() -> void:
	_cargo.call("retry_chase")
	await _frames(5)
	_top_up = true
	_set_rail(1258.0, -1, 20.0, true)
	var lead: Node = _chasers()[0]
	var tail: Node = _chasers()[1]
	var spun_at := -1
	var tail_in := -1.0
	var tail_out := -1.0
	var time := 0.0
	while time < 80.0 and tail_out < 0.0:
		if spun_at < 0 and bool(lead.get("out")):
			spun_at = _nearest((lead.get("suv") as Node3D).global_position)
		var tail_at := _nearest((tail.get("suv") as Node3D).global_position)
		if tail_in < 0.0 and tail_at <= 950:
			tail_in = _gap(tail)
		if tail_in >= 0.0 and tail_at <= 915:
			tail_out = _gap(tail)
		await physics_frame
		time += 1.0 / 60.0
	_top_up = false
	_check(spun_at >= 1150 and spun_at <= 1185 and tail_in >= 0.0 and tail_out - tail_in > 10.0,
		("X4: the first SUV spun out at sample %d (the gas station, 1168); the second's gap on "
		+ "the hairpins %.0f -> %.0f m") % [spun_at, tail_in, tail_out])


func _x5() -> void:
	var track := _app.get_node("IndustrialLoop").get("forest_track") as Node3D
	var dark := await _hidden_in_track(track, false)
	var lit := await _hidden_in_track(track, true)
	var open := await _at_viewpoint(false)
	var middle := await _at_viewpoint(false, 0.0)
	var marker: Vector3 = _cargo.call("objective_target")
	var mouth: Vector3 = track.get("mouth")
	var on_mouth := Vector2(marker.x - mouth.x, marker.z - mouth.z).length() < 1.5
	_check(dark[0] and dark[1] and lit[0] and lit[1] and open[0] and open[1] and middle[0]
		and middle[1] and on_mouth, ("X5: stopped dark deep in the forest track the SUV passed on "
		+ "high beams (%s) and PULL OVER followed (%s); lit there it found him (%s), GO DARK "
		+ "staying (%s); dark on the open lay-by it found him (%s), GO DARK staying "
		+ "(%s); dark in the road's middle it stopped short and found him (%s), GO DARK staying "
		+ "(%s); the marker at the track's mouth (%s)") % [dark[0], dark[1], lit[0], lit[1], open[0],
		open[1], middle[0], middle[1], on_mouth])


## The van stopped at the forest track's hideout, nose in, lights `lit`; 4.5 s on (the SUVs' memory
## of it at the gate gone) the second SUV comes up the road from 80 m back past the track's mouth,
## the first out; [passed on high beams (dark) or found him (lit), the objective right].
func _hidden_in_track(track: Node3D, lit: bool) -> Array:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail = -1.0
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
	_van.set("headlights_on", lit)
	await _seconds(4.5)
	var lead: Node = _chasers()[0]
	var tail: Node = _chasers()[1]
	var mouth: int = track.get("MOUTH_SAMPLE")
	lead.set("out", true)
	tail.set("_joining", false)
	tail.set("_dir", -1)
	tail.set("distance", (mouth + 40) * SPACING)
	tail.set("speed", 15.0)
	var passed := false
	var high := false
	var found := false
	var time := 0.0
	while time < 22.0 and is_instance_valid(tail):
		var suv := tail.get("suv") as Node3D
		passed = passed or float(tail.get("distance")) < (mouth - 20) * SPACING
		high = high or bool(suv.get("high_beams"))
		found = found or bool(tail.call("knows"))
		await physics_frame
		time += 1.0 / 60.0
	_rail_side = LANE
	if lit:
		return [found, _objective() == "GO DARK"]
	return [passed and high and not found, _objective() == "PULL OVER AT THE BUS STOP"]


## The van stopped at the viewpoint, `side` m right of the road's middle (its lay-by's outer edge
## by default), lights `lit`, the chase's second SUV 80 m back up the road coming down, the first
## out; [passed and, turned back, found him (dark on the open lay-by, 2026-12-20) or stopped
## short and fired (lit, or in the road), the objective right].
func _at_viewpoint(lit: bool, side: float = -4.0) -> Array:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail_side = side
	_set_rail(404.0, -1, 0.0, lit)
	var lead: Node = _chasers()[0]
	var tail: Node = _chasers()[1]
	lead.set("out", true)
	tail.set("_joining", false)
	tail.set("_dir", -1)
	tail.set("distance", 444.0 * SPACING)
	tail.set("speed", 15.0)
	var fired := [false]
	tail.connect("fired", func(_at: Vector3, _normal: Vector3, _glass: bool) -> void:
		fired[0] = true)
	var passed := false
	var high := false
	var least := INF
	var found := false
	var open := not lit and side <= -3.0
	var time := 0.0
	while time < (40.0 if open else 20.0) and (open or is_instance_valid(tail)):
		if is_instance_valid(tail):
			var suv := tail.get("suv") as Node3D
			passed = passed or float(tail.get("distance")) < 404.0 * SPACING - 10.0
			high = high or bool(suv.get("high_beams"))
			least = minf(least, suv.global_position.distance_to(_van.global_position) - 2.85 - 3.01)
		if passed or open:
			for chaser in _chasers():
				found = found or (chaser != lead and bool(chaser.call("knows")))
		_cargo.set("chase_health", 100.0)
		await physics_frame
		time += 1.0 / 60.0
	_rail_side = LANE
	if not open:
		return [fired[0] and not passed and least >= 1.0, _objective() == "GO DARK"]
	return [found, _objective() == "GO DARK"]


func _x6() -> void:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail = -1.0
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_begin")
	await _seconds(3.0)
	var count := 0
	var names: Array[String] = []
	for found in root.find_children("*", "AnimatableBody3D", true, false):
		if found.get_script() == load("res://features/vehicles/scripted_suv/scripted_suv.gd") \
				and not found.is_queued_for_deletion() and String(found.name).contains("Chasing"):
			count += 1
			names.append(String(found.name))
	var theirs: Array[String] = []
	for chaser in _chasers():
		var suv := chaser.get("suv") as Node
		theirs.append(String(suv.get_path()) if is_instance_valid(suv) else "freed")
	_check(count == 2 and _chasers().size() == 2 and int(_cargo.get("stage")) == 4, ("X6: after "
		+ "the title and Continue at stage 4, %d chasing SUVs in the world %s, %d pursuers %s") % [
		count, names, _chasers().size(), theirs])


func _x7() -> void:
	_cargo.set("poster_read", true)
	await _seconds(3.0)
	var count := 0
	for found in root.find_children("*", "AnimatableBody3D", true, false):
		if String(found.name).contains("Chasing") and not found.is_queued_for_deletion():
			count += 1
	_check(count == 0 and _chasers().is_empty(), "X7: with the poster read, %d SUVs left" % count)


func _out_of_the_gate(out_at: Transform3D = OUTSIDE) -> void:
	if _app != null:
		_rail = -1.0
		physics_frame.disconnect(_tick)
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_THREE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	await _frames(20)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_cargo = _app.get("cargo") as Node
	_road = _app.get_node("IndustrialLoop").get("road")
	physics_frame.connect(_tick)
	_cargo.set("keys_handed_in", true)
	_cargo.set("keys_taken", true)
	_cargo.set("_texted", true)
	_app.call("_enter_van")
	_van.set("held", true)
	_van.call("recover", out_at)
	await _until(func() -> bool: return int(_cargo.get("stage")) == 4, 6.0)


func _chasers() -> Array:
	var found: Array = []
	for chaser in _cargo.get("pursuers"):
		if is_instance_valid(chaser) and not (chaser as Node).is_queued_for_deletion():
			found.append(chaser)
	return found


func _tick() -> void:
	if _top_up:
		_cargo.set("chase_health", 100.0)
	if _rail < 0.0:
		return
	_rail += _rail_dir * _rail_speed / 60.0 / SPACING
	_van.call("recover", _road_transform(_rail, _rail_dir, _rail_side))


func _set_rail(at: float, dir: int, mps: float, lights: bool) -> void:
	_rail = at
	_rail_dir = dir
	_rail_speed = mps
	_van.set("headlights_on", lights)
	_van.call("recover", _road_transform(_rail, _rail_dir, _rail_side))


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
		if Vector2(points[index].x - at.x, points[index].z - at.z).length_squared() \
				< Vector2(points[best].x - at.x, points[best].z - at.z).length_squared():
			best = index
	return best


func _gap(chaser: Node) -> float:
	return absf(float(_nearest((chaser.get("suv") as Node3D).global_position)) - _rail) * SPACING


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _detail() -> String:
	return (_hud.get("_detail") as Label).text


func _black() -> float:
	return (_hud.get("_fade") as CanvasItem).modulate.a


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
	_check(false, "The chase's checks finish within 700 s")
	_finish()


func _finish() -> void:
	print("CHASE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)

func _x8() -> void:
	await _out_of_the_gate(Transform3D(Basis(Vector3.UP, PI), Vector3(201.0, 0.1, 152.5)))
	_set_rail(1259.0, -1, 14.0, true)
	await _seconds(10.0)
	var west := _chasers().size() == 2
	for chaser in _chasers():
		west = west and not bool(chaser.get("lost")) and not bool(chaser.get("out")) \
			and (chaser.get("suv") as Node3D).global_position.distance_to(
			_van.global_position) < 40.0
	_check(west and _objective() == "LOSE THEM", ("X8: out of the gate at x 201, then west: both "
		+ "SUVs within 40 m, chasing, neither lost nor spun out (%s); %s") % [west, _objective()])


func _x9() -> void:
	var look := _van.get_node("VanPresentation")
	_cargo.call("retry_chase")
	await _frames(5)
	_rail = -1.0
	var glass := look.get("_windshield") as Node3D
	look.call("add_hole", _van.global_transform * Vector3(-1.0, 1.0, 1.0),
		_van.global_basis * Vector3(-1.0, 0.0, 0.0), false)
	look.call("add_hole", glass.global_position, -_van.global_basis.z, true)
	var before := int(look.call("holes"))
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_begin")
	await _frames(5)
	var after_continue := int(look.call("holes"))
	look.call("add_hole", glass.global_position, -_van.global_basis.z, true)
	var starred_again := float((look.call("crack_state") as Dictionary).get("amount", 0.0)) > 0.0
	look.call("add_hole", _van.global_transform * Vector3(-1.0, 1.0, 1.0),
		_van.global_basis * Vector3(-1.0, 0.0, 0.0), false)
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_new_drive")
	await _seconds(1.0)
	var after_new := int(look.call("holes"))
	_check(before >= 1 and after_continue == 0 and starred_again and after_new == 0, ("X9: holes "
		+ "%d before the title, %d after Continue, a windshield hit stars it again (%s); %d after "
		+ "a New game") % [before, after_continue, starred_again, after_new])


func _x10() -> void:
	_cargo.call("retry_chase")
	await _frames(5)
	_rail = -1.0
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_begin")
	var inside := 0
	var time := 0.0
	while time < 4.0:
		for chaser in _chasers():
			var at := (chaser.get("suv") as Node3D).global_position
			if at.z < 147.0 and absf(at.x - 200.0) < 30.0:
				inside += 1
		await physics_frame
		time += 1.0 / 60.0
	_check(inside == 0, "X10: on Continue, no SUV in the yard behind the gate (%d frames)" % [
		inside])


func _x11() -> void:
	var look := _van.get_node("VanPresentation")
	_cargo.call("retry_chase")
	await _frames(5)
	look.call("clear_holes")
	_top_up = true
	_set_rail(1258.0, -1, 14.0, true)
	var starred := false
	var time := 0.0
	while time < 24.0 and not starred:
		starred = float((look.call("crack_state") as Dictionary).get("amount", 0.0)) > 0.0
		await physics_frame
		time += 1.0 / 60.0
	_top_up = false
	_rail = -1.0
	_check(starred, "X11: the lead's shots from alongside starred the windshield (%s)" % starred)
