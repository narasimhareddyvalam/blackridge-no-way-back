extends SceneTree
## The author's note at the film's 12:10 ("add a smooth cut scene why we are driving to
## waterfront??"): after the dispatcher's text and the video, and the call to the number on the
## poster, a short cutscene (`waterfront_reason.gd`) shows why Ethan goes to berth 2, made of what
## the story says: the phone's text, the van's lights at the station, the waterfront at night. It
## plays before the drive's objective, its shots frame their subjects, the camera is clear of
## solid things, the words are the dispatcher's, and when it ends or is skipped the objective is
## DRIVE TO THE WATERFRONT with the van where it stood.

const START_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"
const ORDER: Array = ["phone", "headlights", "waterfront"]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run: Node
var _recorded: Array = []
var _calls: int = 0
var _objective_at_call := "?"
var _text_seen := ""
var _video_seen := ""
var _van_at_call := Vector3.INF


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-waterfront-reason-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	await _to_the_end_of_the_call()
	var cutscene: Node = _app.get("cutscene")
	await _until(func() -> bool: return _calls > 0, 60.0)
	var names: Array = _recorded.map(func(each: Dictionary) -> String: return String(each["name"]))
	var seconds := 0.0
	for each: Dictionary in _recorded:
		seconds += float(each["seconds"])
	_check(_calls == 1 and names == ORDER and seconds >= 12.0 and seconds <= 20.0
		and _text_seen.contains("berth 2") and _video_seen.contains("BR 048")
		and _objective_at_call != "DRIVE TO THE WATERFRONT",
		"R1: after the text and video and the call, one cutscene plays (%d) before the drive's "
		% _calls + "objective (\"%s\" then), shots %s, %.1f s" % [_objective_at_call, names,
		seconds])
	await _framing_checks()
	await _until(func() -> bool: return not bool(cutscene.get("playing")), 60.0)
	await _ticks(30)
	var words := _words()
	var dispatcher: Variant = _run.get("DISPATCHER")
	var text: Variant = _run.get("DISPATCH_TEXT")
	_check(words.size() == 2 and words[0] == dispatcher and words[1] == text
		and String(text).contains("berth 2") and String(text).contains("01:40")
		and _text_seen.contains(String(text)),
		"R3: the phone insert reads the story's words, \"%s\" / \"%s\"" % [
		words[0] if words.size() > 0 else "", words[1] if words.size() > 1 else ""])
	var played := _objective() == "DRIVE TO THE WATERFRONT" \
		and _run.find_child("WaterfrontReasonLights", false, false) == null \
		and _van.global_position.distance_to(_van_at_call) < 0.05
	await _start()
	await _to_the_end_of_the_call()
	cutscene = _app.get("cutscene")
	await _until(func() -> bool: return bool(cutscene.get("playing")), 60.0)
	await _ticks(90)
	var mid := _objective()
	await _press("interact")
	await _ticks(40)
	var skipped := _objective() == "DRIVE TO THE WATERFRONT" and not bool(cutscene.get("playing")) \
		and _run.find_child("WaterfrontReasonLights", false, false) == null \
		and _van.global_position.distance_to(_van_at_call) < 0.05
	_check(played and skipped, ("R4: played through (%s) or skipped with E (%s) the objective is "
		+ "DRIVE TO THE WATERFRONT (\"%s\" during it), the stand-in lights freed, the van "
		+ "where it stood") % [played, skipped, mid])
	_finish()


func _words() -> Array:
	var found: Array = []
	for each: Dictionary in _recorded:
		if each.has("caption"):
			found.append_array(each["caption"])
	return found


func _framing_checks() -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
	var frame := Rect2(Vector2.ZERO, root.get_visible_rect().size).grow(-40.0)
	var space := _van.get_world_3d().direct_space_state
	var skip: Array[RID] = [_van.get_rid(), _driver.get_rid()]
	var framed := true
	var clear := true
	var report := ""
	var checked := 0
	for each: Dictionary in _recorded:
		var subject: Variant = each.get("subject")
		if not subject is Vector3:
			framed = false
			report += " %s has no subject;" % each["name"]
			continue
		var fov: Vector2 = each.get("fov", Vector2(40.0, 40.0))
		var seen_all := true
		var free_all := true
		for end in [["from", fov.x], ["to", fov.y]]:
			var view: Transform3D = each[end[0]]
			camera.global_transform = view
			camera.fov = end[1]
			var screen := camera.unproject_position(subject)
			var in_front := not camera.is_position_behind(subject)
			seen_all = seen_all and in_front and frame.has_point(screen)
			var point := PhysicsPointQueryParameters3D.new()
			point.position = view.origin
			point.collision_mask = 0xFFFFFFFF
			point.exclude = skip
			var inside := not space.intersect_point(point, 1).is_empty()
			var ray := PhysicsRayQueryParameters3D.create(subject, view.origin, 1, skip)
			var blocked := not space.intersect_ray(ray).is_empty()
			free_all = free_all and not inside and not blocked
			checked += 1
			report += " %s/%s at %s %s%s;" % [each["name"], end[0], screen.round(),
				"" if in_front else "behind ", "blocked" if inside or blocked else "clear"]
		framed = framed and seen_all
		clear = clear and free_all
	camera.queue_free()
	_check(framed and clear and checked == ORDER.size() * 2,
		"R2: each shot, in order, frames its subject and its camera is clear of solids:" + report)


func _to_the_end_of_the_call() -> void:
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")), 10.0)
	await _walk_to(_run.get("PUMP_AT"))
	await _press("interact")
	await _ticks(10)
	await _walk_to(_run.get("COUNTER_AT"))
	await _press("interact")
	await _ticks(30)
	_text_seen = String(_hud.call("text_message"))
	_video_seen = String(_hud.call("document_text"))
	await _walk_to(_run.get("PAYPHONE_AT"))
	await _press("interact")


func _start() -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	_recorded = []
	_calls = 0
	_objective_at_call = "?"
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(START_SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(20)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_hud = _app.get("hud")
	_run = _app.get("run")
	var original: Callable = _run.get("play_cutscene")
	_run.set("play_cutscene", func(shots: Array) -> void:
		_calls += 1
		_recorded = shots
		_objective_at_call = _objective()
		_van_at_call = _van.global_position
		original.call(shots))


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _walk_to(at: Vector3) -> void:
	_driver.global_position = Vector3(at.x, at.y + 0.05, at.z)
	_driver.velocity = Vector3.ZERO
	await _ticks(20)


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


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not done.call() and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The waterfront reason's checks finish within 500 s")
	_finish()


func _finish() -> void:
	print("WATERFRONT REASON RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
