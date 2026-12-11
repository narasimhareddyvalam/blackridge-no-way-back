extends SceneTree
## Ethan takes Lily's hand in the hangar's office and the scene cuts to the service gate (Mission 3,
## TAKE LILY TO MAYA; the author's choice "Cut to the gate", #475, after the long walk out by the
## hand looked "weird"). Set up as `capture_rescue.gd` does (stage 4), Ethan beside her, E pressed,
## W held throughout, so a walk would show if one were left.
## G1 her hand taken: both arms reach to the hold within 0.5 s; he stands still (W held), she
##    only steps to his side (under the 1.6 m E reaches from).
## G2 the screen goes black before they are anywhere else.
## G3 at the gate: the gate scene begins within 3 s of E, Ethan at his place by the gate, Lily
##    beside him (not left in the office).
## G4 the screen clears before Maya's first line (1.0 s into the scene).
## H7 the walking keys on foot: the hint does not offer the van's "Accelerate".
## H8 her legs walk (#475: "lily legs arent even moving"): as she goes to her mother at the gate,
##    her Walk clip plays while she moves and never restarts.

const SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"
const ETHAN_AT_GATE := Vector3(0.5, 0.0, 1.5)

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _scratch: String


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if condition:
		print("PASS: %s" % description)
	else:
		_failures += 1
		print("FAIL: %s" % description)


func _run() -> void:
	create_timer(120.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-lily-to-gate-%d.cfg" % OS.get_process_id())
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _wait(1.5)
	var driver := _app.get("driver") as CharacterBody3D
	var run := _app.get("run") as Node
	var lily := run.get("lily") as Node3D
	var field := _app.get_node("IndustrialLoop").get("harbour_flats").get("airfield") as Node3D
	var hud := _app.get("hud") as Node
	var black := hud.get("_fade") as CanvasItem
	_app.call("_stand_ethan", lily.global_position + Vector3(0.0, 0.0, -1.3), lily.global_position)
	await _wait(1.0)
	var hint_ok := _hint_ok(hud)
	run.call("do_foot_action", driver.global_position)
	Input.action_press("accelerate")
	var ethan_from := driver.global_position
	var lily_from := lily.global_position
	var held := false
	var he_moved := 0.0
	var she_moved := 0.0
	var went_black := false
	var black_before_gate := false
	var clock := 0.0
	while clock < 3.0 and String(run.get("story")) != "gate_scene":
		await physics_frame
		clock += 1.0 / 60.0
		if is_equal_approx(clock, 0.2):
			hint_ok = hint_ok and _hint_ok(hud)
		if clock <= 0.5:
			held = held or (float((driver.get("_grip") as Node).get("influence")) > 0.5
				and float((lily.get("_arm") as Node).get("influence")) > 0.5)
		if black.modulate.a < 0.99:
			he_moved = maxf(he_moved, _flat(driver.global_position, ethan_from))
			she_moved = maxf(she_moved, _flat(lily.global_position, lily_from))
		else:
			went_black = true
	black_before_gate = went_black and black.modulate.a >= 0.99
	var at_gate := String(run.get("story")) == "gate_scene"
	var gate: Vector3 = field.get("service_gate")
	var ethan_gap := _flat(driver.global_position, gate + ETHAN_AT_GATE)
	var lily_gap := _flat(lily.global_position, driver.global_position)
	Input.action_release("accelerate")
	_check(held and he_moved < 0.05 and she_moved < 1.6, ("G1 her hand taken: the hold reached "
		+ "in 0.5 s %s; before the black he moved %.2f m, she %.2f m") % [held, he_moved,
		she_moved])
	_check(black_before_gate, "G2 the screen black before they are at the gate")
	_check(at_gate and clock < 3.0 and ethan_gap < 0.5 and lily_gap < 1.5, ("G3 at the gate in "
		+ "%.2f s: Ethan %.2f m from his place, Lily %.2f m from him") % [clock, ethan_gap,
		lily_gap])
	var walking := 0
	var moving := 0
	var restarts := 0
	var was_at := -1.0
	var clear_by_line := false
	var last := lily.global_position
	var scene_clock := 0.0
	while scene_clock < 4.0:
		await physics_frame
		scene_clock += 1.0 / 60.0
		if scene_clock <= 1.0 and black.modulate.a < 0.05:
			clear_by_line = true
		var speed := _flat(lily.global_position, last) * 60.0
		last = lily.global_position
		var lp := lily.get("_player") as AnimationPlayer
		var on_walk := lp.current_animation == "Walk"
		if speed > 0.5:
			moving += 1
			if on_walk:
				walking += 1
		if on_walk:
			var position := lp.current_animation_position
			if was_at >= 0.0 and position < was_at and was_at - position \
					< lp.current_animation_length * 0.5:
				restarts += 1
			was_at = position
		else:
			was_at = -1.0
	_check(clear_by_line, "G4 the screen clear by Maya's first line")
	_check(hint_ok, "H7 the walking keys on foot: no 'Accelerate' in the hint")
	_check(moving > 0 and walking >= moving * 0.9 and restarts == 0, ("H8 her legs walk: Walk on "
		+ "%d of the %d frames she moved, %d restarts") % [walking, moving, restarts])
	_finish()


func _hint_ok(hud: Node) -> bool:
	var hint := hud.get("_hint") as Label
	return hint == null or not String(hint.text).contains("Accelerate")


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _finish() -> void:
	print("LILY TO GATE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)


func _timeout() -> void:
	_check(false, "Lily to the gate test finished within 120 s of game time")
	_finish()
