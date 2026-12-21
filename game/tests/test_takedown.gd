extends SceneTree
## Rework Plan C, Part 1, task 3 (spec §9.2, §9.3; docs/superpowers/plans/2026-12-16-rework-c1-set-pieces.md):
## takedowns from behind and the three meters. On Last Run's stage 3 save, Adrian's men on the
## airfield (Assignment 9's armed guards), held still while Ethan is placed (labelled placements;
## how they see and decide is the Assignment 9 tests'):
## K1 behind an unaware man within 1.3 m, the prompt offers the takedown; E downs him, knocked out,
##   and costs 35 strength.
## K2 with strength under 35 (20, refilling as he stands), none is offered.
## K3 from the front, or once the man is half sure (his meter at 0.3 or more), none is offered.
## K4 the meters show health, stealth (how close the man nearest to it is to opening fire, full when
##   they do: spec §9.3; re-pinned, the bar ran the other way) and strength while the men are near,
##   and hide in the van.

const STAGE_THREE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
const BEHIND := 1.0

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _guards: Array = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	await _open_app()
	await _check_offer_and_take()
	await _check_no_strength()
	await _check_front_and_seen()
	await _check_meters()
	_finish()


func _check_offer_and_take() -> void:
	var guard := _guards[1] as Node3D
	await _stand(guard.global_position + guard.global_basis.z * BEHIND, guard.global_position)
	var offered := _hint()
	var before := _amount("strength")
	await _press("interact")
	await _frames(10)
	var down := String(guard.get("state")) == "down"
	var knocked := _flag_of(guard, "knocked_out")
	var after := _amount("strength")
	await _frames(90)
	_check(offered.contains("Take him down") and down and knocked
		and is_equal_approx(before - after, 35.0), ("K1: behind an unaware man, \"%s\"; E downs "
		+ "him (%s), knocked out (%s), for %.0f strength") % [offered, down, knocked,
		before - after])


func _check_no_strength() -> void:
	var guard := _guards[2] as Node3D
	await _stand(guard.global_position + guard.global_basis.z * BEHIND, guard.global_position)
	_driver.set("strength", 20.0)
	await _frames(15)
	var short := _amount("strength")
	var offered := _hint()
	_driver.set("strength", 100.0)
	await _frames(15)
	var with_strength := _hint()
	_check(short < 35.0 and not offered.contains("Take him down")
		and with_strength.contains("Take him down"), ("K2: with %.0f strength nothing is offered "
		+ "(\"%s\"); with 100, the takedown (\"%s\")") % [short, offered, with_strength])


func _check_front_and_seen() -> void:
	var guard := _guards[2] as Node3D
	await _stand(guard.global_position - guard.global_basis.z * BEHIND, guard.global_position)
	var in_front := _hint()
	await _stand(guard.global_position + guard.global_basis.z * BEHIND, guard.global_position)
	var meter := guard.get("meter") as Object
	meter.set("value", 0.3)
	await _frames(15)
	var seen := _hint()
	meter.set("value", 0.0)
	await _frames(15)
	_check(not in_front.contains("Take him down") and not seen.contains("Take him down"),
		("K3: from the front nothing is offered (\"%s\"), nor behind a man half sure (\"%s\")") % [
		in_front, seen])


func _check_meters() -> void:
	var guard := _guards[2] as Node3D
	await _stand(guard.global_position - guard.global_basis.z * 9.0, guard.global_position)
	_driver.set("strength", 80.0)
	guard.set_physics_process(true)
	await _frames(12)
	guard.set_physics_process(false)
	await _frames(2)
	var shown := _meters()
	var share := minf(1.0, float((guard.get("meter") as Object).get("value"))
		/ float(guard.get("ATTACK_AT")))
	var health := float((_app.get("run") as Node).get("encounter").get("health"))
	var near := shown.x > 0.0 and is_equal_approx(shown.x, health) and shown.y > 0.0 \
		and absf(shown.y - 100.0 * share) < 3.0 and absf(shown.z - _amount("strength")) < 1.0
	_app.call("_enter_van")
	await _frames(15)
	var in_van := _meters()
	_check(near and in_van.x < 0.0, ("K4: near the men the meters show health %.0f (%.0f), "
		+ "stealth %.0f (the man %.2f sure), strength %.0f (%.0f); in the van, hidden (%s)") % [
		shown.x, health, shown.y, share, shown.z, _amount("strength"), in_van])


func _open_app() -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-takedown-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_THREE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(30)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_driver = _app.get("driver") as CharacterBody3D
	_hud = _app.get("hud") as CanvasLayer
	var encounter := (_app.get("run") as Node).get("encounter") as Node
	_guards = encounter.get("guards")
	for guard in _guards:
		(guard as Node).set_physics_process(false)


func _stand(at: Vector3, toward: Vector3) -> void:
	_app.call("_stand_ethan", at, toward)
	await _frames(15)


func _hint() -> String:
	return String((_hud.get("_hint") as Label).text) + " | " + String(_app.call("_foot_task"))


func _meters() -> Vector3:
	return _hud.call("meters") if _hud.has_method("meters") else Vector3(-2.0, -2.0, -2.0)


func _amount(property: String) -> float:
	var value: Variant = _driver.get(property)
	return float(value) if value != null else -1.0


func _flag_of(node: Object, property: String) -> bool:
	var value: Variant = node.get(property)
	return bool(value) if value != null else false


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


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
	_check(false, "The takedown checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("TAKEDOWN RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
