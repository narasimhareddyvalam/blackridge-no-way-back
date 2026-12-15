extends SceneTree
## Exercise 4's check (objective O4: set the priority of behaviours so the guard stops patrolling
## when it notices the player). Run it from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh check_priority.gd 60
## It plays scenes/patrol.tscn through Godot's real loop at a fixed 60 ticks a second. Nothing in
## it is random. It watches every tick; it never calls the tree itself.
##   First: his tree answers at all: his branch is not "idle" (if it is, Exercise 1's Selector
##       and Sequence are not done yet).
##   E4: the player walks out from behind the wall by key presses (A). On the very tick the guard
##       first sees her, he is in "Notice", does not take a patrol step, and turns toward her.

const HINT := "Check if patrolling has higher priority than noticing the player."
const SCENE := "res://scenes/patrol.tscn"

var _checks := 0
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("Exercise 4 (O4): the order of the branches is their priority.")
	var scene := (load(SCENE) as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	await physics_frame
	var guard := scene.get_node("Guard") as Node3D
	var player := scene.get_node("Player") as Node3D
	var board: Dictionary = guard.get("board")
	for tick in range(150):
		await physics_frame
	if String(guard.get("state")) == "idle":
		_checks += 1
		_failures += 1
		print("FAIL: E4: Finish Exercise 1 first: after 2.5 s the guard's tree has not chosen a "
			+ "branch (he is 'idle'), so the Selector and Sequence in bt/ are not done yet. "
			+ "Exercise 4 needs them.")
		_finish()
		return
	Input.action_press("move_left")
	var last_at := guard.global_position
	var last_yaw := guard.rotation.y
	var seen := false
	var state := ""
	var stepped := 0.0
	var turned_toward := false
	for tick in range(6 * 60):
		await physics_frame
		if bool(board["seen"]):
			seen = true
			state = String(guard.get("state"))
			stepped = _flat(guard.global_position, last_at)
			var to_her := player.global_position - guard.global_position
			var wanted := atan2(-to_her.x, -to_her.z)
			turned_toward = absf(angle_difference(guard.rotation.y, wanted)) \
				< absf(angle_difference(last_yaw, wanted))
			break
		last_at = guard.global_position
		last_yaw = guard.rotation.y
	Input.action_release("move_left")
	_report(seen and state == "notice" and stepped < 0.001 and turned_toward, ("E4: on the tick "
		+ "the guard first sees the player (%s) he should be in Notice, not take a patrol step, "
		+ "and turn toward her. He was in '%s', stepped %.3f m, turned toward her: %s.") % [seen,
		state, stepped, turned_toward])
	_finish()


func _report(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("PASS: " + what)
	else:
		_failures += 1
		print("FAIL: " + what + " Hint: " + HINT)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _finish() -> void:
	print("CHECK_PRIORITY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
