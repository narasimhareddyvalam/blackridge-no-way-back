extends Node
## Adrian's SUV after the van across the airfield (spec §6.4 step 11: "Adrian's SUV comes after you
## across the airfield"; rework Plan C part 3b), the one writer of its SUV's place while it
## follows. Off the roads, it drives the van's own trail, its gap behind along it, on the ground,
## turning no faster than TURN_RATE. The trail is where the van has driven forwards: a point every
## TRAIL_STEP metres whichever way it goes; when the van drives on from somewhere back along it (a
## turn made by backing up), the trail is cut there first; a van that moves further than JUMP in
## one tick (recovered) has the SUV set GAP behind it, its trail begun again. Bumper to bumper it
## keeps BUMPER from the van by the bodies' real gap as well as along the trail, braking on its
## stopping distance; it backs off from a van that backs towards it, and never moves closer to a van
## near it beside or behind. It doesn't shoot: his daughter is in the van. stop_at() takes it the
## last stretch: in on the stop's own line, SLIDE_IN metres of it, braking hard to the stop.

const TRAIL_STEP := 1.0
const JUMP := 10.0
## Its top speed, pull, braking and backing (m/s, m/s²); how hard it closes on its place; how fast
## it turns (rad/s), and its speed while it is still turning onto its way.
const CRUISE := 20.0
const ACCEL := 5.0
const BRAKE := 9.0
const REVERSE := 6.0
const CLOSE_RATE := 0.8
const TURN_RATE := 1.6
const TURNING_SPEED := 4.0
const TURNING := deg_to_rad(25.0)
## The bodies (m): its half length and width (a 2015 Suburban's, kept since the Escalade took its
## place, 2026-12-20: its 5.382 m body sits 0.16 m inside each end, and the missions' tests read
## 2.85); the van's front and rear from its origin, and its half width; the gap it keeps; how near
## a van beside or behind it (not within AHEAD of its way) is near enough that it moves no nearer.
const HALF_LENGTH := 2.85
const HALF_WIDTH := 1.02
const VAN_FRONT := 2.52
const VAN_REAR := 3.01
const VAN_HALF_WIDTH := 1.0
const BUMPER := 4.0
const NEAR := 6.0
const AHEAD := deg_to_rad(30.0)
## The last stretch: its speed in and its braking (m/s, m/s²); how far back on the stop's line it
## comes in from; how far off the line, and how far turned, still counts as lined up.
const STOP_SPEED := 8.0
const STOP_BRAKE := 6.0
const SLIDE_IN := 12.0
const ON_LINE := 1.5
const LINED_UP := deg_to_rad(20.0)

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
var _van_last := Vector3.INF
var _heading := 0.0
var _stopping := false
var _stop := Transform3D.IDENTITY
var _skip: Array[RID] = []


## Sets it after `van` with `chaser` from where the SUV stands, `keep` metres behind along the
## van's trail.
func setup(chaser: Node3D, van: Node3D, keep: float) -> void:
	suv = chaser
	target = van
	gap = keep
	_skip.clear()
	_skip.append((suv as CollisionObject3D).get_rid())
	_skip.append((van as CollisionObject3D).get_rid())
	_begin_trail(suv.global_position, van.global_position)
	_heading = suv.global_rotation.y
	_van_last = van.global_position
	if suv.has_method("set_high"):
		suv.call("set_high", true)


## The last stretch: to `place` and stopped there, facing its way. Unless it is already on the
## place's line behind it, near enough and facing its way, it is set SLIDE_IN metres back on that
## line (a cut hides it), and comes in from there.
func stop_at(place: Transform3D) -> void:
	_stop = place
	_stopping = true
	stopped = false
	if not is_instance_valid(suv):
		return
	var back := place.basis.z.normalized()
	var from := suv.global_position - place.origin
	var behind := from.dot(back)
	var off_line := absf(from.dot(place.basis.x.normalized()))
	var turned := absf(wrapf(suv.global_rotation.y - place.basis.get_euler().y, -PI, PI))
	if behind <= 0.5 or behind > SLIDE_IN + 5.0 or off_line > ON_LINE or turned > LINED_UP:
		var start := place.origin + back * SLIDE_IN
		start.y = _ground_y(start)
		suv.call("place", Transform3D(place.basis, start))
		_heading = place.basis.get_euler().y
	speed = maxf(speed, STOP_SPEED)


## At the stop at once (the scene that brought it in skipped).
func finish() -> void:
	if not _stopping or stopped or not is_instance_valid(suv):
		return
	suv.call("place", Transform3D(_stop.basis, Vector3(_stop.origin.x, _ground_y(_stop.origin),
		_stop.origin.z)))
	_heading = _stop.basis.get_euler().y
	stopped = true
	speed = 0.0


func _physics_process(delta: float) -> void:
	if not is_instance_valid(suv) or not is_instance_valid(target) or stopped:
		return
	if _stopping:
		_drive_to_stop(delta)
		return
	_record_van(delta)
	var at := suv.global_position
	var real := _body_gap(at, _heading)
	var way := _way_at(_along)
	var wanted := clampf(_van_flow + (_van_along - gap - _along) * CLOSE_RATE, -REVERSE, CRUISE)
	var room := minf(_van_along - _along - HALF_LENGTH - VAN_REAR, real)
	wanted = minf(wanted, sqrt(2.0 * BRAKE * maxf(room - BUMPER, 0.0)))
	if room < BUMPER:
		wanted = minf(wanted, -minf(REVERSE, (BUMPER - room) * 2.0))
	if absf(wrapf(way - _heading, -PI, PI)) > TURNING:
		wanted = clampf(wanted, -TURNING_SPEED, TURNING_SPEED)
	speed = move_toward(speed, wanted, (ACCEL if absf(wanted) > absf(speed) else BRAKE) * delta)
	var next_along := clampf(_along + speed * delta, 0.0, _lengths[_lengths.size() - 1])
	var next := _point_at(next_along)
	var heading := _heading + clampf(wrapf(way - _heading, -PI, PI), -TURN_RATE * delta,
		TURN_RATE * delta)
	if real < NEAR and not _van_ahead(at, way) and _closer(at, _heading, next, heading):
		speed = 0.0
		next_along = _along
		next = at
		heading = _heading
	_along = next_along
	_heading = heading
	next.y = _ground_y(next)
	suv.call("place", Transform3D(Basis(Vector3.UP, _heading), next))


## Whether the van is ahead of the SUV at `at` going `way`: further along the trail and within
## AHEAD of its way.
func _van_ahead(at: Vector3, way: float) -> bool:
	var to := target.global_position - at
	var forwards := Vector2(-sin(way), -cos(way))
	var flat := Vector2(to.x, to.z)
	return _van_along > _along and flat.length() > 0.01 \
		and forwards.angle_to(flat.normalized()) <= AHEAD and forwards.angle_to(
		flat.normalized()) >= -AHEAD


## Whether the SUV from `at` facing `heading` to `next` facing `turned` comes nearer the van: its
## body's gap less, or its move towards the van at all.
func _closer(at: Vector3, heading: float, next: Vector3, turned: float) -> bool:
	if _body_gap(next, turned) < _body_gap(at, heading) - 0.0001:
		return true
	var step := Vector2(next.x - at.x, next.z - at.z)
	var to := Vector2(target.global_position.x - at.x, target.global_position.z - at.z)
	return step.dot(to) > 0.000001


## The van's trail grown as it goes forwards (a point every TRAIL_STEP metres, cut back to where
## it is first when it drives on from back along it), its place along the trail and its speed
## along it; a jump begins it again.
func _record_van(delta: float) -> void:
	var at := target.global_position
	if _van_last != Vector3.INF and _flat(at, _van_last) > JUMP:
		_jumped(at)
	var forwards := (at - _van_last).dot(-target.global_basis.z) > 0.0005 \
		if _van_last != Vector3.INF else false
	_van_last = at
	var last := _trail[_trail.size() - 1]
	if forwards and _flat(at, last) >= TRAIL_STEP:
		var along := _project(at)
		if along < _lengths[_lengths.size() - 1] - TRAIL_STEP:
			if along > _along + 0.5:
				_cut(along)
			else:
				_begin_trail(suv.global_position, at)
		if _flat(at, _trail[_trail.size() - 1]) >= TRAIL_STEP:
			_add_point(at)
	_van_along = _project(at)
	if _van_was != INF:
		_van_flow = lerpf(_van_flow, (_van_along - _van_was) / maxf(delta, 0.0001), 0.25)
	_van_was = _van_along


## The van recovered somewhere else: the SUV set GAP behind it on the ground, facing it, its trail
## begun again from there.
func _jumped(at: Vector3) -> void:
	var back := target.global_basis.z
	back.y = 0.0
	var behind := at + back.normalized() * gap
	behind.y = _ground_y(behind)
	var toward := at - behind
	_heading = atan2(-toward.x, -toward.z)
	suv.call("place", Transform3D(Basis(Vector3.UP, _heading), behind))
	_begin_trail(behind, at)
	speed = 0.0


func _begin_trail(from: Vector3, to: Vector3) -> void:
	_trail = PackedVector3Array([from])
	_lengths = PackedFloat32Array([0.0])
	if _flat(from, to) > 0.05:
		_add_point(to)
	_along = 0.0
	_van_was = INF
	_van_flow = 0.0


## The trail cut back to `along` metres (where the van drove on from).
func _cut(along: float) -> void:
	var cut_at := _point_at(along)
	var keep := 1
	while keep < _lengths.size() and _lengths[keep] < along:
		keep += 1
	_trail.resize(keep)
	_lengths.resize(keep)
	if _flat(cut_at, _trail[keep - 1]) > 0.01:
		_add_point(cut_at)
	_van_was = INF


func _add_point(at: Vector3) -> void:
	var last := _trail[_trail.size() - 1]
	_lengths.append(_lengths[_lengths.size() - 1] + _flat(at, last))
	_trail.append(at)


## How far along the trail `at` lies (m), measured on past its end when beyond it (so the van's
## speed along it reads smoothly between its points).
func _project(at: Vector3) -> float:
	var best := INF
	var found := 0.0
	var count := _trail.size()
	if count < 2:
		return 0.0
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
	var count := _trail.size()
	if count < 2:
		return _trail[0]
	var index := clampi(_lengths.bsearch(along), 1, count - 1)
	var span := maxf(_lengths[index] - _lengths[index - 1], 0.0001)
	return _trail[index - 1].lerp(_trail[index], clampf((along - _lengths[index - 1]) / span, 0.0,
		1.0))


## The heading of the trail at `along` (radians, as rotation.y), or the SUV's own where the trail
## gives none.
func _way_at(along: float) -> float:
	var end := _lengths[_lengths.size() - 1]
	var ahead := _point_at(minf(along + 2.0, end)) - _point_at(maxf(along - 2.0, 0.0))
	ahead.y = 0.0
	return atan2(-ahead.x, -ahead.z) if ahead.length() > 0.05 else _heading


## The gap between the SUV's body at `at` facing `heading` and the van's (m), along the line
## between them (0 where they touch).
func _body_gap(at: Vector3, heading: float) -> float:
	var van_at := target.global_position
	var to := Vector2(van_at.x - at.x, van_at.z - at.z)
	var apart := to.length()
	if apart < 0.01:
		return 0.0
	var line := to / apart
	var own := Vector2(-sin(heading), -cos(heading))
	var van_ahead := Vector2(-target.global_basis.z.x, -target.global_basis.z.z).normalized()
	var own_reach := absf(line.dot(own)) * HALF_LENGTH + absf(line.cross(own)) * HALF_WIDTH
	var toward_front := (-line).dot(van_ahead) > 0.0
	var van_reach := absf(line.dot(van_ahead)) * (VAN_FRONT if toward_front else VAN_REAR) \
		+ absf(line.cross(van_ahead)) * VAN_HALF_WIDTH
	return maxf(apart - own_reach - van_reach, 0.0)


func _drive_to_stop(delta: float) -> void:
	var at := suv.global_position
	var back := _stop.basis.z.normalized()
	var across := _stop.basis.x.normalized()
	var left := (at - _stop.origin).dot(back)
	speed = minf(STOP_SPEED, maxf(sqrt(2.0 * STOP_BRAKE * maxf(left, 0.0)), 0.6))
	var step := minf(maxf(left, 0.0), speed * delta)
	at -= back * step
	var off := (at - _stop.origin).dot(across)
	at -= across * clampf(off, -delta, delta)
	var wanted := _stop.basis.get_euler().y
	_heading += clampf(wrapf(wanted - _heading, -PI, PI), -TURN_RATE * delta, TURN_RATE * delta)
	at.y = _ground_y(at)
	suv.call("place", Transform3D(Basis(Vector3.UP, _heading), at))
	if left - step <= 0.02:
		_heading = wanted
		suv.call("place", Transform3D(Basis(Vector3.UP, wanted), Vector3(_stop.origin.x,
			_ground_y(_stop.origin), _stop.origin.z)))
		stopped = true
		speed = 0.0


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _ground_y(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 10.0,
		at + Vector3.DOWN * 10.0, 1, _skip)
	var hit := suv.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y
