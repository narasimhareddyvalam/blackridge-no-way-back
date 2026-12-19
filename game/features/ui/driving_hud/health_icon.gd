extends Control
## The health icon on the play screen (the author, 2026-12-19: "add vehicle health as well with
## health icon ... make sure to add icons to make it obvious what it is health"; then, of the van
## with a red cross first drawn, which could read as an ambulance: "switch to heart"): a red heart,
## health's common sign, beside the van's health bar and by Ethan's. Drawn in code at its own size,
## from the heart curve x = 16 sin^3 t, y = 13 cos t - 5 cos 2t - 2 cos 3t - cos 4t.

const RED := Color("e0464b")
const SHINE := Color(1.0, 1.0, 1.0, 0.35)
const STEPS := 48

## What it shows (the tests read it).
var kind := "heart"


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(18.0, 16.0)


func _draw() -> void:
	var curve := PackedVector2Array()
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for index in range(STEPS):
		var t := TAU * index / STEPS
		var point := Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t)
			- 2.0 * cos(3.0 * t) - cos(4.0 * t)))
		curve.append(point)
		low = Vector2(minf(low.x, point.x), minf(low.y, point.y))
		high = Vector2(maxf(high.x, point.x), maxf(high.y, point.y))
	var scale := minf(size.x / (high.x - low.x), size.y / (high.y - low.y))
	var offset := (size - (high - low) * scale) / 2.0
	var heart := PackedVector2Array()
	for point in curve:
		heart.append(offset + (point - low) * scale)
	draw_colored_polygon(heart, RED)
	draw_circle(offset + Vector2(0.27, 0.27) * (high - low) * scale, minf(size.x, size.y) * 0.1,
		SHINE)
