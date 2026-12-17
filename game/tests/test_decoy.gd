extends SceneTree
## Rework Plan C, Part 4, task 6 (spec §6.4 steps 8-9: "Search the cars (each car): bags of cash
## and passports, but no Lily. A decoy. Moment: across the flats, the plane's propeller spins up."
## "Open the airfield gate (the keypad), with Maya's code."). From the roadblock's checkpoint (Last
## Run's stage 2, at roadblock), the convoy's men out:
## D2 E at a car's boot while a man is up shows no page.
## D1 every man down: SEARCH THE CARS; E at the lead car's boot shows a page with "CASH", at the
##    second's (the first page closed by E, as a player does) one with "PASSPORTS"; each once.
## D3 both searched: Ethan's line; the PC-12's engine running, its propeller turning within 6 s;
##    Maya's text, from MAYA, about the hangar; THE SERVICE GATE. (Since Plan E part 1 the second
##    page is closed by E, as a player does, and the propeller's moment plays out before.)
## D4 at the service gate E keys the code: the gate opens (it slides 5 m at 0.6 m/s), stage 3
##    saved, GET INTO THE HANGAR at once, Maya not at the gate, and the van recovered (R, or a
##    death in the hangar) comes back to the gate, not to the roadblock (the final review); Lily
##    found (stage 4), Maya by her car at the gate.
## D5 an old stage 3 save: GET INTO THE HANGAR, Maya not at the gate.

const AT_ROADBLOCK := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=2\nat=\"roadblock\"\n"
const STAGE_THREE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run_mission: Node
var _texts: Array = []
var _lines: Array = []
var _loaded := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-decoy-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	_save(AT_ROADBLOCK)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_driver = _app.get("driver") as CharacterBody3D
	_hud = _app.get("hud") as CanvasLayer
	await _continue()
	var roadblock := _run_mission.get("roadblock") as Node
	if roadblock == null or not roadblock.has_method("car_at"):
		for label in ["D2", "D1", "D3", "D4", "D5"]:
			_check(false, "%s: the roadblock has no cars to search" % label)
		_finish()
		return
	_run_mission.connect("text_received", func(sender: String, words: String) -> void:
		_texts.append([sender, words]))
	_run_mission.connect("lines_due", func(lines: Array) -> void: _lines.append_array(lines))
	await _the_cars(roadblock)
	await _the_gate()
	await _old_save()
	_finish()


func _save(text: String) -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _continue() -> void:
	if _loaded:
		_app.call("_back_to_title")
		await _frames(5)
	_loaded = true
	_app.call("_begin")
	_run_mission = _app.get("run") as Node
	await _until(func() -> bool: return String(_run_mission.get("story")) != "" \
		and bool(_run_mission.get("active")), 8.0)
	await _frames(5)


func _the_cars(roadblock: Node) -> void:
	await _until(func() -> bool: return _title() == "BLIND THEM", 40.0)
	var suvs: Array = (_run_mission.get("convoy") as Node).get("suvs")
	var lead := suvs[0] as Node3D
	var second := suvs[1] as Node3D
	var boot := _boot(lead)
	_app.call("_stand_ethan", boot, lead.global_position)
	await _frames(3)
	var offered_early := String(_run_mission.call("foot_action", _driver.global_position))
	await _press("interact")
	await _frames(5)
	var page_early := bool(_hud.call("document_visible"))
	_check(offered_early == "" and not page_early, ("D2: by the lead car's boot with its men up: "
		+ "offered \"%s\", a page shown %s") % [offered_early, page_early])
	for man: Node3D in roadblock.get("men"):
		man.call("shot", man.global_position + Vector3.UP * 1.65, _driver.global_position)
	await _until(func() -> bool: return _title() == "SEARCH THE CARS", 5.0)
	var searching := _title()
	_app.call("_stand_ethan", _boot(lead), lead.global_position)
	await _frames(3)
	var offered := String(_run_mission.call("foot_action", _driver.global_position))
	await _press("interact")
	await _frames(5)
	var first := String(_hud.call("document_text")) if bool(_hud.call("document_visible")) else ""
	var again := String(_run_mission.call("foot_action", _driver.global_position))
	await _press("interact")
	await _frames(5)
	_app.call("_stand_ethan", _boot(second), second.global_position)
	await _frames(3)
	await _press("interact")
	await _frames(5)
	var other := String(_hud.call("document_text")) if bool(_hud.call("document_visible")) else ""
	var cash := first.to_upper().contains("CASH")
	var passports := other.to_upper().contains("PASSPORTS")
	_check(searching == "SEARCH THE CARS" and offered == "Search the car" and cash and again == ""
		and passports, ("D1: %s; offered \"%s\"; the lead's page has CASH (%s), not offered "
		+ "again (\"%s\"); E closes it; the second's has PASSPORTS (%s)") % [searching, offered,
		cash, again, passports])
	var field := _run_mission.get("airfield") as Node
	await _press("interact")
	var director := _app.get("cutscene") as Node
	await _until(func() -> bool: return bool(director.get("playing")), 2.0)
	await _until(func() -> bool: return not bool(director.get("playing")), 5.0)
	await _seconds(3.0)
	var running := bool(field.get("engine_running"))
	var turning := float(field.call("propeller_turning"))
	var told := false
	for text: Array in _texts:
		told = told or (String(text[0]) == "MAYA" and String(text[1]).to_lower().contains("hangar"))
	var spoke := false
	for line: Array in _lines:
		spoke = spoke or String(line[0]) == "ETHAN"
	var lying := 0
	for man: Node3D in roadblock.get("men"):
		if man.is_visible_in_tree():
			lying += 1
	_check(spoke and running and turning >= 0.9 and told and _title() == "THE SERVICE GATE"
		and lying == 4, ("D3: Ethan's line (%s); the PC-12's engine running (%s), its propeller at "
		+ "%.2f of its turn (0.9); Maya's text about the hangar (%s); %s; the men still lying "
		+ "there (%d of 4)") % [spoke, running, turning, told, _title(), lying])


func _the_gate() -> void:
	var field := _run_mission.get("airfield") as Node3D
	var gate: Vector3 = field.get("service_gate")
	var at := gate + Vector3(0.0, 0.0, 8.0)
	at.y = _ground(at) + 0.1
	_van.call("recover", Transform3D(Basis.IDENTITY, at))
	_app.call("_enter_van")
	await _frames(20)
	var wanted := bool(_run_mission.call("wants_interact"))
	await _press("interact")
	await _until(func() -> bool: return bool(field.call("service_open")), 12.0)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	var maya := _run_mission.get("maya") as Node3D
	var maya_there := maya != null and maya.visible and _flat(maya.global_position, gate) < 12.0
	_run_mission.call("recover")
	await _frames(3)
	var back := _flat(_van.global_position, gate)
	_check(wanted and bool(field.call("service_open")) and int(saved.get_value("run", "stage",
		-1)) == 3 and _title() == "GET INTO THE HANGAR" and not maya_there and back < 16.0, ("D4: "
		+ "E keyed the code (%s): the gate open (%s), stage %s saved, %s, Maya at the gate %s; "
		+ "recovered, the van %.0f m from the gate (16)") % [wanted, field.call("service_open"),
		saved.get_value("run", "stage", -1), _title(), maya_there, back])
	var door: Vector3 = field.get("office_door")
	var encounter := _run_mission.get("encounter") as Node
	encounter.call("set_running", false)
	_app.call("_stand_ethan", door + Vector3(0.0, 0.0, 0.8), door)
	await _until(func() -> bool: return String(_run_mission.get("story")) == "lily", 6.0)
	await _frames(5)
	maya_there = maya != null and maya.visible and _flat(maya.global_position, gate) < 12.0
	_check(String(_run_mission.get("story")) == "lily" and maya_there, ("D4: Lily found (%s), "
		+ "Maya by her car at the gate (%s)") % [_run_mission.get("story"), maya_there])


func _old_save() -> void:
	_save(STAGE_THREE)
	await _continue()
	await _frames(20)
	var field := _run_mission.get("airfield") as Node3D
	var gate: Vector3 = field.get("service_gate")
	var maya := _run_mission.get("maya") as Node3D
	var maya_there := maya != null and maya.visible and _flat(maya.global_position, gate) < 12.0
	_check(_title() == "GET INTO THE HANGAR" and not maya_there, ("D5: an old stage 3 save: %s, "
		+ "Maya at the gate %s") % [_title(), maya_there])


## Where Ethan stands to open an SUV's boot: a metre behind its tail.
func _boot(suv: Node3D) -> Vector3:
	return suv.global_transform * Vector3(0.0, 0.0, 2.85 + 1.0)


func _title() -> String:
	return String(_run_mission.get("_title"))


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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
	_check(false, "The decoy's checks finish within 400 s")
	_finish()


func _finish() -> void:
	print("DECOY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
