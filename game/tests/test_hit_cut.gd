extends SceneTree
## Rework Plan B, Part 1, task 1 (design §6.1, C76; docs/superpowers/plans/
## 2026-12-16-rework-b1-missions-one-two.md): Mission 1's hit, seen clearly in either view. In
## third person, the moment the van strikes the man the view cuts to Ethan's own, through the
## windshield (the cockpit camera), and after the shock's shot (C67) the camera behind the van comes
## back; in first person the cockpit is the view throughout, as before.

const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _route: Node
var _road: RefCounted
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-hit-cut-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var third: Dictionary = await _hit("third")
	_check(third["at_hit"] == "cockpit", "H1: in third person, at the hit the view is Ethan's own "
		+ "through the windshield (%s)" % third["at_hit"])
	_check(third["after"] == "chase", "H2: after the shock's shot the camera behind the van comes "
		+ "back (%s)" % third["after"])
	var first: Dictionary = await _hit("first")
	_check(first["at_hit"] == "cockpit" and first["after"] == "cockpit", "H3: in first person the "
		+ "cockpit is the view at the hit and after the shock (%s, %s)" % [first["at_hit"],
		first["after"]])
	_finish()


func _hit(view: String) -> Dictionary:
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await physics_frame
	_app.call("set_view", view)
	_route.set("stage", Mission.ENCOUNTER_STAGE)
	_route.call("_spawn_pedestrian")
	var pedestrian: Node3D = _route.get("pedestrian")
	var crossing: Node3D = _route.get("crossing")
	var start := int(crossing.get("index")) - RUN_IN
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
	var at_hit := _which()
	var cutscene := _app.get("cutscene") as Node
	waited = 0.0
	while not bool(cutscene.get("playing")) and waited < 12.0:
		await physics_frame
		waited += 1.0 / 60.0
	while bool(cutscene.get("playing")) and waited < 30.0:
		await physics_frame
		waited += 1.0 / 60.0
	await physics_frame
	await process_frame
	var after := _which()
	_app.queue_free()
	await process_frame
	await process_frame
	return {"at_hit": at_hit, "after": after}


func _which() -> String:
	var current := root.get_camera_3d()
	if current == _van.call("get_cockpit_camera"):
		return "cockpit"
	if current == _van.get_node("VanPresentation").get("chase_camera"):
		return "chase"
	return "other (%s)" % (current.name if current != null else "none")


func _timeout() -> void:
	_check(false, "The hit cut's checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("HIT CUT RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
