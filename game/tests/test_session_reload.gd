extends SceneTree
## Rework Plan B's final review, I3-I5: state that outlived the game's own reload in one session
## (the title's Main menu and then Continue: `_back_to_title`, then `_begin`), which tests that
## re-create the whole app could not see.
## N1 (I3): Mission 2's end flags (the poster read, gone dark, the radio heard) are clear again:
## its stage 4 doesn't end the moment it starts, and its objective isn't blank.
## N2 (I4): Last Run's ending is clear again after the game has ended once: with Adrian down, the
## ending's first step, CALL HIM, is asked again.
## N3 (I5): lines playing when the game goes to the title (the father on the payphone's line) are
## not shown after Continue.

const CARGO_FOUR := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=4\n"
const RUN_FOUR := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=4\n"
const RUN_ZERO := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _hud: CanvasLayer


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-session-reload-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _check_cargo_flags()
	await _check_ending_again()
	await _check_lines_stop()
	_finish()


func _check_cargo_flags() -> void:
	await _start(CARGO_FOUR)
	var cargo := _app.get("cargo") as Node
	var completed := [false]
	cargo.connect("drive_completed", func() -> void: completed[0] = true)
	cargo.set("poster_read", true)
	cargo.set("_dark", true)
	cargo.set("_radio_played", true)
	await _reload()
	await _seconds(2.0)
	_check(not bool(cargo.get("poster_read")) and not bool(cargo.get("_dark"))
		and not bool(cargo.get("_radio_played")) and not completed[0]
		and not _objective().is_empty(), ("N1: Mission 2 again in the same session: the poster "
		+ "unread (%s), not dark (%s), the radio unheard (%s), not ended at once (%s), the "
		+ "objective \"%s\"") % [not bool(cargo.get("poster_read")), not bool(cargo.get("_dark")),
		not bool(cargo.get("_radio_played")), not completed[0], _objective()])


func _check_ending_again() -> void:
	await _start(RUN_FOUR)
	var run := _app.get("run") as Node
	run.set("_ending_phase", "done")
	await _reload()
	var gate: Vector3 = (run.get("airfield") as Node).get("service_gate")
	_app.call("_stand_ethan", gate + Vector3(0.0, 0.0, 6.0), gate)
	run.set("story", "home")
	await _seconds(0.5)
	_check(String(run.get("_ending_phase")).is_empty() and _objective() == "CALL HIM",
		"N2: after the game has ended once, Last Run again: the ending clear (\"%s\"), CALL HIM (%s)"
		% [run.get("_ending_phase"), _objective()])


func _check_lines_stop() -> void:
	await _start(RUN_ZERO)
	var run := _app.get("run") as Node
	var lines: Array = run.get("FATHER_ON_THE_LINE")
	run.emit_signal("lines_due", lines)
	await _seconds(0.5)
	var first := String(_hud.call("subtitle"))
	await _reload()
	var stale := ""
	var time := 0.0
	while time < 12.0:
		var said := String(_hud.call("subtitle"))
		if said.begins_with("FATHER"):
			stale = said
		await physics_frame
		time += 1.0 / 60.0
	_check(not first.is_empty() and stale.is_empty(), ("N3: the father's call playing (\"%s\") "
		+ "as the game goes to the title is not shown after Continue (\"%s\")") % [first, stale])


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
	await process_frame
	await process_frame
	_hud = _app.get("hud")
	_app.call("_begin")
	await _seconds(0.5)


## The title's Main menu, then Continue.
func _reload() -> void:
	_app.call("_back_to_title")
	await process_frame
	await process_frame
	_app.call("_begin")
	await _seconds(0.3)


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _seconds(duration: float) -> void:
	var time := 0.0
	while time < duration:
		await physics_frame
		time += 1.0 / 60.0


func _timeout() -> void:
	_check(false, "The session reload checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("SESSION RELOAD RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
