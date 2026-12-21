extends Camera3D
## The camera behind the van (C75; the rework's Plan A, task 1): the game's view at the wheel in
## third person, the default. Behind and a little above the van, it follows the van's heading with
## a lag, so it swings out in a turn; it pulls back and widens a little with speed; the mouse swings
## it round the van and after a moment it drifts back behind; F recentres it at once. A ray from
## over the van to it keeps it in front of walls, never the van's own bodies (its hold included);
## where the room behind is short, as backed onto a dock, it rises over the roof instead.

const DISTANCE := 6.8
const HEIGHT := 2.9
const LOOK_HEIGHT := 1.2
const LOOK_AHEAD := 2.0
const PULL_BACK := 1.6
const TOP_SPEED := 25.0
const FOV_REST := 68.0
const FOV_FAST := 76.0
const FOLLOW := 3.5
const RECENTRE_AFTER := 1.5
const RECENTRE_RATE := 2.5
const PITCH := Vector2(-0.35, 0.55)
const LOOK_RATE := 0.002
const WALL_MARGIN := 0.2
## The world's solid layers; not the camera walls (layer 8), which are for Ethan's own camera.
const WALLS := 3
## Room it wants from the van's middle (its rear is 3 m back of it) before it settles for an
## elevation; else it rises.
const ROOM_BEHIND := 5.5
const RISES: Array[float] = [0.0, 0.35, 0.7, 0.95]
const OWN_BODIES_EVERY := 0.5
## Where no elevation has room behind (backed onto a dock under its shelter), over the van's own
## roof: this high above the pivot, this far back of it.
const OVERHEAD := Vector2(3.2, 1.2)

var vehicle: CharacterBody3D
## The mouse's swing round the van: yaw and pitch, in radians, from its resting place.
var orbit := Vector2.ZERO
var _heading := 0.0
var _idle := 0.0
var _query := PhysicsRayQueryParameters3D.new()
var _own_bodies: Array[RID] = []
var _own_bodies_age := INF


func _ready() -> void:
	top_level = true
	fov = FOV_REST
	_query.collision_mask = WALLS


## Straight to its resting place behind the van, with no lag: on boarding and on recovery.
func snap() -> void:
	if vehicle == null or not is_inside_tree():
		return
	_heading = _van_heading()
	orbit = Vector2.ZERO
	_idle = 0.0
	_own_bodies_age = INF
	_place(0.0)


func recentre() -> void:
	orbit = Vector2.ZERO
	_idle = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if vehicle == null or not current or not vehicle.occupied or not vehicle.input_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		orbit.x -= motion.relative.x * LOOK_RATE
		orbit.y = clampf(orbit.y + motion.relative.y * LOOK_RATE, PITCH.x, PITCH.y)
		_idle = 0.0
	elif event.is_action_pressed("center_view"):
		recentre()


func _physics_process(delta: float) -> void:
	if vehicle == null:
		return
	_heading = lerp_angle(_heading, _van_heading(), 1.0 - exp(-delta * FOLLOW))
	_idle += delta
	if _idle > RECENTRE_AFTER:
		orbit = orbit.lerp(Vector2.ZERO, 1.0 - exp(-delta * RECENTRE_RATE))
	_own_bodies_age += delta
	_place(clampf(absf(vehicle.speed) / TOP_SPEED, 0.0, 1.0))


func _van_heading() -> float:
	var back := vehicle.global_basis.z
	return atan2(back.x, back.z)


func _place(pace: float) -> void:
	var yaw := _heading + orbit.x
	var behind := Vector3(sin(yaw), 0.0, cos(yaw))
	var rise := HEIGHT - LOOK_HEIGHT
	var reach := sqrt(DISTANCE * DISTANCE + rise * rise) + PULL_BACK * pace
	var pivot := vehicle.global_position + Vector3.UP * LOOK_HEIGHT
	var base := atan2(rise, DISTANCE) + orbit.y
	var wanted := _at(pivot, behind, reach, base)
	if current:
		wanted = _clear_of_walls(pivot, behind, reach, base)
	fov = lerpf(FOV_REST, FOV_FAST, pace)
	look_at_from_position(wanted, pivot - behind * LOOK_AHEAD, Vector3.UP)


func _at(pivot: Vector3, behind: Vector3, reach: float, elevation: float) -> Vector3:
	var lifted := clampf(elevation, 0.02, 1.2)
	return pivot + behind * reach * cos(lifted) + Vector3.UP * reach * sin(lifted)


## The first elevation with room behind the van, rising over the roof where it is short; else the
## one with the most room, pulled in front of what it meets.
func _clear_of_walls(pivot: Vector3, behind: Vector3, reach: float, base: float) -> Vector3:
	if _own_bodies_age >= OWN_BODIES_EVERY:
		_own_bodies_age = 0.0
		_own_bodies.assign([vehicle.get_rid()])
		for body in vehicle.find_children("*", "CollisionObject3D", true, false):
			_own_bodies.append((body as CollisionObject3D).get_rid())
	_query.exclude = _own_bodies
	var space := get_world_3d().direct_space_state
	var best := pivot
	var best_room := -1.0
	for lift in RISES:
		var wanted := _at(pivot, behind, reach, base + lift)
		_query.from = pivot
		_query.to = wanted
		var hit := space.intersect_ray(_query)
		if hit.is_empty():
			return wanted
		var stop := (hit["position"] as Vector3) - (wanted - pivot).normalized() * WALL_MARGIN
		var room := pivot.distance_to(stop)
		if room >= ROOM_BEHIND:
			return stop
		if room > best_room:
			best_room = room
			best = stop
	var over := pivot + Vector3.UP * OVERHEAD.x + behind * OVERHEAD.y
	_query.from = pivot
	_query.to = over
	return over if space.intersect_ray(_query).is_empty() else best
