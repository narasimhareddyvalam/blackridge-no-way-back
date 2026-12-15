extends SceneTree
## Exercise 1's check (objective O1: make a behaviour tree using selector, sequence and the three
## return statuses). Run it from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh check_tree.gd 60
## It plays scenes/patrol.tscn through Godot's real loop at a fixed 60 ticks a second and watches
## the guard. Nothing in it is random. It never calls your Selector or Sequence itself.
##   E1a (the Sequence): with the player far away, the guard waits 1 s at point A, walks to
##       point B, waits there 1 s, turns round (under a second), and walks back to A.
##   E1b (the Selector): the player, hidden behind the wall, walks out past its end by key presses
##       (A) until the guard sees her, and on for 0.4 s. He was walking his round; within 0.5 s
##       he stops and faces her (within 15°).
##   E1c (the Selector again): she walks back behind the wall (D): within 0.5 s he walks again.

const HINT := "Check when the selector and sequence should stop going through their children."
const SCENE := "res://scenes/patrol.tscn"
const POINT_A := Vector3(0.0, 0.0, 0.0)
const POINT_B := Vector3(0.0, 0.0, -10.0)
const FAR := Vector3(30.0, 0.05, 30.0)

var _checks := 0
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("Exercise 1 (O1): the Selector and the Sequence, watched through the guard.")
	await _check_round()
	await _check_notice()
	_finish()


## E1a: the round, with the player far away (placed there before the scene runs).
func _check_round() -> void:
	var scene := await _open()
	var guard := scene.get_node("Guard") as Node3D
	(scene.get_node("Player") as Node3D).global_position = FAR
	var reached_b := -1
	var left_b := -1
	var back_at_a := -1
	var walked := 0.0
	var last := guard.global_position
	for tick in range(20 * 60):
		await physics_frame
		walked += _flat(guard.global_position, last)
		last = guard.global_position
		var at_b := _flat(guard.global_position, POINT_B) <= 0.15
		if reached_b < 0 and at_b:
			reached_b = tick
		elif reached_b >= 0 and left_b < 0 and not at_b:
			left_b = tick
		elif left_b >= 0 and back_at_a < 0 and _flat(guard.global_position, POINT_A) <= 0.15:
			back_at_a = tick
	var waited := (left_b - reached_b) / 60.0 if reached_b >= 0 and left_b >= 0 else 0.0
	var ok := reached_b >= 0 and reached_b < 9 * 60 and waited >= 1.0 and waited <= 2.2 \
		and back_at_a >= 0
	_report(ok, ("E1a: the guard walks from A to B, waits there 1 s, turns round and walks back "
		+ "to A. He walked %.2f m in 20 s; reached B: %s; stood there %.2f s (1 s and his turn: "
		+ "1.0 to 2.2 s allowed); back at A: %s.") % [walked, _when(reached_b), waited,
		_when(back_at_a)])
	scene.queue_free()
	await process_frame


## E1b and E1c: she walks out from behind the wall, then back behind it, by key presses.
func _check_notice() -> void:
	var scene := await _open()
	var guard := scene.get_node("Guard") as Node3D
	var player := scene.get_node("Player") as Node3D
	var board: Dictionary = guard.get("board")
	Input.action_press("move_left")
	var seen_at := -1
	var trail: Array[Vector3] = []
	for tick in range(6 * 60):
		await physics_frame
		trail.append(guard.global_position)
		if bool(board["seen"]):
			seen_at = tick
			break
	var walking := trail.size() > 30 and _flat(trail[-1], trail[-31]) > 0.05
	var still := true
	var last := guard.global_position
	for tick in range(30):
		if tick == 24:
			Input.action_release("move_left")
		await physics_frame
		if tick >= 6:
			still = still and _flat(guard.global_position, last) < 0.001
		last = guard.global_position
	var to_her := player.global_position - guard.global_position
	var off := rad_to_deg((guard.call("facing") as Vector3).angle_to(Vector3(to_her.x, 0.0,
		to_her.z).normalized()))
	_report(seen_at >= 0 and walking and still and off <= 15.0, ("E1b: when he sees the player "
		+ "(%s), the guard, walking his round until then (%s), stops within 0.5 s (%s) and faces "
		+ "her (%.0f° off; 15° allowed).") % [_when(seen_at), walking, still, off])
	Input.action_press("move_right")
	var hidden_at := -1
	for tick in range(4 * 60):
		await physics_frame
		if not bool(board["seen"]):
			hidden_at = tick
			break
	Input.action_release("move_right")
	var from := guard.global_position
	await _frames(30)
	var moved := _flat(guard.global_position, from)
	_report(seen_at >= 0 and hidden_at >= 0 and moved > 0.05, ("E1c: when she is out of sight "
		+ "again (%s), within 0.5 s the guard walks his round again: he moved %.2f m.") % [
		_when(hidden_at), moved])
	scene.queue_free()
	await process_frame


func _open() -> Node3D:
	var scene := (load(SCENE) as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	await physics_frame
	return scene


func _report(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("PASS: " + what)
	else:
		_failures += 1
		print("FAIL: " + what + " Hint: " + HINT)


func _when(tick: int) -> String:
	return "after %.2f s" % (tick / 60.0) if tick >= 0 else "never"


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _finish() -> void:
	print("CHECK_TREE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
