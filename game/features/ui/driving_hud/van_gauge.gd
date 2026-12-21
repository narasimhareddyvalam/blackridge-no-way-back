extends Control
## The van's speedometer in the corner (the author, 2026-12-19: "remove the speed and add a
## speedometer anolog with health integrated in the analog"; of the designs on the canvas, "go with
## G"): a dial in the night-glow style, drawn in code. Its scale runs 0 to TOP km/h over 240
## degrees, a tick every 10 and a number every 20, and the ticks the needle has passed glow amber;
## the van's health fills the arc in the dial's gap (green, amber below half, red below a quarter)
## with the heart and its per cent above it, the two centred together (the author: "the heart isnt in
## place correctly", when the heart stood still and a wider number ran into it); the gear lever's
## place among R, N and D under KM/H, lit with a short bar under it and the others dark (the
## author's J2: "lets do this with N as well. N is for netural"), the headlights' lamp at the top
## (green on low beam, blue on high, dark when off), and a warning sign below a quarter's health.
## Drawn in UNITS (the design's 340) scaled to the control's size; redrawn only when what it shows
## changes.

const HealthIcon = preload("health_icon.gd")
const UNITS := 340.0
const TOP := 120.0
const START := -120.0
const SWEEP := 240.0
const GAP_FROM := 138.0
const GAP_TO := 222.0
const NEEDLE_STEP := 0.25
## The heart's size, its gap to the per cent, the line they share and the per cent's size (UNITS).
const HEART := Vector2(21.0, 20.0)
const HEART_GAP := 5.0
const HEALTH_LINE := 281.0
const VALUE_SIZE := 20.0
## The gear's letters left to right, their line, spacing and size, the bar under the lit one, its
## top (UNITS), and each letter's colour while the lever is there: D amber like the needle, N white,
## R red.
const GEARS: Array[String] = ["R", "N", "D"]
const GEAR_LINE := 238.0
const GEAR_STEP := 32.0
const GEAR_SIZE := 25.0
const GEAR_BAR := Vector2(16.0, 3.5)
const GEAR_BAR_TOP := 252.0
const GEAR_LIT := {"R": Color("ff5a4f"), "N": Color("e2e5df"), "D": Color("ffb347")}
const GLOW_ALPHA := 0.25
const PANEL := Color(0.008, 0.012, 0.016, 0.62)
const FACE := Color("06080a")
const RIM := Color("1b2024")
const LIT := Color("ffb347")
const LIT_MAJOR := Color("ffc46b")
const LIT_LABEL := Color("ffd9a0")
const DIM := Color("3a4146")
const DIM_MAJOR := Color("4a5156")
const DIM_LABEL := Color("6f777b")
const TRACK := Color("161b1e")
const HUB := Color("1d2226")
const GREEN := Color("62c16f")
const AMBER := Color("e0a84a")
const RED := Color("d64541")
const HIGH_BEAM := Color("5aa9ff")
const INK := Color("e2e5df")
const MUTED := Color("8b9296")

var speed_kmh := 0.0
var gear := "D"
var health := 100.0
var beams := "low"
var font: Font
var _heart: Control
var _value: Label
var _bar := StyleBoxFlat.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(220.0, 220.0)


func _ready() -> void:
	_heart = HealthIcon.new()
	_heart.name = "GaugeHeart"
	add_child(_heart)
	_value = Label.new()
	_value.name = "GaugeValue"
	_value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_value.add_theme_color_override("font_color", INK)
	if font != null:
		_value.add_theme_font_override("font", font)
	add_child(_value)
	resized.connect(_place_health)
	_place_health()


## What the dial shows: the van's speed (km/h), its gear ("D", "N" or "R"), its health (0 to 100)
## and its headlights ("off", "low" or "high").
func show_state(speed: float, gear_now: String, health_now: float, beams_now: String) -> void:
	if absf(speed - speed_kmh) < NEEDLE_STEP and gear_now == gear and is_equal_approx(health_now,
			health) and beams_now == beams:
		return
	speed_kmh = speed
	gear = gear_now
	health = health_now
	beams = beams_now
	_place_health()
	queue_redraw()


func health_share() -> float:
	return clampf(health / 100.0, 0.0, 1.0)


func health_colour() -> Color:
	return band(health_share())


## Health's colour at a share of full: green, amber at half or less, red at a quarter or less (the
## meters on foot use it too).
static func band(share: float) -> Color:
	return GREEN if share > 0.5 else (AMBER if share > 0.25 else RED)


## Where a gear's letter stands on the dial (its centre, in the dial's pixels).
func gear_spot(letter: String) -> Vector2:
	return _at(Vector2(170.0 + GEAR_STEP * (GEARS.find(letter) - 1), GEAR_LINE))


## A gear letter's colour: lit while the lever is there, dark grey otherwise.
func gear_colour(letter: String) -> Color:
	return GEAR_LIT[letter] if letter == gear else DIM_MAJOR


func _scale() -> float:
	return minf(size.x, size.y) / UNITS


func _at(units: Vector2) -> Vector2:
	return (size - Vector2.ONE * UNITS * _scale()) / 2.0 + units * _scale()


func _on_dial(r: float, degrees: float) -> Vector2:
	var angle := deg_to_rad(degrees - 90.0)
	return _at(Vector2(170.0, 170.0) + Vector2(cos(angle), sin(angle)) * r)


func _degrees(value: float) -> float:
	return START + SWEEP * clampf(value, 0.0, TOP) / TOP


func _arc(r: float, from: float, to: float, colour: Color, width: float, glow: bool) -> void:
	if to - from < 0.3:
		return
	var centre := _at(Vector2(170.0, 170.0))
	var a0 := deg_to_rad(from - 90.0)
	var a1 := deg_to_rad(to - 90.0)
	if glow:
		draw_arc(centre, r * _scale(), a0, a1, 40, Color(colour, 0.25), width * _scale() * 2.4, true)
	draw_arc(centre, r * _scale(), a0, a1, 40, colour, width * _scale(), true)


func _spoke(r_in: float, r_out: float, degrees: float, colour: Color, width: float,
		glow: bool) -> void:
	var a := _on_dial(r_in, degrees)
	var b := _on_dial(r_out, degrees)
	if glow:
		draw_line(a, b, Color(colour, 0.25), width * _scale() * 2.6, true)
	draw_line(a, b, colour, width * _scale(), true)


func _text(words: String, centre: Vector2, units_size: float, colour: Color,
		glow := false) -> void:
	if font == null:
		return
	var size_px := roundi(units_size * _scale())
	var extent := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px)
	var at := centre + Vector2(-extent.x / 2.0, extent.y * 0.32)
	if glow:
		draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px,
			maxi(1, roundi(6.0 * _scale())), Color(colour, GLOW_ALPHA))
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, colour)


## The heart and the per cent beside it, centred together on their line under the gear.
func _place_health() -> void:
	if _heart == null:
		return
	var scale := _scale()
	_value.text = "%d%%" % roundi(health)
	_value.add_theme_font_size_override("font_size", maxi(1, roundi(VALUE_SIZE * scale)))
	_value.reset_size()
	_heart.custom_minimum_size = HEART * scale
	_heart.size = HEART * scale
	var gap := HEART_GAP * scale
	var line := _at(Vector2(170.0, HEALTH_LINE))
	var left := line.x - (_heart.size.x + gap + _value.size.x) / 2.0
	_heart.position = Vector2(left, line.y - _heart.size.y / 2.0)
	_value.position = Vector2(left + _heart.size.x + gap, line.y - _value.size.y / 2.0)


func _draw() -> void:
	var centre := _at(Vector2(170.0, 170.0))
	draw_circle(centre, 166.0 * _scale(), PANEL)
	draw_circle(centre, 150.0 * _scale(), FACE)
	draw_arc(centre, 150.0 * _scale(), 0.0, TAU, 64, RIM, 2.0 * _scale(), true)
	for value in range(0, int(TOP) + 1, 10):
		var degrees := _degrees(value)
		var big := value % 20 == 0
		var passed := float(value) <= speed_kmh
		var colour := (LIT_MAJOR if big else LIT) if passed else (DIM_MAJOR if big else DIM)
		_spoke(116.0 if big else 124.0, 140.0, degrees, colour, 4.0 if big else 2.0, passed)
		if big:
			_text(str(value), _on_dial(100.0, degrees), 21.0, LIT_LABEL if passed else DIM_LABEL)
	_lamp()
	_arc(148.0, GAP_FROM, GAP_TO, TRACK, 10.0, false)
	_arc(148.0, GAP_TO - (GAP_TO - GAP_FROM) * health_share(), GAP_TO, health_colour(), 10.0, true)
	_text("KM/H", _at(Vector2(170.0, 207.0)), 17.0, MUTED)
	_gears()
	if health_share() <= 0.25:
		_warning(_at(Vector2(214.0, 268.0)))
	_needle(centre)


## R, N and D side by side, the lever's letter lit and glowing with its bar under it.
func _gears() -> void:
	for letter in GEARS:
		_text(letter, gear_spot(letter), GEAR_SIZE, gear_colour(letter), letter == gear)
	if not GEARS.has(gear):
		return
	var lit := gear_colour(gear)
	_bar.bg_color = lit
	_bar.shadow_color = Color(lit, 0.55)
	_bar.shadow_size = maxi(1, roundi(5.0 * _scale()))
	_bar.set_corner_radius_all(maxi(1, roundi(GEAR_BAR.y / 2.0 * _scale())))
	var x := 170.0 + GEAR_STEP * (GEARS.find(gear) - 1) - GEAR_BAR.x / 2.0
	draw_style_box(_bar, Rect2(_at(Vector2(x, GEAR_BAR_TOP)), GEAR_BAR * _scale()))


func _lamp() -> void:
	var colour := HIGH_BEAM if beams == "high" else (GREEN if beams == "low" else DIM)
	var origin := Vector2(156.0, 100.0)
	var body := PackedVector2Array()
	for step in range(9):
		var angle := -PI / 2.0 + PI * step / 8.0
		body.append(_at(origin + Vector2(14.0, 9.0) + Vector2(cos(angle), sin(angle)) * 8.0))
	draw_colored_polygon(body, colour)
	for row in range(4):
		var y := 3.0 + 4.0 * row
		var from := origin + Vector2(1.0, y + (0.0 if beams == "high" else 3.0))
		var to := origin + Vector2(10.0, y)
		if beams != "off":
			draw_line(_at(from), _at(to), Color(colour, 0.25), 6.0 * _scale(), true)
		draw_line(_at(from), _at(to), colour, 2.5 * _scale(), true)


func _warning(at: Vector2) -> void:
	var s := _scale()
	var corners := PackedVector2Array([at + Vector2(11.0, 0.0) * s, at + Vector2(22.0, 19.0) * s,
		at + Vector2(0.0, 19.0) * s])
	draw_colored_polygon(corners, RED)
	draw_rect(Rect2(at + Vector2(10.0, 6.0) * s, Vector2(2.0, 7.0) * s), Color.WHITE)
	draw_rect(Rect2(at + Vector2(10.0, 15.0) * s, Vector2(2.0, 2.0) * s), Color.WHITE)


func _needle(centre: Vector2) -> void:
	var turn := deg_to_rad(_degrees(speed_kmh))
	var points := PackedVector2Array()
	for corner: Vector2 in [Vector2(-4.0, 10.0), Vector2(0.0, -114.0), Vector2(4.0, 10.0)]:
		points.append(centre + corner.rotated(turn) * _scale())
	draw_line(centre, centre + Vector2(0.0, -110.0).rotated(turn) * _scale(), Color(LIT, 0.25),
		10.0 * _scale(), true)
	draw_colored_polygon(points, LIT)
	draw_circle(centre, 12.0 * _scale(), HUB)
	draw_arc(centre, 12.0 * _scale(), 0.0, TAU, 24, LIT, 3.0 * _scale(), true)
