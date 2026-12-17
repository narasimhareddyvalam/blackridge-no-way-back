extends SceneTree
## Rework Plan D, Part 2, task 1 (spec §6.2: "Cutscene, 8 s: through the glass, his pallet is opened:
## rifles in the timber. A man looks up and sees him."; §7.3: "Past the coffee cup, through the
## glass: below, men cut the wrap off the pallet; planks lift; rifles in foam. Long lens: a rifle
## lifted into the light. Reverse, from the floor up: a man looks up at Ethan's silhouette in the
## window. He points; others turn."). From a stage 3 save, the keys handed in and the coffee taken
## by E in the drivers' room:
## W1 after the wait the window's scene plays: its shots through_glass, long_lens and reverse; Ethan
##    at the window; the crew's own men out of sight while its actors play; no caption.
## W2 played through: his pallet opened at door 3's bay with three rifles, the van unloaded; the
##    text, GET OUT OF THE DRIVERS' ROOM, the crew hunting him from its posts.
## W4 caught after it: back in the drivers' room, the scene not played again, the pallet still
##    opened.
## W5 a stage 3 reload: no opened pallet, his pallet back in the van, HAND IN YOUR KEYS.
## W3 skipped by E 1.5 s in: as W2.

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const PALLET := Vector3(248.15, 1.22, 125.3)
const AT_WINDOW := Vector3(237.6, 1.22, 129.6)
const SHOTS: Array[String] = ["through_glass", "long_lens", "reverse"]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _director: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(420.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-window-scene-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_THREE)
	await _to_the_wait()
	var playing := await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	await _check_scene(playing)
	await _until(func() -> bool: return not bool(_director.get("playing")), 15.0)
	await _seconds(0.5)
	_check_after("W2: played through")
	await _check_caught_after()
	await _start(STAGE_THREE)
	await _seconds(0.5)
	_check_reload()
	await _to_the_wait()
	await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	await _seconds(1.5)
	await _press("interact")
	await _until(func() -> bool: return not bool(_director.get("playing")), 5.0)
	await _seconds(0.5)
	_check_after("W3: skipped by E")
	_finish()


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
	_director = _app.get("cutscene") as Node


## Out of the van by E, the keys in at the hatch by E, into the drivers' room and a coffee by E.
func _to_the_wait() -> void:
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	_put(_cargo.get("KEY_HATCH"))
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)
	var room: Vector3 = _cargo.get("DRIVERS_ROOM")
	_put(Vector3(room.x, float(_cargo.get("ROOM_FLOOR")), room.z))
	await _seconds(0.3)
	_put(_cargo.get("COFFEE"))
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)


func _check_scene(playing: bool) -> void:
	await _seconds(0.5)
	var names: Array = _director.call("shot_names") if playing else []
	var at := _driver.global_position
	var by_window := Vector2(at.x - AT_WINDOW.x, at.z - AT_WINDOW.z).length() < 0.4
	var crew := _cargo.get("crew") as Node
	var hidden := crew != null
	if crew != null:
		for man: Node3D in crew.get("men"):
			hidden = hidden and not man.is_visible_in_tree()
	var said := String(_hud.call("subtitle"))
	_check(playing and names == SHOTS and by_window and hidden and not said.contains("Rifles"),
		("W1: after the wait the window's scene plays (%s): shots %s; Ethan at the window (%s, "
		+ "%.1f, %.1f); the crew's men out of sight (%s); no caption (\"%s\")") % [playing, names,
		by_window, at.x, at.z, hidden, said])


func _check_after(label: String) -> void:
	var opened := _cargo.get("opened_pallet") as Node3D
	var there := opened != null and is_instance_valid(opened) and Vector2(opened.global_position.x
		- PALLET.x, opened.global_position.z - PALLET.z).length() < 0.3
	var rifles := opened.find_children("Rifle*", "Node3D", true, false).size() if there else 0
	var stack := _van_load()
	var unloaded := stack == null or not stack.is_visible_in_tree()
	var text := String(_hud.call("text_message"))
	var crew := _cargo.get("crew") as Node
	var hunting := crew != null and bool(crew.call("hunting"))
	_check(there and rifles >= 3 and unloaded and text.contains("They saw you")
		and _objective() == "GET OUT OF THE DRIVERS' ROOM" and hunting, ("%s: his pallet opened "
		+ "at door 3's bay (%s) with %d rifles, the van unloaded (%s); the text (\"%s\"), %s, the "
		+ "crew hunting him (%s)") % [label, there, rifles, unloaded, text, _objective(), hunting])


func _check_caught_after() -> void:
	var escape := _cargo.get("escape") as Node
	escape.emit_signal("caught")
	await _seconds(3.5)
	var inside := bool((_app.get_node("IndustrialLoop").get("compound").get("office_block")
		as Node).call("in_drivers_room", _driver.global_position))
	var replayed := false
	for frame in range(120):
		replayed = replayed or bool(_director.get("playing"))
		await physics_frame
	var opened := _cargo.get("opened_pallet") as Node3D
	var still := opened != null and is_instance_valid(opened)
	_check(inside and not replayed and still and _objective() == "GET OUT OF THE DRIVERS' ROOM",
		("W4: caught after it, back in the drivers' room (%s), the scene not played again (played: "
		+ "%s), the pallet still opened (%s), %s") % [inside, replayed, still, _objective()])


func _check_reload() -> void:
	var opened := _cargo.get("opened_pallet") as Node3D
	var none := opened == null or not is_instance_valid(opened)
	var stack := _van_load()
	var loaded := stack != null and stack.is_visible_in_tree()
	_check(none and loaded and _objective() == "HAND IN YOUR KEYS", ("W5: a stage 3 reload: no "
		+ "opened pallet (%s), his pallet in the van (%s), %s") % [none, loaded, _objective()])


## His pallet in the van's hold, as the pallet jack stowed it.
func _van_load() -> Node3D:
	var shed := _app.get_node("IndustrialLoop").get("transfer_shed") as Node
	return (shed.get("pallet_jack") as Node).call("in_van") as Node3D


func _put(at: Vector3) -> void:
	_driver.global_position = Vector3(at.x, at.y + 0.05, at.z)
	_driver.velocity = Vector3.ZERO


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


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


func _until(done: Callable, limit: float) -> bool:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0
	return bool(done.call())


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The window scene's checks finish within 420 s")
	_finish()


func _finish() -> void:
	print("WINDOW SCENE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
