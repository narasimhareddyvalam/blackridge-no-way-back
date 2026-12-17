extends Node3D
## The deer on the hill road (spec §6.1, Mission 1's step 3: "a deer steps into the lights and
## bounds away. A near miss that sets up the hit"; rework Plan E part 7): a white-tailed doe
## (`deer.glb`, WildMesh 3D, CC BY 4.0).
## - She grazes at the verge, facing across the road.
## - When the van's lights come on her (it is NOTICE_ETA or less away, or NOTICE_NEAR), she walks
##   out into its lane and freezes in them.
## - As it closes (BOUND_ETA), or after FREEZE_MAX, she bounds across and into the trees, and is
##   gone. Whatever she is doing, she bounds at once if it is DANGER_ETA from her.
## She moves by her clips' own travel (root motion on RigRoot_01), her hooves kept to the ground.
## Root motion leaves that bone at its rest, a half turn from the turn every clip gives it (the
## model's bind pose), so she holds it at her clips' turn. She has no body; her timing keeps her
## out of the van's way at any speed it makes. Gone once out of sight past RUN_OUT (or at RUN_CAP),
## she stops. She alone plays her clips, and only while the van is within ACTIVE_RANGE.

const MODEL = preload("res://features/characters/deer/deer.glb")
const NOTICE_ETA := 3.2
const NOTICE_NEAR := 35.0
const WALK_OUT := 1.6
const BOUND_ETA := 1.1
const FREEZE_MAX := 1.2
const DANGER_ETA := 0.8
const RUN_OUT := 16.0
const RUN_CAP := 40.0
const ACTIVE_RANGE := 80.0
const ROOT_BONE := "RigRoot_01"
const FRONT := 2.65
## A van this far to one side of her is on another way, not coming at her.
const LANE_REACH := 12.0
const GROUND := Vector2(2.0, 4.0)
const BLEND := 0.25

## grazing, stepping, frozen, bounding or gone.
var phase := "grazing"
var vehicle: Node3D
var _player: AnimationPlayer
var _skeleton: Skeleton3D
var _start := Vector3.ZERO
var _frozen_for := 0.0
var _root_bone := -1
var _root_turn := Quaternion.IDENTITY
var _ray := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	var body := MODEL.instantiate() as Node3D
	body.name = "Doe"
	add_child(body)
	_player = body.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_skeleton = body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var root := NodePath(String(_player.get_node(_player.root_node).get_path_to(_skeleton))
		+ ":" + ROOT_BONE)
	var standing := _player.get_animation("Stand_Idle_02")
	_root_turn = standing.rotation_track_interpolate(standing.find_track(root,
		Animation.TYPE_ROTATION_3D), 0.0)
	_root_bone = _skeleton.find_bone(ROOT_BONE)
	_player.root_motion_track = root
	_ray.collision_mask = 1


## Stands her at `spot`, grazing, facing `across` (the way she will cross).
func place(spot: Vector3, across: Vector3) -> void:
	global_transform = Transform3D(Basis.looking_at(-across, Vector3.UP), spot)
	_start = spot
	phase = "grazing"
	visible = true
	set_physics_process(true)
	if vehicle != null:
		_ray.exclude = [vehicle.get_rid()]
	_player.play("Stand_Eating_01")
	_advance(0.0)
	_to_ground()


func _physics_process(delta: float) -> void:
	if phase == "gone" or vehicle == null:
		return
	if global_position.distance_to(vehicle.global_position) > ACTIVE_RANGE:
		return
	var eta := _eta()
	if phase != "bounding" and eta <= DANGER_ETA:
		_bound()
	elif phase == "grazing" and (eta <= NOTICE_ETA or _ahead() <= NOTICE_NEAR):
		phase = "stepping"
		_player.play("Walk", BLEND)
	elif phase == "stepping" and (global_position - _start).length() >= WALK_OUT:
		phase = "frozen"
		_frozen_for = 0.0
		_player.play("Stand_Idle_02", BLEND)
	elif phase == "frozen":
		_frozen_for += delta
		if eta <= BOUND_ETA or _frozen_for >= FREEZE_MAX:
			_bound()
	_advance(delta)
	var travel := _skeleton.global_basis * _player.get_root_motion_position()
	global_position += Vector3(travel.x, 0.0, travel.z)
	_to_ground()
	var run := (global_position - _start).length()
	if phase == "bounding" and run >= RUN_OUT and (run >= RUN_CAP or not _seen()):
		phase = "gone"
		visible = false
		set_physics_process(false)


func _advance(delta: float) -> void:
	_player.advance(delta)
	_skeleton.set_bone_pose_rotation(_root_bone, _root_turn)


func _seen() -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera != null and camera.is_position_in_frustum(global_position + Vector3.UP * 0.8)


func _bound() -> void:
	phase = "bounding"
	_player.play("Trans_Stand_to_Sprint", BLEND * 0.5)
	_player.queue("Sprint")


## How far ahead of the van's bumper she is, along its way (negative once it has passed her).
func _ahead() -> float:
	var forward := -vehicle.global_basis.z
	var front := vehicle.global_position + forward * FRONT
	var ahead := (global_position - front).dot(forward)
	var aside := absf((global_position - front).dot(vehicle.global_basis.x))
	return ahead if ahead > -FRONT * 2.0 and aside <= LANE_REACH else INF


## Seconds before the van's bumper reaches her line at its speed; INF if it isn't coming.
func _eta() -> float:
	var ahead := _ahead()
	var speed := float(vehicle.get("speed"))
	if ahead == INF or ahead < 0.0 or speed <= 0.1:
		return INF
	return ahead / speed


func _to_ground() -> void:
	_ray.from = global_position + Vector3.UP * GROUND.x
	_ray.to = global_position + Vector3.DOWN * GROUND.y
	var hit := get_world_3d().direct_space_state.intersect_ray(_ray)
	if not hit.is_empty():
		global_position.y = (hit["position"] as Vector3).y
