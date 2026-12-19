extends Control
## A meter on foot as ten segments (the author, 2026-12-19, of the designs for his health on foot:
## H2, "the three bars become glowing segments"): lit to its value in tenths, rounded up from the
## per cent shown beside it, each lit segment glowing in the meter's colour and the rest dark.
## Redrawn only when what it shows changes.

const COUNT := 10
const SEGMENT := Vector2(15.0, 9.0)
const GAP := 3.0
const UNLIT := Color("1a1f22")
const GLOW := 6
const GLOW_ALPHA := 0.55

## The meter's value, 0 to 100 (the HUD gives it).
var value := 0.0:
	set(amount):
		var before := lit()
		value = amount
		if lit() != before:
			queue_redraw()
## The lit segments' colour (the HUD gives it; health's follows its value).
var colour := Color.WHITE:
	set(shade):
		if shade.is_equal_approx(colour):
			return
		colour = shade
		_on.bg_color = shade
		_on.shadow_color = Color(shade, GLOW_ALPHA)
		queue_redraw()
var _on := StyleBoxFlat.new()
var _off := StyleBoxFlat.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(COUNT * (SEGMENT.x + GAP) - GAP, SEGMENT.y)
	_on.set_corner_radius_all(2)
	_off.set_corner_radius_all(2)
	_on.bg_color = colour
	_on.shadow_color = Color(colour, GLOW_ALPHA)
	_on.shadow_size = GLOW
	_off.bg_color = UNLIT


## How many of the ten are lit: the per cent shown, in tenths, rounded up.
func lit() -> int:
	return ceili(roundi(clampf(value, 0.0, 100.0)) / 10.0)


func _draw() -> void:
	var count := lit()
	for index in range(COUNT):
		draw_style_box(_on if index < count else _off,
			Rect2(Vector2(index * (SEGMENT.x + GAP), 0.0), SEGMENT))
