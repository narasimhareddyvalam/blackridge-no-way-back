extends Node3D
## The airfield's rotating beacon (rework Plan E part 3; spec §9.4's "the rotating beacon"): a
## civil land aerodrome's, one white and one green lens on a head turning RPM times a minute, so a
## viewer sees 24-30 flashes a minute (FAA AIM 2-1-10). Lit by emission alone, each lens brightest
## as it faces the camera; no light.

const RPM := 13.0
const GLOW := 0.6
const FLASH := 14.0
const SHARPNESS := 24.0
const LENS_OUT := 0.27
const RANGE := 2500.0

var head: Node3D
var _lenses: Array[MeshInstance3D] = []


## The beacon's stub and housing in `metal`, its head with the white and the green lens.
func build(metal: Material) -> void:
	var stub := _part(self, "Stub", CylinderMesh.new(), metal)
	(stub.mesh as CylinderMesh).top_radius = 0.07
	(stub.mesh as CylinderMesh).bottom_radius = 0.09
	(stub.mesh as CylinderMesh).height = 1.0
	stub.position = Vector3.UP * 0.5
	head = Node3D.new()
	head.name = "Head"
	add_child(head)
	head.position = Vector3.UP * 1.3
	var housing := _part(head, "Housing", CylinderMesh.new(), metal)
	(housing.mesh as CylinderMesh).top_radius = 0.24
	(housing.mesh as CylinderMesh).bottom_radius = 0.26
	(housing.mesh as CylinderMesh).height = 0.6
	for side in range(2):
		var pivot := Node3D.new()
		pivot.name = "LensPivot%d" % side
		head.add_child(pivot)
		pivot.rotation.y = PI * side
		var paint := StandardMaterial3D.new()
		var colour := Color(1.0, 0.98, 0.92) if side == 0 else Color(0.2, 1.0, 0.45)
		paint.albedo_color = colour * 0.3
		paint.emission_enabled = true
		paint.emission = colour
		paint.emission_energy_multiplier = GLOW
		var lens := _part(pivot, "LensWhite" if side == 0 else "LensGreen", CylinderMesh.new(),
			paint)
		(lens.mesh as CylinderMesh).top_radius = 0.17
		(lens.mesh as CylinderMesh).bottom_radius = 0.17
		(lens.mesh as CylinderMesh).height = 0.04
		lens.position = Vector3(0.0, 0.0, LENS_OUT)
		lens.rotation.x = PI / 2.0
		_lenses.append(lens)


func _process(delta: float) -> void:
	if head == null:
		return
	head.rotate_y(TAU * RPM / 60.0 * delta)
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	for lens in _lenses:
		var facing := (lens.get_parent() as Node3D).global_basis.z
		var to_eye := (camera.global_position - lens.global_position).normalized()
		var beam := pow(maxf(0.0, facing.dot(to_eye)), SHARPNESS)
		(lens.material_override as StandardMaterial3D).emission_energy_multiplier = GLOW \
			+ FLASH * beam


func _part(parent: Node3D, label: String, mesh: Mesh, paint: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.material_override = paint
	part.visibility_range_end = RANGE
	parent.add_child(part)
	return part
