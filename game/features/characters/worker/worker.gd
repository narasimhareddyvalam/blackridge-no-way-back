extends Node3D
## A place's worker at his work (rework Plan E part 4; spec §9.4's people at work): one of the key
## workers' models (`game/features/characters/<role>/<role>.glb`) where he works, going round his
## routine: each step a clip, looped or held at its end for a drawn time, or played once. His
## animation runs only within WORK_RANGE of the camera, as the shed's forklift's does; his own
## seeded draw keeps two workers from moving as one. This script alone plays his clips.

const WORK_RANGE := 60.0

var player: AnimationPlayer
var _routine: Array = []
var _step := -1
var _left := 0.0
var _draw := RandomNumberGenerator.new()


## The worker's model, where he stands and faces (`at`), and his routine: steps of [clip, seconds]
## where seconds is a range (Vector2) to loop or hold the clip for, or 0 to play it once through;
## `solid`, a standing man's body that Ethan doesn't walk through.
func setup(model: PackedScene, at: Transform3D, routine: Array, draw_seed: int,
		solid := false) -> void:
	var body := model.instantiate() as Node3D
	body.name = "Body"
	add_child(body)
	global_transform = at
	player = body.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_routine = routine
	_draw.seed = draw_seed
	_next()
	player.advance(_draw.randf() * minf(player.current_animation_length, 3.0))
	if solid:
		var stand := StaticBody3D.new()
		stand.name = "Stand"
		var shape := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.3
		capsule.height = 1.75
		shape.shape = capsule
		shape.position = Vector3.UP * 0.875
		stand.add_child(shape)
		add_child(stand)


## A prop in his hand (`bone`), held at `grip` in the bone's frame (scaled to his model), as the
## dock worker holds his clipboard.
func hold(prop: PackedScene, bone: String, grip: Transform3D, label: String) -> void:
	var skeleton := find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	if skeleton.find_bone(bone) < 0:
		return
	var hand := BoneAttachment3D.new()
	hand.name = label + "Hand"
	hand.bone_name = bone
	skeleton.add_child(hand)
	var thing := prop.instantiate() as Node3D
	thing.name = label
	hand.add_child(thing)
	var scale := 1.0 / maxf(skeleton.global_basis.get_scale().x, 0.0001)
	thing.transform = Transform3D(grip.basis.scaled(Vector3.ONE * scale), grip.origin * scale)


func _process(delta: float) -> void:
	if player == null:
		return
	var camera := get_viewport().get_camera_3d()
	player.active = camera != null \
		and camera.global_position.distance_to(global_position) <= WORK_RANGE
	if not player.active:
		return
	_left -= delta
	if _left <= 0.0:
		_next()


func _next() -> void:
	_step = (_step + 1) % _routine.size()
	var clip := String(_routine[_step][0])
	var spell: Variant = _routine[_step][1]
	player.play(clip)
	if spell is Vector2:
		_left = _draw.randf_range((spell as Vector2).x, (spell as Vector2).y)
	else:
		_left = player.current_animation_length
	if _routine.size() == 1:
		_left = INF
