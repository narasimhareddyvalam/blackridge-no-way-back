extends CanvasLayer
## What the player reads on screen: the guard's branch and suspicion, the keys, and "SEEN TOO
## LONG" once his meter is full. The scenario decides that, from the guard's meter, as a game's
## mission would; the guard himself only decides what he does.

@export var guard_path: NodePath

var _label: Label


func _ready() -> void:
	_label = Label.new()
	_label.position = Vector2(16.0, 40.0)
	_label.add_theme_font_size_override("font_size", 20)
	add_child(_label)


func _process(_delta: float) -> void:
	var guard := get_node_or_null(guard_path)
	if guard == null:
		return
	var meter := float((guard.get("meter") as Object).get("value"))
	var lines := ["Guard: %s    suspicion %.2f" % [guard.get("state"), meter],
		"W A S D move, Shift runs, F3 shows the guard's tree"]
	if meter >= 1.0:
		lines.append("SEEN TOO LONG")
	_label.text = "\n".join(lines)
