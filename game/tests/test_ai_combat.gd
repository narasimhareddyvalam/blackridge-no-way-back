extends SceneTree
## Assignment 9, rules R13 to R15 (CHANGE-BRIEF.md §4.1): Mission 3's men, decided by their
## behaviour tree. On Last Run's stage 3 save Ethan gets out by E, takes the rifle from Maya by E
## (as test_hangar.gd's H3), and aims and fires by key presses.
## C1 (R13): one round fired 30 m behind the east man, out of his sight; Ethan is then placed far
##   off (labelled: a placement). The man runs to where he heard the shot (the muzzle, as
##   handgun.gd's `fired` reports it), searches there for 5 s, standing and turning, gives up and
##   walks his round again.
## C2 (R14): two rounds into a man 8 m off put him down; down, with Ethan in plain sight 8 m off
##   for 2 s, he stays down, still, and fires nothing: the tree no longer runs for him. With the
##   debug view shown (a real F3 key event), his panel says DOWN and shows no row answering on
##   this tick (R16: a tree that no longer runs has no answers to show).
## C3 (R15): every `state` any man reports, tick by tick through C1 and C2, is one of patrol,
##   alert, chase, attack, down (hangar_encounter.gd's `on_them` reads these words).

const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
const WORDS := ["patrol", "alert", "chase", "attack", "down"]

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D
var _guards: Array = []
var _words_ok := true
var _bad_word := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	await _open_app(HANGAR_SAVE)
	var run := _app.get("run") as Node
	var encounter := run.get("encounter") as Node
	_guards = encounter.get("guards")
	if (_guards[0] as Node).get("tree") == null:
		_check(false, "C0: Mission 3's men are decided by a behaviour tree (none: `tree` is "
			+ "missing)")
		_finish()
		return
	await _arm(run, encounter)
	await _check_search(encounter)
	await _check_down(encounter)
	_check(_words_ok, "R15: every state any man reported was one of %s (%s)" % [WORDS,
		_bad_word if not _words_ok else "all were"])
	_finish()


## C1: heard, he runs to the shot, searches 5 s and goes back to his round.
func _check_search(encounter: Node) -> void:
	encounter.call("reset")
	await _watch(5)
	var man := _guards[2] as Node3D
	var behind := Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	_place_ethan(man.global_position + behind * 30.0, man.global_position + behind * 40.0)
	await _watch(5)
	Input.action_press("aim")
	await _ready_to_fire()
	_driver.call("aim_toward", _driver.global_position + Vector3(0.0, 30.0, -10.0))
	await _press("fire")
	Input.action_release("aim")
	var shot_from: Vector3 = man.get("last_known")
	var heard := shot_from != Vector3.INF and _flat(shot_from, _driver.global_position) < 1.5
	_place_ethan(_driver.global_position + Vector3(0.0, 0.0, 90.0), _driver.global_position
		+ Vector3(0.0, 0.0, 100.0))
	var reached := -1
	var gave_up := -1
	var standing := true
	var turned := 0.0
	var last_yaw := float(man.get("rotation").y)
	for tick in range(1500):
		await _watch(1)
		var state := String(man.get("state"))
		var yaw := float(man.get("rotation").y)
		if reached < 0 and _flat(man.global_position, shot_from) <= 1.05:
			reached = tick
		elif reached >= 0 and gave_up < 0:
			if state == "chase":
				standing = standing and _flat(man.global_position, shot_from) <= 1.05
				turned += absf(angle_difference(last_yaw, yaw))
			else:
				gave_up = tick
		last_yaw = yaw
		if gave_up >= 0 and tick > gave_up + 120:
			break
	var searched := (gave_up - reached) / 60.0 if reached >= 0 and gave_up >= 0 else -1.0
	var walking := String((man.get("_player") as AnimationPlayer).current_animation) == "Walk"
	_check(heard and reached >= 0 and standing and rad_to_deg(turned) > 120.0
		and absf(searched - 5.0) < 0.1, ("R13: a shot he cannot see: he heard where it came "
		+ "from (%s), runs there (%s), searches there standing (%s), turning %.0f degrees, for "
		+ "%.2f s (5 s)") % [heard, reached >= 0, standing, rad_to_deg(turned), searched])
	_check(gave_up >= 0 and String(man.get("state")) == "patrol" and walking, ("R13: then he "
		+ "gives up and walks his round again (%s, %s)") % [man.get("state"),
		(man.get("_player") as AnimationPlayer).current_animation])


## C2: two rounds put a man down, and down he stays.
func _check_down(encounter: Node) -> void:
	encounter.call("reset")
	await _watch(5)
	var man := _guards[0] as Node3D
	Input.action_press("aim")
	await _ready_to_fire()
	var toward := Vector3(man.global_basis.z.x, 0.0, man.global_basis.z.z).normalized()
	for round in range(2):
		var chest := man.global_position + Vector3.UP * 1.3
		_place_ethan(man.global_position + toward * 8.0, chest)
		await _watch(3)
		_driver.call("aim_toward", chest)
		await _watch(5)
		await _press("fire")
		await _watch(20)
	Input.action_release("aim")
	var down := String(man.get("state")) == "down"
	var at := man.global_position
	var shots := int(man.get("shots_fired"))
	var stayed := true
	await _key(KEY_F3)
	for tick in range(120):
		_place_ethan(at + toward * 8.0, at)
		await _watch(1)
		stayed = stayed and String(man.get("state")) == "down" \
			and _flat(man.global_position, at) < 0.001
	var rows := _panel_rows(String(man.name))
	await _key(KEY_F3)
	var quiet := rows.size() > 2
	for index in range(2, rows.size()):
		quiet = quiet and String(rows[index]).ends_with("—")
	_check(quiet, ("R16: his panel says DOWN and no row answers on this tick (%s): %s")
		% [quiet, " | ".join(rows)])
	_check(down and stayed and int(man.get("shots_fired")) == shots, ("R14: two rounds put him "
		+ "down (%s); in plain sight 8 m off for 2 s he stays down and still (%s) and fires "
		+ "nothing (%d shots)") % [down, stayed, int(man.get("shots_fired")) - shots])


## The visible rows of the debug panel headed by this man's name, top to bottom.
func _panel_rows(man_name: String) -> PackedStringArray:
	var view := _app.get("ai_debug") as Node
	for panel: Control in view.find_children("*", "PanelContainer", true, false):
		var texts := PackedStringArray()
		for label: Label in panel.find_children("*", "Label", true, false):
			if label.visible:
				texts.append(label.text)
		if panel.is_visible_in_tree() and texts.size() > 0 \
				and texts[0] == ("%s: down" % man_name).to_upper():
			return texts
	return PackedStringArray()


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


## Frames, watching every man's state word on each.
func _watch(count: int) -> void:
	for frame in range(count):
		await physics_frame
		for guard: Node in _guards:
			var word := String(guard.get("state"))
			if not word in WORDS:
				_words_ok = false
				_bad_word = word


func _arm(run: Node, encounter: Node) -> void:
	await _press("interact")
	var waited := 0.0
	while (not bool(_driver.get("active")) or bool(_app.get("_boarding"))) and waited < 10.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(0.5)
	var maya := run.get("maya") as Node3D
	_place_ethan(maya.global_position + maya.global_basis.z * 1.4, maya.global_position)
	await _watch(20)
	await _press("interact")
	var gun := encounter.get("handgun") as Node
	waited = 0.0
	while not bool(gun.get("armed")) and waited < 30.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _watch(10)


func _ready_to_fire() -> void:
	var waited := 0.0
	while not bool(_driver.call("can_fire")) and waited < 8.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _watch(5)


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-combat-%d-%d.cfg" % [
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
	for frame in range(20):
		await physics_frame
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


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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


func _seconds(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("AI COMBAT RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)
