extends Node3D
## The narrow stretch (rework Plan C part 4; spec §6.4 step 6: "Block the road (the narrow
## stretch)"; §9.4 "the narrow stretch"): culvert works on the coastal road north of the port line.
## The east lane is closed from CHUTE's south end to its north end behind a row of jersey barriers
## (New Jersey profile, 0.81 m high, 0.61 m at the foot), the west verge dug for the culvert's
## headwall behind another, so both ways share one lane between them: a chute 5.0 m wide, a 3.6 m
## lane and a shy distance to each barrier, as work zones have (a van stopped in it can open a
## door; one in its middle leaves a car no way past).
## Northbound traffic merges into it along a taper of drums on the east lane; ROAD WORK AHEAD and
## ONE LANE ROAD AHEAD signs stand before it each way, a flashing arrow board at the taper, amber
## lamps blinking on the barriers, steel plates over the dig. The barriers are solid; the drums are
## not. `passable_width` tells how wide a gap a car is left beside the van in it. Claude Code's
## layout, a draft for the author's look.

const Build = preload("res://shared/components/mesh_builder.gd")
const CHUTE := Rect2(721.9, -103.0, 5.0, 35.0)
const STRETCH := Rect2(721.0, -103.0, 9.0, 41.0)
const ROAD := Vector2(722.7, 729.3)
const TAPER_FROM := -48.0
const BARRIER_HIGH := 0.81
const BARRIER_FOOT := 0.61
const BARRIER_LENGTH := 3.0
const VAN_HALF_WIDTH := 1.0
const VAN_FRONT := 2.52
const VAN_REAR := 3.01
const AMBER := Color(1.0, 0.55, 0.05)
const BLINK := 0.5
## The New Jersey profile (half widths from its middle, heights).
const PROFILE: Array[Vector2] = [Vector2(0.305, 0.0), Vector2(0.24, 0.076), Vector2(0.1, 0.33),
	Vector2(0.075, 0.81)]

var _body: StaticBody3D
var _amber: StandardMaterial3D
var _lit := true


func build(concrete: Material) -> void:
	_body = StaticBody3D.new()
	_body.name = "RoadworksBody"
	add_child(_body)
	_amber = Build.luminous(AMBER, 4.0)
	var cast := concrete.duplicate() as Material
	if cast is BaseMaterial3D:
		(cast as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	for x in [CHUTE.position.x - BARRIER_FOOT / 2.0, CHUTE.end.x + BARRIER_FOOT / 2.0]:
		_barriers(x, cast)
	_drums()
	_signs()
	_arrow_board()
	var dark := Build.material(Color(0.12, 0.12, 0.13), 0.4)
	dark.metallic = 0.7
	for z in [-80.0, -90.0]:
		Build.box(self, Vector3(728.5, -0.1, z), Vector3(1.6, 0.03, 3.6), dark).name = "RoadPlate"
	var blink := Timer.new()
	blink.wait_time = BLINK
	blink.autostart = true
	blink.timeout.connect(_blink)
	add_child(blink)


## How wide a gap a car could pass the van through at its place in the stretch (m): from the road's
## edges, or in the chute its barriers, to the van's footprint at its middle; INF when the van's
## middle is outside the stretch.
func passable_width(van: Node3D) -> float:
	var at := van.global_position
	if not STRETCH.has_point(Vector2(at.x, at.z)):
		return INF
	var ahead := Vector2(-van.global_basis.z.x, -van.global_basis.z.z).normalized()
	var right := Vector2(-ahead.y, ahead.x)
	var middle := Vector2(at.x, at.z)
	var low := INF
	var high := -INF
	for corner in [middle + ahead * VAN_FRONT + right * VAN_HALF_WIDTH,
			middle + ahead * VAN_FRONT - right * VAN_HALF_WIDTH,
			middle - ahead * VAN_REAR + right * VAN_HALF_WIDTH,
			middle - ahead * VAN_REAR - right * VAN_HALF_WIDTH]:
		low = minf(low, corner.x)
		high = maxf(high, corner.x)
	var edges := Vector2(CHUTE.position.x, CHUTE.end.x) if at.z <= CHUTE.end.y else ROAD
	return maxf(maxf(low - edges.x, edges.y - high), 0.0)


func _blink() -> void:
	_lit = not _lit
	_amber.emission_energy_multiplier = 4.0 if _lit else 0.0
	_amber.albedo_color = AMBER if _lit else Color(0.3, 0.17, 0.03)


## A row of barriers along `x` the chute's length, end to end, each with an amber lamp on every
## third; solid.
func _barriers(x: float, concrete: Material) -> void:
	var count := int(CHUTE.size.y / BARRIER_LENGTH)
	var mesh := _profile_mesh()
	for index in range(count):
		var z := CHUTE.position.y + BARRIER_LENGTH * (index + 0.5)
		var barrier := Build.instance(self, Vector3(x, -0.12, z), mesh, concrete)
		barrier.name = "JerseyBarrier"
		if index % 3 == 1:
			Build.box(self, Vector3(x, -0.12 + BARRIER_HIGH + 0.12, z), Vector3(0.12, 0.18, 0.08),
				_amber).name = "BarrierLamp"
	var shape := BoxShape3D.new()
	shape.size = Vector3(BARRIER_FOOT, BARRIER_HIGH, count * BARRIER_LENGTH)
	var solid := CollisionShape3D.new()
	solid.shape = shape
	solid.position = Vector3(x, -0.12 + BARRIER_HIGH / 2.0, CHUTE.position.y
		+ count * BARRIER_LENGTH / 2.0)
	_body.add_child(solid)


## One barrier, BARRIER_LENGTH long down z (a little short, so the joints show), the New Jersey
## profile across x.
func _profile_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := BARRIER_LENGTH / 2.0 - 0.03
	var outline: Array[Vector2] = []
	for point in PROFILE:
		outline.append(Vector2(-point.x, point.y))
	for index in range(PROFILE.size() - 1, -1, -1):
		outline.append(PROFILE[index])
	for index in range(outline.size() - 1):
		var p := outline[index]
		var q := outline[index + 1]
		var quad := [Vector3(p.x, p.y, -half), Vector3(p.x, p.y, half), Vector3(q.x, q.y, -half),
			Vector3(q.x, q.y, half)]
		for corner in [0, 2, 1, 1, 2, 3]:
			tool.add_vertex(quad[corner])
	for z in [-half, half]:
		for index in range(1, outline.size() - 1):
			for point in [outline[0], outline[index], outline[index + 1]]:
				tool.add_vertex(Vector3(point.x, point.y, z))
	tool.generate_normals()
	var mesh := tool.commit()
	return mesh


func _drums() -> void:
	var orange := Build.material(Color(0.95, 0.35, 0.05), 0.6)
	var white := Build.luminous(Color(0.9, 0.9, 0.88), 0.35)
	var spots: Array[Vector3] = []
	for index in range(8):
		var share := float(index) / 7.0
		spots.append(Vector3(lerpf(ROAD.y - 0.4, CHUTE.end.x + 0.5, share), -0.12,
			lerpf(TAPER_FROM, CHUTE.end.y, share)))
	for x in [727.0, 728.3]:
		spots.append(Vector3(x, -0.12, CHUTE.position.y - 1.0))
	for at in spots:
		var drum := Node3D.new()
		drum.name = "Drum"
		drum.position = at
		add_child(drum)
		Build.cylinder(drum, Vector3(0.0, 0.455, 0.0), 0.29, 0.91, orange, 0.27)
		for band in [0.62, 0.36]:
			Build.cylinder(drum, Vector3(0.0, band, 0.0), 0.285, 0.1, white, 0.282)


func _signs() -> void:
	var orange := Build.material(Color(0.97, 0.45, 0.06), 0.5)
	var post := Build.material(Color(0.4, 0.4, 0.42), 0.5)
	for sign: Array in [["ROAD\nWORK\nAHEAD", Vector3(730.6, -0.12, 20.0), 0.0],
			["ONE LANE\nROAD\nAHEAD", Vector3(730.6, -0.12, -24.0), 0.0],
			["ROAD\nWORK\nAHEAD", Vector3(721.4, -0.12, -140.0), PI],
			["ONE LANE\nROAD\nAHEAD", Vector3(721.4, -0.12, -118.0), PI]]:
		var holder := Node3D.new()
		holder.name = "WorkSign"
		holder.position = sign[1]
		holder.rotation.y = sign[2]
		add_child(holder)
		Build.box(holder, Vector3(0.0, 1.1, 0.0), Vector3(0.08, 2.2, 0.08), post)
		var panel := Build.box(holder, Vector3(0.0, 2.35, 0.05), Vector3(0.86, 0.86, 0.03), orange)
		panel.rotation.z = PI / 4.0
		var words := Build.text(holder, String(sign[0]), Vector3(0.0, 2.35, 0.075), 16,
			Color(0.03, 0.03, 0.03))
		words.name = "SignWords"


## The flashing arrow board at the taper's start, on its trailer, an arrow of amber lamps pointing
## left into the open lane.
func _arrow_board() -> void:
	var holder := Node3D.new()
	holder.name = "ArrowBoard"
	holder.position = Vector3(728.2, -0.12, TAPER_FROM + 1.0)
	add_child(holder)
	var black := Build.material(Color(0.03, 0.03, 0.03), 0.7)
	var frame := Build.material(Color(0.95, 0.55, 0.08), 0.6)
	Build.box(holder, Vector3(0.0, 0.5, 0.6), Vector3(1.6, 0.3, 2.2), frame)
	Build.box(holder, Vector3(0.0, 1.5, 0.0), Vector3(0.1, 1.8, 0.1), frame)
	Build.box(holder, Vector3(0.0, 2.6, 0.0), Vector3(2.4, 1.2, 0.08), black)
	var lamps: Array[Vector2] = [Vector2(-0.9, 0.0), Vector2(-0.6, 0.0), Vector2(-0.3, 0.0),
		Vector2(0.0, 0.0), Vector2(0.3, 0.0), Vector2(0.6, 0.0), Vector2(0.9, 0.0),
		Vector2(-0.6, 0.3), Vector2(-0.6, -0.3), Vector2(-0.3, 0.42), Vector2(-0.3, -0.42)]
	for lamp in lamps:
		Build.box(holder, Vector3(lamp.x, 2.6 + lamp.y, 0.05), Vector3(0.12, 0.12, 0.04), _amber)
