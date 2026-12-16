extends SceneTree
## Assignment 9, rule R16 (CHANGE-BRIEF.md §4.1): the guards' debug view. `ai_debug` is F3; the
## view starts hidden; a real F3 key event shows it and another hides it. Shown, a panel over each
## guard writes his branch, his meter, and his tree's top branches with what each answered on this
## tick, and his cone is drawn; no panel covers another. On Mission 2's escape (stage 3), Ethan out
## of the van by E. What a headless run cannot show, whether the view is readable and shows the
## decision the tests assert, is the author's check in play (TEST-REPORT.md, HUMAN CHECK).

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	var bound := false
	if InputMap.has_action("ai_debug"):
		for event in InputMap.action_get_events("ai_debug"):
			bound = bound or (event is InputEventKey
				and (event as InputEventKey).physical_keycode == KEY_F3)
	_check(bound, "R16: the action ai_debug is on F3 (%s)" % bound)
	await _open_app(ESCAPE_SAVE)
	var view := _app.get("ai_debug") as Node3D
	if view == null:
		_check(false, "R16: the app has a debug view (none: `ai_debug` is missing)")
		_finish()
		return
	await _frames(30)
	await _press("interact")
	await _frames(150)
	var hidden_at_start := not view.visible and not bool(view.get("shown"))
	await _key(KEY_F3)
	await _frames(3)
	var shown := view.visible and bool(view.get("shown"))
	var guards: Array = ((_app.get("cargo") as Node).get("escape") as Node).get("guards")
	var texts: Array = []
	for label: Label in view.find_children("*", "Label", true, false):
		if label.is_visible_in_tree():
			texts.append(label.text)
	var camera := (_app.get_viewport() as Viewport).get_camera_3d()
	var every := true
	var near_count := 0
	for guard: Node3D in guards:
		var header := ("%s: %s" % [guard.name, guard.get("state")]).to_upper()
		var head := guard.global_position + Vector3.UP * 2.1
		var near := camera != null and not camera.is_position_behind(head) \
			and camera.global_position.distance_to(head) <= 30.0
		near_count += 1 if near else 0
		every = every and texts.has(header) == near
	var boxes: Array[Rect2] = []
	for panel: Control in view.find_children("*", "PanelContainer", true, false):
		if panel.is_visible_in_tree():
			boxes.append(panel.get_global_rect())
	var apart := true
	for i in range(boxes.size()):
		for j in range(i + 1, boxes.size()):
			apart = apart and not boxes[i].intersects(boxes[j])
	var rows := texts.any(func(t: String) -> bool: return t.begins_with("Patrol") and (t
		.ends_with("RUNNING") or t.ends_with("SUCCESS")))
	var lines := view.get_node("Lines") as MeshInstance3D
	var drawn := (lines.mesh as ImmediateMesh).get_surface_count() > 0
	await _key(KEY_F3)
	await _frames(3)
	var hidden_again := not view.visible and not bool(view.get("shown"))
	_check(hidden_at_start and shown and hidden_again, ("R16: the view starts hidden (%s); F3 "
		+ "shows it (%s); F3 again hides it (%s)") % [hidden_at_start, shown, hidden_again])
	_check(apart and boxes.size() >= 2, ("R16: no panel covers another (%s; %d panels shown "
		+ "at once)") % [apart, boxes.size()])
	_check(every and near_count > 0 and rows and drawn, ("R16: shown, a panel with his name and "
		+ "branch over each guard within 30 m of the camera, and none over those farther (%s; %d "
		+ "of %d near), his tree's branches with their answers (%s), and the cones drawn (%s)")
		% [every, near_count, guards.size(), rows, drawn])
	_finish()


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-debug-%d-%d.cfg" % [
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
	if save == ESCAPE_SAVE:
		_start_escape_as_before()
	await _frames(10)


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
	print("AI DEBUG RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)


## The escape as Assignment 9 met it (C73 moved its start after the keys and the warning): the
## mission brought there at once, Ethan still in the van at door 3, the van a trap again and the
## escape's own warning to come, so the guards' rules are tested as they were.
func _start_escape_as_before() -> void:
	var cargo := _app.get("cargo") as Node
	cargo.set("keys_handed_in", true)
	cargo.call("_begin_escape")
	var escape := cargo.get("escape") as Node
	escape.set("in_van_catch", true)
	escape.set("warned", false)
