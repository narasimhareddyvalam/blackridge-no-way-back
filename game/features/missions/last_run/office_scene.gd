extends Node3D
## M4 the hangar office (spec §7.3: "From inside the office at Lily's height: the door opens,
## Ethan's silhouette against the hangar lights. The minder raises her hands and backs to the wall.
## Lily on a chair with her backpack, seen past Ethan's legs. He kneels, his back to us, her face in
## the desk lamp: 'I'm your Uncle Ethan. Your mom sent me.' Fade."; rework Plan D part 2, task 2).
## The office as Lily is found in it (from stage 4, until she is aboard): its door's leaf, hinged on
## the far jamb and swung in, clear of the way from the door to her; a desk against the back wall
## with a desk lamp lighting her face; a chair by her and her backpack on the floor by it; the
## minder seated in a chair back against the side wall, her eyes on the door (the compound guard's
## model, her only clip a seated idle, her cap hidden: a stand-in); each solid. Ethan stands in
## the doorway for the scene (`doorway`), and no clip has him kneel, so his line plays over the
## last shot's fade (the clips plan's fallback, as is Lily standing by her chair). Its clock runs
## with the shots and speaks his line in the last. The layout is Claude Code's draft.

signal spoke(speaker: String, words: String)
signal quiet

const Build = preload("res://shared/components/mesh_builder.gd")
const MINDER = preload("res://features/characters/compound_guard/compound_guard.glb")
## In the office's own frame (`airfield.gd`'s `office`, 6.0 x 3.0 x 4.5 m, its front wall at
## z -2.25 with the door at x 1.1, 0.95 wide): Lily's place (Last Run's LILY_IN_OFFICE), her chair
## and backpack, the desk and its lamp, the minder's chair, the door's hinge (its far jamb), and
## where Ethan stands.
const LILY := Vector3(-1.2, 0.0, 0.6)
const CHAIR := Vector3(-1.65, 0.0, 0.5)
const BACKPACK := Vector3(-1.95, 0.0, 0.25)
const DESK := Vector3(-1.5, 0.0, 1.75)
const LAMP := Vector3(-1.05, 0.0, 1.55)
const MINDER_AT := Vector3(-2.55, 0.0, -0.9)
const HINGE := Vector3(1.56, 0.0, -2.25)
const DOOR_LEAF := Vector2(0.92, 2.05)
const DOORWAY := Vector3(1.1, 0.0, -2.75)
## The shots, each [name, seconds] (the spec's ~20 s, tightened), and when the line is spoken.
const SHOTS: Array = [["door", 4.0], ["minder", 3.0], ["past_his_legs", 3.0], ["the_line", 4.0]]
const WORDS_AT := 10.4
const QUIET_AT := 13.2
const LINE: Array[String] = ["ETHAN", "I'm your Uncle Ethan. Your mom sent me."]

var office: Node3D
var floor_y := 0.0
var _clock := -1.0
var _said := false
var _hushed := false


## The office as she is found in it, on `field`'s office, Lily standing at her place.
func stage(field: Node3D, lily: Node3D) -> void:
	office = field.get("office") as Node3D
	floor_y = lily.global_position.y
	var wood := Build.material(Color(0.5, 0.38, 0.27), 0.75)
	var steel := Build.material(Color(0.3, 0.31, 0.33), 0.5)
	var leaf := Node3D.new()
	leaf.name = "OfficeDoorLeaf"
	add_child(leaf)
	leaf.global_transform = Transform3D(Basis(Vector3.UP, PI / 2.0), _at(HINGE))
	Build.box(leaf, Vector3(-DOOR_LEAF.x / 2.0, DOOR_LEAF.y / 2.0, 0.0), Vector3(DOOR_LEAF.x,
		DOOR_LEAF.y, 0.04), Build.material(Color(0.55, 0.56, 0.55), 0.5)).name = "DoorPanel"
	_solid(leaf, Vector3(-DOOR_LEAF.x / 2.0, DOOR_LEAF.y / 2.0, 0.0), Vector3(DOOR_LEAF.x,
		DOOR_LEAF.y, 0.05))
	var desk := _at(DESK)
	Build.box(self, desk + Vector3.UP * 0.74, Vector3(1.4, 0.04, 0.7), wood).name = "Desk"
	_solid(self, desk + Vector3.UP * 0.38, Vector3(1.4, 0.76, 0.7))
	for corner: Vector2 in [Vector2(-0.65, -0.3), Vector2(0.65, -0.3), Vector2(-0.65, 0.3),
			Vector2(0.65, 0.3)]:
		Build.box(self, desk + Vector3(corner.x, 0.36, corner.y), Vector3(0.04, 0.72, 0.04),
			steel).name = "DeskLeg"
	var lamp_at := _at(LAMP)
	Build.cylinder(self, lamp_at + Vector3.UP * 0.77, 0.08, 0.02, steel).name = "LampBase"
	Build.cylinder(self, lamp_at + Vector3.UP * 0.98, 0.012, 0.4, steel).name = "LampArm"
	Build.cylinder(self, lamp_at + Vector3.UP * 1.18, 0.05, 0.1, steel, 0.09).name = "LampShade"
	var light := OmniLight3D.new()
	light.name = "DeskLamp"
	add_child(light)
	light.global_position = lamp_at + Vector3(-0.05, 1.1, -0.25)
	light.light_color = Color(1.0, 0.84, 0.6)
	light.light_energy = 1.4
	light.omni_range = 2.4
	light.shadow_enabled = false
	_chair(_at(CHAIR), _toward(CHAIR, LILY + Vector3.RIGHT * 0.6), wood, steel, "Chair")
	var pack := Build.box(self, _at(BACKPACK) + Vector3.UP * 0.19, Vector3(0.28, 0.38, 0.16),
		Build.material(Color(0.55, 0.22, 0.45), 0.8))
	pack.name = "Backpack"
	pack.rotation.y = 0.4
	Build.box(pack, Vector3(0.0, 0.1, 0.09), Vector3(0.24, 0.14, 0.03), Build.material(
		Color(0.45, 0.17, 0.37), 0.8)).name = "BackpackPocket"
	var door := _at(DOORWAY + Vector3(0.0, 0.0, 0.5))
	_chair(_at(MINDER_AT), _toward(MINDER_AT, DOORWAY), wood, steel, "MinderChair")
	var minder := MINDER.instantiate() as Node3D
	minder.name = "Minder"
	add_child(minder)
	minder.global_position = _at(MINDER_AT)
	var look := door - minder.global_position
	minder.rotation.y = atan2(look.x, look.z)
	var player := minder.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	player.play("SitIdle")
	_hide_cap(minder)
	_solid(minder, Vector3(0.0, 0.65, 0.15), Vector3(0.5, 1.3, 0.7))


## Where Ethan stands for the scene: just outside the office's open door, in the hangar's light.
func doorway() -> Vector3:
	return _at(DOORWAY)


## The scene's shots, from the office, Lily and the doorway.
func shots() -> Array:
	var lily := _at(LILY)
	var face := lily + Vector3.UP * 1.05
	var door := _at(Vector3(1.1, 0.0, -2.25))
	var minder := _at(MINDER_AT) + Vector3.UP * 1.0
	return [
		{"name": "door", "seconds": float(SHOTS[0][1]), "fov": Vector2(40.0, 37.0),
			"exposure": 1.2, "gamma": 0.84,
			"from": _look(_at(Vector3(-0.8, 1.0, 0.9)), door + Vector3.UP * 1.3),
			"to": _look(_at(Vector3(-0.7, 1.0, 0.8)), door + Vector3.UP * 1.25)},
		{"name": "minder", "seconds": float(SHOTS[1][1]), "fov": Vector2(36.0, 30.0),
			"exposure": 1.2, "gamma": 0.84,
			"from": _look(_at(Vector3(-0.5, 1.5, -1.1)), minder),
			"to": _look(_at(Vector3(-0.8, 1.45, -1.05)), minder)},
		{"name": "past_his_legs", "seconds": float(SHOTS[2][1]), "fov": Vector2(38.0, 36.0),
			"exposure": 1.2, "gamma": 0.84,
			"from": _look(_at(Vector3(2.0, 0.45, -3.3)), lily + Vector3.UP * 0.8),
			"to": _look(_at(Vector3(1.97, 0.47, -3.22)), lily + Vector3.UP * 0.8)},
		{"name": "the_line", "seconds": float(SHOTS[3][1]), "fov": Vector2(30.0, 27.0),
			"exposure": 1.2, "gamma": 0.84, "out": 1.2,
			"from": _look(_at(Vector3(1.95, 1.55, -3.25)), face),
			"to": _look(_at(Vector3(1.92, 1.52, -3.15)), face)},
	]


## Starts the scene's clock, with the shots.
func follow() -> void:
	_clock = 0.0
	_said = false
	_hushed = false


func _process(delta: float) -> void:
	if _clock < 0.0:
		return
	_clock += delta
	if not _said and _clock >= WORDS_AT:
		_said = true
		spoke.emit(LINE[0], LINE[1])
	if _said and not _hushed and _clock >= QUIET_AT:
		_hushed = true
		quiet.emit()


func _chair(at: Vector3, facing: float, wood: Material, steel: Material, label: String) -> void:
	var chair := Node3D.new()
	chair.name = label
	add_child(chair)
	chair.global_transform = Transform3D(Basis(Vector3.UP, facing), at)
	Build.box(chair, Vector3(0.0, 0.45, 0.0), Vector3(0.44, 0.05, 0.42), wood).name = "Seat"
	_solid(chair, Vector3(0.0, 0.47, 0.0), Vector3(0.46, 0.94, 0.44))
	Build.box(chair, Vector3(0.0, 0.72, -0.2), Vector3(0.42, 0.5, 0.04), wood).name = "Back"
	for corner: Vector2 in [Vector2(-0.19, -0.18), Vector2(0.19, -0.18), Vector2(-0.19, 0.18),
			Vector2(0.19, 0.18)]:
		Build.box(chair, Vector3(corner.x, 0.22, corner.y), Vector3(0.03, 0.44, 0.03),
			steel).name = "ChairLeg"


## A solid box under `parent` (its own body, so it moves with the part it is).
func _solid(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Solid"
	parent.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	body.add_child(collision)


## The minder's cap (the compound guard's model's hat) hidden: she is not on a gate's watch.
func _hide_cap(minder: Node3D) -> void:
	var clear := StandardMaterial3D.new()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	for found in minder.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		for index in range(mesh.mesh.get_surface_count()):
			var material := mesh.mesh.surface_get_material(index)
			if material != null and String(material.resource_name).to_lower().contains("hat"):
				mesh.set_surface_override_material(index, clear)


## A point of the office's frame in the world, on its floor.
func _at(local: Vector3) -> Vector3:
	var world := office.to_global(local)
	return Vector3(world.x, floor_y + local.y, world.z)


## The yaw that turns a chair at `from` (the office's frame) to face `to`.
func _toward(from: Vector3, to: Vector3) -> float:
	var look := _at(to) - _at(from)
	return atan2(look.x, look.z)


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)
