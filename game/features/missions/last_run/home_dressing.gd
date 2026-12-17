extends Node3D
## The ending's home and its street made real (C80, the author: "make it more realistic add lot of
## realistic props around the house like trees, drive way, car fill it with props"): built into the
## epilogue's sunlit world as its "Dressing", each prop named by its kind and a number (Tree3,
## Mailbox1, ...). A street on the outskirts in the Pacific Northwest, lived in:
## - sidewalks with grass strips, the drive's expansion joints, neighbours' drives;
## - Maya's car at the kerb, a neighbour's SUV in their drive, a car parked across the street;
## - a mailbox, the bins by the house, cedar fences between the yards;
## - a planted bed along the front, pots and a planter by the porch, a chair, Lily's scooter;
## - two neighbours' houses, wooden power poles with their wires, a hydrant, street trees and a
##   tree line across the street.
## Nothing stands in the van's way down the drive and along the street, nor the watcher's sedan's
## (`epilogue.gd`'s _drive and _watch). Models: Poly Haven (CC0) and Sketchfab (CC BY 4.0) in
## art/home/, credited in its ATTRIBUTION.md and the game's credits.

const ART := "res://features/missions/last_run/art/home/"
const LawnGrass = preload("lawn_grass.gd")
const SEDAN = preload("res://features/environments/industrial_loop/art/town/sedan.glb")
const SUV = preload("res://features/environments/harbour_flats/art/suburban/suburban.glb")
const PLANKS = preload("res://features/environments/industrial_loop/polyhaven/textures/"
	+ "weathered_plank_siding/weathered_plank_siding_diff_2k.jpg")
## The sidewalks: how far from the kerb they start, and how wide; their top.
const STRIP := 1.85
const WALK := 1.5
const WALK_TOP := 0.06
## The cedar fences: height, post spacing, board width.
const FENCE_HIGH := 1.8
const POST_EVERY := 2.4
const BOARD := 0.14
## The power line: the poles along the far grass strip, their wires' height and sag.
const WIRE_HIGH := 5.85
const WIRE_SAG := 0.8
const WIRE_ACROSS: Array[float] = [-0.55, 0.0, 0.55]

var _concrete: Material
var _make_tree: Callable
var _counts := {}


## Builds the street round the house. `layout`: the epilogue's street ("street_z",
## "street_wide"), drive ("drive_x"), porch ("porch"), concrete ("concrete"), its trees by name
## ("trees": cedar, alder, fir, hemlock) and its tree maker ("tree", a Callable taking a scene).
func build(layout: Dictionary) -> void:
	_concrete = layout["concrete"]
	_make_tree = layout["tree"]
	var street_z: float = layout["street_z"]
	var kerb_near: float = street_z + float(layout["street_wide"]) / 2.0
	var kerb_far: float = street_z - float(layout["street_wide"]) / 2.0
	var trees: Dictionary = layout["trees"]
	_sidewalks(kerb_near, kerb_far)
	_drives(float(layout["drive_x"]), kerb_near, kerb_far)
	_cars(kerb_near, kerb_far)
	_yard(layout["porch"])
	_model("Hydrant", "home_hydrant", Vector3(12.0, 0.0, kerb_near + 0.9), 0.0)
	_fences()
	_neighbours()
	_power_line(kerb_far)
	_trees(trees, kerb_near, kerb_far)
	_lawns(kerb_near, kerb_far)


func _sidewalks(kerb_near: float, kerb_far: float) -> void:
	var near_middle := kerb_near + STRIP + WALK / 2.0
	var far_middle := kerb_far - STRIP - WALK / 2.0
	for middle: float in [near_middle, far_middle]:
		_slab("Sidewalk", Vector3(-45.0, WALK_TOP / 2.0, middle), Vector3(210.0, WALK_TOP, WALK),
			_concrete)


## The family's drive scored with expansion joints every 3 m (a concrete drive's), and the
## neighbours' drives.
func _drives(drive_x: float, kerb_near: float, kerb_far: float) -> void:
	var joints := Node3D.new()
	joints.name = _next("Drive")
	add_child(joints)
	var joint := StandardMaterial3D.new()
	joint.albedo_color = Color(0.32, 0.31, 0.29)
	joint.roughness = 0.95
	for spot: Array in [[Vector3(drive_x + 0.1, 0.07, -8.3), Vector2(1.1, 1.5), 0.55],
			[Vector3(drive_x - 0.3, 0.07, -6.9), Vector2(0.6, 0.8), 0.35]]:
		joints.add_child(_stain(spot[0], spot[1], spot[2]))
	var z := -1.0 - 3.0
	while z > kerb_near + 0.5:
		var line := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(3.7, 0.004, 0.025)
		line.mesh = mesh
		line.material_override = joint
		joints.add_child(line)
		line.position = Vector3(drive_x, 0.072, z)
		z -= 3.0
	for spot: Array in [[-24.5, kerb_near, -1.0], [23.5, kerb_near, -2.0]]:
		var from: float = spot[2]
		var to: float = spot[1]
		_slab("Drive", Vector3(spot[0], 0.035, (from + to) / 2.0), Vector3(3.6, 0.07, from - to),
			_concrete)


## An oil stain on the drive where the van stood (it shows in the empty driveway's shot): a soft
## dark blot laid on the concrete from above.
func _stain(at: Vector3, size: Vector2, darkness: float) -> Decal:
	var blot := GradientTexture2D.new()
	blot.width = 128
	blot.height = 128
	blot.fill = GradientTexture2D.FILL_RADIAL
	blot.fill_from = Vector2(0.5, 0.5)
	blot.fill_to = Vector2(0.5, 0.02)
	blot.gradient = Gradient.new()
	blot.gradient.set_color(0, Color(0.05, 0.045, 0.04, darkness))
	blot.gradient.set_color(1, Color(0.05, 0.045, 0.04, 0.0))
	var decal := Decal.new()
	decal.texture_albedo = blot
	decal.size = Vector3(size.x, 0.2, size.y)
	decal.position = at
	return decal


## Mowed grass on every lawn (`lawn_grass.gd`): the front yard, its sides, the grass strips, the
## neighbours' yards and the verge across the street, none on the drives, paths, sidewalks, the
## bed or under the house.
func _lawns(kerb_near: float, kerb_far: float) -> void:
	var lawns: Array[Rect2] = [Rect2(-15.0, -16.9, 29.8, 16.2),
		Rect2(-60.0, kerb_near + 0.1, 120.0, STRIP - 0.15),
		Rect2(-15.0, -0.7, 8.0, 14.7), Rect2(7.1, -0.7, 7.7, 14.7),
		Rect2(-44.0, -16.9, 18.0, 14.4), Rect2(24.0, -16.9, 14.0, 14.4),
		Rect2(-60.0, kerb_far - STRIP, 120.0, STRIP - 0.15), Rect2(-40.0, -40.0, 85.0, 8.9)]
	var holes: Array[Rect2] = [Rect2(-11.4, -20.3, 3.8, 19.6), Rect2(4.0, -16.4, 1.2, 14.8),
		Rect2(-150.0, -18.45, 210.0, 1.6), Rect2(-150.0, -31.15, 210.0, 1.6),
		Rect2(-6.5, -2.0, 9.8, 1.3), Rect2(-7.0, -0.7, 14.1, 13.4),
		Rect2(-26.3, -20.3, 3.6, 19.3), Rect2(21.7, -20.3, 3.6, 18.3)]
	var grass := LawnGrass.new()
	grass.name = "Lawn1"
	add_child(grass)
	grass.build(lawns, holes, 81024)


## Maya's car at the kerb, behind the van's turn into the street; a neighbour's SUV in their
## drive; a car parked across the street, behind where the watcher's sedan goes.
func _cars(kerb_near: float, kerb_far: float) -> void:
	var maya := _place("Car", SEDAN.instantiate() as Node3D, Vector3(-16.5, 0.0, kerb_near - 1.05))
	maya.rotation.y = PI / 2.0
	var suv := _place("Car", SUV.instantiate() as Node3D, Vector3(-24.5, 0.0, -9.5))
	suv.rotation.y = PI
	var parked := _place("Car", SEDAN.instantiate() as Node3D, Vector3(-27.0, 0.0,
		kerb_far + 1.0))
	parked.rotation.y = -PI / 2.0
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.1, 0.16, 0.28)
	paint.metallic = 0.5
	paint.roughness = 0.35
	for mesh: MeshInstance3D in parked.find_children("*", "MeshInstance3D", true, false):
		for index in range(mesh.mesh.get_surface_count()):
			var own := mesh.get_active_material(index)
			if own != null and own.resource_name.begins_with("Fairheaven_LT80_Body"):
				mesh.set_surface_override_material(index, paint)


## The front yard and the house's sides: the mailbox, the bins, the planted bed, the porch's pots,
## planter and chair, the hose on the drive's wall, the table in the side yard, Lily's scooter.
func _yard(porch: Vector3) -> void:
	_model("Mailbox", "home_mailbox", Vector3(-7.1, 0.0, -19.2), PI)
	_model("Bin", "home_bin", Vector3(-8.2, 0.0, 0.4), PI / 2.0)
	_model("Bin", "home_bin", Vector3(-8.25, 0.0, 1.25), PI / 2.0 + 0.12)
	var mulch := StandardMaterial3D.new()
	mulch.albedo_color = Color(0.2, 0.13, 0.08)
	mulch.roughness = 1.0
	_slab("Garden", Vector3(-1.6, 0.01, -1.35), Vector3(9.8, 0.02, 1.3), mulch)
	for plant: Array in [["home_fern_large", Vector3(-5.8, 0.0, -1.4), 0.3],
			["home_flowers", Vector3(-3.9, 0.0, -1.2), 0.0],
			["home_fern_small", Vector3(-2.3, 0.0, -1.45), 1.4],
			["home_gnome", Vector3(-1.2, 0.0, -1.55), -0.4],
			["home_flowers", Vector3(0.7, 0.0, -1.2), 0.05],
			["home_fern_large", Vector3(2.5, 0.0, -1.4), 2.2],
			["home_watering_can", Vector3(-3.1, 0.0, -1.95), 0.9],
			["home_fern_small", Vector3(6.9, 0.0, -1.35), 0.7]]:
		_model("Garden", plant[0], plant[1], plant[2])
	_model("Garden", "home_table_set", Vector3(10.2, 0.0, 6.5), 0.4)
	_model("Porch", "home_pot_tall", porch + Vector3(-1.0, 0.0, 0.7), 0.0)
	_model("Porch", "home_pot_low", porch + Vector3(1.1, 0.0, 0.75), 1.0)
	_model("Porch", "home_planter", Vector3(7.4, 0.0, -1.25), 0.0)
	_model("Porch", "home_rocking_chair", Vector3(8.6, 0.0, -1.7), PI + 0.35)
	_model("Hose", "home_hose", Vector3(-7.0, 0.85, 2.6), -PI / 2.0)
	_model("Toy", "home_scooter", Vector3(1.6, 0.0, -6.0), 0.8)


## Cedar privacy fences down both sides of the yard and across its back, 1.8 m, from the house's
## front line back.
func _fences() -> void:
	var cedar := StandardMaterial3D.new()
	cedar.albedo_texture = PLANKS
	cedar.uv1_triplanar = true
	cedar.uv1_scale = Vector3(0.6, 0.6, 0.6)
	cedar.albedo_color = Color(0.86, 0.72, 0.58)
	cedar.roughness = 0.9
	for run: Array in [[Vector3(-15.0, 0.0, -0.5), Vector3(-15.0, 0.0, 14.0)],
			[Vector3(14.8, 0.0, -0.5), Vector3(14.8, 0.0, 14.0)],
			[Vector3(-15.0, 0.0, 14.0), Vector3(14.8, 0.0, 14.0)]]:
		_fence(run[0], run[1], cedar)


func _fence(from: Vector3, to: Vector3, cedar: Material) -> void:
	var fence := Node3D.new()
	fence.name = _next("Fence")
	add_child(fence)
	var along := to - from
	var length := along.length()
	var heading := atan2(along.x, along.z)
	var boards := MultiMeshInstance3D.new()
	var board := BoxMesh.new()
	board.size = Vector3(BOARD - 0.01, FENCE_HIGH, 0.018)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = board
	many.instance_count = int(length / BOARD)
	var turn := Basis(Vector3.UP, heading + PI / 2.0)
	for index in range(many.instance_count):
		var at := from + along.normalized() * (index + 0.5) * BOARD
		many.set_instance_transform(index, Transform3D(turn, at + Vector3.UP * FENCE_HIGH / 2.0))
	boards.multimesh = many
	boards.material_override = cedar
	fence.add_child(boards)
	var posts := int(length / POST_EVERY) + 1
	for index in range(posts):
		var at := from + along.normalized() * minf(index * POST_EVERY, length)
		var post := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.09, FENCE_HIGH + 0.08, 0.09)
		post.mesh = mesh
		post.material_override = cedar
		fence.add_child(post)
		post.position = at + Vector3.UP * (FENCE_HIGH + 0.08) / 2.0
		post.rotation.y = heading


## The neighbours either side, each set back on its own lot facing the street (the blue house's
## porch is on its model's +X side).
func _neighbours() -> void:
	_model("Neighbour", "home_house_yellow", Vector3(-33.5, 0.0, 6.0), 0.0)
	_model("Neighbour", "home_house_blue", Vector3(31.0, 0.0, 3.5), PI / 2.0)


## Three wooden poles along the far grass strip, the nearest with its transformer, and the three
## wires slung between them.
func _power_line(kerb_far: float) -> void:
	var line_z := kerb_far - 0.9
	var spots: Array[float] = [-38.0, 6.0, 50.0]
	for index in range(spots.size()):
		var file := "home_pole_transformer" if index == 1 else "home_pole"
		_model("Pole", file, Vector3(spots[index], 0.0, line_z), PI / 2.0)
	var wire := StandardMaterial3D.new()
	wire.albedo_color = Color(0.08, 0.08, 0.09)
	wire.roughness = 0.6
	for index in range(spots.size() - 1):
		for across in WIRE_ACROSS:
			_wire(Vector3(spots[index], WIRE_HIGH, line_z + across),
				Vector3(spots[index + 1], WIRE_HIGH, line_z + across), wire)


## A wire hanging between two points: a thin strip along its sag (a parabola's, 0.8 m low at
## its middle).
func _wire(from: Vector3, to: Vector3, wire: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 24
	var thick := 0.015
	var previous := from
	for step in range(1, steps + 1):
		var k := float(step) / steps
		var at := from.lerp(to, k) + Vector3.DOWN * WIRE_SAG * 4.0 * k * (1.0 - k)
		for side: Vector3 in [Vector3.UP * thick, Vector3(0.0, 0.0, thick)]:
			for vertex in [previous - side, at - side, at + side, previous - side, at + side,
					previous + side]:
				tool.add_vertex(vertex)
		previous = at
	var mesh := MeshInstance3D.new()
	mesh.name = _next("Wire")
	mesh.mesh = tool.commit()
	mesh.material_override = wire
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


## Trees in the yards and the grass strips, and a stand of firs and cedars across the street, the
## epilogue's own kinds; none in the opening shot's view of the house, nor in the van's way out of
## sight down the street (the near grass strip right of the drive stays open).
func _trees(trees: Dictionary, kerb_near: float, kerb_far: float) -> void:
	var near_strip := kerb_near + STRIP / 2.0
	var far_strip := kerb_far - STRIP / 2.0
	for spot: Array in [["alder", Vector3(10.5, 0.0, -6.0), 0.4],
			["cedar", Vector3(-20.5, 0.0, -13.0), 1.9],
			["fir", Vector3(13.0, 0.0, 1.0), 2.6],
			["alder", Vector3(-24.0, 0.0, near_strip), 0.9],
			["alder", Vector3(-36.0, 0.0, near_strip), 2.1],
			["alder", Vector3(-14.0, 0.0, far_strip), 0.2],
			["alder", Vector3(33.0, 0.0, far_strip), 1.3],
			["cedar", Vector3(-27.0, 0.0, -8.0), 0.6],
			["hemlock", Vector3(20.5, 0.0, -11.0), 2.8],
			["fir", Vector3(-6.0, 0.0, -39.0), 0.5], ["cedar", Vector3(2.0, 0.0, -41.0), 1.7],
			["fir", Vector3(12.0, 0.0, -38.5), 2.4], ["cedar", Vector3(21.0, 0.0, -40.0), 0.9],
			["hemlock", Vector3(-15.0, 0.0, -42.0), 1.1], ["fir", Vector3(30.0, 0.0, -39.0), 3.0]]:
		var tree := _make_tree.call(trees[spot[0]]) as Node3D
		tree.reparent(self)
		tree.name = _next("Tree")
		tree.position = spot[1]
		tree.rotation.y = spot[2]


func _model(kind: String, file: String, at: Vector3, turn: float) -> Node3D:
	var scene := load(ART + file + ".glb") as PackedScene
	var node := _place(kind, scene.instantiate() as Node3D, at)
	node.rotation.y = turn
	return node


func _place(kind: String, node: Node3D, at: Vector3) -> Node3D:
	node.name = _next(kind)
	add_child(node)
	node.position = at
	return node


func _slab(kind: String, at: Vector3, size: Vector3, surface: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var slab := MeshInstance3D.new()
	slab.name = _next(kind)
	slab.mesh = mesh
	slab.material_override = surface
	add_child(slab)
	slab.position = at


func _next(kind: String) -> String:
	_counts[kind] = int(_counts.get(kind, 0)) + 1
	return "%s%d" % [kind, _counts[kind]]
