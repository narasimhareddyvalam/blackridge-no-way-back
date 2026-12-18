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
## Nothing stands within the reach of the van the player drives down the street (`epilogue_drive.gd`
## keeps it to the road) nor in the watcher's sedan's way (`epilogue.gd`'s _watch). The small props
## are drawn within SMALL_SEEN. Models: Poly Haven (CC0) and Sketchfab (CC BY 4.0) in art/home/,
## credited in its ATTRIBUTION.md and the game's credits.

const ART := "res://features/missions/last_run/art/home/"
## The small props (pots, plants, toys, the hose, hydrant, bins, mailbox) drawn within this, fading
## out over its last FADE_OVER metres (the final review: thousands of triangles each, seen far off).
const SMALL_SEEN := 70.0
const FADE_OVER := 10.0
const SMALL: Array[String] = ["Garden", "Porch", "Toy", "Hose", "Hydrant", "Bin", "Mailbox"]
const LawnGrass = preload("lawn_grass.gd")
const HOUSE = preload("res://features/missions/last_run/art/house/built_house.glb")
const HouseLook = preload("house/house_look.gd")
## The neighbours: each the family's house built again (C82) in its own paint, set where it faces
## the street on its lot, the one on the right built the other way round (its garage on its far
## side), as a street's houses differ: [where, mirrored, paint].
const NEIGHBOURS: Array = [
	[Vector3(-36.0, 0.0, 2.0), false, {"siding": Color(0.8, 0.74, 0.55),
		"trim": Color(0.93, 0.92, 0.88), "roof": Color(0.2, 0.19, 0.19),
		"door": Color(0.12, 0.2, 0.3), "shutters": Color(0.22, 0.16, 0.12)}],
	[Vector3(34.0, 0.0, 2.0), true, {"siding": Color(0.5, 0.56, 0.62),
		"trim": Color(0.95, 0.94, 0.9), "roof": Color(0.22, 0.2, 0.19),
		"door": Color(0.75, 0.6, 0.25), "shutters": Color(0.1, 0.12, 0.16)}],
]
## Where a built house's garage door stands along its front, from its origin (built the right
## way round).
const GARAGE_FROM_ORIGIN := -9.5
const SEDAN = preload("res://features/environments/industrial_loop/art/town/sedan.glb")
const SUV = preload("res://features/environments/harbour_flats/art/suburban/suburban.glb")
const PLANKS = preload("res://features/environments/industrial_loop/polyhaven/textures/"
	+ "weathered_plank_siding/weathered_plank_siding_diff_2k.jpg")
## The sidewalks: how far from the kerb they start, and how wide; their top.
const STRIP := 1.85
## The porch deck's height (the built house's floor, 0.45 m up).
const PORCH_DECK := 0.45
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
	for spot: Array in NEIGHBOURS:
		var at: Vector3 = spot[0]
		var from := at.z + 0.5
		_slab("Drive", Vector3(_garage_x(spot), 0.035, (from + kerb_near) / 2.0),
			Vector3(3.6, 0.07, from - kerb_near), _concrete)


## Where a neighbour's garage door, and its drive, stand along the street.
func _garage_x(spot: Array) -> float:
	var at: Vector3 = spot[0]
	return at.x - GARAGE_FROM_ORIGIN if spot[1] else at.x + GARAGE_FROM_ORIGIN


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
	var lawns: Array[Rect2] = [Rect2(-15.0, -16.9, 29.8, 17.4),
		Rect2(-60.0, kerb_near + 0.1, 120.0, STRIP - 0.15),
		Rect2(-15.0, 0.5, 2.4, 13.5), Rect2(6.6, 0.5, 8.2, 13.5),
		Rect2(-50.0, -16.9, 21.0, 17.4), Rect2(20.5, -16.9, 28.0, 17.4),
		Rect2(-60.0, kerb_far - STRIP, 120.0, STRIP - 0.15), Rect2(-40.0, -40.0, 85.0, 8.9)]
	var holes: Array[Rect2] = [Rect2(-11.4, -20.3, 3.8, 21.4), Rect2(4.0, -16.95, 1.2, 15.4),
		Rect2(-150.0, -18.45, 210.0, 1.6), Rect2(-150.0, -31.15, 210.0, 1.6),
		Rect2(-6.5, -0.75, 7.3, 1.25), Rect2(-6.6, -1.6, 13.3, 11.2), Rect2(-12.6, 0.9, 6.2, 7.5)]
	for spot: Array in NEIGHBOURS:
		var at: Vector3 = spot[0]
		holes.append(Rect2(at.x - (6.7 if spot[1] else 12.6), at.z - 1.6, 19.3, 11.2))
		holes.append(Rect2(_garage_x(spot) - 1.9, -20.3, 3.8, 22.8))
	var grass := LawnGrass.new()
	grass.name = "Lawn1"
	add_child(grass)
	grass.build(lawns, holes, 81024)


## Maya's car at the kerb, behind the van's turn into the street; a neighbour's SUV in their
## drive; a car parked across the street, behind where the watcher's sedan goes.
func _cars(kerb_near: float, kerb_far: float) -> void:
	var maya := _place("Car", SEDAN.instantiate() as Node3D, Vector3(-16.5, 0.0, kerb_near - 1.05))
	maya.rotation.y = PI / 2.0
	var suv := _place("Car", SUV.instantiate() as Node3D, Vector3(_garage_x(NEIGHBOURS[0]), 0.07,
		-7.5))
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
	_model("Bin", "home_bin", Vector3(-13.15, 0.0, 2.2), -PI / 2.0)
	_model("Bin", "home_bin", Vector3(-13.2, 0.0, 3.05), -PI / 2.0 + 0.12)
	var mulch := StandardMaterial3D.new()
	mulch.albedo_color = Color(0.2, 0.13, 0.08)
	mulch.roughness = 1.0
	_slab("Garden", Vector3(-2.9, 0.01, -0.15), Vector3(7.2, 0.02, 1.2), mulch)
	for plant: Array in [["home_fern_large", Vector3(-5.6, 0.0, -0.2), 0.3],
			["home_flowers", Vector3(-3.7, 0.0, -0.05), 0.0],
			["home_fern_small", Vector3(-2.3, 0.0, -0.3), 1.4],
			["home_gnome", Vector3(-1.3, 0.0, -0.55), -0.4],
			["home_flowers", Vector3(-0.3, 0.0, -0.05), 0.05],
			["home_watering_can", Vector3(-3.0, 0.0, -0.95), 0.9],
			["home_fern_small", Vector3(7.2, 0.0, -0.4), 0.7]]:
		_model("Garden", plant[0], plant[1], plant[2])
	_model("Garden", "home_table_set", Vector3(10.2, 0.0, 6.5), 0.4)
	_model("Porch", "home_pot_tall", Vector3(porch.x - 1.1, 0.0, -1.45), 0.0)
	_model("Porch", "home_pot_low", Vector3(porch.x + 1.2, 0.0, -1.45), 1.0)
	_model("Porch", "home_planter", Vector3(7.3, 0.0, -1.1), 0.0)
	_model("Porch", "home_rocking_chair", Vector3(2.0, PORCH_DECK, -0.2), PI + 0.35)
	_model("Hose", "home_hose", Vector3(-5.9, 0.85, 0.47), PI)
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


## The neighbours either side: the family's house built again, each in its own paint, facing the
## street on its own lot.
func _neighbours() -> void:
	for spot: Array in NEIGHBOURS:
		var house := _place("Neighbour", HOUSE.instantiate() as Node3D, spot[0])
		if spot[1]:
			house.scale = Vector3(-1.0, 1.0, 1.0)
		HouseLook.dress(house, spot[2])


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
	if SMALL.has(kind):
		for part: GeometryInstance3D in node.find_children("*", "GeometryInstance3D", true, false):
			part.visibility_range_end = SMALL_SEEN
			part.visibility_range_end_margin = FADE_OVER
			part.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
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
