extends "res://bt/bt_node.gd"
## Exercise 3's action: the guard walks to his current patrol point. Each tick it moves him one
## step (`step_toward`). What it answers tells the Sequence it sits in whether to move on to its
## next child, "Wait at the point".


func _init() -> void:
	super("Walk to the point")


func _run(actor: Object, board: Dictionary) -> int:
	var arrived: bool = actor.call("step_toward", actor.call("current_point"),
		float(board["delta"]))
	# EXERCISE 3: answer what this action has done this tick. `step_toward` moved the guard one
	# step and told you whether he has arrived. This stub says "done" after the first step.
	return SUCCESS
