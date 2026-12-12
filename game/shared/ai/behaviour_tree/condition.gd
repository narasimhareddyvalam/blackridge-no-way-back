extends "res://shared/ai/behaviour_tree/bt_node.gd"
## A Condition: a question about this tick, answered at once. `test` is called as
## `test.call(actor, board)` and returns true (SUCCESS) or false (FAILURE). It changes nothing.

var test: Callable


func _init(name: String, question: Callable) -> void:
	super(name)
	test = question


func _run(actor: Object, board: Dictionary) -> int:
	return SUCCESS if bool(test.call(actor, board)) else FAILURE
