extends Node3D
## The guards' debug view (Assignment 9, CHANGE-BRIEF.md §4.1, R16 and R17): F3 (`ai_debug`) shows
## and hides it; it starts hidden. Over each guard, on screen, a panel pinned above his head (the
## same size at any distance, hidden while he is behind the camera, moved aside rather than
## covering another guard's panel) shows:
## - his name and branch;
## - his suspicion meter as a bar;
## - his tree's top branches, and the children of the one he is in, each coloured by what it
##   answered on this tick: green SUCCESS, red FAILURE, yellow RUNNING, grey not reached (all
##   grey once his tree stops running).
## In the world, drawn through walls: his sight cone on the ground, red while he sees Ethan, and a
## marker where he last saw or heard Ethan, or where he is going to look.
## It only reads the guards (their `tree`, `board`, `meter`, `state` and points) and writes
## nothing they read, so the game decides the same with it on or off. Hidden, it does no work.

const STATUS_COLOURS := [Color(0.35, 0.95, 0.45), Color(1.0, 0.35, 0.3), Color(1.0, 0.85, 0.25)]
const NOT_REACHED := Color(0.6, 0.6, 0.6)
const ABOVE := 2.1
const ARC := 16
const FONT := 15
const PANEL := Color(0.06, 0.07, 0.09, 0.78)
## Panels show for guards this near the camera; farther ones keep only their cone, so
## panels of guards far behind each other never stack.
const PANEL_RANGE := 30.0
## The space kept between two panels that would otherwise cover each other.
const GAP := 8.0

## Returns the guards to draw (the app's: the escape's and the hangar's, when they exist).
var guards_source: Callable
var shown := false
var _lines: MeshInstance3D
var _mesh := ImmediateMesh.new()
var _screen: CanvasLayer
var _panels: Dictionary = {}
var _open: Array = []
var _ticked: Dictionary = {}


func _ready() -> void:
	_lines = MeshInstance3D.new()
	_lines.name = "Lines"
	_lines.mesh = _mesh
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.no_depth_test = true
	paint.render_priority = 10
	_lines.material_override = paint
	_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_lines)
	_screen = CanvasLayer.new()
	_screen.name = "Panels"
	_screen.layer = 20
	add_child(_screen)
	_show(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ai_debug") and not event.is_echo():
		_show(not shown)
		get_viewport().set_input_as_handled()


func _show(on: bool) -> void:
	shown = on
	visible = on
	_screen.visible = on
	set_process(on)
	if not on:
		_mesh.clear_surfaces()
		for panel: Control in _panels.values():
			panel.visible = false


func _process(_delta: float) -> void:
	_mesh.clear_surfaces()
	var guards: Array = guards_source.call() if guards_source.is_valid() else []
	var drawn := {}
	_open.clear()
	_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	var any := false
	for guard: Node3D in guards:
		if not is_instance_valid(guard) or not guard.is_visible_in_tree() \
				or guard.get("tree") == null:
			continue
		any = true
		drawn[guard.get_instance_id()] = true
		_draw_cone(guard)
		_draw_marker(guard)
		_write_rows(guard)
	if not any:
		_mesh.surface_add_vertex(Vector3.ZERO)
		_mesh.surface_add_vertex(Vector3.ZERO)
	_mesh.surface_end()
	for id: int in _panels.keys():
		if not drawn.has(id):
			(_panels[id] as Control).visible = false
	_separate_panels()


## Two guards in line with the camera put their panels in the same place. The nearest guard's
## panel keeps its place; each farther one moves beside (or else above) any it would cover.
func _separate_panels() -> void:
	_open.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var area := get_viewport().get_visible_rect().size
	var placed: Array[Rect2] = []
	for entry: Array in _open:
		var panel := entry[1] as Control
		var rect := Rect2(panel.position, panel.size)
		for attempt in range(placed.size() * 4):
			var hit := -1
			for index in range(placed.size()):
				if placed[index].grow(GAP / 2.0).intersects(rect):
					hit = index
					break
			if hit < 0:
				break
			rect.position = _beside(rect, placed[hit], area)
		placed.append(rect)
		panel.position = rect.position


func _beside(rect: Rect2, other: Rect2, area: Vector2) -> Vector2:
	var right := Vector2(other.end.x + GAP, rect.position.y)
	var left := Vector2(other.position.x - rect.size.x - GAP, rect.position.y)
	var fits_right := right.x + rect.size.x <= area.x - 4.0
	var fits_left := left.x >= 4.0
	if fits_right and (not fits_left or rect.get_center().x >= other.get_center().x):
		return right
	if fits_left:
		return left
	return Vector2(rect.position.x, maxf(4.0, other.position.y - rect.size.y - GAP))


func _draw_cone(guard: Node3D) -> void:
	var constants: Dictionary = guard.get_script().get_script_constant_map()
	var reach := float(constants.get("SIGHT", 15.0))
	var half := float(constants.get("HALF_ANGLE", deg_to_rad(50.0)))
	var board: Dictionary = guard.get("board")
	var colour := Color(1.0, 0.3, 0.25) if bool(board.get("seen", false)) \
		else Color(0.4, 0.9, 1.0)
	var eye := guard.global_position + Vector3.UP * 0.15
	var ahead := -guard.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var previous := eye + ahead.rotated(Vector3.UP, -half) * reach
	_line(eye, previous, colour)
	for step in range(1, ARC + 1):
		var angle := -half + 2.0 * half * float(step) / ARC
		var point := eye + ahead.rotated(Vector3.UP, angle) * reach
		_line(previous, point, colour)
		previous = point
	_line(eye, previous, colour)


func _draw_marker(guard: Node3D) -> void:
	var point := Vector3.INF
	for key in ["look_at", "last_known"]:
		var value: Variant = guard.get(key)
		if value is Vector3 and value != Vector3.INF:
			point = value
			break
	if point == Vector3.INF:
		return
	var colour := Color(1.0, 0.85, 0.25)
	var ground := Vector3(point.x, guard.global_position.y, point.z)
	_line(ground, ground + Vector3.UP * 2.0, colour)
	_line(ground + Vector3(-0.4, 0.05, 0.0), ground + Vector3(0.4, 0.05, 0.0), colour)
	_line(ground + Vector3(0.0, 0.05, -0.4), ground + Vector3(0.0, 0.05, 0.4), colour)
	_line(guard.global_position + Vector3.UP * 0.1, ground + Vector3.UP * 0.1,
		Color(colour, 0.5))


func _line(a: Vector3, b: Vector3, colour: Color) -> void:
	_mesh.surface_set_color(colour)
	_mesh.surface_add_vertex(a)
	_mesh.surface_set_color(colour)
	_mesh.surface_add_vertex(b)


## The panel over his head: name and branch, the meter, then the tree's rows, each coloured by
## its answer; pinned to where his head is on screen, hidden while he is behind the camera.
func _write_rows(guard: Node3D) -> void:
	var tree: Object = guard.get("tree")
	var board: Dictionary = guard.get("board")
	var now := _live_tick_of(guard, int(board.get("tick", 0)))
	var meter_value := float((guard.get("meter") as Object).get("value"))
	var rows: Array = [[("%s: %s" % [guard.name, guard.get("state")]).to_upper(), Color.WHITE],
		[_bar(meter_value), Color.WHITE.lerp(Color(1.0, 0.35, 0.3), meter_value)]]
	var children: Array = tree.get("children")
	var winner := int(tree.get("winner"))
	for index in range(children.size()):
		var branch: Object = children[index]
		rows.append([_row(branch, now, 0), _colour(branch, now)])
		if index == winner:
			for child: Object in branch.get("children"):
				rows.append([_row(child, now, 1), _colour(child, now)])
	var panel := _panel_for(guard)
	var box := panel.get_child(0) as VBoxContainer
	while box.get_child_count() < rows.size():
		var label := Label.new()
		label.add_theme_font_size_override("font_size", FONT)
		label.add_theme_constant_override("outline_size", 4)
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		box.add_child(label)
	for index in range(box.get_child_count()):
		var label := box.get_child(index) as Label
		label.visible = index < rows.size()
		if label.visible:
			label.text = String(rows[index][0])
			label.add_theme_color_override("font_color", rows[index][1])
	var camera := get_viewport().get_camera_3d()
	var head := guard.global_position + Vector3.UP * ABOVE
	if camera == null or camera.is_position_behind(head) \
			or camera.global_position.distance_to(head) > PANEL_RANGE:
		panel.visible = false
		return
	panel.visible = true
	panel.reset_size()
	var anchor := camera.unproject_position(head)
	var area := get_viewport().get_visible_rect().size
	var at := anchor - Vector2(panel.size.x / 2.0, panel.size.y + 8.0)
	panel.position = Vector2(clampf(at.x, 4.0, maxf(4.0, area.x - panel.size.x - 4.0)),
		clampf(at.y, 4.0, maxf(4.0, area.y - panel.size.y - 4.0)))
	_open.append([camera.global_position.distance_to(head), panel])


## His tree's tick, while it is still being ticked; -1 once it stops (a man who is down), so no
## row shows an answer left over from his last tick as if it were this tick's.
func _live_tick_of(guard: Node3D, tick: int) -> int:
	var frame := Engine.get_physics_frames()
	var mark: Array = _ticked.get(guard.get_instance_id(), [-1, frame])
	if int(mark[0]) != tick:
		mark = [tick, frame]
		_ticked[guard.get_instance_id()] = mark
	return tick if frame - int(mark[1]) <= 2 else -1


func _row(node: Object, now: int, depth: int) -> String:
	var said := "—"
	if now >= 0 and int(node.get("last_tick")) == now:
		said = ["SUCCESS", "FAILURE", "RUNNING"][int(node.get("status"))]
	return "%s%s  %s" % ["    ".repeat(depth), node.get("label"), said]


func _colour(node: Object, now: int) -> Color:
	if now < 0 or int(node.get("last_tick")) != now:
		return NOT_REACHED
	return STATUS_COLOURS[int(node.get("status"))]


func _bar(value: float) -> String:
	var filled := int(round(value * 10.0))
	return "suspicion %s%s %.2f" % ["█".repeat(filled), "░".repeat(10 - filled), value]


func _panel_for(guard: Node3D) -> PanelContainer:
	var id := guard.get_instance_id()
	if _panels.has(id):
		return _panels[id]
	var panel := PanelContainer.new()
	var back := StyleBoxFlat.new()
	back.bg_color = PANEL
	back.set_corner_radius_all(4)
	back.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", back)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	panel.add_child(box)
	_screen.add_child(panel)
	_panels[id] = panel
	return panel
