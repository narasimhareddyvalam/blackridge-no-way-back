extends Node3D
## The drive Lily was promised (rework Plan G, task 2; C80, the author's "Playable drive"; GAME_STORY:
## "The opening image of a lonely, rain-dark road is mirrored by a warm, sunlit road with Maya and
## Lily beside him"; the rework spec §6.4, step 15). In the epilogue's own sunlit world: the van
## on the street outside the house, Ethan at the wheel, Maya beside him and Lily between them; the
## player drives it down the street and out of town on the open road (W, S, A, D; B the view),
## while the epilogue's music plays. At the road's end (ROAD_END), or after LIMIT seconds, the
## picture fades and it is `done`: the epilogue goes back to the house.
## The van is driven here, not by the game's van: a short, gentle drive on a straight road, its
## edges holding it (EDGE: its middle 3.2 m at most from the road's, so nothing standing beside the
## street or the road is in its reach); S held at a standstill backs it up, so a player can always
## back off and go round. Built when the drive starts, freed after.

signal finished

const EXTERIOR = preload("res://features/vehicles/freight_van/art/iveco/iveco_exterior.glb")
const CAB = preload("res://features/vehicles/freight_van/art/iveco/iveco_cab.glb")
const ETHAN = preload("res://features/characters/ethan/ethan.glb")
const MAYA = preload("res://features/characters/maya/maya.glb")
const LILY = preload("res://features/characters/lily/lily.glb")
const POLE = preload("res://features/missions/last_run/art/home/home_pole.glb")
const ENGINE = preload("res://features/audio/first_drive/engine.wav")
const GRAVEL = preload("res://features/environments/industrial_loop/polyhaven/textures/"
	+ "leaf_scattered_gravel/leaf_scattered_gravel_diff_2k.jpg")
const GRASS = preload("res://features/environments/industrial_loop/polyhaven/textures/"
	+ "leafy_grass/leafy_grass_diff_1k.jpg")
const LETTERING = preload("res://features/ui/driving_hud/fonts/barlow_condensed_semibold.ttf")
const RoadLife = preload("road/road_life.gd")
const OBJECTIVE := "THE DRIVE LILY WAS PROMISED"
## The van, as the game's van is built (`van_presentation.gd`): its models' place in it, the
## driver's eye, the tyres' radius; where each of them sits (their heads, in the van), Ethan's
## head this far under the eye.
const IVECO_PLACE := Vector3(0.0, 0.16, 0.5)
const EYE := Vector3(-0.45, 1.88, -0.72)
const TYRE := 0.359
const ETHAN_HEAD := Vector3(-0.45, 1.63, -0.62)
const MAYA_HEAD := Vector3(0.58, 1.6, -0.62)
const LILY_HEAD := Vector3(0.06, 1.3, -0.6)
const WHEELS: Array[String] = ["WheelFrontLeft", "WheelFrontRight", "WheelRearLeft",
	"WheelRearRight"]
## The drive: top speed (58 km/h, a family's), how it gathers and loses speed, its steering, how
## far from the road's middle it can go, where the road ends, and the longest it waits.
const TOP_SPEED := 16.0
const ACCEL := 2.6
const BRAKE := 7.0
const COAST := 0.35
const WHEELBASE := 3.5
const STEER_MAX := 0.5
const STEER_RATE := 1.6
const EDGE := 3.2
## Backing up: how fast at most, and how quickly it gathers.
const REVERSE_TOP := 3.0
const REVERSE_ACCEL := 1.8
## It never turns more than this from the road's way (no turning back on a drive out of town).
const TURN_LIMIT := 0.6
const ROAD_END := 650.0
const LIMIT := 150.0
const FADE := 0.8
## The open road past the houses: where it starts (where the street and its sidewalks end), its
## markings, its shoulders; the house's lawn reaches LAWN_TO, the fields go on from there; the power
## line's last pole by the houses, and its wires' height and sag.
const ROAD_FROM := 60.0
const LAWN_TO := 150.0
const LAST_POLE := 50.0
const WIRE_HIGH := 5.85
const WIRE_SAG := 0.8
const DASH := Vector2(3.0, 12.0)
## How far the drive's cameras see: the hills along the horizon (`road/road_life.gd`); the trees
## along the road drawn within TREES_SEEN, fading out over their last 100 m (the haze has most of
## them by then).
const SEEN_TO := 2500.0
const TREES_SEEN := 650.0
const SHOULDER := 1.5

## Driving (until its end), then done.
var driving := false
var done := false
var van: Node3D
## The road's farms, fields, signs, hills and traffic (`road/road_life.gd`; C81).
var life: RoadLife
var road_z := 0.0
var _speed := 0.0
var _steer := 0.0
var _yaw := 0.0
var _time := 0.0
var _fade := -1.0
var _wheels: Array[Node3D] = []
var _chase: Camera3D
var _cockpit: Camera3D
var _ethan: Node3D
var _engine: AudioStreamPlayer
var _layer: CanvasLayer
var _shade: ColorRect
var _hint: Label


## The legs of a seated Rocketbox avatar (Maya, Lily: their models have no seated clip): each thigh
## turned forward about the skeleton's own sideways axis at the hip, its calf back at the knee, after
## the avatar's clip has set the pose.
class Seated extends SkeletonModifier3D:
	var bend := deg_to_rad(84.0)

	func _process_modification_with_delta(_delta: float) -> void:
		var skeleton := get_skeleton()
		for side in ["L", "R"]:
			var thigh := skeleton.find_bone("Bip01 %s Thigh" % side)
			var calf := skeleton.find_bone("Bip01 %s Calf" % side)
			if thigh < 0 or calf < 0:
				continue
			var hip := skeleton.get_bone_global_pose(thigh)
			skeleton.set_bone_global_pose(thigh, Transform3D(Basis(Vector3.BACK, bend)
				* hip.basis, hip.origin))
			var knee := skeleton.get_bone_global_pose(calf)
			skeleton.set_bone_global_pose(calf, Transform3D(Basis(Vector3.BACK, -bend)
				* knee.basis, knee.origin))
		_fold_mixamo(skeleton)

	## A Mixamo rig's legs (Lily's, 2026-12-19): turned about the line from her left hip to her
	## right, which brings each thigh forward whichever way the skeleton itself is turned.
	func _fold_mixamo(skeleton: Skeleton3D) -> void:
		var left := skeleton.find_bone("mixamorig_LeftUpLeg")
		var right := skeleton.find_bone("mixamorig_RightUpLeg")
		if left < 0 or right < 0:
			return
		var across := (skeleton.get_bone_global_pose(right).origin
			- skeleton.get_bone_global_pose(left).origin).normalized()
		for side in ["Left", "Right"]:
			var thigh := skeleton.find_bone("mixamorig_%sUpLeg" % side)
			var calf := skeleton.find_bone("mixamorig_%sLeg" % side)
			if thigh < 0 or calf < 0:
				continue
			var hip := skeleton.get_bone_global_pose(thigh)
			skeleton.set_bone_global_pose(thigh, Transform3D(Basis(across, bend) * hip.basis,
				hip.origin))
			var knee := skeleton.get_bone_global_pose(calf)
			skeleton.set_bone_global_pose(calf, Transform3D(Basis(across, -bend) * knee.basis,
				knee.origin))


## Starts the drive: the road out of town and the van at `start` (on the street, facing along it),
## its cameras (the one behind it current), the hint on `layer`. `trees`: the epilogue's tree kinds.
func begin(start: Transform3D, street_z: float, layer: CanvasLayer, trees: Array,
		parked: Array[Rect2] = []) -> void:
	road_z = street_z
	_layer = layer
	life = RoadLife.new()
	life.name = "Life"
	add_child(life)
	life.parked = parked
	life.build(road_z, ROAD_FROM, ROAD_END)
	_open_road(trees)
	_build_van(start)
	_overlay()
	_engine = AudioStreamPlayer.new()
	_engine.stream = RoadLife.looped(ENGINE)
	_engine.volume_db = -20.0
	add_child(_engine)
	_engine.play()
	driving = true
	set_process(true)


func _ready() -> void:
	set_process(false)


func _process(delta: float) -> void:
	if not driving:
		return
	_time += delta
	if _fade >= 0.0:
		_fade += delta
		_shade.color.a = clampf(_fade / FADE, 0.0, 1.0)
		if _fade >= FADE:
			_finish()
		return
	_drive(delta)
	life.step(delta, van, Vector3(-sin(_yaw), 0.0, -cos(_yaw)) * _speed)
	_follow(delta)
	if Input.is_action_just_pressed("switch_view"):
		_switch_view()
	_hint.modulate.a = clampf(6.0 - _time, 0.0, 1.0)
	if van.position.x >= ROAD_END or _time >= LIMIT:
		_fade = 0.0


func speed() -> float:
	return _speed


func in_cockpit() -> bool:
	return _cockpit != null and _cockpit.current


func _drive(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var braking := Input.get_action_strength("brake")
	var turn := Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")
	if _speed > 0.0 or (_speed == 0.0 and braking == 0.0):
		_speed += (throttle * ACCEL - braking * BRAKE) * delta
		if throttle == 0.0:
			_speed -= COAST * delta
		_speed = clampf(_speed, 0.0, TOP_SPEED)
	else:
		_speed += (throttle * BRAKE - braking * REVERSE_ACCEL) * delta
		if braking == 0.0:
			_speed += COAST * delta
		_speed = clampf(_speed, -REVERSE_TOP, 0.0)
	var reach := STEER_MAX / (1.0 + absf(_speed) * 0.12)
	_steer = move_toward(_steer, turn * reach, STEER_RATE * delta)
	_yaw += _speed / WHEELBASE * tan(_steer) * delta
	_yaw = clampf(_yaw, -PI / 2.0 - TURN_LIMIT, -PI / 2.0 + TURN_LIMIT)
	var ahead := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	if _speed != 0.0 and life.blocks(van.position + ahead * _speed * delta, ahead * signf(_speed)):
		_speed = 0.0
	van.position += ahead * _speed * delta
	var off := van.position.z - road_z
	if absf(off) > EDGE:
		van.position.z = road_z + signf(off) * (EDGE - 0.001)
		_speed *= 1.0 - minf(1.0, 0.8 * delta)
		_yaw = lerp_angle(_yaw, -PI / 2.0, minf(1.0, 3.0 * delta))
	van.rotation.y = _yaw
	for index in range(_wheels.size()):
		_wheels[index].rotation.x -= _speed / TYRE * delta
		if index < 2:
			_wheels[index].rotation.y = _steer
	_engine.pitch_scale = 0.8 + absf(_speed) / TOP_SPEED * 0.9


func _follow(delta: float) -> void:
	var behind := van.global_basis.z
	var want := van.global_position + behind * 7.2 + Vector3.UP * 2.7
	var look := van.global_position - behind * 4.0 + Vector3.UP * 1.1
	var k := 1.0 - exp(-4.0 * delta)
	_chase.global_position = _chase.global_position.lerp(want, k)
	_chase.look_at(look, Vector3.UP)


func _switch_view() -> void:
	if _chase.current:
		_cockpit.make_current()
	else:
		_chase.make_current()
	_ethan.visible = _chase.current


func _finish() -> void:
	driving = false
	done = true
	set_process(false)
	_engine.stop()
	finished.emit()


## The game's van with its cab, its wheels, and the three of them in it; the two cameras.
func _build_van(start: Transform3D) -> void:
	van = Node3D.new()
	van.name = "DriveVan"
	add_child(van)
	van.global_transform = start
	_yaw = start.basis.get_euler().y
	var body := Node3D.new()
	body.position = Vector3.DOWN * IVECO_PLACE.y
	van.add_child(body)
	var outside := EXTERIOR.instantiate() as Node3D
	outside.position = IVECO_PLACE
	body.add_child(outside)
	var inside := CAB.instantiate() as Node3D
	inside.position = IVECO_PLACE
	body.add_child(inside)
	for name in WHEELS:
		_wheels.append(outside.get_node(name) as Node3D)
	_ethan = _seat(body, ETHAN.instantiate() as Node3D, "mixamorig_Head", ETHAN_HEAD, "Sit", false)
	_seat(body, MAYA.instantiate() as Node3D, "Bip01 Head", MAYA_HEAD, "Idle", true)
	_seat(body, LILY.instantiate() as Node3D, "mixamorig_Head", LILY_HEAD, "Idle", true)
	_chase = Camera3D.new()
	_chase.fov = 62.0
	_chase.far = SEEN_TO
	_chase.doppler_tracking = Camera3D.DOPPLER_TRACKING_IDLE_STEP
	add_child(_chase)
	_chase.global_position = van.global_position + van.global_basis.z * 7.2 + Vector3.UP * 2.7
	_chase.look_at(van.global_position - van.global_basis.z * 4.0 + Vector3.UP, Vector3.UP)
	_chase.make_current()
	_cockpit = Camera3D.new()
	_cockpit.fov = 70.0
	_cockpit.near = 0.05
	_cockpit.far = SEEN_TO
	_cockpit.doppler_tracking = Camera3D.DOPPLER_TRACKING_IDLE_STEP
	body.add_child(_cockpit)
	_cockpit.position = EYE


## One of them in a seat: facing the van's way, their head at `head` (in the van), playing `clip`;
## Maya and Lily with their legs seated (`Seated`).
func _seat(body: Node3D, person: Node3D, head_bone: String, head: Vector3, clip: String,
		legs: bool) -> Node3D:
	body.add_child(person)
	person.rotation.y = PI
	var player := person.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	player.play(clip)
	player.advance(0.0)
	var skeleton := person.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	if legs:
		skeleton.add_child(Seated.new())
	var bone := skeleton.find_bone(head_bone)
	var at := (skeleton.global_transform * skeleton.get_bone_global_pose(bone)).origin
	person.global_position += body.global_transform * head - at
	return person


## The road on past the houses to ROAD_END and beyond: its asphalt, a dashed yellow middle line and
## white edges, gravel shoulders, the fields beside it, a wire fence along them, the power line
## going on, and stands of trees.
func _open_road(trees: Array) -> void:
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.3, 0.3, 0.31)
	asphalt.roughness = 0.85
	var length := ROAD_END + 40.0 - ROAD_FROM
	var middle_x := ROAD_FROM + length / 2.0
	_slab(Vector3(middle_x, 0.01, road_z), Vector3(length, 0.06, 7.5), asphalt)
	var grass := StandardMaterial3D.new()
	grass.albedo_texture = GRASS
	grass.uv1_triplanar = true
	grass.uv1_scale = Vector3(0.25, 0.25, 0.25)
	grass.albedo_color = Color(0.62, 0.78, 0.5)
	grass.roughness = 0.95
	_slab(Vector3(LAWN_TO + 280.0, -0.05, road_z), Vector3(560.0, 0.1, 400.0), grass)
	var gravel := StandardMaterial3D.new()
	gravel.albedo_texture = GRAVEL
	gravel.uv1_triplanar = true
	gravel.uv1_scale = Vector3(0.4, 0.4, 0.4)
	gravel.roughness = 1.0
	for side: float in [-1.0, 1.0]:
		_slab(Vector3(middle_x, 0.005, road_z + side * (3.75 + SHOULDER / 2.0)),
			Vector3(length, 0.03, SHOULDER), gravel)
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.86, 0.86, 0.82)
	var yellow := StandardMaterial3D.new()
	yellow.albedo_color = Color(0.85, 0.66, 0.16)
	for side: float in [-1.0, 1.0]:
		_slab(Vector3(middle_x, 0.042, road_z + side * 3.55), Vector3(length, 0.004, 0.12), white)
	var x := ROAD_FROM + 2.0
	while x < ROAD_FROM + length:
		_slab(Vector3(x + DASH.x / 2.0, 0.042, road_z), Vector3(DASH.x, 0.004, 0.12), yellow)
		x += DASH.y
	_fence_wire()
	_poles()
	_stands(trees)


func _fence_wire() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.3, 0.24)
	wood.roughness = 0.95
	var post := CylinderMesh.new()
	post.top_radius = 0.05
	post.bottom_radius = 0.06
	post.height = 1.3
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = post
	var spots: Array[Vector3] = []
	var gates := life.gates()
	for side: float in [-1.0, 1.0]:
		var x := ROAD_FROM + 10.0
		while x < ROAD_END + 30.0:
			if not _in_gate(x, gates[side]):
				spots.append(Vector3(x, 0.65, road_z + side * 11.0))
			x += 3.0
	many.instance_count = spots.size()
	for index in range(spots.size()):
		many.set_instance_transform(index, Transform3D(Basis.IDENTITY, spots[index]))
	var posts := MultiMeshInstance3D.new()
	posts.multimesh = many
	posts.material_override = wood
	add_child(posts)
	var wire := StandardMaterial3D.new()
	wire.albedo_color = Color(0.25, 0.25, 0.25)
	for side: float in [-1.0, 1.0]:
		var runs: Array[Vector2] = []
		var start := ROAD_FROM + 10.0
		for gap: Vector2 in gates[side]:
			runs.append(Vector2(start, gap.x))
			start = gap.y
		runs.append(Vector2(start, ROAD_END + 30.0))
		for run: Vector2 in runs:
			for height: float in [0.5, 0.85, 1.2]:
				_slab(Vector3((run.x + run.y) / 2.0, height, road_z + side * 11.0),
					Vector3(run.y - run.x, 0.008, 0.008), wire)


static func _in_gate(x: float, gaps: Array) -> bool:
	for gap: Vector2 in gaps:
		if x > gap.x - 0.3 and x < gap.y + 0.3:
			return true
	return false


## The power line going on from the houses' last pole, its three wires slung between the poles.
func _poles() -> void:
	var wire := StandardMaterial3D.new()
	wire.albedo_color = Color(0.08, 0.08, 0.09)
	wire.roughness = 0.6
	var line_z := road_z - 4.65
	var previous := LAST_POLE
	var x := LAST_POLE + 44.0
	while x < ROAD_END + 40.0:
		var pole := POLE.instantiate() as Node3D
		add_child(pole)
		pole.position = Vector3(x, 0.0, line_z)
		pole.rotation.y = PI / 2.0
		for across: float in [-0.55, 0.0, 0.55]:
			_wire(Vector3(previous, WIRE_HIGH, line_z + across), Vector3(x, WIRE_HIGH,
				line_z + across), wire)
		previous = x
		x += 44.0


func _wire(from: Vector3, to: Vector3, wire: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous := from
	for step in range(1, 25):
		var k := step / 24.0
		var at := from.lerp(to, k) + Vector3.DOWN * WIRE_SAG * 4.0 * k * (1.0 - k)
		for side: Vector3 in [Vector3.UP * 0.015, Vector3(0.0, 0.0, 0.015)]:
			for vertex in [previous - side, at - side, at + side, previous - side, at + side,
					previous + side]:
				tool.add_vertex(vertex)
		previous = at
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	mesh.material_override = wire
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


## Stands of trees along the open road, both sides, never nearer than 14 m (past its fences),
## thicker near the houses, seeded so the road is the same each time; the epilogue's own kinds,
## their far versions past 40 m; none on the farms or the fields.
func _stands(trees: Array) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 6150
	var x := ROAD_FROM + 12.0
	while x < ROAD_END + 120.0:
		for side: float in [-1.0, 1.0]:
			var thin := 0.1 if x < LAWN_TO + 60.0 else 0.35
			if random.randf() < thin:
				continue
			var off := random.randf_range(14.0, 70.0)
			var spot := Vector2(x, road_z + side * off)
			var kind := random.randi() % trees.size()
			var jitter := random.randf_range(-6.0, 6.0)
			var turn := random.randf() * TAU
			if _kept_clear(Vector2(spot.x + jitter, spot.y)):
				continue
			var tree := (trees[kind] as PackedScene).instantiate()
			add_child(tree)
			_keep_one(tree as Node3D, off > 40.0)
			(tree as Node3D).position = Vector3(x + jitter, 0.0, road_z + side * off)
			(tree as Node3D).rotation.y = turn
		x += random.randf_range(9.0, 18.0)
	_far_stands(trees)


## Tree lines across the valley beyond the stands, between the fields and farms, their far
## versions in clumps of a few, seeded as the stands are.
func _far_stands(trees: Array) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7341
	var x := 0.0
	while x < ROAD_END + 700.0:
		for side: float in [-1.0, 1.0]:
			var off := random.randf_range(110.0, 520.0)
			for clump in range(random.randi_range(3, 6)):
				var spot := Vector2(x + random.randf_range(-14.0, 14.0), road_z + side * (off
					+ random.randf_range(-10.0, 10.0)))
				var kind := random.randi() % trees.size()
				var turn := random.randf() * TAU
				if _kept_clear(spot):
					continue
				var tree := (trees[kind] as PackedScene).instantiate() as Node3D
				add_child(tree)
				_keep_one(tree, true)
				tree.position = Vector3(spot.x, 0.0, spot.y)
				tree.rotation.y = turn
		x += random.randf_range(45.0, 90.0)


## Whether a tree at `spot` (x, z) would stand on a farm or a field (`road/road_life.gd`).
func _kept_clear(spot: Vector2) -> bool:
	for area: Rect2 in life.kept_clear():
		if area.has_point(spot):
			return true
	return false


## A tree file holds a far stand-in and, for some kinds, several trees side by side: one tree kept,
## near or far, drawn within TREES_SEEN.
static func _keep_one(tree: Node3D, far: bool) -> void:
	for part: GeometryInstance3D in tree.find_children("*", "GeometryInstance3D", true, false):
		part.visibility_range_end = TREES_SEEN
		part.visibility_range_end_margin = 100.0
		part.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	var kept := false
	for mesh: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
		var is_far := String(mesh.name).ends_with("Far")
		var keep := not kept and is_far == far
		mesh.visible = keep
		if keep:
			kept = true
			mesh.position = Vector3(0.0, mesh.position.y, 0.0)
	if not kept:
		for mesh: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
			if not kept and not String(mesh.name).ends_with("Far"):
				mesh.visible = true
				mesh.position = Vector3(0.0, mesh.position.y, 0.0)
				kept = true


func _slab(at: Vector3, size: Vector3, surface: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var slab := MeshInstance3D.new()
	slab.mesh = mesh
	slab.material_override = surface
	add_child(slab)
	slab.position = at


## The task and its keys on screen for the drive's first seconds; the shade it fades out under.
func _overlay() -> void:
	_hint = Label.new()
	_hint.text = OBJECTIVE
	_hint.add_theme_font_override("font", LETTERING)
	_hint.add_theme_font_size_override("font_size", 24)
	_hint.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.92))
	_hint.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.7))
	_hint.add_theme_constant_override("outline_size", 6)
	_hint.position = Vector2(48.0, 40.0)
	_layer.add_child(_hint)
	_shade = ColorRect.new()
	_shade.color = Color(0.0, 0.0, 0.0, 0.0)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_shade)


func _exit_tree() -> void:
	if is_instance_valid(_hint):
		_hint.queue_free()
	if is_instance_valid(_shade):
		_shade.queue_free()
