extends SceneTree
## Rework Plan D, Part 2, task 1 (spec §6.2: "Cutscene, 8 s: through the glass, his pallet is opened:
## rifles in the timber. A man looks up and sees him."; §7.3: "Past the coffee cup, through the
## glass: below, men cut the wrap off the pallet; planks lift; rifles in foam. Long lens: a rifle
## lifted into the light. Reverse, from the floor up: a man looks up at Ethan's silhouette in the
## window. He points; others turn."). From a stage 3 save, the keys handed in and the coffee taken
## by E in the drivers' room:
## W1 after the wait the window's scene plays: its seven shots in story order (ethan_window,
##    through_glass, case_opened, long_lens, ethan_reacts, reverse, steps_back; test_window_story.gd
##    pins their order and what they show; changed 2026-12-20 from the three shots they grew from);
##    Ethan at the window; the crew's own men out of sight while its actors play; no caption.
## W2 played through: his pallet opened at door 3's bay with three rifles, the van unloaded; the
##    text, GET OUT OF THE DRIVERS' ROOM, the crew hunting him from its posts.
## W4 caught after it: back in the drivers' room, the scene not played again, the pallet still
##    opened.
## W5 a stage 3 reload: no opened pallet, his pallet back in the van, HAND IN YOUR KEYS.
## W3 skipped by E 1.5 s in: as W2.
## The final review's fixes:
## W0 before the scene, from the hand-in on: his pallet at the bay, closed, the van's load hidden, the
##    pallet's two facing it.
## W8 the shots show their subjects: in the reverse Ethan's head at the window clear of the load; the
##    long lens with the second man, who lifts the rifle, in its frame (changed 2026-12-20: it was
##    "no man in frame" while the rifle rose by itself, which it no longer does: his hands lift
##    it); through the glass the cup in frame and clear of the pane, the rifles' tops showing over
##    the case's near side.
## W7 R during the scene does nothing: it plays on, Ethan at the window, out of the van.
## W6 skipped during the lift (9.5 s in, changed from 4 s with the new timeline): the rifle back at
##    rest in its foam with the others.

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const PALLET := Vector3(248.15, 1.22, 125.3)
const AT_WINDOW := Vector3(237.6, 1.22, 129.6)
const SHOTS: Array[String] = ["ethan_window", "through_glass", "case_opened", "long_lens",
	"ethan_reacts", "reverse", "steps_back"]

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
	_check_before_the_scene()
	var playing := await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	_check_framing()
	await _check_scene(playing)
	await _until(func() -> bool: return not bool(_director.get("playing")), 25.0)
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
	await _start(STAGE_THREE)
	await _to_the_wait()
	await _until(func() -> bool: return bool(_director.get("playing")), 10.0)
	await _seconds(6.0)
	await _press("recover")
	await _seconds(1.0)
	var at := _driver.global_position
	var by_window := Vector2(at.x - AT_WINDOW.x, at.z - AT_WINDOW.z).length() < 0.4
	_check(bool(_director.get("playing")) and by_window and not _van.occupied, ("W7: R during the "
		+ "scene does nothing: still playing (%s), Ethan at the window (%s), in the van %s") % [
		_director.get("playing"), by_window, _van.occupied])
	await _seconds(2.5)
	await _press("interact")
	await _until(func() -> bool: return not bool(_director.get("playing")), 5.0)
	await _seconds(0.3)
	var rifles := _rest_heights()
	var at_rest := rifles.size() == 3 and absf(rifles.max() - rifles.min()) < 0.02
	_check(at_rest, "W6: skipped during the lift, the rifles all at rest in the foam (heights %s)"
		% [rifles])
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


func _check_before_the_scene() -> void:
	var closed := _cargo.get("closed_pallet") as Node3D
	var there := closed != null and is_instance_valid(closed) and Vector2(closed.global_position.x
		- PALLET.x, closed.global_position.z - PALLET.z).length() < 0.3
	var stack := _van_load()
	var hidden := stack == null or not stack.is_visible_in_tree()
	var facing := true
	var crew := _cargo.get("crew") as Node
	if crew != null:
		for index in range(2):
			var man := (crew.get("men") as Array)[index] as Node3D
			var ahead := -man.global_basis.z
			var to := PALLET - man.global_position
			facing = facing and Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) < 0.6 \
				and Vector2(ahead.x, ahead.z).angle_to(Vector2(to.x, to.z)) > -0.6
	_check(there and hidden and facing and crew != null, ("W0: before the scene his pallet stands "
		+ "closed at the bay (%s), the van's load hidden (%s), the pallet's two facing it (%s)") % [
		there, hidden, facing])


## Each shot shows what it is for (the final review): checked on the shots as played, the
## staging's own places, and the world's solid parts.
func _check_framing() -> void:
	var shots: Array = _director.get("_shots")
	var staging := _cargo.get("_window") as Node3D
	if shots.size() < 7 or staging == null:
		_check(false, "W8: the window's shots and staging to check (none)")
		return
	var head := Vector3(AT_WINDOW.x, 1.22 + 1.62, AT_WINDOW.z)
	var reverse: Dictionary = shots[5]
	var seen := true
	for key in ["from", "to"]:
		var eye := (reverse[key] as Transform3D).origin
		var query := PhysicsRayQueryParameters3D.create(eye, head, 1)
		seen = seen and _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
	var men: Array = staging.get("men")
	var lens: Dictionary = shots[3]
	var man_out := true
	for key in ["from", "to"]:
		man_out = man_out and _in_frame(lens[key], lens["fov"], (men[1] as Node3D)
			.global_position + Vector3.UP * 1.35)
	var glass: Dictionary = shots[1]
	var cup := staging.find_child("CoffeeCup", true, false) as Node3D
	var cup_seen := cup != null and _in_frame(glass["from"], glass["fov"], cup.global_position)
	var pane := 238.3 - 0.012
	var cup_clear := cup != null and cup.global_position.x + 0.05 < pane - 0.006
	var rifle := staging.get("rifle") as Node3D
	var showing := rifle != null and _over_the_side((glass["from"] as Transform3D).origin, rifle)
	_check(seen and man_out and cup_seen and cup_clear and showing, ("W8: in the reverse Ethan's "
		+ "head clear of the load (%s); the long lens with the man who lifts the rifle in frame (%s); through the glass "
		+ "the cup in frame (%s) and clear of the pane (%s), the rifles showing over the case's "
		+ "side (%s)") % [seen, man_out, cup_seen, cup_clear, showing])


## Whether `at` falls inside a shot's frame from `view` (its vertical field of view, 16:9).
func _in_frame(view: Transform3D, fov: Vector2, at: Vector3) -> bool:
	var local := view.affine_inverse() * at
	if local.z >= -0.01:
		return false
	var half := tan(deg_to_rad(fov.x) / 2.0)
	return absf(local.y / -local.z) < half and absf(local.x / -local.z) < half * 16.0 / 9.0


## Whether the top of `rifle` shows from `eye` over the near side of the case it lies in.
func _over_the_side(eye: Vector3, rifle: Node3D) -> bool:
	var holder := rifle.get_parent() as Node3D
	var top := rifle.global_position + Vector3.UP * 0.05
	var near_side: Node3D = null
	for side: Node in holder.find_children("CaseSide*", "Node3D", false, false):
		var node := side as Node3D
		if near_side == null or node.global_position.distance_to(eye) \
				< near_side.global_position.distance_to(eye):
			near_side = node
	if near_side == null:
		return false
	var box := ((near_side as MeshInstance3D).mesh as BoxMesh).size
	var plane_z := near_side.global_position.z
	if absf(top.z - eye.z) < 0.001:
		return false
	var share := (plane_z - eye.z) / (top.z - eye.z)
	var crossing := eye.lerp(top, share)
	return crossing.y > near_side.global_position.y + box.y / 2.0


func _rest_heights() -> Array:
	var opened := _cargo.get("opened_pallet") as Node3D
	var heights := []
	if opened != null and is_instance_valid(opened):
		for gun: Node in opened.find_children("Rifle*", "Node3D", true, false):
			heights.append((gun as Node3D).position.y)
	return heights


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
