extends Camera3D
## The cinematic camera at the wheel (spec §9.1: "Hold B while driving: a cinematic camera that
## cuts between roadside, low and high angles every few seconds. Let go to get your view back.";
## rework Plan E part 5). The app makes it current while B is held at the wheel and gives the
## player's own view back when B is let go; it alone moves itself, cutting every few seconds
## (SHOT_SECONDS) round three angles on the van:
## - high: high behind the van, following its heading with a lag, looking down on it;
## - roadside: still, at a person's height beside the way the van is about to pass, panning with
##   it; the way is foreseen from how the van is turning;
## - low: a hand above the road at the van's rear corner, carried with it, looking ahead along its
##   flank.
## An angle is taken only where the camera stands clear of anything solid, over the ground, with a
## clear line to the van's middle; a shot that loses that cuts at once. Where no angle is clear it
## shows nothing (begin() is false, or `angle` empties mid-hold) and the app gives the view back.
## It draws what the camera behind the van draws (Ethan in his seat, not the door mirrors' glass),
## its exposure following the glare as that camera's does.

const ANGLES: Array[String] = ["high", "roadside", "low"]
const LENSES := {"high": 55.0, "roadside": 50.0, "low": 72.0}
const SHOT_SECONDS := Vector2(3.0, 4.5)
const DRAW_SEED := 9105
## The world's solid layers, which the camera behind the van keeps out of too.
const WALLS := 3
const MIDDLE := 1.2
const CLEARANCE := 0.12
const OWN_BODIES_EVERY := 0.5
const TURN_RATE := 4.0
const HIGH_AT := Vector3(0.0, 9.0, 13.0)
const HIGH_FOLLOW := 1.5
const HIGH_ROOM := 4.0
const WALL_MARGIN := 0.3
const ROADSIDE_LEAD := 2.2
const ROADSIDE_AHEAD := Vector2(12.0, 40.0)
const ROADSIDE_OUT := 5.5
const ROADSIDE_EYE := 1.5
## Room kept round a roadside camera, so no post or wall beside it fills the frame or cuts across
## the van as it pans.
const ROADSIDE_ROOM := 1.0
## Where the ground beside the way is looked for: this far above the van to this far below it.
const ROADSIDE_GROUND := Vector2(6.0, 3.0)
const ROADSIDE_GONE := 45.0
## The van's body grown by a metre, in its own frame: a roadside camera it comes this near cuts.
const NEAR_VAN := AABB(Vector3(-2.1, -1.0, -3.65), Vector3(4.2, 4.5, 7.8))
const LOW_AT := Vector3(1.55, 0.0, 3.4)
const LOW_HEIGHT := 0.3
const LOW_GROUND := Vector2(1.5, 1.5)
const LOW_LOOK := Vector3(0.7, 0.9, -12.0)

var vehicle: CharacterBody3D
## The shot's angle, one of ANGLES; empty while it shows nothing.
var angle := ""
var _left := 0.0
var _side := 1.0
var _spot := Vector3.ZERO
var _yaw := 0.0
var _turn := 0.0
var _high_yaw := 0.0
var _draw := RandomNumberGenerator.new()
var _ray := PhysicsRayQueryParameters3D.new()
var _ball := PhysicsShapeQueryParameters3D.new()
var _room := PhysicsShapeQueryParameters3D.new()
var _own_bodies: Array[RID] = []
var _own_bodies_age := INF


func _ready() -> void:
	top_level = true
	_draw.seed = DRAW_SEED
	_ray.collision_mask = WALLS
	var ball := SphereShape3D.new()
	ball.radius = CLEARANCE
	_ball.shape = ball
	_ball.collision_mask = WALLS
	var room := SphereShape3D.new()
	room.radius = ROADSIDE_ROOM
	_room.shape = room
	_room.collision_mask = WALLS
	set_physics_process(false)


## The van it films, and the camera behind it (`like`), whose layers, depth and exposure it takes.
func setup(van: CharacterBody3D, like: Camera3D) -> void:
	vehicle = van
	cull_mask = like.cull_mask
	attributes = like.attributes
	near = like.near
	far = like.far


## Shows the first clear angle, made current; false, showing nothing, where none is clear.
func begin() -> bool:
	_own_bodies_age = INF
	_yaw = _van_yaw()
	_high_yaw = _yaw
	_turn = 0.0
	angle = ""
	if not _cut(0):
		return false
	make_current()
	set_physics_process(true)
	return true


## Stops; the app makes the player's own camera current again.
func end() -> void:
	angle = ""
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	if vehicle == null or angle.is_empty():
		return
	var yaw := _van_yaw()
	var turned := wrapf(yaw - _yaw, -PI, PI) / maxf(delta, 0.001)
	_turn = lerpf(_turn, turned, 1.0 - exp(-delta * TURN_RATE))
	_yaw = yaw
	_high_yaw = lerp_angle(_high_yaw, yaw, 1.0 - exp(-delta * HIGH_FOLLOW))
	_own_bodies_age += delta
	_left -= delta
	if _left > 0.0:
		var view: Variant = _view(angle, false)
		if view != null:
			global_transform = view
			return
	if not _cut(ANGLES.find(angle) + 1):
		end()


## Cuts to the first clear angle from ANGLES[from] round, the one showing last.
func _cut(from: int) -> bool:
	for step in range(ANGLES.size()):
		var next := ANGLES[(from + step) % ANGLES.size()]
		var view: Variant = _view(next, true)
		if view == null:
			continue
		angle = next
		fov = LENSES[next]
		global_transform = view
		_left = _draw.randf_range(SHOT_SECONDS.x, SHOT_SECONDS.y)
		return true
	return false


## The camera's place for the angle `name` this frame, or null where it isn't clear; `fresh` for a
## new shot (the roadside's spot chosen, the low one's side chosen again).
func _view(name: String, fresh: bool) -> Variant:
	var middle := vehicle.global_position + Vector3.UP * MIDDLE
	match name:
		"high":
			return _high_view(middle)
		"roadside":
			if fresh:
				var spot: Variant = _roadside_spot(middle)
				if spot == null:
					return null
				_spot = spot
			elif not _sees(_spot, middle) or NEAR_VAN.has_point(vehicle.to_local(_spot)) \
					or _spot.distance_to(middle) > ROADSIDE_GONE:
				return null
			return _looking(_spot, middle)
		"low":
			var sides: Array[float] = [_side]
			if fresh:
				sides.append(-_side)
			for side in sides:
				var at: Variant = _low_spot(side, middle)
				if at != null:
					_side = side
					return _looking(at, vehicle.global_position
						+ _flat() * Vector3(LOW_LOOK.x * side, LOW_LOOK.y, LOW_LOOK.z))
	return null


## High behind the van, its heading followed with a lag, pulled in short of what it meets; null
## where that leaves too little room.
func _high_view(middle: Vector3) -> Variant:
	var wanted := vehicle.global_position + Basis(Vector3.UP, _high_yaw) * HIGH_AT
	_ray.from = middle
	_ray.to = wanted
	_ray.exclude = _bodies()
	var hit := get_world_3d().direct_space_state.intersect_ray(_ray)
	var at := wanted
	if not hit.is_empty():
		at = (hit["position"] as Vector3) - (wanted - middle).normalized() * WALL_MARGIN
		if middle.distance_to(at) < HIGH_ROOM:
			return null
	if not _clear(at, _ball) or not _sees(at, middle):
		return null
	return _looking(at, middle)


## A spot beside the way the van is going, at a person's height, for the van to pass a few seconds
## on: on its right, else on its left.
func _roadside_spot(middle: Vector3) -> Variant:
	var speed: float = vehicle.speed
	var ahead := clampf(absf(speed) * ROADSIDE_LEAD, ROADSIDE_AHEAD.x, ROADSIDE_AHEAD.y)
	var going := -_flat().z * (1.0 if speed >= -0.5 else -1.0)
	var left := Vector3.UP.cross(going)
	var bend := _turn / maxf(absf(speed), 2.0) * ahead
	var there := vehicle.global_position + going * ahead
	var along := going
	if absf(bend) > 0.01:
		there = vehicle.global_position + (going * sin(bend) + left * (1.0 - cos(bend))) \
			* ahead / bend
		along = going * cos(bend) + left * sin(bend)
	var right := along.cross(Vector3.UP)
	for side: float in [1.0, -1.0]:
		var ground: Variant = _ground(there + right * side * ROADSIDE_OUT, ROADSIDE_GROUND)
		if ground == null:
			continue
		var eye: Vector3 = (ground as Vector3) + Vector3.UP * ROADSIDE_EYE
		if not NEAR_VAN.has_point(vehicle.to_local(eye)) and _clear(eye, _room) \
				and _sees(eye, middle):
			return eye
	return null


## The low camera's place by the van's rear corner on `side` (1 its right, -1 its left), or null.
func _low_spot(side: float, middle: Vector3) -> Variant:
	var corner := vehicle.global_position + _flat() * Vector3(LOW_AT.x * side, 0.0, LOW_AT.z)
	var ground: Variant = _ground(corner, LOW_GROUND)
	if ground == null:
		return null
	var at: Vector3 = (ground as Vector3) + Vector3.UP * LOW_HEIGHT
	return at if _clear(at, _ball) and _sees(at, middle) else null


## The ground under `at`, looked for from span.x above it to span.y below; null where there is
## none, or it is too steep to stand on.
func _ground(at: Vector3, span: Vector2) -> Variant:
	_ray.from = at + Vector3.UP * span.x
	_ray.to = at + Vector3.DOWN * span.y
	_ray.exclude = _bodies()
	var hit := get_world_3d().direct_space_state.intersect_ray(_ray)
	if hit.is_empty() or (hit["normal"] as Vector3).y < 0.7:
		return null
	return hit["position"]


func _clear(at: Vector3, query: PhysicsShapeQueryParameters3D) -> bool:
	query.transform = Transform3D(Basis.IDENTITY, at)
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


## A clear line between `from` and `to`, looked along both ways: a one-way trimesh wall (the
## depot's, the warehouses') is met only from outside, and a body round the camera only from
## beyond it.
func _sees(from: Vector3, to: Vector3) -> bool:
	return _open(from, to) and _open(to, from)


func _open(from: Vector3, to: Vector3) -> bool:
	_ray.from = from
	_ray.to = to
	_ray.exclude = _bodies()
	return get_world_3d().direct_space_state.intersect_ray(_ray).is_empty()


## The van's own bodies (its hold included), which the lines to its middle pass through.
func _bodies() -> Array[RID]:
	if _own_bodies_age >= OWN_BODIES_EVERY:
		_own_bodies_age = 0.0
		_own_bodies.assign([vehicle.get_rid()])
		for body in vehicle.find_children("*", "CollisionObject3D", true, false):
			_own_bodies.append((body as CollisionObject3D).get_rid())
	return _own_bodies


func _flat() -> Basis:
	return Basis(Vector3.UP, _yaw)


func _van_yaw() -> float:
	var back := vehicle.global_basis.z
	return atan2(back.x, back.z)


func _looking(from: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - from, Vector3.UP), from)
