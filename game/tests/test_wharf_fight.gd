extends SceneTree
## Rework Plan C, Part 1, task 4 (spec §6.3, tasks 6-11; docs/superpowers/plans/2026-12-16-rework-c1-set-pieces.md):
## Dead Freight's ambush, the designed fight. Stopped in berth 2, the trap closes in a cutscene: the
## SUVs swing in and box the van, the men step out.
## A6 skipped early, its beats still happen: the SUVs' lights on, the men out, the glass cracked.
## A1 GET TO COVER, unarmed, the van boxed in by the SUVs.
## A7 staying in the van, he is shot: back in the van at the berth, unarmed, the floodlights on,
##    GET TO COVER, the cutscene not played again.
## A2 out of the van, the floodlights go off one by one, the masts' rain with them; the men see less
##    in the dark; TAKE ONE DOWN.
## A3 a takedown from behind gives him the man's gun, full; FIGHT YOUR WAY OUT.
## A8 with the man's gun, aimed and fired as a player does (aim held, fire pressed), his rounds put
##    the leader down; one of the hangar's men, placed within hearing (they share only the gun),
##    stays calm, for his encounter isn't running (Plan C part 1's final review, Important 4).
## A4 the leader down, CHECK HIS PHONE: E on him reads the "M" thread, Maya's number; GET OUT.
## A5 in the van and out through the gate, the fight is over and stage 1 is saved.
## The men are held still while Ethan is placed (labelled placements; how they see and decide is
## the Assignment 9 tests').

const STAGE_ZERO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"
const GATE := Vector3(840.0, 0.0, 200.0)
const BY_THE_DOOR := Vector3(-2.0, 0.0, -0.5)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run: Node
var _front: Node3D
var _berth: Vector3


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-wharf-fight-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	var ambush := _run.get("ambush") as Node
	await _until(func() -> bool: return _phase() == "scene", 5.0)
	var director := _app.get("cutscene") as Node
	var played := bool(director.get("playing"))
	await _frames(90)
	await _press("interact")
	await _frames(10)
	var fight := ambush.get("fight") as Node if ambush.get("fight") != null else null
	var suvs: Array = ambush.get("suvs")
	var lit := suvs.size() == 2 and suvs.all(func(suv: Node3D) -> bool:
		return bool(suv.get("lights_on")))
	var men: Array = fight.get("guards") if fight != null else []
	var out := men.size() >= 4 and men.all(func(man: Node3D) -> bool: return man.visible)
	var crack := float((_van.get_node("VanPresentation").call("crack_state") as Dictionary)[
		"amount"])
	_check(played and lit and out and crack > 0.1, ("A6: skipped early, the trap's beats still "
		+ "happen: SUVs lit (%s), the men out (%d, %s), the glass cracked (%.2f)") % [lit,
		men.size(), out, crack])
	if fight == null:
		_finish()
		return
	var gun := fight.get("handgun") as Node
	var boxed := suvs.all(func(suv: Node3D) -> bool:
		return suv.global_position.distance_to(_van.global_position) < 13.0)
	_check(_phase() == "cover" and _objective() == "GET TO COVER" and not bool(gun.get("armed"))
		and boxed and _van.occupied, ("A1: GET TO COVER (%s, %s), unarmed (%s), the van boxed in "
		+ "by the SUVs (%s)") % [_phase(), _objective(), not bool(gun.get("armed")), boxed])
	await _check_stay_in_van(ambush, fight, director)
	await _check_lights_die(fight)
	await _check_takedown(fight, gun)
	await _check_fire(ambush, gun)
	await _check_phone(ambush)
	await _check_out()
	_finish()


func _check_stay_in_van(ambush: Node, fight: Node, director: Node) -> void:
	var caught := await _until(func() -> bool: return int(ambush.get("caught_count")) >= 1, 12.0)
	var replayed := false
	var time := 0.0
	while time < 6.0 and not (_phase() == "cover" and _van.occupied):
		replayed = replayed or bool(director.get("playing"))
		await physics_frame
		time += 1.0 / 60.0
	await _frames(20)
	var gun := fight.get("handgun") as Node
	var floods := int(_front.call("lit_floods"))
	var all_floods := int(_front.call("flood_count"))
	_check(caught and _van.occupied and _flat(_van.global_position, _berth) < 4.0
		and not bool(gun.get("armed")) and floods == all_floods and _objective() == "GET TO COVER"
		and not replayed and is_equal_approx(float(fight.get("health")), 100.0),
		("A7: staying in the van he is shot (%s): back in it at the berth (%.1f m), unarmed, the "
		+ "floodlights on (%d of %d), GET TO COVER (%s), health %.0f, no cutscene (%s)") % [caught,
		_flat(_van.global_position, _berth), floods, all_floods, _objective(),
		float(fight.get("health")), not replayed])


func _check_lights_die(fight: Node) -> void:
	_hold(fight)
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	_hold(fight)
	var last := int(_front.call("lit_floods"))
	var steps: Array[int] = []
	var time := 0.0
	while time < 20.0 and last > 0:
		await physics_frame
		time += 1.0 / 60.0
		var now := int(_front.call("lit_floods"))
		if now != last:
			steps.append(last - now)
			last = now
	await _frames(10)
	var one_by_one := not steps.is_empty() and steps.all(func(step: int) -> bool:
		return step == 1)
	var rain_lit := bool(_front.call("rain_lit"))
	var men: Array = fight.get("guards")
	var dark := men.all(func(man: Node3D) -> bool: return float(man.get("sight_reach")) < 15.0)
	_check(last == 0 and one_by_one and not rain_lit and dark and _objective() == "TAKE ONE DOWN",
		("A2: the floodlights go off one by one (%d steps of one: %s, %d lit), the masts' rain with "
		+ "them (rain lit %s), the men see less in the dark (%s); TAKE ONE DOWN (%s)") % [
		steps.size(), one_by_one, last, rain_lit, dark, _objective()])


func _check_takedown(fight: Node, gun: Node) -> void:
	var man := (fight.get("guards") as Array)[1] as Node3D
	await _stand(man.global_position + man.global_basis.z, man.global_position)
	var offered := String(_app.call("_foot_task"))
	await _press("interact")
	await _frames(20)
	_check(offered == "Take him down" and String(man.get("state")) == "down"
		and bool(gun.get("armed")) and int(gun.get("magazine")) == 30
		and _objective() == "FIGHT YOUR WAY OUT", ("A3: behind one of them (\"%s\"), E takes him "
		+ "down (%s) and his gun (armed %s, %d rounds); FIGHT YOUR WAY OUT (%s)") % [offered,
		man.get("state"), gun.get("armed"), int(gun.get("magazine")), _objective()])
	await _frames(90)


func _check_fire(ambush: Node, gun: Node) -> void:
	var leader := ambush.get("leader") as Node3D
	await _stand(leader.global_position - leader.global_basis.z * 6.0, leader.global_position)
	var rounds := int(gun.get("magazine"))
	var hangar := _run.get("encounter") as Node
	var listener := (hangar.get("guards") as Array)[0] as Node3D
	var home := listener.global_transform
	listener.global_position = _driver.global_position + Vector3(15.0, 0.0, 0.0)
	Input.action_press("aim")
	await _until(func() -> bool: return bool(_driver.call("can_fire")), 4.0)
	for attempt in range(4):
		if String(leader.get("state")) == "down":
			break
		_driver.call("aim_toward", leader.global_position + Vector3.UP * 1.2)
		await _frames(2)
		await _press("fire")
		await _frames(20)
	Input.action_release("aim")
	await _frames(5)
	var calm := not bool(listener.get("hostile")) and String(listener.get("state")) == "patrol"
	listener.global_transform = home
	_check(String(leader.get("state")) == "down" and int(gun.get("magazine")) < rounds
		and _phase() == "phone" and calm, ("A8: aimed and fired, %d of his rounds put the leader "
		+ "down (%s), CHECK HIS PHONE next (%s); the hangar's man within hearing calm (%s)") % [rounds
		- int(gun.get("magazine")), leader.get("state"), _phase(), calm])


func _check_phone(ambush: Node) -> void:
	var leader := ambush.get("leader") as Node3D
	if String(leader.get("state")) != "down":
		await _stand(leader.global_position + leader.global_basis.z, leader.global_position)
		await _press("interact")
		await _frames(100)
	var asked := _objective()
	await _stand(leader.global_position + Vector3(0.9, 0.0, 0.0), leader.global_position)
	var offered := String(_app.call("_foot_task"))
	await _press("interact")
	await _frames(10)
	var shown := String(_hud.call("document_text"))
	_check(String(leader.get("state")) == "down" and asked == "CHECK HIS PHONE"
		and offered == "Check his phone" and shown.contains("He trusts me.")
		and shown.contains("(360) 555-0148") and _objective() == "GET OUT", ("A4: the leader down "
		+ "(%s), CHECK HIS PHONE (%s); E (\"%s\") reads the \"M\" thread (%s); GET OUT (%s)") % [
		leader.get("state"), asked, offered, shown.contains("He trusts me."), _objective()])


func _check_out() -> void:
	await _press("interact")
	await _frames(10)
	await _stand(_van.to_global(BY_THE_DOOR), _van.global_position)
	await _press("interact")
	await _until(func() -> bool: return _van.occupied and not bool(_app.get("_boarding")), 15.0)
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI / 2.0), GATE + Vector3(-5.0, 0.1, 0.0)))
	await _frames(40)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	_check(_van.occupied and int(_run.get("stage")) == 1
		and int(saved.get_value("run", "stage", -1)) == 1 and String(_run.get("story")) == "depot",
		("A5: in the van out through the gate, the fight over: stage %s (%s in the file), story "
		+ "%s") % [_run.get("stage"), saved.get_value("run", "stage", -1), _run.get("story")])


func _start() -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_ZERO)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	_run = _app.get("run") as Node
	_run.set("station_step", "drive")
	await _frames(10)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_driver = _app.get("driver") as CharacterBody3D
	_front = _app.get_node("IndustrialLoop").get("harbour_flats").get("waterfront") as Node3D
	_berth = _front.get("berth")
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), _berth + Vector3.UP * 0.1))


func _hold(fight: Node) -> void:
	for man in fight.get("guards"):
		(man as Node).set_physics_process(false)


func _stand(at: Vector3, toward: Vector3) -> void:
	_app.call("_stand_ethan", at, toward)
	await _frames(15)


func _phase() -> String:
	var ambush := _run.get("ambush") as Node
	return String(ambush.get("phase")) if ambush != null else ""


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _until(done: Callable, limit: float) -> bool:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0
	return bool(done.call())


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
	_check(false, "The wharf fight's checks finish within 400 s")
	_finish()


func _finish() -> void:
	print("WHARF FIGHT RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
