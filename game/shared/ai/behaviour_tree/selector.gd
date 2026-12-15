extends "res://shared/ai/behaviour_tree/bt_node.gd"
## A Selector, the tree's "or", in priority order: it ticks its children from the first, and the
## first that does not fail decides its answer. It starts from the first child on every tick, so a
## higher-priority child whose condition comes true takes over on that same tick. The lower child
## it interrupts, if it was RUNNING, is reset, so it starts over when it next runs. All fail:
## FAILURE.

## The child that answered last tick (-1: none), which names the branch the owner is in.
var winner := -1
var _running := -1


func _run(actor: Object, board: Dictionary) -> int:
	for index in range(children.size()):
		var result: int = children[index].tick(actor, board)
		if result != FAILURE:
			if _running != -1 and _running != index:
				children[_running].reset()
			_running = index if result == RUNNING else -1
			winner = index
			return result
	if _running != -1:
		children[_running].reset()
	_running = -1
	winner = -1
	return FAILURE


func _reset() -> void:
	_running = -1
	winner = -1
