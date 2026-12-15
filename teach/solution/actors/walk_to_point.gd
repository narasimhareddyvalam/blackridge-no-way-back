extends "res://bt/bt_node.gd"
## Exercise 3's action: the guard walks to his current patrol point. Each tick it moves him one
## step (`step_toward`). It must answer RUNNING while he is still on his way, and SUCCESS only once
## he is there, so the Sequence it sits in waits for him before it moves on to "Wait at the point".


func _init() -> void:
	super("Walk to the point")


func _run(actor: Object, board: Dictionary) -> int:
	var arrived: bool = actor.call("step_toward", actor.call("current_point"),
		float(board["delta"]))
	if arrived:
		return SUCCESS
	return RUNNING
