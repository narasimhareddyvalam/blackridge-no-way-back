extends CharacterBody3D
## The player: a grey capsule. W, A, S and D walk it along the world's axes (W is -Z, "ahead" of
## the guard's patrol), Shift runs. It stands on collision layer 2, so the guard's sight ray, which
## only stops at layer 1 (the floor and walls), never stops at the player.

const WALK := 1.7
const RUN := 4.5
const GRAVITY := 9.8


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.8
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.9, 0.0)
	add_child(shape)
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.3
	mesh.height = 1.8
	body.mesh = mesh
	body.position = Vector3(0.0, 0.9, 0.0)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.85, 0.85, 0.8)
	body.material_override = paint
	add_child(body)


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var speed := RUN if Input.is_action_pressed("sprint") else WALK
	velocity.x = input.x * speed
	velocity.z = input.y * speed
	velocity.y = 0.0 if is_on_floor() else velocity.y - GRAVITY * delta
	move_and_slide()
