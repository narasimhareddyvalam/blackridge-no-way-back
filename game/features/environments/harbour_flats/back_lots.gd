extends Node3D
## The back lots (rework Plan C part 4; spec §6.4 step 5: "You know the freight roads, so you take
## the back lots"; §9.4 "Back lots"). A lane straight on over the junction from the east road, east
## then north between two freight lots to the port line's back crossing and on to the freight track.
## West of it, between it and the coastal road, a trailer drop lot: two rows of parked semi-trailers
## behind a chain-link fence screened in green fabric on the road's side, so a van on the lane is
## out of the coastal road's sight. East of it, a container storage lot, boxes two and three high.
## An open gate at the lane's mouth, a few sodium lamps along it. Claude Code's layout, a draft.

const Build = preload("res://shared/components/mesh_builder.gd")
const Fence = preload("res://features/environments/industrial_loop/chain_link_fence.gd")
const TRAILER := preload("res://features/environments/industrial_loop/art/depot/trailer_dryvan.glb")
const LANE: Array[Vector3] = [Vector3(729.3, 0.0, 151.7), Vector3(786.0, 0.0, 151.7),
	Vector3(786.0, 0.0, -40.0)]
const LANE_HALF := 3.0
const ROAD_PLACE_SCALE := 8.0
## The trailer lot: its rows' middles (x), its spaces along z, a trailer's size (as compound.gd's).
const TRAILER_ROWS: Array[float] = [750.0, 770.0]
const TRAILER_FROM := 6.0
const TRAILER_TO := 138.0
const TRAILER_SPACE := 3.6
const TRAILER_SIZE := Vector3(2.41, 4.35, 13.75)
const EMPTY_SHARE := 0.22
const SCREEN_X := 740.0
const SCREEN_FROM := 0.0
const SCREEN_TO := 146.0
## The container lot: its lines' middles (x), from and to (z).
const BOX_LINES: Array[float] = [798.2, 800.8, 811.2, 813.8]
const BOX_FROM := 24.0
const BOX_SLOTS := 9
const BOX_PITCH := 12.5
const LAMPS: Array[Vector3] = [Vector3(755.0, 0.0, 156.3), Vector3(790.6, 0.0, 120.0),
	Vector3(790.6, 0.0, 60.0), Vector3(790.6, 0.0, 0.0)]

var _body: StaticBody3D


func build(asphalt: Material, metal: Material, yard: Node3D, lamp_post: Callable) -> void:
	_body = StaticBody3D.new()
	_body.name = "BackLotsBody"
	add_child(_body)
	_lane(asphalt)
	_trailer_lot()
	_container_lot(yard)
	_fences(metal)
	for at in LAMPS:
		lamp_post.call(at, PI / 2.0 if at.x > 786.0 else 0.0)


func lane() -> Array[Vector3]:
	return LANE


func _lane(asphalt: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var place := LANE_HALF / ROAD_PLACE_SCALE
	for leg in range(LANE.size() - 1):
		var a := LANE[leg]
		var b := LANE[leg + 1]
		var ahead := (b - a).normalized()
		var right := ahead.cross(Vector3.UP)
		a -= ahead * (LANE_HALF if leg > 0 else 0.0)
		b += ahead * (LANE_HALF if leg == 0 else 0.0)
		var corners := [a - right * LANE_HALF, b - right * LANE_HALF, a + right * LANE_HALF,
			b + right * LANE_HALF]
		var across := [0.0, 0.0, 1.0, 1.0]
		for index in [0, 1, 2, 2, 1, 3]:
			tool.set_color(Color(across[index], place, 0.0))
			tool.set_normal(Vector3.UP)
			var at: Vector3 = corners[index]
			tool.set_uv(Vector2(at.x, at.z))
			tool.add_vertex(at + Vector3.UP * 0.004)
	var strip := MeshInstance3D.new()
	strip.name = "BackLane"
	strip.mesh = tool.commit()
	strip.material_override = asphalt
	add_child(strip)


## The trailers, one MultiMesh per part of the model, solid each; a space left empty now and
## then, as a drop lot has.
func _trailer_lot() -> void:
	var draw := RandomNumberGenerator.new()
	draw.seed = 4131
	var spots: Array[Transform3D] = []
	for row in range(TRAILER_ROWS.size()):
		var z := TRAILER_FROM
		while z <= TRAILER_TO:
			if draw.randf() >= EMPTY_SHARE:
				var turn := PI / 2.0 if row == 1 else -PI / 2.0
				spots.append(Transform3D(Basis(Vector3.UP, turn), Vector3(TRAILER_ROWS[row],
					-0.12, z)))
			z += TRAILER_SPACE
	var model := TRAILER.instantiate() as Node3D
	var parts: Array = []
	for found in model.find_children("*", "MeshInstance3D", true, false):
		var piece := found as MeshInstance3D
		var local := piece.transform
		var up := piece.get_parent()
		while up != null and up != model:
			if up is Node3D:
				local = (up as Node3D).transform * local
			up = up.get_parent()
		parts.append([piece.mesh, local, piece.material_override])
	model.free()
	for part: Array in parts:
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = part[0]
		many.instance_count = spots.size()
		for index in range(spots.size()):
			many.set_instance_transform(index, spots[index] * (part[1] as Transform3D))
		var trailers := MultiMeshInstance3D.new()
		trailers.name = "ParkedTrailers"
		trailers.multimesh = many
		if part[2] != null:
			trailers.material_override = part[2]
		add_child(trailers)
	for spot in spots:
		var shape := BoxShape3D.new()
		shape.size = TRAILER_SIZE
		var solid := CollisionShape3D.new()
		solid.shape = shape
		solid.transform = Transform3D(spot.basis, spot.origin + Vector3.UP * TRAILER_SIZE.y / 2.0)
		_body.add_child(solid)


func _container_lot(yard: Node3D) -> void:
	if yard == null:
		return
	var draw := RandomNumberGenerator.new()
	draw.seed = 4132
	var stacks: Array = []
	for x in BOX_LINES:
		for slot in range(BOX_SLOTS):
			var kind := "Container40HC" if draw.randf() < 0.35 else "Container40"
			stacks.append([kind, Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(x, -0.12,
				BOX_FROM + slot * BOX_PITCH + 6.1)), draw.randi_range(1, 3)])
	yard.call("stack", self, _body, stacks, 4132)


func _fences(metal: Material) -> void:
	var fence := Fence.new()
	fence.run(self, _body, Vector3(SCREEN_X, -0.12, SCREEN_FROM), Vector3(SCREEN_X, -0.12,
		SCREEN_TO), Vector3.LEFT)
	fence.run(self, _body, Vector3(SCREEN_X, -0.12, SCREEN_TO), Vector3(780.0, -0.12,
		SCREEN_TO), Vector3.BACK)
	fence.run(self, _body, Vector3(792.0, -0.12, 18.0), Vector3(792.0, -0.12, 142.0),
		Vector3.RIGHT)
	var fabric := Build.material(Color(0.07, 0.13, 0.08), 0.95)
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	var length := SCREEN_TO - SCREEN_FROM
	var screen := Build.box(self, Vector3(SCREEN_X + 0.06, 1.1, (SCREEN_FROM + SCREEN_TO) / 2.0),
		Vector3(0.02, 2.0, length), fabric)
	screen.name = "PrivacyScreen"
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.1, 2.0, length)
	var solid := CollisionShape3D.new()
	solid.shape = shape
	solid.position = screen.position
	_body.add_child(solid)
	for side in [-1.0, 1.0]:
		var post := Build.box(self, Vector3(733.0, 1.2, LANE[0].z + side * (LANE_HALF + 0.4)),
			Vector3(0.2, 2.4, 0.2), metal)
		post.name = "GatePost"
	var leaf := Build.box(self, Vector3(733.3, 1.15, LANE[0].z - LANE_HALF - 3.6), Vector3(0.08,
		2.1, 6.0), fence.galvanised)
	leaf.name = "GateLeafOpen"
