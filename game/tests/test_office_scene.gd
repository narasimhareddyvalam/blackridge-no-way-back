extends SceneTree
## Rework Plan D, Part 2, task 2 (spec §7.3, M4 the hangar office: "From inside the office at Lily's
## height: the door opens, Ethan's silhouette against the hangar lights. The minder raises her hands
## and backs to the wall. Lily on a chair with her backpack, seen past Ethan's legs. He kneels, his
## back to us, her face in the desk lamp: 'I'm your Uncle Ethan. Your mom sent me.' Fade."; the
## clips plan's fallbacks for kneeling and a seated Lily). From Last Run's stage 4 save:
## H1 E by Lily plays the office scene: its shots door, minder, past_his_legs and the_line; the
##    minder there, Lily by the chair with her backpack, the desk lamp lit, his line spoken; then at
##    the wheel with Lily aboard, GET LILY OUT, the staging gone.
## H3 a stage 4 reload: the office staged afresh as Lily is found (one staging, nothing left from
##    the first time, the minder there before E), FIND LILY; E by her plays it again.
## H2 skipped by E: at the wheel with Lily aboard, GET LILY OUT, the staging gone.
## The final review's fixes:
## H4 each shot shows its subject: the door shot Ethan in the doorway, past his legs Lily, the line
##    her face, nothing solid (the office's walls, its props, Ethan himself) between.
## H5 the scene's fade ends in black kept until he is at the wheel, then fades up: no frame of play.
## H6 the minder's cap hidden (a stand-in from the compound guard's model).
## H7 the desk, the chairs, the minder and the door's leaf solid.

const STAGE_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"
const SHOTS: Array[String] = ["door", "minder", "past_his_legs", "the_line"]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _run_mission: Node
var _director: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-office-scene-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	await _check_played()
	await _start()
	var stagings := _run_mission.find_children("OfficeScene*", "Node3D", false, false).size()
	var waiting := _run_mission.get_node_or_null("OfficeScene") as Node3D
	var minder_before := waiting != null and waiting.find_child("Minder", true, false) != null
	_check(stagings == 1 and minder_before and _objective() == "FIND LILY", ("H3: a stage 4 "
		+ "reload: the office staged afresh (%d staging), the minder there before E (%s), %s") % [
		stagings, minder_before, _objective()])
	await _kneel()
	var playing := await _until(func() -> bool: return bool(_director.get("playing")), 5.0)
	var again := playing and _run_mission.get_node_or_null("OfficeScene") != null
	_check(again, "H3: E by her plays it again (%s)" % again)
	await _seconds(1.5)
	await _press("interact")
	await _until(func() -> bool: return _van.occupied and not bool(_app.get("_boarding")), 10.0)
	await _seconds(0.5)
	_check(_van.occupied and _objective() == "GET LILY OUT"
		and _run_mission.get_node_or_null("OfficeScene") == null, ("H2: skipped by E: at the "
		+ "wheel (%s), %s, the staging gone (%s)") % [_van.occupied, _objective(),
		_run_mission.get_node_or_null("OfficeScene") == null])
	_finish()


func _start() -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	await process_frame
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(1.5)
	_run_mission = _app.get("run")
	_director = _app.get("cutscene") as Node


## Ethan by Lily in the office, E: "Kneel by her".
func _kneel() -> void:
	var lily := _run_mission.get("lily") as Node3D
	_app.call("_stand_ethan", lily.global_position + Vector3(0.0, 0.0, -1.2), lily.global_position)
	await _seconds(0.4)
	await _press("interact")


func _check_played() -> void:
	_check_props()
	await _kneel()
	var playing := await _until(func() -> bool: return bool(_director.get("playing")), 5.0)
	await _seconds(0.3)
	_check_subjects()
	var names: Array = _director.call("shot_names") if playing else []
	var scene := _run_mission.get_node_or_null("OfficeScene") as Node3D
	var minder := scene.find_child("Minder", true, false) as Node3D if scene != null else null
	var lamp := scene.find_child("DeskLamp", true, false) as Light3D if scene != null else null
	var pack := scene.find_child("Backpack", true, false) as Node3D if scene != null else null
	var chair := scene.find_child("Chair", true, false) as Node3D if scene != null else null
	var lily := _run_mission.get("lily") as Node3D
	var by_chair := chair != null and lily.is_visible_in_tree() and Vector2(lily.global_position.x
		- chair.global_position.x, lily.global_position.z - chair.global_position.z).length() < 0.9
	var has_minder := minder != null
	var lamp_lit := lamp != null and lamp.visible and lamp.light_energy > 0.0
	var has_pack := pack != null
	var said := ""
	var waited := 0.0
	while bool(_director.get("playing")) and waited < 20.0:
		var line := String(_hud.call("subtitle"))
		if line.contains("Uncle Ethan"):
			said = line
		await physics_frame
		waited += 1.0 / 60.0
	var fade := _hud.get("_fade") as CanvasItem
	var darkest := 1.0
	waited = 0.0
	while not (_van.occupied and not bool(_app.get("_boarding"))) and waited < 10.0:
		darkest = minf(darkest, fade.modulate.a)
		await process_frame
		waited += 1.0 / 60.0
	await _seconds(1.5)
	var lit := fade.modulate.a < 0.5
	_check(darkest > 0.99 and lit, ("H5: the fade ends in black kept until he is at the wheel (the "
		+ "least cover %.2f), then fades up (%s)") % [darkest, lit])
	await _seconds(0.5)
	var gone := _run_mission.get_node_or_null("OfficeScene") == null
	_check(playing and names == SHOTS and has_minder and lamp_lit and has_pack and by_chair
		and said.contains("Uncle Ethan") and _van.occupied and _objective() == "GET LILY OUT"
		and gone, ("H1: E by Lily plays the office scene (%s): shots %s; the minder (%s), Lily by "
		+ "the chair (%s) with her backpack (%s), the desk lamp lit (%s); his line (\"%s\"); then "
		+ "at the wheel (%s), %s, the staging gone (%s)") % [playing, names, has_minder, by_chair,
		has_pack, lamp_lit, said, _van.occupied, _objective(), gone])


## Before the scene: the minder's cap hidden; the desk, the chairs, the minder and the leaf solid.
func _check_props() -> void:
	var scene := _run_mission.get_node_or_null("OfficeScene") as Node3D
	if scene == null:
		_check(false, "H6/H7: the office staged before E (none)")
		return
	var minder := scene.find_child("Minder", true, false) as Node3D
	var capped := false
	for found in minder.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		for index in range(mesh.mesh.get_surface_count()):
			var material := mesh.mesh.surface_get_material(index)
			if material != null and String(material.resource_name).to_lower().contains("hat"):
				var over := mesh.get_surface_override_material(index) as BaseMaterial3D
				capped = capped or over == null or over.albedo_color.a > 0.01
	_check(not capped, "H6: the minder's cap hidden (shown: %s)" % capped)
	var space := _app.get_world_3d().direct_space_state
	var solid := {}
	for label in ["Desk", "Chair", "MinderChair", "Minder", "OfficeDoorLeaf"]:
		var node := scene.find_child(label, true, false) as Node3D
		var at := node.global_position if node != null else Vector3.ZERO
		if label == "OfficeDoorLeaf":
			at = node.to_global(Vector3(-0.46, 0.0, 0.0))
		var probe := PhysicsPointQueryParameters3D.new()
		probe.position = Vector3(at.x, (_run_mission.get("lily") as Node3D).global_position.y + 0.5,
			at.z) if label != "Desk" else at
		probe.collision_mask = 1
		solid[label] = node != null and not space.intersect_point(probe).is_empty()
	var all_solid := solid.values().all(func(value: bool) -> bool: return value)
	_check(all_solid, "H7: solid: %s" % [solid])


## Each shot's subject clear of anything solid between it and the camera (the office's walls, the
## props, Ethan's body).
func _check_subjects() -> void:
	var shots: Array = _director.get("_shots")
	var scene := _run_mission.get_node_or_null("OfficeScene") as Node3D
	var lily := _run_mission.get("lily") as Node3D
	var driver := _app.get("driver") as CharacterBody3D
	if shots.size() < 4 or scene == null:
		_check(false, "H4: the office's shots to check (none)")
		return
	var space := _app.get_world_3d().direct_space_state
	var subjects := {"door": [driver.global_position + Vector3.UP * 1.3, 1, [driver.get_rid()]],
		"past_his_legs": [lily.global_position + Vector3.UP * 0.8, 1 | 4, []],
		"the_line": [lily.global_position + Vector3.UP * 1.05, 1 | 4, []]}
	var blocked := []
	for shot: Dictionary in shots:
		if not subjects.has(shot["name"]):
			continue
		var subject: Array = subjects[shot["name"]]
		for key in ["from", "to"]:
			var eye := (shot[key] as Transform3D).origin
			var skip: Array[RID] = []
			skip.assign(subject[2])
			var query := PhysicsRayQueryParameters3D.create(eye, subject[0], int(subject[1]), skip)
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				blocked.append("%s/%s: %s" % [shot["name"], key, (hit["collider"] as Node).name])
	_check(blocked.is_empty(), "H4: each shot shows its subject (blocked: %s)" % [blocked])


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
	_check(false, "The office scene's checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("OFFICE SCENE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
