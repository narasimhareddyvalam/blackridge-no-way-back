extends SceneTree
## Assignment 9, rules R6 to R10 (CHANGE-BRIEF.md §4.1): Mission 2's patrol guards, decided by
## their behaviour tree. On Mission 2's stage 3 save (docked at the compound's door 3), Ethan gets
## out by E. One guard is posted, standing, at the open spot test_escape.gd's E4 uses (215, 120),
## facing west, through his own `setup` (the escape's own way of posting a guard). Then:
## S1 (R6): Ethan, off to the side outside the guard's cone, walks into it by key presses; on the
##   first tick the guard sees him, he is in Notice, does not move, and turns toward Ethan. While
##   he notices, the answers the debug view shows agree: a Sequence that answered SUCCESS on a
##   tick shows every child it ticked as SUCCESS too (R16).
## S2 (R8): after a good look (the meter past 0.3, short of the 1.0 that catches), Ethan is placed
##   out of sight (labelled: a placement, as test_escape.gd places him): within one tick the
##   guard is in Investigate, and he walks to where he last saw Ethan.
## S3 (R9): there he looks left and right for 4 s, then walks back to his post: Patrol.
## S4 (R10): Ethan walking 4 m behind him: nothing. Ethan running 4 m behind him: within one tick
##   he is in Investigate, with somewhere to look where Ethan ran.
## Through it all, no catch: the meter never reached 1.0 and Ethan never came within 1.5 m (R7).

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const POST := Vector3(215.0, 0.02, 120.0)
const WEST := PI / 2.0
const AWAY := Vector3(240.0, 0.02, 120.0)
const BT = preload("res://shared/ai/behaviour_tree/bt_node.gd")
const Sequence = preload("res://shared/ai/behaviour_tree/sequence.gd")

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D
var _escape: Node
var _guard: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	await _open_app(ESCAPE_SAVE)
	_escape = (_app.get("cargo") as Node).get("escape") as Node
	await _frames(30)
	await _press("interact")
	await _seconds(2.5)
	_place(AWAY, AWAY + Vector3.RIGHT)
	_guard = (_escape.get("guards") as Array)[2] as Node3D
	if _guard.get("tree") == null:
		_check(false, "S0: Mission 2's guard is decided by a behaviour tree (none: `tree` is "
			+ "missing)")
		_finish()
		return
	var caught_before := int(_escape.get("caught_count"))
	await _post()
	var seen_at := await _check_notice()
	await _check_investigate(seen_at)
	await _check_hearing()
	_check(int(_escape.get("caught_count")) == caught_before, ("R7: no catch through S1-S4: the "
		+ "meter never full and never within 1.5 m (caught %d times)")
		% (int(_escape.get("caught_count")) - caught_before))
	_finish()


## The guard posted, standing, facing west at POST, his round empty, no looking about.
func _post() -> void:
	var none: Array[Vector3] = []
	_guard.call("setup", Transform3D(Basis(Vector3.UP, WEST), POST), none, 0.0, 0.0)
	await _frames(3)


## S1: in by key presses; returns the last-seen point.
func _check_notice() -> Vector3:
	var start := POST + Vector3(-8.0 * cos(deg_to_rad(56.0)), 0.0, 8.0 * sin(deg_to_rad(56.0)))
	_place(start, start + Vector3.FORWARD)
	await _frames(2)
	var unseen_before := not bool((_guard.get("board") as Dictionary).get("seen", false))
	var yaw_before := float(_guard.get("rotation").y)
	Input.action_press("accelerate")
	var first := -1
	var state_then := ""
	for tick in range(180):
		await physics_frame
		if bool((_guard.get("board") as Dictionary).get("seen", false)):
			first = tick
			state_then = String(_guard.get("state"))
			break
	Input.action_release("accelerate")
	var seen_at := _driver.global_position
	var still := true
	var agree := true
	var completed := 0
	for tick in range(18):
		await physics_frame
		still = still and _flat(_guard.global_position, POST) < 0.01
		var now := int((_guard.get("board") as Dictionary).get("tick", 0))
		completed += _completed_sequences(_guard.get("tree") as Object, now)
		agree = agree and _answers_agree(_guard.get("tree") as Object, now)
	var meter := float(_guard.get("sight"))
	var toward := atan2(-(seen_at.x - POST.x), -(seen_at.z - POST.z))
	var turned := absf(angle_difference(float(_guard.get("rotation").y), toward)) \
		< absf(angle_difference(yaw_before, toward))
	_check(unseen_before and first >= 0 and state_then == "notice" and still and turned,
		("R6: Ethan walks into his cone (unseen before: %s); on the tick he is first seen (%d) "
		+ "the guard is in Notice (%s), stands still (%s) and turns toward him (%s)")
		% [unseen_before, first, state_then, still, turned])
	_check(meter >= 0.3 and meter < 1.0, ("S1: after 0.3 s more in sight the meter is %.2f "
		+ "(past 0.3, short of 1.0)") % meter)
	_check(completed > 0 and agree, ("R16: while he notices, the answers the debug view shows "
		+ "agree: in %d finished Sequences, every child ticked shows SUCCESS (%s)")
		% [completed, agree])
	return seen_at


func _completed_sequences(node: Object, now: int) -> int:
	var count := 1 if node is Sequence and int(node.get("last_tick")) == now \
		and int(node.get("status")) == BT.SUCCESS else 0
	for child: Object in node.get("children"):
		count += _completed_sequences(child, now)
	return count


func _answers_agree(node: Object, now: int) -> bool:
	var finished := node is Sequence and int(node.get("last_tick")) == now \
		and int(node.get("status")) == BT.SUCCESS
	for child: Object in node.get("children"):
		if finished and int(child.get("last_tick")) == now \
				and int(child.get("status")) != BT.SUCCESS:
			return false
		if not _answers_agree(child, now):
			return false
	return true


## S2 and S3: placed out of sight; he goes to look, looks about, and goes back.
func _check_investigate(seen_at: Vector3) -> void:
	_place(AWAY, AWAY + Vector3.RIGHT)
	await physics_frame
	await physics_frame
	var state_now := String(_guard.get("state"))
	var look: Vector3 = _guard.get("look_at")
	var marked := look != Vector3.INF and _flat(look, seen_at) < 1.0
	var waited := 0
	var last := _guard.global_position
	while waited < 900:
		await physics_frame
		waited += 1
		var moved := _flat(_guard.global_position, last)
		last = _guard.global_position
		if moved < 0.0001 and _flat(last, look) < 0.5:
			break
	var arrived := waited < 900
	_check(state_now == "investigate" and marked and arrived, ("R8: Ethan out of sight, within "
		+ "one tick the guard is in Investigate (%s), heading for where he last saw him (%s), "
		+ "and walks there (%s, %.1f s)") % [state_now, marked, arrived, waited / 60.0])
	var there := _guard.global_position
	var from_yaw := float(_guard.get("rotation").y)
	var low := INF
	var high := -INF
	var stayed := true
	var looking := 0
	while String(_guard.get("state")) == "investigate" and looking < 600:
		await physics_frame
		looking += 1
		var off := angle_difference(from_yaw, float(_guard.get("rotation").y))
		if _flat(_guard.global_position, there) < 0.05:
			low = minf(low, off)
			high = maxf(high, off)
		elif looking < 200:
			stayed = false
	var swing := rad_to_deg(high - low)
	low = low if low != INF else 0.0
	high = high if high != -INF else 0.0
	_check(stayed and swing > 100.0 and swing < 140.0 and rad_to_deg(low) < -50.0
		and rad_to_deg(high) > 50.0
		and absf(looking / 60.0 - 4.0) < 0.2, ("R9: there he looks left and right (%.0f° to "
		+ "%.0f°, a %.0f° swing; 60° each way), standing (%s), for %.2f s (4 s)")
		% [rad_to_deg(low), rad_to_deg(high), swing, stayed, looking / 60.0])
	waited = 0
	while _flat(_guard.global_position, POST) > 0.2 and waited < 900:
		await physics_frame
		waited += 1
	await _frames(5)
	_check(waited < 900 and String(_guard.get("state")) == "patrol", ("R9: then he walks back to "
		+ "his post (%.1f s) and is on his round again (%s)") % [waited / 60.0,
		_guard.get("state")])


## S4: walking behind him he hears nothing; running behind him he does.
func _check_hearing() -> void:
	await _post()
	var behind := POST + Vector3(4.0, 0.0, 0.0)
	_place(behind, behind + Vector3.FORWARD)
	await _frames(2)
	Input.action_press("accelerate")
	var walked_state := "patrol"
	for tick in range(60):
		await physics_frame
		if String(_guard.get("state")) != "patrol":
			walked_state = String(_guard.get("state"))
	Input.action_release("accelerate")
	await _frames(10)
	_check(walked_state == "patrol", ("R10: walking 4 m behind him, he hears nothing: he stays "
		+ "on his round (%s)") % walked_state)
	await _post()
	_place(behind, behind + Vector3.FORWARD)
	await _frames(2)
	Input.action_press("sprint")
	Input.action_press("accelerate")
	var heard := -1
	var ran := -1
	var state_then := ""
	for tick in range(90):
		await physics_frame
		var speed := Vector2(_driver.velocity.x, _driver.velocity.z).length()
		if ran < 0 and speed > 2.5:
			ran = tick
		if ran >= 0 and String(_guard.get("state")) == "investigate":
			heard = tick
			state_then = String(_guard.get("state"))
			break
	Input.action_release("accelerate")
	Input.action_release("sprint")
	var look: Vector3 = _guard.get("look_at")
	var toward := look != Vector3.INF and _flat(look, _driver.global_position) < 2.5
	_place(AWAY, AWAY + Vector3.RIGHT)
	_check(ran >= 0 and heard >= 0 and heard - ran <= 2 and toward, ("R10: running 4 m behind "
		+ "him (running from tick %d), he hears it by tick %d (%s) and has somewhere to look where "
		+ "Ethan ran (%s)") % [ran, heard, state_then, toward])
	await _frames(30)


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-stealth-%d-%d.cfg" % [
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
	_driver = _app.get("driver") as CharacterBody3D


func _place(at: Vector3, look: Vector3) -> void:
	_driver.global_position = at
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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _seconds(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("AI STEALTH RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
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
