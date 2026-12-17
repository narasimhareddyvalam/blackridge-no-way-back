extends Node
## Mission 2's crew in the east warehouse (spec §6.2, "The escape's rules": "The men are Vale's
## crew, not night security: they guard a gun shipment, know Ethan has seen it, and shoot on sight.
## They notice gradually: a glance, a shout, then gunfire. Ethan is unarmed: he can't shoot back.
## Takedowns from behind only"; §9.2, §9.3; rework Plan C part 2). Four of Assignment 9's armed men
## (`armed_guard.gd`), an encounter of their own (`hangar_encounter.gd`'s `build_at`) with no gun of
## Ethan's and not hearing the van:
##   two at the pallet opened inside door 3, where he sees them from the drivers' room; seen at its
##     window (`come_for_him`), they walk to its door, and still in the room when the first gets
##     there, he is caught;
##   one walking the racking's aisles; one walking the corridor upstairs.
## Before the escape they are at work, unaware of Ethan (`stand_by`: the pallet's two at it, the
## others walking their rounds, none seeing him), or gone (`hide`); from the warning (`begin`) they
## hunt him, each deciding what he does by his tree. Each walks only where a man can: along a
## navigation mesh baked from the warehouse's solid parts, the stair to the office floor included,
## his feet on the floor under him (each man's `walker`). Down in the fight (the encounter alone
## changes Ethan's health), he is caught. Places are Claude Code's drafts for the author's look.

signal caught

const Encounter = preload("res://features/missions/last_run/hangar_encounter.gd")
const FLOOR := 1.22
const UPPER := 4.62
## Each man: where he stands, a point he faces there, and the points he walks (none: he stands);
## the pallet's two face his pallet at the bay (`window_scene.gd`'s PALLET).
const POSTS := [
	[Vector3(247.0, FLOOR, 126.5), Vector3(248.15, FLOOR, 125.3), []],
	[Vector3(249.3, FLOOR, 126.6), Vector3(248.15, FLOOR, 125.3), []],
	[Vector3(251.2, FLOOR, 120.05), Vector3(266.6, FLOOR, 120.05), [Vector3(251.2, FLOOR, 120.05),
		Vector3(266.6, FLOOR, 120.05), Vector3(266.6, FLOOR, 114.7), Vector3(251.2, FLOOR, 114.7)]],
	[Vector3(233.6, UPPER, 116.8), Vector3(243.0, UPPER, 116.8), [Vector3(233.6, UPPER, 116.8),
		Vector3(243.0, UPPER, 116.8)]],
]
## Where each of the pallet's two men stops at the drivers' room's door, and how near the first
## comes to it before he is there.
const AT_THE_ROOM: Array[Vector3] = [Vector3(237.5, FLOOR, 125.25), Vector3(238.5, FLOOR, 124.9)]
const AT_THE_DOOR := 0.6
## The navigation mesh's cells, the man it is baked for and the part of the warehouse it covers.
const CELL := 0.1
const CELL_HIGH := 0.05
const RADIUS := 0.3
const TALL := 1.8
const CLIMB := 0.25
const SLOPE := 40.0
const BAKED := AABB(Vector3(229.0, 0.5, 107.0), Vector3(40.0, 8.0, 26.0))
## How far over and under a man's feet his floor is looked for; how near a corner of his way is
## as good as reached.
const FEET_UP := 0.6
const FEET_DOWN := 1.0
const REACHED := 0.05

var fight: Node
var men: Array = []
var caught_count := 0
var coming := false
var office: Node3D
var driver: CharacterBody3D
var _hunting := false
var _map := RID()
var _region := RID()
var _out := false


## Ethan, the van, the east warehouse (whose solid parts the men walk round) and its office block;
## the men built once, at their posts and out of sight.
func setup(ethan: CharacterBody3D, van: CharacterBody3D, building: Node3D, block: Node3D) -> void:
	driver = ethan
	office = block
	if fight != null:
		return
	fight = Encounter.new()
	fight.name = "CrewFight"
	add_child(fight)
	fight.set("hears_van", false)
	var nominal := []
	for post: Array in POSTS:
		nominal.append([post[0], [post[0], post[1]]])
	fight.call("build_at", building, ethan, van, nominal)
	fight.connect("down_and_out", _caught)
	men = fight.get("guards")
	for index in range(men.size()):
		var man := men[index] as Node3D
		man.name = "ValesMan%d" % (index + 1)
		man.set("walker", _walk)
		man.set("target_active", _taking_him_at_the_door if index < AT_THE_ROOM.size()
			else _hunting_him)
	_bake(building)
	reset()


## As before the escape: each man at his post, whole, out of sight; Ethan whole.
func reset() -> void:
	coming = false
	_out = false
	_hunting = false
	if fight == null:
		return
	fight.call("reset")
	for index in range(men.size()):
		var post: Array = POSTS[index]
		var points: Array[Vector3] = []
		points.assign(post[2])
		_place(men[index] as Node3D, post[0], post[1], points)
	fight.call("set_running", false)


## The men at work where they can be seen, unaware of Ethan: the pallet's two at it, the others
## walking their rounds.
func stand_by() -> void:
	_hunting = false
	fight.call("set_running", true)


func hide() -> void:
	_hunting = false
	if fight != null:
		fight.call("set_running", false)


## The escape begun: the men hunting him, each deciding what he does.
func begin() -> void:
	_out = false
	_hunting = true
	fight.call("set_running", true)


## Whether the men are hunting him (from the warning), so in play: takedowns, marks, meters.
func hunting() -> bool:
	return _hunting and fight != null and bool(fight.get("running"))


func _hunting_him() -> bool:
	return _hunting and driver != null and bool(driver.get("active"))


## The pallet's two, coming for him at the drivers' room's door, mean to take him there: while he
## is in the room they don't stop to shoot through its window (the window's scene leaves him at it).
func _taking_him_at_the_door() -> bool:
	return _hunting_him() and not (coming and bool(office.call("in_drivers_room",
		driver.global_position)))


## Seen at the window: the pallet's two men walk to the drivers' room's door.
func come_for_him() -> void:
	coming = true
	for index in range(AT_THE_ROOM.size()):
		var man := men[index] as Node3D
		var points: Array[Vector3] = [AT_THE_ROOM[index]]
		_place(man, man.global_position, AT_THE_ROOM[index], points)


func _physics_process(_delta: float) -> void:
	if not coming or _out or fight == null or not bool(fight.get("running")) or driver == null:
		return
	if not bool(office.call("in_drivers_room", driver.global_position)):
		return
	for index in range(AT_THE_ROOM.size()):
		var man := men[index] as Node3D
		if String(man.get("state")) == "down":
			continue
		var at := man.global_position
		var door := AT_THE_ROOM[index]
		if Vector2(at.x - door.x, at.z - door.z).length() < AT_THE_DOOR:
			_caught()
			return


func _caught() -> void:
	if _out:
		return
	_out = true
	_hunting = false
	caught_count += 1
	for man: Node3D in men:
		man.process_mode = Node.PROCESS_MODE_DISABLED
	caught.emit()


func _place(man: Node3D, at: Vector3, facing: Vector3, points: Array[Vector3]) -> void:
	var toward := facing - at
	toward.y = 0.0
	var turn := Basis.looking_at(toward.normalized(), Vector3.UP) if toward.length() > 0.01 \
		else man.global_basis
	man.call("setup", Transform3D(turn, at), points)


## Where a man at `from` steps next toward `toward`, `step` metres along the floor: toward the first
## corner of the way round (the navigation mesh's path) he has not yet reached or passed (a corner
## left behind him would turn him back and forth), his feet on the floor there; where the mesh has
## no way at all yet, straight on; where it has no way nearer, where he stands.
func _walk(from: Vector3, toward: Vector3, step: float) -> Vector3:
	var path := NavigationServer3D.map_get_path(_map, from, toward, true)
	var corner := toward if path.is_empty() else path[path.size() - 1]
	for index in range(path.size()):
		var point := path[index]
		var ahead := Vector2(point.x - from.x, point.z - from.z)
		if ahead.length() <= REACHED:
			continue
		if index + 1 < path.size():
			var onward := Vector2(path[index + 1].x - point.x, path[index + 1].z - point.z)
			if ahead.dot(onward) < 0.0:
				continue
		corner = point
		break
	var flat := Vector3(corner.x - from.x, 0.0, corner.z - from.z)
	if flat.length() < 0.0001:
		return from
	return _on_floor(from + flat.normalized() * minf(step, flat.length()), from.y)


func _on_floor(at: Vector3, was: float) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(Vector3(at.x, was + FEET_UP, at.z),
		Vector3(at.x, was - FEET_DOWN, at.z), 1)
	var hit := office.get_world_3d().direct_space_state.intersect_ray(query)
	return Vector3(at.x, (hit["position"] as Vector3).y, at.z) if not hit.is_empty() \
		else Vector3(at.x, was, at.z)


## The navigation mesh the men walk, baked from the warehouse's solid parts (its walls, floor,
## racking, the office block, its stair and rails), on a map of its own.
func _bake(building: Node3D) -> void:
	var mesh := NavigationMesh.new()
	mesh.cell_size = CELL
	mesh.cell_height = CELL_HIGH
	mesh.agent_radius = RADIUS
	mesh.agent_height = TALL
	mesh.agent_max_climb = CLIMB
	mesh.agent_max_slope = SLOPE
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = 1
	mesh.filter_baking_aabb = BAKED
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, building)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_map = NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(_map, CELL)
	NavigationServer3D.map_set_cell_height(_map, CELL_HIGH)
	NavigationServer3D.map_set_active(_map, true)
	_region = NavigationServer3D.region_create()
	NavigationServer3D.region_set_map(_region, _map)
	NavigationServer3D.region_set_navigation_mesh(_region, mesh)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for rid: RID in [_region, _map]:
			if rid.is_valid():
				NavigationServer3D.free_rid(rid)
