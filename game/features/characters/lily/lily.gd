extends Node3D
## Lily, Maya's daughter, five (Mission 3's step 7, docs/PHASE_BRIEF.md, 2026-11-22, #359-#360):
## Rocketbox's Female_Child_01 (MIT, `lily.glb`, 1.12 m), with its breathing idle and its walk.
## Led by the hand (`lead`), she walks on the leader's own trail half a step behind him, out at his
## left side where there is room for her (not through a narrow door way, where she comes behind
## him), her right arm up and her hand in his (`hold_point`, where both hands meet, a little under her shoulder's
## height), quickening her steps to keep up as a child does; sent somewhere (`go_to`) she walks
## there and stands facing the way she is told. The node faces its +Z, as the Rocketbox models do.

const MODEL = preload("lily.glb")
const HandClasp = preload("res://shared/components/hand_clasp.gd")
## Her walk clip's ground speed at her height (Ethan's own walk, Mixamo's, carried onto her by
## `tools/art/convert_rocketbox.py`, #475: about 1.30 m/s at Rocketbox's size, times her 0.782),
## and how fast she may go to catch up.
const WALK_CLIP := 1.02
const CATCH_UP := 1.6
## Led, she keeps to her place smoothly (no stop-and-go), and her clip follows her smoothed
## speed: walking above WALK_ABOVE, standing below STOP_BELOW, so it never flickers between the
## two and restarts (#475: "lily legs arent even moving").
const FOLLOW_RATE := 20.0
const SPEED_SMOOTH := 6.0
const WALK_ABOVE := 0.3
const STOP_BELOW := 0.12
## Out at his left as far as her arm reaches his hand by his hip, half a step behind (#475).
const SIDE := 0.61
const BEHIND := 0.15
const TRAIL_STEP := 0.08
const ROOM := 0.3
const HOLD_HEIGHT := 0.70
## Where a man's hand hangs when he walks a child by it (#475): by his left hip, a little ahead of
## where the smoothing would leave it, his fingers' middle at 0.70 m (his knuckles near a man's
## 0.75-0.8 m, his arm nearly straight).
const GRIP_OUT := 0.22
const GRIP_BACK := -0.03
const GRIP_SMOOTH := 20.0
## How far apart the two palms sit as they hold (hers inside his).
const PALMS_APART := 0.03
## From her wrist to the middle of her palm, along her forearm (a five-year-old's hand).
const PALM := 0.045
const TURN_RATE := 6.0
const BLEND := 0.25

var following := false
var leader: Node3D
var _destination := Vector3.INF
var _trail: Array[Vector3] = []
var _face_to := Vector3.ZERO
var _grip := Vector3.INF
var _speed_seen := 0.0
var _walking := false
var _wrist_seen := Vector3.ZERO
var _elbow_seen := Vector3.ZERO
var _forearm_bone := -1
var _knuckles: Array[int] = []
var _model: Node3D
var _player: AnimationPlayer
var _skeleton: Skeleton3D
var _arm := TwoBoneIK3D.new()
var _hand_target := Node3D.new()
var _elbow := Node3D.new()
var _hand_bone := -1
var _hand_seen := Vector3.ZERO
var _clasp: SkeletonModifier3D


func _ready() -> void:
	_model = MODEL.instantiate() as Node3D
	_model.name = "Model"
	add_child(_model)
	_player = _model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_hand_bone = _skeleton.find_bone("Bip01 R Hand")
	_forearm_bone = _skeleton.find_bone("Bip01 R Forearm")
	_knuckles = [_skeleton.find_bone("Bip01 R Finger1"), _skeleton.find_bone("Bip01 R Finger4")]
	for point: Node3D in [_hand_target, _elbow]:
		point.top_level = true
		add_child(point)
	_arm.name = "HandInHis"
	_arm.set_setting_count(1)
	_arm.set_root_bone_name(0, "Bip01 R UpperArm")
	_arm.set_middle_bone_name(0, "Bip01 R Forearm")
	_arm.set_end_bone_name(0, "Bip01 R Hand")
	_arm.set_extend_end_bone(0, false)
	_arm.active = false
	_arm.influence = 0.0
	_skeleton.add_child(_arm)
	_arm.set_target_node(0, _arm.get_path_to(_hand_target))
	_arm.set_pole_node(0, _arm.get_path_to(_elbow))
	_clasp = HandClasp.new()
	_clasp.name = "HandClosedOnHis"
	_clasp.set("hand", "Bip01 R Hand")
	_clasp.set("fingers", [1, 2, 3, 4].map(func(finger: int) -> Array:
		return ["Bip01 R Finger%d" % finger, "Bip01 R Finger%d1" % finger,
			"Bip01 R Finger%d2" % finger]))
	_clasp.set("thumb", ["Bip01 R Finger01", "Bip01 R Finger02"] as Array[String])
	_skeleton.add_child(_clasp)
	_skeleton.skeleton_updated.connect(_remember_hand)
	_play("Idle")


## Her hand in `by`'s: she follows.
func lead(by: Node3D) -> void:
	leader = by
	following = true
	_destination = Vector3.INF
	_trail = [global_position, by.global_position]


## To `at`, then standing facing `face`; her hand let go.
func go_to(at: Vector3, face: Vector3) -> void:
	following = false
	_destination = at
	_face_to = face


## Where her palm is, in the world, as last drawn (after her arm's IK).
func hand() -> Vector3:
	return _hand_seen


func _remember_hand() -> void:
	var pose := _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand_bone)
	_wrist_seen = pose.origin
	_elbow_seen = (_skeleton.global_transform * _skeleton.get_bone_global_pose(_forearm_bone)).origin
	var knuckles := Vector3.ZERO
	for bone in _knuckles:
		knuckles += (_skeleton.global_transform * _skeleton.get_bone_global_pose(bone)).origin
	_hand_seen = pose.origin.lerp(knuckles / maxf(_knuckles.size(), 1), 0.5) \
		if not _knuckles.is_empty() else pose.origin


## Her place: BEHIND along the leader's trail, then out to his left as far as there is room.
func _slot() -> Vector3:
	var at := leader.global_position
	if _trail.is_empty() or _trail[-1].distance_to(at) > TRAIL_STEP:
		_trail.append(at)
		if _trail.size() > 200:
			_trail.remove_at(0)
	var back := BEHIND
	var point := at
	for index in range(_trail.size() - 1, 0, -1):
		var gap := _trail[index].distance_to(_trail[index - 1])
		if gap >= back:
			point = _trail[index].lerp(_trail[index - 1], back / gap)
			back = 0.0
			break
		back -= gap
		point = _trail[index - 1]
	var left := Vector3.UP.cross(_leader_facing()).normalized()
	var space := get_world_3d().direct_space_state
	var from := point + Vector3.UP * 0.6
	var query := PhysicsRayQueryParameters3D.create(from, from + left * (SIDE + ROOM), 1)
	var hit := space.intersect_ray(query)
	var out := SIDE
	if not hit.is_empty():
		out = clampf(from.distance_to(hit["position"]) - ROOM, 0.0, SIDE)
	return point + left * out


## Where her hand meets the leader's: his hand by his left hip (`GRIP_OUT`, `GRIP_BACK`), at
## HOLD_HEIGHT, smoothed so it never jumps as she quickens or slows (#475).
func hold_point() -> Vector3:
	if leader == null:
		return hand()
	return _grip if _grip != Vector3.INF else _grip_wanted()


func _grip_wanted() -> Vector3:
	var ahead := _leader_facing()
	var left := Vector3.UP.cross(ahead).normalized()
	return leader.global_position + left * GRIP_OUT - ahead * GRIP_BACK + Vector3.UP * HOLD_HEIGHT


func _follow_grip(delta: float) -> void:
	var wanted := _grip_wanted()
	if _grip == Vector3.INF or _grip.distance_to(wanted) > 1.0:
		_grip = wanted
	else:
		_grip = _grip.lerp(wanted, 1.0 - exp(-GRIP_SMOOTH * delta))


func _physics_process(delta: float) -> void:
	var target := Vector3.INF
	var facing := Vector3.ZERO
	if following and leader != null:
		var ahead := _leader_facing()
		target = _slot()
		facing = ahead
	elif _destination != Vector3.INF:
		target = _destination
		facing = _face_to
	var speed := 0.0
	if target != Vector3.INF:
		var to := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
		var step := minf(to.length(), CATCH_UP * delta)
		if following:
			step = minf(to.length() * (1.0 - exp(-FOLLOW_RATE * delta)), CATCH_UP * delta)
		if to.length() > 0.03 or (following and step > 0.0):
			global_position += to.normalized() * step
			speed = step / delta
			if not following:
				facing = to.normalized()
		elif not following:
			_destination = Vector3.INF if _face_to == Vector3.ZERO else _destination
		if following and leader != null:
			global_position.y = leader.global_position.y
	if facing.length_squared() > 0.0:
		var wanted := atan2(facing.x, facing.z)
		rotation.y = lerp_angle(rotation.y, wanted, 1.0 - exp(-TURN_RATE * delta))
	_speed_seen = lerpf(_speed_seen, speed, 1.0 - exp(-SPEED_SMOOTH * delta))
	if _walking and _speed_seen < STOP_BELOW:
		_walking = false
	elif not _walking and _speed_seen > WALK_ABOVE:
		_walking = true
	if _walking:
		_play("Walk", clampf(_speed_seen / WALK_CLIP, 0.6, 2.4))
	else:
		_play("Idle")
	_hold(delta)


func _hold(delta: float) -> void:
	var holding := following and leader != null
	_arm.influence = move_toward(_arm.influence, 1.0 if holding else 0.0, 4.0 * delta)
	_arm.active = _arm.influence > 0.0
	_clasp.set("amount", _arm.influence)
	if not holding:
		return
	_follow_grip(delta)
	var right := -Vector3.UP.cross(_leader_facing()).normalized()
	var palm: Vector3 = leader.call("left_palm") if leader.has_method("left_palm") \
		else hold_point()
	var forearm := (_wrist_seen - _elbow_seen).normalized() if _elbow_seen != _wrist_seen \
		else right
	_hand_target.global_position = palm - right * PALMS_APART - forearm * PALM
	_clasp.set("toward", palm)
	_elbow.global_position = global_position + right * 0.3 + Vector3.UP * 0.75 \
		- _leader_facing() * 0.3


func _leader_facing() -> Vector3:
	if leader != null and leader.has_method("facing_yaw"):
		var yaw: float = leader.call("facing_yaw")
		return Vector3(sin(yaw), 0.0, cos(yaw))
	return global_basis.z


func _play(clip: String, rate: float = 1.0) -> void:
	if _player.current_animation != clip:
		_player.play(clip, BLEND)
	_player.speed_scale = rate
