extends Node
## Adrian's SUV after the van across the airfield (spec §6.4 step 11: "Adrian's SUV comes after you
## across the airfield"; rework Plan C part 3b), the one writer of its SUV's place while it
## follows. Off the roads, it drives the van's own trail (the van's places every TRAIL_STEP metres,
## from where the SUV began), its gap behind along it, on the ground and facing its way. Bumper to
## bumper it keeps BUMPER from the van, braking on its stopping distance, and backs off along the
## trail when the van backs towards it. It doesn't shoot: his daughter is in the van. stop_at()
## takes it the last stretch, straight, to a stop.

const TRAIL_STEP := 1.0
## Its top speed, pull, braking and backing (m/s, m/s²); how hard it closes on its place.
const CRUISE := 20.0
const ACCEL := 5.0
const BRAKE := 9.0
const REVERSE := 3.0
const CLOSE_RATE := 0.8
## The bodies (m): its half length; the van's box behind its middle; the gap it keeps.
const HALF_LENGTH := 2.85
const VAN_REAR := 3.01
const BUMPER := 2.0
## The last stretch to a stop: its speed (m/s) and how fast it turns to its heading (rad/s).
const STOP_SPEED := 6.0
const STOP_TURN := 2.5
const SLIDE_IN := 20.0

var suv: Node3D
var target: Node3D
var gap := 12.0
var speed := 0.0
var stopped := false
var _trail := PackedVector3Array()
var _lengths := PackedFloat32Array()
var _along := 0.0
var _van_along := 0.0
var _van_was := INF
var _van_flow := 0.0
var _stopping := false
var _stop := Transform3D.IDENTITY
var _skip: Array[RID] = []


## Sets it after `van` with `chaser` from where the SUV stands, `keep` metres behind along the
## van's trail.
func setup(chaser: Node3D, van: Node3D, keep: float) -> void:
	suv = chaser
	target = van
	gap = keep
	_trail = PackedVector3Array([suv.global_position])
	_lengths = PackedFloat32Array([0.0])
	_add_point(van.global_position)
	_along = 0.0
	_skip.clear()
	_skip.append((suv as CollisionObject3D).get_rid())
	_skip.append((van as CollisionObject3D).get_rid())
	if suv.has_method("set_high"):
		suv.call("set_high", true)


## The last stretch: straight to `place` and stopped there, facing its way; from SLIDE_IN metres
## behind `place` when it's further off than that (it comes in on the place's own line).
func stop_at(place: Transform3D) -> void:
	_stop = place
	_stopping = true
	stopped = false
	if is_instance_valid(suv) and suv.global_position.distance_to(place.origin) > SLIDE_IN + 5.0:
		var back := place.origin + place.basis.z * SLIDE_IN
		back.y = _ground_y(back)
		suv.call("place", Transform3D(place.basis, back))


func _physics_process(delta: float) -> void:
	if not is_instance_valid(suv) or not is_instance_valid(target) or stopped:
		return
	if _stopping:
		_drive_to_stop(delta)
		return
	_record_van(delta)
	var wanted := clampf(_van_flow + (_van_along - gap - _along) * CLOSE_RATE, -REVERSE, CRUISE)
	var room := _van_along - _along - HALF_LENGTH - VAN_REAR
	wanted = minf(wanted, sqrt(2.0 * BRAKE * maxf(room - BUMPER, 0.0)))
	if room < BUMPER:
		wanted = minf(wanted, -minf(REVERSE, (BUMPER - room) * 2.0))
	speed = move_toward(speed, wanted, (ACCEL if wanted > speed else BRAKE) * delta)
	_along = clampf(_along + speed * delta, 0.0, _lengths[_lengths.size() - 1])
	var at := _point_at(_along)
	at.y = _ground_y(at)
	var ahead := _point_at(minf(_along + 2.0, _lengths[_lengths.size() - 1])) \
		- _point_at(maxf(_along - 2.0, 0.0))
	ahead.y = 0.0
	var basis := Basis.looking_at(ahead.normalized(), Vector3.UP) if ahead.length() > 0.05 \
		else suv.global_basis
	suv.call("place", Transform3D(basis, at))


## The van's trail grown as it goes on (a point every TRAIL_STEP metres beyond its end), and its
## place along the trail and speed along it (backing up its own trail counts back).
func _record_van(delta: float) -> void:
	var at := target.global_position
	var last := _trail[_trail.size() - 1]
	if Vector2(at.x - last.x, at.z - last.z).length() >= TRAIL_STEP and _beyond_end(at):
		_add_point(at)
	_van_along = _project(at)
	if _van_was != INF:
		_van_flow = lerpf(_van_flow, (_van_along - _van_was) / maxf(delta, 0.0001), 0.25)
	_van_was = _van_along


func _add_point(at: Vector3) -> void:
	var last := _trail[_trail.size() - 1]
	var step := Vector2(at.x - last.x, at.z - last.z).length()
	_lengths.append(_lengths[_lengths.size() - 1] + step)
	_trail.append(at)


## Whether `at` lies past the trail's end, going on its way (not back along it).
func _beyond_end(at: Vector3) -> bool:
	var count := _trail.size()
	if count < 2:
		return true
	var end := _trail[count - 1]
	var way := end - _trail[count - 2]
	return Vector2(at.x - end.x, at.z - end.z).dot(Vector2(way.x, way.z)) > 0.0


## How far along the trail `at` lies (m), measured on past its end when beyond it (so the van's
## speed along it reads smoothly between its points).
func _project(at: Vector3) -> float:
	var best := INF
	var found := 0.0
	var count := _trail.size()
	for index in range(maxi(count - 40, 1), count):
		var a := Vector2(_trail[index - 1].x, _trail[index - 1].z)
		var b := Vector2(_trail[index].x, _trail[index].z)
		var p := Vector2(at.x, at.z)
		var span := maxf((b - a).length_squared(), 0.0001)
		var share := maxf((p - a).dot(b - a) / span, 0.0)
		if index < count - 1:
			share = minf(share, 1.0)
		var near := p.distance_to(a.lerp(b, minf(share, 1.0)))
		if near < best:
			best = near
			found = _lengths[index - 1] + share * (b - a).length()
	return found


func _point_at(along: float) -> Vector3:
	var index := 1
	var count := _trail.size()
	if count < 2:
		return _trail[0]
	while index < count - 1 and _lengths[index] < along:
		index += 1
	var span := maxf(_lengths[index] - _lengths[index - 1], 0.0001)
	return _trail[index - 1].lerp(_trail[index], clampf((along - _lengths[index - 1]) / span, 0.0,
		1.0))


func _drive_to_stop(delta: float) -> void:
	var at := suv.global_position
	var to := Vector3(_stop.origin.x - at.x, 0.0, _stop.origin.z - at.z)
	var heading := suv.global_rotation.y
	var wanted := _stop.basis.get_euler().y
	if to.length() > 0.05:
		var stepping := minf(to.length(), maxf(1.0, minf(STOP_SPEED, to.length() * 2.0)) * delta)
		at += to.normalized() * stepping
	if to.length() < 1.5:
		heading += clampf(wrapf(wanted - heading, -PI, PI), -STOP_TURN * delta, STOP_TURN * delta)
	elif to.length() > 0.1:
		heading = atan2(-to.x, -to.z)
	at.y = _ground_y(at)
	suv.call("place", Transform3D(Basis(Vector3.UP, heading), at))
	if to.length() <= 0.05 and absf(wrapf(wanted - heading, -PI, PI)) < 0.02:
		suv.call("place", Transform3D(Basis(Vector3.UP, wanted), Vector3(_stop.origin.x,
			_ground_y(_stop.origin), _stop.origin.z)))
		stopped = true
		speed = 0.0


func _ground_y(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, _skip)
	var hit := suv.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y
