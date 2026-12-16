extends SceneTree
## Mission 3's step 7: Lily and Adrian (docs/PHASE_BRIEF.md, 2026-11-22, #359-#360; GAME_STORY's
## Act V: "Ethan reaches Lily and ensures she is moved to safety. Adrian confronts Ethan ... Adrian
## attacks or draws a weapon; Ethan kills him while defending himself and protecting Lily"; N04's
## draft: Lily out to Maya first), re-pinned for the rework (C74: no hand-holding; R2 and R3, her
## hand and the lead, retired): on Last Run's stage 4 save Lily waits in the hangar's office; he
## kneels by her, drives her to the service gate, where she is already in Maya's car, and
## Adrian comes through the gate: a scene, his lines and theirs; then the standoff, played (spec
## §6.4, task 12, re-pinned for it): he draws; Ethan fires once. No gore: black, then his fall seen
## from far off. After it the story goes home (step 8).

const STAGE_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run_mission: Node
var _field: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-rescue-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	await _frames(30)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_driver = _app.get("driver") as CharacterBody3D
	_run_mission = _app.get("run") as Node
	_field = _app.get_node("IndustrialLoop").get("harbour_flats").get("airfield") as Node3D
	var lily := _run_mission.get("lily") as Node3D
	if lily == null:
		_check(false, "R1: Lily is in the hangar's office at stage 4 (none)")
		_finish()
		return
	_check_office(lily)
	await _check_scene(lily)
	_finish()


## R1: at stage 4, Lily in the office, the men gone; the van at the service gate, Maya there.
func _check_office(lily: Node3D) -> void:
	var office := _field.get("office") as Node3D
	var inside := office != null and lily.visible and _flat(lily.global_position,
		office.global_position) < 2.5
	var men := 0
	var encounter := _run_mission.get("encounter") as Node
	if encounter != null:
		for guard: Node3D in encounter.get("guards"):
			if guard.is_visible_in_tree():
				men += 1
	var gate: Vector3 = _field.get("service_gate")
	var maya := _run_mission.get("maya") as Node3D
	_check(inside and men == 0 and _flat(_van.global_position, gate) < 16.0 and maya.visible
		and _objective() == "FIND LILY", ("R1: stage 4: Lily in the office (%s), no man about (%d), "
		+ "the van at the service gate (%.1f m), Maya there (%s), FIND LILY (%s)") % [inside, men,
		_flat(_van.global_position, gate), maya.visible, _objective()])


## R2: by her, E takes her hand: she follows; TAKE LILY TO MAYA.
func _check_scene(lily: Node3D) -> void:
	var maya := _run_mission.get("maya") as Node3D
	var family_start := maya.global_position
	var away_before_draw := false
	var pause_checked := false
	var premature_shot := false
	var gun := (_run_mission.get("encounter") as Node).get("handgun") as Node
	var shots_before: int = gun.get("shots")
	await _to_the_gate_by_van(lily)
	if "--skip-retreat" in OS.get_cmdline_user_args():
		await _check_skip(lily, maya, family_start)
		return
	var waited := 0.0
	var played := false
	var adrian_seen := false
	while waited < 90.0 and String(_run_mission.get("story")) == "gate_scene":
		await physics_frame
		waited += 1.0 / 60.0
		var cutscene := _app.get("cutscene") as Node
		played = played or bool(cutscene.get("playing"))
		var adrian := _run_mission.get("adrian") as Node3D
		var scene_clock := float(_run_mission.get("_scene_clock"))
		if not pause_checked and scene_clock >= 20.0:
			await _press("pause")
			var maya_before := maya.global_position
			var lily_before := lily.global_position
			await _frames(20)
			_check(paused and maya.global_position.is_equal_approx(maya_before)
				and lily.global_position.is_equal_approx(lily_before),
				"R5: pausing the retreat freezes both Maya and Lily")
			await _press("pause")
			pause_checked = true
		premature_shot = premature_shot or int(gun.get("shots")) > shots_before
		adrian_seen = adrian_seen or (adrian != null and adrian.visible)
	var adrian := _run_mission.get("adrian") as Node3D
	var standoff := String(_run_mission.get("story")) == "standoff"
	waited = 0.0
	while waited < 15.0 and standoff and not (bool(adrian.get("drawn"))
			and float(adrian.get("_raise")) > 0.95):
		premature_shot = premature_shot or int(gun.get("shots")) > shots_before
		await physics_frame
		waited += 1.0 / 60.0
	var drew := bool(adrian.get("drawn"))
	away_before_draw = _flat(maya.global_position, family_start) > 5.5 and not lily.visible
	var car := _run_mission.get("maya_car") as Node3D
	var to_car := car.global_position - maya.global_position
	var ahead := Vector3(sin(maya.rotation.y), 0.0, cos(maya.rotation.y))
	var to_her_car := rad_to_deg(ahead.angle_to(Vector3(to_car.x, 0.0, to_car.z)))
	_driver.call("aim_toward", adrian.global_position + Vector3.UP * 1.3)
	await _frames(1)
	await _press("fire")
	var black := false
	waited = 0.0
	while waited < 20.0 and String(_run_mission.get("story")) != "home":
		var cutscene := _app.get("cutscene") as Node
		var film := cutscene.get("film") as Node
		black = black or (bool(cutscene.get("playing")) and (film.get("_black") as Control).visible)
		await physics_frame
		waited += 1.0 / 60.0
	await _frames(10)
	var with_maya := _flat(lily.global_position, maya.global_position) < 1.6
	_check(away_before_draw and not premature_shot and to_her_car < 35.0,
		("R6: Maya reaches the retreat before Adrian draws, Lily already in her car (C74: by a cut, "
		+ "no walk), Maya turned to it (%.0f degrees off; the Plan B review's I7); Ethan waits")
		% to_her_car)
	_check(played and adrian_seen and standoff and drew and black and bool(adrian.get("down"))
		and int(gun.get("shots")) == shots_before + 1 and with_maya
		and String(_run_mission.get("story")) == "home", ("R4: at Maya the scene plays (%s), "
		+ "Adrian comes (%s), the standoff (%s), he draws (%s), Ethan's one round (%d), black (%s), "
		+ "he is down (%s), Lily with Maya (%s), home (%s)") % [played, adrian_seen, standoff, drew,
		int(gun.get("shots")) - shots_before, black, adrian.get("down"), with_maya,
		_run_mission.get("story")])


func _check_skip(lily: Node3D, maya: Node3D, start: Vector3) -> void:
	var waited := 0.0
	while waited < 90.0:
		await physics_frame
		waited += 1.0 / 60.0
		if String(_run_mission.get("story")) == "gate_scene" \
				and float(_run_mission.get("_scene_clock")) >= 20.0:
			break
	_check(String(_run_mission.get("story")) == "gate_scene",
		"Skip fixture reaches the family's departure")
	await _press("interact")
	await _frames(10)
	_check(String(_run_mission.get("story")) == "standoff"
		and _flat(maya.global_position, start) > 5.5 and not lily.visible,
		"Skipping during departure: the standoff, Maya at the retreat, Lily in her car")


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("RESCUE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)


## The way to the gate since the rework (C74): kneel by Lily at the office door; then, at the wheel
## with her aboard, drive to the service gate and stop there, and the gate scene begins.
func _to_the_gate_by_van(lily: Node3D) -> void:
	_app.call("_stand_ethan", lily.global_position + Vector3(0.0, 0.0, -1.2), lily.global_position)
	await _frames(20)
	await _press("interact")
	var van := _app.get_node("FreightVan") as CharacterBody3D
	var waited := 0.0
	while not van.occupied and waited < 15.0:
		await physics_frame
		waited += 1.0 / 60.0
	var gate: Vector3 = (_run_mission.get("airfield") as Node).get("service_gate")
	van.call("recover", Transform3D(Basis.IDENTITY, gate + Vector3(0.0, 0.1, -6.0)))
	Input.action_press("handbrake")
	waited = 0.0
	while String(_run_mission.get("story")) != "gate_scene" and waited < 10.0:
		await physics_frame
		waited += 1.0 / 60.0
	Input.action_release("handbrake")
