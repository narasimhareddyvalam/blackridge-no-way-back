extends SceneTree
## The livelier places (C87; the author, 2026-12-19: "make the locations more lively, add lot of
## props, make it interesting, download already existing old abondanded places or oil rig places
## etc for those locations", then "i dont like airfield and the hanger office"; design
## docs/superpowers/specs/2026-12-19-lively-places-design.md):
## L1 the airfield's east corner gone derelict: a derelict hangar, a fuel farm in its containment
##    kerb (the rusted tank, the skid, the propane tank, the pipes), the site trailer, the car
##    trailer, the shed, gas bottles, a burn barrel and at least ten drums, two on their sides; in
##    the hangar, an old plane's wreck and more drums and gas bottles; each model at its real size
##    (tools/art/convert_lively_places.py), each on the ground or its hangar's floor (the
##    derelict hangar and the fuel farm's kerb on the ground).
## L2 out of the way: each clear of the runway's object-free area (500 ft wide, AC 150/5300-13B
##    Chg 1, Table G-3), the apron, the taxiway, the hangar's front, the van's way round the
##    hangar's east side to the service gate, both gates, the windsock, Adrian's SUV, the van's
##    place by the plane, Adrian's men's posts and walks (built by `hangar_encounter.gd`), inside
##    the fence; in the hangar, clear of its office and the way from its door to the office's.
## L3 solid where real: each stops a body where it stands; the derelict hangar's walls stop one
##    from most sides, though panels are gone.
## L4 the rig moored in the harbour (as Shell's Polar Pioneer was at Port Angeles in 2015): over
##    the sea, clear of the land and of the channel between the pile beacons, 108 m tall with 15 m
##    under the water, all of it within the draw distance (350 m) of the service gate, the
##    hangar's front and the derelict hangar; lit by emission: a red obstruction light at the
##    derrick's top flashing 20 to 40 times a minute (AC 70/7460-1M's L-864) in play (the title
##    screen pauses the world; the test leaves it, as play does), white anchor lights at its ends.
## L5 no new light: no Light3D under the dressing or the rig (the world's 197 hold,
##    `test_place_machines` K4).
## L6 the hangar office furnished: two filing cabinets, a locker, a work desk with a monitor,
##    keyboard, phone and radio on it, its chair, a notice board, a wall chart, a clock, a first-aid
##    box, a fire extinguisher and a bin; each inside the office, clear of Lily's place, the way
##    from the door to her, the door's swing, the office scene's own desk, chair, backpack and
##    minder (`office_scene.gd`) and its cameras' eyes; the desk, the cabinets and the locker solid.
## L7 the depot, where Maya waits by her car: a 500-gallon propane tank 10 ft from the building
##    (NFPA 58, Table 6.4.1.1, for an aboveground tank of 125 to 500 gallons), at least three oil
##    drums and a car trailer; each on the yard, inside it, solid, clear of the building, Maya's
##    place, her car and her way to it, the van's bay and its way out, the dock doors' aprons, the
##    loader, the mechanic and the depot's van.
## L8 the viewpoint, where Maya and Ethan make up: on the lay-by's open side, a bench facing the
##    view, a coin-operated viewer and an information board, each on the ground, off the asphalt,
##    clear of Maya's place and her car; the bench and the viewer solid.

const Airfield = preload("res://features/environments/harbour_flats/airfield.gd")
const HarbourFlats = preload("res://features/environments/harbour_flats/harbour_flats.gd")
const LastRun = preload("res://features/missions/last_run/last_run.gd")
const OfficeScene = preload("res://features/missions/last_run/office_scene.gd")
const IndustrialLoop = preload("res://features/environments/industrial_loop/industrial_loop.gd")
const Encounter = preload("res://features/missions/last_run/hangar_encounter.gd")
## Each placed model's real size: by its height or its length (its longest side across).
const SIZES := {"PlaneWreck": ["length", 11.9], "FuelTank": ["height", 5.0],
	"PropaneTank": ["length", 3.0], "TankSkid": ["height", 3.66], "FuelPipes": ["length", 4.0],
	"SiteTrailer": ["length", 6.5], "CarTrailer": ["length", 5.5], "Shed": ["height", 2.4],
	"GasBottles": ["height", 0.6], "HangarGasBottles": ["height", 0.6],
	"BurnBarrel": ["height", 0.86]}
const BUILT: Array[String] = ["DerelictHangar", "ContainmentKerb"]
## A 55-gallon drum stands 0.85-0.95 m tall. (Named OilDrum: `test_back_lots` takes every
## "Drum" on the flats for the roadworks' plastic drums, which are not solid.)
const DRUM := Vector2(0.84, 0.95)
const DRUMS := 10
const LYING := 2
const IN_HANGAR: Array[String] = ["PlaneWreck", "HangarGasBottles"]
const ROFA_WIDTH := 500.0 * 0.3048
const CLEAR := 1.0
const MEN_CLEAR := 2.5
const GATE_CLEAR := 12.0
const SOCK_CLEAR := 15.0
const CAR_CLEAR := 8.0
const WAY_HALF := 1.5
const DRAW := 350.0
const DRAFT := 15.0
const RIG_HEIGHT := 108.0
## The L-864's 20 to 40 flashes a minute, counted over SAMPLE seconds.
const FLASHES := Vector2(20.0, 40.0)
const SAMPLE := 6.0
const FURNITURE: Array[String] = ["FilingCabinet1", "FilingCabinet2", "Locker", "WorkDesk",
	"Monitor", "Keyboard", "Phone", "Radio", "OfficeChair", "NoticeBoard", "WallChart",
	"WallClock", "FirstAid", "Extinguisher", "Bin"]
const ON_DESK: Array[String] = ["Monitor", "Keyboard", "Phone", "Radio"]
const SOLID_FURNITURE: Array[String] = ["WorkDesk", "FilingCabinet1", "FilingCabinet2", "Locker"]
## The office's inside, in its own frame: its side wall's and front wall's inner faces, the
## hangar's walls behind it, its ceiling.
const OFFICE_INSIDE := AABB(Vector3(-2.93, 0.0, -2.18), Vector3(6.11, 3.0, 4.61))
const LILY_CLEAR := 0.45
const DOOR_WAY_HALF := 0.5
const SWING := 0.97
const EYE_CLEAR := 0.2
## The depot's building as `industrial_loop.gd`'s `_depot` builds it (49 x 13 m, its front at
## z 112.5), its three dock doors 9 m wide, the van's bay up to its line at z 99 and the way out
## through the driveway; NFPA 58's 10 ft; how far from Maya and her car (her car where
## `last_run.gd`'s `_stand_maya` puts it, a sedan 4.9 x 1.9 m).
const DEPOT_BUILDING := Rect2(-53.5, 112.5, 49.0, 13.0)
const DOORS: Array[float] = [-45.0, -30.0, -15.0]
const DOOR_APRON := 6.0
const BAY_LINE := 99.0
const TANK_FROM_BUILDING := 10.0 * 0.3048
const MAYA_CLEAR := 3.0
const MAYA_CAR := Vector3(4.2, 0.0, 2.5)
const SEDAN := Vector2(4.9, 1.9)
const VIEW_KINDS: Array[String] = ["bench", "viewer", "board"]
const VIEW_CLEAR := 4.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(_app)
	await process_frame
	await physics_frame
	var flats := _app.get_node("IndustrialLoop").get("harbour_flats") as Node3D
	var field := flats.get("airfield") as Node3D if flats != null else null
	var found: Variant = field.get("dressing") if field != null else null
	var dressing := found as Node3D if found is Node3D else null
	var props := _props(dressing)
	_check_corner(field, dressing, props)
	await _check_clear(field, dressing, props)
	_check_solid(field, dressing, props)
	paused = false
	await process_frame
	await _check_rig(flats)
	_check_no_lights(flats, dressing)
	_check_office(field, dressing)
	var world := _app.get_node("IndustrialLoop") as Node3D
	_check_depot(world)
	_check_viewpoint(world)
	_finish()


func _props(dressing: Node3D) -> Dictionary:
	var found: Variant = dressing.get("props") if dressing != null else null
	return found as Dictionary if found is Dictionary else {}


## `node`'s meshes' box in the frame `to` maps the world into.
func _box_in(node: Node3D, to: Transform3D) -> AABB:
	var meshes: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	var box := AABB()
	var first := true
	for found in meshes:
		var mesh := found as MeshInstance3D
		if not mesh.is_visible_in_tree() or mesh.mesh == null:
			continue
		var part := to * mesh.global_transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _footprint(node: Node3D) -> Rect2:
	var box := _box_in(node, Transform3D.IDENTITY)
	return Rect2(box.position.x, box.position.z, box.size.x, box.size.z)


func _drums(props: Dictionary) -> Array[String]:
	var names: Array[String] = []
	for name: String in props:
		if name.begins_with("OilDrum"):
			names.append(name)
	return names


## The floor under a point: the hangars' slabs, else the airfield's ground.
func _ground(field: Node3D, dressing: Node3D, at: Vector3) -> float:
	var main := Rect2(Airfield.HANGAR_AT.x - Airfield.HANGAR_SIZE.x / 2.0, Airfield.HANGAR_AT.z
		- Airfield.HANGAR_SIZE.z / 2.0, Airfield.HANGAR_SIZE.x, Airfield.HANGAR_SIZE.z)
	var derelict_at: Variant = dressing.get("derelict_at")
	var derelict_size: Variant = dressing.get("derelict_size")
	var old := Rect2()
	if derelict_at is Vector3 and derelict_size is Vector3:
		var c := derelict_at as Vector3
		var s := derelict_size as Vector3
		old = Rect2(c.x - s.x / 2.0, c.z - s.z / 2.0, s.x, s.z)
	var point := Vector2(at.x, at.z)
	var top := field.global_position.y + Airfield.TOP
	return top + 0.1 if main.has_point(point) or old.has_point(point) else top


func _check_corner(field: Node3D, dressing: Node3D, props: Dictionary) -> void:
	if dressing == null or props.is_empty():
		_check(false, "L1: the airfield's east corner gone derelict (no dressing: %s)" % [
			dressing != null])
		return
	var notes: Array[String] = []
	var good := true
	var wanted_names: Array[String] = BUILT.duplicate()
	for key: String in SIZES:
		wanted_names.append(key)
	for name in wanted_names:
		if not props.has(name) or not (props[name] is Node3D):
			good = false
			notes.append("%s missing" % name)
	for name: String in SIZES:
		if not props.has(name):
			continue
		var prop := props[name] as Node3D
		var own := _box_in(prop, prop.global_transform.affine_inverse())
		var kind: String = SIZES[name][0]
		var size := own.size.y if kind == "height" else maxf(own.size.x, own.size.z)
		var wanted: float = SIZES[name][1]
		if absf(size - wanted) > wanted * 0.02 + 0.01:
			good = false
			notes.append("%s %s %.2f m (wanted %.2f)" % [name, kind, size, wanted])
	var drums := _drums(props)
	var lying := 0
	for name in drums:
		var drum := props[name] as Node3D
		var own := _box_in(drum, drum.global_transform.affine_inverse())
		if own.size.y < DRUM.x or own.size.y > DRUM.y:
			good = false
			notes.append("%s %.2f m tall" % [name, own.size.y])
		if absf(drum.global_transform.basis.y.normalized().y) < 0.5:
			lying += 1
	var floating: Array[String] = []
	for name: String in props:
		var prop := props[name] as Node3D
		var box := _box_in(prop, Transform3D.IDENTITY)
		var ground := field.global_position.y + Airfield.TOP if BUILT.has(name) else _ground(field,
			dressing, box.get_center())
		if absf(box.position.y - ground) > 0.06:
			floating.append("%s %.2f m off" % [name, box.position.y - ground])
	var in_hangar: Variant = dressing.get("in_hangar")
	for name in IN_HANGAR:
		if props.has(name) and not (in_hangar is Array and (in_hangar as Array).has(name)):
			good = false
			notes.append("%s not in the hangar" % name)
	_check(good and drums.size() >= DRUMS and lying >= LYING and floating.is_empty(),
		("L1: the derelict corner: %d props (%s), %d drums (%d on their sides), each on its "
		+ "ground (%s)") % [props.size(), ", ".join(notes) if not notes.is_empty() else
		"each its real size", drums.size(), lying, ", ".join(floating) if not floating.is_empty()
		else "all"])


## Adrian's men's posts and walks, as the encounter places them on this airfield.
func _men(field: Node3D) -> Array[PackedVector2Array]:
	var encounter := Encounter.new()
	encounter.name = "MenForTheTest"
	root.add_child(encounter)
	var ethan := CharacterBody3D.new()
	var van := CharacterBody3D.new()
	root.add_child(ethan)
	root.add_child(van)
	encounter.call("build", field, ethan, van)
	var walks: Array[PackedVector2Array] = []
	for guard: Node3D in encounter.get("guards"):
		var walk := PackedVector2Array()
		var start: Transform3D = guard.get("start")
		walk.append(Vector2(start.origin.x, start.origin.z))
		for point: Vector3 in guard.get("route"):
			walk.append(Vector2(point.x, point.z))
		walks.append(walk)
	encounter.queue_free()
	ethan.queue_free()
	van.queue_free()
	return walks


func _near_segment(rect: Rect2, from: Vector2, to: Vector2, reach: float) -> bool:
	var grown := rect.grow(reach)
	for step in range(21):
		if grown.has_point(from.lerp(to, step / 20.0)):
			return true
	return false


func _check_clear(field: Node3D, dressing: Node3D, props: Dictionary) -> void:
	if props.is_empty():
		_check(false, "L2: out of the way (no props)")
		return
	await physics_frame
	var walks := _men(field)
	await physics_frame
	var runway_z := Airfield.RUNWAY_FROM.z
	var hangar := Airfield.HANGAR_AT
	var half := Airfield.HANGAR_SIZE / 2.0
	var front := hangar.z - half.z
	var taxiway := Rect2(Airfield.TAXIWAY[0].x - Airfield.TAXI_WIDTH / 2.0, Airfield.TAXIWAY[1].z,
		Airfield.TAXI_WIDTH, Airfield.TAXIWAY[0].z - Airfield.TAXIWAY[1].z)
	var hangar_front := Rect2(hangar.x - Airfield.DOOR_OPENING.x / 2.0, Airfield.APRON.end.y,
		Airfield.DOOR_OPENING.x, front - Airfield.APRON.end.y)
	var van_way := Rect2(hangar.x + half.x, Airfield.APRON.end.y, Airfield.SERVICE_GATE.x + 12.0
		- hangar.x - half.x, Airfield.SERVICE_GATE.z + 4.0 - Airfield.APRON.end.y)
	var inside := Airfield.AREA.grow(-1.5)
	var office_door: Vector3 = field.get("office_door")
	var office := field.get("office") as Node3D
	var office_rect := _footprint(office) if office != null else Rect2()
	var main := Rect2(hangar.x - half.x, hangar.z - half.z, Airfield.HANGAR_SIZE.x,
		Airfield.HANGAR_SIZE.z)
	var cars: Array[Vector3] = [LastRun.ADRIAN_SUV_FROM.origin, LastRun.AT_THE_WHEEL.origin]
	var notes: Array[String] = []
	for name: String in props:
		var rect := _footprint(props[name] as Node3D).grow(CLEAR)
		var why: Array[String] = []
		if rect.position.y < runway_z + ROFA_WIDTH / 2.0:
			why.append("in the object-free area")
		if not inside.encloses(rect):
			why.append("outside the fence")
		for zone: Array in [[Airfield.APRON, "apron"], [taxiway, "taxiway"], [hangar_front,
				"hangar's front"], [van_way, "van's way"], [office_rect, "office"]]:
			if rect.intersects(zone[0] as Rect2):
				why.append("on the " + String(zone[1]))
		for spot: Array in [[Airfield.GATE, GATE_CLEAR, "gate"], [Airfield.SERVICE_GATE,
				GATE_CLEAR, "service gate"], [Airfield.WINDSOCK, SOCK_CLEAR, "windsock"],
				[cars[0], CAR_CLEAR, "Adrian's SUV"], [cars[1], CAR_CLEAR, "van's place"]]:
			var at := spot[0] as Vector3
			if rect.grow(float(spot[1])).has_point(Vector2(at.x, at.z)):
				why.append("by the " + String(spot[2]))
		for walk in walks:
			for index in range(walk.size()):
				var to := walk[index + 1] if index + 1 < walk.size() else walk[index]
				if _near_segment(rect, walk[index], to, MEN_CLEAR):
					why.append("on a man's walk")
					break
		if main.intersects(rect) and _near_segment(rect, Vector2(office_door.x, front),
				Vector2(office_door.x, office_door.z), WAY_HALF):
			why.append("on the way to the office")
		if not why.is_empty():
			notes.append("%s %s" % [name, ", ".join(why)])
	_check(not walks.is_empty() and notes.is_empty(), ("L2: every prop out of the way (%d men's "
		+ "walks read): %s") % [walks.size(), "; ".join(notes) if not notes.is_empty() else
		"all clear"])


func _blocked(space: PhysicsDirectSpaceState3D, at: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.2, 0.2, 0.2)
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, at)
	query.collision_mask = 1
	return not space.intersect_shape(query, 4).is_empty()


func _check_solid(field: Node3D, dressing: Node3D, props: Dictionary) -> void:
	if props.is_empty():
		_check(false, "L3: solid where real (no props)")
		return
	var space := field.get_world_3d().direct_space_state
	var soft: Array[String] = []
	for name: String in props:
		if name == "DerelictHangar" or name == "ContainmentKerb":
			continue
		var box := _box_in(props[name] as Node3D, Transform3D.IDENTITY)
		var at := box.get_center()
		at.y = box.position.y + minf(0.5, box.size.y / 2.0)
		if not _blocked(space, at):
			soft.append(name)
	var walls := 0
	var tried := 0
	var c: Variant = dressing.get("derelict_at")
	var s: Variant = dressing.get("derelict_size")
	var hangar := props.get("DerelictHangar") as Node3D
	if c is Vector3 and s is Vector3 and hangar != null:
		var middle := (c as Vector3) + Vector3.UP * 1.5
		var size := s as Vector3
		for offset: float in [-0.35, 0.05, 0.35]:
			var along := Vector3(size.x * offset, 0.0, 0.0)
			var across := Vector3(0.0, 0.0, size.z * offset)
			for ray: Array in [[middle + along + Vector3(0.0, 0.0, size.z / 2.0 + 3.0),
					middle + along], [middle + across + Vector3(size.x / 2.0 + 3.0, 0.0, 0.0),
					middle + across], [middle + across - Vector3(size.x / 2.0 + 3.0, 0.0, 0.0),
					middle + across]]:
				tried += 1
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(ray[0], ray[1],
					1))
				if not hit.is_empty() and hangar.is_ancestor_of(hit["collider"] as Node):
					walls += 1
	var kerb := props.get("ContainmentKerb") as Node3D
	var kerb_solid := false
	if kerb != null:
		var box := _box_in(kerb, Transform3D.IDENTITY)
		var height := box.position.y + box.size.y / 2.0
		var start := Vector3(box.end.x + 1.0, height, box.get_center().z)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(start, Vector3(
			box.get_center().x, height, start.z), 1))
		kerb_solid = not hit.is_empty() and kerb.is_ancestor_of(hit["collider"] as Node)
	_check(soft.is_empty() and tried > 0 and walls >= tried * 2 / 3 and kerb_solid, ("L3: solid "
		+ "where real (%s); the derelict hangar's walls stop %d of %d rays; the fuel farm's kerb "
		+ "solid %s") % [("soft: " + ", ".join(soft)) if not soft.is_empty() else
		"every prop stops a body", walls, tried, kerb_solid])


func _check_rig(flats: Node3D) -> void:
	var found: Variant = flats.get("moored_rig") if flats != null else null
	var rig := found as Node3D if found is Node3D else null
	if rig == null:
		_check(false, "L4: the rig moored in the harbour (none)")
		return
	var box := _box_in(rig, Transform3D.IDENTITY)
	var sea := flats.global_position.y + HarbourFlats.SEA_LEVEL
	var rect := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
	var land := PackedVector2Array(HarbourFlats.OUTLINE)
	var corners: Array[Vector2] = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y), rect.get_center()]
	var ashore := false
	for corner in corners:
		ashore = ashore or Geometry2D.is_point_in_polygon(corner, land)
	for point in land:
		ashore = ashore or rect.has_point(point)
	var channel := Rect2(HarbourFlats.BEACONS[0][0].x - 100.0, HarbourFlats.BEACONS[0][0].z,
		HarbourFlats.SEA_REACH, HarbourFlats.BEACONS[1][0].z - HarbourFlats.BEACONS[0][0].z)
	var reach := 0.0
	var field := flats.get("airfield") as Node3D
	var derelict: Variant = (field.get("dressing") as Node3D).get("derelict_at") \
		if field != null and field.get("dressing") is Node3D else null
	var from: Array[Vector3] = [Airfield.SERVICE_GATE, Vector3(Airfield.HANGAR_AT.x, 0.0,
		Airfield.HANGAR_AT.z - Airfield.HANGAR_SIZE.z / 2.0)]
	if derelict is Vector3:
		from.append(derelict as Vector3)
	for spot in from:
		for corner in corners:
			reach = maxf(reach, Vector2(spot.x, spot.z).distance_to(corner))
	var top_found: Variant = rig.get("top_light")
	var top := top_found as MeshInstance3D if top_found is MeshInstance3D else null
	var red := false
	var high := false
	if top != null and top.material_override is StandardMaterial3D:
		var glow := top.material_override as StandardMaterial3D
		red = glow.emission_enabled and glow.emission.r > 0.8 and glow.emission.g < 0.3
		high = top.global_position.y >= box.end.y - 3.0
	var rises := 0
	var was_lit := true
	if top != null and top.material_override is StandardMaterial3D:
		var glow := top.material_override as StandardMaterial3D
		was_lit = glow.emission_energy_multiplier > 0.5
		for frame in range(int(SAMPLE * 60.0)):
			await physics_frame
			var lit := glow.emission_energy_multiplier > 0.5
			if lit and not was_lit:
				rises += 1
			was_lit = lit
	var per_minute := rises * 60.0 / SAMPLE
	var anchors_found: Variant = rig.get("anchor_lights")
	var anchors: Array = anchors_found as Array if anchors_found is Array else []
	var white := anchors.size() == 2
	for light: Variant in anchors:
		var lamp := light as MeshInstance3D
		var glow := lamp.material_override as StandardMaterial3D if lamp != null else null
		white = white and glow != null and glow.emission_enabled and glow.emission.r > 0.8 \
			and glow.emission.g > 0.8 and glow.emission.b > 0.7 \
			and glow.emission_energy_multiplier > 0.5
	var apart := 0.0
	if anchors.size() == 2 and white:
		var a := (anchors[0] as Node3D).global_position
		var b := (anchors[1] as Node3D).global_position
		apart = Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))
	var length := maxf(rect.size.x, rect.size.y)
	_check(not ashore and not rect.intersects(channel) and absf(box.position.y - (sea - DRAFT))
		<= 0.3 and absf(box.size.y - RIG_HEIGHT) <= 1.0 and reach <= DRAW and red and high
		and per_minute >= FLASHES.x and per_minute <= FLASHES.y and white
		and apart >= length / 2.0, ("L4: the rig over the sea (ashore %s, in the channel %s), "
		+ "%.1f m tall, its foot %.1f m under the sea, %.0f m at most from the service gate, the "
		+ "hangar and the derelict corner (%d places); its top light red %s at the top %s, "
		+ "flashing %.0f a minute; anchor lights white %s, %.0f m apart") % [ashore,
		rect.intersects(channel), box.size.y, sea - box.position.y, reach, from.size(), red,
		high, per_minute, white, apart])


func _check_no_lights(flats: Node3D, dressing: Node3D) -> void:
	var found: Variant = flats.get("moored_rig") if flats != null else null
	var rig := found as Node3D if found is Node3D else null
	var lights := 0
	for node: Node3D in [rig, dressing]:
		if node != null:
			lights += node.find_children("*", "Light3D", true, false).size()
	_check(rig != null and dressing != null and lights == 0, ("L5: no new light under the "
		+ "dressing or the rig (%d found)") % lights)


func _segment_distance(point: Vector2, from: Vector2, to: Vector2) -> float:
	var along := (to - from)
	var t := clampf((point - from).dot(along) / along.length_squared(), 0.0, 1.0)
	return point.distance_to(from + along * t)


func _rect_near_segment(rect: Rect2, from: Vector2, to: Vector2, reach: float) -> bool:
	for step in range(41):
		var point := from.lerp(to, step / 40.0)
		if rect.grow(reach).has_point(point):
			return true
	return false


func _check_office(field: Node3D, dressing: Node3D) -> void:
	var office := field.get("office") as Node3D if field != null else null
	var found: Variant = dressing.get("office_furniture") if dressing != null else null
	var furniture: Dictionary = found as Dictionary if found is Dictionary else {}
	if office == null or furniture.is_empty():
		_check(false, "L6: the hangar office furnished (none)")
		return
	var to_office := office.global_transform.affine_inverse()
	var lily := Vector2(LastRun.LILY_IN_OFFICE.x, LastRun.LILY_IN_OFFICE.z)
	var door := Vector2(Airfield.OFFICE_DOOR_AT, -Airfield.OFFICE_SIZE.z / 2.0)
	var hinge := Vector2(OfficeScene.HINGE.x, OfficeScene.HINGE.z)
	var scene: Array = [[OfficeScene.DESK, Vector2(1.4, 0.7), "the scene's desk"],
		[OfficeScene.CHAIR, Vector2(0.5, 0.5), "the scene's chair"],
		[OfficeScene.BACKPACK, Vector2(0.35, 0.25), "the backpack"],
		[OfficeScene.MINDER_AT, Vector2(0.8, 0.9), "the minder"]]
	var eyes: Array[Vector3] = [Vector3(-0.8, 1.0, 0.9), Vector3(-0.7, 1.0, 0.8),
		Vector3(-0.5, 1.5, -1.1), Vector3(-0.8, 1.45, -1.05)]
	var notes: Array[String] = []
	var boxes := {}
	for name in FURNITURE:
		if not furniture.has(name) or not (furniture[name] is Node3D):
			notes.append("%s missing" % name)
			continue
		var box := _box_in(furniture[name] as Node3D, to_office)
		boxes[name] = box
		var flat := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		var why: Array[String] = []
		if not OFFICE_INSIDE.grow(0.02).encloses(box):
			why.append("outside the office (%s)" % box)
		if box.position.y < 2.0:
			if flat.grow(LILY_CLEAR).has_point(lily):
				why.append("on Lily's place")
			if _rect_near_segment(flat, door, lily, DOOR_WAY_HALF):
				why.append("on the way to her")
			for corner: Vector2 in [flat.position, Vector2(flat.end.x, flat.position.y),
					flat.end, Vector2(flat.position.x, flat.end.y), flat.get_center()]:
				if corner.distance_to(hinge) < SWING and corner.x <= hinge.x + 0.05 \
						and corner.y >= hinge.y - 0.05:
					why.append("in the door's swing")
					break
			for item: Array in scene:
				var at := item[0] as Vector3
				var size := item[1] as Vector2
				if flat.intersects(Rect2(at.x - size.x / 2.0, at.z - size.y / 2.0, size.x,
						size.y)):
					why.append("on " + String(item[2]))
		for eye in eyes:
			if box.grow(EYE_CLEAR).has_point(eye):
				why.append("on a camera's eye")
				break
		if not why.is_empty():
			notes.append("%s %s" % [name, ", ".join(why)])
	if boxes.has("WorkDesk"):
		var desk_top := (boxes["WorkDesk"] as AABB).end.y
		for name in ON_DESK:
			if boxes.has(name) and absf((boxes[name] as AABB).position.y - desk_top) > 0.03:
				notes.append("%s not on the desk (%.2f m against %.2f)" % [name,
					(boxes[name] as AABB).position.y, desk_top])
	var space := office.get_world_3d().direct_space_state
	for name in SOLID_FURNITURE:
		if not boxes.has(name):
			continue
		var centre := office.global_transform * (boxes[name] as AABB).get_center()
		if not _blocked(space, centre):
			notes.append("%s not solid" % name)
	_check(notes.is_empty(), "L6: the hangar office furnished (%d pieces): %s" % [
		furniture.size(), "; ".join(notes) if not notes.is_empty() else
		"each inside, clear of Lily, her way, the door, the scene and its cameras"])


func _rect_distance(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(b.position.x - a.end.x, a.position.x - b.end.x))
	var dz := maxf(0.0, maxf(b.position.y - a.end.y, a.position.y - b.end.y))
	return Vector2(dx, dz).length()


func _check_depot(world: Node3D) -> void:
	var found: Variant = world.get("depot_dressing") if world != null else null
	var depot := found as Node3D if found is Node3D else null
	var props := _props(depot)
	if props.is_empty():
		_check(false, "L7: the depot made livelier (none)")
		return
	var space := depot.get_world_3d().direct_space_state
	var maya := LastRun.DEPOT_MEETING
	var car := maya + MAYA_CAR
	var car_rect := Rect2(car.x - SEDAN.x / 2.0, car.z - SEDAN.y / 2.0, SEDAN.x, SEDAN.y)
	var van_way := Rect2(IndustrialLoop.DRIVEWAY.x, IndustrialLoop.DEPOT_YARD.position.y,
		IndustrialLoop.DRIVEWAY.y - IndustrialLoop.DRIVEWAY.x, BAY_LINE
		- IndustrialLoop.DEPOT_YARD.position.y)
	var van := IndustrialLoop.DEPOT_VAN_AT
	var van_box := IndustrialLoop.DEPOT_VAN_BOX
	var van_rect := Rect2(van.x - van_box.x / 2.0, van.z - van_box.z / 2.0, van_box.x,
		van_box.z).grow(1.0)
	var yard := world.global_position.y + IndustrialLoop.YARD_HEIGHT
	var notes: Array[String] = []
	var drums := 0
	for name: String in props:
		var box := _box_in(props[name] as Node3D, Transform3D.IDENTITY)
		var rect := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		var why: Array[String] = []
		if absf(box.position.y - yard) > 0.05:
			why.append("%.2f m off the yard" % (box.position.y - yard))
		if not IndustrialLoop.DEPOT_YARD.encloses(rect):
			why.append("outside the yard")
		if rect.intersects(DEPOT_BUILDING):
			why.append("in the building")
		if _rect_distance(rect, Rect2(maya.x, maya.z, 0.0, 0.0)) < MAYA_CLEAR:
			why.append("on Maya's place")
		if _rect_distance(rect, car_rect) < MAYA_CLEAR:
			why.append("by her car")
		if _near_segment(rect, Vector2(maya.x, maya.z), Vector2(car.x, car.z), 1.0):
			why.append("on her way to her car")
		if rect.intersects(van_way):
			why.append("on the van's way")
		for x in DOORS:
			if rect.intersects(Rect2(x - 4.5, DEPOT_BUILDING.position.y - DOOR_APRON, 9.0,
					DOOR_APRON)):
				why.append("before a dock door")
		for worker: Vector3 in [IndustrialLoop.LOADER_AT, IndustrialLoop.MECHANIC_AT]:
			if _rect_distance(rect, Rect2(worker.x, worker.z, 0.0, 0.0)) < 2.0:
				why.append("on a worker")
		if rect.intersects(van_rect):
			why.append("on the depot's van")
		var at := box.get_center()
		at.y = box.position.y + minf(0.5, box.size.y / 2.0)
		if not _blocked(space, at):
			why.append("not solid")
		if name == "PropaneTank" and _rect_distance(rect, DEPOT_BUILDING) < TANK_FROM_BUILDING:
			why.append("%.2f m from the building" % _rect_distance(rect, DEPOT_BUILDING))
		if name.begins_with("OilDrum"):
			drums += 1
		if not why.is_empty():
			notes.append("%s %s" % [name, ", ".join(why)])
	_check(props.has("PropaneTank") and props.has("CarTrailer") and drums >= 3
		and notes.is_empty(), "L7: the depot: %d props (%d drums): %s" % [props.size(), drums,
		"; ".join(notes) if not notes.is_empty() else "each on the yard, solid, out of the way"])


func _check_viewpoint(world: Node3D) -> void:
	var found: Variant = world.get("dressing") if world != null else null
	var ghat := found as Node3D if found is Node3D else null
	var listed: Variant = ghat.get("roadside") if ghat != null else null
	var road: Variant = ghat.get("_road") if ghat != null else null
	if not (listed is Array) or road == null:
		_check(false, "L8: the viewpoint (no hill road dressing)")
		return
	var points: PackedVector3Array = (road as RefCounted).get("points")
	var widths: Variant = (road as RefCounted).get("half_widths")
	var space := world.get_world_3d().direct_space_state
	var maya := LastRun.VIEWPOINT_MEETING
	var car := maya + MAYA_CAR
	var seen: Array[String] = []
	var notes: Array[String] = []
	for item: Dictionary in listed as Array:
		var kind := String(item.get("kind", ""))
		if not VIEW_KINDS.has(kind):
			continue
		seen.append(kind)
		var node := item["node"] as Node3D
		var box := _box_in(node, Transform3D.IDENTITY)
		var rect := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		var why: Array[String] = []
		var own: Array[RID] = []
		for body in node.find_children("*", "StaticBody3D", true, false):
			own.append((body as StaticBody3D).get_rid())
		var down := PhysicsRayQueryParameters3D.create(box.get_center() + Vector3.UP * 5.0,
			box.get_center() + Vector3.DOWN * 5.0, 1)
		down.exclude = own
		var hit := space.intersect_ray(down)
		if hit.is_empty() or absf(box.position.y - (hit["position"] as Vector3).y) > 0.06:
			why.append("off the ground (%s against %s)" % [box.position.y, hit.get("position")])
		var index := int(item["index"])
		var centre := points[index]
		var right := (points[(index + 1) % points.size()] - centre).cross(Vector3.UP).normalized()
		var nearest := INF
		for x: float in [rect.position.x, rect.end.x]:
			for z: float in [rect.position.y, rect.end.y]:
				nearest = minf(nearest, absf((Vector3(x, centre.y, z) - centre).dot(right)))
		if nearest < float(widths[index]) + 0.3:
			why.append("on the asphalt")
		for spot: Vector3 in [maya, car]:
			if _rect_distance(rect, Rect2(spot.x, spot.z, 0.0, 0.0)) < VIEW_CLEAR:
				why.append("by Maya or her car")
				break
		if kind == "bench":
			var outward := right * signf((box.get_center() - centre).dot(right))
			var facing := node.global_transform.basis.z
			facing = Vector3(facing.x, 0.0, facing.z).normalized()
			if facing.dot(outward) < 0.7:
				why.append("not facing the view")
		if kind != "board":
			var at := box.get_center()
			at.y = box.position.y + minf(0.5, box.size.y / 2.0)
			if not _blocked(space, at):
				why.append("not solid")
		if not why.is_empty():
			notes.append("%s %s" % [kind, ", ".join(why)])
	var all := true
	for kind in VIEW_KINDS:
		all = all and seen.has(kind)
	_check(all and notes.is_empty(), "L8: the viewpoint (%s): %s" % [", ".join(seen),
		"; ".join(notes) if not notes.is_empty() else "each on the ground, off the asphalt, "
		+ "clear of Maya and her car"])


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("LIVELY PLACES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
