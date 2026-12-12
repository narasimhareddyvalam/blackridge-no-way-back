extends SceneTree
## Exercise 2's check (objective O2: make the guard notice the player and increase or decrease
## the suspicion meter based on what the guard sees). Run it from the repository root:
##   GODOT_PROJECT=teach/starter scripts/run-test.sh check_meter.gd 60
## It plays scenes/watch.tscn through Godot's real loop: a guard standing, facing ahead. Nothing
## in it is random. The player is placed (not walked) where the rule is about distance.
##   E2a: 10 m in front of him, in plain sight, the meter is full (1.0) after 1 s.
##   E2b: then behind him, out of sight, it is back to 0 after 2 s.
## Both are measured twice: at 60 and at 30 physics ticks a second (set here with
## Engine.physics_ticks_per_second). A meter that counts ticks instead of seconds fills twice as
## slowly at 30, so only a meter that uses `delta` passes both. (--fixed-fps alone would not show
## it: it leaves physics at 60 ticks a second.)

const HINT := "Check if delta is being used while updating the meter."
const SCENE := "res://scenes/watch.tscn"
const AHEAD := Vector3(0.0, 0.05, -10.0)
const BEHIND := Vector3(0.0, 0.05, 10.0)

var _checks := 0
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("Exercise 2 (O2): the suspicion meter, at 60 and at 30 physics ticks a second.")
	for hz: int in [60, 30]:
		Engine.physics_ticks_per_second = hz
		var scene := (load(SCENE) as PackedScene).instantiate() as Node3D
		root.add_child(scene)
		await physics_frame
		var guard := scene.get_node("Guard") as Node3D
		var player := scene.get_node("Player") as Node3D
		player.global_position = AHEAD
		var ticks := 0
		while _meter(guard) < 0.999 and ticks < hz * 3:
			await physics_frame
			ticks += 1
		var full := _meter(guard)
		var seconds := float(ticks) / hz
		_report(full >= 0.999 and absf(seconds - 1.0) <= 1.0 / hz + 0.0001, ("E2a: at %d ticks "
			+ "a second, 10 m away in plain sight, the meter should be full after 1.0 s. It read "
			+ "%.2f after %.2f s.") % [hz, full, seconds])
		player.global_position = BEHIND
		ticks = 0
		while _meter(guard) > 0.0 and ticks < hz * 4:
			await physics_frame
			ticks += 1
		var left := _meter(guard)
		seconds = float(ticks) / hz
		_report(full >= 0.999 and left <= 0.0 and absf(seconds - 2.0) <= 1.0 / hz + 0.0001,
			("E2b: at %d ticks a second, out of sight, the full meter should be back to 0 after "
			+ "2.0 s. It read %.2f after %.2f s (full before: %.2f; a meter that never filled "
			+ "cannot drain).") % [hz, left, seconds, full])
		scene.queue_free()
		await process_frame
	Engine.physics_ticks_per_second = 60
	_finish()


func _meter(guard: Node3D) -> float:
	return float((guard.get("meter") as Object).get("value"))


func _report(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("PASS: " + what)
	else:
		_failures += 1
		print("FAIL: " + what + " Hint: " + HINT)


func _finish() -> void:
	print("CHECK_METER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
