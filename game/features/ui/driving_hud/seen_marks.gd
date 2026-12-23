extends Control
## The player's stealth marks (#358, Mission 2's escape; Plan C part 1, task 3, the armed men;
## redrawn on 2026-12-20 at the author's word, on the F3 debug view in the walkthrough film: "we
## should just show him stealth icons ... just add a icon on top of guards with circle meter, if
## the meter fills fully it means they saw ethan"). The F3 view stays the developer's.
##
## Over the head of each guard whose meter is above nothing, an eye inside a ring that fills
## clockwise from the top with how near he is to acting on Ethan: pale white while it rises, amber
## past half, red and full once he is sure, has seen him (an escape guard's catch, an armed man
## opening fire). The app gives each guard's share, 0..1 (`show_marks`: an escape guard's `sight`
## over the escape's CATCH_AFTER, an armed man's meter over his ATTACK_AT), those at nothing too:
## once a guard's share is back at nothing his mark fades out over FADE and goes, while a guard
## the app no longer gives (down, or Ethan in the van) loses his at once. A mark is drawn only
## where his head is on the screen, never behind the camera or pinned to the screen's edge; its
## size follows his distance from the camera, within SMALLEST..LARGEST. The HUD hides the marks in
## cutscenes and under the menu. They are given positions and numbers and hold no guard, so they
## write nothing to one.
##
## The convention followed is the detection meter shipped stealth games draw over an enemy's head:
## Far Cry 3's (Ubisoft, 2012), a white mark that fills as he makes the player out, drains if the
## player hides first, and when full means he attacks; and Assassin's Creed Syndicate's (Ubisoft,
## 2015), a gauge over the head that turns from grey to yellow to red with his alarm (as described
## by gamerguides.com's guides to both games). The eye in a ring, its colours, sizes and widths,
## AMBER_FROM and FADE are Claude Code's choice.

## Where a mark sits over a guard: metres above his feet (he stands about 1.8 m).
const ABOVE := 2.25
## The ring's radius in pixels for a guard REFERENCE metres from the camera: nearer it grows,
## farther it shrinks, by REFERENCE over his distance, held within SMALLEST..LARGEST of RADIUS.
const RADIUS := 13.0
const REFERENCE := 10.0
const SMALLEST := 0.7
const LARGEST := 1.4
const WIDTH := 3.0
const EYE_WIDTH := 1.6
const ARC_POINTS := 48
const EYE_POINTS := 10
## A mark at nothing fades out over FADE seconds; a guard who has moved MATCH metres or less since
## the last frame is the same guard.
const FADE := 0.8
const MATCH := 1.0
const AMBER_FROM := 0.5
const SURE := 0.999
const PALE := Color(0.95, 0.95, 0.92)
const AMBER := Color(1.0, 0.7, 0.18)
const RED := Color(0.92, 0.16, 0.12)
const BACKING := Color(0.0, 0.0, 0.0, 0.45)
const TRACK := 0.3

## Each guard marked: the point over his head (`at`), his share and how faded in it is (`alpha`).
var _marks: Array[Dictionary] = []
var _icons: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `marks`: one [where the guard stands, how near he is to acting 0..1] for each guard the app
## gives, those at nothing too; seen by `camera`. The app calls it every frame.
func show_marks(marks: Array, camera: Camera3D) -> void:
	var fade := get_process_delta_time() / FADE
	var before := _marks
	_marks = []
	for mark: Array in marks:
		var at: Vector3 = (mark[0] as Vector3) + Vector3.UP * ABOVE
		var share := clampf(float(mark[1]), 0.0, 1.0)
		var alpha := 1.0 if share > 0.0 else _alpha_near(before, at) - fade
		if alpha > 0.0:
			_marks.append({"at": at, "share": share, "alpha": alpha})
	var had := not _icons.is_empty()
	_icons = _project(camera)
	if had or not _icons.is_empty():
		queue_redraw()


## How full each guard's mark is, on the screen or not (one for each guard marked).
func shares() -> Array:
	return _marks.map(func(mark: Dictionary) -> float: return float(mark["share"]))


## What is drawn just now, none while the marks are hidden: each icon's centre on the screen
## (`at`), its ring's radius, its fill 0..1, its colour, its alpha, and whether its guard is sure
## (`seen`).
func icons() -> Array:
	return _icons.duplicate(true) if is_visible_in_tree() else []


## The mark of the guard nearest `at` last frame, within MATCH metres: its alpha, taken out of
## `before` so that no other guard has it; 0 for none.
static func _alpha_near(before: Array[Dictionary], at: Vector3) -> float:
	var nearest := -1
	var gap := MATCH
	for index in range(before.size()):
		var apart := (before[index]["at"] as Vector3).distance_to(at)
		if apart <= gap:
			gap = apart
			nearest = index
	if nearest < 0:
		return 0.0
	var alpha := float(before[nearest]["alpha"])
	before.remove_at(nearest)
	return alpha


func _project(camera: Camera3D) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if camera == null:
		return found
	var screen := get_viewport_rect()
	for mark: Dictionary in _marks:
		var at: Vector3 = mark["at"]
		if camera.is_position_behind(at):
			continue
		var away := maxf(camera.global_position.distance_to(at), 0.1)
		var radius := RADIUS * clampf(REFERENCE / away, SMALLEST, LARGEST)
		var point := camera.unproject_position(at)
		if not screen.grow(radius).has_point(point):
			continue
		var share: float = mark["share"]
		found.append({"at": point, "radius": radius, "fill": share, "colour": _colour(share),
			"alpha": float(mark["alpha"]), "seen": share >= SURE})
	return found


static func _colour(share: float) -> Color:
	if share >= SURE:
		return RED
	if share >= AMBER_FROM:
		return AMBER
	return PALE


func _draw() -> void:
	for icon: Dictionary in _icons:
		_icon(icon["at"], icon["radius"], icon["fill"], icon["colour"], icon["alpha"])


## A soft dark disc behind; the ring's track, faint; its fill from the top, clockwise; the eye.
func _icon(at: Vector2, radius: float, fill: float, colour: Color, alpha: float) -> void:
	draw_circle(at, radius + WIDTH, Color(BACKING, BACKING.a * alpha))
	draw_arc(at, radius, 0.0, TAU, ARC_POINTS, Color(colour, TRACK * alpha), WIDTH, true)
	if fill > 0.0:
		var start := -PI / 2.0
		draw_arc(at, radius, start, start + TAU * fill, maxi(3, ceili(ARC_POINTS * fill)),
			Color(colour, alpha), WIDTH, true)
	_eye(at, radius * 0.6, Color(colour, alpha))


## An eye `half` pixels either side of `at`: its two lids meeting at the corners, and its iris.
func _eye(at: Vector2, half: float, colour: Color) -> void:
	var lids := PackedVector2Array()
	for index in range(EYE_POINTS + 1):
		var along := float(index) / EYE_POINTS
		lids.append(at + Vector2(lerpf(-half, half, along), -sin(PI * along) * half * 0.55))
	for index in range(EYE_POINTS, -1, -1):
		var along := float(index) / EYE_POINTS
		lids.append(at + Vector2(lerpf(-half, half, along), sin(PI * along) * half * 0.55))
	draw_polyline(lids, colour, EYE_WIDTH, true)
	draw_circle(at, half * 0.34, colour)
