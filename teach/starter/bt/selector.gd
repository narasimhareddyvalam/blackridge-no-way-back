extends "res://bt/bt_node.gd"
## A Selector, the tree's "or", in priority order: it ticks its children from the first, and the
## first that does not fail decides its answer. It starts from the first child on every tick, so a
## higher-priority child whose condition comes true takes over on that same tick. The lower child
## it interrupts, if it was RUNNING, is reset, so it starts over when it next runs. All fail:
## FAILURE.

## The child that answered last tick (-1: none), which names the branch the owner is in.
var winner := -1
var _running := -1


func _run(actor: Object, board: Dictionary) -> int:
	# EXERCISE 1 (with sequence.gd): write the Selector's tick, as the comment at the top says.
	# Tick the children in order with `children[index].tick(actor, board)`, and decide when to
	# stop. Set `winner` to the index of the child that decided the answer (-1 when none did).
	# A child that was RUNNING last tick and lost to another must be reset (`reset()`); keep
	# its index in `_running` from tick to tick. This stub never ticks a child.
	winner = -1
	return FAILURE


func _reset() -> void:
	_running = -1
	winner = -1
