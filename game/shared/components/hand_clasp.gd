extends SkeletonModifier3D
## One hand closed round another's, as a man holds a child's hand and she holds his (#475): each
## finger curls at its three joints toward `toward` (the other hand's palm, in the world), about
## the axis that turns its first bone that way, so that it wraps on round the hand it holds; the
## thumb closes over the other side. By `amount` (0 as the clip has it, 1 closed). Runs after the
## arm's IK, so the hand is already where it holds. Rig-neutral: the bones are named by the owner
## (Mixamo for Ethan, Rocketbox for Lily), and which way a palm faces is never assumed: the
## fingers turn toward the hand they hold.

const CURL: Array[float] = [deg_to_rad(45.0), deg_to_rad(60.0), deg_to_rad(40.0)]
const THUMB: Array[float] = [deg_to_rad(20.0), deg_to_rad(25.0)]

var amount := 0.0
## How far each finger joint curls when closed (a man's long fingers wrap a child's hand further).
var curl: Array[float] = CURL.duplicate()
var toward := Vector3.ZERO
## Each finger as its three bones from the knuckle out; the thumb as its last two.
var fingers: Array = []
var thumb: Array[String] = []
## The hand's own bone, whose wrist with the first and last finger's knuckles makes the palm's
## plane: each finger curls toward the palm's side of it, found every frame from the hand itself,
## so the grip keeps one shape as he walks (#475: "the hand is chaning its propositions"). Which
## side is the palm is settled once, as the hand closes, from `toward`.
var hand := ""
var _bones := {}
var _palm_side := 0.0


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null or amount <= 0.0 or toward == Vector3.ZERO:
		_palm_side = 0.0
		return
	if _bones.is_empty() and not _find(skeleton):
		return
	var wrist := _at(skeleton, hand)
	var normal := (_at(skeleton, fingers[0][0]) - wrist).cross(
		_at(skeleton, fingers[-1][0]) - wrist).normalized()
	if _palm_side == 0.0:
		var at := skeleton.global_transform.affine_inverse() * toward
		_palm_side = 1.0 if normal.dot(at - wrist) >= 0.0 else -1.0
	var palm := normal * _palm_side
	var chains: Array = fingers.duplicate()
	if thumb.size() == 2:
		chains.append(thumb)
	for chain: Array in chains:
		var along := (_at(skeleton, chain[1]) - _at(skeleton, chain[0])).normalized()
		var axis := along.cross(palm)
		if axis.length_squared() < 0.000001:
			continue
		axis = axis.normalized()
		var angles: Array[float] = curl if chain != thumb else THUMB
		for joint in range(mini(chain.size(), angles.size())):
			_curl(skeleton, chain[joint], axis, angles[joint] * amount)


## The axis that turns the bone `name` (toward `next`) toward the point `at`, in skeleton space.
func _axis(skeleton: Skeleton3D, name: String, next: String, at: Vector3) -> Vector3:
	var from := _at(skeleton, name)
	var along := (_at(skeleton, next) - from).normalized()
	var axis := along.cross((at - from).normalized())
	return axis.normalized() if axis.length_squared() > 0.000001 else Vector3.ZERO


## The bone `name` turned by `angle` about `axis` at its joint, the bones beyond it going with it.
func _curl(skeleton: Skeleton3D, name: String, axis: Vector3, angle: float) -> void:
	if axis == Vector3.ZERO:
		return
	var bone: int = _bones[name]
	var pose := skeleton.get_bone_global_pose(bone)
	var turn := Basis(axis, angle)
	skeleton.set_bone_global_pose(bone, Transform3D(turn, pose.origin - turn * pose.origin) * pose)


func _at(skeleton: Skeleton3D, name: String) -> Vector3:
	return skeleton.get_bone_global_pose(_bones[name]).origin


func _find(skeleton: Skeleton3D) -> bool:
	var names: Array[String] = thumb.duplicate()
	names.append(hand)
	for finger: Array in fingers:
		for name: String in finger:
			names.append(name)
	for name in names:
		var bone := skeleton.find_bone(name)
		if bone < 0:
			_bones.clear()
			return false
		_bones[name] = bone
	return true
