extends SceneTree
## Rework Plan E, Part 6 (docs/superpowers/plans/2026-12-17-rework-e6-hit-replay.md; the design
## docs/superpowers/specs/2026-12-17-hit-replay-design.md, the author's "go with A, the replay"):
## Mission 1's hit replayed by the bus shelter's camera, the hit driven as test_hit_cut drives it.
## R1 the hit leaves a tape: from the man's appearing, its impact marked, to the van's stop.
## R2 shown 1 s before the impact, the man's hips show where they were then (3 cm); at the impact the
##    van stands where it stood (1 cm); at the span's start the van is 15 m or more back up the road.
## R3 while shown, the live ragdoll's bodies don't move and the van drives nowhere by itself.
## R4 after stop() the van is where it stopped (1 mm) and the man's bodies where they were (1 cm);
##    once released the van drives again (W).

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _route: Node
var _man: Node3D
var _skeleton: Skeleton3D
var _hips_bone := -1
var _hips_seen := Vector3.INF
var _rested := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-hit-replay-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await physics_frame
	_route.connect("came_to_rest", func() -> void: _rested = true)
	_route.set("stage", Mission.ENCOUNTER_STAGE)
	_route.call("_spawn_pedestrian")
	_man = _route.get("pedestrian")
	await process_frame
	_skeleton = _man.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for bone in range(_skeleton.get_bone_count()):
		if _skeleton.get_bone_name(bone).ends_with("Hips"):
			_hips_bone = bone
	_skeleton.skeleton_updated.connect(_read_hips)
	var crossing: Node3D = _route.get("crossing")
	var start := int(crossing.get("index")) - RUN_IN
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", start))
	_van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var keeper := LaneKeeper.new(road, start)
	var hips_history: Array[Vector3] = []
	var waited := 0
	while not bool(_man.get("hit")) and waited < 720:
		hips_history.append(_hips_seen)
		_van.set("speed", KMH / 3.6)
		keeper.steer(_van, LANE)
		await physics_frame
		waited += 1
	keeper.release()
	var van_at_impact := _van.global_transform
	var hips_before := hips_history[hips_history.size() - 61] if hips_history.size() > 61 \
		else Vector3.INF
	var impact_frames := 0
	while not _rested and impact_frames < 900:
		await physics_frame
		impact_frames += 1
	var replay: Node = _route.get("replay")
	_check_tape(replay, impact_frames / 60.0)
	if replay == null or not bool(replay.call("has_tape")):
		_finish()
		return
	await _check_shown(replay, van_at_impact, hips_before)
	_finish()


func _read_hips() -> void:
	if _hips_bone >= 0:
		_hips_seen = (_skeleton.global_transform * _skeleton.get_bone_global_pose(_hips_bone)).origin


func _check_tape(replay: Node, to_rest: float) -> void:
	var taped := replay != null and bool(replay.call("has_tape"))
	var span: float = replay.call("span") if taped else 0.0
	var impact: float = replay.call("impact_at") if taped else 0.0
	_check(taped and _rested and impact >= 2.0 and span - impact >= to_rest - 0.1,
		("R1: the hit leaves a tape (%s): the impact %.2f s in, %.2f s of it after the impact for "
		+ "the %.2f s the van took to stop") % [taped, impact, span - impact, to_rest])


func _check_shown(replay: Node, van_at_impact: Transform3D, hips_before: Vector3) -> void:
	var impact: float = replay.call("impact_at")
	var rest := _van.global_transform
	replay.call("show_at", impact - 1.0)
	var bodies := _bodies()
	await process_frame
	await process_frame
	var hips_shown := _hips_seen
	replay.call("show_at", impact)
	await physics_frame
	var van_shown := _van.global_position
	replay.call("show_at", 0.0)
	await physics_frame
	var van_back := _van.global_position.distance_to(van_at_impact.origin)
	_check(hips_shown.distance_to(hips_before) <= 0.03
		and van_shown.distance_to(van_at_impact.origin) <= 0.01 and van_back >= 15.0,
		("R2: shown 1 s before the impact his hips are %.3f m from where they were; at the impact "
		+ "the van %.3f m from where it stood; at the start the van %.1f m back up the road") % [
		hips_shown.distance_to(hips_before), van_shown.distance_to(van_at_impact.origin),
		van_back])
	var held := _van.global_transform
	for frame in range(30):
		await physics_frame
	var moved := 0.0
	var now := _bodies()
	for index in range(bodies.size()):
		moved = maxf(moved, bodies[index].distance_to(now[index]))
	var drifted := _van.global_position.distance_to(held.origin)
	_check(moved <= 0.001 and drifted <= 0.0001 and bool(_van.get("replaying")), ("R3: while "
		+ "shown his ragdoll's bodies move %.4f m and the van %.5f m by itself (replaying: %s)")
		% [moved, drifted, _van.get("replaying")])
	replay.call("stop")
	await physics_frame
	var back := _van.global_position.distance_to(rest.origin)
	var after := _bodies()
	var shifted := 0.0
	for index in range(bodies.size()):
		shifted = maxf(shifted, bodies[index].distance_to(after[index]))
	var waited := 0
	while not bool(_route.get("fleeing")) and waited < 1200:
		await physics_frame
		waited += 1
	Input.action_press("accelerate")
	for frame in range(60):
		await physics_frame
	Input.action_release("accelerate")
	var speed := float(_van.get("speed"))
	_check(back <= 0.001 and shifted <= 0.01 and not bool(_van.get("replaying")) and speed > 2.0,
		("R4: after the replay the van is %.4f m from where it stopped, his bodies %.4f m from "
		+ "where they lay; released, W takes the van to %.1f m/s") % [back, shifted, speed])


func _bodies() -> Array[Vector3]:
	var found: Array[Vector3] = []
	var bones: Dictionary = _man.get("bones")
	for name: String in bones:
		found.append((bones[name] as Node3D).global_position)
	return found


func _timeout() -> void:
	_check(false, "The hit replay's checks finish within 300 s")
	_finish()


func _finish() -> void:
	Input.action_release("accelerate")
	print("HIT REPLAY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
