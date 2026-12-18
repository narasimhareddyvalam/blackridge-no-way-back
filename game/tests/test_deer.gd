extends SceneTree
## Rework Plan E, Part 7 (docs/superpowers/plans/2026-12-17-rework-e7-the-deer.md; spec §6.1,
## Mission 1's step 3: "a deer steps into the lights and bounds away. A near miss that sets up the
## hit"): the deer on the hill road, driven up to as the hit's tests drive.
## K1 the model: its clips (Walk, Sprint, SprintStart, Idle, Graze; named for what she does, the
##    author's naming rule of 2026-12-17),
##    her chest 0.70-0.85 m up and her ears 1.0-1.2 m (a white-tailed doe, 0.9 m at the withers),
##    facing +Z.
## K2 in stage 0 she grazes on the right verge at the road's index 54; at about 13 m/s she steps
##    into the van's lane while it is 15-60 m off, freezes, bounds left across the road 8 m or more
##    into the trees and is gone, no longer processing; sprinting she covers 9.5-13.5 m/s; in every
##    frame she is drawn (root motion on, as in play) she stands upright on the ground: her chest
##    0.6-0.9 m above the ground beneath her, her head 0.3 m or more ahead of her along her way,
##    her lowest bone within 0.15 m of the ground (the final review's finding C1).
## K3 her body and the van's (grown by 0.5 m) never meet; she was in its lane with it 40 m or
##    nearer, and clear of the lane before it was 6 m from her.
## K4 the same at the van's top speed (19 m/s): never meeting.
## K5 with the van stopped 30 m short she still steps out, freezes no longer than 1.5 s, bounds away
##    and is gone.
## K6 once per load: brought back by R she isn't there; none in stage 1 or after a Continue from it.

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const MODEL := "res://features/characters/deer/deer.glb"
const DEER_AT := 54
const LANE := 1.0
const VAN_HALF := 1.1
const DEER_HALF := 0.9
const BODY := AABB(Vector3(-1.1, 0.15, -2.65), Vector3(2.2, 2.3, 5.8))

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _route: Node
var _road: RefCounted


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-deer-%d-%d.cfg" % [OS.get_process_id(),
		Time.get_ticks_usec()])
	await _check_model()
	var steady: Dictionary = await _drive(13.0)
	_check(steady["placed"] and steady["stepped"] and steady["gone"] and steady["left"] <= -8.0
		and steady["sprint"] >= 9.5 and steady["sprint"] <= 13.5 and steady["upright"].is_empty()
		and steady["rested"], ("K2: placed on the right verge (%s); stepped into the lane with the "
		+ "van %.1f m off (%s); gone (%s, resting: %s) %.1f m left of the road's middle; "
		+ "sprinting %.1f m/s; out of true: %s") % [steady["placed"], steady["stepped_at"],
		steady["stepped"], steady["gone"], steady["rested"], steady["left"], steady["sprint"],
		steady["upright"]])
	_check(steady["met"] < 0.0 and steady["lane_near"] <= 40.0 and steady["clear"],
		("K3: never meeting the van (closest %.2f m outside its grown body); in its lane with it "
		+ "%.1f m off; clear of the lane before it was 6 m from her (%s)") % [-steady["met"],
		steady["lane_near"], steady["clear"]])
	await _close()
	var fast: Dictionary = await _drive(19.0)
	_check(fast["placed"] and fast["met"] < 0.0 and fast["gone"], ("K4: at 19 m/s she never meets "
		+ "the van (closest %.2f m outside its grown body) and is gone (%s)") % [-fast["met"],
		fast["gone"]])
	await _close()
	await _check_stopped()
	await _check_once()
	_finish()


func _check_model() -> void:
	var clips: Array[String] = []
	var chest := 0.0
	var ears := 0.0
	var facing := 0.0
	if ResourceLoader.exists(MODEL):
		var deer := (load(MODEL) as PackedScene).instantiate() as Node3D
		root.add_child(deer)
		await process_frame
		var player := deer.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var skeleton := deer.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for name in ["Walk", "Sprint", "SprintStart", "Idle", "Graze"]:
			if player.has_animation(name):
				clips.append(name)
		player.play("Idle")
		await process_frame
		await process_frame
		chest = _bone(skeleton, "RigChest_013").y
		facing = _bone(skeleton, "RigHead_00").z
		for bone in range(skeleton.get_bone_count()):
			var pose := skeleton.get_bone_global_pose(bone)
			ears = maxf(ears, (skeleton.global_transform * pose).origin.y)
		deer.free()
	_check(clips.size() == 5 and chest >= 0.70 and chest <= 0.85 and ears >= 1.0 and ears <= 1.2
		and facing > 0.3, ("K1: the doe's clips %s; her chest %.2f m up, her ears %.2f m; her head "
		+ "%.2f m ahead (+Z)") % [clips, chest, ears, facing])


func _bone(skeleton: Skeleton3D, name: String) -> Vector3:
	var pose := skeleton.get_bone_global_pose(skeleton.find_bone(name))
	return (skeleton.global_transform * pose).origin


func _open() -> void:
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	for frame in range(5):
		await physics_frame


func _close() -> void:
	_app.queue_free()
	await process_frame
	await process_frame


func _place(index: int) -> void:
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", index))
	_van.call("recover", Transform3D(basis, points[index] + basis.x * LANE + Vector3.UP * 0.1))


## The road's frame where the deer stands: its middle, its right, its way.
func _frame() -> Array:
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", DEER_AT))
	return [points[DEER_AT], basis.x, -basis.z]


func _drive(speed: float) -> Dictionary:
	await _open()
	var deer: Node3D = _route.get("deer")
	var frame := _frame()
	var seen := {"placed": false, "stepped": false, "stepped_at": INF, "gone": false,
		"left": INF, "sprint": 0.0, "upright": "", "rested": false, "met": -INF, "lane_near": INF,
		"clear": false}
	if deer == null:
		return seen
	var skeleton := deer.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var body := {}
	skeleton.skeleton_updated.connect(func() -> void:
		var lowest := INF
		for bone in range(skeleton.get_bone_count()):
			lowest = minf(lowest, (skeleton.global_transform * skeleton.get_bone_global_pose(bone))
				.origin.y)
		body["chest"] = _bone(skeleton, "RigChest_013")
		body["head"] = _bone(skeleton, "RigHead_00")
		body["lowest"] = lowest)
	var lateral: float = (deer.global_position - frame[0]).dot(frame[1])
	seen["placed"] = lateral > 2.0 and lateral < 4.5 \
		and absf((deer.global_position - frame[0]).dot(frame[2])) < 3.0
	_place(DEER_AT - 40)
	var keeper := LaneKeeper.new(_road, DEER_AT - 40)
	var sprint_from := Vector3.INF
	var sprint_frames := 0
	var waited := 0
	var checked_clear := false
	while waited < 900 and String(deer.get("phase")) != "gone":
		_van.set("speed", speed)
		keeper.steer(_van, LANE)
		await physics_frame
		waited += 1
		var phase := String(deer.get("phase"))
		var front: Vector3 = _van.global_position - _van.global_basis.z * 2.65
		var ahead: float = (deer.global_position - front).dot(-_van.global_basis.z)
		var across: float = (deer.global_position - frame[0]).dot(frame[1])
		var in_lane := absf(across - LANE) < VAN_HALF + DEER_HALF
		if phase in ["stepping", "frozen"] and not seen["stepped"]:
			seen["stepped"] = ahead >= 15.0 and ahead <= 60.0
			seen["stepped_at"] = ahead
		if in_lane and ahead > 0.0:
			seen["lane_near"] = minf(seen["lane_near"], ahead)
		if not checked_clear and ahead <= 6.0:
			checked_clear = true
			seen["clear"] = across < LANE - VAN_HALF - DEER_HALF
		seen["met"] = maxf(seen["met"], _inside(deer.global_position, 0.5 + DEER_HALF))
		if deer.visible and seen["upright"].is_empty() and not body.is_empty():
			var floor := _ground(deer.global_position)
			var chest: float = (body["chest"] as Vector3).y - floor
			var head: float = ((body["head"] as Vector3) - deer.global_position).dot(
				deer.global_basis.z)
			var low: float = absf(float(body["lowest"]) - floor)
			if chest < 0.6 or chest > 0.9 or head < 0.3 or low > 0.15:
				seen["upright"] = "%s: chest %.2f m up, head %.2f m ahead, lowest bone %.2f m off" \
					% [phase, chest, head, low]
		seen["left"] = minf(seen["left"], across)
		if phase == "bounding":
			sprint_frames += 1
			if sprint_frames == 25:
				sprint_from = deer.global_position
			elif sprint_frames == 43:
				var run := deer.global_position - sprint_from
				seen["sprint"] = Vector2(run.x, run.z).length() / (18.0 / 60.0)
	keeper.release()
	seen["gone"] = String(deer.get("phase")) == "gone" and not deer.visible
	seen["rested"] = not deer.is_physics_processing()
	return seen


## How far `at` is inside the van's body grown by `grown` (negative: outside by that much).
func _inside(at: Vector3, grown: float) -> float:
	var local := _van.to_local(at)
	var box := BODY.grow(grown)
	var outside := Vector3(maxf(maxf(box.position.x - local.x, local.x - box.end.x), 0.0),
		maxf(maxf(box.position.y - local.y, local.y - box.end.y), 0.0),
		maxf(maxf(box.position.z - local.z, local.z - box.end.z), 0.0))
	if outside.length() > 0.0:
		return -outside.length()
	return minf(minf(minf(local.x - box.position.x, box.end.x - local.x),
		minf(local.y - box.position.y, box.end.y - local.y)),
		minf(local.z - box.position.z, box.end.z - local.z))


func _ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 2.0, at + Vector3.DOWN * 4.0,
		1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit["position"] as Vector3).y if not hit.is_empty() else at.y


func _check_stopped() -> void:
	await _open()
	var deer: Node3D = _route.get("deer")
	if deer == null:
		_check(false, "K5: with the van stopped 30 m short there is no deer")
		await _close()
		return
	_place(DEER_AT - 15)
	var stepped := false
	var froze := 0
	var waited := 0
	while waited < 900 and String(deer.get("phase")) != "gone":
		_van.set("speed", 0.0)
		await physics_frame
		waited += 1
		var phase := String(deer.get("phase"))
		stepped = stepped or phase == "stepping"
		froze += 1 if phase == "frozen" else 0
	_check(stepped and froze <= 90 and String(deer.get("phase")) == "gone", ("K5: with the van "
		+ "stopped 30 m short she steps out (%s), freezes %.2f s and is gone (%s)") % [stepped,
		froze / 60.0, deer.get("phase")])
	await _close()


func _check_once() -> void:
	var first: Dictionary = await _drive(13.0)
	_route.call("recover")
	for frame in range(10):
		await physics_frame
	var deer: Node3D = _route.get("deer")
	var back := deer == null or not deer.visible or String(deer.get("phase")) == "gone"
	_route.set("stage", 1)
	_route.call("_save_checkpoint", false)
	_route.call("reload")
	for frame in range(10):
		await physics_frame
	var later: Node3D = _route.get("deer")
	var none_later := later == null or not is_instance_valid(later)
	_check(first["gone"] and back and none_later, ("K6: after she has gone, R brings back no deer "
		+ "(%s); none after a Continue from stage 1 (%s)") % [back, none_later])
	await _close()


func _timeout() -> void:
	_check(false, "The deer's checks finish within 500 s")
	_finish()


func _finish() -> void:
	print("DEER RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
