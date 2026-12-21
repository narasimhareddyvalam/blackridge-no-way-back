extends "res://features/ui/driving_hud/health_icon.gd"
## The icons leading the meters on foot (the author, 2026-12-19, of the designs for his health on
## foot: H2, "the heart, the eye and the bolt"): `kind` "heart" draws health's heart, "eye" an eye
## for stealth (how near a guard is to spotting him) and "bolt" a lightning bolt for strength, each
## in its meter's colour. Drawn in code at its own size from the design's outlines: the eye's lids
## two curves in a 34 by 22 box, the bolt a seven-cornered outline in a 24 by 34 box.

const EYE := Color("9fb7c9")
const BOLT := Color("b5c99a")
const EYE_BOX := Vector2(34.0, 22.0)
const BOLT_BOX := Vector2(24.0, 34.0)
const BOLT_CORNERS: Array[Vector2] = [Vector2(14.0, 0.0), Vector2(2.0, 18.0), Vector2(12.0, 18.0),
	Vector2(8.0, 32.0), Vector2(22.0, 12.0), Vector2(12.0, 12.0), Vector2(16.0, 0.0)]
const LID_STEPS := 16


func _draw() -> void:
	match kind:
		"eye":
			_eye()
		"bolt":
			_bolt()
		_:
			super()


func _fit(box: Vector2) -> Transform2D:
	var scale := minf(size.x / box.x, size.y / box.y)
	return Transform2D(0.0, Vector2.ONE * scale, 0.0, (size - box * scale) / 2.0)


func _eye() -> void:
	var fit := _fit(EYE_BOX)
	var lids := PackedVector2Array()
	for step in range(LID_STEPS + 1):
		lids.append(fit * Vector2(1.0, 11.0).bezier_interpolate(Vector2(9.0, 1.0),
			Vector2(25.0, 1.0), Vector2(33.0, 11.0), float(step) / LID_STEPS))
	for step in range(1, LID_STEPS + 1):
		lids.append(fit * Vector2(33.0, 11.0).bezier_interpolate(Vector2(25.0, 21.0),
			Vector2(9.0, 21.0), Vector2(1.0, 11.0), float(step) / LID_STEPS))
	draw_polyline(lids, EYE, 3.0 * fit.get_scale().x, true)
	draw_circle(fit * Vector2(17.0, 11.0), 5.0 * fit.get_scale().x, EYE)


func _bolt() -> void:
	var fit := _fit(BOLT_BOX)
	var corners := PackedVector2Array()
	for corner in BOLT_CORNERS:
		corners.append(fit * corner)
	draw_colored_polygon(corners, BOLT)
