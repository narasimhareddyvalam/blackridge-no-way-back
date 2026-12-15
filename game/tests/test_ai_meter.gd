extends SceneTree
## Assignment 9, rules R2 and R3 (CHANGE-BRIEF.md §4.1): a guard's suspicion meter rises while
## Ethan is in his cone with nothing solid between them, at 1.0 a second beyond 5 m, faster nearer
## (2.0 a second at 0 m) and half as fast again while Ethan runs; out of sight it drains at 0.5 a
## second. It counts physics time (`delta`), so every measurement runs twice: at 60 and at 30
## physics ticks a second, set here with `Engine.physics_ticks_per_second` (`--fixed-fps` alone
## leaves physics at 60, probed 2026-12-11). The game runs through its real loop; Ethan gets out of
## the van and runs by key presses, and is placed where the rule is about distance, as
## test_escape.gd places him. On Mission 3's airfield (Last Run, stage 3): the apron man.

const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	await _open_app(HANGAR_SAVE)
	var encounter := (_app.get("run") as Node).get("encounter") as Node
	await _out_of_van()
	var man := (encounter.get("guards") as Array)[1] as Node3D
	if man.get("meter") == null:
		_check(false, "M0: Mission 3's man has a suspicion meter (none: his `meter` is missing)")
		_finish()
		return
	for hz in [60, 30]:
		Engine.physics_ticks_per_second = hz
		await _frames(4)
		await _check_fill(encounter, hz, 10.0, 1.0)
		await _check_fill(encounter, hz, 3.0, 1.0 / 1.4)
		await _check_running(encounter, hz)
		await _check_drain(encounter, hz)
	Engine.physics_ticks_per_second = 60
	_finish()


## R2: standing `distance` m ahead in the open, the meter is full after `want` seconds.
func _check_fill(encounter: Node, hz: int, distance: float, want: float) -> void:
	var man := await _fresh_man(encounter)
	_place_ethan(_ahead_of(man, distance), man.global_position)
	var ticks := 0
	while _meter(man) < 0.999 and ticks < hz * 3:
		await physics_frame
		ticks += 1
	var seconds := float(ticks) / hz
	_check(absf(seconds - want) <= 1.0 / hz + 0.0001, ("R2: at %d ticks a second, %.0f m off in "
		+ "the open, standing, the meter is full after %.3f s (rule: %.3f s, within one tick)")
		% [hz, distance, seconds, want])


## R2: running across his view 12 m off, the meter rises half as fast again as standing.
func _check_running(encounter: Node, hz: int) -> void:
	var man := await _fresh_man(encounter)
	var ahead := -Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	var across := ahead.cross(Vector3.UP).normalized()
	_place_ethan(man.global_position + ahead * 12.0, man.global_position + ahead * 12.0
		+ across)
	await _frames(1)
	Input.action_press("sprint")
	Input.action_press("accelerate")
	var waited := 0
	while _speed() <= 3.0 and waited < hz * 2:
		await physics_frame
		waited += 1
	var before := _meter(man)
	var span := hz / 5
	var running := true
	for tick in range(span):
		await physics_frame
		running = running and _speed() > 2.5
	var risen := _meter(man) - before
	Input.action_release("accelerate")
	Input.action_release("sprint")
	var want := 1.5 * float(span) / hz
	_check(running and before < 0.7 and absf(risen - want) <= 0.02, ("R2: at %d ticks a second, "
		+ "running across his view (%s) the meter rises %.3f in 0.2 s (rule: %.3f, 1.5 a second)")
		% [hz, running, risen, want])


## R3: full, then out of his sight (40 m behind him), the meter drains to 0 in 2.0 s.
func _check_drain(encounter: Node, hz: int) -> void:
	var man := await _fresh_man(encounter)
	_place_ethan(_ahead_of(man, 6.0), man.global_position)
	var waited := 0
	while _meter(man) < 0.999 and waited < hz * 3:
		await physics_frame
		waited += 1
	_place_ethan(_ahead_of(man, -40.0), man.global_position)
	var ticks := 0
	while _meter(man) > 0.0 and ticks < hz * 4:
		await physics_frame
		ticks += 1
	var seconds := float(ticks) / hz
	_check(absf(seconds - 2.0) <= 1.0 / hz + 0.0001, ("R3: at %d ticks a second, out of sight "
		+ "the full meter drains to 0 in %.3f s (rule: 2.0 s, 0.5 a second)") % [hz, seconds])


func _fresh_man(encounter: Node) -> Node3D:
	_place_ethan(_driver.global_position + Vector3(0.0, 0.0, 60.0), _driver.global_position)
	encounter.call("reset")
	await _frames(3)
	return (encounter.get("guards") as Array)[1] as Node3D


func _meter(man: Node3D) -> float:
	var meter: Object = man.get("meter")
	return float(meter.get("value")) if meter != null else 0.0


func _speed() -> float:
	return Vector2(_driver.velocity.x, _driver.velocity.z).length()


func _ahead_of(man: Node3D, metres: float) -> Vector3:
	var ahead := -Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	return man.global_position + ahead * metres


func _out_of_van() -> void:
	await _press("interact")
	var waited := 0.0
	while (not bool(_driver.get("active")) or bool(_app.get("_boarding"))) and waited < 10.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _frames(10)


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-meter-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(20)
	_driver = _app.get("driver") as CharacterBody3D


func _place_ethan(at: Vector3, look: Vector3) -> void:
	var space := _driver.get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0,
		at + Vector3.DOWN * 5.0, 1))
	_driver.global_position = (hit["position"] as Vector3) if not hit.is_empty() else at
	_driver.velocity = Vector3.ZERO
	var facing := Vector3(look.x - at.x, 0.0, look.z - at.z).normalized()
	_driver.call("face", facing)
	_driver.call("look_toward", facing)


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
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("AI METER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)
