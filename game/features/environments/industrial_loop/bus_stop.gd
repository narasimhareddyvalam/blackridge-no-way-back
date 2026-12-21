extends Node3D

const Build = preload("res://shared/components/mesh_builder.gd")
const GhatRoad = preload("ghat_road.gd")
const BIN := "res://features/environments/depot_yard/polyhaven/models/metal_trash_can/" \
	+ "metal_trash_can.gltf"
const LENGTH := 3.0
## The shelter stands SHELTER_AHEAD road samples (10 m) past the crossing, the way the van comes
## down, so its camera faces the oncoming van (C79; the author's choice on seeing the footage, its
## camera having stood behind the van, whose body hid the hit). Its first place, FIRST_BACK samples
## before the crossing, stays a clearing in the forest, so the forest's draws, and the trees, the
## man's fall and the van's sight resting on them, are as they were; the new place is cleared after
## the draw (`cleared_after`).
const SHELTER_AHEAD := 5
const FIRST_BACK := 5
const SHELTER := Vector3(3.2, 2.35, 1.6)
const SETBACK := 1.3
## The shelter's solar camera (spec §9.4; its footage of the hit is Mission 3's video): on an arm
## off the roof's road-side corner, its red LED blinking while it records (CAMERA_BLINK on, then
## the same off), glowing but lighting nothing, so the crossing stays a dark stretch; the
## crossing's cleanup puts it out (`camera_light`).
const CAMERA_AT := Vector3(1.7, 2.6, 1.12)
const CAMERA_BLINK := 0.8
## Its footage is seen from this far ahead of its head, clear of its own housing.
const LENS_AHEAD := 0.2
## The close-up of it in the cleanup (from, then to), each from its place: ahead of its head
## (level), out toward the road, and down; in front of its head, a slow push in.
const CLOSE_UP: Array[Vector3] = [Vector3(0.6, 0.8, 0.2), Vector3(0.5, 0.7, 0.18)]
const GLASS_HEIGHT := 1.75
const KERB_OUT := 0.35
const PATH_WIDTH := 1.3
const PATH_LENGTH := 26.0
const PATH_STEP := 1.0
## The pull-off at the shelter's first place (rework Plan G, task 5): gravel from the asphalt's edge
## PULL_OFF_IN out to PULL_OFF_OUT, PULL_OFF_REACH road samples either way along it (inside the
## place's clearing, so no tree stands on it and the forest's draws are as they were).
const PULL_OFF_IN := 0.05
const PULL_OFF_OUT := 4.0
const PULL_OFF_REACH := 2
const TIMETABLE := "BLACKRIDGE TRANSIT\nROUTE 4  HILL ROAD - TOWN\n\nWEEKDAYS\n" \
	+ "5:40  6:40  7:40  8:40\n12:10  3:10  5:10\n7:10  9:10  11:40"

var index: int = -1
var centre := Vector3.ZERO
var forward := Vector3.FORWARD
var right := Vector3.RIGHT
var half_width: float = 0.0
var kerb := Vector3.ZERO
var clearings: Array[Rect2] = []
## Ground the forest clears after its draw: the shelter's place.
var cleared_after: Array[Rect2] = []

var _steel := StandardMaterial3D.new()
var _camera: Node3D
var _head: Node3D
var _led: MeshInstance3D
var _camera_on := true
var _blink := 0.0
var _glass := StandardMaterial3D.new()
## The shelter's glass, and every other part of it (frame, roof, rails, bench, timetable, bin, slab
## and camera), for what is seen through it.
var _panes: Array[MeshInstance3D] = []
var _solid: Array[MeshInstance3D] = []


func build(road: RefCounted, terrain: Node3D, near: Vector2, concrete: Material,
		gravel: Material) -> void:
	var points: PackedVector3Array = road.points
	index = _nearest(points, near)
	var frame := _frame(points, index)
	centre = points[index]
	forward = frame[0]
	right = frame[1]
	half_width = road.half_widths[index]
	kerb = centre + right * (half_width + KERB_OUT)
	_materials()
	_shelter(road, terrain, concrete)
	_aim_camera()
	_path(terrain, gravel)
	_pull_off(road, terrain, gravel)


func paint(asphalt: ShaderMaterial) -> void:
	asphalt.set_shader_parameter("crossing_centre", Vector2(centre.x, centre.z))
	asphalt.set_shader_parameter("crossing_along", Vector2(forward.x, forward.z))
	asphalt.set_shader_parameter("crossing_size", Vector2(LENGTH, half_width * 2.0))


func _materials() -> void:
	_steel.albedo_color = Color("70777b")
	_steel.metallic = 0.65
	_steel.roughness = 0.5
	_glass.albedo_color = Color(0.55, 0.63, 0.64, 0.16)
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass.roughness = 0.06
	_glass.cull_mode = BaseMaterial3D.CULL_DISABLED


func _shelter(road: RefCounted, terrain: Node3D, concrete: Material) -> void:
	var points: PackedVector3Array = road.points
	var at_index := posmod(index + SHELTER_AHEAD, points.size())
	var frame := _frame(points, at_index)
	var at := _shelter_place(road, at_index)
	at.y = terrain.height_at(at.x, at.z)
	var shelter := Node3D.new()
	shelter.name = "Shelter"
	shelter.transform = Transform3D(Basis(-frame[0], Vector3.UP, -frame[1]), at)
	add_child(shelter)
	var length := SHELTER.x
	var depth := SHELTER.z
	var height := SHELTER.y
	Build.box(shelter, Vector3(0, 0.0, 0.35), Vector3(length + 0.6, 0.14, depth + 0.9), concrete,
		true)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			Build.box(shelter, Vector3(x * (length * 0.5 - 0.05), height * 0.5,
				z * (depth * 0.5 - 0.05)), Vector3(0.07, height, 0.07), _steel, true)
	var roof := Build.box(shelter, Vector3(0, height + 0.05, 0.05),
		Vector3(length + 0.3, 0.06, depth + 0.4), Build.material(Color("2b3033"), 0.45), true)
	roof.rotation.x = -0.05
	var glass_y := 0.25 + GLASS_HEIGHT * 0.5
	Build.box(shelter, Vector3(0, glass_y, -depth * 0.5 + 0.03),
		Vector3(length - 0.12, GLASS_HEIGHT, 0.012), _glass, true)
	for x: float in [-1.0, 1.0]:
		Build.box(shelter, Vector3(x * (length * 0.5 - 0.03), glass_y, -0.1),
			Vector3(0.012, GLASS_HEIGHT, depth - 0.35), _glass)
	Build.box(shelter, Vector3(0, 0.22, -depth * 0.5 + 0.03), Vector3(length - 0.1, 0.05, 0.05),
		_steel)
	Build.box(shelter, Vector3(0, 0.25 + GLASS_HEIGHT, -depth * 0.5 + 0.03),
		Vector3(length - 0.1, 0.05, 0.05), _steel)
	_bench(shelter, length, depth)
	_timetable(shelter, length)
	var bin := (load(BIN) as PackedScene).instantiate() as Node3D
	bin.position = Vector3(length * 0.5 + 0.45, 0.07, depth * 0.5 + 0.1)
	shelter.add_child(bin)
	_build_camera(shelter)
	for part: MeshInstance3D in shelter.find_children("*", "MeshInstance3D", true, false):
		if part.material_override == _glass:
			_panes.append(part)
		else:
			_solid.append(part)
	var first := _shelter_place(road, posmod(index - FIRST_BACK, points.size()))
	clearings.append(_rect_around(first, 5.0))
	cleared_after.append(_rect_around(at, 5.0))


## Where a shelter stands beside the road at the sample `at_index`: back from its verge, on the
## right.
func _shelter_place(road: RefCounted, at_index: int) -> Vector3:
	var points: PackedVector3Array = road.points
	var reach: float = road.half_widths[at_index] + GhatRoad.VERGE + SETBACK + SHELTER.z * 0.5
	return points[at_index] + _frame(points, at_index)[1] * reach


func _build_camera(shelter: Node3D) -> void:
	_camera = Node3D.new()
	_camera.name = "SolarCamera"
	_camera.position = CAMERA_AT
	shelter.add_child(_camera)
	var housing := Build.material(Color("3a3f44"), 0.5)
	Build.box(_camera, Vector3(0.0, -0.12, -0.18), Vector3(0.04, 0.04, 0.4), _steel)
	_head = Node3D.new()
	_head.name = "Head"
	_camera.add_child(_head)
	Build.box(_head, Vector3.ZERO, Vector3(0.12, 0.11, 0.22), housing)
	Build.box(_head, Vector3(0.0, 0.0, 0.12), Vector3(0.07, 0.07, 0.03), Build.material(
		Color("0d0f11"), 0.2))
	var panel := Build.box(_head, Vector3(0.0, 0.16, -0.12), Vector3(0.36, 0.015, 0.26),
		Build.material(Color("16233a"), 0.25))
	panel.rotation.x = -0.45
	_led = Build.box(_head, Vector3(0.04, 0.045, 0.111), Vector3(0.012, 0.012, 0.006),
		Build.luminous(Color(1.0, 0.08, 0.05), 4.0))


## The camera's head turned on its arm to the crossing it watches (its lens is the head's +Z).
func _aim_camera() -> void:
	_head.global_basis = Basis.looking_at(_head.global_position - centre, Vector3.UP)


## The camera recording (its light blinking) or put out.
func camera_light(on: bool) -> void:
	_camera_on = on
	_blink = 0.0
	_show_led(on)


func camera_lit() -> bool:
	return _camera_on


## Whether the line from `from` to `to` passes the shelter's glass.
func through_glass(from: Vector3, to: Vector3) -> bool:
	return _crosses(_panes, from, to)


## Whether the line from `from` to `to` misses every part of the shelter but its glass.
func clear_of_shelter(from: Vector3, to: Vector3) -> bool:
	return not _crosses(_solid, from, to)


static func _crosses(parts: Array[MeshInstance3D], from: Vector3, to: Vector3) -> bool:
	for part in parts:
		var inverse := part.global_transform.affine_inverse()
		if part.get_aabb().intersects_segment(inverse * from, inverse * to) != null:
			return true
	return false


func camera_point() -> Vector3:
	return _camera.global_position if _camera != null else Vector3.INF


## The camera's own view, for its footage (Mission 1's replay): from just ahead of its lens,
## looking out of it.
func camera_view() -> Transform3D:
	var out := _head.global_basis.z
	return Transform3D(Basis.looking_at(out, Vector3.UP), _head.global_position + out * LENS_AHEAD)


## The cleanup's close-up of the camera (CLOSE_UP), each view looking at its lens.
func camera_close_up() -> Array[Transform3D]:
	var lens := _camera.global_position
	var facing := Vector3(_head.global_basis.z.x, 0.0, _head.global_basis.z.z).normalized()
	var views: Array[Transform3D] = []
	for step in CLOSE_UP:
		var at := lens + facing * step.x - right * step.y + Vector3.DOWN * step.z
		views.append(Transform3D(Basis.looking_at(lens - at, Vector3.UP), at))
	return views


func _show_led(on: bool) -> void:
	if _led != null:
		_led.visible = on


func _process(delta: float) -> void:
	if not _camera_on or _led == null:
		return
	_blink += delta
	if _blink >= CAMERA_BLINK * 2.0:
		_blink = 0.0
	_show_led(_blink < CAMERA_BLINK)


func _bench(shelter: Node3D, length: float, depth: float) -> void:
	var wood := Build.material(Color("5a3f2a"), 0.72)
	for slat in range(3):
		Build.box(shelter, Vector3(0, 0.46, -depth * 0.5 + 0.22 + slat * 0.11),
			Vector3(length - 0.7, 0.035, 0.09), wood)
	for x: float in [-1.0, 1.0]:
		Build.box(shelter, Vector3(x * (length * 0.5 - 0.65), 0.23, -depth * 0.5 + 0.33),
			Vector3(0.05, 0.44, 0.3), _steel)


func _timetable(shelter: Node3D, length: float) -> void:
	var x := -length * 0.5 + 0.06
	Build.box(shelter, Vector3(x, 1.4, -0.25), Vector3(0.03, 0.78, 0.56),
		Build.material(Color("d9d6cc"), 0.6))
	var words := Build.text(shelter, TIMETABLE, Vector3(x + 0.02, 1.4, -0.25), 22,
		Color("1d2a3a"))
	words.pixel_size = 0.0016
	words.rotation.y = PI * 0.5


func _path(terrain: Node3D, gravel: Material) -> void:
	var start := centre - right * (half_width + GhatRoad.VERGE)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := int(PATH_LENGTH / PATH_STEP)
	var previous_left := Vector3.ZERO
	var previous_right := Vector3.ZERO
	for step in range(steps + 1):
		var along := step * PATH_STEP
		var sway := sin(along * 0.23) * 0.9 * clampf(along / 6.0, 0.0, 1.0)
		var middle := start - right * along + forward * sway
		var side := forward * PATH_WIDTH * 0.5
		var left_edge := middle - side
		var right_edge := middle + side
		left_edge.y = terrain.height_at(left_edge.x, left_edge.z) + 0.03
		right_edge.y = terrain.height_at(right_edge.x, right_edge.z) + 0.03
		if step > 0:
			for vertex in [previous_left, right_edge, previous_right, previous_left, left_edge,
					right_edge]:
				tool.set_normal(Vector3.UP)
				tool.set_uv(Vector2(vertex.x, vertex.z))
				tool.add_vertex(vertex)
		previous_left = left_edge
		previous_right = right_edge
		if step % 2 == 0 or step == steps:
			clearings.append(_rect_around(middle, 1.6))
	tool.generate_tangents()
	var path := MeshInstance3D.new()
	path.name = "Footpath"
	path.mesh = tool.commit()
	path.material_override = gravel
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(path)


## A gravel pull-off where the shelter first stood, before it moved past the crossing (C79): the
## road's right side widened with gravel laid on the ground, following the road's curve, where a
## car can stop off the road.
func _pull_off(road: RefCounted, terrain: Node3D, gravel: Material) -> void:
	var points: PackedVector3Array = road.points
	var count := points.size()
	var first := index - FIRST_BACK
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := int(ceil(PULL_OFF_OUT - PULL_OFF_IN))
	var previous: Array[Vector3] = []
	for step in range(-PULL_OFF_REACH * 2, PULL_OFF_REACH * 2 + 1):
		var t := step * 0.5
		var k := t - floorf(t)
		var a := posmod(first + floori(t), count)
		var b := posmod(first + floori(t) + 1, count)
		var middle: Vector3 = points[a].lerp(points[b], k)
		var side: Vector3 = (_frame(points, a)[1] as Vector3).lerp(_frame(points, b)[1],
			k).normalized()
		var half: float = lerpf(road.half_widths[a], road.half_widths[b], k)
		var row: Array[Vector3] = []
		for column in range(across + 1):
			var out := half + lerpf(PULL_OFF_IN, PULL_OFF_OUT, float(column) / across)
			var point: Vector3 = middle + side * out
			point.y = terrain.height_at(point.x, point.z) + 0.03
			row.append(point)
		if not previous.is_empty():
			for column in range(across):
				for vertex: Vector3 in [previous[column], row[column + 1], previous[column + 1],
						previous[column], row[column], row[column + 1]]:
					tool.set_normal(Vector3.UP)
					tool.set_uv(Vector2(vertex.x, vertex.z))
					tool.add_vertex(vertex)
		previous = row
	tool.generate_tangents()
	var pull_off := MeshInstance3D.new()
	pull_off.name = "PullOff"
	pull_off.mesh = tool.commit()
	pull_off.material_override = gravel
	pull_off.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pull_off)


func _rect_around(at: Vector3, reach: float) -> Rect2:
	return Rect2(at.x - reach, at.z - reach, reach * 2.0, reach * 2.0)


func _frame(points: PackedVector3Array, at: int) -> Array[Vector3]:
	var count := points.size()
	var ahead := points[(at + 1) % count] - points[posmod(at - 1, count)]
	var along := Vector3(ahead.x, 0.0, ahead.z).normalized()
	return [along, along.cross(Vector3.UP)]


func _nearest(points: PackedVector3Array, near: Vector2) -> int:
	var best := 0
	for at in range(points.size()):
		if Vector2(points[at].x, points[at].z).distance_squared_to(near) \
				< Vector2(points[best].x, points[best].z).distance_squared_to(near):
			best = at
	return best
