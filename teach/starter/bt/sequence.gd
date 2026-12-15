extends "res://bt/bt_node.gd"
## A Sequence, the tree's "and then": it ticks its children in order and stops at the first that
## does not succeed. A child that is RUNNING is resumed on the next tick, not started again from
## the first child; one that fails fails the whole Sequence. When every child has succeeded, or one
## fails, the Sequence starts over: its children are reset, ready for the next time.

var _current := 0


func _run(actor: Object, board: Dictionary) -> int:
	# EXERCISE 1 (with selector.gd): write the Sequence's tick, as the comment at the top says.
	# Tick the children in order from `_current`, with `children[_current].tick(actor, board)`,
	# and decide when to stop and what to answer. When it is done (all succeeded, or one
	# failed), call `_restart()`. This stub never ticks a child.
	return FAILURE


func _restart() -> void:
	_current = 0
	for child in children:
		child.reset()


func _reset() -> void:
	_current = 0
