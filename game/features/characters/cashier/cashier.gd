extends Node3D
## The gas station's night cashier behind the store's counter (the author, 2026-12-20: "add a new
## cashier character"; Microsoft Rocketbox's Female_Adult_02, `cashier.glb`, converted by
## tools/art/convert_station_store.py): she stands at the register in her idle and, when Ethan
## pays, takes his money (Take, once) before standing easy again. Her animation runs only within
## WORK_RANGE of the camera, as a worker's does. This script alone plays her clips.

const WORK_RANGE := 60.0
const BLEND := 0.3

var player: AnimationPlayer


## Her model, where she stands and faces (`at`), and her own seeded start in the idle; a standing
## woman's body that Ethan doesn't walk through.
func setup(model: PackedScene, at: Transform3D, draw_seed: int) -> void:
	var body := model.instantiate() as Node3D
	body.name = "Body"
	add_child(body)
	global_transform = at
	player = body.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	player.animation_finished.connect(_finished)
	player.play("Idle")
	var draw := RandomNumberGenerator.new()
	draw.seed = draw_seed
	player.advance(draw.randf() * minf(player.current_animation_length, 2.5))
	var stand := StaticBody3D.new()
	stand.name = "Stand"
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.7
	shape.shape = capsule
	shape.position = Vector3.UP * 0.85
	stand.add_child(shape)
	add_child(stand)


## Ethan has paid at the counter: she takes the money, then goes back to her idle.
func serve() -> void:
	if player != null and player.has_animation("Take"):
		player.play("Take", BLEND)


func _finished(clip: StringName) -> void:
	if clip == &"Take":
		player.play("Idle", BLEND)


func _process(_delta: float) -> void:
	if player == null:
		return
	var camera := get_viewport().get_camera_3d()
	player.active = camera != null \
		and camera.global_position.distance_to(global_position) <= WORK_RANGE
