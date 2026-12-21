extends RefCounted
## Sets a model where it stands (C87): its meshes' box in a frame; the model moved so that box sits
## on a point (on its bottom, or with its back to a wall); a box round it that stops a body. Used
## by the airfield's dressing (`airfield_dressing.gd`) and the depot's (`depot_dressing.gd`).


## `node`'s meshes' box in the frame `to` maps the world into.
static func box_in(node: Node3D, to: Transform3D) -> AABB:
	var meshes: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	var box := AABB()
	var first := true
	for found in meshes:
		var mesh := found as MeshInstance3D
		if mesh.mesh == null:
			continue
		var part := to * mesh.global_transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


## Moves `node` so its box (in `frame`'s frame) has its middle at `at` and its bottom at at.y, or,
## `against` a wall (the wall's side of it), its back on the wall's face at `at` along that axis.
static func fit(node: Node3D, frame: Node3D, at: Vector3, against: Vector3 = Vector3.ZERO) -> void:
	var box := box_in(node, frame.global_transform.affine_inverse())
	var shift := at - box.get_center()
	if against == Vector3.ZERO:
		shift.y = at.y - box.position.y
	elif against.x > 0.0:
		shift.x = at.x - box.end.x
	elif against.x < 0.0:
		shift.x = at.x - box.position.x
	elif against.z > 0.0:
		shift.z = at.z - box.end.z
	else:
		shift.z = at.z - box.position.z
	node.global_position += frame.global_transform.basis * shift


## A box `size` at `at` under `parent` that stops a body, in its own body under `parent`.
static func solid(parent: Node3D, at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Solid"
	parent.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	body.add_child(collision)
	return body


## The model at `path` under `parent` as `label`, turned `turn` degrees about the vertical (and, a
## drum on its side, rolled `roll` degrees about its own axis), standing on `at` (in `parent`'s
## frame), solid as the box round it.
static func place(parent: Node3D, path: String, label: String, at: Vector3, turn: float,
		roll: float = 0.0) -> Node3D:
	var model := (load(path) as PackedScene).instantiate() as Node3D
	model.name = label
	parent.add_child(model)
	var basis := Basis(Vector3.UP, deg_to_rad(turn))
	if roll != 0.0:
		basis = basis * Basis(Vector3.BACK, deg_to_rad(roll))
	model.transform = Transform3D(basis, at)
	fit(model, parent, at)
	var own := box_in(model, model.global_transform.affine_inverse())
	solid(model, own.get_center(), own.size)
	return model
