extends "res://shared/ai/behaviour_tree/bt_node.gd"
## An Action: something the owner does, which may take many ticks. `work` is called as
## `work.call(actor, board)` and returns SUCCESS, FAILURE or RUNNING (still doing it). `on_reset`,
## if given, is called when the action is reset (interrupted, or its Sequence starts over), so
## whatever it keeps track of starts again.

var work: Callable
var on_reset: Callable


func _init(name: String, doing: Callable, restart: Callable = Callable()) -> void:
	super(name)
	work = doing
	on_reset = restart


func _run(actor: Object, board: Dictionary) -> int:
	return int(work.call(actor, board))


func _reset() -> void:
	if on_reset.is_valid():
		on_reset.call()
