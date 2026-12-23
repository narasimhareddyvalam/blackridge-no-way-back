extends SceneTree
## The drivers' room's coffee machine (the author, 2026-12-20: "the coffee machine doesnt look like
## coffee machine, improve it"): a hot-drinks vending machine made for the game in Blender by
## tools/art/build_coffee_machine.py, after Necta's Kikko Max Classic (N&W Global Vending's sheet
## L250F0: 1830 mm high, 540 mm wide, 650 mm deep), in place of the plain dark box with its orange
## rectangle that `office_block.gd` built by the room's window.
## CM1 the machine is the made model, not a box: an instance of coffee_machine.glb named
##     "CoffeeMachine" under the office block, 1.83 m high (+-0.02), 0.54 m wide and 0.65 m deep
##     (+-0.01), and no box meshes named for it are left.
## CM2 it stands where the box stood: its middle within 0.1 m of the box's (BOX_AT) and at its z
##     (+-0.02); its back to the room's east wall, within 0.03 m of the wall's inner face; its
##     front toward the room (-x); its base on the floor (a ray down in front of it meets the floor
##     at the dock's 1.22 m, and its base is within 0.01 m of it).
## CM3 it is solid where the machine is: a box collider named for it in the office block's body
##     covers the model to 0.02 m on every side, and a ray at chest height toward its face is
##     stopped within 0.03 m of the face.
## CM4 its lit parts glow by emission: its selection panel, its sign and its cup bay each have an
##     emissive material, and no Light3D is under it (test_place_machines K4 holds the world's).
## CM5 it is clear of Ethan's ways and the room's marks: his body keeps 0.1 m or more off its
##     collider along test_office_block's walk out of the room and at the mission's spots in the
##     room (the_wrong_cargo.gd's DRIVERS_ROOM, ROOM_WAY_OUT) and the window scene's AT_WINDOW;
##     the cup's place on the sill (CUP) is 0.3 m or more from it; the mission's COFFEE is in front
##     of its face, 0.1 m or more out from it and within its width; and its collider overlaps no
##     other solid thing in the world.
## CM6 the coffee still comes from it, from a stage 3 save with the keys handed in at the hatch:
##     placed at COFFEE as the other suites place him, Ethan stands on the room's floor within
##     COFFEE_NEAR of it and the mission offers "Get a coffee"; walked at the machine from the
##     room's middle with the real move input (W, the mouse turning him), he is stopped at its
##     face, where "Get a coffee" is offered; E there gets it (the mission's coffee taken) and the
##     machine brews once (the office block's "coffee_machine" sound).

const GLB := "res://features/environments/industrial_loop/art/coffee_machine/coffee_machine.glb"
const HIGH := 1.83
const WIDE := 0.54
const DEEP := 0.65
## Where the box stood: its footprint's middle on the floor (office_block.gd before the change:
## the room's east wall's outer face less its partition and 0.27 m, at z 127.67).
const BOX_AT := Vector3(237.91, 1.22, 127.67)
const LIT_PARTS: Array[String] = ["CoffeeMachinePanel", "CoffeeMachineSign",
	"CoffeeMachineCupBay"]
const OFFICE_SCRIPT := "res://features/environments/industrial_loop/office_block.gd"
const WINDOW_SCRIPT := "res://features/missions/the_wrong_cargo/window_scene.gd"
const WALK_SCRIPT := "res://tests/test_office_block.gd"
const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const CLEAR := 0.1

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _office: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-coffee-machine-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(STAGE_THREE)
	var compound := _app.get_node("IndustrialLoop").get("compound") as Node3D
	_office = compound.get("office_block") as Node3D if compound != null else null
	var machine := _office.get_node_or_null("CoffeeMachine") as Node3D if _office != null \
		else null
	if machine == null or _cargo == null:
		for label in ["CM1", "CM2", "CM3", "CM4", "CM5", "CM6"]:
			_check(false, "%s: the drivers' room has no coffee machine (or no mission)" % label)
		_finish()
		return
	var room: Rect2 = _office_constant("DRIVERS_ROOM")
	var wall := room.end.x - float(_office_constant("PARTITION"))
	var box := _model_box(machine)
	var collider := _office.get_node_or_null("OfficeBlockBody/CoffeeMachine") as CollisionShape3D
	_check_model(machine, box)
	_check_place(machine, box, wall)
	_check_solid(box, collider)
	_check_lit(machine)
	_check_clear(collider)
	await _check_coffee(box)
	_finish()


func _check_model(machine: Node3D, box: AABB) -> void:
	var leftovers: Array[String] = []
	for found in _office.find_children("CoffeeMachine*", "MeshInstance3D", false, false):
		if (found as MeshInstance3D).mesh is BoxMesh:
			leftovers.append(String(found.name))
	var made := machine.scene_file_path == GLB and not machine is MeshInstance3D
	_check(made and absf(box.size.y - HIGH) <= 0.02 and absf(box.size.z - WIDE) <= 0.01
		and absf(box.size.x - DEEP) <= 0.01 and leftovers.is_empty(), ("CM1: the machine is the "
		+ "made model (%s, \"%s\"), %.3f m high, %.3f m wide, %.3f m deep (the sheet's %.2f, %.2f, "
		+ "%.2f); box meshes left for it: %s") % [made, machine.scene_file_path, box.size.y,
		box.size.z, box.size.x, HIGH, WIDE, DEEP, leftovers])


func _check_place(machine: Node3D, box: AABB, wall: float) -> void:
	var middle := box.get_center()
	var front := machine.global_basis.z.normalized()
	var probe := Vector3(box.position.x - 0.2, BOX_AT.y + 1.0, middle.z)
	var hit := _ray(probe, probe + Vector3.DOWN * 2.0)
	var floor_y: float = (hit["position"] as Vector3).y if not hit.is_empty() else INF
	_check(absf(middle.x - BOX_AT.x) <= 0.1 and absf(middle.z - BOX_AT.z) <= 0.02
		and box.end.x <= wall + 0.001 and wall - box.end.x <= 0.03 and front.dot(Vector3.LEFT)
		> 0.99 and absf(floor_y - BOX_AT.y) <= 0.01 and absf(box.position.y - BOX_AT.y) <= 0.01,
		("CM2: where the box stood: its middle (%.3f, %.3f) to the box's (%.2f, %.2f); its back "
		+ "%.3f m off the east wall's inner face (x %.2f); its front toward %s; the floor in front "
		+ "of it at %.3f m, its base at %.3f m") % [middle.x, middle.z, BOX_AT.x, BOX_AT.z,
		wall - box.end.x, wall, front, floor_y, box.position.y])


func _check_solid(box: AABB, collider: CollisionShape3D) -> void:
	var solid := _collider_box(collider)
	var worst := 0.0
	if solid.size != Vector3.ZERO:
		for axis in range(3):
			worst = maxf(worst, maxf(solid.position[axis] - box.position[axis],
				box.end[axis] - solid.end[axis]))
	var chest := Vector3(box.position.x - 1.2, BOX_AT.y + 1.3, box.get_center().z)
	var hit := _ray(chest, chest + Vector3.RIGHT * 2.0)
	var stopped: float = (hit["position"] as Vector3).x if not hit.is_empty() else INF
	_check(solid.size != Vector3.ZERO and worst <= 0.02 and absf(stopped - box.position.x)
		<= 0.03, ("CM3: solid where the machine is: a box collider for it (%s), the model %.3f m "
		+ "out of it at worst; a ray at chest height stopped at x %.3f, its face at %.3f") % [
		solid.size != Vector3.ZERO, worst, stopped, box.position.x])


func _check_lit(machine: Node3D) -> void:
	var glowing: Array[String] = []
	for part in LIT_PARTS:
		var mesh := machine.find_child(part, true, false) as MeshInstance3D
		if _glows(mesh):
			glowing.append(part)
	var lights := machine.find_children("*", "Light3D", true, false)
	_check(glowing.size() == LIT_PARTS.size() and lights.is_empty(), ("CM4: lit by emission: "
		+ "%s of %s glow; lights under the machine: %d") % [glowing, LIT_PARTS, lights.size()])


func _check_clear(collider: CollisionShape3D) -> void:
	var solid := _collider_box(collider)
	var foot := Rect2(solid.position.x, solid.position.z, solid.size.x, solid.size.z)
	var radius := _radius()
	var walk_marks := (load(WALK_SCRIPT) as Script).get_script_constant_map()
	var walk: Array = [(walk_marks["INTO_THE_ROOM"] as Array).back()]
	walk.append_array(walk_marks["OUT_OF_THE_ROOM"] as Array)
	var window := (load(WINDOW_SCRIPT) as Script).get_script_constant_map()
	var spots := {"the walk out of the room": _path_to_rect(walk, foot),
		"DRIVERS_ROOM": _to_rect(_flat2(_cargo.get("DRIVERS_ROOM")), foot),
		"ROOM_WAY_OUT": _to_rect(_flat2(_cargo.get("ROOM_WAY_OUT")), foot),
		"AT_WINDOW": _to_rect(_flat2(window["AT_WINDOW"]), foot)}
	var report: Array[String] = []
	var kept := true
	for spot: String in spots:
		var gap := float(spots[spot]) - radius
		kept = kept and gap >= CLEAR
		report.append("%s %.2f m" % [spot, gap])
	var cup := _to_rect(_flat2(window["CUP"]), foot)
	var coffee := _flat2(_cargo.get("COFFEE"))
	var out_front := foot.position.x - coffee.x
	var before := coffee.y > foot.position.y and coffee.y < foot.end.y
	var others := _overlapping(collider, solid)
	_check(kept and cup >= 0.3 and out_front >= CLEAR and before and others.is_empty(), ("CM5: "
		+ "clear of Ethan's ways (his body off it: %s), the cup's place %.2f m from it, COFFEE "
		+ "%.2f m out in front of its face (within its width %s); other solid things in its "
		+ "place: %s") % [", ".join(report), cup, out_front, before, others])


func _check_coffee(box: AABB) -> void:
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	_put(_cargo.get("KEY_HATCH"))
	await _seconds(0.3)
	await _press("interact")
	await _seconds(0.3)
	var coffee: Vector3 = _cargo.get("COFFEE")
	var near := float(_cargo.get("COFFEE_NEAR"))
	_put(coffee)
	await _seconds(0.3)
	var placed := _driver.global_position
	var placed_offer := String(_cargo.call("foot_action", placed))
	_check(bool(_cargo.get("keys_handed_in")) and absf(placed.y - BOX_AT.y) < 0.1
		and bool(_office.call("in_drivers_room", placed)) and placed.distance_to(coffee) < near
		and placed_offer == "Get a coffee", ("CM6: placed at COFFEE (keys in %s), Ethan stands "
		+ "at (%.2f, %.2f, feet %.2f m), %.2f m from it (%.1f), offered \"%s\"") % [
		_cargo.get("keys_handed_in"), placed.x, placed.z, placed.y, placed.distance_to(coffee),
		near, placed_offer])
	var middle: Vector3 = _cargo.get("DRIVERS_ROOM")
	_put(Vector3(middle.x, float(_cargo.get("ROOM_FLOOR")), middle.z))
	await _seconds(0.3)
	var aim := Vector3(box.position.x + 0.5, 0.0, box.get_center().z)
	Input.action_press("accelerate")
	var time := 0.0
	while time < 3.5:
		_driver.call("look_toward", _flat(aim - _driver.global_position).normalized())
		await physics_frame
		time += 1.0 / 60.0
	Input.action_release("accelerate")
	await _seconds(0.3)
	var at := _driver.global_position
	var gap := box.position.x - at.x
	var offer := String(_cargo.call("foot_action", at))
	await _press("interact")
	await _seconds(0.3)
	var played := {}
	var found: Variant = _office.get("played")
	if found is Dictionary:
		played = found
	var brewed := int(played.get("coffee_machine", 0))
	_check(gap >= _radius() - 0.02 and gap <= _radius() + 0.1 and at.distance_to(coffee) < near
		and offer == "Get a coffee" and bool(_cargo.get("_coffee")) and brewed == 1, ("CM6: "
		+ "walked at it with W from the room's middle, Ethan stopped %.2f m off its face (his body "
		+ "%.2f), %.2f m from COFFEE, offered \"%s\"; E: coffee taken %s, the machine brewed %d "
		+ "time(s)") % [gap, _radius(), at.distance_to(coffee), offer, _cargo.get("_coffee"),
		brewed])


func _start(save: String) -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	await process_frame
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(1.0)
	_driver = _app.get("driver")
	_cargo = _app.get("cargo")


func _office_constant(key: String) -> Variant:
	return (load(OFFICE_SCRIPT) as Script).get_script_constant_map()[key]


## The model's box in the world: its meshes' boxes together.
func _model_box(model: Node3D) -> AABB:
	var meshes := model.find_children("*", "MeshInstance3D", true, false)
	if model is MeshInstance3D:
		meshes.append(model)
	var box := AABB()
	for index in range(meshes.size()):
		var mesh := meshes[index] as MeshInstance3D
		var part := mesh.global_transform * mesh.get_aabb()
		box = part if index == 0 else box.merge(part)
	return box


func _collider_box(collider: CollisionShape3D) -> AABB:
	if collider == null or not collider.shape is BoxShape3D:
		return AABB()
	var size := (collider.shape as BoxShape3D).size
	return collider.global_transform * AABB(-size / 2.0, size)


func _glows(mesh: MeshInstance3D) -> bool:
	if mesh == null or mesh.mesh == null:
		return false
	for index in range(mesh.mesh.get_surface_count()):
		var surface := mesh.get_active_material(index) as BaseMaterial3D
		if surface != null and surface.emission_enabled \
				and surface.emission_energy_multiplier > 0.0 \
				and surface.emission.get_luminance() > 0.05:
			return true
	return false


## The solid things, other than its own collider, in the machine's place (1 cm inside its box).
func _overlapping(collider: CollisionShape3D, solid: AABB) -> Array[String]:
	var names: Array[String] = []
	if collider == null:
		names.append("(no collider)")
		return names
	var shape := BoxShape3D.new()
	shape.size = solid.size - Vector3.ONE * 0.02
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, solid.get_center())
	for hit: Dictionary in _app.get_world_3d().direct_space_state.intersect_shape(query, 32):
		var body := hit["collider"] as CollisionObject3D
		var owner_node: Object = null
		if body != null:
			owner_node = body.shape_owner_get_owner(body.shape_find_owner(int(hit["shape"])))
		if owner_node != collider:
			names.append("%s/%s" % [body.name if body != null else "?",
				(owner_node as Node).name if owner_node is Node else "?"])
	return names


func _radius() -> float:
	var found: Variant = _driver.get("_collision")
	if found is CollisionShape3D and (found as CollisionShape3D).shape is CapsuleShape3D:
		return ((found as CollisionShape3D).shape as CapsuleShape3D).radius
	return 0.3


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	return _app.get_world_3d().direct_space_state.intersect_ray(query)


## How far `at` is from `rect` on the ground (0 inside it).
func _to_rect(at: Vector2, rect: Rect2) -> float:
	var dx := maxf(maxf(rect.position.x - at.x, at.x - rect.end.x), 0.0)
	var dz := maxf(maxf(rect.position.y - at.y, at.y - rect.end.y), 0.0)
	return Vector2(dx, dz).length()


## The least distance on the ground from the path through `points` to `rect`, every centimetre.
func _path_to_rect(points: Array, rect: Rect2) -> float:
	var least := INF
	for index in range(points.size() - 1):
		var a := _flat2(points[index])
		var b := _flat2(points[index + 1])
		var steps := maxi(1, ceili(a.distance_to(b) / 0.01))
		for k in range(steps + 1):
			least = minf(least, _to_rect(a.lerp(b, float(k) / float(steps)), rect))
	return least


func _flat2(at: Vector3) -> Vector2:
	return Vector2(at.x, at.z)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _put(at: Vector3) -> void:
	_driver.global_position = Vector3(at.x, at.y + 0.05, at.z)
	_driver.velocity = Vector3.ZERO


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _until(done: Callable, limit: float) -> bool:
	var time := 0.0
	while not done.call() and time < limit:
		await physics_frame
		time += 1.0 / 60.0
	return done.call()


func _seconds(seconds: float) -> void:
	var time := 0.0
	while time < seconds:
		await physics_frame
		time += 1.0 / 60.0


func _timeout() -> void:
	_check(false, "The coffee machine's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("COFFEE MACHINE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
