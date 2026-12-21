extends Node3D

const GhatRoad = preload("ghat_road.gd")
const Build = preload("res://shared/components/mesh_builder.gd")
const Prop = preload("res://shared/components/prop_placer.gd")
const BusStop = preload("bus_stop.gd")
const PlaceSound = preload("res://features/audio/life/place_sound.gd")
## The forest at night along the ghat road (C85): the wet trees dripping, frogs and insects, heard
## from the woods at these shares of the road's length, each in the trees on alternate sides; an
## owl now and then from deeper in, near the top.
const FOREST_AT: Array[float] = [0.2, 0.45, 0.7, 0.9]
const FOREST_DB := -12.0
const OWL_AT := 0.55
const OWL_DB := -10.0
const SIGNS = preload("art/road_signs.png")
const ROCKS := "res://features/environments/industrial_loop/polyhaven/models/mossy_rocks/" \
	+ "mossy_rocks.gltf"
const STONE := "res://features/environments/industrial_loop/polyhaven/textures/" \
	+ "rustic_stone_wall/rustic_stone_wall_%s_1k.jpg"
const CELLS := {"hairpin_left": 0, "hairpin_right": 1, "curve_left": 2, "curve_right": 3,
	"chevron_left": 4, "chevron_right": 5, "speed_15": 6, "speed_20": 7, "speed_25": 8,
	"steep_grade": 9, "grade_9": 10, "road_closed": 11, "landslide": 12, "scenic_view": 13,
	"low_gear": 14, "pedestrian": 15, "ahead": 16, "arrow_down_left": 17, "bus_stop": 18,
	"limit_45": 20, "limit_45_weathered": 21, "deer_crossing": 22, "mile_0": 23, "mile_1": 24}
const ATLAS_COLUMNS := 4
const FACE_SIZE := {"diamond": 1.15, "plate": 0.62, "chevron": 0.75, "board": 1.25,
	"flag": 0.7, "regulatory": 30 * 0.0254, "milepost": 36 * 0.0254}
const BACK_SIZE := {"diamond": Vector2(0.67, 0.67), "flag": Vector2(0.6, 0.92),
	"regulatory": Vector2(24 * 0.0254, 30 * 0.0254), "milepost": Vector2(10 * 0.0254, 36 * 0.0254)}
const DROP := 1.2
const DEEP_DROP := 3.0
const DROP_PROBE := 6.5
const RAIL_INSET := 0.35
const RAIL_CENTRE := 0.632
const RAIL_HALF_HEIGHT := 0.156
const RAIL_DEPTH := 0.083
const RAIL_STEPS := 16
const POST := Vector3(0.148, 1.65, 0.102)
const POST_TOP := 0.76
const POST_SPACING := 1.905
const BLOCKOUT := Vector3(0.305, 0.362, 0.152)
const REFLECTOR_EVERY := 16
const REFLECTOR := Vector3(0.075, 0.1, 0.01)
const TERMINAL := Vector3(0.38, 0.64, 0.5)
const MARKER := Vector2(0.36, 0.6)
const STRIPE := 0.076
const TIMBER := Color("4a4038")
const SHEETING_WHITE := Color("e6e6e0")
const SHEETING_YELLOW := Color("e8b400")
const RETROREFLECTOR = preload("retroreflector.gdshader")
const WALL := Vector2(0.48, 0.62)
const CAP := Vector2(0.62, 0.1)
const SHOULDER_POST := 0.9
const DELINEATOR_STEP := 13
const WARNING_LEAD := 30
const CURVE_RADIUS := 45.0
const CROSSING_LEAD := 15
## The BUS STOP flag stands this many road samples beyond the shelter, the way the van comes down,
## where a bus stopping at the shelter has its front door.
const FLAG_BEYOND := 2
const LANDSLIDE_LENGTH := 9
const RUN_EXTENSION := 2
const RUN_GAP := 6
## The roadside of #267's part B, at the MUTCD's sizes and spacings: delineators along the valley
## 200 ft (61 m) apart on straights and S = 3 sqrt(R - 50) ft on curves (MUTCD 3F.04); a
## weathered SPEED LIMIT 45 (R2-1) at the loop's start, its post leaning, and a clean one where
## the valley begins after the descent; deer crossings (W11-3) where the forest meets the road;
## mile markers (D10-1) at the start and a mile on; dry branches on the verge, clear of the asphalt
## (the one that lay just onto its edge moved back, the author, 2026-12-19: "make sure there are no
## trees on the road where van is suppose to be driven"); litter on the verges; a bin at the
## viewpoint's lay-by.
const VALLEY_TANGENT := 61.0
const VALLEY_TIGHTEST := 12.0
const KEEP_CLEAR_GROW := 2.0
const LEAN := deg_to_rad(4.0)
const LIMITS := [["limit_45_weathered", 8, 1.0, true], ["limit_45", 995, 1.0, false]]
## The first well clear of the loop's start signs and the guide sign 90 m on (#267's stills).
const DEER := [25, 1015]
const MILE := 1609.344
const MILEPOST_HEIGHT := 1.6
const POLYHAVEN := "res://features/environments/industrial_loop/polyhaven/models/%s/%s.gltf"
const BIN := "res://features/environments/depot_yard/polyhaven/models/metal_trash_can/" \
	+ "metal_trash_can.gltf"
const TYRE := "res://features/environments/depot_yard/polyhaven/models/old_tyre/old_tyre.gltf"
const BIN_BASE := 0.072
## Each branch: road sample, side, how far out from the asphalt's edge its middle lies.
## (The branches spread 0.88 m either side of their middle across the road, as measured.)
const BRANCHES := [[150, -1.0, 1.1], [470, 1.0, 1.1], [900, -1.0, 1.2]]
## Each piece of litter: model, sample, side, out from the asphalt's edge, lying on its side.
const LITTER := [["can_rusted", 1000, -1.0, 0.7, true], ["plastic_bottle_gallon", 1025, 1.0, 0.9,
	true], ["wine_bottles", 1040, -1.0, 0.6, true], ["old_tyre", 600, -1.0, 1.0, true],
	["can_rusted", 407, 1.0, 0.4, true]]
const LAYBY_APEX := 405
## The lay-by's bin stands on its open side, the view's, away from the walls on its inner side.
const LAYBY_SIDE := 1.0
## The viewpoint at the lay-by (C87; the author, 2026-12-19: "even when maya confronts ethan ...
## make the locations more lively"): on its open side, where nothing walls the view, a bench facing
## the view (Poly Haven's "Modular Street Seating" by Stuart Attenborrow, CC0: one bench with its
## back and arms), a coin-operated viewer on its post and an information board on two posts, as a
## hill road's viewpoint has them; each on the ground beyond the verge, clear of where Maya waits
## and her car. Each is (road sample, out from the asphalt's edge); the spots and the viewer's and
## board's make are Claude Code's. They are set down once the world is built (deferred), on the
## ground's bodies as they finally stand: the road's skirt is built after this dressing.
const VIEW_BENCH := Vector2(400.0, 2.0)
const VIEW_VIEWER := Vector2(408.0, 1.6)
const VIEW_BOARD := Vector2(395.0, 2.4)
const SEATING := "modular_street_seating"
const BENCH_PARTS: Array[String] = ["crossbar", "legs_double", "legs_single",
	"suspended_support_01", "back_support_r", "back_support_l", "arm_rest_01", "arm_rest_02",
	"seat", "seat_back"]

var guardrail_segments: int = 0
var wall_segments: int = 0
var delineator_count: int = 0
var valley_delineators: Array[Vector3] = []
var roadside: Array[Dictionary] = []
var mirror_count: int = 0
var signs: Array[Dictionary] = []

var _road: RefCounted
var _terrain: Node3D
var _points := PackedVector3Array()
var _faces := {}
var _shapes := {}
var _posts: Array[Transform3D] = []
var _steel := StandardMaterial3D.new()
var _concrete: Material
var _flashers: Array[MeshInstance3D] = []
var _keep_clear: Array[Rect2] = []
var _barrier_sides: Array[PackedByteArray] = []


## Each opening is (x, z, half width): a side road's mouth, where the rail on that side of the
## road stops, each run ending with its terminal.
func build(road: RefCounted, terrain: Node3D, concrete: Material, landslide_at: Vector2,
		crossing: int = -1, outside_rails: Array[Vector2] = [],
		openings: Array[Vector3] = [], keep_clear: Array[Rect2] = []) -> void:
	_road = road
	for rect in keep_clear:
		_keep_clear.append(rect.grow(KEEP_CLEAR_GROW))
	for mouth in openings:
		_keep_clear.append(Rect2(mouth.x - mouth.z, mouth.y - mouth.z, mouth.z * 2.0,
			mouth.z * 2.0))
	_terrain = terrain
	_points = road.points
	_concrete = concrete
	_steel.albedo_color = Color("8a8f92")
	_steel.metallic = 0.65
	_steel.roughness = 0.45
	_steel.roughness_texture = _patina()
	_steel.uv1_triplanar = true
	_steel.uv1_world_triplanar = true
	_steel.uv1_scale = Vector3.ONE * 1.5
	_steel.cull_mode = BaseMaterial3D.CULL_DISABLED
	var landslide := _nearest(landslide_at)
	var drops := _drops(landslide, outside_rails)
	_open(drops, openings)
	_barrier_sides = drops
	_barriers(drops)
	_rail_hardware(drops)
	_delineators(drops)
	_hairpin_signs()
	_curve_signs()
	_grade_signs()
	_landslide(landslide)
	_mirrors()
	_crossing_signs(crossing)
	_roadside_signs()
	_build_signs()
	_branches()
	_litter()
	_layby_bin()
	call_deferred("_viewpoint")
	_forest_sounds()


func _forest_sounds() -> void:
	for index in range(FOREST_AT.size()):
		var sample := clampi(roundi(FOREST_AT[index] * (_points.size() - 1)), 0, _points.size() - 1)
		var side := 1.0 if index % 2 == 0 else -1.0
		PlaceSound.place(self, "ForestNight%d" % (index + 1), "forest_night", FOREST_DB,
			_beside(sample, side, 9.0) + Vector3.UP * 2.0, 15.0, 90.0)
	var top := clampi(roundi(OWL_AT * (_points.size() - 1)), 0, _points.size() - 1)
	PlaceSound.place(self, "Owl", "owl_hoot", OWL_DB, _beside(top, -1.0, 28.0) + Vector3.UP * 9.0,
		12.0, 160.0, Vector2(50.0, 120.0), 20.0, 8531)


func _drops(landslide: int, outside_rails: Array[Vector2]) -> Array[PackedByteArray]:
	var left := PackedByteArray()
	var right := PackedByteArray()
	left.resize(_points.size())
	right.resize(_points.size())
	for pair in range(0, outside_rails.size() - 1, 2):
		var first := _nearest(outside_rails[pair])
		var last := _nearest(outside_rails[pair + 1])
		var turn := angle_difference(_road.heading_at(first), _road.heading_at(last))
		for index in range(first, last + 1):
			(right if turn > 0.0 else left)[index] = 1
	for index in range(_points.size()):
		if absi(index - landslide) < LANDSLIDE_LENGTH * 3:
			continue
		var frame := _frame(index)
		var reach: float = _road.half_widths[index] + GhatRoad.VERGE - RAIL_INSET
		var depth := PackedFloat32Array()
		for side: float in [-1.0, 1.0]:
			var probe: Vector3 = frame["here"] + frame["right"] * side * (reach + DROP_PROBE)
			depth.append(_points[index].y - _terrain.height_at(probe.x, probe.z))
		var both := depth[0] >= DROP and depth[1] >= DROP
		for side_index in range(2):
			var dropped := depth[side_index] >= DROP and (not both or depth[side_index]
				>= depth[1 - side_index] or depth[1 - side_index] >= DEEP_DROP)
			var side := -1.0 if side_index == 0 else 1.0
			if dropped or (_road.is_layby(index) and side == _outer_side(index)):
				(left if side_index == 0 else right)[index] = 1
	return [_continuous(left, landslide), _continuous(right, landslide)]


func _open(drops: Array[PackedByteArray], openings: Array[Vector3]) -> void:
	for opening in openings:
		var at := Vector2(opening.x, opening.y)
		var index := _nearest(at)
		var left := _edge(index, -1.0, RAIL_INSET)
		var right := _edge(index, 1.0, RAIL_INSET)
		var side_index := 0 if Vector2(left.x, left.z).distance_to(at) \
			< Vector2(right.x, right.z).distance_to(at) else 1
		var side := -1.0 if side_index == 0 else 1.0
		for other in range(_points.size()):
			var edge := _edge(other, side, RAIL_INSET)
			if Vector2(edge.x, edge.z).distance_to(at) < opening.z:
				drops[side_index][other] = 0


func _continuous(flags: PackedByteArray, landslide: int) -> PackedByteArray:
	var count := flags.size()
	var grown := flags.duplicate()
	for index in range(count):
		if flags[index] == 0:
			continue
		for offset in range(-RUN_EXTENSION, RUN_EXTENSION + 1):
			grown[posmod(index + offset, count)] = 1
	var filled := grown.duplicate()
	for index in range(count):
		if grown[index] != 0 or grown[posmod(index - 1, count)] == 0:
			continue
		for gap in range(1, RUN_GAP + 1):
			if grown[posmod(index + gap, count)] != 0:
				for fill in range(gap):
					filled[posmod(index + fill, count)] = 1
				break
	for index in range(count):
		if absi(index - landslide) < LANDSLIDE_LENGTH * 3:
			filled[index] = 0
	return filled


func _barriers(drops: Array[PackedByteArray]) -> void:
	var rails: Array[Transform3D] = []
	var walls: Array[Transform3D] = []
	var caps: Array[Transform3D] = []
	var shapes: Array = []
	var count := _points.size()
	for index in range(count):
		var next := (index + 1) % count
		for side_index in range(2):
			if drops[side_index][index] == 0 or drops[side_index][next] == 0:
				continue
			var side := -1.0 if side_index == 0 else 1.0
			var start := _edge(index, side, RAIL_INSET)
			var end := _edge(next, side, RAIL_INSET)
			var along := end - start
			var outward := (_frame(index)["right"] as Vector3) * side
			var basis := Basis(outward, along.normalized().cross(outward).normalized(),
				along.normalized())
			var middle := (start + end) * 0.5
			var length := along.length()
			if _stone_here(index):
				walls.append(Transform3D(basis.scaled_local(Vector3(WALL.x, WALL.y, length)),
					middle + Vector3.UP * (WALL.y * 0.5 - 0.05)))
				caps.append(Transform3D(basis.scaled_local(Vector3(CAP.x, CAP.y, length + 0.02)),
					middle + Vector3.UP * (WALL.y - 0.05 + CAP.y * 0.5)))
				wall_segments += 1
			else:
				rails.append(Transform3D(basis.scaled_local(Vector3(1.0, 1.0, along.length())),
					middle + Vector3.UP * RAIL_CENTRE))
				guardrail_segments += 1
			shapes.append([Transform3D(basis, middle + Vector3.UP * 0.42),
				Vector3(0.3, 0.85, along.length())])
	_multimesh(_rail_mesh(), rails, _steel, "Guardrails")
	_multimesh(_box(), walls, _stone(), "StoneWalls")
	_multimesh(_box(), caps, _stone(), "StoneWallCaps")
	var body := StaticBody3D.new()
	body.name = "Barriers"
	add_child(body)
	for item: Array in shapes:
		var shape := BoxShape3D.new()
		shape.size = item[1]
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.transform = item[0]
		body.add_child(collision)


func _delineators(drops: Array[PackedByteArray]) -> void:
	var posts: Array[Transform3D] = []
	var lenses: Array[Transform3D] = []
	for index in range(0, _points.size(), DELINEATOR_STEP):
		if _road.sections[index] == GhatRoad.Section.VALLEY:
			continue
		var facing := Basis(Vector3.UP, _road.heading_at(index))
		for side_index in range(2):
			if drops[side_index][index] != 0:
				continue
			var at := _edge(index, -1.0 if side_index == 0 else 1.0, -0.3)
			at.y = _terrain.height_at(at.x, at.z)
			posts.append(Transform3D(facing.scaled_local(Vector3(0.1, 1.1, 0.08)),
				at + Vector3.UP * 0.5))
			lenses.append(Transform3D(facing.scaled_local(Vector3(0.07, 0.16, 0.012)),
				at + Vector3(0, 0.92, 0) + facing.z * 0.045))
			delineator_count += 1
	var next := 0
	for index in range(_points.size()):
		if _road.sections[index] != GhatRoad.Section.VALLEY or index < next:
			continue
		next = index + _valley_step(index)
		var facing := Basis(Vector3.UP, _road.heading_at(index))
		for side_index in range(2):
			var at := _edge(index, -1.0 if side_index == 0 else 1.0, -0.3)
			if drops[side_index][index] != 0 or _kept_clear(at):
				continue
			at.y = _terrain.height_at(at.x, at.z)
			posts.append(Transform3D(facing.scaled_local(Vector3(0.1, 1.1, 0.08)),
				at + Vector3.UP * 0.5))
			lenses.append(Transform3D(facing.scaled_local(Vector3(0.07, 0.16, 0.012)),
				at + Vector3(0, 0.92, 0) + facing.z * 0.045))
			delineator_count += 1
			valley_delineators.append(at)
	var white := StandardMaterial3D.new()
	white.albedo_color = Color("e8e8e2")
	white.roughness = 0.6
	var lens := StandardMaterial3D.new()
	lens.albedo_color = Color("f4f1e6")
	lens.metallic = 0.6
	lens.roughness = 0.12
	_multimesh(_box(), posts, white, "Delineators")
	_multimesh(_box(), lenses, lens, "DelineatorReflectors")


## Samples to the next valley delineator: 200 ft on a straight, S = 3 sqrt(R - 50) ft on a curve
## of radius R ft, the curve's radius from its heading over 20 m.
func _valley_step(index: int) -> int:
	var count := _points.size()
	var turn := absf(angle_difference(_road.heading_at(posmod(index - 5, count)),
		_road.heading_at((index + 5) % count)))
	var spacing := VALLEY_TANGENT
	if turn > 0.0001:
		var radius_ft := 10.0 * GhatRoad.SPACING / turn / 0.3048
		spacing = clampf(3.0 * sqrt(maxf(radius_ft - 50.0, 0.0)) * 0.3048, VALLEY_TIGHTEST,
			VALLEY_TANGENT)
	return maxi(1, roundi(spacing / GhatRoad.SPACING))


func _kept_clear(at: Vector3) -> bool:
	for rect in _keep_clear:
		if rect.has_point(Vector2(at.x, at.z)):
			return true
	return false


func _roadside_signs() -> void:
	for limit: Array in LIMITS:
		_sign(String(limit[0]), int(limit[1]), float(limit[2]), 2.0, "regulatory", NAN,
			SHOULDER_POST, LEAN if bool(limit[3]) else 0.0)
	for index: int in DEER:
		_sign("deer_crossing", index, 1.0, 2.15, "diamond")
	_sign("mile_0", 3, 1.0, MILEPOST_HEIGHT, "milepost")
	_sign("mile_1", roundi(MILE / GhatRoad.SPACING) % _points.size(), 1.0, MILEPOST_HEIGHT,
		"milepost")


func _branches() -> void:
	for branch: Array in BRANCHES:
		var side: float = branch[1]
		var index := _clear_of_barriers(int(branch[0]), side)
		var at := _beside(index, side, float(branch[2]))
		var turn: float = _road.heading_at(index) + deg_to_rad(8.0 * side)
		_place(POLYHAVEN % ["dry_branches", "dry_branches"], "Branch",
			Transform3D(Basis(Vector3.UP, turn), at), {"kind": "branch", "index": index})


func _litter() -> void:
	var draw := RandomNumberGenerator.new()
	draw.seed = 267
	for item: Array in LITTER:
		var asset := String(item[0])
		var index := _clear_of_barriers(int(item[1]), float(item[2])) \
			if int(item[1]) != LAYBY_APEX + 2 else int(item[1])
		var at := _beside(index, float(item[2]), float(item[3]))
		var turn := Basis(Vector3.UP, draw.randf_range(0.0, TAU))
		var lying := Basis(Vector3.RIGHT, PI / 2.0) if bool(item[4]) and asset != "old_tyre" \
			else Basis.IDENTITY
		var path := TYRE if asset == "old_tyre" else POLYHAVEN % [asset, asset]
		var placed := _place(path, "Litter", Transform3D(turn * lying, at), {"kind": "litter",
			"asset": asset, "index": index})
		if asset == "wine_bottles":
			for bottle in placed.get_children():
				if not String(bottle.name).ends_with("bordeaux"):
					bottle.queue_free()
		_settle(placed, at.y)


func _layby_bin() -> void:
	var at := _beside(LAYBY_APEX, LAYBY_SIDE, 0.6)
	var bin := _place(BIN, "LaybyBin", Transform3D(Basis(Vector3.UP, _road.heading_at(
		LAYBY_APEX)), at + Vector3.UP * BIN_BASE), {"kind": "bin", "index": LAYBY_APEX})
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var round := CylinderShape3D.new()
	round.radius = 0.3
	round.height = 0.98
	shape.shape = round
	shape.position = Vector3.UP * (0.49 - BIN_BASE)
	body.add_child(shape)
	bin.add_child(body)
	var bag := _beside(LAYBY_APEX + 1, LAYBY_SIDE, 0.75)
	_place(POLYHAVEN % ["trashbag", "trashbag"], "Litter", Transform3D(Basis(Vector3.UP, 0.7),
		bag), {"kind": "litter", "asset": "trashbag", "index": LAYBY_APEX + 1})


func _viewpoint() -> void:
	var bench := (load(POLYHAVEN % [SEATING, SEATING]) as PackedScene).instantiate() as Node3D
	bench.name = "ViewpointBench"
	add_child(bench)
	for part in bench.find_children("*", "MeshInstance3D", true, false):
		if not BENCH_PARTS.has(String(part.name)):
			part.free()
	_view_item(bench, VIEW_BENCH, "bench")
	Prop.solid(bench, Vector3(-1.16, 0.45, -0.05), Vector3(2.4, 0.9, 0.7))
	var paint := Build.material(Color(0.17, 0.32, 0.22), 0.45)
	var steel := Build.material(Color(0.22, 0.23, 0.24), 0.5)
	var viewer := Node3D.new()
	viewer.name = "CoinViewer"
	add_child(viewer)
	Build.cylinder(viewer, Vector3.UP * 0.02, 0.22, 0.04, steel).name = "Base"
	Build.cylinder(viewer, Vector3.UP * 0.54, 0.07, 1.0, paint).name = "Post"
	Build.box(viewer, Vector3.UP * 1.09, Vector3(0.12, 0.1, 0.12), steel).name = "Yoke"
	Build.box(viewer, Vector3.UP * 1.26, Vector3(0.36, 0.26, 0.32), paint).name = "Head"
	for side: float in [-1.0, 1.0]:
		var lens := Build.cylinder(viewer, Vector3(side * 0.08, 1.28, 0.2), 0.055, 0.1, steel)
		lens.rotation.x = PI / 2.0
		lens.name = "LensHood"
	Build.box(viewer, Vector3(0.0, 1.31, -0.19), Vector3(0.3, 0.1, 0.08), steel).name = \
		"Eyepieces"
	Build.box(viewer, Vector3(0.0, 1.13, -0.13), Vector3(0.12, 0.1, 0.06), steel).name = "CoinBox"
	Prop.solid(viewer, Vector3.UP * 0.7, Vector3(0.4, 1.4, 0.45))
	_view_item(viewer, VIEW_VIEWER, "viewer")
	var timber := Build.material(Color(0.36, 0.27, 0.19), 0.85)
	var board := Node3D.new()
	board.name = "ViewpointBoard"
	add_child(board)
	for side: float in [-1.0, 1.0]:
		Build.box(board, Vector3(side * 0.7, 1.0, 0.0), Vector3(0.1, 2.0, 0.1), timber).name = "Post"
	Build.box(board, Vector3(0.0, 1.45, 0.0), Vector3(1.3, 0.85, 0.04), timber).name = "Board"
	Build.box(board, Vector3(0.0, 1.42, -0.022), Vector3(1.2, 0.68, 0.004), Build.material(Color(
		0.74, 0.8, 0.72), 0.8)).name = "Panel"
	Build.box(board, Vector3(0.0, 1.8, -0.023), Vector3(1.2, 0.1, 0.004), Build.material(Color(
		0.2, 0.3, 0.26), 0.8)).name = "Title"
	Build.box(board, Vector3(0.0, 2.02, 0.0), Vector3(1.6, 0.04, 0.32), timber).name = "Cap"
	Prop.solid(board, Vector3.UP * 1.0, Vector3(1.5, 2.0, 0.15))
	_view_item(board, VIEW_BOARD, "board")


## Stands `node` at `spot` (a road sample, out from the asphalt's edge) on the lay-by's open side,
## its front (+z) to the view, on the ground (the ground's body where a ray finds it), listed.
func _view_item(node: Node3D, spot: Vector2, kind: String) -> void:
	var index := int(spot.x)
	var at := _beside(index, LAYBY_SIDE, spot.y)
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 4.0, at
		+ Vector3.DOWN * 4.0, 1))
	if not hit.is_empty():
		at.y = (hit["position"] as Vector3).y
	var out := (_frame(index)["right"] as Vector3) * LAYBY_SIDE
	node.global_transform = Transform3D(Basis(Vector3.UP, atan2(out.x, out.z)), at)
	Prop.fit(node, self, at)
	roadside.append({"kind": kind, "index": index, "node": node, "at": node.global_position})


## The nearest sample to `index` with no rail or wall on `side` for 3 samples either way, so that
## nothing on the verge stands in a barrier.
func _clear_of_barriers(index: int, side: float) -> int:
	var count := _points.size()
	var flags: PackedByteArray = _barrier_sides[0 if side < 0.0 else 1]
	for reach in range(0, 60):
		for candidate: int in [posmod(index + reach, count), posmod(index - reach, count)]:
			var clear: bool = not _near_hairpin(candidate, 6) and not _road.is_layby(candidate)
			for k in range(-3, 4):
				clear = clear and flags[posmod(candidate + k, count)] == 0
			if clear:
				return candidate
	return index


## A point `out` metres beyond the asphalt's edge on `side`, on the ground.
func _beside(index: int, side: float, out: float) -> Vector3:
	var at := _points[index] + (_frame(index)["right"] as Vector3) * side \
		* (float(_road.half_widths[index]) + out)
	at.y = _terrain.height_at(at.x, at.z)
	return at


func _place(path: String, label: String, pose: Transform3D, about: Dictionary) -> Node3D:
	var model := (load(path) as PackedScene).instantiate() as Node3D
	model.name = label
	add_child(model)
	model.global_transform = pose
	about["node"] = model
	about["at"] = pose.origin
	roadside.append(about)
	return model


## `model` set down so that its lowest point touches the ground at `ground`.
func _settle(model: Node3D, ground: float) -> void:
	var lowest := INF
	for found in model.find_children("*", "MeshInstance3D", true, false):
		if found.is_queued_for_deletion():
			continue
		var mesh := found as MeshInstance3D
		lowest = minf(lowest, (mesh.global_transform * mesh.get_aabb()).position.y)
	if lowest < INF:
		model.global_position.y += ground - lowest


func _hairpin_signs() -> void:
	for run: Vector2i in _runs(func(index: int) -> bool: return _road.is_hairpin(index)):
		var turn := _turn(run)
		var radius := (run.y - run.x) * GhatRoad.SPACING / maxf(absf(turn), 0.1)
		var left := turn > 0.0
		var warn := posmod(run.x - WARNING_LEAD, _points.size())
		if _road.is_layby(run.x):
			_sign("scenic_view", posmod(warn - 10, _points.size()), 1.0, 2.2, "board")
		_sign("hairpin_left" if left else "hairpin_right", warn, 1.0, 2.15, "diamond")
		_sign("speed_15" if radius < 12.0 else "speed_20", warn, 1.0, 1.35, "plate")
		var outside := -1.0 if left else 1.0
		for index in range(run.x, run.y + 1, 4):
			_sign("chevron_left" if left else "chevron_right", index, outside, 1.3, "chevron",
				_road.heading_at(posmod(index - 8, _points.size())))


func _curve_signs() -> void:
	var sharp := func(index: int) -> bool:
		if _road.sections[index] == GhatRoad.Section.VALLEY or _near_hairpin(index, 25):
			return false
		var turn := angle_difference(_road.heading_at(posmod(index - 5, _points.size())),
			_road.heading_at((index + 5) % _points.size()))
		return absf(turn) > 10.0 * GhatRoad.SPACING / CURVE_RADIUS
	for run: Vector2i in _runs(sharp):
		var turn := _turn(run)
		var warn := posmod(run.x - WARNING_LEAD + 5, _points.size())
		if _near_hairpin(warn, 12):
			continue
		_sign("curve_left" if turn > 0.0 else "curve_right", warn, 1.0, 2.15, "diamond")
		_sign("speed_25", warn, 1.0, 1.35, "plate")


func _grade_signs() -> void:
	var first: int = _road.sections.find(GhatRoad.Section.DESCENT)
	_sign("steep_grade", first + 4, 1.0, 2.15, "diamond")
	_sign("grade_9", first + 4, 1.0, 1.35, "plate")
	_sign("low_gear", first + 22, 1.0, 1.7, "board")


func _crossing_signs(index: int) -> void:
	if index < 0:
		return
	var count := _points.size()
	for side: float in [1.0, -1.0]:
		var lead := posmod(index - int(side) * CROSSING_LEAD, count)
		var near := posmod(index - int(side) * 2, count)
		var facing := 0.0 if side > 0.0 else PI
		_sign("pedestrian", lead, side, 2.15, "diamond", _road.heading_at(lead) + facing)
		_sign("ahead", lead, side, 1.35, "plate", _road.heading_at(lead) + facing)
		_sign("pedestrian", near, side, 2.15, "diamond", _road.heading_at(near) + facing)
		_sign("arrow_down_left", near, side, 1.35, "plate", _road.heading_at(near) + facing)
	_sign("bus_stop", posmod(index + BusStop.SHELTER_AHEAD + FLAG_BEYOND, count), 1.0, 2.25,
		"flag")


func _landslide(index: int) -> void:
	var frame := _frame(index)
	var rocks := (load(ROCKS) as PackedScene).instantiate()
	var parts := rocks.find_children("*", "MeshInstance3D", true, false)
	var random := RandomNumberGenerator.new()
	random.seed = 9071
	var body := StaticBody3D.new()
	body.name = "Landslide"
	add_child(body)
	for step in range(-LANDSLIDE_LENGTH, LANDSLIDE_LENGTH + 1, 2):
		for lateral: float in [-2.6, -0.4, 1.9]:
			var at: Vector3 = _points[posmod(index + step, _points.size())] \
				+ (frame["right"] as Vector3) * (lateral + random.randf_range(-0.8, 0.8))
			var size := random.randf_range(1.6, 3.4) * (1.0 - absf(step) / 14.0)
			var rock := MeshInstance3D.new()
			rock.mesh = (parts[random.randi() % parts.size()] as MeshInstance3D).mesh
			rock.position = at + Vector3.UP * size * 0.15
			rock.rotation = Vector3(random.randf() * TAU, random.randf() * TAU, 0)
			rock.scale = Vector3.ONE * size * 1.6
			body.add_child(rock)
			var shape := CollisionShape3D.new()
			var sphere := SphereShape3D.new()
			sphere.radius = size * 0.55
			shape.shape = sphere
			shape.position = rock.position
			body.add_child(shape)
	rocks.free()
	var amber := StandardMaterial3D.new()
	amber.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amber.albedo_color = Color("ffae2b")
	for direction: int in [-1, 1]:
		var stop := posmod(index + direction * (LANDSLIDE_LENGTH + 8), _points.size())
		var heading: float = _road.heading_at(stop) + (PI if direction > 0 else 0.0)
		var facing := Basis(Vector3.UP, heading)
		for lateral: float in [-2.0, 0.0, 2.0]:
			var at := _points[stop] + (_frame(stop)["right"] as Vector3) * lateral
			var block := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(1.9, 0.8, 0.5)
			block.mesh = mesh
			block.material_override = _concrete
			block.transform = Transform3D(facing, at + Vector3.UP * 0.4)
			body.add_child(block)
			var shape := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = mesh.size
			shape.shape = box
			shape.transform = block.transform
			body.add_child(shape)
			var lamp := MeshInstance3D.new()
			var bulb := SphereMesh.new()
			bulb.radius = 0.09
			bulb.height = 0.18
			lamp.mesh = bulb
			lamp.material_override = amber
			lamp.transform = Transform3D(facing, at + Vector3.UP * 0.9)
			body.add_child(lamp)
			_flashers.append(lamp)
		_sign("road_closed", stop, 0.0, 1.35, "board", heading, 0.0)
		var warn := posmod(index + direction * 35, _points.size())
		var side := 1.0 if direction < 0 else -1.0
		_sign("landslide", warn, side, 2.15, "diamond", heading)
	var timer := Timer.new()
	timer.wait_time = 0.55
	timer.autostart = true
	timer.timeout.connect(_flash)
	add_child(timer)


func _flash() -> void:
	for lamp in _flashers:
		lamp.visible = not lamp.visible


func _mirrors() -> void:
	var tightest := {}
	for run: Vector2i in _runs(func(index: int) -> bool: return _road.is_hairpin(index)):
		var turn := _turn(run)
		var radius := (run.y - run.x) * GhatRoad.SPACING / maxf(absf(turn), 0.1)
		var key: int = _road.sections[run.x]
		if not tightest.has(key) or radius < tightest[key][1]:
			tightest[key] = [run, radius, turn]
	var orange := StandardMaterial3D.new()
	orange.albedo_color = Color("e8601c")
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("c9cfd2")
	glass.metallic = 1.0
	glass.roughness = 0.04
	for key in tightest:
		var run: Vector2i = tightest[key][0]
		var apex := (run.x + run.y) / 2
		var outside := -1.0 if tightest[key][2] > 0.0 else 1.0
		var at := _edge(apex, outside, -1.2)
		at.y = _terrain.height_at(at.x, at.z)
		var holder := Node3D.new()
		holder.name = "ConvexMirror"
		add_child(holder)
		holder.transform = Transform3D(Basis(Vector3.UP, _road.heading_at(run.x)), at)
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.04
		pole_mesh.bottom_radius = 0.04
		pole_mesh.height = 2.7
		pole.mesh = pole_mesh
		pole.material_override = _steel
		pole.position = Vector3(0, 1.35, 0)
		holder.add_child(pole)
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.40
		torus.outer_radius = 0.47
		ring.mesh = torus
		ring.material_override = orange
		ring.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 2.75, 0.04))
		holder.add_child(ring)
		var dome := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.42
		sphere.height = 0.84
		dome.mesh = sphere
		dome.material_override = glass
		dome.transform = Transform3D(Basis.IDENTITY.scaled_local(Vector3(1.0, 1.0, 0.22)),
			Vector3(0, 2.75, 0.02))
		holder.add_child(dome)
		mirror_count += 1


func _sign(kind: String, index: int, side: float, height: float, shape: String,
		heading: float = NAN, offset: float = SHOULDER_POST, lean: float = 0.0) -> void:
	var at := _edge(index, side, -offset) if side != 0.0 else _points[index]
	at.y = _terrain.height_at(at.x, at.z) if side != 0.0 else _points[index].y
	var facing := Basis(Vector3.UP, _road.heading_at(index) if is_nan(heading) else heading)
	if lean != 0.0:
		facing = facing.rotated(facing.z.normalized(), lean)
	var size: float = FACE_SIZE[shape]
	if not _faces.has(kind):
		var poses: Array[Transform3D] = []
		_faces[kind] = poses
		_shapes[kind] = shape
	_faces[kind].append(Transform3D(facing.scaled_local(Vector3(size, size, 1.0)),
		at + Vector3.UP * height + facing.z * 0.05))
	if side != 0.0 and shape != "plate":
		_posts.append(Transform3D(facing.scaled_local(Vector3(0.07, height + 0.3, 0.07)),
			at + Vector3.UP * (height + 0.3) * 0.5))
	signs.append({"kind": kind, "at": at, "index": index})


func _build_signs() -> void:
	for kind: String in _faces:
		var face := StandardMaterial3D.new()
		face.albedo_texture = SIGNS
		face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		face.alpha_scissor_threshold = 0.5
		face.albedo_color = Color(0.55, 0.55, 0.55)
		face.roughness = 0.6
		var cell: int = CELLS[kind]
		var rows := float(SIGNS.get_height() * ATLAS_COLUMNS) / SIGNS.get_width()
		face.uv1_scale = Vector3(1.0 / ATLAS_COLUMNS, 1.0 / rows, 1.0)
		face.uv1_offset = Vector3(float(cell % ATLAS_COLUMNS) / ATLAS_COLUMNS,
			float(cell / ATLAS_COLUMNS) / rows, 0.0)
		var quad := QuadMesh.new()
		var back := StandardMaterial3D.new()
		back.albedo_color = Color("50565a")
		back.metallic = 0.3
		back.roughness = 0.75
		quad.material = face
		_multimesh(quad, _faces[kind], null, "Sign_" + kind)
		var diamond: bool = _shapes[kind] == "diamond"
		var backs: Array[Transform3D] = []
		for pose: Transform3D in _faces[kind]:
			var turned := pose.basis.rotated(pose.basis.y.normalized(), PI)
			if diamond:
				turned = turned.rotated(turned.z.normalized(), PI / 4)
			backs.append(Transform3D(turned, pose.origin - pose.basis.z.normalized() * 0.012))
		var back_quad := QuadMesh.new()
		back_quad.material = back
		back_quad.size = BACK_SIZE.get(_shapes[kind], Vector2(0.9, 0.56))
		_multimesh(back_quad, backs, null, "SignBack_" + kind)
	_multimesh(_box(), _posts, _steel, "Posts")


func _rail_mesh() -> ArrayMesh:
	var profile := PackedVector2Array()
	var normals := PackedVector2Array()
	for step in range(RAIL_STEPS + 1):
		var y := lerpf(-RAIL_HALF_HEIGHT, RAIL_HALF_HEIGHT, float(step) / RAIL_STEPS)
		var phase := PI * absf(y) / RAIL_HALF_HEIGHT
		profile.append(Vector2(-RAIL_DEPTH * sin(phase) * sin(phase), y))
		var slope := -RAIL_DEPTH * sin(2.0 * phase) * PI / RAIL_HALF_HEIGHT * signf(y)
		normals.append(Vector2(-1.0, slope).normalized())
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(RAIL_STEPS):
		for corner: Vector2i in [Vector2i(0, -1), Vector2i(1, -1), Vector2i(0, 1), Vector2i(0, 1),
				Vector2i(1, -1), Vector2i(1, 1)]:
			var point := profile[index + corner.x]
			var normal := normals[index + corner.x]
			tool.set_normal(Vector3(normal.x, normal.y, 0.0))
			tool.set_uv(Vector2(corner.y * 0.5, point.y))
			tool.add_vertex(Vector3(point.x, point.y, corner.y * 0.5))
	return tool.commit()


func _rail_hardware(drops: Array[PackedByteArray]) -> void:
	var blocks: Array[Transform3D] = []
	var reflectors: Array[Transform3D] = []
	var heads: Array[Transform3D] = []
	var markers := {-1.0: [] as Array[Transform3D], 1.0: [] as Array[Transform3D]}
	var count := _points.size()
	for side_index in range(2):
		var side := -1.0 if side_index == 0 else 1.0
		var flags: PackedByteArray = drops[side_index]
		var railed := func(index: int) -> bool:
			return flags[index] != 0 and flags[(index + 1) % count] != 0 and not _stone_here(index)
		for run: Vector2i in _runs(railed):
			var line := PackedVector3Array()
			for index in range(run.x, run.y + 2):
				line.append(_edge(index % count, side, RAIL_INSET))
			var travelled := 0.0
			var next_post := POST_SPACING * 0.5
			var placed := 0
			for segment in range(line.size() - 1):
				var length := line[segment].distance_to(line[segment + 1])
				var outward := (_frame((run.x + segment) % count)["right"] as Vector3) * side
				var upright := Basis(outward, Vector3.UP, outward.cross(Vector3.UP))
				while next_post <= travelled + length:
					var at := line[segment].lerp(line[segment + 1], (next_post - travelled) / length)
					_posts.append(Transform3D(upright.scaled_local(POST), at + outward
						* (BLOCKOUT.x + POST.x * 0.5) + Vector3.UP * (POST_TOP - POST.y * 0.5)))
					blocks.append(Transform3D(upright.scaled_local(BLOCKOUT), at + outward
						* BLOCKOUT.x * 0.5 + Vector3.UP * (RAIL_CENTRE + RAIL_HALF_HEIGHT
						- BLOCKOUT.y * 0.5 - 0.01)))
					if placed % REFLECTOR_EVERY == REFLECTOR_EVERY / 2:
						reflectors.append(Transform3D(upright.scaled_local(REFLECTOR), at
							+ outward * 0.12 + Vector3.UP * (RAIL_CENTRE + RAIL_HALF_HEIGHT
							+ 0.02 + REFLECTOR.y * 0.5)))
					placed += 1
					next_post += POST_SPACING
				travelled += length
			for end: Array in [[line[0], line[0] - line[1], run.x],
					[line[line.size() - 1], line[line.size() - 1] - line[line.size() - 2],
					run.y]]:
				var away := Vector3((end[1] as Vector3).x, 0.0, (end[1] as Vector3).z).normalized()
				var outward := (_frame(end[2] % count)["right"] as Vector3) * side
				var head := (end[0] as Vector3) + away * (TERMINAL.z * 0.5 - 0.12) \
					- outward * RAIL_DEPTH * 0.5 + Vector3.UP * RAIL_CENTRE
				heads.append(Transform3D(Basis(outward, Vector3.UP, outward.cross(Vector3.UP))
					.scaled_local(TERMINAL), head))
				var across := Vector3.UP.cross(away)
				var slope := -signf(across.dot(-outward))
				markers[slope].append(Transform3D(Basis(across, Vector3.UP, away),
					head + away * (TERMINAL.z * 0.5 + 0.004)))
	var timber := StandardMaterial3D.new()
	timber.albedo_color = TIMBER
	timber.roughness = 0.6
	_multimesh(_box(), blocks, timber, "RailBlockouts")
	_multimesh(_box(), reflectors, _retro(SHEETING_WHITE), "RailReflectors")
	_multimesh(_box(), heads, _steel, "RailTerminals")
	for slope: float in markers:
		var face := QuadMesh.new()
		face.size = MARKER
		_multimesh(face, markers[slope], _retro(SHEETING_YELLOW, slope),
			"TerminalMarkers" + ("Left" if slope < 0.0 else "Right"))


func _retro(colour: Color, stripe_slope: float = 0.0) -> ShaderMaterial:
	var sheet := ShaderMaterial.new()
	sheet.shader = RETROREFLECTOR
	sheet.set_shader_parameter("sheeting", colour)
	if stripe_slope != 0.0:
		sheet.set_shader_parameter("stripe_width", STRIPE)
		sheet.set_shader_parameter("stripe_slope", stripe_slope)
	return sheet


func _patina() -> NoiseTexture2D:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.03
	noise.fractal_octaves = 4
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.45, 0.45, 0.45))
	ramp.set_color(1, Color.WHITE)
	var patina := NoiseTexture2D.new()
	patina.width = 256
	patina.height = 256
	patina.seamless = true
	patina.noise = noise
	patina.color_ramp = ramp
	return patina


func _box() -> BoxMesh:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	return box


func _stone() -> StandardMaterial3D:
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = load(STONE % "diff")
	stone.normal_enabled = true
	stone.normal_texture = load(STONE % "nor_gl")
	stone.roughness_texture = load(STONE % "arm")
	stone.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	stone.albedo_color = Color(0.42, 0.42, 0.4)
	stone.uv1_triplanar = true
	stone.uv1_world_triplanar = true
	stone.uv1_scale = Vector3.ONE * 0.8
	return stone


func _multimesh(mesh: Mesh, poses: Array[Transform3D], surface: Material, label: String) -> void:
	if poses.is_empty():
		return
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = poses.size()
	for index in range(poses.size()):
		multimesh.set_instance_transform(index, poses[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = label
	instance.multimesh = multimesh
	if surface:
		instance.material_override = surface
	add_child(instance)


func _frame(index: int) -> Dictionary:
	var here := _points[index]
	var ahead := _points[(index + 1) % _points.size()] - here
	var forward := Vector3(ahead.x, 0.0, ahead.z).normalized()
	return {"here": here, "forward": forward, "right": forward.cross(Vector3.UP)}


func _edge(index: int, side: float, inset: float) -> Vector3:
	var reach: float = _road.half_widths[index] + GhatRoad.VERGE - inset
	return _points[index] + (_frame(index)["right"] as Vector3) * side * reach


func _stone_here(index: int) -> bool:
	return _near_hairpin(index, 4) or _road.is_layby(index)


func _near_hairpin(index: int, reach: int) -> bool:
	for offset in range(-reach, reach + 1):
		if _road.is_hairpin(posmod(index + offset, _points.size())):
			return true
	return false


func _outer_side(index: int) -> float:
	var turn := angle_difference(_road.heading_at(posmod(index - 6, _points.size())),
		_road.heading_at((index + 6) % _points.size()))
	return -1.0 if turn > 0.0 else 1.0


func _turn(run: Vector2i) -> float:
	var total := 0.0
	for index in range(run.x, run.y):
		total += angle_difference(_road.heading_at(index), _road.heading_at(index + 1))
	return total


func _runs(test: Callable) -> Array[Vector2i]:
	var runs: Array[Vector2i] = []
	var start := -1
	for index in range(_points.size()):
		var inside: bool = test.call(index)
		if inside and start < 0:
			start = index
		elif not inside and start >= 0:
			runs.append(Vector2i(start, index - 1))
			start = -1
	if start >= 0:
		runs.append(Vector2i(start, _points.size() - 1))
	return runs


func _nearest(at: Vector2) -> int:
	var best := 0
	for index in range(_points.size()):
		if Vector2(_points[index].x, _points[index].z).distance_squared_to(at) \
				< Vector2(_points[best].x, _points[best].z).distance_squared_to(at):
			best = index
	return best
