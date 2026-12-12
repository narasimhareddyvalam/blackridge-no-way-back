extends RefCounted
## One node of a behaviour tree, written from scratch: Godot 4.7.2 has no behaviour tree of its
## own (the same code decides for the guards in Blackridge: No Way Back). Every tick the owner
## ticks the root; each node answers SUCCESS (done, it worked), FAILURE (done, it did not) or
## RUNNING (not done yet: tick me again). A node remembers its last answer and the tick it gave
## it, so the debug view can draw the path the tree took without changing anything. `reset()`
## puts a node, and everything under it, back to the start: a branch that was interrupted begins
## again next time.
##
## The board is the owner's notebook for this tick (a Dictionary): what it perceives, `delta` (the
## physics step, in seconds) and `tick` (a counter). Nodes read it; only the owner fills it in.

enum { SUCCESS, FAILURE, RUNNING }
const NAMES := ["SUCCESS", "FAILURE", "RUNNING"]

var label := ""
var children: Array = []
var status := FAILURE
var last_tick := -1


func _init(name: String = "", kids: Array = []) -> void:
	label = name
	children = kids


## Runs this node once and remembers what it answered.
func tick(actor: Object, board: Dictionary) -> int:
	last_tick = int(board.get("tick", 0))
	status = _run(actor, board)
	return status


func reset() -> void:
	status = FAILURE
	_reset()
	for child in children:
		child.reset()


func _run(_actor: Object, _board: Dictionary) -> int:
	return FAILURE


func _reset() -> void:
	pass
