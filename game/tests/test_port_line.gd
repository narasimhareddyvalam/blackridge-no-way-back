extends SceneTree
## Rework Plan C, Part 4, task 1 (spec §6.4 step 5, §9.4: "Back lots, port rail crossing ... a
## freight train, barriers, signals, the bell"): the port line on the harbour flats, from the rim's
## tunnel to the yard, over the coastal road and the back lane at level crossings.
## L1 the rails lie along z -10, their top 0.2 m above the ground beside them, from the rim's toe to
##    the buffer stop; the cut through the rim is open (a ray down in it finds the flats' level, one
##    beside it the rim's slope); the portal's headwall stops a ray above its opening, and the
##    opening itself is clear.
## L2 warned, a crossing's lamps flash one side at a time, swapping, its bell rings, its arms start
##    down after 3 s and are down by 11.5 s; the warning off, they are up within 6.5 s, the lamps
##    dark, the bell still.
## L3 the van driven through a lowered arm breaks it; `restore` makes it whole and up.
## L4 no tree stands in the cut, and the rim's trees are as many as before the line.

const LINE_Z := -10.0
const TREES_BEFORE := 28

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _line: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-port-line-%d.cfg" % OS.get_process_id())
	root.add_child(_app)
	await process_frame
	_app.call("_resume")
	await _frames(3)
	var flats: Node = (_app.get("world") as Node).get("harbour_flats")
	print("the rim's trees: %d" % _tree_count(Rect2()))
	_line = flats.get("port_line") as Node3D if "port_line" in flats else null
	if _line == null:
		for label in ["L1", "L2", "L3", "L4"]:
			_check(false, "%s: there is no port line on the flats" % label)
		_finish()
		return
	_rails()
	await _warning()
	await _broken_arm()
	var in_cut := _tree_count(Rect2(701.0, -15.0, 18.0, 10.0))
	var all_trees := _tree_count(Rect2())
	_check(in_cut == 0 and (TREES_BEFORE < 0 or all_trees == TREES_BEFORE), ("L4: no tree in "
		+ "the cut (%d), the rim's trees as many as before (%d, before %d)") % [in_cut, all_trees,
		TREES_BEFORE])
	_finish()


func _rails() -> void:
	var worst := 0.0
	for x in range(720, 1250, 20):
		var top: Vector3 = _line.call("point_at", float(_line.call("along_of", float(x))))
		var beside := _ground(Vector3(float(x), 0.0, LINE_Z + 3.2))
		worst = maxf(worst, absf(top.y - beside - 0.2))
		if absf(top.z - LINE_Z) > 0.01 or absf(top.x - x) > 0.01:
			worst = INF
	var span := _rail_span()
	var cut_floor := _ground(Vector3(710.0, 0.0, LINE_Z))
	var beside_cut := _ground(Vector3(710.0, 0.0, LINE_Z - 10.0))
	var above := _hits(Vector3(716.0, 6.6, LINE_Z), Vector3(694.0, 6.6, LINE_Z))
	var opening := _hits(Vector3(716.0, 2.5, LINE_Z), Vector3(690.0, 2.5, LINE_Z))
	_check(worst <= 0.05 and span.x <= 718.0 and span.y >= 1250.0 and cut_floor < 0.18
		and beside_cut > 1.0 and above and not opening, ("L1: rail top 0.2 m over the ground "
		+ "(worst off %.3f), rails from x %.0f to %.0f, the cut's floor at %.2f, the rim beside it "
		+ "at %.2f, the headwall above the opening (%s), the opening clear (%s)") % [worst, span.x,
		span.y, cut_floor, beside_cut, above, not opening])


func _warning() -> void:
	_line.call("set_warning", 0, true)
	var masks := {}
	var swaps := 0
	var last := -1
	var both_or_none := false
	var started_early := false
	var time := 0.0
	while time < 11.5:
		var mask := int(_line.call("lamps_lit", 0))
		masks[mask] = true
		if mask == 0 or mask == 3:
			both_or_none = true
		if last >= 0 and mask != last:
			swaps += 1
		last = mask
		if time < 2.5 and not bool(_line.call("gates_up", 0)):
			started_early = true
		await physics_frame
		time += 1.0 / 60.0
	var down := bool(_line.call("gates_down", 0))
	var ringing := bool(_line.call("bell_playing", 0))
	_line.call("set_warning", 0, false)
	var up_in := INF
	time = 0.0
	while time < 7.0:
		if bool(_line.call("gates_up", 0)) and up_in == INF:
			up_in = time
		await physics_frame
		time += 1.0 / 60.0
	var dark := int(_line.call("lamps_lit", 0)) == 0
	var quiet := not bool(_line.call("bell_playing", 0))
	_check(not both_or_none and swaps >= 9 and ringing and not started_early and down
		and up_in <= 6.5 and dark and quiet, ("L2: one side lit at a time (%s), %d swaps in 11.5 s, "
		+ "the bell rang (%s), the arms up for 2.5 s (%s) and down by 11.5 s (%s), up %.1f s after, "
		+ "the lamps dark (%s), the bell still (%s)") % [not both_or_none, swaps, ringing,
		not started_early, down, up_in, dark, quiet])


func _broken_arm() -> void:
	var van := _app.get_node("FreightVan") as CharacterBody3D
	var start := Vector3(787.5, 0.0, LINE_Z + 16.0)
	start.y = _ground(start) + 0.1
	van.call("recover", Transform3D(Basis.IDENTITY, start))
	_line.call("set_warning", 1, true)
	await _frames(60 * 12)
	var ticks := 0
	while ticks < 60 * 12 and van.global_position.z > LINE_Z - 8.0:
		Input.action_press("accelerate", 0.5)
		await physics_frame
		ticks += 1
	Input.action_release("accelerate")
	var crossed := van.global_position.z <= LINE_Z - 8.0
	var broken := int(_line.call("arms_broken", 1))
	_line.call("restore")
	await _frames(2)
	var whole := int(_line.call("arms_broken", 1)) == 0 and bool(_line.call("gates_up", 1)) \
		and not bool(_line.call("warning", 1))
	_check(crossed and broken >= 1 and whole, ("L3: driven through the lowered arm (crossed %s, "
		+ "the van at %s, %.1f m/s, occupied %s) broke %d arm(s); restore made them whole and up "
		+ "(%s)") % [crossed, van.global_position, float(van.get("speed")), van.get("occupied"),
		broken, whole])


func _rail_span() -> Vector2:
	var span := Vector2(INF, -INF)
	for found in _line.find_children("Rail*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		var box := mesh.global_transform * mesh.get_aabb()
		if absf(box.get_center().z - LINE_Z) < 1.0:
			span.x = minf(span.x, box.position.x)
			span.y = maxf(span.y, box.end.x)
	return span


func _tree_count(inside: Rect2) -> int:
	var count := 0
	for found in root.find_children("BluffTrees*", "MultiMeshInstance3D", true, false):
		var trees := found as MultiMeshInstance3D
		for index in range(trees.multimesh.instance_count):
			var at := (trees.global_transform * trees.multimesh.get_instance_transform(index)).origin
			if inside.size == Vector2.ZERO or inside.has_point(Vector2(at.x, at.z)):
				count += 1
	return count


func _ground(at: Vector3) -> float:
	var van := _app.get_node("FreightVan") as CollisionObject3D
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 30.0,
		at + Vector3.DOWN * 30.0, 1, [van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else NAN


func _hits(from: Vector3, to: Vector3) -> bool:
	var van := _app.get_node("FreightVan") as CollisionObject3D
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [van.get_rid()])
	return not _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The port line's checks finish within 240 s")
	_finish()


func _finish() -> void:
	Input.action_release("accelerate")
	print("PORT LINE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
