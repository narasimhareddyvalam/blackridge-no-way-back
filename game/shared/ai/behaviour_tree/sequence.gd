extends "res://shared/ai/behaviour_tree/bt_node.gd"
## A Sequence, the tree's "and then": it ticks its children in order and stops at the first that
## does not succeed. A child that is RUNNING is resumed on the next tick, not started again from
## the first child; one that fails fails the whole Sequence. When every child has succeeded, or one
## fails, the Sequence starts over: its children are reset, ready for the next time.

var _current := 0


func _run(actor: Object, board: Dictionary) -> int:
	while _current < children.size():
		var result: int = children[_current].tick(actor, board)
		if result == RUNNING:
			return RUNNING
		if result == FAILURE:
			_restart()
			return FAILURE
		_current += 1
	_restart()
	return SUCCESS


func _restart() -> void:
	_current = 0
	for child in children:
		child.reset()


func _reset() -> void:
	_current = 0
