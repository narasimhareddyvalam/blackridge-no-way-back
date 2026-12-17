extends SceneTree
## Rework Plan C, Part 2, task 2 (spec §6.2 steps 9-15 and "The escape's rules"; §9.2): Mission 2's
## escape through the east warehouse's office block, from a stage 3 save (docked at door 3), with
## the real E and W (a rail only where the subject isn't the walk):
## O0 before the warning, from the drivers' room: the pallet's two men at work by it in their idle
##    clip, not frozen, none of the crew seeing Ethan nor hunting him.
## O1 E at the hatch hands the keys in: WAIT IN THE DRIVERS' ROOM; up the man door's stair, E opens
##    the door, in, E at the machine by the window gets a coffee; the window's scene (Plan D part
##    2) and the text come,
##    GET OUT OF THE DRIVERS' ROOM, and the pallet's two men walk to the room's door (within 4 s:
##    each first stands his patrol's pause, as at any point of his round).
## O4 still in the room when they reach its door: caught, and the escape again from the drivers'
##    room (in it, the keys in the cabinet, GET OUT OF THE DRIVERS' ROOM, the men back at the
##    pallet and coming again).
## O8 (the final review) both pallet men knocked out at the room's door: they catch no one there.
## O2 the men held: out of the room, GET UPSTAIRS TO THE OFFICE; up the stair, TAKE YOUR KEYS.
## O5 on the stair's landing, seen through the corridor's window by its man: he fires (his meter
##    at attack, shots).
## O9 (the final review) the keys are not offered through the corridor's wall, only in the office.
## O3 along the corridor, E at the cabinet takes the keys: GET DOWN TO YOUR VAN; E opens the fire
##    door, down the fire escape to the yard; (after O6) at the van E boards, DRIVE OUT, the gate
##    opens and out of it stage 4 is saved.
## O10 (the final review) the keys taken, inside by door 3 behind the van: no "Get in the van", E
##    boards nothing through the dock's wall, and the marker points to the stair, not the van.
## O6 caught by a yard guard after the fire escape (forced, as test_escape.gd does): the escape
##    again from the drivers' room, the keys back in the cabinet, the fire door shut.
## O7 a stage 3 reload starts at HAND IN YOUR KEYS, the van at door 3, the crew not hunting him,
##    the man door shut.

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const AT_DOOR_THREE := Transform3D(Basis(Vector3.UP, PI), Vector3(248.0, 0.1, 134.67))
const BY_THE_DOOR := Vector3(-2.0, 0.0, -0.5)
const KEY_HATCH := Vector3(245.0, 0.1, 132.6)
const STAIR_BELOW_THE_DOOR := Vector3(238.2, 0.02, 132.06)
const ROOM_DOOR := Vector3(237.2, 1.22, 125.3)
const UP_TO_THE_DOOR: Array[Vector3] = [Vector3(234.6, 0.0, 132.35)]
const TO_THE_MACHINE: Array[Vector3] = [Vector3(234.6, 0.0, 130.3), Vector3(237.25, 0.0, 127.67)]
const OUT_AND_UP: Array[Vector3] = [Vector3(237.2, 0.0, 126.9), Vector3(237.2, 0.0, 124.6),
	Vector3(237.6, 0.0, 118.22), Vector3(243.7, 0.0, 118.22)]
const TO_THE_CABINET: Array[Vector3] = [Vector3(243.87, 0.0, 117.0), Vector3(243.87, 0.0, 116.8),
	Vector3(236.07, 0.0, 116.8), Vector3(236.07, 0.0, 115.3), Vector3(234.0, 0.0, 115.2)]
const TO_THE_FIRE_DOOR: Array[Vector3] = [Vector3(233.2, 0.0, 111.0)]
const DOWN_THE_FIRE_ESCAPE: Array[Vector3] = [Vector3(231.4, 0.0, 111.0),
	Vector3(231.4, 0.0, 121.0)]
const BY_THE_CABINET := Vector3(234.0, 4.65, 115.2)
const CORRIDOR_MAN_AT := Vector3(241.0, 4.62, 116.8)
const THROUGH_THE_WALL := Vector3(234.0, 4.65, 116.8)
const INSIDE_BY_DOOR_THREE := Vector3(249.9, 1.25, 131.0)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _office: Node3D
var _house: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(420.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-office-escape-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_THREE)
	if _office == null or _cargo.get("crew") == null and not _has_crew_slot():
		for label in ["O1", "O4", "O2", "O5", "O3", "O6", "O3", "O7"]:
			_check(false, "%s: Mission 2 has no office block escape (no crew)" % label)
		_finish()
		return
	await _check_wait_and_warning()
	await _check_caught_in_the_room()
	await _check_knocked_out_at_the_door()
	await _check_out_and_up()
	await _check_corridor_man()
	await _check_keys_and_fire_escape()
	await _check_caught_in_the_yard()
	await _check_drive_out()
	await _start(STAGE_THREE)
	await _seconds(0.5)
	_check_reload()
	_finish()


func _has_crew_slot() -> bool:
	for property: Dictionary in _cargo.get_property_list():
		if String(property["name"]) == "crew":
			return true
	return false


func _start(save: String) -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	await process_frame
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(1.0)
	_driver = _app.get("driver")
	_cargo = _app.get("cargo")
	var compound := _app.get_node("IndustrialLoop").get("compound") as Node3D
	_office = compound.get("office_block") as Node3D
	_house = compound.get_node("WarehouseEast") as Node3D


func _check_wait_and_warning() -> void:
	var first := _objective()
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	_app.call("_stand_ethan", KEY_HATCH, KEY_HATCH + Vector3.FORWARD)
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)
	var asked := _objective()
	_app.call("_stand_ethan", STAIR_BELOW_THE_DOOR, STAIR_BELOW_THE_DOOR + Vector3.LEFT)
	await _seconds(0.3)
	await _walk(UP_TO_THE_DOOR, 12.0)
	var door_offered := String(_cargo.call("foot_action", _driver.global_position))
	await _press("interact")
	await _seconds(1.2)
	var opened := bool(_house.get("man_door_open"))
	await _walk(TO_THE_MACHINE, 12.0)
	var inside := bool(_office.call("in_drivers_room", _driver.global_position))
	await _check_before_the_warning()
	var coffee_offered := String(_cargo.call("foot_action", _driver.global_position))
	await _press("interact")
	await _seconds(0.3)
	_check(first == "HAND IN YOUR KEYS" and bool(_cargo.get("keys_handed_in"))
		and asked == "WAIT IN THE DRIVERS' ROOM" and door_offered == "Open the door" and opened
		and inside and coffee_offered == "Get a coffee", ("O1: %s; E at the hatch, %s; up the man "
		+ "door's stair E offered \"%s\", the door open (%s); in the room (%s), E at the machine "
		+ "offered \"%s\"") % [first, asked, door_offered, opened, inside, coffee_offered])
	var director := _app.get("cutscene") as Node
	var scene: Array = []
	var waited := 0.0
	while waited < 25.0 and String(_hud.call("text_message")).is_empty():
		if scene.is_empty() and bool(director.get("playing")):
			scene = director.call("shot_names")
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(0.2)
	var text := String(_hud.call("text_message"))
	var crew := _cargo.get("crew") as Node
	var before := _door_gap(crew)
	await _seconds(4.0)
	var after := _door_gap(crew)
	_check(scene.has("through_glass") and text.contains("They saw you")
		and _objective() == "GET OUT OF THE DRIVERS' ROOM" and before - after > 1.5,
		("O1: the window's scene (%s), the text (\"%s\"), %s, the pallet's two men coming to "
		+ "the room's door (%.1f m off, then %.1f m)") % [scene, text, _objective(), before,
		after])


func _check_before_the_warning() -> void:
	var crew := _cargo.get("crew") as Node
	await _seconds(1.0)
	var men: Array = crew.get("men")
	var players: Array[AnimationPlayer] = []
	var was: Array[float] = []
	for index in range(2):
		var player := (men[index] as Node).find_children("*", "AnimationPlayer", true, false)[0] \
			as AnimationPlayer
		players.append(player)
		was.append(player.current_animation_position)
	await _seconds(0.5)
	var idle := true
	for index in range(2):
		var player := players[index]
		idle = idle and (men[index] as Node3D).is_visible_in_tree() and player.is_playing() \
			and player.current_animation == "Idle" \
			and not is_equal_approx(player.current_animation_position, was[index])
	var unaware := not (crew.has_method("hunting") and bool(crew.call("hunting")))
	for man: Node in men:
		unaware = unaware and float((man.get("meter") as RefCounted).get("value")) == 0.0
	_check(idle and unaware, ("O0: before the warning the pallet's two men at work by it, their "
		+ "idle clip going on, not frozen (%s), the crew not seeing nor hunting Ethan in the room "
		+ "(%s)") % [idle, unaware])


func _check_caught_in_the_room() -> void:
	var crew := _cargo.get("crew") as Node
	var count := int(crew.get("caught_count"))
	await _until(func() -> bool: return int(crew.get("caught_count")) > count, 30.0)
	var caught := int(crew.get("caught_count")) > count
	await _seconds(3.0)
	var inside := bool(_office.call("in_drivers_room", _driver.global_position))
	var gap := _door_gap(crew)
	await _seconds(1.5)
	var coming := gap - _door_gap(crew)
	_check(caught and inside and not bool(_cargo.get("keys_taken"))
		and _objective() == "GET OUT OF THE DRIVERS' ROOM" and gap > 7.0 and coming > 0.8,
		("O4: still in the room as they reached its door, caught (%s); again in the room (%s), "
		+ "the keys in the cabinet, %s, the men back at the pallet (%.1f m off) and coming again "
		+ "(%.1f m closer)") % [caught, inside, _objective(), gap, coming])


func _check_knocked_out_at_the_door() -> void:
	var crew := _cargo.get("crew") as Node
	var men: Array = crew.get("men")
	var stops: Array = crew.get("AT_THE_ROOM")
	var count := int(crew.get("caught_count"))
	for index in range(2):
		var man := men[index] as Node3D
		var door: Vector3 = stops[index]
		var here: Array[Vector3] = [door]
		man.call("setup", Transform3D(Basis.looking_at(Vector3.LEFT, Vector3.UP), door), here)
		man.call("taken_down")
	await _seconds(1.5)
	var inside := bool(_office.call("in_drivers_room", _driver.global_position))
	var caught := int(crew.get("caught_count")) > count
	_check(inside and not caught, ("O8: both pallet men knocked out at the room's door, Ethan in "
		+ "the room (%s): caught by them %s") % [inside, caught])


func _check_out_and_up() -> void:
	_hold(true)
	await _walk(OUT_AND_UP.slice(0, 2), 10.0)
	await _seconds(0.3)
	var out := _objective()
	await _walk(OUT_AND_UP.slice(2), 30.0)
	await _seconds(0.3)
	var at := _driver.global_position
	_check(out == "GET UPSTAIRS TO THE OFFICE" and _objective() == "TAKE YOUR KEYS"
		and absf(at.y - 4.62) < 0.1, ("O2: out of the room, %s; up the stair (feet %.2f m), %s")
		% [out, at.y, _objective()])


func _check_corridor_man() -> void:
	var crew := _cargo.get("crew") as Node
	var man := (crew.get("men") as Array)[3] as Node3D
	var still: Array[Vector3] = [CORRIDOR_MAN_AT]
	man.call("setup", Transform3D(Basis.looking_at(Vector3.RIGHT, Vector3.UP), CORRIDOR_MAN_AT),
		still)
	man.set_physics_process(true)
	await _until(func() -> bool: return int(man.get("shots_fired")) > 0, 5.0)
	var state := String(man.get("state"))
	var sure := float((man.get("meter") as RefCounted).get("value"))
	var shots := int(man.get("shots_fired"))
	man.set_physics_process(false)
	_check(state == "attack" and shots > 0 and sure >= 0.5, ("O5: on the landing, seen through "
		+ "the corridor's window: its man %s, his meter %.2f, %d shot(s)") % [state, sure, shots])


func _check_keys_and_fire_escape() -> void:
	var landing := _driver.global_position
	_driver.global_position = THROUGH_THE_WALL
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)
	var through := String(_cargo.call("foot_action", _driver.global_position))
	_check(through != "Take your keys", ("O9: in the corridor behind the cabinet's wall, E offers "
		+ "\"%s\", not the keys") % through)
	_driver.global_position = landing + Vector3.UP * 0.05
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)
	await _walk(TO_THE_CABINET, 20.0)
	var offered := String(_cargo.call("foot_action", _driver.global_position))
	await _press("interact")
	await _seconds(0.3)
	var taken := bool(_cargo.get("keys_taken"))
	var asked := _objective()
	await _check_inside_with_the_keys()
	await _walk(TO_THE_FIRE_DOOR, 10.0)
	var fire_offered := String(_cargo.call("foot_action", _driver.global_position))
	await _press("interact")
	await _seconds(1.2)
	var opened := bool(_office.get("fire_door_open"))
	await _walk(DOWN_THE_FIRE_ESCAPE, 30.0)
	var at := _driver.global_position
	_check(offered == "Take your keys" and taken and asked == "GET DOWN TO YOUR VAN"
		and fire_offered == "Open the fire door" and opened and at.y < 0.15 and at.z > 119.5,
		("O3: E at the cabinet (\"%s\") takes the keys (%s): %s; E at the fire door (\"%s\") "
		+ "opens it (%s); down the fire escape to the yard (%.1f, %.1f, feet %.2f m)") % [offered,
		taken, asked, fire_offered, opened, at.x, at.z, at.y])


func _check_inside_with_the_keys() -> void:
	var cabinet := _driver.global_position
	_driver.global_position = INSIDE_BY_DOOR_THREE
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)
	var hint := String(_app.call("_hint", 0.0))
	var marker: Vector3 = _cargo.call("objective_target")
	await _press("interact")
	await _seconds(2.0)
	var boarded: bool = bool(_van.get("occupied")) or bool(_app.get("_boarding"))
	var to_van := Vector2(marker.x - _van.global_position.x, marker.z
		- _van.global_position.z).length()
	_check(hint != "E  Get in the van" and not boarded and to_van > 6.0, ("O10: the keys taken, "
		+ "inside by door 3: the prompt \"%s\", E boarded %s, the marker %.1f m from the van "
		+ "(%s)") % [hint, boarded, to_van, marker])
	_driver.global_position = cabinet + Vector3.UP * 0.05
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)


func _check_caught_in_the_yard() -> void:
	var escape := _cargo.get("escape") as Node
	escape.emit_signal("caught")
	await _seconds(3.5)
	var inside := bool(_office.call("in_drivers_room", _driver.global_position))
	_check(inside and not bool(_cargo.get("keys_taken")) and not bool(_office.get(
		"fire_door_open")) and _objective() == "GET OUT OF THE DRIVERS' ROOM", ("O6: caught in the "
		+ "yard, again in the drivers' room (%s), the keys back in the cabinet (taken: %s), the "
		+ "fire door shut (open: %s), %s") % [inside, _cargo.get("keys_taken"), _office.get(
		"fire_door_open"), _objective()])


func _check_drive_out() -> void:
	_hold(true)
	_driver.global_position = BY_THE_CABINET
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)
	var taken := bool(_cargo.get("keys_taken"))
	_driver.global_position = _van.to_global(BY_THE_DOOR) + Vector3.UP * 0.05
	_driver.velocity = Vector3.ZERO
	await _seconds(0.3)
	await _press("interact")
	await _until(func() -> bool: return _van.occupied and not bool(_app.get("_boarding")), 15.0)
	await _seconds(0.5)
	var asked := _objective()
	var compound := _app.get_node("IndustrialLoop").get("compound") as Node
	await _until(func() -> bool: return bool(compound.call("gate_open")), 15.0)
	var opened := bool(compound.call("gate_open"))
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), Vector3(198.75, 0.1, 158.0)))
	await _seconds(1.0)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	_check(taken and _van.occupied and asked == "DRIVE OUT" and opened
		and int(saved.get_value("cargo", "stage", -1)) == 4, ("O3: the keys again (%s), boards, "
		+ "%s, the gate open (%s), out of it stage %s saved") % [taken, asked, opened,
		saved.get_value("cargo", "stage", -1)])


func _check_reload() -> void:
	var crew := _cargo.get("crew") as Node
	var hunting := crew != null and crew.has_method("hunting") and bool(crew.call("hunting"))
	_check(_objective() == "HAND IN YOUR KEYS" and _van.global_position.distance_to(
		AT_DOOR_THREE.origin) < 0.5 and not hunting and not bool(_house.get("man_door_open")),
		("O7: a reload at stage 3: %s, the van at door 3, the crew hunting him %s, the man door "
		+ "open %s") % [_objective(), hunting, _house.get("man_door_open")])


## The nearer of the pallet's two men to the drivers' room's door, along the floor.
func _door_gap(crew: Node) -> float:
	var men: Array = crew.get("men")
	var nearest := INF
	for index in range(2):
		var at := (men[index] as Node3D).global_position
		nearest = minf(nearest, Vector2(at.x - ROOM_DOOR.x, at.z - ROOM_DOOR.z).length())
	return nearest


## The crew and the yard's patrols held still (true) or let go: their catch rules are
## test_escape.gd's and Assignment 9's; this test is about the mission's steps.
func _hold(held: bool) -> void:
	var crew := _cargo.get("crew") as Node
	for man: Node in crew.get("men"):
		man.set_physics_process(not held)
	var escape := _cargo.get("escape") as Node
	if escape != null:
		escape.set_physics_process(not held)
		for guard: Node in escape.get("guards"):
			guard.set_physics_process(not held)


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


## Walks Ethan with W toward each of `points` in turn, the mouse turning him, as a player does.
func _walk(points: Array[Vector3], limit: float) -> void:
	var time := 0.0
	Input.action_press("accelerate")
	for point in points:
		while _flat(point - _driver.global_position).length() > 0.35 and time < limit:
			_driver.call("look_toward", _flat(point - _driver.global_position).normalized())
			await physics_frame
			time += 1.0 / 60.0
	Input.action_release("accelerate")


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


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
	while not done.call() and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The office escape's checks finish within 420 s")
	_finish()


func _finish() -> void:
	print("OFFICE ESCAPE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
