extends Node3D
## A patrol guard at the warehouse compound (Mission 2's step 6, the escape, #358). The model is
## "Security Guard - Rigged 3D Model" by qsardor57913 (CC BY 4.0, `patrol_guard.glb`,
## `tools/art/convert_patrol_guard.py`): a contract security officer in a grey uniform shirt, tie
## and duty belt, with Ethan's own Mixamo walk and idle. A torch clipped to his left epaulette
## lights the way he faces, as patrol officers carry them. He is unarmed (C51).
##
## He sees ahead in a cone, SIGHT metres and HALF_ANGLE either side of the way he faces, where
## nothing solid stands between his eyes and the point (`sees`). What he decides is a behaviour
## tree (Assignment 9, CHANGE-BRIEF.md §1, rules R6-R10), fed by his suspicion meter (R2, R3).
## Every physics tick he perceives Ethan (`target`, while `target_active` says Ethan is out where
## he can be seen), updates the meter and ticks the tree; the first branch that does not fail is
## what he does, and names his `state`:
##   notice: Ethan in sight: he stops and turns to him;
##   investigate: Ethan gone after a good look (the meter at INVESTIGATE_AT), or heard running
##     near: he walks to where Ethan was, looks left and right for SEARCH_SECONDS, then walks
##     back to where he left his round. Where he saw Ethan, he walks only as far as his body
##     can go in a straight line without meeting anything solid (`_reachable`; R8 as revised in
##     Assignment 10, after audit_guard_search.gd found him walking through the warehouse);
##   patrol: he walks his `route`, pausing at each end and turning there; standing, he looks side
##     to side (`scan`).
## He only decides what he does. The escape (`escape.gd`) reads his meter (`sight`) and decides
## when Ethan is caught. Held (`hold`, a test's or a cutscene's), he still perceives but does not
## move. The node faces its -Z, as Godot's nodes do.

const MODEL = preload("patrol_guard.glb")
const BT = preload("res://shared/ai/behaviour_tree/bt_node.gd")
const Selector = preload("res://shared/ai/behaviour_tree/selector.gd")
const Sequence = preload("res://shared/ai/behaviour_tree/sequence.gd")
const Condition = preload("res://shared/ai/behaviour_tree/condition.gd")
const Action = preload("res://shared/ai/behaviour_tree/action.gd")
const Meter = preload("res://shared/ai/suspicion_meter.gd")
const WALK_SPEED := 1.4
## The walk clip's own ground speed (convert_patrol_guard.py), so his feet do not slide.
const CLIP_SPEED := 1.738
const EYE := 1.62
const SIGHT := 15.0
const HALF_ANGLE := deg_to_rad(50.0)
const SOLID := 1 | 2
const TURN_RATE := deg_to_rad(120.0)
const BLEND := 0.25
const SCAN_PERIOD := 8.0
const TORCH_AT := Vector3(0.14, 1.42, -0.09)
const TORCH_DOWN := deg_to_rad(14.0)
## Where on Ethan he looks: his chest.
const CHEST := 1.2
## How sure he must be to go and look where Ethan was (R8).
const INVESTIGATE_AT := 0.3
## He hears Ethan running within this many metres (R10).
const HEARING := 6.0
const SEARCH_SECONDS := 4.0
const LOOK_SWING := deg_to_rad(60.0)
## The tree's top branches, in priority order, by the `state` each names.
const BRANCHES := ["notice", "investigate", "patrol"]
## His body, for the way he can walk: a man-sized capsule, its foot BODY_FOOT above his feet.
const BODY_RADIUS := 0.25
const BODY_HEIGHT := 1.6
const BODY_FOOT := 0.05
## How far short of something solid he stops.
const REACH_MARGIN := 0.1

var model_path := MODEL.resource_path
var start := Transform3D.IDENTITY
var route: Array[Vector3] = []
var pause := 3.0
var scan := 0.0
var torch: SpotLight3D
## Who he looks for (Ethan), and whether Ethan is out where he can be seen (the escape's).
var target: Node3D
var target_active: Callable
## His behaviour tree, the meter that feeds it, and his board for this tick (CHANGE-BRIEF.md §1).
var tree: Selector
var meter := Meter.new()
var board := {}
var state := "patrol"
## Where he will go and look (Vector3.INF: nowhere), and where he left his round to do it.
var look_at := Vector3.INF
var left_round := Vector3.INF
## How sure he is that someone is there, 0..1: the meter (the escape reads it, and resets it).
var sight: float:
	get:
		return meter.value
	set(value):
		meter.value = value
## Which point of the route he walks toward; past the last he turns back along it.
var leg := 0
var arrived_first := false
var _step := 1
var _wait := 0.0
var _held := false
var _scan_time := 0.0
var _yaw := 0.0
var _looked := 0.0
var _look_from := 0.0
var _body := CapsuleShape3D.new()
var _model: Node3D
var _player: AnimationPlayer


func _ready() -> void:
	_body.radius = BODY_RADIUS
	_body.height = BODY_HEIGHT
	_model = MODEL.instantiate() as Node3D
	_model.name = "Model"
	_model.rotation.y = PI
	add_child(_model)
	_player = _model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var holder := Node3D.new()
	holder.name = "Torch"
	add_child(holder)
	holder.position = TORCH_AT
	holder.rotation.x = -TORCH_DOWN
	var body := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 0.016
	tube.bottom_radius = 0.016
	tube.height = 0.13
	body.mesh = tube
	body.rotation.x = PI / 2.0
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.05, 0.05, 0.055)
	black.roughness = 0.5
	body.material_override = black
	holder.add_child(body)
	var lens := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.017
	disc.bottom_radius = 0.017
	disc.height = 0.004
	lens.mesh = disc
	lens.rotation.x = PI / 2.0
	lens.position = Vector3(0.0, 0.0, -0.066)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.97, 0.9)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.97, 0.9)
	glow.emission_energy_multiplier = 8.0
	lens.material_override = glow
	holder.add_child(lens)
	torch = SpotLight3D.new()
	torch.name = "Beam"
	torch.light_color = Color(1.0, 0.97, 0.9)
	torch.light_energy = 6.0
	torch.spot_range = 20.0
	torch.spot_angle = 22.0
	torch.spot_attenuation = 0.8
	torch.position = Vector3(0.0, 0.0, -0.07)
	holder.add_child(torch)
	tree = Selector.new("Patrol guard", [
		Sequence.new("Notice", [
			Condition.new("Sees him?", _seen),
			Action.new("Stop and face him", _face),
		]),
		Sequence.new("Investigate", [
			Condition.new("Somewhere to look?", _has_somewhere),
			Action.new("Walk there", _walk_there),
			Action.new("Look left and right", _look_around, func() -> void: _looked = 0.0),
			Action.new("Forget it", _forget),
		]),
		Sequence.new("Patrol", [
			Action.new("Walk his round", _walk_round),
		]),
	])


## Where he starts, the points he walks between, how long he waits at each end, and how far he
## looks to either side while he stands (radians).
func setup(at: Transform3D, points: Array[Vector3], wait: float, look: float) -> void:
	start = at
	route = points
	pause = wait
	scan = look
	reset()


func reset() -> void:
	global_transform = start
	_yaw = start.basis.get_euler().y
	leg = 0
	_step = 1
	_wait = 0.0
	_held = false
	_scan_time = 0.0
	meter.reset()
	look_at = Vector3.INF
	left_round = Vector3.INF
	_looked = 0.0
	state = "patrol"
	board = {"tick": 0, "delta": 0.0, "seen": false}
	tree.reset()
	arrived_first = route.is_empty()
	_play("Idle")


## Holds him still at `at` (a test's or a cutscene's).
func hold(at: Transform3D) -> void:
	_held = true
	global_transform = at
	_yaw = at.basis.get_euler().y
	meter.reset()
	_play("Idle")


func clip() -> String:
	return _player.current_animation


func facing() -> Vector3:
	return -global_basis.z


## How high above `who`'s feet he looks for his chest: Ethan's own (lower crouched), else CHEST.
func _chest_of(who: Node3D) -> float:
	return float(who.call("chest_height")) if who.has_method("chest_height") else CHEST


## Whether he sees `point`: within SIGHT, within HALF_ANGLE of the way he faces, and nothing solid
## between his eyes and it (the world, layer 1, or a van, layer 2) but what `exclude` lists.
func sees(point: Vector3, exclude: Array[RID] = []) -> bool:
	var eye := global_position + Vector3.UP * EYE
	var flat := Vector3(point.x - eye.x, 0.0, point.z - eye.z)
	if flat.length() > SIGHT:
		return false
	var ahead := facing()
	ahead.y = 0.0
	if flat.length() > 0.01 and ahead.normalized().angle_to(flat.normalized()) > HALF_ANGLE:
		return false
	var query := PhysicsRayQueryParameters3D.create(eye, point, SOLID, exclude)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _physics_process(delta: float) -> void:
	var seen := _perceive(delta)
	if _held:
		return
	board["tick"] = int(board.get("tick", 0)) + 1
	board["delta"] = delta
	board["seen"] = seen
	tree.tick(self, board)
	state = BRANCHES[tree.winner] if tree.winner >= 0 else "patrol"


## This tick's look and listen: the meter rises or drains (R2, R3); a good look or running feet
## near him give him somewhere to look (R8, R10). Returns whether he sees Ethan now.
func _perceive(delta: float) -> bool:
	var out := target != null and (not target_active.is_valid() or bool(target_active.call()))
	if not out:
		meter.update(false, INF, 0.0, delta)
		board["seen"] = false
		return false
	var chest := target.global_position + Vector3.UP * _chest_of(target)
	var exclude: Array[RID] = []
	if target is CollisionObject3D:
		exclude.append((target as CollisionObject3D).get_rid())
	var seen := sees(chest, exclude)
	var distance := _flat_to(target.global_position)
	var speed := _speed_of(target)
	meter.update(seen, distance, speed, delta)
	board["distance"] = distance
	if seen:
		if meter.value >= INVESTIGATE_AT:
			_mark(_reachable(target.global_position))
	elif speed > Meter.RUNNING_SPEED and distance <= HEARING:
		meter.value = maxf(meter.value, INVESTIGATE_AT)
		_mark(target.global_position if _clear_to(target.global_position)
			else global_position)
	return seen


## How far toward `point` he can walk: the point itself when his body can go straight there
## without meeting anything solid (the world, layer 1, or a van, layer 2), else REACH_MARGIN short
## of the first solid thing on the way (R8, revised in Assignment 10).
func _reachable(point: Vector3) -> Vector3:
	var way := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if way.length() < 0.01:
		return point
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body
	query.collision_mask = SOLID
	query.transform = Transform3D(Basis.IDENTITY,
		global_position + Vector3.UP * (BODY_FOOT + BODY_HEIGHT / 2.0))
	query.motion = way
	if target is CollisionObject3D:
		query.exclude = [(target as CollisionObject3D).get_rid()]
	var safe := get_world_3d().direct_space_state.cast_motion(query)[0]
	if safe >= 1.0:
		return point
	return global_position + way.normalized() * maxf(way.length() * safe - REACH_MARGIN, 0.0)


func _mark(point: Vector3) -> void:
	if look_at == Vector3.INF and left_round == Vector3.INF:
		left_round = global_position
	look_at = Vector3(point.x, global_position.y, point.z)


func _seen(_actor: Object, now: Dictionary) -> bool:
	return bool(now["seen"])


func _face(_actor: Object, now: Dictionary) -> int:
	_play("Idle")
	_turn_toward(target.global_position - global_position, float(now["delta"]))
	return BT.SUCCESS


func _has_somewhere(_actor: Object, _now: Dictionary) -> bool:
	return look_at != Vector3.INF


func _walk_there(_actor: Object, now: Dictionary) -> int:
	return BT.SUCCESS if _walk_to(look_at, 0.5, float(now["delta"])) else BT.RUNNING


func _look_around(_actor: Object, now: Dictionary) -> int:
	var delta := float(now["delta"])
	if is_zero_approx(_looked):
		_look_from = _yaw
	_looked += delta
	_play("Idle")
	_set_yaw(_look_from + LOOK_SWING * sin(TAU * _looked / SEARCH_SECONDS))
	return BT.SUCCESS if _looked >= SEARCH_SECONDS else BT.RUNNING


func _forget(_actor: Object, _now: Dictionary) -> int:
	look_at = Vector3.INF
	return BT.SUCCESS


## His round as the stand-in walked it; first back to where he left it, if he did.
func _walk_round(_actor: Object, now: Dictionary) -> int:
	var delta := float(now["delta"])
	if left_round != Vector3.INF:
		if _walk_to(left_round, 0.15, delta):
			left_round = Vector3.INF
		return BT.RUNNING
	if route.is_empty():
		_stand(delta)
		return BT.RUNNING
	if _wait > 0.0:
		_wait -= delta
		_turn_toward(_next_point() - global_position, delta)
		_play("Idle")
		return BT.RUNNING
	var point := route[leg]
	var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if to.length() < 0.15:
		_arrive()
		return BT.RUNNING
	var turned := _turn_toward(to, delta)
	if turned > deg_to_rad(35.0):
		_play("Idle")
		return BT.RUNNING
	var step := minf(WALK_SPEED * delta, to.length())
	global_position += to.normalized() * step
	_play("Walk", WALK_SPEED / CLIP_SPEED)
	return BT.RUNNING


## Walks toward `point`, turning on the spot first if it lies well to one side; true on arrival.
func _walk_to(point: Vector3, within: float, delta: float) -> bool:
	var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if to.length() < within:
		_play("Idle")
		return true
	if _turn_toward(to, delta) > deg_to_rad(35.0):
		_play("Idle")
		return false
	global_position += to.normalized() * minf(WALK_SPEED * delta, to.length())
	_play("Walk", WALK_SPEED / CLIP_SPEED)
	return false


## Whether nothing solid stands on the straight way to `point`, at his waist (he only walks to a
## sound he can reach in a straight line; otherwise he looks from where he stands).
func _clear_to(point: Vector3) -> bool:
	var from := global_position + Vector3.UP * 0.9
	var query := PhysicsRayQueryParameters3D.create(from, Vector3(point.x, from.y, point.z),
		SOLID)
	if target is CollisionObject3D:
		query.exclude = [(target as CollisionObject3D).get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _speed_of(body: Node3D) -> float:
	if body is CharacterBody3D:
		var moving := (body as CharacterBody3D).velocity
		return Vector2(moving.x, moving.z).length()
	return 0.0


func _flat_to(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()


func _arrive() -> void:
	if leg == 0:
		arrived_first = true
	if route.size() == 1:
		route.clear()
		start = global_transform
		return
	if leg + _step >= route.size() or leg + _step < 1:
		_step = -_step
		_wait = pause
	leg += _step


func _next_point() -> Vector3:
	return route[clampi(leg, 0, route.size() - 1)]


func _stand(delta: float) -> void:
	_play("Idle")
	if is_zero_approx(scan):
		return
	_scan_time += delta
	var base := start.basis.get_euler().y
	_set_yaw(base + scan * sin(TAU * _scan_time / SCAN_PERIOD))


## Turns him toward `to` at TURN_RATE; returns how far he still has to turn.
func _turn_toward(to: Vector3, delta: float) -> float:
	if to.length() < 0.01:
		return 0.0
	var wanted := atan2(-to.x, -to.z)
	var gap := wrapf(wanted - _yaw, -PI, PI)
	_set_yaw(_yaw + clampf(gap, -TURN_RATE * delta, TURN_RATE * delta))
	return absf(wrapf(wanted - _yaw, -PI, PI))


func _set_yaw(value: float) -> void:
	_yaw = value
	global_basis = Basis(Vector3.UP, _yaw)


func _play(name: String, rate: float = 1.0) -> void:
	if _player.current_animation != name:
		_player.play(name, BLEND)
	_player.speed_scale = rate
