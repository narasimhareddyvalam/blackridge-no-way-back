extends "res://shared/ai/behaviour_tree/bt_node.gd"
## Wait: RUNNING while time is left, counted down by the board's `delta` (physics time, so the wait
## lasts as long at any tick rate), then SUCCESS. Reset, it waits the full `seconds` again.
## `finish()` leaves no time, for an owner who has already stood long enough.

var seconds := 0.0
var remaining := 0.0


func _init(name: String, duration: float) -> void:
	super(name)
	seconds = duration
	remaining = duration


func _run(_actor: Object, board: Dictionary) -> int:
	if remaining > 0.0:
		remaining -= float(board.get("delta", 0.0))
		return RUNNING
	return SUCCESS


func finish() -> void:
	remaining = 0.0


func _reset() -> void:
	remaining = seconds
