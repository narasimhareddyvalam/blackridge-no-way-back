extends SceneTree
## Rework Plan C, Part 4, task 5 (spec §6.4 steps 6-7: "Block the road (the narrow stretch). Park
## across it, lights off, rain on the roof, and wait." "Blind them, then fight. As their men climb
## out, your high beams hit their eyes."). From Last Run's stage 2 save, past Maya's call, the race
## run on a rail through the back lots and the van backed round into the roadworks' chute, facing
## south, its lights off:
## B1 the roadblock's checkpoint saved (at = roadblock) and WAIT; the convoy comes, its lead's front
##    12 ± 1.5 m short of the van, the second 8 ± 1.5 m behind it; 1 s on four men are out walking
##    up: BLIND THEM.
## B2 high beams on (the beams' moment, rework Plan E part 2, played out first: E would skip it),
##    Ethan out of the van by E (the chute leaves a door to open) and stood 3 m in front of it:
##    every man in the glare sees 1 m at most and his meter doesn't rise; aiming, the HUD shows his
##    rounds (the final review: the roadblock's fight had no crosshair or rounds).
## B3 each man shot through the real fire input (before each shot Ethan stood where the rifle's
##    crosshair ray meets the man, as a player steps out from behind a car; the others hear the
##    shots and come): every man down and still lying where he fell, SEARCH THE CARS.
## B6 back to the title and Continue: the van in the chute facing south, its lights off, the convoy
##    coming, WAIT.
## B4 sitting in the van with the high beams on, he is caught within STAY_IN_VAN + LOOK_AWAY + 2 s
##    (20 s): the van back in the chute facing south, lights off, his health full, the men in their
##    cars, the convoy coming again; "They got you. Again at the roadworks."; the objective never
##    reads CUT THEM OFF on the way back.
## B2 (again) the beams on, then off: 3 s on, every man sees 25 m again.
## B5 the van facing north, the beams never used: the men come out, and Ethan on foot is fired on;
##    hit, the health meter shows his health (the final review: it read 100, the hangar's).
## B7 found by the playthrough: behind one of the men, unaware in the glare, E takes him down (the
##    roadblock's men are among the app's guards, as the wharf's and the hangar's are).

const STAGE_TWO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=2\n"
const LINE_Z := -10.0
const TO_THE_WORKS: Array[Vector3] = [Vector3(686.0, 0.0, 151.7), Vector3(782.0, 0.0, 151.7),
	Vector3(787.5, 0.0, 146.0), Vector3(787.5, 0.0, -34.0), Vector3(782.0, 0.0, -40.0),
	Vector3(730.0, 0.0, -40.0), Vector3(727.8, 0.0, -46.0), Vector3(727.8, 0.0, -108.0),
	Vector3(726.6, 0.0, -113.0), Vector3(724.4, 0.0, -110.0), Vector3(724.4, 0.0, -85.0)]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _run_mission: Node
var _rail := -1.0
var _rail_speed := 0.0
var _path: Array[Vector3] = []
var _lengths: Array[float] = []
var _failed_words: Array[String] = []
var _loaded := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-roadblock-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_save(STAGE_TWO)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_driver = _app.get("driver") as CharacterBody3D
	physics_frame.connect(_tick)
	await _continue()
	if _run_mission.get("roadblock") == null:
		for label in ["B1", "B2", "B3", "B6", "B4", "B2", "B5"]:
			_check(false, "%s: Last Run has no roadblock" % label)
		_finish()
		return
	_run_mission.connect("intercept_failed", func(words: String) -> void:
		_failed_words.append(words))
	await _to_the_works()
	await _blind_and_fight()
	await _sitting_in_the_van()
	await _facing_north()
	await _taken_down()
	_finish()


func _save(text: String) -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _continue() -> void:
	_rail = -1.0
	if _loaded:
		_app.call("_back_to_title")
		await _frames(5)
	_loaded = true
	_app.call("_begin")
	_run_mission = _app.get("run") as Node
	await _until(func() -> bool: return String(_run_mission.get("story")) != "" \
		and bool(_run_mission.get("active")), 8.0)
	await _frames(5)
	_failed_words.clear()


func _to_the_works() -> void:
	var phone := (_app.get("route") as Node).get("phone_call") as Node
	await _until(func() -> bool: return bool(phone.get("ringing_now")), 8.0)
	phone.call("stop")
	_run_mission.call("call_ended")
	_drive(TO_THE_WORKS, 13.0)
	await _until(func() -> bool: return _rail >= _lengths[-1] - 0.01, 60.0)
	_rail = -1.0
	_van.set("held", false)
	_van.set("headlights_on", false)
	_van.set("high_beams", false)
	await _until(func() -> bool: return String(_run_mission.get("story")) == "wait", 3.0)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	var at := String(saved.get_value("run", "at", ""))
	var waiting := _title()
	var pose: Transform3D = _run_mission.get("recovery_pose")
	var recovers_here := Vector2(pose.origin.x - 724.4, pose.origin.z + 85.0).length() < 1.0
	var convoy := _run_mission.get("convoy") as Node
	await _until(func() -> bool: return bool(convoy.get("stopped_short")) \
		and not bool(convoy.get("running")), 70.0)
	var suvs: Array = convoy.get("suvs")
	var lead := suvs[0] as Node3D
	var second := suvs[1] as Node3D
	var short := (lead.global_position.z - 2.85) - _van_south()
	var behind := (second.global_position.z - 2.85) - (lead.global_position.z + 2.85)
	await _seconds(1.3)
	var out := 0
	for man: Node3D in _men():
		if man.is_visible_in_tree() and String(man.get("state")) != "down":
			out += 1
	_check(at == "roadblock" and waiting == "WAIT" and recovers_here and absf(short - 12.0) <= 1.5
		and absf(behind - 8.0) <= 1.5 and out == 4 and _title() == "BLIND THEM", ("B1: saved at "
		+ "%s, %s, R recovering to the chute (%s); the lead %.1f m short of the van (12 ± 1.5), "
		+ "the second %.1f m behind it (8 ± 1.5); %d men out (4); %s") % [at, waiting,
		recovers_here, short, behind, out, _title()])


func _blind_and_fight() -> void:
	_van.set("headlights_on", true)
	_van.set("high_beams", true)
	var director := _app.get("cutscene") as Node
	await _until(func() -> bool: return bool(director.get("playing")), 1.0)
	await _until(func() -> bool: return not bool(director.get("playing")), 4.0)
	var ahead := -_van.global_basis.z
	await _press("interact")
	await _until(func() -> bool: return not bool(_van.get("occupied")) \
		and not bool(_app.get("_boarding")), 6.0)
	var got_out := not bool(_van.get("occupied"))
	var spot := _van.global_position + ahead * 5.5
	_app.call("_stand_ethan", spot, spot + ahead * 10.0)
	await _frames(3)
	var men := _men()
	var roadblock := _run_mission.get("roadblock") as Node
	var meters: Array[float] = []
	for man: Node3D in men:
		meters.append(float((man.get("meter") as RefCounted).get("value")))
	var worst_sight := 0.0
	var rose := false
	var glared := 0
	var time := 0.0
	while time < 2.5:
		await physics_frame
		time += 1.0 / 60.0
		var now := 0
		for index in range(men.size()):
			var man := men[index] as Node3D
			if not bool(roadblock.call("_in_the_glare", man)):
				continue
			now += 1
			worst_sight = maxf(worst_sight, float(man.get("sight_reach")))
			if float((man.get("meter") as RefCounted).get("value")) > meters[index] + 0.05:
				rose = true
		glared = maxi(glared, now)
	Input.action_press("aim")
	await _until(func() -> bool: return bool(_driver.call("can_fire")), 4.0)
	await _frames(3)
	var ammo := String((_app.get("hud") as Node).call("ammo_text"))
	_check(got_out and glared >= 3 and worst_sight <= 1.0 and not rose and ammo.contains("/"), (
		"B2: high beams on and Ethan out of the van by E (%s): %d men in the glare (3), they see "
		+ "%.1f m at most (1), their meters rose %s; aiming, the HUD shows his rounds (\"%s\")") % [
		got_out, glared, worst_sight, rose, ammo])
	for man: Node3D in men:
		for attempt in range(10):
			if String(man.get("state")) == "down":
				break
			await _line_on(man)
			await _press("fire")
			await _frames(15)
	Input.action_release("aim")
	await _frames(10)
	var down := 0
	var lying := 0
	for man: Node3D in men:
		if String(man.get("state")) == "down":
			down += 1
			if man.is_visible_in_tree():
				lying += 1
	_check(down == 4 and lying == 4 and _title() == "SEARCH THE CARS", ("B3: %d men down (4), "
		+ "%d of them still lying where they fell (4); %s") % [down, lying, _title()])


func _sitting_in_the_van() -> void:
	await _continue()
	var facing_south := (-_van.global_basis.z).z > 0.95
	var convoy := _run_mission.get("convoy") as Node
	var coming := bool(convoy.get("running"))
	_check(String(_run_mission.get("story")) == "wait" and facing_south and not bool(_van.get(
		"headlights_on")) and coming and Vector2(_van.global_position.x - 724.4,
		_van.global_position.z + 85.0).length() < 1.0, ("B6: continued at the roadblock: %s, the "
		+ "van in the chute (%s) facing south (%s), lights off (%s), the convoy coming (%s)") % [
		_run_mission.get("story"), _van.global_position, facing_south, not bool(_van.get(
		"headlights_on")), coming])
	await _until(func() -> bool: return _title() == "BLIND THEM", 30.0)
	_van.set("headlights_on", true)
	_van.set("high_beams", true)
	var time := 0.0
	while _failed_words.is_empty() and time < 24.0:
		await physics_frame
		time += 1.0 / 60.0
	var words := _failed_words.duplicate()
	var titles: Array[String] = []
	var settle := 0.0
	while settle < 4.0 and not (String(_run_mission.get("story")) == "wait" and settle > 1.0):
		if titles.is_empty() or titles[-1] != _title():
			titles.append(_title())
		await physics_frame
		settle += 1.0 / 60.0
	await _frames(5)
	var fight := (_run_mission.get("roadblock") as Node).get("fight") as Node
	var hidden := true
	for man: Node3D in _men():
		hidden = hidden and not man.is_visible_in_tree()
	var lead := (convoy.get("suvs") as Array)[0] as Node3D
	_check(words.size() == 1 and words[0] == "They got you. Again at the roadworks." and time
		<= 20.0 and (-_van.global_basis.z).z > 0.95 and not bool(_van.get("headlights_on"))
		and float(fight.get("health")) == 100.0 and hidden and bool(convoy.get("running"))
		and lead.global_position.z - _van_south() > 40.0 and not titles.has("CUT THEM OFF"), (
		"B4: in the van with the high beams on: %s after %.1f s (20); back facing south, lights "
		+ "off (%s), health %.0f, the men in their cars (%s), the convoy coming from %.0f m; the "
		+ "titles on the way back %s") % [words, time, not bool(_van.get("headlights_on")),
		float(fight.get("health")), hidden, lead.global_position.z - _van_south(), titles])
	await _until(func() -> bool: return _title() == "BLIND THEM", 30.0)
	_van.set("headlights_on", true)
	_van.set("high_beams", true)
	await _seconds(1.5)
	_van.set("headlights_on", false)
	_van.set("high_beams", false)
	await _seconds(3.2)
	var least := INF
	for man: Node3D in _men():
		least = minf(least, float(man.get("sight_reach")))
	_check(least >= 25.0, "B2: 3 s after the beams went off the men see %.1f m (25)" % least)


func _facing_north() -> void:
	await _continue()
	var at := _van.global_position
	_van.call("recover", Transform3D(Basis.IDENTITY, at))
	await _until(func() -> bool: return _title() == "BLIND THEM", 30.0)
	var out := _title() == "BLIND THEM"
	var ahead := -_van.global_basis.z
	var spot := _van.global_position - ahead * 5.0
	_app.call("_stand_ethan", spot, spot - ahead * 10.0)
	var fired := false
	var time := 0.0
	while not fired and time < 15.0:
		await physics_frame
		time += 1.0 / 60.0
		for man: Node3D in _men():
			fired = fired or int(man.get("shots_fired")) > 0
	var fight := (_run_mission.get("roadblock") as Node).get("fight") as Node
	await _until(func() -> bool: return float(fight.get("health")) < 100.0, 10.0)
	await _frames(3)
	var health := float(fight.get("health"))
	var shown: Vector3 = (_app.get("hud") as Node).call("meters")
	_check(out and fired and health < 100.0 and absf(shown.x - health) < 0.5, ("B5: facing north, "
		+ "no beams: the men out (%s), Ethan fired on after %.1f s (%s); hit, his health %.0f, "
		+ "the meter shows %.0f") % [out, time, fired, health, shown.x])


## Ethan stood where the crosshair reaches `man`: 6 m north of him, else round him 4 m off (in the
## chute or over its barriers, as a player steps out from behind a car), aimed at his chest, until
## the ray the rifle fires along (from the camera through the crosshair) meets him first.
func _line_on(man: Node3D) -> void:
	var target := man.global_position + Vector3.UP * 1.2
	var spots: Array[Vector3] = [man.global_position + Vector3(0.0, 0.0, -6.0)]
	for step in range(12):
		var angle := TAU * step / 12.0
		spots.append(man.global_position + Vector3(sin(angle), 0.0, -cos(angle)) * 4.0)
	var space := _van.get_world_3d().direct_space_state
	for spot in spots:
		var under := space.intersect_ray(PhysicsRayQueryParameters3D.create(spot + Vector3.UP
			* 2.0, spot + Vector3.DOWN * 2.0, 1, [_driver.get_rid()]))
		if under.is_empty() or (under.position as Vector3).y > 0.2:
			continue
		_app.call("_stand_ethan", spot, target)
		await _frames(3)
		_driver.call("aim_toward", target)
		await _frames(2)
		var camera := _driver.call("get_camera") as Camera3D
		var from := camera.global_position
		var query := PhysicsRayQueryParameters3D.create(from, from - camera.global_basis.z * 60.0,
			0xFFFFFFFF, [_driver.get_rid()])
		var hit := space.intersect_ray(query)
		if not hit.is_empty() and (hit["collider"] == man
				or (hit["collider"] as Node).get_parent() == man):
			return


func _taken_down() -> void:
	await _continue()
	await _until(func() -> bool: return _title() == "BLIND THEM", 30.0)
	_van.set("headlights_on", true)
	_van.set("high_beams", true)
	await _press("interact")
	await _until(func() -> bool: return not bool(_van.get("occupied")) \
		and not bool(_app.get("_boarding")), 6.0)
	var man := _men()[0] as Node3D
	var behind := man.global_position + man.global_basis.z * 0.9
	_app.call("_stand_ethan", behind, man.global_position)
	await _frames(3)
	var offered := String(_app.call("_foot_task"))
	await _press("interact")
	await _frames(40)
	var down := String(man.get("state")) == "down"
	_check(offered == String(_app.get("TAKE_DOWN")) and down, ("B7: behind one of the men in the "
		+ "glare, offered \"%s\"; E took him down (%s)") % [offered, down])


func _men() -> Array:
	var roadblock := _run_mission.get("roadblock") as Node
	return roadblock.get("men") if roadblock != null else []


func _title() -> String:
	return String(_run_mission.get("_title"))


## The van's southmost point (z).
func _van_south() -> float:
	var at := _van.global_position
	var ahead := -_van.global_basis.z
	return at.z + maxf(ahead.z * 2.52, -ahead.z * 3.01) + 0.0


func _drive(points: Array[Vector3], speed: float) -> void:
	_path.clear()
	_lengths.clear()
	var total := 0.0
	for index in range(points.size()):
		if index > 0:
			total += Vector2(points[index].x - points[index - 1].x, points[index].z
				- points[index - 1].z).length()
		_path.append(points[index])
		_lengths.append(total)
	_rail = 0.0
	_rail_speed = speed
	_van.set("held", true)


func _at(along: float) -> Transform3D:
	var index := 1
	while index < _path.size() - 1 and _lengths[index] < along:
		index += 1
	var span := maxf(_lengths[index] - _lengths[index - 1], 0.001)
	var at := _path[index - 1].lerp(_path[index], clampf((along - _lengths[index - 1]) / span,
		0.0, 1.0))
	var ahead := Vector3(_path[index].x - _path[index - 1].x, 0.0, _path[index].z
		- _path[index - 1].z).normalized()
	at.y = _ground(at)
	return Transform3D(Basis.looking_at(ahead, Vector3.UP), at + Vector3.UP * 0.1)


func _tick() -> void:
	if _rail < 0.0 or _path.is_empty():
		return
	_rail = minf(_rail + _rail_speed / 60.0, _lengths[-1])
	_van.call("recover", _at(_rail))


func _ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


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
	_check(false, "The roadblock's checks finish within 600 s")
	_finish()


func _finish() -> void:
	Input.action_release("aim")
	print("ROADBLOCK RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
