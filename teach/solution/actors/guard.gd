extends Node3D
## A grey-box guard, decided by a behaviour tree (built in guard_brain.gd) and fed by a suspicion
## meter (ai/suspicion_meter.gd). Every physics tick he:
##   1. looks for the player (`can_see_player`: in range, inside his cone, nothing solid between);
##   2. updates his meter from what he saw;
##   3. writes what he perceives on his board (`seen`, `distance`, `delta`, `tick`);
##   4. ticks his tree once, from the root; the branch that answered names his `state`.
## The tree only decides; the guard's own helpers (`step_toward`, `face_player`, `next_point`) do
## the moving. He faces his -Z, as Godot's nodes do. He has no collision: nothing bumps into him.

const Meter = preload("res://ai/suspicion_meter.gd")
const Brain = preload("res://actors/guard_brain.gd")
const WALK_SPEED := 1.5
const TURN_RATE := deg_to_rad(180.0)
## He walks only when the way he faces is within this of the way he is going; else he turns first.
const WALK_WITHIN := deg_to_rad(30.0)
const ARRIVE := 0.1
const EYE := 1.6
const CHEST := 1.2
const WALLS := 1

## The points he walks between, in order, and back to the first.
@export var patrol_points: Array[Vector3] = []
@export var wait_seconds := 1.0
@export var sight_range := 18.0
@export var half_angle_degrees := 45.0
@export var player_path: NodePath

var player: Node3D
var tree: Object
var board := {"tick": 0, "delta": 0.0, "seen": false, "distance": INF}
var meter := Meter.new()
var state := "idle"
var leg := 0


func _ready() -> void:
	player = get_node_or_null(player_path) as Node3D
	_build_body()
	tree = Brain.build(self)


func _physics_process(delta: float) -> void:
	var seen := can_see_player()
	var distance := _flat_to(player.global_position) if player != null else INF
	meter.update(seen, distance, _player_speed(), delta)
	board["tick"] = int(board["tick"]) + 1
	board["delta"] = delta
	board["seen"] = seen
	board["distance"] = distance
	tree.tick(self, board)
	var winner := int(tree.get("winner"))
	state = "idle" if winner < 0 else String(tree.children[winner].label).to_lower()


## Whether he sees the player now: within `sight_range`, within `half_angle_degrees` of the way he
## faces, and no wall or floor between his eyes and the player's chest.
func can_see_player() -> bool:
	if player == null:
		return false
	var eye := global_position + Vector3.UP * EYE
	var chest := player.global_position + Vector3.UP * CHEST
	var flat := Vector3(chest.x - eye.x, 0.0, chest.z - eye.z)
	if flat.length() > sight_range or flat.length() < 0.01:
		return false
	if facing().angle_to(flat.normalized()) > deg_to_rad(half_angle_degrees):
		return false
	var ray := PhysicsRayQueryParameters3D.create(eye, chest, WALLS)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func facing() -> Vector3:
	var ahead := -global_basis.z
	return Vector3(ahead.x, 0.0, ahead.z).normalized()


## The patrol point he is walking to (where he stands, if he has none).
func current_point() -> Vector3:
	if patrol_points.is_empty():
		return global_position
	return patrol_points[leg % patrol_points.size()]


## One tick of walking toward `point`: he turns toward it, and walks once he faces it closely
## enough. Returns true when he is there (within ARRIVE).
func step_toward(point: Vector3, delta: float) -> bool:
	var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if to.length() <= ARRIVE:
		return true
	if _turn_toward(to, delta) > WALK_WITHIN:
		return false
	global_position += to.normalized() * minf(WALK_SPEED * delta, to.length())
	return _flat_to(point) <= ARRIVE


func face_player(delta: float) -> void:
	if player != null:
		_turn_toward(player.global_position - global_position, delta)


func next_point() -> void:
	if not patrol_points.is_empty():
		leg = (leg + 1) % patrol_points.size()


## Turns him toward `to` by at most TURN_RATE × delta; returns how far he still has to turn.
func _turn_toward(to: Vector3, delta: float) -> float:
	var flat := Vector3(to.x, 0.0, to.z)
	if flat.length() < 0.001:
		return 0.0
	var wanted := atan2(-flat.x, -flat.z)
	var gap := angle_difference(rotation.y, wanted)
	rotation.y += clampf(gap, -TURN_RATE * delta, TURN_RATE * delta)
	return absf(angle_difference(rotation.y, wanted))


func _flat_to(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()


func _player_speed() -> float:
	if player is CharacterBody3D:
		var moving := (player as CharacterBody3D).velocity
		return Vector2(moving.x, moving.z).length()
	return 0.0


func _build_body() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	body.mesh = capsule
	body.position = Vector3(0.0, 0.9, 0.0)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.3, 0.4, 0.6)
	body.material_override = paint
	add_child(body)
	var nose := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.2, 0.12, 0.3)
	nose.mesh = box
	nose.position = Vector3(0.0, EYE, -0.35)
	nose.material_override = paint
	add_child(nose)
