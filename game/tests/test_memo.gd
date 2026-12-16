extends SceneTree
## Rework Plan D, Part 1, task 1 (C78; spec §6.4, task 2; docs/superpowers/plans/
## 2026-12-16-rework-d1-key-cutscenes.md): Maya's voice memo, played. In the van at the gas
## station's lot, E (Find what's buzzing):
## M1 the phone shows the memo playing, and its lines play as subtitles in order, Adrian's first,
##    Maya's "No." among them; no notice tells the player what it means.
## M2 a pause holds its lines; the title screen and Continue drop them.
## M3 after the lines the phone shows what she sent, the lighting log and Lily's video, and Ethan
##    says it; MEET MAYA AT THE VIEWPOINT. E during the memo skips to the same.
## (Plan D part 1's final review:)
## M4 the memo's page stays on, PLAYING, past the 6 s a page usually holds (its first 10 s), and E
##    then skips it with Ethan still in the van.
## M5 and that late skip goes on to the rest of her phone and Ethan's line, as M3.

const STAGE_ONE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=1\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _run: Node


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-memo-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	await _press("interact")
	await _frames(10)
	var page := String(_hud.call("document_text"))
	var heard: Array[String] = []
	var notice := ""
	var time := 0.0
	while time < 40.0 and not String(_hud.call("document_text")).contains("SENT FROM"):
		var said := String(_hud.call("subtitle"))
		if not said.is_empty() and (heard.is_empty() or heard[-1] != said):
			heard.append(said)
		var shown := (_hud.get("_notice") as Label).text
		if shown.contains("said no"):
			notice = shown
		await physics_frame
		time += 1.0 / 60.0
	var no_at := heard.find("MAYA: No.")
	_check(page.contains("VOICE MEMO") and page.contains("PLAYING") and not heard.is_empty()
		and heard[0].begins_with("ADRIAN:") and no_at > 0 and notice.is_empty(), ("M1: the phone "
		+ "shows the memo playing (%s), its lines in order from Adrian's (%s), Maya's \"No.\" at "
		+ "%d, no notice explaining it (\"%s\")") % [page.replace("\n", " | ").left(70),
		heard[0] if not heard.is_empty() else "none", no_at, notice])
	await _check_after("M3", false)
	await _start()
	await _press("interact")
	await _until(func() -> bool: return String(_hud.call("subtitle")).begins_with("ADRIAN"), 6.0)
	await _press("interact")
	await _check_after("M3 (skipped)", true)
	await _start()
	await _press("interact")
	await _until(func() -> bool: return String(_hud.call("subtitle")).begins_with("ADRIAN"), 6.0)
	var before := String(_hud.call("subtitle"))
	paused = true
	await create_timer(1.5, true).timeout
	var held := String(_hud.call("subtitle"))
	paused = false
	_app.call("_back_to_title")
	await _frames(3)
	_app.call("_begin")
	var stale := ""
	time = 0.0
	while time < 10.0:
		var said := String(_hud.call("subtitle"))
		if said.begins_with("ADRIAN") or said.begins_with("MAYA"):
			stale = said
		await physics_frame
		time += 1.0 / 60.0
	_check(held == before and not before.is_empty() and stale.is_empty(), ("M2: a pause holds the "
		+ "memo's line (\"%s\" -> \"%s\"); after the title and Continue none plays on (\"%s\")") % [
		before, held, stale])
	await _start()
	await _press("interact")
	var shown := true
	time = 0.0
	while time < 10.0:
		shown = shown and bool(_hud.call("document_visible")) \
			and String(_hud.call("document_text")).contains("PLAYING")
		await physics_frame
		time += 1.0 / 60.0
	await _press("interact")
	await _frames(60)
	var seated := bool(_van.get("occupied"))
	var skipped := String(_hud.call("document_text")).contains("SENT FROM THIS PHONE")
	_check(shown and seated and skipped, ("M4: the memo's page stays on, PLAYING, through its first "
		+ "10 s (%s); E then skips it at once (%s), Ethan still in the van a second later (%s)") % [
		shown, skipped, seated])
	await _check_after("M5 (E at 10 s)", true)
	_finish()


func _check_after(label: String, skipped: bool) -> void:
	var said := ""
	var heard_him := false
	var time := 0.0
	while time < 20.0 and not (heard_him and _objective() == "MEET MAYA AT THE VIEWPOINT"):
		said = String(_hud.call("subtitle"))
		heard_him = heard_him or said == "ETHAN: ...Maya."
		await physics_frame
		time += 1.0 / 60.0
	var page := String(_hud.call("document_text"))
	_check(page.contains("SENT FROM THIS PHONE") and page.contains("LIGHTING LOG")
		and page.contains("Hi, Uncle Ethan") and heard_him
		and _objective() == "MEET MAYA AT THE VIEWPOINT", ("%s: %s the phone shows what she sent, "
		+ "the lighting log and Lily's video (%s), Ethan says it (%s), %s") % [label,
		"skipped, " if skipped else "after the memo,", page.contains("LIGHTING LOG"), heard_him,
		_objective()])


func _start() -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_ONE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	await _frames(20)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_run = _app.get("run") as Node
	_run.set("story", "recording")
	var lot: Variant = _run.get("TRUCK_LOT")
	if lot != null:
		_van.call("recover", lot)
	Input.action_press("handbrake")
	await _frames(20)


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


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
	_check(false, "The memo's checks finish within 300 s")
	_finish()


func _finish() -> void:
	Input.action_release("handbrake")
	print("MEMO RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
