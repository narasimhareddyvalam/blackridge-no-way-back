extends Node
## A chasing SUV's driver (spec §9.2, the SUVs' pursuit; rework Plan C part 3), the one writer of
## its SUV's place. It drives the SUV along the ghat road (its points, with their height) as the
## oncoming van drives its own: a distance along the road, a lane, a speed capped on bends by its
## grip, so a low-grip SUV can't hold a hairpin. It follows the van along the road whichever way
## the van goes, turning round when the van has gone back past it, and holds its gap behind; with
## `pulls_alongside` it closes up beside the cab on a straight where the road has room, clear of
## the van's side, to shoot through the glass, then drops back. Bumper to bumper it keeps BUMPER
## from the van and from the other SUVs it's told of, braking on its stopping distance, and backs
## off a van that backs towards it.
## It sees the van, never through cover: lit, within SIGHT_LIT (and its headlights' glow round a
## bend within SIGHT_GLOW); dark and moving, within SIGHT_DARK; dark and stopped, only beside it;
## and any van standing in its own lane within BEAM_REACH, lit by its own lights. It remembers
## where it last saw the van for MEMORY seconds, and for as long as it's near where it saw the van
## stop, so switching off in plain sight doesn't lose them. Not knowing where the van is, it drives
## on, expecting it ahead; passing the van's place by LOST_PAST without knowing it, it has lost the
## van (once) and drives on. In sight and in range its man fires from the window: a flash, a shot,
## and a hit on the van's body or the cab's glass, reported (the mission owns health and marks).
## Started off the road, it first drives straight onto it. A spin-out sends it off the road where
## it crosses a set sample, stopped.

signal fired(at: Vector3, normal: Vector3, glass: bool)
signal lost_van

const SHOT = preload("res://features/audio/last_run/pistol_shot.wav")
const SPACING := 2.0
## Its top speed, pull, braking and backing (m/s, m/s²); how far ahead it reads a bend.
const CRUISE := 30.0
const ACCEL := 5.0
const BRAKE := 9.0
const REVERSE := 3.0
const LOOK_AHEAD := 24.0
## Its lane off the road's middle (right of its way), and how fast it changes lanes.
const LANE := 1.4
const LANE_RATE := 3.0
## The bodies (m): its half length and width (a 2015 Suburban's, kept since the Escalade took its
## place, 2026-12-20: its 5.382 m body sits 0.16 m inside each end, and the missions' tests read
## 2.85); the van's box ahead of and behind its middle, and its half width; nearer than PASSING
## side to side they can't pass (it's in its lane); the gap it keeps bumper to bumper; how hard it
## closes on its place.
const HALF_LENGTH := 2.85
const HALF_WIDTH := 1.02
const VAN_FRONT := 2.52
const VAN_REAR := 3.01
const VAN_HALF_WIDTH := 1.0
const PASSING := 2.25
const BUMPER := 2.0
const CLOSE_RATE := 0.8
## What it sees (m), what counts as moving (m/s), how long it remembers (s) and how near the place
## it saw the van stop it keeps remembering it (m).
const SIGHT_LIT := 80.0
const SIGHT_GLOW := 30.0
const SIGHT_DARK := 25.0
## A dark van stopped off the road is seen within its beams' reach when inside this half angle
## (degrees) of the SUV's heading, its low beams' spread (Claude Code's choice, 2026-12-20: the
## forest track); deep among the trees it stays hidden (they block the line).
const BEAM_HALF_ANGLE := 25.0
const SIGHT_STOPPED := 4.0
const BEAM_REACH := 30.0
const MOVING := 1.0
const MEMORY := 4.0
const REMEMBER_REACH := 40.0
## The van behind it, known and going the other way, this long (s): it turns round.
const TURN_AFTER := 1.5
const LOST_PAST := 20.0
## Further than this from the road sample found near its last, the van has jumped.
const JUMPED := 25.0
## Its man's fire: the range, the beat between shots (s), the share that hit nothing, and the
## front passenger's window he leans out of (the SUV's own frame; it faces -Z).
const FIRE_RANGE := 35.0
const FIRE_EVERY := Vector2(0.9, 1.6)
const MISS := 0.35
const WINDOW := Vector3(0.95, 1.45, -0.6)
## Pulling alongside: only on a straight (a bend cap above STRAIGHT), for ALONGSIDE_FOR seconds
## level with the cab (given up after ALONGSIDE_MAX), then back behind for at least BACK_FOR;
## ALONGSIDE_CLEAR between the bodies' sides, closing on the cab at no more than
## ALONGSIDE_CLOSING (m/s) faster than the van; back in its lane only once clear behind the van.
const STRAIGHT := 18.0
const ALONGSIDE_FOR := 4.0
const ALONGSIDE_MAX := 12.0
const BACK_FOR := 5.0
const ALONGSIDE_CLEAR := 0.35
const ALONGSIDE_CLOSING := 4.0
## Driving onto the road; the spin-out (seconds, turns, metres slid off its lane).
const JOIN_SPEED := 9.0
const SPIN_SECONDS := 2.0
const SPIN_TURNS := 1.3
const SPIN_SLIDE := 3.5

var suv: Node3D
var road: RefCounted
var target: Node3D
var distance := 0.0
var speed := 0.0
var gap := 16.0
var grip := 6.0
var pulls_alongside := false
var lost := false
var out := false
var _rng := RandomNumberGenerator.new()
var _dir := -1
var _lane := LANE
var _fire_in := 1.0
var _spin_at := -1
var _spin_side := 0.0
var _spin_t := -1.0
var _spin_yaw := 0.0
var _spin_speed := 0.0
var _spin_lane := 0.0
var _joining := false
var _join_to := Vector3.ZERO
var _van_index := 0
var _van_at := 0.0
var _van_was_at := INF
var _van_flow := 0.0
var _van_last := Vector3.INF
var _van_speed := 0.0
var _seen_ago := INF
var _seen_at := 0.0
var _seen_spot := Vector3.INF
var _behind_for := 0.0
var _alongside := false
var _phase := 0.0
var _level_for := 0.0
var _others: Array[Node3D] = []
var _flash: OmniLight3D
var _sound: AudioStreamPlayer3D
var _skip: Array[RID] = []


## Sets it after `van` with `chaser` from `start`: `keep` metres behind, its grip on bends
## `bend_grip`, its man's fire from its own seeded `seed`.
func setup(chaser: Node3D, ghat_road: RefCounted, van: Node3D, start: Transform3D, keep: float,
		bend_grip: float, seed: int) -> void:
	suv = chaser
	road = ghat_road
	target = van
	gap = keep
	grip = bend_grip
	_rng.seed = seed
	_fire_in = _rng.randf_range(FIRE_EVERY.x, FIRE_EVERY.y)
	var index := _nearest_index(start.origin, -1)
	distance = index * SPACING
	_van_index = _nearest_index(van.global_position, -1)
	_van_at = _along(van.global_position, _van_index)
	_dir = 1 if _van_at >= distance else -1
	var points: PackedVector3Array = road.points
	var flat := Vector2(start.origin.x - points[index].x, start.origin.z - points[index].z)
	_joining = flat.length() > _half_width(distance) + 1.0
	_join_to = _on_road(distance, _lane).origin
	suv.call("place", start)
	_skip.clear()
	_skip.append((suv as CollisionObject3D).get_rid())
	_skip.append((van as CollisionObject3D).get_rid())
	_flash = OmniLight3D.new()
	_flash.light_color = Color(1.0, 0.78, 0.45)
	_flash.light_energy = 0.0
	_flash.omni_range = 5.0
	suv.add_child(_flash)
	_flash.position = WINDOW + Vector3(0.3, 0.0, 0.0)
	_sound = AudioStreamPlayer3D.new()
	_sound.stream = SHOT
	_sound.bus = "Ambience"
	suv.add_child(_sound)
	_sound.position = WINDOW
	if suv.has_method("set_high"):
		suv.call("set_high", true)


## Another chasing SUV (`body`): its sight looks past it, and it keeps clear of it on the road.
func ignore(body: Node3D) -> void:
	if body == null or body == suv:
		return
	_others.append(body)
	if body is CollisionObject3D:
		_skip.append((body as CollisionObject3D).get_rid())


## Whether it is spinning out now (rework Plan E part 1: the spin-out's moment).
func spinning() -> bool:
	return _spin_t >= 0.0


## Where it crosses road sample `index`, it spins out and stops off the road.
func spin_out_at(index: int) -> void:
	_spin_at = index
	_spin_side = signf(distance - index * SPACING)
	if is_zero_approx(_spin_side):
		_spin_side = float(-_dir)


## Whether it sees the van now: its lights' glow round a bend, a van in its own lane in its beams,
## or within the reach its lights and motion allow; nothing between.
## Whether it knows where the van is: in sight, or remembered where it last saw it.
func knows() -> bool:
	return sees() or _remembers()


func sees() -> bool:
	if not is_instance_valid(target) or not is_instance_valid(suv):
		return false
	var eye := suv.global_transform * WINDOW
	var aim := target.global_position + Vector3.UP * 1.3
	var far := eye.distance_to(aim)
	var lit := bool(target.get("headlights_on"))
	if lit and far <= SIGHT_GLOW:
		return true
	var ahead := (_van_at - distance) * _dir
	var in_beams := ahead > 0.0 and ahead < BEAM_REACH + HALF_LENGTH and _in_its_lane()
	if not lit and far <= BEAM_REACH:
		var heading := -suv.global_transform.basis.z
		var spread := heading.dot((aim - eye).normalized())
		in_beams = in_beams or spread >= cos(deg_to_rad(BEAM_HALF_ANGLE))
	var reach := SIGHT_LIT
	if not lit:
		reach = SIGHT_DARK if _van_speed > MOVING else SIGHT_STOPPED
	if far > reach and not in_beams:
		return false
	var query := PhysicsRayQueryParameters3D.create(eye, aim, 1, _skip)
	return suv.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(suv) or not is_instance_valid(target) or road == null:
		return
	_track_van(delta)
	if _flash.light_energy > 0.0:
		_flash.light_energy = maxf(0.0, _flash.light_energy - delta * 75.0)
	if _spin_t >= 0.0:
		_spin(delta)
		return
	if out:
		return
	if _joining:
		_join(delta)
		return
	if _spin_at >= 0 and signf(distance - _spin_at * SPACING) != _spin_side:
		_spin_t = 0.0
		_spin_yaw = suv.global_rotation.y
		_spin_speed = maxf(speed, 8.0)
		_spin_lane = _lane
		return
	var seen := sees()
	if seen:
		_seen_ago = 0.0
		_seen_at = _van_at
		_seen_spot = target.global_position
	else:
		_seen_ago += delta
	var known := seen or _remembers()
	_turn_round(delta, known)
	_follow(delta, seen, known)
	if not known and not lost and (distance - (_van_at + LOST_PAST * _dir)) * _dir >= 0.0:
		lost = true
		lost_van.emit()
	if seen and not lost:
		_fire_in -= delta
		if _fire_in <= 0.0:
			_fire_in = _rng.randf_range(FIRE_EVERY.x, FIRE_EVERY.y)
			if (suv.global_transform * WINDOW).distance_to(target.global_position) <= FIRE_RANGE:
				_shoot()
	else:
		_fire_in = maxf(_fire_in, 0.3)
	suv.call("place", _on_road(distance, _lane))


## Whether it still knows where the van is though it can't see it: for MEMORY seconds after it
## last did, and while the van stands where it was last seen with this SUV near that place.
func _remembers() -> bool:
	if lost or _seen_spot == Vector3.INF:
		return false
	if _seen_ago < MEMORY:
		return true
	return target.global_position.distance_to(_seen_spot) < 3.0 \
		and absf(distance - _seen_at) < REMEMBER_REACH


## Turning round when the van, known, has been behind it going the other way for a moment.
func _turn_round(delta: float, known: bool) -> void:
	var behind := (_van_at - distance) * _dir < -HALF_LENGTH
	if known and behind and _van_flow * _dir < -MOVING:
		_behind_for += delta
		if _behind_for >= TURN_AFTER:
			_dir = -_dir
			speed = 0.0
			_behind_for = 0.0
			_alongside = false
			_lane = LANE
	else:
		_behind_for = 0.0


## Its speed toward its place behind the van (or beside its cab), capped on bends, by its stopping
## distance to the van or another SUV in its lane, and by what's behind it when it backs off; then
## the lane it wants.
func _follow(delta: float, seen: bool, known: bool) -> void:
	_phase += delta
	var beside := _alongside_lane()
	if pulls_alongside and seen and not lost:
		var straight := _bend_speed() >= STRAIGHT and beside != INF
		if _alongside and absf(_van_at + 1.2 * _dir - distance) < 1.5:
			_level_for += delta
		if _alongside and (not straight or _level_for >= ALONGSIDE_FOR
				or _phase >= ALONGSIDE_MAX):
			_alongside = false
			_phase = 0.0
		elif not _alongside and straight and _phase >= BACK_FOR \
				and absf(_van_at - distance) < gap + 10.0:
			_alongside = true
			_phase = 0.0
			_level_for = 0.0
	elif _alongside:
		_alongside = false
		_phase = 0.0
	var wanted := CRUISE
	if known and not lost:
		var goal := _van_at + (1.2 if _alongside else -gap) * _dir
		var closing := (goal - distance) * _dir * CLOSE_RATE
		if _alongside:
			closing = clampf(closing, -ALONGSIDE_CLOSING, ALONGSIDE_CLOSING)
		wanted = clampf(_van_flow * _dir + closing, -REVERSE, CRUISE)
	wanted = minf(wanted, _bend_speed())
	var room_ahead := INF
	var room_behind := INF
	var van_ahead := (_van_at - distance) * _dir
	if not lost and _in_its_lane():
		var faces_same := _van_faces_my_way()
		if van_ahead > 0.0:
			room_ahead = van_ahead - HALF_LENGTH - (VAN_REAR if faces_same else VAN_FRONT)
		else:
			room_behind = -van_ahead - HALF_LENGTH - (VAN_FRONT if faces_same else VAN_REAR)
	for other in _others:
		if not is_instance_valid(other) or not other.is_inside_tree():
			continue
		var near := _nearest_index(other.global_position, int(distance / SPACING))
		var at := _along(other.global_position, near)
		if absf(_lateral(other.global_position, near) - _lane * _dir) >= PASSING:
			continue
		var apart := (at - distance) * _dir
		if apart > 0.0:
			room_ahead = minf(room_ahead, apart - HALF_LENGTH * 2.0)
		else:
			room_behind = minf(room_behind, -apart - HALF_LENGTH * 2.0)
	wanted = minf(wanted, _stopping(room_ahead))
	if room_ahead < BUMPER:
		wanted = minf(wanted, -minf(REVERSE, (BUMPER - room_ahead) * 2.0))
	wanted = maxf(wanted, -minf(_stopping(room_behind), REVERSE))
	speed = move_toward(speed, wanted, (ACCEL if wanted > speed else BRAKE) * delta)
	distance += speed * _dir * delta
	var lane_goal := beside if _alongside and beside != INF else LANE
	if not _alongside and not _clear_behind():
		lane_goal = _lane
	_lane = move_toward(_lane, lane_goal, LANE_RATE * delta)


## Whether it's far enough behind the van to come back into its lane (or the van is far off).
func _clear_behind() -> bool:
	var van_ahead := (_van_at - distance) * _dir
	return van_ahead > HALF_LENGTH + VAN_REAR + 0.5 or absf(van_ahead) > 30.0


## The speed it can still stop from in `room` metres short of BUMPER (any speed with nothing
## there).
func _stopping(room: float) -> float:
	if room == INF:
		return INF
	return sqrt(2.0 * BRAKE * maxf(room - BUMPER, 0.0))


## Its lane beside the van's left side, clear by ALONGSIDE_CLEAR (metres right of the road's middle
## by its way), or INF where the road has no room for it there.
func _alongside_lane() -> float:
	var van_side := _lateral(target.global_position, _van_index) * _dir
	var lane := van_side - (VAN_HALF_WIDTH + HALF_WIDTH + ALONGSIDE_CLEAR)
	var edge := -_half_width(distance) + HALF_WIDTH - 0.15
	return lane if lane >= edge else INF


## Whether the van stands across its lane (it couldn't pass it).
func _in_its_lane() -> bool:
	return absf(_lateral(target.global_position, _van_index) - _lane * _dir) < PASSING


## Whether the van faces the way it drives.
func _van_faces_my_way() -> bool:
	var ahead := (_point_at(_van_at + 2.0) - _point_at(_van_at - 2.0)).normalized() * _dir
	return (-target.global_basis.z).dot(ahead) >= 0.0


## How far `at` (nearest road sample `near`) is right of the road's middle, by the road's own way
## (up its samples).
func _lateral(at: Vector3, near: int) -> float:
	var along := _along(at, near)
	var middle := _point_at(along)
	var ahead := (_point_at(along + 2.0) - _point_at(along - 2.0)).normalized()
	return (at - middle).dot(ahead.cross(Vector3.UP).normalized())


func _shoot() -> void:
	_flash.light_energy = 6.0
	_sound.play()
	var miss := _rng.randf() < MISS
	var van := target.global_transform
	var aim: Vector3
	if _alongside:
		aim = van * Vector3(-0.95, _rng.randf_range(1.35, 1.75), _rng.randf_range(-2.1, -1.2))
	else:
		aim = van * Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf_range(0.5, 1.9), 2.9)
	if miss:
		return
	var eye := suv.global_transform * WINDOW
	var query := PhysicsRayQueryParameters3D.create(eye, eye + (aim - eye) * 1.5, 2)
	var hit := suv.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.collider != target:
		return
	var local: Vector3 = van.affine_inverse() * (hit.position as Vector3)
	fired.emit(hit.position, hit.normal, local.z < -1.0 and local.y > 1.2)


## Its place on the road along `along`, `lane` metres right of the middle by its way, pitched with
## the road and facing its way.
func _on_road(along: float, lane: float) -> Transform3D:
	var middle := _point_at(along)
	var ahead := (_point_at(along + 2.0) - _point_at(along - 2.0)).normalized() * _dir
	var basis := Basis.looking_at(ahead, Vector3.UP)
	return Transform3D(basis, middle + basis.x * lane)


## Driving straight onto the road, stopping behind the van if it stands in the way.
func _join(delta: float) -> void:
	var at := suv.global_position
	var to := _join_to - at
	if to.length() < 0.6:
		_joining = false
		if absf(_van_flow) > MOVING:
			_dir = 1 if _van_flow > 0.0 else -1
		suv.call("place", _on_road(distance, _lane))
		return
	var van := target.global_position - at
	if Vector2(van.x, van.z).length() < HALF_LENGTH + VAN_REAR + BUMPER and van.dot(to) > 0.0:
		speed = 0.0
		return
	var step := to.normalized() * minf(to.length(), JOIN_SPEED * delta)
	var flat := Vector3(to.x, 0.0, to.z)
	var basis := Basis.looking_at(flat.normalized(), Vector3.UP) if flat.length() > 0.01 \
		else suv.global_basis
	suv.call("place", Transform3D(basis, at + step))
	speed = JOIN_SPEED


## The spin-out: a turn and more, sliding off its lane as it slows, then stopped where it ends.
func _spin(delta: float) -> void:
	_spin_t += delta
	var share := clampf(_spin_t / SPIN_SECONDS, 0.0, 1.0)
	var slowing := _spin_speed * (1.0 - share)
	distance += slowing * _dir * delta
	var slide := SPIN_SLIDE * (1.0 - (1.0 - share) * (1.0 - share))
	var place := _on_road(distance, _spin_lane + slide)
	var yaw := _spin_yaw + SPIN_TURNS * TAU * (1.0 - (1.0 - share) * (1.0 - share))
	var at := place.origin
	at.y = _ground_y(at)
	suv.call("place", Transform3D(Basis(Vector3.UP, yaw), at))
	if share >= 1.0:
		_spin_t = -1.0
		out = true
		speed = 0.0


## Where the van is on the road and how fast it moves along it, searched near where it was, or
## along the whole road when it has jumped (a retry, a recovery, a save loaded).
func _track_van(delta: float) -> void:
	var at := target.global_position
	_van_index = _nearest_index(at, _van_index)
	var points: PackedVector3Array = road.points
	if Vector2(points[_van_index].x - at.x, points[_van_index].z - at.z).length() > JUMPED:
		_van_index = _nearest_index(at, -1)
		_van_last = Vector3.INF
		_van_was_at = INF
	_van_at = _along(at, _van_index)
	if _van_last != Vector3.INF:
		_van_speed = lerpf(_van_speed, at.distance_to(_van_last) / maxf(delta, 0.0001), 0.25)
	if _van_was_at != INF:
		_van_flow = lerpf(_van_flow, (_van_at - _van_was_at) / maxf(delta, 0.0001), 0.25)
	_van_last = at
	_van_was_at = _van_at


func _bend_speed() -> float:
	var here := _point_at(distance + 2.0) - _point_at(distance - 2.0)
	var later_at := distance + LOOK_AHEAD * _dir
	var later := _point_at(later_at + 2.0) - _point_at(later_at - 2.0)
	var turn := absf(Vector2(here.x, here.z).angle_to(Vector2(later.x, later.z)))
	if turn < 0.01:
		return CRUISE
	return minf(CRUISE, sqrt(grip * LOOK_AHEAD / turn))


func _point_at(along: float) -> Vector3:
	var points: PackedVector3Array = road.points
	var index := clampi(int(along / SPACING), 0, points.size() - 2)
	return points[index].lerp(points[index + 1], clampf(along / SPACING - index, 0.0, 1.0))


func _half_width(along: float) -> float:
	var widths: PackedFloat32Array = road.half_widths
	return widths[clampi(int(along / SPACING), 0, widths.size() - 1)]


## The road sample nearest `at` (flat), searched round `near`, or the whole road when `near` < 0.
func _nearest_index(at: Vector3, near: int) -> int:
	var points: PackedVector3Array = road.points
	var from := 0 if near < 0 else maxi(near - 40, 0)
	var to := points.size() - 1 if near < 0 else mini(near + 40, points.size() - 1)
	var best := from
	for index in range(from, to + 1):
		if Vector2(points[index].x - at.x, points[index].z - at.z).length_squared() \
				< Vector2(points[best].x - at.x, points[best].z - at.z).length_squared():
			best = index
	return best


## How far along the road `at` is (m), from its nearest sample `index`.
func _along(at: Vector3, index: int) -> float:
	var points: PackedVector3Array = road.points
	var next := mini(index + 1, points.size() - 1)
	var tangent := (points[next] - points[maxi(index - 1, 0)]).normalized()
	return index * SPACING + (at - points[index]).dot(tangent)


func _ground_y(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0,
		at + Vector3.DOWN * 6.0, 1, _skip)
	var hit := suv.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y
