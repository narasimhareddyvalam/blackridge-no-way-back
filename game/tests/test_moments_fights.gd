extends SceneTree
## Rework Plan E, Part 2, task 2 (spec §6.3 step 11: "Moment: the van smashes out through the
## gate."; §6.4 step 7: "Moment: your high beams in the men's eyes, seen from their side."; §7.4).
## V5 Dead Freight's GET OUT (the leader's phone read), the van driven out at the wharf's gate:
##    within 8 m of it "the_wharf_gate" plays (2 s), the van in its frame and clear; the van holds
##    its line.
## V6 caught after it and back at the berth, GET OUT again and the van at the gate again: not
##    replayed.
## V7 at the roadblock, BLIND THEM, the high beams on: as the first man is dazzled "the_beams"
##    plays (2 s), from behind his shoulder (his head in its frame), the van's lamps in its frame
##    and clear.
## V8 a man dazzled again (the beams off 3.5 s, then on): not replayed.
## V5's camera also stands outside anything solid (the final review: a ray that starts inside a
## body sees no hit).
## V14 at BLIND THEM, each man at his car's door: wherever the beams' shot puts its camera behind
##     him, it stands outside anything solid with a clear way to the van's lamps (the final review:
##     for the men on the cars' right it stood inside their car), and at least one man has one (a
##     man the lead car hides from the lamps gets none).
## V9 over the gate's moment and the beams' (Ethan in the van, where no man can hurt him) the men
##    aren't frozen: the dazzled man in the beams' close shot goes on moving.

const STAGE_ZERO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"
const AT_ROADBLOCK := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=2\n" \
	+ "at=\"roadblock\"\n"
const GATE := Vector3(840.0, 0.0, 200.0)
const OUT := Basis(Vector3.UP, PI / 2.0)
const LAMPS := Vector3(0.0, 0.85, -2.52)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _director: Node
var _wharf_free := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-moments-f-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	await _wharf()
	await _beams()
	_finish()


func _open(save: String) -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_director = _app.get("cutscene") as Node
	_app.call("_begin")
	await _frames(10)


func _wharf() -> void:
	await _open(STAGE_ZERO)
	var run := _app.get("run") as Node
	run.set("station_step", "drive")
	var front := _app.get_node("IndustrialLoop").get("harbour_flats").get("waterfront") as Node3D
	var berth: Vector3 = front.get("berth")
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), berth + Vector3.UP * 0.1))
	await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	await _frames(70)
	await _press("interact")
	await _until(func() -> bool: return String(run.get("_title")) == "GET TO COVER", 10.0)
	await _until(func() -> bool: return bool(_director.get("playing")), 8.0)
	await _until(func() -> bool: return not bool(_director.get("playing")), 6.0)
	var ambush := run.get("ambush") as Node
	var men: Array = (ambush.get("fight") as Node).get("guards")
	var first := await _out_at_the_gate(ambush, men)
	_check(first[0] == ["the_wharf_gate"] and first[1] and first[2] and first[3] < 2.0, ("V5: "
		+ "driven out at the wharf's gate the moment plays (%s), the van in its frame (%s) and "
		+ "clear (%s), its heading held (off %.2f°)") % first.slice(0, 4))
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), berth + Vector3.UP * 0.1))
	_app.call("_caught_in_ambush")
	await _frames(60)
	var again := await _out_at_the_gate(ambush, men)
	_wharf_free = first[4]
	_check(again[0].is_empty(), "V6: caught, then out at the gate again: not replayed (shots %s)"
		% [again[0]])


## GET OUT (the phone read), the van 10 m inside the gate heading out at 3.5 m/s; what played, and
## how, until it has passed the gate's moment or 4 s.
func _out_at_the_gate(ambush: Node, men: Array) -> Array:
	ambush.set("phase", "phone")
	ambush.call("read_phone")
	_van.call("recover", Transform3D(OUT, GATE + Vector3(10.0, 0.1, 0.0)))
	await physics_frame
	_van.set("speed", 3.5)
	var names: Array = []
	var framed := false
	var clear := false
	var heading := _van.global_basis.z
	var worst_turn := 0.0
	var free := true
	var time := 0.0
	while time < 4.0:
		if bool(_director.get("playing")):
			if names.is_empty():
				names = _director.call("shot_names")
				var shot: Dictionary = (_director.get("_shots") as Array)[0]
				var view: Transform3D = shot["from"]
				framed = _in_frame(view, shot["fov"].x, _van.global_position + Vector3.UP)
				clear = _clear(view.origin, _van.global_position + Vector3.UP, _van) \
					and not _inside(view.origin)
			worst_turn = maxf(worst_turn, rad_to_deg(heading.angle_to(_van.global_basis.z)))
			for man: Node in men:
				free = free and man.can_process()
		elif not names.is_empty():
			break
		await physics_frame
		time += 1.0 / 60.0
	_van.call("recover", Transform3D(OUT, GATE + Vector3(14.0, 0.1, 0.0)))
	return [names, framed, clear, worst_turn, free]


func _beams() -> void:
	await _open(AT_ROADBLOCK)
	var run := _app.get("run") as Node
	await _until(func() -> bool: return String(run.get("_title")) == "BLIND THEM", 60.0)
	var roadblock := run.get("roadblock") as Node
	var men: Array = roadblock.get("men")
	var blocked: Array[int] = []
	var shots := 0
	for index in range(men.size()):
		var beams: Dictionary = roadblock.call("_beams_shot", men[index])
		if beams.is_empty():
			continue
		shots += 1
		var eye := (beams["from"] as Transform3D).origin
		if _inside(eye) or not _clear(eye, _van.to_global(LAMPS), _van):
			blocked.append(index)
	_van.set("headlights_on", true)
	_van.set("high_beams", true)
	var names: Array = []
	var lamps_framed := false
	var lamps_clear := false
	var his_head := false
	var free := true
	var time := 0.0
	while time < 6.0:
		if bool(_director.get("playing")):
			if names.is_empty():
				names = _director.call("shot_names")
				var shot: Dictionary = (_director.get("_shots") as Array)[0]
				var view: Transform3D = shot["from"]
				var lamps := _van.to_global(LAMPS)
				lamps_framed = _in_frame(view, shot["fov"].x, lamps)
				lamps_clear = _clear(view.origin, lamps, _van)
				var blind: Array = roadblock.get("_blind")
				for index in range(men.size()):
					if float(blind[index]) > 0.0:
						his_head = his_head or _in_frame(view, shot["fov"].x,
							(men[index] as Node3D).global_position + Vector3.UP * 1.6)
		if not names.is_empty() and bool(_director.get("playing")):
			for man: Node in men:
				free = free and man.can_process()
		elif not names.is_empty():
			break
		await physics_frame
		time += 1.0 / 60.0
	_check(names == ["the_beams"] and lamps_framed and lamps_clear and his_head, ("V7: as the "
		+ "first man is dazzled the moment plays (%s); the van's lamps in its frame (%s) and clear "
		+ "(%s), his head in its frame (%s)") % [names, lamps_framed, lamps_clear, his_head])
	_van.set("headlights_on", false)
	_van.set("high_beams", false)
	await _frames(int(3.5 * 60.0))
	_van.set("headlights_on", true)
	_van.set("high_beams", true)
	var dazzled := false
	var again: Array = []
	time = 0.0
	while time < 3.0:
		for value in roadblock.get("_blind"):
			dazzled = dazzled or float(value) > 0.0
		if bool(_director.get("playing")) and again.is_empty():
			again = _director.call("shot_names")
		await physics_frame
		time += 1.0 / 60.0
	_check(dazzled and not again.has("the_beams"), ("V8: dazzled again (%s), the moment not "
		+ "replayed (shots %s)") % [dazzled, again])
	_check(blocked.is_empty() and shots >= 1, ("V14: each man at his car's door, the beams' "
		+ "camera outside anything solid with a clear way to the lamps (blocked for men %s; %d "
		+ "of them with a shot)") % [blocked, shots])
	_check(_wharf_free and free, ("V9: the men not frozen over the gate's moment (%s) nor the "
		+ "beams' (%s)") % [_wharf_free, free])


## Whether the way from `eye` to `at` is clear of anything solid but `subject`'s own bodies.
func _clear(eye: Vector3, at: Vector3, subject: Node) -> bool:
	var skip: Array[RID] = []
	if subject is CollisionObject3D:
		skip.append((subject as CollisionObject3D).get_rid())
	for body: Node in subject.find_children("*", "CollisionObject3D", true, false):
		skip.append((body as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(eye, at, 1, skip)
	return _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Whether `at` lies inside anything solid (a ray that starts inside a body sees no hit).
func _inside(at: Vector3) -> bool:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = at
	return not _app.get_world_3d().direct_space_state.intersect_point(query, 1).is_empty()


func _in_frame(view: Transform3D, fov: float, at: Vector3) -> bool:
	var local := view.affine_inverse() * at
	if local.z >= -0.01:
		return false
	var half := tan(deg_to_rad(fov) / 2.0)
	return absf(local.y / -local.z) < half and absf(local.x / -local.z) < half * 16.0 / 9.0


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The fights' moment checks finish within 600 s")
	_finish()


func _finish() -> void:
	print("MOMENTS FIGHTS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
