extends SceneTree
## The teaching project's patrol scene, filmed for Assignment 9's film: scenes/patrol.tscn as a
## learner runs it (F5), the guard's debug view shown by a real F3 key event, the player left
## hidden behind the wall (no keys pressed), for SECONDS. Run it on teach/solution (the guard
## walks to each point, waits and walks on) and on a copy of the starter with Exercises 1 and 2
## solved (tools/teach/solve_up_to.sh 3: the guard creeps, a step and a wait, Exercise 3's bug).
## Windowed with Movie Maker, from an isolated copy of the project (its override.cfg sets the 4K
## window):
##   Godot --path <copy> --fixed-fps 30 --write-movie <absolute .ogv> --script <this file>

const SECONDS := 16.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var scene := (load("res://scenes/patrol.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_F3
		event.physical_keycode = KEY_F3
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
	print("INPUT %6d  F3 (the guard's debug view)" % Engine.get_physics_frames())
	var guard := scene.get_node("Guard") as Node3D
	var start := guard.global_position
	var waited := 0.0
	while waited < SECONDS:
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if int(waited * 60.0) % 60 == 0:
			print("FILM %6d  guard at %s, branch %s, %.2f m from his start" % [
				Engine.get_physics_frames(), guard.global_position.snapped(Vector3.ONE * 0.01),
				guard.get("state"), guard.global_position.distance_to(start)])
	quit(0)
