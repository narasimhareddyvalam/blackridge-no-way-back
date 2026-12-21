extends SceneTree
## The PC-12 at the airfield (spec §9.4: "the PC-12"; §6.4's propeller moment), found during
## rework Plan E part 4's review: its propeller, nav lights, beacon and collision were placed as if
## its nose pointed along its own -z, while the model's fuselage runs along its -x. Its axes are
## measured here from the model itself: forward from the plane's middle to its cockpit's panel.
## F1 the propeller turns at the nose: on the fuselage's centre line, ahead of the panel.
## F2 the nav lights at the wingtips: red on the left, green on the right, each 7 m or more out.
## F3 the anti-collision beacon on the fuselage's centre line, above the cabin's roof.
## F4 its collision runs along the fuselage: points 5 m ahead of and behind its middle at the
##    cabin's height are inside it; a point 5 m out along the wing at that height isn't.

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(app)
	await process_frame
	await process_frame
	for frame in range(3):
		await physics_frame
	var field := (app.get("world") as Node).get("harbour_flats").get("airfield") as Node3D
	var plane := field.get("plane") as Node3D
	var middle := plane.global_position
	var panel := Vector3.INF
	for mesh: MeshInstance3D in plane.find_children("*", "MeshInstance3D", true, false):
		var paint := mesh.mesh.surface_get_material(0)
		if paint != null and paint.resource_name.contains("_asi"):
			var box := mesh.global_transform * mesh.get_aabb()
			panel = box.position + box.size / 2.0
	var forward := Vector3(panel.x - middle.x, 0.0, panel.z - middle.z).normalized()
	var right := forward.cross(Vector3.UP)
	var prop: Vector3 = field.call("nose")
	var prop_side := (prop - middle).dot(right)
	var prop_ahead := (prop - middle).dot(forward)
	_check(absf(prop_side) < 0.3 and prop_ahead > (panel - middle).dot(forward), ("F1: the "
		+ "propeller %.2f m off the centre line, %.2f m ahead of the middle (the panel %.2f)") % [
		prop_side, prop_ahead, (panel - middle).dot(forward)])
	var red_side := INF
	var green_side := -INF
	var beacon := Vector3.INF
	for lamp: OmniLight3D in plane.find_children("*", "OmniLight3D", true, false):
		var side := (lamp.global_position - middle).dot(right)
		var red := lamp.light_color.r > 0.9 and lamp.light_color.g < 0.2
		if lamp.omni_range > 5.0 and red:
			beacon = lamp.global_position
		elif red:
			red_side = side
		elif lamp.light_color.g > 0.9:
			green_side = side
	_check(red_side <= -7.0 and green_side >= 7.0, ("F2: the red nav light %.1f m to the right "
		+ "(left is negative), the green %.1f m") % [red_side, green_side])
	var beacon_side := (beacon - middle).dot(right) if beacon != Vector3.INF else INF
	_check(absf(beacon_side) < 0.5 and beacon.y > 3.0, ("F3: the beacon %.2f m off the centre "
		+ "line, %.2f m up") % [beacon_side, beacon.y])
	var space := app.get_world_3d().direct_space_state
	var inside := func(at: Vector3) -> bool:
		var query := PhysicsPointQueryParameters3D.new()
		query.position = at
		return not space.intersect_point(query, 1).is_empty()
	var ahead: bool = inside.call(middle + forward * 5.0 + Vector3.UP * 1.3)
	var behind: bool = inside.call(middle - forward * 5.0 + Vector3.UP * 1.3)
	var wing: bool = inside.call(middle + right * 5.0 + Vector3.UP * 1.3)
	_check(ahead and behind and not wing, ("F4: its collision 5 m ahead (%s) and behind (%s), not "
		+ "5 m out along the wing (%s)") % [ahead, behind, wing])
	print("PC12 RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
