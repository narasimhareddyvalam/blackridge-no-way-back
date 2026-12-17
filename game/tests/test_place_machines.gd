extends SceneTree
## Rework Plan E, Part 3, task 2 (spec §9.4's "Life in it": machines; G5): the places' machines.
## K1 the airfield's rotating beacon on the hangar's roof: its head turns at a rate that flashes its
##    white and green lenses 24-30 times a minute (an aerodrome beacon), lit by emission, no light.
## K2 the wharf's reefers: four 40 ft high-cube boxes in a row (their collision 12.192 x 2.896 x
##    2.438 m), each with its machinery unit on its east end, a lit display (emissive), a power
##    cable to a plug post; their hum beside them.
## K3 the wharf's cameras, on the gatehouse and a mast: switched off (nothing lit on them).
## K4 the world's lights and shadow casters number as before the task.
## K5 nothing new stands in the lane from the gate to the berth or on the berth's apron: the van's
##    body swept from inside the gate to the berth meets nothing, and every new machine's footprint
##    keeps out of the lane and the apron.

const LIGHTS := 197
const SHADOWS := 55
const GATE := Vector3(843.0, 0.0, 200.0)
const BERTH := Vector3(985.0, 0.0, 232.0)
const LANE := Rect2(840.0, 194.0, 160.0, 72.0)
const APRON := Rect2(978.0, 218.0, 22.0, 30.0)
const REEFER_SIZE := Vector3(12.192, 2.896, 2.438)

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-place-machines-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(10)
	await _beacon()
	_reefers()
	_cameras()
	_lights()
	_out_of_the_way()
	_finish()


func _beacon() -> void:
	var beacon := _node("RotatingBeacon")
	if beacon == null:
		_check(false, "K1: no rotating beacon at the airfield")
		return
	var head := beacon.get_node("Head") as Node3D
	var before := head.global_basis.z
	await _frames(6)
	var turned := rad_to_deg(before.angle_to(head.global_basis.z)) * 10.0
	var flashes := turned / 360.0 * 60.0 * 2.0
	var colours: Array[String] = []
	for lens: MeshInstance3D in head.find_children("Lens*", "MeshInstance3D", true, false):
		var paint := lens.material_override as StandardMaterial3D
		if paint != null and paint.emission_enabled:
			colours.append("green" if paint.emission.g > paint.emission.r * 1.5 else "white")
	var lit := beacon.find_children("*", "Light3D", true, false).is_empty()
	var hangar_roof := 8.0
	_check(flashes >= 24.0 and flashes <= 30.0 and colours.has("white") and colours.has("green")
		and lit and beacon.global_position.y >= hangar_roof, ("K1: the airfield's beacon at %s "
		+ "turns %.0f° a second, %.1f flashes a minute; lenses %s; no light in it (%s)") % [
		beacon.global_position.snapped(Vector3.ONE * 0.1), turned, flashes, colours, lit])


func _reefers() -> void:
	var units := root.find_children("ReeferUnit*", "Node3D", true, false)
	var lit := 0
	var cabled := 0
	for unit: Node in units:
		for part: MeshInstance3D in (unit as Node3D).find_children("*", "MeshInstance3D", true,
				false):
			var paint := part.material_override as StandardMaterial3D
			if paint != null and paint.emission_enabled and String(part.name) == "Display":
				lit += 1
		if (unit as Node3D).find_child("Cable", true, false) != null \
				and (unit as Node3D).find_child("PlugPost", true, false) != null:
			cabled += 1
	var boxes := 0
	for shape: CollisionShape3D in root.find_children("*", "CollisionShape3D", true, false):
		var box := shape.shape as BoxShape3D
		if box != null and box.size.is_equal_approx(REEFER_SIZE):
			for unit: Node in units:
				if shape.global_position.distance_to((unit as Node3D).global_position) < 7.5:
					boxes += 1
					break
	var hum := root.find_children("ReeferHum", "AudioStreamPlayer3D", true, false)
	var by_them := not hum.is_empty() and not units.is_empty() \
		and (hum[0] as Node3D).global_position.distance_to((units[0] as Node3D).global_position) \
		< 10.0
	_check(units.size() == 4 and lit == 4 and cabled == 4 and boxes == 4 and by_them, ("K2: %d "
		+ "reefer units, %d lit, %d cabled to a plug post, %d boxes at their measures; the hum by "
		+ "them (%s)") % [units.size(), lit, cabled, boxes, by_them])


func _cameras() -> void:
	var cameras := root.find_children("WharfCamera*", "Node3D", true, false)
	var dark := true
	for camera: Node in cameras:
		dark = dark and (camera as Node3D).find_children("*", "Light3D", true, false).is_empty()
		for part: MeshInstance3D in (camera as Node3D).find_children("*", "MeshInstance3D", true,
				false):
			var paint := part.material_override as StandardMaterial3D
			dark = dark and (paint == null or not paint.emission_enabled)
	_check(cameras.size() == 2 and dark, "K3: %d wharf cameras, switched off (%s)" % [
		cameras.size(), dark])


func _lights() -> void:
	var lights := root.find_children("*", "Light3D", true, false)
	var shadows := 0
	for light: Light3D in lights:
		shadows += 1 if light.shadow_enabled else 0
	_check(lights.size() == LIGHTS and shadows == SHADOWS, ("K4: %d lights, %d casting shadows "
		+ "(before the task: %d, %d)") % [lights.size(), shadows, LIGHTS, SHADOWS])


func _out_of_the_way() -> void:
	var van := _app.get_node("FreightVan") as CharacterBody3D
	var space := _app.get_world_3d().direct_space_state
	var sweep := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 1.8, 6.0)
	sweep.shape = box
	sweep.exclude = [van.get_rid()]
	var way := BERTH - GATE
	sweep.transform = Transform3D(Basis.looking_at(way.normalized(), Vector3.UP), GATE
		+ Vector3.UP * 1.4)
	sweep.motion = way
	var free := space.cast_motion(sweep)
	var clear := free.size() == 2 and free[0] >= 1.0
	var kept := true
	for name in ["ReeferUnit*", "WharfCamera*"]:
		for found: Node in root.find_children(name, "Node3D", true, false):
			var at := (found as Node3D).global_position
			kept = kept and not LANE.has_point(Vector2(at.x, at.z)) \
				and not APRON.has_point(Vector2(at.x, at.z))
	_check(clear and kept, ("K5: the van's body swept from the gate to the berth meets nothing "
		+ "(%s); every new machine off the lane and the apron (%s)") % [clear, kept])


func _node(label: String) -> Node3D:
	var found := root.find_children(label, "Node3D", true, false)
	return found[0] as Node3D if not found.is_empty() else null


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The places' machine checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("PLACE MACHINES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
