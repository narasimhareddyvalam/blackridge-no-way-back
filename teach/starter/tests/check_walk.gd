extends SceneTree
## Exercise 3's check (objective O3: make the guard finish walking to a point before moving on to
## the next action). Run it from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh check_walk.gd 60
## It plays scenes/patrol.tscn through Godot's real loop at a fixed 60 ticks a second, the player
## far away. Nothing in it is random.
##   First: his tree answers at all: his branch is not "idle" (if it is, Exercise 1's Selector
##       and Sequence are not done yet).
##   E3a: the first time he stands still to wait after walking, he is at point B (within 0.2 m):
##       "Walk to the point" did not say it was done on its first step.
##   E3b: and then he moves on: within 3 s of stopping there he is walking back toward A, so the
##       action did say it was done once he arrived (an action that is never done keeps him at B).

const HINT := "Check if the action is returning SUCCESS before reaching the point."
const SCENE := "res://scenes/patrol.tscn"
const POINT_B := Vector3(0.0, 0.0, -10.0)
const FAR := Vector3(30.0, 0.05, 30.0)

var _checks := 0
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("Exercise 3 (O3): walking until he gets there (RUNNING, then SUCCESS).")
	var scene := (load(SCENE) as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	await physics_frame
	var guard := scene.get_node("Guard") as Node3D
	(scene.get_node("Player") as Node3D).global_position = FAR
	for tick in range(60):
		await physics_frame
	if String(guard.get("state")) == "idle":
		_checks += 1
		_failures += 1
		print("FAIL: E3: Finish Exercise 1 first: after 1 s the guard's tree has not chosen a "
			+ "branch (he is 'idle'), so the Selector and Sequence in bt/ are not done yet. "
			+ "Exercise 3 needs them.")
		_finish()
		return
	var start := guard.global_position
	var moved := false
	var still_for := 0
	var stopped_at := Vector3.INF
	var last := guard.global_position
	for tick in range(12 * 60):
		await physics_frame
		var step := _flat(guard.global_position, last)
		last = guard.global_position
		moved = moved or _flat(guard.global_position, start) > 0.01
		still_for = still_for + 1 if step < 0.0001 else 0
		if moved and still_for >= 30:
			stopped_at = guard.global_position
			break
	if not moved:
		_report(false, ("E3a: in 12 s the guard never set off from point A toward B. He stands "
			+ "at A, where he already is: 'Walk to the point' never said it was done there, so "
			+ "the Sequence never reached 'Wait at the point' and 'Next point'."))
		_finish()
		return
	var short := _flat(stopped_at, POINT_B) if stopped_at != Vector3.INF else INF
	_report(short <= 0.2, ("E3a: the first time the guard stops to wait, he should be at point "
		+ "B. He stopped %.2f m short of it (0.2 m allowed).") % short)
	var on_from := guard.global_position
	for tick in range(3 * 60):
		await physics_frame
	var went_on := _flat(guard.global_position, on_from)
	_report(short <= 0.2 and went_on > 0.3, ("E3b: after waiting at B, he should walk on toward "
		+ "the next point within 3 s. He moved %.2f m (0.3 m needed).") % went_on)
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
	print("CHECK_WALK RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
