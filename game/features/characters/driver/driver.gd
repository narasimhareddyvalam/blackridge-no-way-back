extends CharacterBody3D

const ETHAN = preload("res://features/characters/ethan/ethan.glb")
const PushGait = preload("res://features/characters/driver/push_gait.gd")
const StairSteps = preload("res://features/characters/driver/stair_steps.gd")
const FeetFlat = preload("res://features/characters/driver/feet_flat.gd")
const AnkleWatch = preload("res://features/characters/driver/ankle_watch.gd")
const HeadHider = preload("head_hider.gd")
const HandleClear = preload("res://features/characters/driver/handle_clear.gd")
const Stance = preload("res://features/characters/driver/stance.gd")
const HandGrip = preload("res://features/characters/driver/hand_grip.gd")
const AimArms = preload("res://features/weapons/pistol/aim_arms.gd")
const RifleCarry = preload("res://features/characters/driver/rifle_carry.gd")
const SHOCK = preload("res://animations/ethan_shock.tres")
## His panic at the wheel after the hit (the author, 2026-12-20), from the seat's own pose: written
## by `tools/art/make_panic_clip.py`.
const PANIC = preload("res://animations/ethan_panic.tres")
const PANIC_CLIP := "panic/Panic"
## The shock (C67): the grip phase his hands take to close on the wheel, and how far his wrist sits
## from where his palm holds the rim.
const SHOCK_GRIP := 11.0 / 30.0
const SHOCK_PALM := 0.075
## How far his shoulders sit from the rim where he holds it: his arm (shoulder to wrist) is about
## 0.48 m, so his elbows stay bent, as a driver's do; he is moved forward in the seat to it (at most
## SHOCK_SLIDE), the cab camera's eye being set back from where a driver's shoulders sit.
const SHOCK_REACH := 0.43
const SHOCK_SLIDE := 0.25
## The cab camera's eye (EYE) sits high, about 0.2 m under this van's roof; seated in a real van his
## eyes are about 0.75 m over a cushion about 1.05 m off the road. His head bone goes this far under
## the camera's eye, so his head clears the roof (his hips then about 1.1 m up).
const SEATED_BELOW_EYE := 0.25

## The rifle is slung again (stow_rifle), for the app to board the van after it.
signal rifle_stowed
## Aiming a pistol (Mission 3's step 6): his shoulders' height, and the camera nearer, over his
## right shoulder and narrower, as a third-person game's aim is.
const SHOULDERS := 1.4
const AIM_FOV := 50.0
const AIM_ARM := 1.7
const AIM_SIDE := 0.55
const AIM_RATE := 8.0
const WALK_SPEED := 1.705
const RUN_SPEED := 4.535
const BLEND := 0.2
const TURN_RATE := 10.0
const ARRIVE := 0.06
const STUCK_SECONDS := 1.0
const FACE_SECONDS := 0.25
const GRIP_REACH := 0.17
const STEP_HEIGHT := 0.3
const STEP_PROBE := 0.1
const STEP_REACH := 0.35
const STEP_HOLD := 0.6
const STANDING := 1.8
const STOOPED := 1.3
const EYE := 1.55
const STOOPED_EYE := 1.05
const EYE_RATE := 2.0
## Crouched (C75, C77; spec §9.2): his walk's share; how far his body drops on bent knees, and how
## fast; where a guard looks for his chest standing and crouched; the room a standing head needs.
const CROUCH_PACE := 0.55
const CROUCHED_DROP := 0.35
const CROUCHED_RATE := 1.5
const STANDING_CHEST := 1.2
const CROUCHED_CHEST := 0.8
const HEAD_ROOM := Vector3(0.5, 0.5, 0.5)
## Strength (spec §9.3): its most; spent per second sprinting; back per second walking, and
## standing still unwatched; winded at or under WINDED_AT, no sprint until BREATH_BACK.
const STRENGTH := 100.0
const SPRINT_COST := 18.0
const REST_GAIN := 12.0
const STILL_GAIN := 24.0
const WINDED_AT := 10.0
const BREATH_BACK := 40.0
## A takedown from behind (spec §9.2): its strength.
const TAKEDOWN_COST := 35.0
const HANDS_RATE := 4.0
const ELBOW_OUT := 0.5
const ELBOW_UP := 0.75
const ELBOW_BACK := 0.1
const UNDER_PALM := 0.03
const CROUCH_MOST := 0.25
const CROUCH_RATE := 0.6
const CROUCH_ROOM := 0.005
const GLIDE := 16.0
const SNAP_DOWN := 0.03
const ARM_LENGTH := 3.5
const ARM_TILT := -0.14
const BOOM_EASE := 6.0
const BOOM_IN := 7.0
## Walls only his camera meets, such as across the shed's open dock doors (#257).
const CAMERA_WALLS := 8
const LOOK_AHEAD := 0.6
const ARM_MARGIN := 0.2
## First person on foot (C75): the camera at his eyes, on his look pivot (EYE high) a little up
## and forward, so it is at his face; its lens; and how far each view may look down and up.
const EYE_CAMERA := Vector3(0.0, 0.1, -0.12)
const EYE_FOV := 75.0
const EYE_NEAR := 0.03
const FIRST_PITCH := Vector2(-1.3, 1.2)
const THIRD_PITCH := Vector2(-0.5, 0.6)
## Seated at the wheel while he drives (C75): his body on a render layer of its own, drawn by the
## camera behind the van and by cutscenes, never by the cockpit's camera (#355), which leaves it out.
const RIDER_LAYER := 512
const KNEE_AHEAD := 1.0
const KNEE_UP := 0.5
const STILL := 0.12
const FACE_RATE := 8.0
const RATE_MOST := 2.0
const DOOR_ELBOW_OUT := 0.45
const DOOR_ELBOW_UP := 0.95
const DOOR_ELBOW_BACK := 0.15
const REACH_EASY := 0.45
const LEAN_MOST := 0.22
const LEAN_RATE := 0.6
## The rain stops on him (#357, the author: "the rain is falling into the ethan"): a particle
## collider round his body, on the rain's layer only (1; not the van's glass water, 2), so drops
## land on his head and shoulders and splash there instead of falling through him.
const RAIN_SHIELD := Vector3(0.5, 1.82, 0.36)

var active: bool = false
## The stairs he walks by his stair steps (`stair_steps.gd`), each as `dock_access.gd`'s
## `stair()` describes it; the app gives them.
var stairs: Array[Dictionary] = []
## Held through a cutscene (#333): the player's keys do not move him; a way he is sent along
## (`walk_to()`) he still walks.
var held := false
## Behind something he pushes and pulls, such as the depot's pallet jack (step 2e), Ethan walks
## by his push gait (`push_gait.gd`), his hands held to its handle, at the same pace up and down a
## slope, such as the lift's bridge plate.
var pushing: bool = false:
	set(value):
		pushing = value
		floor_constant_speed = value
		if _gait == null:
			return
		if value:
			_end_stair()
			_gait.take()
		else:
			_let_go_handle()
## While he works something by hand that moves him, such as the van's rear doors (part B, #247),
## his own walking is off: `door_step()` walks him and `door_hand()` holds a hand to it.
var handling: bool = false:
	set(value):
		handling = value
		if _gait == null:
			return
		_end_stair()
		_route.clear()
		velocity = Vector3.ZERO
		if not value:
			for side in range(2):
				door_hand(side, Vector3.ZERO, 0.0)
			_lean = 0.0
			_model.rotation.x = 0.0
			_player.speed_scale = 1.0
			_play("Idle")
## Under a low roof, such as the van's hold behind the pallet jack (step 2e), Ethan stoops: his
## collision is shorter and his eyes lower, his push keeping its lean.
var stooping: bool = false:
	set(value):
		if value == stooping:
			return
		stooping = value
		_fit_capsule()
## Crouched (C78: C held, on foot, not in a clip): slower, his capsule and eyes as when
## he stoops, his knees bent, no sprint; let go under something low, he stays down until there is
## room to stand.
var crouched: bool = false:
	set(value):
		if value == crouched:
			return
		crouched = value
		_fit_capsule()
## His strength (spec §9.3): spent sprinting and on takedowns, back as he rests; `winded` once it
## runs low. `watched` (the app's) is whether a guard has him in sight: he gets it back slower.
var strength := STRENGTH
var winded := false
var watched := false
var _taking_down := false
## The player's view on foot (C75): "third", the spring arm's camera, or "first", at his eyes.
var view: String = "third"
var _pivot: Node3D
var _camera: Camera3D
var _eye_camera: Camera3D
var _head_hider: Node
## Seated at the wheel while he drives (C75): read only; ride() and dismount() change it.
var riding := false
var _ride_van: Node3D
var _seat := Transform3D.IDENTITY
var _ride_points: Array[Transform3D] = []
var _ride_layers: Dictionary = {}
var _arm: SpringArm3D
var _passing: Array[RID] = []
var _model: Node3D
var _player: AnimationPlayer
var _skeleton: Skeleton3D
## Whether he holds a pistol up to aim (`set_aiming`), and its arms.
var aiming := false
## Leading someone by the hand (Mission 3's step 7): his pace held to theirs (0 for free).
var lead_pace := 0.0
var _aim_arms: Node3D
var _aim_blend := 0.0
## His rifle in Mission 3 (rifle_carry.gd: its clips, its place, its gaits) and whether he moves.
var _rifle: Node
var _moving := false
var _collision: CollisionShape3D
var _route: Array[Vector3] = []
var _scripted: bool = false
var _best_gap: float = INF
var _stuck: float = 0.0
var _grip := TwoBoneIK3D.new()
var _grip_target := Node3D.new()
var _grip_pole := Node3D.new()
var _grip_seen := Vector3.ZERO
var _hand := -1
var _step_top := INF
var _step_time: float = 0.0
var _gait: PushGait
var _hold := TwoBoneIK3D.new()
var _hold_targets: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _hold_poles: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _wrists: Array[int] = []
var _knuckles: Array[int] = []
var _palm_reach: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _steps: StairSteps
var _legs := TwoBoneIK3D.new()
var _leg_targets: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _leg_poles: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _ankles: Array[int] = []
var _soles: FeetFlat
var _watch: AnkleWatch
var _handle_clear: HandleClear
var _stance: Stance
var _crouch := 0.0
var _bend := 0.0
var _head_query: PhysicsShapeQueryParameters3D
var _fingers: HandGrip
var _glide := 0.0
var _glide_speed := 0.0
var _eye := EYE
var _boom: Node3D
var _door_hands: Array[TwoBoneIK3D] = [TwoBoneIK3D.new(), TwoBoneIK3D.new()]
var _door_targets: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _door_poles: Array[Node3D] = [Node3D.new(), Node3D.new()]
var _shoulders: Array[int] = []
var _lean := 0.0
var _shown := ARM_LENGTH
var _shown_speed := 0.0
var _pivot_was := Vector3.INF
var _pivot_speed := Vector3.ZERO


func _ready() -> void:
	var collision := CollisionShape3D.new()
	_collision = collision
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = STANDING
	collision.shape = capsule
	collision.position.y = STANDING / 2.0
	add_child(collision)
	collision_layer = 4
	collision_mask = 3
	var shield := GPUParticlesCollisionBox3D.new()
	shield.name = "RainOnEthan"
	shield.size = RAIN_SHIELD
	shield.position.y = RAIN_SHIELD.y / 2.0
	shield.cull_mask = 1
	add_child(shield)
	floor_snap_length = STEP_HEIGHT
	_model = ETHAN.instantiate() as Node3D
	_model.name = "Ethan"
	add_child(_model)
	_player = _model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_skeleton = _model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_player.play("Idle")
	_stance = Stance.new()
	_stance.name = "FeetOnOwnSides"
	_stance.player = _player
	_skeleton.add_child(_stance)
	_handle_clear = HandleClear.new()
	_handle_clear.name = "BackClearOfHandle"
	_skeleton.add_child(_handle_clear)
	_grip_hand()
	_hold_hands()
	_fingers = HandGrip.new()
	_fingers.name = "FingersRoundHandle"
	_skeleton.add_child(_fingers)
	_hands_on_doors()
	_legs_on_steps()
	_gait = PushGait.new(_player)
	_steps = StairSteps.new()
	_player.add_animation_library("shock", SHOCK)
	_player.add_animation_library("panic", PANIC)
	_rifle = RifleCarry.new()
	_rifle.name = "RifleCarry"
	add_child(_rifle)
	_rifle.call("setup", _model, _skeleton, _player)
	_rifle.connect("stowed", func() -> void: rifle_stowed.emit())
	_pivot = Node3D.new()
	_pivot.position.y = EYE
	add_child(_pivot)
	var arm := SpringArm3D.new()
	_arm = arm
	arm.spring_length = ARM_LENGTH
	arm.margin = ARM_MARGIN
	arm.collision_mask = 3 | CAMERA_WALLS
	arm.add_excluded_object(get_rid())
	arm.rotation.x = ARM_TILT
	_pivot.add_child(arm)
	_boom = Node3D.new()
	_boom.name = "CameraBoom"
	_boom.rotation.x = ARM_TILT
	_pivot.add_child(_boom)
	_camera = Camera3D.new()
	_camera.fov = 70
	_camera.position = Vector3(0.0, 0.0, ARM_LENGTH)
	_boom.add_child(_camera)
	_eye_camera = Camera3D.new()
	_eye_camera.name = "EyeCamera"
	_eye_camera.fov = EYE_FOV
	_eye_camera.near = EYE_NEAR
	_eye_camera.position = EYE_CAMERA
	_pivot.add_child(_eye_camera)
	_head_hider = HeadHider.new()
	_head_hider.name = "HeadFromHisEyes"
	_head_hider.set("eye_camera", _eye_camera)
	_skeleton.add_child(_head_hider)
	set_active(false)


func set_active(value: bool) -> void:
	dismount()
	active = value
	visible = value
	set_physics_process(value)
	set_process(value)
	_collision.set_deferred("disabled", not value)
	stooping = false
	crouched = false
	_bend = 0.0
	if value:
		strength = STRENGTH
		winded = false
	_eye = EYE
	_glide = 0.0
	_glide_speed = 0.0
	_pivot.position.y = EYE
	_shown = ARM_LENGTH
	_shown_speed = 0.0
	_pivot_was = Vector3.INF
	_pivot_speed = Vector3.ZERO
	_camera.position = Vector3(0.0, 0.0, ARM_LENGTH)
	_player.speed_scale = 1.0
	_route.clear()
	_scripted = false
	_taking_down = false
	_model.position = Vector3.ZERO
	_hold.influence = 0.0
	_hold.active = false
	_fingers.amount = 0.0
	handling = false
	aiming = false
	_aim_blend = 0.0
	if _aim_arms != null:
		_aim_arms.set("wanted", 0.0)
		_aim_arms.set("influence", 0.0)
	if _camera != null:
		_camera.fov = 70.0
	_end_stair()
	_play("Idle")
	if value:
		get_camera().make_current()


## The view on foot (C75), made current at once while he is the one in play.
func set_view(mode: String) -> void:
	view = mode
	var limits := pitch_limits()
	_pivot.rotation.x = clampf(_pivot.rotation.x, limits.x, limits.y)
	if active:
		get_camera().make_current()


## How far his view may look down and up (radians): farther from his own eyes than from behind.
func pitch_limits() -> Vector2:
	return FIRST_PITCH if view == "first" else THIRD_PITCH


func face(direction: Vector3) -> void:
	_model.rotation.y = atan2(direction.x, direction.z)


func look_toward(direction: Vector3) -> void:
	_pivot.rotation.y = atan2(-direction.x, -direction.z)


func walk_to(points: Array[Vector3]) -> void:
	_route = points.duplicate()
	_scripted = false
	_best_gap = INF
	_stuck = 0.0


func grip(at: Vector3, elbow: Vector3, amount: float) -> void:
	_grip_target.global_position = at
	_grip_pole.global_position = elbow
	_grip.influence = clampf(amount, 0.0, 1.0)
	_grip.active = amount > 0.0


func grip_point() -> Vector3:
	return _grip_seen


func _remember_grip() -> void:
	var hand := _skeleton.global_transform * _skeleton.get_bone_global_pose(_hand)
	_grip_seen = hand.origin + hand.basis.y.normalized() * GRIP_REACH
	for index in range(_wrists.size()):
		var wrist := _skeleton.global_transform * _skeleton.get_bone_global_pose(_wrists[index])
		var knuckle := _skeleton.global_transform * _skeleton.get_bone_global_pose(_knuckles[index])
		_palm_reach[index] = (knuckle.origin - wrist.origin) / 2.0


func _grip_hand() -> void:
	for point: Node3D in [_grip_target, _grip_pole]:
		point.top_level = true
		add_child(point)
	_grip.name = "LeftHandGrip"
	_grip.set_setting_count(1)
	_grip.set_root_bone_name(0, "mixamorig_LeftArm")
	_grip.set_middle_bone_name(0, "mixamorig_LeftForeArm")
	_grip.set_end_bone_name(0, "mixamorig_LeftHand")
	_grip.set_extend_end_bone(0, true)
	_grip.set_end_bone_direction(0, SkeletonModifier3D.BONE_DIRECTION_PLUS_Y)
	_grip.set_end_bone_length(0, GRIP_REACH / _skeleton.global_basis.get_scale().y)
	_grip.active = false
	_skeleton.add_child(_grip)
	_grip.set_target_node(0, _grip.get_path_to(_grip_target))
	_grip.set_pole_node(0, _grip.get_path_to(_grip_pole))
	_hand = _skeleton.find_bone("mixamorig_LeftHand")
	_skeleton.skeleton_updated.connect(_remember_grip)


## Both hands to the handle of what he pushes, each palm on its side of the loop: the wrist is
## held where the hand, turned as his clip and the handle turn it, puts the palm there; his elbows
## out and down.
func _hold_hands() -> void:
	_hold.name = "HandsOnHandle"
	_hold.set_setting_count(2)
	for index in range(2):
		var side: String = ["Left", "Right"][index]
		for point: Node3D in [_hold_targets[index], _hold_poles[index]]:
			point.top_level = true
			add_child(point)
		_hold.set_root_bone_name(index, "mixamorig_%sArm" % side)
		_hold.set_middle_bone_name(index, "mixamorig_%sForeArm" % side)
		_hold.set_end_bone_name(index, "mixamorig_%sHand" % side)
		_hold.set_extend_end_bone(index, false)
		_wrists.append(_skeleton.find_bone("mixamorig_%sHand" % side))
		_knuckles.append(_skeleton.find_bone("mixamorig_%sHandMiddle1" % side))
	_hold.active = false
	_hold.influence = 0.0
	_skeleton.add_child(_hold)
	for index in range(2):
		_hold.set_target_node(index, _hold.get_path_to(_hold_targets[index]))
		_hold.set_pole_node(index, _hold.get_path_to(_hold_poles[index]))


## The handle he holds, as straight pieces in the world in pairs of ends `thick` round, for his
## back to straighten clear of (`handle_clear.gd`), and the van whose roof and rear doorway are
## over his head when it is in its hold (`roof`, as `handle_clear.gd` reads it); none once he
## lets go.
func keep_clear_of(pieces: PackedVector3Array, thick: float, roof := {}) -> void:
	_handle_clear.pieces = pieces
	_handle_clear.thick = thick
	_handle_clear.roof = roof
	_handle_clear.facing = _facing()


## Where his left and right palms hold the handle this frame, in the world; each wrist goes where
## its hand, as it was last posed, puts the palm there, the handle's bar just under the palm as
## his fingers close round it (`hand_grip.gd`; `bars`, the bar's way up at each hand).
func hold_handle(left: Vector3, right: Vector3, bars: Array[Vector3] = []) -> void:
	var facing := Vector3(sin(_model.rotation.y), 0.0, cos(_model.rotation.y))
	var out := Vector3.UP.cross(facing)
	if bars.size() == 2:
		_fingers.bars = bars
	for index in range(2):
		_hold_targets[index].global_position = [left, right][index] - _palm_reach[index] \
			- _fingers.palms[index] * UNDER_PALM * _fingers.amount
		_hold_poles[index].global_position = global_position + out * (ELBOW_OUT if index == 0
			else -ELBOW_OUT) + Vector3.UP * ELBOW_UP - facing * ELBOW_BACK


## One physics frame of his walk behind the thing he pushes (`push_gait.gd`): `drive` is W less
## S, `lead` how much faster than his feet it may go while it runs out to arm's length, `slack`
## how much nearer its handle he may still step. Plays his clip, brings his hands to the handle
## or off it, and returns how far his feet carry him along his facing and how far it goes with
## him.
func push_gait(drive: float, lead: float, slack: float, delta: float) -> Vector2:
	var moved := _gait.step(drive, lead, slack, stooping, delta)
	_hold.influence = move_toward(_hold.influence, _gait.hands, HANDS_RATE * delta)
	_hold.active = _hold.influence > 0.0
	_fingers.amount = _hold.influence
	return moved


## One physics frame of his walk between his stances while he works something by hand: his body
## goes toward `at` across the floor, with his collision and his step up a kerb as ever, turning
## to face `facing`; he plays his walk forward or back at the pace he really goes, or stands.
func door_step(at: Vector3, facing: Vector3, delta: float) -> void:
	var before := global_position
	var grounded := is_on_floor()
	velocity = Vector3(at.x - before.x, 0.0, at.z - before.z) / maxf(delta, 0.0001)
	if _step_top < INF:
		velocity.y = 0.0
	else:
		velocity.y = -0.5 if grounded else -18.0 * delta
		_step_up(Vector3(velocity.x, 0.0, velocity.z))
	move_and_slide()
	_hold_step(delta)
	if grounded and is_on_floor() and get_floor_normal().y > 0.99 \
			and global_position.y - before.y < -SNAP_DOWN:
		_glide -= global_position.y - before.y
	var went := Vector3(global_position.x - before.x, 0.0, global_position.z - before.z)
	var flat := Vector3(facing.x, 0.0, facing.z)
	if flat.length_squared() > 0.0001:
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(flat.x, flat.z),
			1.0 - exp(-delta * FACE_RATE))
	var speed := went.length() / maxf(delta, 0.0001)
	if speed < STILL:
		_play("Idle")
		_player.speed_scale = 1.0
	else:
		var ahead := went.dot(_facing())
		var back := ahead < -0.3 * went.length() or (_player.current_animation == "WalkBack"
			and ahead < 0.3 * went.length())
		_play("WalkBack" if back else "Walk")
		_player.speed_scale = minf(speed / (PushGait.WALK_BACK_SPEED if back else WALK_SPEED),
			RATE_MOST)
	var leaning := 0.0
	for side in range(2):
		if _door_hands[side].active:
			leaning = maxf(leaning, _lean_for(side) * _door_hands[side].influence)
	_model.rotation.x = move_toward(_model.rotation.x, leaning, LEAN_RATE * delta)
	_eye = move_toward(_eye, EYE, EYE_RATE * delta)
	_glide_steps(delta)
	_model.position.y = _glide


## How far forward from his ankles he leans for his hand `side` to reach its palm's place: none
## while his arm reaches it easily, as a man leans in over a van's bumper to its door's handle.
func _lean_for(side: int) -> float:
	var shoulder := (_skeleton.global_transform * _skeleton.get_bone_global_pose(
		_shoulders[side])).origin
	var from := _model.global_position
	var upright := Basis(_model.global_basis.x.normalized(), -_model.rotation.x) * (shoulder - from)
	var palm := _door_targets[side].global_position + _palm_reach[side]
	var short := (from + upright).distance_to(palm) - REACH_EASY
	return clampf(short / maxf(upright.length(), 0.5), 0.0, LEAN_MOST)


## His hand `side` (0 left, 1 right) on what he works, its palm at `palm` in the world, as much as
## `amount` (0 lets it go): the wrist set where his hand, as last posed, puts the palm there, his
## elbow out and down.
func door_hand(side: int, palm: Vector3, amount: float) -> void:
	var reach := _door_hands[side]
	reach.influence = clampf(amount, 0.0, 1.0)
	reach.active = reach.influence > 0.0
	if not reach.active:
		return
	var facing := _facing()
	var out := Vector3.UP.cross(facing) * (1.0 if side == 0 else -1.0)
	_door_targets[side].global_position = palm - _palm_reach[side]
	_door_poles[side].global_position = global_position + out * DOOR_ELBOW_OUT \
		+ Vector3.UP * DOOR_ELBOW_UP - facing * DOOR_ELBOW_BACK


## A hand each for what he works by hand, each its own IK so that one can hold while the other
## hangs as his clip has it.
func _hands_on_doors() -> void:
	for index in range(2):
		var side: String = ["Left", "Right"][index]
		var reach := _door_hands[index]
		reach.name = "%sHandOnDoor" % side
		reach.set_setting_count(1)
		for point: Node3D in [_door_targets[index], _door_poles[index]]:
			point.top_level = true
			add_child(point)
		reach.set_root_bone_name(0, "mixamorig_%sArm" % side)
		reach.set_middle_bone_name(0, "mixamorig_%sForeArm" % side)
		reach.set_end_bone_name(0, "mixamorig_%sHand" % side)
		reach.set_extend_end_bone(0, false)
		_shoulders.append(_skeleton.find_bone("mixamorig_%sArm" % side))
		reach.active = false
		reach.influence = 0.0
		_skeleton.add_child(reach)
		reach.set_target_node(0, reach.get_path_to(_door_targets[index]))
		reach.set_pole_node(0, reach.get_path_to(_door_poles[index]))


## What he pushes could not go where his feet were taking it.
func push_blocked() -> void:
	_gait.blocked()


## Where his hands are in the clip he plays behind what he pushes: how far ahead of his feet's
## middle and how high (`push_gait.gd`).
func push_grip() -> Vector2:
	return _gait.grip()


## How fully his hands hold what he pushes, 0 to 1.
## Up to the handle he stood back from to pump the jack (#286).
func push_step_in() -> void:
	_gait.step_in()


func hands_on_handle() -> float:
	return _hold.influence


func _let_go_handle() -> void:
	_crouch = 0.0
	_feet_free()
	_hold.influence = 0.0
	_hold.active = false
	_fingers.amount = 0.0
	_player.speed_scale = 1.0


func walking() -> bool:
	return not _route.is_empty()


## The way Ethan faces, as a yaw (atan2 of his facing's x and z), for the mission map.
func facing_yaw() -> float:
	return _model.global_rotation.y


func play_clip(clip: String, facing: Vector3, from: float = 0.0,
		shift := Vector3.ZERO) -> void:
	_scripted = true
	_route.clear()
	velocity = Vector3.ZERO
	_end_stair()
	var yaw := atan2(facing.x, facing.z)
	_model.position = shift
	if from > 0.0:
		_model.rotation.y = yaw
		_player.play(clip)
		_player.seek(from, true)
		return
	var turn := create_tween()
	turn.tween_property(_model, "rotation:y",
		_model.rotation.y + angle_difference(_model.rotation.y, yaw), FACE_SECONDS)
	_player.play(clip, BLEND)


func clip_finished() -> bool:
	return _player.current_animation == "" or (_player.current_animation_position
		>= _player.current_animation_length - 0.001)


func finish_clip() -> void:
	var hips := _skeleton.global_transform * _skeleton.get_bone_global_pose(
		_skeleton.find_bone("mixamorig_Hips"))
	var left := _skeleton.global_transform * _skeleton.get_bone_global_pose(
		_skeleton.find_bone("mixamorig_LeftUpLeg"))
	var right := _skeleton.global_transform * _skeleton.get_bone_global_pose(
		_skeleton.find_bone("mixamorig_RightUpLeg"))
	var across := right.origin - left.origin
	global_position = Vector3(hips.origin.x, global_position.y, hips.origin.z)
	_model.position = Vector3.ZERO
	_model.rotation.y = atan2(across.x, across.z) + PI / 2.0
	_scripted = false
	_player.play("Idle", BLEND)


func clip_time() -> float:
	return _player.current_animation_position


## While Ethan holds something he pushes, such as the depot's pallet jack (step 2e), that thing
## moves him where his push gait's feet took him: by `motion` this physics frame, facing
## `facing`, with his own collision and the ground as ever, his eyes lowered under a low roof,
## and never farther across the floor than his feet went, as off an edge he would slide.
## Returns how far he really went.
func push_step(motion: Vector3, facing: Vector3, delta: float) -> Vector3:
	var before := global_position
	var flat := Vector3(motion.x, 0.0, motion.z)
	var fall := velocity.y
	velocity = flat / maxf(delta, 0.0001)
	if _step_top < INF:
		velocity.y = 0.0
	else:
		velocity.y = 0.0 if is_on_floor() else fall - 18 * delta
		_step_up(Vector3(velocity.x, 0.0, velocity.z))
	move_and_slide()
	var went := Vector2(global_position.x - before.x, global_position.z - before.z)
	if went.length() > Vector2(flat.x, flat.z).length():
		went = went.limit_length(Vector2(flat.x, flat.z).length())
		global_position = Vector3(before.x + went.x, global_position.y, before.z + went.y)
	_hold_step(delta)
	if facing.length_squared() > 0.01:
		_model.rotation.y = atan2(facing.x, facing.z)
	_eye = move_toward(_eye, STOOPED_EYE if stooping or crouched else EYE, EYE_RATE * delta)
	_glide_steps(delta)
	_crouch_under_roof(delta)
	return global_position - before


## Lets Ethan pass into `body`'s own shape, or stops him again, with the camera's arm passing
## too: the van's hold (step 2e), whose walls, floor and roof then hold him.
func pass_through(body: CollisionObject3D, on: bool) -> void:
	if not is_instance_valid(body) or on == (body.get_rid() in _passing):
		return
	if on:
		add_collision_exception_with(body)
		_arm.add_excluded_object(body.get_rid())
		_passing.append(body.get_rid())
	else:
		remove_collision_exception_with(body)
		_arm.remove_excluded_object(body.get_rid())
		_passing.erase(body.get_rid())


func _physics_process(delta: float) -> void:
	_update_crouch()
	if _taking_down and clip_finished():
		_taking_down = false
		finish_clip()
	if _scripted or pushing or handling:
		return
	var direction := Vector3.ZERO
	var pace := WALK_SPEED
	if not _route.is_empty():
		direction = _route_direction(delta)
	else:
		var movement := Vector2.ZERO if held else Input.get_vector("steer_left", "steer_right",
			"accelerate", "brake")
		direction = _pivot.global_basis * Vector3(movement.x, 0, movement.y)
		direction.y = 0
		direction = direction.normalized()
		if Input.is_action_pressed("sprint") and not aiming and lead_pace <= 0.0 \
				and not crouched and not winded:
			pace = RUN_SPEED
		elif crouched:
			pace = WALK_SPEED * CROUCH_PACE
		if lead_pace > 0.0:
			pace = lead_pace
	var moving := direction.length_squared() > 0.1
	_breathe(delta, moving, pace >= RUN_SPEED)
	var climbing := _find_stair(direction, moving)
	_steps.hurry = pace > WALK_SPEED
	if climbing:
		pace = lerpf(pace, _steps.kept_pace(global_position, _walk_frame()),
			_steps.pace_weight(global_position))
	velocity.x = direction.x * pace
	velocity.z = direction.z * pace
	var motion_start := Vector2(global_position.x, global_position.z)
	var before := global_position.y
	var grounded := is_on_floor()
	if _step_top < INF:
		velocity.y = 0.0
	elif climbing and _steps.on_incline(global_position):
		velocity.y = _steps.climb(global_position, velocity, delta)
	else:
		velocity.y = -0.5 if grounded else velocity.y - 18 * delta
		if not climbing:
			_step_up(Vector3(velocity.x, 0.0, velocity.z))
	move_and_slide()
	_hold_step(delta)
	var travelled := Vector2(global_position.x, global_position.z) - motion_start
	var ground_speed := travelled.length() / maxf(delta, 0.0001)
	if not climbing:
		moving = ground_speed > STILL
	if grounded and is_on_floor() and not climbing and get_floor_normal().y > 0.99 \
			and global_position.y - before < -SNAP_DOWN:
		_glide -= global_position.y - before
	var with_rifle := bool(_rifle.call("armed")) and bool(_rifle.call("drawn"))
	if aiming:
		var turn: float = _rifle.call("barrel_offset") if with_rifle else 0.0
		_model.rotation.y = lerp_angle(_model.rotation.y, _pivot.rotation.y + PI - turn,
			1.0 - exp(-delta * TURN_RATE * 2.0))
		if not with_rifle and _aim_arms != null:
			_aim_arms.set("pitch", _pivot.rotation.x + ARM_TILT)
	elif view == "first" and _route.is_empty():
		_model.rotation.y = lerp_angle(_model.rotation.y, _pivot.rotation.y + PI,
			1.0 - exp(-delta * TURN_RATE * 2.0))
	elif moving:
		_model.rotation.y = lerp_angle(_model.rotation.y, atan2(direction.x, direction.z),
			1.0 - exp(-delta * TURN_RATE))
		if view == "first":
			_pivot.rotation.y = lerp_angle(_pivot.rotation.y, atan2(-direction.x, -direction.z),
				1.0 - exp(-delta * TURN_RATE))
	if climbing and moving and _player.current_animation != _steps.clip():
		_player.play(_steps.clip(), BLEND)
		var start := _steps.entry if _steps.entry >= 0.0 else _steps.start_frame(direction)
		_steps.entry = -1.0
		if start >= 0.0:
			_player.seek(start / StairSteps.FPS, false)
	elif with_rifle and not climbing:
		var legs: Array = _rifle.call("legs", direction, moving, ground_speed, pace > WALK_SPEED)
		_play(legs[0])
	else:
		_play(("Run" if pace > WALK_SPEED and not climbing else _steps.clip() if climbing
			else "Walk") if moving else "Idle")
	_moving = moving
	if with_rifle and not climbing:
		_player.speed_scale = float(_rifle.get("legs_speed"))
	else:
		_player.speed_scale = lerpf(1.0, _steps.rate(), _steps.influence) if climbing \
			and moving else (ground_speed / (RUN_SPEED if pace > WALK_SPEED else WALK_SPEED)
			if moving else 1.0)
	if not stooping:
		_eye = move_toward(_eye, STOOPED_EYE if crouched else EYE, EYE_RATE * delta)
	_glide_steps(delta)
	_place_feet(direction, moving, delta)


func _process(delta: float) -> void:
	if riding:
		_follow_seat()
		return
	_eyes_with_head()
	_ease_camera(delta)
	_rifle.call("update", delta, _moving)


## In first person, while a clip carries him (getting in or out of the van), the camera at his eyes
## goes with his head, a little up and forward of its bone, so his own clips are what you see (C75;
## Plan A's review, finding 4); otherwise it rests on his look pivot.
func _eyes_with_head() -> void:
	if view != "first":
		return
	if not _scripted:
		_eye_camera.position = EYE_CAMERA
		return
	var head := _skeleton.global_transform * _skeleton.get_bone_global_pose(
		_skeleton.find_bone("mixamorig_Head"))
	_eye_camera.global_position = head.origin + _facing() * -EYE_CAMERA.z \
		+ Vector3.UP * EYE_CAMERA.y


## His camera comes in at once when something stands between it and him, and eases back out,
## smoothly, once it no longer does, as a studio's third-person camera does; and where his walk is
## taking him behind something, half a second on, it eases in before he gets there.
func _ease_camera(delta: float) -> void:
	var at := _pivot.global_position
	if _pivot_was != Vector3.INF and delta > 0.0:
		_pivot_speed = _pivot_speed.lerp((at - _pivot_was) / delta, 0.3)
	_pivot_was = at
	var reach := _arm.get_hit_length()
	if reach < _shown - 0.001:
		_shown = reach
		_shown_speed = 0.0
	else:
		var wanted := minf(reach, _reach_ahead(at, at + _pivot_speed * LOOK_AHEAD))
		var rate := BOOM_EASE if wanted >= _shown else BOOM_IN
		_shown_speed += (rate * rate * (wanted - _shown) - 2.0 * rate * _shown_speed) * delta
		_shown = minf(_shown + _shown_speed * delta, reach)
	_aim_blend = move_toward(_aim_blend, 1.0 if aiming else 0.0, AIM_RATE * delta)
	_camera.position = Vector3(AIM_SIDE * _aim_blend, 0.0, lerpf(_shown, minf(_shown, AIM_ARM),
		_aim_blend))
	_camera.fov = lerpf(70.0, AIM_FOV, _aim_blend)


## How far out on its arm from `at` his camera may be, so as to stay this side of what his arm
## would meet from `ahead`, where his head will soon be.
func _reach_ahead(at: Vector3, ahead: Vector3) -> float:
	var space := get_world_3d().direct_space_state
	var out := _boom.global_basis.z.normalized()
	var query := PhysicsRayQueryParameters3D.create(ahead, ahead + out * ARM_LENGTH,
		_arm.collision_mask)
	var skip: Array[RID] = [get_rid()]
	skip.append_array(_passing)
	query.exclude = skip
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return ARM_LENGTH
	return clampf(((hit["position"] as Vector3) - at).dot(out) - ARM_MARGIN, 0.0, ARM_LENGTH)


## Up a step his body rises at once, as ever, but his model and camera glide up after it, and
## down a kerb they glide down: each the step's height behind, eased out over a quarter second.
func _glide_steps(delta: float) -> void:
	_glide_speed += (-GLIDE * GLIDE * _glide - 2.0 * GLIDE * _glide_speed) * delta
	_glide += _glide_speed * delta
	_pivot.position.y = _eye + _glide


## Near a stair he is given, his feet take its treads (`stair_steps.gd`) from where they are.
func _find_stair(direction: Vector3, moving: bool) -> bool:
	if not _steps.active():
		for stair in stairs:
			if _steps.near(stair, global_position):
				_steps.begin(stair, _ankle_points(), direction if moving else _facing(),
					_facing(), global_position, _walk_frame() if moving else -1.0)
				break
	return _steps.active()


func _walk_frame() -> float:
	if _player.current_animation != _steps.clip():
		return -1.0
	return _player.current_animation_position * StairSteps.FPS


## His legs' IK and his soles set where his stair steps put them, his hips lowered with them; off
## a stair, crouched (or rising from it), his knees bent with his feet kept on the floor.
func _place_feet(direction: Vector3, moving: bool, delta: float) -> void:
	if not _steps.active():
		if crouched or _bend > 0.0:
			_crouch_under_roof(delta)
		else:
			_feet_free()
		return
	var frame := _walk_frame()
	var animated := _watch.ankles if _watch.seen else _ankle_points()
	_steps.step(global_position, _facing(), frame, moving and frame >= 0.0, direction, animated,
		_watch.hips if _watch.seen else animated,
		_watch.ground if _watch.seen else _model.global_position.y, delta)
	var facing := _facing()
	var left := Vector3.UP.cross(facing)
	for side in range(2):
		_leg_targets[side].global_position = _steps.targets[side]
		_leg_poles[side].global_position = global_position + facing * KNEE_AHEAD \
			+ Vector3.UP * KNEE_UP + left * StairSteps.SIDES[side]
		_soles.weights[side] = 1.0
		_soles.falls[side] = _steps.falls[side]
	_soles.facing = facing
	_legs.influence = _steps.influence
	_legs.active = _steps.influence > 0.0
	_soles.influence = _steps.influence
	_soles.active = _legs.active
	_watch.active = true
	_model.position.y = _glide - _steps.drop - _steps.riding_above(global_position)


## Under a low roof, as much lower as his bent back still leaves his head too high
## (`handle_clear.gd`'s `crouch_wanted`), or crouched (CROUCHED_DROP), by bending his knees: his
## body lowered, his legs' IK keeping his feet where his clip has them on the floor; up again as
## the roof allows or as he stands.
func _crouch_under_roof(delta: float) -> void:
	var wanted := 0.0
	if _handle_clear.crouch_wanted > -INF:
		wanted = clampf(_crouch + _handle_clear.crouch_wanted + CROUCH_ROOM, 0.0, CROUCH_MOST)
	_crouch = move_toward(_crouch, wanted, CROUCH_RATE * delta)
	_bend = move_toward(_bend, CROUCHED_DROP if crouched else 0.0, CROUCHED_RATE * delta)
	var down := maxf(_crouch, _bend)
	_model.position.y = _glide - down
	_watch.active = down > 0.0
	if not _watch.active:
		_watch.seen = false
	if down <= 0.0 or not _watch.seen:
		_legs.active = false
		_legs.influence = 0.0
		return
	var facing := _facing()
	var left := Vector3.UP.cross(facing)
	for side in range(2):
		_leg_targets[side].global_position = _watch.ankles[side] + Vector3.UP * down
		_leg_poles[side].global_position = global_position + facing * KNEE_AHEAD \
			+ Vector3.UP * KNEE_UP + left * StairSteps.SIDES[side]
	_legs.active = true
	_legs.influence = 1.0


func _fit_capsule() -> void:
	if _collision == null:
		return
	var capsule := _collision.shape as CapsuleShape3D
	capsule.height = STOOPED if stooping or crouched else STANDING
	_collision.position.y = capsule.height / 2.0


## C held on foot, out of any clip, he crouches; let go, he stands once there is room.
func _update_crouch() -> void:
	if active and not riding and not _scripted and not pushing and not handling \
			and Input.is_action_pressed("crouch"):
		crouched = true
	elif crouched and _room_to_stand():
		crouched = false


## Whether a standing head fits above him here: nothing in the space from a crouched head's height
## to a standing one's, his own body and what he passes through left out.
func _room_to_stand() -> bool:
	if _head_query == null:
		var box := BoxShape3D.new()
		box.size = HEAD_ROOM
		_head_query = PhysicsShapeQueryParameters3D.new()
		_head_query.shape = box
	var skip: Array[RID] = [get_rid()]
	skip.append_array(_passing)
	_head_query.exclude = skip
	_head_query.collision_mask = collision_mask
	_head_query.transform = Transform3D(Basis.IDENTITY, global_position
		+ Vector3.UP * (STANDING - HEAD_ROOM.y / 2.0))
	return get_world_3d().direct_space_state.intersect_shape(_head_query, 1).is_empty()


## His strength this tick: spent sprinting, winded at WINDED_AT; else back, faster standing still
## unwatched; his wind back at BREATH_BACK.
func _breathe(delta: float, moving: bool, sprinting: bool) -> void:
	if sprinting and moving:
		strength = maxf(0.0, strength - SPRINT_COST * delta)
		if strength <= WINDED_AT:
			winded = true
	else:
		var gain := STILL_GAIN if not moving and not watched else REST_GAIN
		strength = minf(STRENGTH, strength + gain * delta)
	if winded and strength >= BREATH_BACK:
		winded = false


## How high above his feet a guard looks for his chest: lower crouched or stooped.
func chest_height() -> float:
	return CROUCHED_CHEST if crouched or stooping else STANDING_CHEST


## A takedown from behind (spec §9.2): his push at the man's back (the push's stop, standing in
## for a strike until its clip comes), facing him, for TAKEDOWN_COST of his strength.
func take_down(guard: Node3D) -> void:
	var to := guard.global_position - global_position
	to.y = 0.0
	spend_strength(TAKEDOWN_COST)
	_taking_down = true
	play_clip("PushStop", to.normalized() if to.length() > 0.01 else _facing())


## Spends `amount` of his strength if he has it (a takedown); false, and nothing spent, if not.
func spend_strength(amount: float) -> bool:
	if strength < amount:
		return false
	strength -= amount
	if strength <= WINDED_AT:
		winded = true
	return true


func _end_stair() -> void:
	_steps.reset()
	_feet_free()


func _feet_free() -> void:
	_legs.influence = 0.0
	_legs.active = false
	_soles.influence = 0.0
	_soles.active = false
	_watch.active = false
	_watch.seen = false
	_model.position.y = _glide


func _facing() -> Vector3:
	return Vector3(sin(_model.rotation.y), 0.0, cos(_model.rotation.y))


func _ankle_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for bone in _ankles:
		points.append((_skeleton.global_transform * _skeleton.get_bone_global_pose(bone)).origin)
	return points


## His legs' IK, ankle on target, knee out ahead, and after it the modifier that levels his soles:
## both idle until a stair (`stair_steps.gd`).
func _legs_on_steps() -> void:
	_legs.name = "FeetOnSteps"
	_legs.set_setting_count(2)
	for index in range(2):
		var side: String = ["Left", "Right"][index]
		for point: Node3D in [_leg_targets[index], _leg_poles[index]]:
			point.top_level = true
			add_child(point)
		_legs.set_root_bone_name(index, "mixamorig_%sUpLeg" % side)
		_legs.set_middle_bone_name(index, "mixamorig_%sLeg" % side)
		_legs.set_end_bone_name(index, "mixamorig_%sFoot" % side)
		_legs.set_extend_end_bone(index, false)
		_ankles.append(_skeleton.find_bone("mixamorig_%sFoot" % side))
	_legs.active = false
	_legs.influence = 0.0
	_watch = AnkleWatch.new()
	_watch.name = "AnklesAsWalked"
	_watch.active = false
	_skeleton.add_child(_watch)
	_skeleton.add_child(_legs)
	for index in range(2):
		_legs.set_target_node(index, _legs.get_path_to(_leg_targets[index]))
		_legs.set_pole_node(index, _legs.get_path_to(_leg_poles[index]))
	_soles = FeetFlat.new()
	_soles.name = "SolesLevel"
	_soles.active = false
	_soles.influence = 0.0
	_skeleton.add_child(_soles)


## Up a step or kerb ahead: tried at the full step height, then at half of it, for a low roof
## such as the van's hold, where there is no room to rise the full height.
func _step_up(heading: Vector3) -> void:
	if not is_on_floor() or heading.length_squared() < 0.01:
		return
	var forward := heading.normalized()
	var ahead := KinematicCollision3D.new()
	if not test_move(global_transform, forward * STEP_PROBE, ahead):
		return
	if ahead.get_normal().y >= cos(floor_max_angle):
		return
	for height: float in [STEP_HEIGHT, STEP_HEIGHT / 2.0]:
		if _try_step(forward, height):
			return


func _try_step(forward: Vector3, height: float) -> bool:
	var lift := Vector3.UP * height
	var raised := global_transform.translated(lift)
	var over := forward * STEP_REACH
	if test_move(global_transform, lift) or test_move(raised, over):
		return false
	var landing := KinematicCollision3D.new()
	if not test_move(raised.translated(over), -lift, landing) \
			or landing.get_normal().y < cos(floor_max_angle):
		return false
	var rise := height - landing.get_travel().length()
	if rise < 0.02:
		return false
	_step_top = global_position.y + rise + 0.01
	_step_time = 0.0
	_glide -= _step_top - global_position.y
	global_position.y = _step_top
	floor_snap_length = 0.0
	return true


func _hold_step(delta: float) -> void:
	if _step_top == INF:
		return
	_step_time += delta
	global_position.y = maxf(global_position.y, _step_top)
	var below := KinematicCollision3D.new()
	var landed := test_move(global_transform, Vector3.DOWN * 0.03, below) \
		and below.get_normal().y >= cos(floor_max_angle)
	if landed or _step_time > STEP_HOLD:
		_step_top = INF
		floor_snap_length = STEP_HEIGHT


func _route_direction(delta: float) -> Vector3:
	var target := _route[0]
	var gap := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	if gap.length() < ARRIVE:
		_arrive(target)
		return Vector3.ZERO if _route.is_empty() else _route_direction(delta)
	if gap.length() < _best_gap - 0.05:
		_best_gap = gap.length()
		_stuck = 0.0
	else:
		_stuck += delta
		if _stuck > STUCK_SECONDS:
			_arrive(target)
			return Vector3.ZERO
	return gap.normalized()


func _arrive(target: Vector3) -> void:
	_route.pop_front()
	_best_gap = INF
	_stuck = 0.0
	if _route.is_empty():
		global_position = Vector3(target.x, global_position.y, target.z)
		velocity = Vector3.ZERO


func _play(clip: String) -> void:
	if _player.current_animation != clip:
		_player.play(clip, BLEND)


func _unhandled_input(event: InputEvent) -> void:
	if active and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var limits := pitch_limits()
		_pivot.rotation.y -= event.relative.x * 0.002
		_pivot.rotation.x = clampf(_pivot.rotation.x - event.relative.y * 0.002, limits.x,
			limits.y)


## The camera of his view on foot (C75): at his eyes in first person, else behind him on its arm.
func get_camera() -> Camera3D:
	return _eye_camera if view == "first" else _camera


## His weapon up to aim, or down (Mission 3's step 6); `gun` is the gun he carries. With the rifle
## (C68) rifle_carry.gd draws, raises and lowers it; otherwise the IK arms hold a pistol up.
func set_aiming(on: bool, gun: Node = null) -> void:
	_rifle.call("carry", gun)
	if bool(_rifle.call("armed")):
		aiming = on and active
		if aiming and gun == null:
			_rifle.call("ready_now")
		_rifle.set("want_aim", aiming)
		return
	if on and _aim_arms == null:
		_aim_arms = AimArms.new()
		_aim_arms.name = "Aim"
		_model.add_child(_aim_arms)
		_aim_arms.call("setup", _skeleton, SHOULDERS)
	aiming = on and active
	if _aim_arms != null:
		_aim_arms.set("wanted", 1.0 if aiming else 0.0)


## Where his left palm is, in the world (the hand he leads Lily by).
func left_hand() -> Vector3:
	return _grip_seen


## Seated in the van's driver's seat for the shock after the hit (C67): his model shown (his body
## stays as it is in the van, still and without collision), turned so his knees point the way the
## van faces, his head bone
## SEATED_BELOW_EYE under the cab camera's `eye`, playing Shock, his hands closing on the wheel's rim at `rim` (left, right) by the two-hand
## IK over the grip phase. end_seated() hides him again.
func play_seated(van: Node3D, eye: Vector3, rim: Array[Vector3]) -> void:
	visible = true
	global_transform = Transform3D(van.global_basis.orthonormalized()
		* Basis(Vector3.UP, PI), van.global_position)
	_model.position = Vector3.ZERO
	_model.rotation = Vector3.ZERO
	_player.play("shock/Shock")
	_player.seek(0.0, true)
	var knees := (_bone_at("LeftLeg") + _bone_at("RightLeg")) / 2.0 - _bone_at("Hips")
	var ahead := -van.global_basis.z
	rotate_y(atan2(ahead.x, ahead.z) - atan2(knees.x, knees.z))
	global_position += eye - Vector3.UP * SEATED_BELOW_EYE - _bone_at("Head")
	var level := ahead - Vector3.UP * ahead.dot(Vector3.UP)
	var reach := (_bone_at("LeftArm") + _bone_at("RightArm") - rim[0] - rim[1]) / 2.0
	var along := reach.dot(level.normalized())
	var room := along * along - reach.length_squared() + SHOCK_REACH * SHOCK_REACH
	global_position += level.normalized() * clampf(-along - sqrt(maxf(room, 0.0)), 0.0,
		SHOCK_SLIDE)
	for index in range(2):
		var side := -1.0 if index == 0 else 1.0
		var shoulder := _bone_at("%sArm" % ["Left", "Right"][index])
		_hold_targets[index].global_position = rim[index] + (shoulder - rim[index]).normalized() \
			* SHOCK_PALM
		_hold_poles[index].global_position = shoulder + van.global_basis * Vector3(
			side * 0.35, -0.5, 0.1)
	_hold.active = true
	_hold.influence = 0.0
	create_tween().tween_property(_hold, "influence", 1.0, SHOCK_GRIP)


func _bone_at(bone: String) -> Vector3:
	return (_skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone(
		"mixamorig_" + bone))).origin


func end_seated() -> void:
	if riding:
		_sit_still()
		return
	_hold.influence = 0.0
	_hold.active = false
	_player.play("Idle")
	visible = active


## Seated at the wheel (ride), his panic attack after the hit, in bay 2 (the author, 2026-12-20:
## "make sure ethan face looks terrfied and like hes getting anxeity attack"): Panic from his
## seated pose, looping, his hands held to the wheel's rim as they are; asked again while it plays,
## it goes on. end_seated() stills him again.
func panic() -> void:
	if not riding or _player.current_animation == PANIC_CLIP:
		return
	_player.play(PANIC_CLIP)
	_player.seek(0.0, true)


## Seated at the wheel while he drives (C75): placed and holding the wheel as for the shock
## (play_seated), still, and carried with the van; his body drawn on RIDER_LAYER, without shadows.
func ride(van: Node3D, eye: Vector3, rim: Array[Vector3]) -> void:
	play_seated(van, eye, rim)
	_ride_van = van
	var from_van := van.global_transform.affine_inverse()
	_seat = from_van * global_transform
	_ride_points.clear()
	for point: Node3D in _hold_targets + _hold_poles:
		_ride_points.append(from_van * point.global_transform)
	_ride_layers.clear()
	for node in _model.find_children("*", "VisualInstance3D", true, false):
		var mesh := node as VisualInstance3D
		_ride_layers[mesh] = [mesh.layers, (mesh as GeometryInstance3D).cast_shadow
			if mesh is GeometryInstance3D else 0]
		mesh.layers = RIDER_LAYER
		if mesh is GeometryInstance3D:
			(mesh as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	riding = true
	_sit_still()
	set_process(true)


## Out of the seat: drawn as before, his hands let go; set_active() then puts him on his feet.
func dismount() -> void:
	if not riding:
		return
	riding = false
	global_basis = Basis.IDENTITY
	_model.position = Vector3.ZERO
	_model.rotation = Vector3.ZERO
	for mesh: VisualInstance3D in _ride_layers:
		if is_instance_valid(mesh):
			mesh.layers = int(_ride_layers[mesh][0])
			if mesh is GeometryInstance3D:
				(mesh as GeometryInstance3D).cast_shadow = _ride_layers[mesh][1]
	_ride_layers.clear()
	_hold.influence = 0.0
	_hold.active = false
	_player.play("Idle")
	visible = active
	set_process(active)


func _sit_still() -> void:
	visible = true
	_player.play("shock/Shock")
	_player.seek(0.0, true)
	_player.pause()
	_hold.active = true


func _follow_seat() -> void:
	if not is_instance_valid(_ride_van):
		return
	var van := _ride_van.global_transform
	global_transform = van * _seat
	var points := _hold_targets + _hold_poles
	for index in range(mini(points.size(), _ride_points.size())):
		points[index].global_transform = van * _ride_points[index]


## A round has hit him: his flinch, with the rifle out (the hangar's hurt).
func flinch() -> void:
	_rifle.call("flinch")


## Whether he can fire (with the rifle: raised to aim) and reload (with it out).
func can_fire() -> bool:
	return not bool(_rifle.call("armed")) or bool(_rifle.call("can_fire"))


func can_reload() -> bool:
	return not bool(_rifle.call("armed")) or bool(_rifle.call("can_reload"))


## Whether his rifle is out (drawn), and putting it away: `rifle_stowed` when it hangs slung.
func rifle_out() -> bool:
	return bool(_rifle.call("armed")) and bool(_rifle.call("drawn"))


func stow_rifle() -> void:
	_rifle.call("stow")


## Where his weapon's muzzle is, in the world.
func muzzle() -> Vector3:
	if bool(_rifle.call("armed")) and bool(_rifle.call("drawn")):
		return _rifle.call("muzzle")
	if _aim_arms == null:
		return global_position + Vector3.UP * SHOULDERS + _facing() * 0.6
	return _aim_arms.call("muzzle")


## His camera turned so the middle of the screen (the crosshair) lies on `point`: the camera of
## his view (C75), the one behind him tilted on its arm, the one at his eyes not.
func aim_toward(point: Vector3) -> void:
	var eyes := get_camera()
	var tilt := 0.0 if eyes == _eye_camera else ARM_TILT
	var limits := pitch_limits()
	for attempt in range(4):
		var to := point - eyes.global_position
		_pivot.rotation.y = atan2(-to.x, -to.z)
		_pivot.rotation.x = clampf(atan2(to.y, Vector2(to.x, to.z).length()) - tilt, limits.x,
			limits.y)
