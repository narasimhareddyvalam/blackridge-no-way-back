extends SceneTree
## Rework Plan C, Part 4, task 4 (spec §6.4 steps 4-5: "Answer Maya (phone, T): the convoy's
## route"; "Cut them off (the rail crossing) ... beat a freight train to the port rail crossing.
## The barriers drop and the train thunders between you and the convoy"; §13 "the train blocking
## the convoy"). Each check from Last Run's stage 2 save (the night begins at the viewpoint):
## R1 the phone rings MAYA, T answers, her lines play; ANSWER MAYA, then CUT THEM OFF once the call
##    has ended; no SUV shown and no train running before it.
## R2 the van driven through the back lots at 13 m/s from 40 m short of the junction crosses the
##    port line at the back crossing before the train's front, which then passes behind it; the
##    convoy's lead stands at the coastal crossing, its front at z -2 ± 1.5, the lamps flashing, and
##    south of the line while a car spans x 726; BLOCK THE ROAD.
## R3 driven the same way at 8 m/s, waiting at the back crossing for the train: the convoy goes
##    through the roadworks, "They're through.", and the race again from short of the junction.
## R4 the van stopped on the back crossing as the train comes, left to the physics (the final review:
##    a rail holding it pinned hid the train shoving it 210 m): "The train." before the train
##    reaches its body (or within a tick of it), the van moved under 0.3 m, and the race again.
## R5 the van following the convoy up the coastal road within 25 m for 2 s: "They saw you."; after
##    the retry two SUVs, the train back in the tunnel, every arm up and whole, the bells silent.
## R6 back to the title and Continue in the middle of the race: the night's start again, the phone
##    ringing, no SUV shown, no train running, every arm up.
## R7 driven along the east road from the loop's end, the convoy's SUVs first show where the van
##    can't see them, behind the cut's bank (the final review: they appeared in plain view).

const STAGE_TWO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=2\n"
const LINE_Z := -10.0
const LOTS: Array[Vector3] = [Vector3(686.0, 0.0, 151.7), Vector3(782.0, 0.0, 151.7),
	Vector3(787.5, 0.0, 146.0), Vector3(787.5, 0.0, -34.0), Vector3(782.0, 0.0, -40.0),
	Vector3(730.0, 0.0, -40.0), Vector3(727.6, 0.0, -46.0)]
const ONTO_CROSSING: Array[Vector3] = [Vector3(686.0, 0.0, 151.7), Vector3(782.0, 0.0, 151.7),
	Vector3(787.5, 0.0, 146.0), Vector3(787.5, 0.0, LINE_Z)]
const FOLLOWING: Array[Vector3] = [Vector3(727.6, 0.0, 158.0), Vector3(727.6, 0.0, 6.0)]
const EAST_ROAD: Array[Vector3] = [Vector3(612.0, 0.0, 151.7), Vector3(700.0, 0.0, 151.7)]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _run_mission: Node
var _phone: Node
var _rail := -1.0
var _rail_speed := 0.0
var _hold := false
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
	create_timer(720.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-race-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_TWO)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_phone = (_app.get("route") as Node).get("phone_call") as Node
	physics_frame.connect(_tick)
	await _night()
	if not _run_mission.has_signal("intercept_failed"):
		for label in ["R1", "R2", "R3", "R4", "R5", "R6"]:
			_check(false, "%s: Last Run has no intercept (story %s, title %s)" % [label,
				_run_mission.get("story"), _run_mission.get("_title")])
		_finish()
		return
	_run_mission.connect("intercept_failed", func(words: String) -> void:
		_failed_words.append(words))
	await _the_call()
	await _ahead_of_the_train()
	await _behind_the_train()
	await _on_the_rails()
	await _seen()
	await _reloaded()
	await _unseen_start()
	_finish()


## The stage 2 save continued: the night at the viewpoint.
func _night() -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_TWO)
	file.close()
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


func _the_call() -> void:
	var titled := String(_run_mission.get("_title"))
	await _until(func() -> bool: return bool(_phone.get("ringing_now")), 8.0)
	var rang := bool(_phone.get("ringing_now")) and String(_phone.get("caller")) == "MAYA"
	var quiet := not _any_suv_shown() and not _train_rolling()
	await _press("answer_call")
	await _frames(3)
	var talking := bool(_phone.get("talking")) or bool(_phone.get("active"))
	var during := String(_run_mission.get("_title"))
	await _until(func() -> bool: return not bool(_phone.get("active")), 60.0)
	await _frames(5)
	quiet = quiet and not _any_suv_shown() and not _train_rolling()
	var after := String(_run_mission.get("_title"))
	_check(rang and talking and during == "ANSWER MAYA" and after == "CUT THEM OFF" and quiet, (
		"R1: rang MAYA (%s), answered (%s); titles %s then %s, at first %s; no SUV, no train "
		+ "before (%s)") % [rang, talking, during, after, titled, quiet])


## Maya's call let ring, then ended: the race is the player's to start.
func _past_the_call() -> void:
	await _until(func() -> bool: return bool(_phone.get("ringing_now")), 8.0)
	_phone.call("stop")
	_run_mission.call("call_ended")
	await _frames(2)


func _ahead_of_the_train() -> void:
	await _night()
	await _past_the_call()
	var line := _line()
	var train := _train()
	var back := float(line.call("along_of", 786.0))
	var coastal := float(line.call("along_of", 726.0))
	_drive(LOTS, 13.0)
	var crossed_first := false
	var crossed := false
	var behind_after := false
	var lead_front := INF
	var lamps := false
	var lead_south := true
	var time := 0.0
	while time < 60.0:
		await physics_frame
		time += 1.0 / 60.0
		if train == null:
			train = _train()
			continue
		var front := float(train.get("front_along"))
		if not crossed and _van.global_position.z < LINE_Z - 2.0:
			crossed = true
			crossed_first = front < back
		if crossed and front > back + 10.0:
			behind_after = true
		var lead := _suv(0)
		if lead != null and front >= coastal and float(train.call("tail_along")) <= coastal:
			lead_front = lead.global_position.z - 2.85
			lamps = int(line.call("lamps_lit", 0)) != 0
			lead_south = lead_south and lead.global_position.z > LINE_Z
		if behind_after and lead_front != INF and _rail >= _lengths[-1] - 0.01:
			break
	var title := String(_run_mission.get("_title"))
	_check(crossed and crossed_first and behind_after and absf(lead_front + 2.0) <= 1.5 and lamps
		and lead_south and title == "BLOCK THE ROAD" and _failed_words.is_empty(), ("R2: over the "
		+ "back crossing before the train (%s, %s), the train past behind (%s); the lead's front "
		+ "at z %.1f (-2 ± 1.5), the lamps flashing (%s), south of the line (%s); %s; failed %s")
		% [crossed, crossed_first, behind_after, lead_front, lamps, lead_south, title,
		_failed_words])


func _behind_the_train() -> void:
	await _night()
	await _past_the_call()
	_drive(LOTS, 8.0)
	_hold = true
	await _until(func() -> bool: return not _failed_words.is_empty(), 100.0)
	_hold = false
	_rail = -1.0
	var words := _failed_words.duplicate()
	await _until(func() -> bool: return String(_run_mission.get("story")) == "to_lots", 6.0)
	await _frames(5)
	var back := String(_run_mission.get("story")) == "to_lots" and _van.global_position.x < 686.0
	_check(words.size() == 1 and words[0] == "They're through." and back, ("R3: behind the "
		+ "train the convoy went through (%s); the race again from short of the junction (%s, the "
		+ "van at x %.0f)") % [words, back, _van.global_position.x])


func _on_the_rails() -> void:
	await _night()
	await _past_the_call()
	var train := _train()
	_drive(ONTO_CROSSING, 13.0)
	await _until(func() -> bool: return _rail >= _lengths[-1] - 0.01, 30.0)
	_rail = -1.0
	var placed := _van.global_position
	var touched := -1
	var failed_at := -1
	var tick := 0
	var moved := 0.0
	while tick < 60 * 50 and failed_at < 0:
		await physics_frame
		tick += 1
		if train == null:
			train = _train()
			continue
		moved = maxf(moved, _flat(_van.global_position, placed))
		if touched < 0 and _footprint_hit(train):
			touched = tick
		if not _failed_words.is_empty():
			failed_at = tick
	var words := _failed_words.duplicate()
	await _until(func() -> bool: return String(_run_mission.get("story")) == "to_lots", 6.0)
	var lag := -1 if touched < 0 else failed_at - touched
	_check(words.size() >= 1 and words[0] == "The train." and lag <= 1 and moved < 0.3, ("R4: "
		+ "stopped on the crossing, left to the physics: %s, %s, the van moved %.2f m (0.3)") % [
		words, "before the train reached the van's body" if lag < 0 else "%d tick(s) after the "
		% lag + "train reached its body", moved])


## Whether any of the van's footprint (corners and sides) lies within the train's body.
func _footprint_hit(train: Node3D) -> bool:
	var ahead := -_van.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var right := ahead.cross(Vector3.UP)
	var at := _van.global_position
	for along in [2.52, 0.0, -3.01]:
		for side in [-1.0, 0.0, 1.0]:
			if bool(train.call("occupies", at + ahead * along + right * side, 0.0)):
				return true
	return false


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _seen() -> void:
	await _night()
	await _past_the_call()
	_drive(FOLLOWING, 11.0)
	await _until(func() -> bool: return not _failed_words.is_empty(), 40.0)
	_rail = -1.0
	var words := _failed_words.duplicate()
	await _until(func() -> bool: return String(_run_mission.get("story")) == "to_lots", 6.0)
	await _frames(10)
	var line := _line()
	var train := _train()
	var suvs := 0
	for found in root.find_children("*", "AnimatableBody3D", true, false):
		if String(found.name).begins_with("ConvoySuv"):
			suvs += 1
	var tunnel := train != null and not bool(train.get("rolling")) and float(train.get(
		"front_along")) <= float(line.call("along_of", 673.0))
	var whole := true
	var quiet := true
	for index in range(2):
		whole = whole and bool(line.call("gates_up", index)) and int(line.call("arms_broken",
			index)) == 0
		quiet = quiet and not bool(line.call("bell_playing", index)) and int(line.call(
			"lamps_lit", index)) == 0
	_check(words.size() >= 1 and words[0] == "They saw you." and suvs == 2 and tunnel and whole
		and quiet, ("R5: following too close: %s; after the retry %d convoy SUVs (2), the train in "
		+ "the tunnel (%s), every arm up and whole (%s), the bells and lamps quiet (%s)") % [words,
		suvs, tunnel, whole, quiet])


func _reloaded() -> void:
	await _night()
	await _past_the_call()
	_drive(LOTS, 13.0)
	await _seconds(6.0)
	var racing := String(_run_mission.get("story")) == "race" and _train_rolling()
	await _night()
	await _until(func() -> bool: return bool(_phone.get("ringing_now")), 8.0)
	var line := _line()
	var up := bool(line.call("gates_up", 0)) and bool(line.call("gates_up", 1))
	_check(racing and String(_run_mission.get("story")) == "call" and bool(_phone.get(
		"ringing_now")) and not _any_suv_shown() and not _train_rolling() and up, ("R6: reloaded "
		+ "mid-race (racing %s): story %s, the phone ringing (%s), an SUV shown (%s), the train "
		+ "running (%s), every arm up (%s)") % [racing, _run_mission.get("story"), _phone.get(
		"ringing_now"), _any_suv_shown(), _train_rolling(), up])


func _unseen_start() -> void:
	await _night()
	await _past_the_call()
	_drive(EAST_ROAD, 12.0)
	var shown_at := Vector3.INF
	var seen := false
	var time := 0.0
	while shown_at == Vector3.INF and time < 15.0:
		await physics_frame
		time += 1.0 / 60.0
		if _any_suv_shown():
			shown_at = _van.global_position
			var space := _van.get_world_3d().direct_space_state
			var eye := _van.global_position + Vector3.UP * 1.6
			for index in range(2):
				var suv := _suv(index)
				for lift in [1.0, 1.8]:
					var query := PhysicsRayQueryParameters3D.create(eye, suv.global_position
						+ Vector3.UP * float(lift), 1, [_van.get_rid(), (suv as CollisionObject3D)
						.get_rid()])
					if space.intersect_ray(query).is_empty():
						seen = true
	_rail = -1.0
	_check(shown_at != Vector3.INF and not seen, ("R7: the convoy first shown with the van at x "
		+ "%.0f, where it can see them: %s") % [shown_at.x, seen])


func _line() -> Node3D:
	return ((_app.get("world") as Node).get("harbour_flats") as Node).get("port_line") as Node3D


func _train() -> Node3D:
	return _run_mission.get("train") as Node3D


func _train_rolling() -> bool:
	var train := _train()
	return train != null and bool(train.get("rolling"))


func _suv(index: int) -> Node3D:
	var convoy := _run_mission.get("convoy") as Node
	if convoy == null:
		return null
	var suvs: Array = convoy.get("suvs")
	return suvs[index] as Node3D if suvs.size() > index else null


func _any_suv_shown() -> bool:
	for index in range(2):
		var suv := _suv(index)
		if suv != null and suv.is_visible_in_tree():
			return true
	return false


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


## Each tick the van set along the rail; holding short of the back crossing (`_hold`) while the
## train is near it or on it, as a driver waits.
func _tick() -> void:
	if _rail < 0.0 or _path.is_empty():
		return
	var next := minf(_rail + _rail_speed / 60.0, _lengths[-1])
	if _hold:
		var to := _at(next).origin
		var train := _train()
		var line := _line()
		if train != null and absf(to.x - 787.5) < 2.0 and to.z < LINE_Z + 7.0 \
				and to.z > LINE_Z - 4.0:
			var near := absf(float(train.get("front_along")) - float(line.call("along_of",
				786.0))) < 90.0 or bool(train.call("occupies", Vector3(787.5, 0.0, LINE_Z), 2.0)) \
				or not bool(line.call("gates_up", 1))
			if near:
				next = _rail
	_rail = next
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
	_check(false, "The race's checks finish within 720 s")
	_finish()


func _finish() -> void:
	print("RACE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
