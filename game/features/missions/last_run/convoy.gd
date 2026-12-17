extends Node
## Mission 4's convoy (spec §6.4 steps 4-8: "the convoy's route from Vale's compound along the
## coastal road"; rework Plan C part 4): two black SUVs north along the coastal road to the
## airfield, Adrian's decoy (neither carries Lily). They wait hidden at their places on the coastal
## road (x 726, z 95 and 117) until `start_race` (or `arrive`, from further on). Then they drive
## north at SPEED, GAP apart, the one writer of their places: in the east lane, merging into the
## roadworks' one-lane chute along its taper; their fronts stopping STOP_BACK short of the port
## line's coastal crossing while it warns or its arms are not up, and going on once they are; never
## nearer than STOP_SHORT to the van ahead in their way, the second STOP_GAP behind the first. A van
## that blocks the stretch (`blocker`), they stop short of and stay (`stopped_short`, the second still
## closing up): the roadblock.
## They see the van (`failed`): within TOO_CLOSE of either for SPOTTED_AFTER (but driving into the
## roadblock); or, once over the line, its lights on ahead within LIGHTS_SEEN. Unblocked, the lead
## past THROUGH_Z, they are through. Words are drafts (C03).

signal failed(words: String)

const SUV = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const STARTS: Array[Transform3D] = [Transform3D(Basis.IDENTITY, Vector3(726.0, 0.0, 95.0)),
	Transform3D(Basis.IDENTITY, Vector3(726.0, 0.0, 117.0))]
const SPEED := 10.0
const GAP := 22.0
const ACCEL := 2.5
const BRAKE := 5.0
const STOP_SHORT := 12.0
const STOP_GAP := 8.0
const THROUGH_Z := -110.0
const LIGHTS_SEEN := 150.0
const TOO_CLOSE := 25.0
const SPOTTED_AFTER := 2.0
const HALF_LENGTH := 2.85
## Their way: the coastal road's east lane, then the chute, merging along the taper (z).
const EAST_LANE_X := 727.65
const CHUTE_X := 724.35
const TAPER := Vector2(-48.0, -68.0)
const IN_THE_WAY := 2.4
const VAN_FRONT := 2.52
const VAN_REAR := 3.01
const VAN_HALF_WIDTH := 1.0
const SEEN := "They saw you."
const LIGHTS := "They saw your lights."
const THROUGH := "They're through."

var suvs: Array[Node3D] = []
var running := false
var stopped_short := false
var vehicle: CharacterBody3D
var line: Node3D
## The mission's word on whether the van blocks the stretch (roadworks.passable_width).
var blocker: Callable
var _z: Array[float] = [0.0, 0.0]
var _speed: Array[float] = [0.0, 0.0]
var _close_for := 0.0
var _skip: Array[RID] = []


func _ready() -> void:
	for index in range(STARTS.size()):
		var suv := SUV.new()
		suv.name = "ConvoySuv%d" % (index + 1)
		add_child(suv)
		suv.place(STARTS[index])
		suv.visible = false
		suvs.append(suv)
		_skip.append((suv as CollisionObject3D).get_rid())


## North from their places, lights on.
func start_race() -> void:
	_begin(STARTS[0].origin.z, STARTS[1].origin.z)


## North from `from_z` on their way (the second GAP behind), lights on: the roadblock again.
func arrive(from_z: float) -> void:
	_begin(from_z, from_z + GAP)


## Still and out of sight at their places.
func stop() -> void:
	running = false
	stopped_short = false
	for index in range(suvs.size()):
		_speed[index] = 0.0
		suvs[index].call("place", STARTS[index])
		suvs[index].call("set_lights", false)
		suvs[index].visible = false


## Where the lead SUV's front is (z), and the second's.
func front_z(index: int) -> float:
	return _z[index] - HALF_LENGTH


func _begin(lead: float, second: float) -> void:
	running = true
	stopped_short = false
	_close_for = 0.0
	_z = [lead, second]
	_speed = [SPEED, SPEED]
	for index in range(suvs.size()):
		suvs[index].visible = true
		suvs[index].call("set_lights", true)
	_place()


func _physics_process(delta: float) -> void:
	if not running or vehicle == null:
		return
	var blocking := blocker.is_valid() and bool(blocker.call())
	var van_south := _van_south()
	for index in range(2):
		var wanted := SPEED
		var front := front_z(index)
		if line != null:
			var stop := float(line.get("LINE_Z")) + float(line.get("STOP_BACK"))
			var held := bool(line.call("warning", 0)) or not bool(line.call("gates_up", 0))
			if held and front > stop - 0.5:
				wanted = minf(wanted, sqrt(2.0 * BRAKE * maxf(front - stop, 0.0)))
		if _van_in_the_way(van_south, front):
			wanted = minf(wanted, sqrt(2.0 * BRAKE * maxf(front - van_south - STOP_SHORT, 0.0)))
		if index == 1:
			var bumper := front - (_z[0] + HALF_LENGTH)
			wanted = minf(wanted, sqrt(2.0 * BRAKE * maxf(bumper - STOP_GAP, 0.0)))
			if _speed[0] > 1.0:
				wanted = minf(wanted, maxf(_speed[0] + (_z[1] - _z[0] - GAP) * 0.6, 0.0))
		_speed[index] = move_toward(_speed[index], wanted, (ACCEL if wanted > _speed[index]
			else BRAKE) * delta)
		_z[index] -= _speed[index] * delta
	_place()
	if blocking and _speed[0] < 0.05 and _van_in_the_way(van_south, front_z(0)) \
			and front_z(0) - van_south <= STOP_SHORT + 1.5:
		stopped_short = true
	if stopped_short:
		if _speed[1] < 0.05:
			running = false
		return
	if not blocking:
		var near := false
		for suv in suvs:
			near = near or _flat(suv.global_position, vehicle.global_position) < TOO_CLOSE
		_close_for = _close_for + delta if near else 0.0
		if _close_for >= SPOTTED_AFTER:
			_fail(SEEN)
			return
	if line != null and front_z(0) < float(line.get("LINE_Z")) - 3.0 \
			and bool(vehicle.get("headlights_on")):
		var ahead := _z[0] - vehicle.global_position.z
		if ahead > 0.0 and ahead <= LIGHTS_SEEN and absf(vehicle.global_position.x - 726.0) < 15.0:
			_fail(LIGHTS)
			return
	if _z[0] < THROUGH_Z:
		_fail(THROUGH)


func _fail(words: String) -> void:
	running = false
	failed.emit(words)


## The van's southmost point (z), its footprint's.
func _van_south() -> float:
	var at := vehicle.global_position
	var ahead := -vehicle.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var right := ahead.cross(Vector3.UP)
	var south := -INF
	for corner in [at + ahead * VAN_FRONT + right * VAN_HALF_WIDTH,
			at + ahead * VAN_FRONT - right * VAN_HALF_WIDTH,
			at - ahead * VAN_REAR + right * VAN_HALF_WIDTH,
			at - ahead * VAN_REAR - right * VAN_HALF_WIDTH]:
		south = maxf(south, corner.z)
	return south


## Whether the van stands ahead of an SUV's `front` in their way (within IN_THE_WAY of it).
func _van_in_the_way(van_south: float, front: float) -> bool:
	return van_south < front and absf(vehicle.global_position.x - _x_at(vehicle.global_position.z)) \
		< IN_THE_WAY + VAN_HALF_WIDTH


func _x_at(z: float) -> float:
	if z >= TAPER.x:
		return EAST_LANE_X
	if z <= TAPER.y:
		return CHUTE_X
	return lerpf(EAST_LANE_X, CHUTE_X, (TAPER.x - z) / (TAPER.x - TAPER.y))


func _place() -> void:
	for index in range(suvs.size()):
		var z := _z[index]
		var x := _x_at(z)
		var ahead := Vector3(_x_at(z - 1.0) - x, 0.0, -1.0).normalized()
		var at := Vector3(x, _ground(Vector3(x, 0.0, z)), z)
		suvs[index].call("place", Transform3D(Basis.looking_at(ahead, Vector3.UP), at))


func _ground(at: Vector3) -> float:
	var skip := _skip.duplicate()
	if vehicle != null:
		skip.append(vehicle.get_rid())
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0, at + Vector3.DOWN * 3.0,
		1, skip)
	var hit := (suvs[0] as Node3D).get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
