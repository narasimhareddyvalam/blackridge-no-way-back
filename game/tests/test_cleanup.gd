extends SceneTree
## Rework Plan D, Part 1, task 3 (C78; spec §6.1, §7.3; C72): meanwhile at the crossing. Mission 1
## ended after the hit (Ethan seated by the app's own _enter_van, the hit as the hit's own tests
## drive it, the descent and bay 2 placed):
## C1 after the black, the cutscene plays the spec's seven shots in order (far, boots,
##    through_glass, doors, camera, phone, rise), the dark van and two men at the crossing by the
##    man on the road; "BR zero four eight." is said; the shelter camera's light, on at first, is
##    out by its end; the man on the road is gone after.
## C2 then the title screen.
## C3 skipped, the title screen follows, the staging is freed, and the man on the road is gone.
## C4 Continue into Mission 2 doesn't play it again; the shelter's camera stands there, lit.
## C5 and Mission 2 starts without an engine error: the title came on a physics frame, so the pause
##    left no body waiting in the physics server's query list for its first step after Continue.
## (Plan D part 1's final review:)
## C6 "BR zero four eight." is readable: the film's letterbox bars, drawn over what lies on their
##    canvas layer or below, don't cover its words.
## C7 the dark van leaves forwards, the way it faces, never faster than 20 m/s.
## C8 the staging stands on the road: the stopped van's tyres within 0.06 m of it; the men set on
##    the ground (each one's place within 0.05 m of it, as the armed guards stand on theirs) and
##    standing (hips 1 m or more above his place, no seated pose) whenever they're seen; the tarp
##    over every part of the man on the road while it's down; no man within 1.5 m of the camera in
##    "doors"; and no man jumping into view (appearing, or moving 0.5 m in a frame) outside a
##    cut's dip.
## (Made clear, 2026-12-20, the author: "make it clear visible like a night vision camera":)
## C9 in play, the director's camera films the through-glass shot through the shelter camera's
##    night view (adjustment on, saturation about 0) under that camera's footage frame (its name,
##    REC and a clock), every other shot through its own film night (no adjustment), and nothing is
##    left on the camera once the scene is over.

const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const Cleanup = preload("res://features/missions/night_freight/crossing_cleanup.gd")
const OncomingVan = preload("res://features/vehicles/oncoming_van/oncoming_van.gd")
const SEVEN: Array[String] = ["far", "boots", "through_glass", "doors", "camera", "phone", "rise"]

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _route: Node
var _road: RefCounted
var _hud: CanvasLayer
var _cutscene: Node
var _crossing: Node3D
var _scratch: String
var _catcher := Catcher.new()
var _covered := false
var _backwards := false
var _top_speed := 0.0
var _last_van := Vector3.INF
var _worst_tyre := 0.0
var _feet_off := ""
var _tarp_short := ""
var _doorway := INF
var _pops := ""
var _was := {}
var _night_faults: Array[String] = []
var _nights_seen := 0
var _left_bare := false


class Catcher extends Logger:
	var caught: Array[String] = []
	var watching := false
	var _lock := Mutex.new()

	func watch(on: bool) -> void:
		_lock.lock()
		watching = on
		_lock.unlock()

	func _log_error(function: String, file: String, line: int, code: String, _rationale: String,
			_notify: bool, _type: int, _traces: Array[ScriptBacktrace]) -> void:
		_lock.lock()
		if watching:
			caught.append("%s (%s:%d, %s)" % [code, file, line, function])
		_lock.unlock()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	OS.add_logger(_catcher)
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-cleanup-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _open()
	await _hit_and_park()
	var lit_first := _camera_lit()
	await _until(func() -> bool: return _shot_name() == "far", 40.0)
	var shots: Array[String] = []
	var said := false
	var staged := false
	var out_in_scene := false
	var time := 0.0
	while time < 80.0 and bool(_cutscene.get("playing")):
		var name := _shot_name()
		if shots.is_empty() or shots[-1] != name:
			shots.append(name)
		said = said or String(_hud.call("subtitle")).contains("BR zero four eight")
		out_in_scene = out_in_scene or (name == "rise" and not _camera_lit())
		var cleanup := _app.get_node_or_null("CrossingCleanup")
		if cleanup != null and cleanup.get("van") != null:
			var near := (cleanup.get("van") as Node3D).global_position.distance_to(
				_crossing.get("centre")) < 40.0
			staged = staged or (near and (cleanup.get("men") as Array).size() == 2)
			_measure(cleanup, name)
		_watch_night(name)
		await physics_frame
		time += 1.0 / 60.0
	var body := _route.get("pedestrian") as Node3D
	var gone := body == null or not body.is_visible_in_tree()
	_check(shots == SEVEN and said and staged and lit_first and out_in_scene and gone, ("C1: the "
		+ "shots %s, the van and two men by the man on the road (%s), \"BR zero four eight.\" "
		+ "(%s), the camera's light on (%s) then out (%s), the man gone after (%s)") % [shots,
		staged, said, lit_first, out_in_scene, gone])
	await _until(func() -> bool: return bool(_app.get("_on_title")), 20.0)
	_left_bare = (_cutscene.get("camera") as Camera3D).environment == null
	_check(bool(_app.get("_on_title")), "C2: then the title screen")
	await _open()
	await _hit_and_park()
	await _until(func() -> bool: return _shot_name() == "far", 40.0)
	await _frames(90)
	await _press("interact")
	await _until(func() -> bool: return bool(_app.get("_on_title")), 20.0)
	await _frames(5)
	var body_now := _route.get("pedestrian") as Node3D
	_check(bool(_app.get("_on_title")) and _app.get_node_or_null("CrossingCleanup") == null
		and (body_now == null or not body_now.is_visible_in_tree()), ("C3: skipped, the title "
		+ "screen (%s), the staging freed (%s), the man on the road gone") % [
		_app.get("_on_title"), _app.get_node_or_null("CrossingCleanup") == null])
	_catcher.watch(true)
	_app.call("_begin")
	var replayed := false
	time = 0.0
	while time < 20.0:
		replayed = replayed or SEVEN.has(_shot_name())
		await physics_frame
		time += 1.0 / 60.0
	_catcher.watch(false)
	_check(not replayed and _camera_lit(), ("C4: Continue into Mission 2 doesn't play it again "
		+ "(%s); the shelter's camera is lit (%s)") % [not replayed, _camera_lit()])
	_check(_catcher.caught.is_empty(), "C5: Mission 2 starts without an engine error (%d: %s)" % [
		_catcher.caught.size(), _catcher.caught.slice(0, 2)])
	_check(not _covered, "C6: \"BR zero four eight.\" is readable: no letterbox bar on its words")
	_check(not _backwards and _top_speed > 1.0 and _top_speed <= 20.0, ("C7: the dark van leaves "
		+ "forwards (backwards %s), at most %.1f m/s") % [_backwards, _top_speed])
	_check(_worst_tyre <= 0.06 and _feet_off.is_empty() and _tarp_short.is_empty()
		and _doorway >= 1.5 and _pops.is_empty(), ("C8: the stopped van's tyres within %.2f m of "
		+ "the road; a man off the ground or not standing: %s; the tarp short: %s; the nearest "
		+ "man to the doors "
		+ "shot's camera %.2f m; a man jumping into view: %s") % [_worst_tyre, _or_none(_feet_off),
		_or_none(_tarp_short), _doorway, _or_none(_pops)])
	_check(_nights_seen > 0 and _night_faults.is_empty() and _left_bare, ("C9: in play the "
		+ "through-glass shot through the shelter camera's night view under its footage frame, "
		+ "the others through their film nights (%d frames watched, faults: %s); none left on "
		+ "the camera after (%s)") % [_nights_seen, _night_faults.slice(0, 3), _left_bare])
	_finish()


func _or_none(found: String) -> String:
	return found if not found.is_empty() else "none"


## One frame of the played-through cleanup, measured for C6-C8.
func _measure(cleanup: Node, shot: String) -> void:
	var clock := float(cleanup.get("_clock"))
	var dark := cleanup.get("van") as Node3D
	if String(_hud.call("subtitle")).contains("BR zero four eight"):
		_covered = _covered or _subtitle_covered()
	if clock >= Cleanup.LEAVES_AT:
		if _last_van != Vector3.INF:
			var step := dark.global_position - _last_van
			_backwards = _backwards or step.dot(-dark.global_basis.z) < -0.001
			_top_speed = maxf(_top_speed, step.length() * 60.0)
		_last_van = dark.global_position
	elif clock >= Cleanup.STOPS_AT + 0.2:
		for wheel: Node3D in dark.get("_wheels"):
			var bottom := wheel.global_position + Vector3.DOWN * OncomingVan.TYRE_RADIUS
			_worst_tyre = maxf(_worst_tyre, absf(bottom.y - _ground(bottom, dark)))
	var camera := _cutscene.get("camera") as Camera3D
	var dip := float((_cutscene.get("film") as Node).call("dip"))
	for man: Node3D in cleanup.get("men"):
		var seen := man.is_visible_in_tree()
		if seen:
			var above := man.global_position.y - _ground(man.global_position, dark)
			var hips := _hips_height(man)
			if (absf(above) > 0.05 or hips < 1.0) and _feet_off.is_empty():
				_feet_off = "%s %.2f m off the ground, hips %.2f m up, at %.1f s" % [man.name,
					above, hips, clock]
			if shot == "doors":
				_doorway = minf(_doorway, man.global_position.distance_to(camera.global_position))
		var before: Array = _was.get(man, [false, man.global_position])
		var jumped := seen and (not bool(before[0])
			or man.global_position.distance_to(before[1]) > 0.5)
		if jumped and dip < 0.9 and _in_view(camera, man) and _pops.is_empty():
			_pops = "%s at %.1f s in %s" % [man.name, clock, shot]
		_was[man] = [seen, man.global_position]
	var tarp := cleanup.get("tarp") as MeshInstance3D
	var body := cleanup.get("body") as Node3D
	if tarp.visible and _tarp_short.is_empty() and is_instance_valid(body):
		var size := (tarp.mesh as BoxMesh).size
		for bone: Node3D in (body.get("bones") as Dictionary).values():
			var local := tarp.global_transform.affine_inverse() * bone.global_position
			if absf(local.x) > size.x / 2.0 or absf(local.z) > size.z / 2.0 or local.y > 0.02:
				_tarp_short = "%s at (%.2f, %.2f, %.2f) of a %s sheet" % [bone.name, local.x,
					local.y, local.z, size]
				break


## One frame of the played-through cleanup, for C9 (frames at a cut's darkest skipped: a shot's
## night comes on with its first tick, under the dip).
func _watch_night(shot: String) -> void:
	var film := _cutscene.get("film") as Node
	if not SEVEN.has(shot) or float(film.call("dip")) > 0.9:
		return
	_nights_seen += 1
	var seen := (_cutscene.get("camera") as Camera3D).environment
	var texts: Array = film.call("cctv_texts")
	if shot == "through_glass":
		var vision := seen != null and seen.adjustment_enabled \
			and seen.adjustment_saturation <= 0.05
		if not vision or texts.size() != 3 or texts[0] != Mission.SHELTER_CAMERA \
				or not String(texts[2]).contains(":"):
			_night_faults.append("through_glass: vision %s, footage %s" % [vision, texts])
	elif seen == null or seen.adjustment_enabled or not texts.is_empty():
		_night_faults.append("%s: night %s, footage %s" % [shot, seen != null, texts])


func _subtitle_covered() -> bool:
	var words := _hud.get("_words") as Control
	var film := _cutscene.get("film") as CanvasLayer
	var holder := words.get_canvas_layer_node()
	if not film.visible or (holder != null and holder.layer > film.layer):
		return false
	for bar: ColorRect in film.get("_bars"):
		if bar.is_visible_in_tree() and bar.get_global_rect().intersects(words.get_global_rect()):
			return true
	return false


## How high his hips are above his place: about 1.2 m standing or walking, 0.65 m in the model's
## seated Sit.
func _hips_height(man: Node3D) -> float:
	var skeleton := man.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var index := skeleton.find_bone("mixamorig_Hips")
	var at := skeleton.global_transform * skeleton.get_bone_global_pose(index).origin
	return at.y - man.global_position.y


func _in_view(camera: Camera3D, man: Node3D) -> bool:
	var chest := man.global_position + Vector3.UP * 1.2
	if not camera.is_position_in_frustum(chest):
		return false
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, chest)
	return _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _ground(at: Vector3, dark: Node3D) -> float:
	var skip: Array[RID] = [dark.get_rid()]
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 2.0,
		at + Vector3.DOWN * 4.0, 1, skip)
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _open() -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	_road = _app.get_node("IndustrialLoop").get("road")
	_crossing = _app.get_node("IndustrialLoop").get("crossing") as Node3D
	await process_frame
	_app.call("_resume")
	await physics_frame
	_hud = _app.get("hud")
	_cutscene = _app.get("cutscene")
	_app.call("_enter_van")
	await _frames(5)


func _hit_and_park() -> void:
	_route.set("stage", Mission.ENCOUNTER_STAGE)
	_route.call("_spawn_pedestrian")
	var pedestrian: Node3D = _route.get("pedestrian")
	var start := int(_crossing.get("index")) - RUN_IN
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", start))
	_van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var keeper := LaneKeeper.new(_road, start)
	var waited := 0.0
	while not bool(pedestrian.get("hit")) and waited < 12.0:
		_van.set("speed", KMH / 3.6)
		keeper.steer(_van, LANE)
		await physics_frame
		waited += 1.0 / 60.0
	keeper.release()
	await _until(func() -> bool: return bool(_route.get("fleeing")), 30.0)
	var targets: Array = Mission.TARGETS
	var headings: Array = Mission.HEADINGS
	_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[3])),
		(targets[3] as Vector3) + Vector3.UP * 0.1))
	await _until(func() -> bool: return int(_route.get("stage")) == 4, 5.0)
	_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[4])),
		(targets[4] as Vector3) + Vector3.UP * 0.1))
	Input.action_press("handbrake")
	await _until(func() -> bool: return bool(_route.get("complete")), 10.0)
	Input.action_release("handbrake")


func _camera_lit() -> bool:
	return _crossing.has_method("camera_lit") and bool(_crossing.call("camera_lit"))


func _shot_name() -> String:
	if not bool(_cutscene.get("playing")):
		return ""
	var shots: Array = _cutscene.get("_shots")
	var index := int(_cutscene.get("shot"))
	return String((shots[index] as Dictionary).get("name", "")) if index >= 0 \
		and index < shots.size() else ""


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The cleanup's checks finish within 500 s")
	_finish()


func _finish() -> void:
	OS.remove_logger(_catcher)
	Input.action_release("handbrake")
	print("CLEANUP RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
