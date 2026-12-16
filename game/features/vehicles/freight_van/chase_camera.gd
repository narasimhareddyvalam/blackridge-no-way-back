extends Camera3D
## The camera behind the van (C75; the rework's Plan A, task 1): the game's view at the wheel in
## third person, the default. Behind and a little above the van, it follows the van's heading with
## a lag, so it swings out in a turn; it pulls back and widens a little with speed; the mouse swings
## it round the van and after a moment it drifts back behind; F recentres it at once. A ray from
## over the van to it keeps it in front of walls.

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
const WALLS := 3 | 8

var vehicle: CharacterBody3D
## The mouse's swing round the van: yaw and pitch, in radians, from its resting place.
var orbit := Vector2.ZERO
var _heading := 0.0
var _idle := 0.0
var _query := PhysicsRayQueryParameters3D.new()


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
	_place(clampf(absf(vehicle.speed) / TOP_SPEED, 0.0, 1.0))


func _van_heading() -> float:
	var back := vehicle.global_basis.z
	return atan2(back.x, back.z)


func _place(pace: float) -> void:
	var yaw := _heading + orbit.x
	var behind := Vector3(sin(yaw), 0.0, cos(yaw))
	var rise := HEIGHT - LOOK_HEIGHT
	var reach := sqrt(DISTANCE * DISTANCE + rise * rise) + PULL_BACK * pace
	var elevation := clampf(atan2(rise, DISTANCE) + orbit.y, 0.02, 1.2)
	var pivot := vehicle.global_position + Vector3.UP * LOOK_HEIGHT
	var wanted := pivot + behind * reach * cos(elevation) + Vector3.UP * reach * sin(elevation)
	_query.from = pivot
	_query.to = wanted
	_query.exclude = [vehicle.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(_query)
	if not hit.is_empty():
		wanted = (hit["position"] as Vector3) - (wanted - pivot).normalized() * WALL_MARGIN
	fov = lerpf(FOV_REST, FOV_FAST, pace)
	look_at_from_position(wanted, pivot - behind * LOOK_AHEAD, Vector3.UP)
