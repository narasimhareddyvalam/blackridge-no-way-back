extends Node3D
## The guards' debug view (Assignment 9, CHANGE-BRIEF.md §4.1, R16 and R17): F3 (`ai_debug`) shows
## and hides it; it starts hidden. Over each guard it shows, drawn through walls:
## - his name and branch;
## - his suspicion meter as a bar;
## - his tree's top branches, and the children of the one he is in, each coloured by what it
##   answered on this tick: green SUCCESS, red FAILURE, yellow RUNNING, grey not reached;
## - his sight cone on the ground, red while he sees Ethan;
## - a marker where he last saw or heard Ethan, or where he is going to look.
## It only reads the guards (their `tree`, `board`, `meter`, `state` and points) and writes
## nothing they read, so the game decides the same with it on or off. Hidden, it does no work.

const STATUS_COLOURS := [Color(0.35, 0.95, 0.45), Color(1.0, 0.35, 0.3), Color(1.0, 0.85, 0.25)]
const NOT_REACHED := Color(0.6, 0.6, 0.6)
const ROW := 0.16
const ABOVE := 2.15
const ARC := 16

## Returns the guards to draw (the app's: the escape's and the hangar's, when they exist).
var guards_source: Callable
var shown := false
var _lines: MeshInstance3D
var _mesh := ImmediateMesh.new()
var _labels: Dictionary = {}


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
	_show(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ai_debug") and not event.is_echo():
		_show(not shown)
		get_viewport().set_input_as_handled()


func _show(on: bool) -> void:
	shown = on
	visible = on
	set_process(on)
	if not on:
		_mesh.clear_surfaces()
		for rows: Array in _labels.values():
			for label: Label3D in rows:
				label.visible = false


func _process(_delta: float) -> void:
	_mesh.clear_surfaces()
	var guards: Array = guards_source.call() if guards_source.is_valid() else []
	var drawn := {}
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
	for id: int in _labels.keys():
		if not drawn.has(id):
			for label: Label3D in _labels[id]:
				label.visible = false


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


## The text over his head: name and branch, the meter, then the tree's rows.
func _write_rows(guard: Node3D) -> void:
	var tree: Object = guard.get("tree")
	var board: Dictionary = guard.get("board")
	var now := int(board.get("tick", 0))
	var meter_value := float((guard.get("meter") as Object).get("value"))
	var rows: Array = [[("%s: %s" % [guard.name, guard.get("state")]).to_upper(), Color.WHITE],
		[_bar(meter_value), Color.WHITE.lerp(Color(1.0, 0.25, 0.2), meter_value)]]
	var children: Array = tree.get("children")
	var winner := int(tree.get("winner"))
	for index in range(children.size()):
		var branch: Object = children[index]
		rows.append([_row(branch, now, 0), _colour(branch, now)])
		if index == winner:
			for child: Object in branch.get("children"):
				rows.append([_row(child, now, 1), _colour(child, now)])
	var labels := _labels_for(guard, rows.size())
	for index in range(labels.size()):
		var label := labels[index] as Label3D
		label.visible = index < rows.size()
		if label.visible:
			label.text = String(rows[index][0])
			label.modulate = rows[index][1]
			label.global_position = guard.global_position + Vector3.UP * (ABOVE + ROW
				* (rows.size() - 1 - index))


func _row(node: Object, now: int, depth: int) -> String:
	var said := "—"
	if int(node.get("last_tick")) == now:
		said = ["SUCCESS", "FAILURE", "RUNNING"][int(node.get("status"))]
	return "%s%s  %s" % ["    ".repeat(depth), node.get("label"), said]


func _colour(node: Object, now: int) -> Color:
	if int(node.get("last_tick")) != now:
		return NOT_REACHED
	return STATUS_COLOURS[int(node.get("status"))]


func _bar(value: float) -> String:
	var filled := int(round(value * 10.0))
	return "suspicion %s%s %.2f" % ["█".repeat(filled), "░".repeat(10 - filled), value]


func _labels_for(guard: Node3D, count: int) -> Array:
	var id := guard.get_instance_id()
	var rows: Array = _labels.get(id, [])
	while rows.size() < count:
		var label := Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.fixed_size = true
		label.pixel_size = 0.0009
		label.font_size = 22
		label.outline_size = 6
		label.render_priority = 11
		label.outline_render_priority = 10
		add_child(label)
		rows.append(label)
	_labels[id] = rows
	return rows
