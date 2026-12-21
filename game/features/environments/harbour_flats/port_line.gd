extends Node3D
## The port line (rework Plan C part 4; spec §6.4 step 5, §9.4: "Back lots, port rail crossing ...
## a freight train, barriers, signals, the bell"). One track along z = LINE_Z: from deep in the rim
## (TUNNEL_FROM) out of a concrete portal (PORTAL_X) through a cut between retaining walls to the
## flats, over the coastal road and the back lane at level crossings (CROSSINGS), to a buffer stop
## in the port's yard (BUFFER_X), a second yard track beside it. Ballast, concrete sleepers and
## rails 0.2 m high; the bed is a kerb a van can't drive over but at the crossings, whose concrete
## panels it climbs on short ramps. Each crossing has a mast either side, by the lane coming
## towards it, with a crossbuck, two red lamps each way that flash alternately, and an arm over
## that lane; a bell on one mast. Warned (`set_warning`, the train's alone), the lamps flash and the
## bell rings; the arms start down GATE_DELAY later and are down GATE_LOWER after; the warning off,
## the bell stops and the arms rise in GATE_RAISE, the lamps flashing until they are up. An arm a
## van drives through breaks off, as a real one does, until `restore`. Claude Code's layout and
## numbers, drafts for the author's look.

const Build = preload("res://shared/components/mesh_builder.gd")
const BELL = preload("res://features/audio/intercept/crossing_bell.wav")
const LINE_Z := -10.0
const TUNNEL_FROM := 440.0
const PORTAL_X := 703.4
const TUNNEL_DEEP := 24.0
const BUFFER_X := 1255.0
const CROSSINGS: Array[float] = [726.0, 786.0]
## Each crossing's road: its half width (m), the coastal road's and the back lane's.
const ROAD_HALVES: Array[float] = [3.3, 3.0]
## The flats' top (harbour_flats.gd's LAND_TOP); the rails' top above it; the gauge.
const GROUND := -0.12
const RAIL_TOP := 0.2
const GAUGE := 1.435
## How far back from the track's middle a car stops for a crossing.
const STOP_BACK := 8.0
## The cut through the rim from the portal's face to its toe; its walls' faces (z).
const CUT := Rect2(703.4, -14.0, 14.6, 8.0)
const PORTAL_OPENING := Vector2(5.0, 5.6)
const YARD_Z := -14.5
const YARD_FROM := 930.0
const YARD_TO := 1240.0
## The lamps' full cycle, one side then the other (s): about 50 flashes a minute each side.
const FLASH_PERIOD := 1.2
const GATE_DELAY := 3.0
const GATE_LOWER := 8.0
const GATE_RAISE := 6.0
const PANEL_HALF := 1.7
const RAMP := 3.5
const MAST_OUT := 1.4
const MAST_BACK := 3.6
const SLEEPER_EVERY := 0.6
const RED := Color(1.0, 0.08, 0.04)

var crossings: Array = []
var _body: StaticBody3D
var _concrete: Material
var _concrete_both: StandardMaterial3D
var _steel: StandardMaterial3D
var _head: StandardMaterial3D
var _ballast: StandardMaterial3D
var _sleeper: StandardMaterial3D
var _dark: StandardMaterial3D
var _white: StandardMaterial3D
var _red_paint: StandardMaterial3D
var _black: StandardMaterial3D


## Builds it on the flats: `concrete` and `metal` the world's, `rim_height` (x, z) the rim's surface
## where the cut and the portal meet it.
func build(concrete: Material, metal: Material, rim_height: Callable) -> void:
	_concrete = concrete
	_materials(metal)
	_body = StaticBody3D.new()
	_body.name = "PortLineBody"
	add_child(_body)
	var from := PORTAL_X - TUNNEL_DEEP
	_track(Vector3(from, 0.0, LINE_Z), Vector3(BUFFER_X + 3.0, 0.0, LINE_Z), true)
	_yard()
	_portal(rim_height)
	for index in range(CROSSINGS.size()):
		_crossing(index)
	_buffer_stop(Vector3(BUFFER_X + 3.0, 0.0, LINE_Z))
	_buffer_stop(Vector3(YARD_TO + 3.0, 0.0, YARD_Z))


func point_at(along: float) -> Vector3:
	return Vector3(TUNNEL_FROM + along, GROUND + RAIL_TOP, LINE_Z)


func along_of(x: float) -> float:
	return x - TUNNEL_FROM


func length() -> float:
	return BUFFER_X - TUNNEL_FROM


func set_warning(index: int, on: bool) -> void:
	var crossing: Dictionary = crossings[index]
	if bool(crossing["warning"]) == on:
		return
	crossing["warning"] = on
	crossing["since"] = 0.0
	var bell := crossing["bell"] as AudioStreamPlayer3D
	if on:
		bell.play()
		crossing["clock"] = 0.0
		_light(crossing, 1)
	else:
		bell.stop()


func warning(index: int) -> bool:
	return bool(crossings[index]["warning"])


func gates_down(index: int) -> bool:
	for arm: Dictionary in crossings[index]["arms"]:
		if not bool(arm["broken"]) and float(arm["down"]) < 0.999:
			return false
	return true


func gates_up(index: int) -> bool:
	for arm: Dictionary in crossings[index]["arms"]:
		if not bool(arm["broken"]) and float(arm["down"]) > 0.001:
			return false
	return true


func arms_broken(index: int) -> int:
	var count := 0
	for arm: Dictionary in crossings[index]["arms"]:
		if bool(arm["broken"]):
			count += 1
	return count


## Which lamps are lit at crossing `index`: 1 one side, 2 the other, 0 none.
func lamps_lit(index: int) -> int:
	return int(crossings[index]["lit"])


func bell_playing(index: int) -> bool:
	return (crossings[index]["bell"] as AudioStreamPlayer3D).playing


## Every warning off, the lamps dark, every arm whole and up.
func restore() -> void:
	for index in range(crossings.size()):
		set_warning(index, false)
		var crossing: Dictionary = crossings[index]
		for arm: Dictionary in crossing["arms"]:
			arm["broken"] = false
			arm["down"] = 0.0
			(arm["whole"] as Node3D).visible = true
			_pose(arm)
		_light(crossing, 0)


func _physics_process(delta: float) -> void:
	for crossing: Dictionary in crossings:
		var on := bool(crossing["warning"])
		crossing["since"] = float(crossing["since"]) + delta
		var moving := false
		for arm: Dictionary in crossing["arms"]:
			var down := float(arm["down"])
			if on and float(crossing["since"]) >= GATE_DELAY:
				down = minf(down + delta / GATE_LOWER, 1.0)
			elif not on:
				down = maxf(down - delta / GATE_RAISE, 0.0)
			moving = moving or (not bool(arm["broken"]) and down > 0.0)
			if down != float(arm["down"]):
				arm["down"] = down
				_pose(arm)
		var flashing := on or moving
		crossing["clock"] = float(crossing["clock"]) + delta if flashing else 0.0
		var side := 0
		if flashing:
			side = 1 if fmod(float(crossing["clock"]), FLASH_PERIOD) < FLASH_PERIOD / 2.0 else 2
		if side != int(crossing["lit"]):
			_light(crossing, side)


func _light(crossing: Dictionary, side: int) -> void:
	crossing["lit"] = side
	var lenses: Array = crossing["lenses"]
	for index in range(2):
		var lens := lenses[index] as StandardMaterial3D
		var lit := side == index + 1
		lens.emission_energy_multiplier = 6.0 if lit else 0.0
		lens.albedo_color = RED if lit else Color(0.25, 0.03, 0.02)
	(crossing["glow"] as OmniLight3D).light_energy = 0.0 if side == 0 else 0.9


func _pose(arm: Dictionary) -> void:
	var pivot := arm["pivot"] as Node3D
	pivot.rotation.z = float(arm["up_turn"]) * (1.0 - float(arm["down"]))


func _break(body: Node3D, arm: Dictionary) -> void:
	if bool(arm["broken"]) or float(arm["down"]) < 0.5 or body.get("occupied") == null:
		return
	arm["broken"] = true
	(arm["whole"] as Node3D).visible = false


func _materials(metal: Material) -> void:
	_concrete_both = _concrete.duplicate() as StandardMaterial3D if _concrete is StandardMaterial3D \
		else Build.material(Color("4b5254"))
	_concrete_both.cull_mode = BaseMaterial3D.CULL_DISABLED
	_steel = metal.duplicate() as StandardMaterial3D if metal is StandardMaterial3D \
		else Build.material(Color("343d43"), 0.48)
	_head = Build.material(Color(0.62, 0.6, 0.58), 0.28)
	_head.metallic = 0.85
	_ballast = Build.material(Color(0.3, 0.29, 0.27), 1.0)
	_sleeper = Build.material(Color(0.47, 0.46, 0.44), 0.9)
	_dark = Build.material(Color(0.05, 0.05, 0.05), 0.95)
	_white = Build.material(Color(0.92, 0.92, 0.9), 0.6)
	_red_paint = Build.material(Color(0.72, 0.05, 0.04), 0.6)
	_black = Build.material(Color(0.03, 0.03, 0.03), 0.7)


## A track from `from` to `to` (on the flats, x rising): ballast, sleepers, rails; its bed solid
## but at the crossings (`main`: this is the line the crossings are on).
func _track(from: Vector3, to: Vector3, main: bool) -> void:
	var along := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var length := along.length()
	var ahead := along / length
	var basis := Basis(ahead, Vector3.UP, ahead.cross(Vector3.UP))
	var middle := (from + to) / 2.0
	var bed := MeshInstance3D.new()
	bed.name = "Ballast"
	bed.mesh = _bed_mesh(length)
	bed.material_override = _ballast
	bed.transform = Transform3D(basis, Vector3(middle.x, GROUND, middle.z))
	add_child(bed)
	var sleepers := MultiMesh.new()
	sleepers.transform_format = MultiMesh.TRANSFORM_3D
	var slab := BoxMesh.new()
	slab.size = Vector3(0.25, 0.14, 2.6)
	sleepers.mesh = slab
	var count := int(length / SLEEPER_EVERY)
	sleepers.instance_count = count
	for index in range(count):
		var at := from + ahead * (SLEEPER_EVERY * (index + 0.5))
		sleepers.set_instance_transform(index, Transform3D(basis, Vector3(at.x, GROUND - 0.02,
			at.z)))
	var row := MultiMeshInstance3D.new()
	row.name = "Sleepers"
	row.multimesh = sleepers
	row.material_override = _sleeper
	add_child(row)
	for side in [-1.0, 1.0]:
		var offset: Vector3 = basis.z * side * (GAUGE / 2.0 + 0.035)
		var pieces := ceili(length / 60.0)
		for piece in range(pieces):
			var a := from + ahead * (length * piece / pieces) + offset
			var b := from + ahead * (length * (piece + 1) / pieces) + offset
			var rail := Build.box(self, Vector3((a.x + b.x) / 2.0, GROUND + RAIL_TOP - 0.08,
				(a.z + b.z) / 2.0), Vector3(a.distance_to(b), 0.15, 0.07), _steel)
			rail.basis = basis
			rail.name = "Rail"
			var top := Build.box(self, Vector3((a.x + b.x) / 2.0, GROUND + RAIL_TOP - 0.002,
				(a.z + b.z) / 2.0), Vector3(a.distance_to(b), 0.006, 0.066), _head)
			top.basis = basis
			top.name = "RailHead"
	var spans: Array = [[from.x, to.x]]
	if main:
		spans = []
		var start := maxf(from.x, CUT.position.x)
		for index in range(CROSSINGS.size()):
			var half := ROAD_HALVES[index] + 1.0
			spans.append([start, CROSSINGS[index] - half])
			start = CROSSINGS[index] + half
		spans.append([start, to.x])
	for span: Array in spans:
		var a: float = span[0]
		var b: float = span[1]
		if b - a < 0.5:
			continue
		var shape := BoxShape3D.new()
		shape.size = Vector3(b - a, 0.3, 3.2)
		var solid := CollisionShape3D.new()
		solid.shape = shape
		var z_at := from.z + (to.z - from.z) * (((a + b) / 2.0 - from.x) / (to.x - from.x))
		solid.transform = Transform3D(basis, Vector3((a + b) / 2.0, GROUND + RAIL_TOP - 0.15,
			z_at))
		_body.add_child(solid)


## The ballast's section, `length` long down its x: 3.2 m wide on top, 4.2 m at its foot.
func _bed_mesh(length: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := length / 2.0
	var section := [Vector2(-2.1, -0.01), Vector2(-1.6, 0.045), Vector2(1.6, 0.045),
		Vector2(2.1, -0.01)]
	for index in range(section.size() - 1):
		var p: Vector2 = section[index]
		var q: Vector2 = section[index + 1]
		var corners := [Vector3(-half, p.y, p.x), Vector3(half, p.y, p.x), Vector3(-half, q.y, q.x),
			Vector3(half, q.y, q.x)]
		for corner in [0, 1, 2, 2, 1, 3]:
			var at: Vector3 = corners[corner]
			tool.set_uv(Vector2(at.x, at.z))
			tool.add_vertex(at)
	tool.generate_normals()
	return tool.commit()


func _yard() -> void:
	var turn_from := Vector3(YARD_FROM - 30.0, 0.0, LINE_Z)
	var turn_to := Vector3(YARD_FROM, 0.0, YARD_Z)
	_track(turn_from, turn_to, false)
	_track(turn_to, Vector3(YARD_TO + 3.0, 0.0, YARD_Z), false)


## The portal in the rim: a headwall with its opening, the tunnel's walls, roof and dark back, and
## the cut's retaining walls out to the rim's toe, their tops on the rim's surface.
func _portal(rim_height: Callable) -> void:
	var opening := PORTAL_OPENING
	var face_x := PORTAL_X - 0.5
	var top := GROUND + 8.1
	var low := LINE_Z - opening.x / 2.0
	var high := LINE_Z + opening.x / 2.0
	var lintel := GROUND + opening.y
	_solid_box(Vector3(face_x, (GROUND + top) / 2.0, (LINE_Z - 7.0 + low) / 2.0),
		Vector3(1.0, top - GROUND, low - (LINE_Z - 7.0)), _concrete, "PortalPier")
	_solid_box(Vector3(face_x, (GROUND + top) / 2.0, (high + LINE_Z + 7.0) / 2.0),
		Vector3(1.0, top - GROUND, LINE_Z + 7.0 - high), _concrete, "PortalPier")
	_solid_box(Vector3(face_x, (lintel + top) / 2.0, LINE_Z), Vector3(1.0, top - lintel,
		opening.x), _concrete, "PortalLintel")
	_solid_box(Vector3(face_x + 0.1, top + 0.15, LINE_Z), Vector3(1.4, 0.3, 14.4), _concrete,
		"PortalCoping")
	var back := PORTAL_X - TUNNEL_DEEP
	var inside := (back + PORTAL_X - 1.0) / 2.0
	var deep := PORTAL_X - 1.0 - back
	for z in [low - 0.2, high + 0.2]:
		_solid_box(Vector3(inside, (GROUND + lintel) / 2.0, z), Vector3(deep, lintel - GROUND,
			0.4), _dark, "TunnelWall")
	_solid_box(Vector3(inside, lintel + 0.3, LINE_Z), Vector3(deep, 0.6, opening.x + 0.8), _dark,
		"TunnelRoof")
	_solid_box(Vector3(back - 0.2, (GROUND + lintel) / 2.0, LINE_Z), Vector3(0.4, lintel - GROUND,
		opening.x), _black, "TunnelBack")
	for z in [CUT.position.y + 0.5, CUT.end.y - 0.5]:
		var outer: float = CUT.position.y if z < LINE_Z else CUT.end.y
		_cut_wall(z, outer, rim_height)


## A retaining wall 1 m thick along the cut at `z`, its top on the rim's surface along `outer`.
func _cut_wall(z: float, outer: float, rim_height: Callable) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	var steps := 12
	var x0 := CUT.position.x
	var x1 := CUT.end.x
	var tops: Array[float] = []
	for step in range(steps + 1):
		var x := lerpf(x0, x1, float(step) / steps)
		tops.append(maxf(float(rim_height.call(x, outer)) + 0.25, GROUND + 0.5))
	for step in range(steps):
		var xa := lerpf(x0, x1, float(step) / steps)
		var xb := lerpf(x0, x1, float(step + 1) / steps)
		for side in [z - 0.5, z + 0.5]:
			var quad := [Vector3(xa, GROUND, side), Vector3(xb, GROUND, side),
				Vector3(xa, tops[step], side), Vector3(xb, tops[step + 1], side)]
			for corner in [0, 2, 1, 1, 2, 3]:
				tool.add_vertex(quad[corner])
				faces.append(quad[corner])
		var lid := [Vector3(xa, tops[step], z - 0.5), Vector3(xb, tops[step + 1], z - 0.5),
			Vector3(xa, tops[step], z + 0.5), Vector3(xb, tops[step + 1], z + 0.5)]
		for corner in [0, 2, 1, 1, 2, 3]:
			tool.add_vertex(lid[corner])
	var end := [Vector3(x1, GROUND, z - 0.5), Vector3(x1, GROUND, z + 0.5),
		Vector3(x1, tops[steps], z - 0.5), Vector3(x1, tops[steps], z + 0.5)]
	for corner in [0, 2, 1, 1, 2, 3]:
		tool.add_vertex(end[corner])
	tool.generate_normals()
	var wall := MeshInstance3D.new()
	wall.name = "CutWall"
	wall.mesh = tool.commit()
	wall.material_override = _concrete_both
	add_child(wall)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	shape.backface_collision = true
	var solid := CollisionShape3D.new()
	solid.shape = shape
	_body.add_child(solid)


## Crossing `index`: its panels and ramps, its two masts and arms, its bell and glow.
func _crossing(index: int) -> void:
	var x := CROSSINGS[index]
	var half := ROAD_HALVES[index]
	var root := Node3D.new()
	root.name = "Crossing%d" % (index + 1)
	add_child(root)
	_panel(root, x, half)
	var lenses: Array = [Build.luminous(RED, 0.0), Build.luminous(RED, 0.0)]
	var crossing := {"warning": false, "since": 0.0, "clock": 0.0, "lit": 0, "arms": [],
		"lenses": lenses}
	for side in [1.0, -1.0]:
		var mast := Vector3(x + side * (half + MAST_OUT), GROUND, LINE_Z + side * MAST_BACK)
		_mast(root, mast, side, lenses)
		crossing["arms"].append(_arm(root, mast, side, half))
	var bell := AudioStreamPlayer3D.new()
	var looped := BELL.duplicate() as AudioStreamWAV
	looped.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looped.loop_begin = 0
	looped.loop_end = roundi(looped.get_length() * looped.mix_rate)
	bell.stream = looped
	bell.unit_size = 6.0
	bell.max_distance = 220.0
	bell.position = Vector3(x + half + MAST_OUT, GROUND + 4.5, LINE_Z + MAST_BACK)
	root.add_child(bell)
	crossing["bell"] = bell
	var glow := OmniLight3D.new()
	glow.light_color = RED
	glow.omni_range = 9.0
	glow.light_energy = 0.0
	glow.shadow_enabled = false
	glow.position = Vector3(x, GROUND + 3.0, LINE_Z)
	root.add_child(glow)
	crossing["glow"] = glow
	crossings.append(crossing)
	_light(crossing, 0)


## The crossing's concrete panels between and beside the rails, flush with their tops, and a ramp
## up to them each way from just under the ground (so a van's body slides onto it, no edge to stop
## it); solid, so a van climbs them.
func _panel(root: Node3D, x: float, half: float) -> void:
	var wide := half + 1.0
	var top := GROUND + RAIL_TOP
	var road := GROUND - 0.06
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	var rows := [[LINE_Z - PANEL_HALF - RAMP, road], [LINE_Z - PANEL_HALF, top],
		[LINE_Z + PANEL_HALF, top], [LINE_Z + PANEL_HALF + RAMP, road]]
	for index in range(rows.size() - 1):
		var a: Array = rows[index]
		var b: Array = rows[index + 1]
		var quad := [Vector3(x - wide, a[1], a[0]), Vector3(x + wide, a[1], a[0]),
			Vector3(x - wide, b[1], b[0]), Vector3(x + wide, b[1], b[0])]
		for corner in [0, 1, 2, 2, 1, 3]:
			var at: Vector3 = quad[corner]
			tool.set_uv(Vector2(at.x, at.z))
			tool.add_vertex(at)
			faces.append(at)
	tool.generate_normals()
	var panels := MeshInstance3D.new()
	panels.name = "CrossingPanels"
	panels.mesh = tool.commit()
	panels.material_override = _concrete
	root.add_child(panels)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	shape.backface_collision = true
	var solid := CollisionShape3D.new()
	solid.shape = shape
	_body.add_child(solid)
	for side in [-1.0, 1.0]:
		var gap := Build.box(root, Vector3(x, top + 0.001, LINE_Z + side * (GAUGE / 2.0 - 0.04)),
			Vector3(wide * 2.0, 0.002, 0.07), _black)
		gap.name = "Flangeway"


## A mast by the lane coming towards the crossing from `side` (1 from the south, -1 from the
## north): pole, crossbuck, the light bar with two lamps each way.
func _mast(root: Node3D, at: Vector3, side: float, lenses: Array) -> void:
	var pole := Build.cylinder(root, at + Vector3.UP * 2.3, 0.06, 4.6, _steel)
	pole.name = "MastPole"
	for blade_index in range(2):
		var turn := PI / 4.0 if blade_index == 0 else -PI / 4.0
		var blade := Build.box(root, at + Vector3(0.0, 4.05, side * 0.08), Vector3(1.22, 0.23,
			0.02), _white)
		blade.rotation = Vector3(0.0, 0.0, turn)
		blade.name = "Crossbuck"
		var words := Build.text(root, "RAILROAD" if blade_index == 0 else "CROSSING", at
			+ Vector3(0.0, 4.05, side * (0.08 + 0.012 + blade_index * 0.004)), 12,
			Color(0.05, 0.05, 0.05))
		words.rotation = Vector3(0.0, 0.0 if side > 0.0 else PI, turn * side)
		words.name = "CrossbuckWords"
	var bar := Build.box(root, at + Vector3(0.0, 3.0, 0.0), Vector3(1.05, 0.08, 0.08), _steel)
	bar.name = "LightBar"
	for face in [1.0, -1.0]:
		for lamp in range(2):
			var place := at + Vector3((lamp * 2 - 1) * 0.38, 3.0, face * 0.14)
			var plate := Build.cylinder(root, place, 0.3, 0.03, _black)
			plate.rotation.x = PI / 2.0
			plate.name = "LampBack"
			var lens := Build.cylinder(root, place + Vector3(0.0, 0.0, face * 0.03), 0.15, 0.03,
				lenses[lamp])
			lens.rotation.x = PI / 2.0
			lens.name = "Lamp"


## The arm over the lane coming from `side`, on its pivot by the mast: striped red and white, three
## lamps along it, a counterweight behind; up, it stands; down, it lies over the lane to the road's
## middle. A body box along it finds the van that drives through it.
func _arm(root: Node3D, mast: Vector3, side: float, half: float) -> Dictionary:
	var pivot := Node3D.new()
	pivot.name = "ArmPivot"
	pivot.position = mast + Vector3(-side * 0.35, 1.0, 0.0)
	root.add_child(pivot)
	Build.box(root, mast + Vector3(-side * 0.35, 0.55, 0.0), Vector3(0.45, 1.1, 0.45),
		_steel).name = "GateMechanism"
	var reach := half + MAST_OUT - 0.35
	var whole := Node3D.new()
	whole.name = "Arm"
	pivot.add_child(whole)
	var pieces := ceili(reach / 0.45)
	for piece in range(pieces):
		var length := minf(0.45, reach - piece * 0.45)
		Build.box(whole, Vector3(-side * (piece * 0.45 + length / 2.0), 0.0, 0.0),
			Vector3(length, 0.1, 0.08), _red_paint if piece % 2 == 0 else _white)
	for share in [0.3, 0.65, 0.97]:
		Build.box(whole, Vector3(-side * reach * share, 0.08, 0.0), Vector3(0.1, 0.06, 0.1),
			Build.luminous(RED, 1.5))
	Build.box(pivot, Vector3(side * 0.35, 0.0, 0.0), Vector3(0.7, 0.12, 0.1), _steel)
	Build.box(pivot, Vector3(side * 0.65, 0.0, 0.0), Vector3(0.25, 0.3, 0.2), _black)
	var area := Area3D.new()
	area.name = "ArmBreak"
	area.collision_layer = 0
	area.collision_mask = 1 | 2 | 4
	var shape := BoxShape3D.new()
	shape.size = Vector3(reach, 0.6, 0.6)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(-side * reach / 2.0, 0.0, 0.0)
	area.add_child(collision)
	whole.add_child(area)
	var arm := {"pivot": pivot, "whole": whole, "down": 0.0, "broken": false,
		"up_turn": -side * PI / 2.0}
	area.body_entered.connect(func(body: Node3D) -> void: _break(body, arm))
	_pose(arm)
	return arm


func _buffer_stop(at: Vector3) -> void:
	for side in [-1.0, 1.0]:
		_solid_box(at + Vector3(0.0, 0.55, side * 0.75), Vector3(0.3, 1.1, 0.25), _steel,
			"BufferPost")
	_solid_box(at + Vector3(-0.2, 1.06, 0.0), Vector3(0.25, 0.35, 2.4), _red_paint, "BufferBeam")


func _solid_box(at: Vector3, size: Vector3, surface: Material, label: String) -> void:
	var box := Build.box(self, at, size, surface)
	box.name = label
	var shape := BoxShape3D.new()
	shape.size = size
	var solid := CollisionShape3D.new()
	solid.shape = shape
	solid.position = at
	_body.add_child(solid)
