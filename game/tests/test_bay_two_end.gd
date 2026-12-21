extends SceneTree
## Rework Plan D, Part 1, task 2 (C78; spec §6.1 step 8: "Park in bay 2. Engine off, the rain, his
## breathing. Black."; the first-time reader: "the hit needs a moment to sink in"): Mission 1's end
## after the hit, held on Ethan. Ethan seated by the app's own _enter_van, the hit played as the
## hit's own tests drive it, then the descent and bay 2 placed:
## B1 parked in bay 2, a cutscene: wide on the van in the rain (bay_two), then close through the
##    cracked windshield on Ethan at the wheel, seen (frozen); then black, the held shot fading to
##    it (late in the shot, not its dip in), with no frame of play's own view or HUD between.
## B2 skipped, black follows.
## B3 the quiet ending, Mission 1 finished without the hit, has no such cutscene; black follows.

const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _route: Node
var _road: RefCounted
var _hud: CanvasLayer
var _cutscene: Node
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-bay-two-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _open()
	await _hit()
	await _to_bay_two(true)
	var shots: Array[String] = []
	var seen := false
	var fading := false
	var played := false
	var black_after := -1.0
	var time := 0.0
	while time < 30.0 and (_black() < 0.99 or black_after < 0.0):
		if bool(_cutscene.get("playing")):
			played = true
			var name := _shot_name()
			if shots.is_empty() or shots[-1] != name:
				shots.append(name)
			if name == "frozen":
				seen = seen or (_driver.is_visible_in_tree() and bool(_driver.get("riding")))
				var dip := float((_cutscene.get("film") as Node).call("dip"))
				fading = fading or (float(_cutscene.get("_t")) > 1.0 and dip > 0.2 and dip < 0.8)
		elif played and black_after < 0.0:
			black_after = _black()
		await physics_frame
		time += 1.0 / 60.0
	_check(shots.has("bay_two") and shots.has("frozen") and seen and fading and black_after >= 0.99
		and _black() >= 0.99, ("B1: in bay 2 after the hit, the shots %s, Ethan at the wheel seen "
		+ "(%s), the held shot fading to black (%s), black as it ends (%.2f), then black "
		+ "(%.2f)") % [shots, seen, fading, black_after, _black()])
	await _open()
	await _hit()
	await _to_bay_two(true)
	await _until(func() -> bool: return bool(_cutscene.get("playing")), 10.0)
	var playing := bool(_cutscene.get("playing"))
	await _frames(70)
	await _press("interact")
	await _until(func() -> bool: return _black() >= 0.99, 12.0)
	_check(playing and _black() >= 0.99, "B2: skipped, black follows (%.2f)" % _black())
	await _open()
	_route.set("stage", 4)
	await _to_bay_two(false)
	var any := false
	time = 0.0
	while time < 20.0 and _black() < 0.99:
		any = any or bool(_cutscene.get("playing"))
		await physics_frame
		time += 1.0 / 60.0
	_check(not any and _black() >= 0.99, ("B3: the quiet ending, no hit: no cutscene (%s), then "
		+ "black (%.2f)") % [any, _black()])
	_finish()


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
	await process_frame
	_app.call("_resume")
	await physics_frame
	_driver = _app.get("driver")
	_hud = _app.get("hud")
	_cutscene = _app.get("cutscene")
	_app.call("_enter_van")
	await _frames(5)


func _hit() -> void:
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
	await _until(func() -> bool: return bool(_route.get("fleeing")), 30.0)


## The descent's checkpoint, then bay 2, stopped there.
func _to_bay_two(fleeing: bool) -> void:
	var targets: Array = Mission.TARGETS
	var headings: Array = Mission.HEADINGS
	if fleeing and int(_route.get("stage")) < 4:
		_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[3])),
			(targets[3] as Vector3) + Vector3.UP * 0.1))
		await _until(func() -> bool: return int(_route.get("stage")) == 4, 5.0)
	_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[4])),
		(targets[4] as Vector3) + Vector3.UP * 0.1))
	Input.action_press("handbrake")
	await _until(func() -> bool: return bool(_route.get("complete")), 10.0)
	Input.action_release("handbrake")


func _shot_name() -> String:
	var shots: Array = _cutscene.get("_shots")
	var index := int(_cutscene.get("shot"))
	return String((shots[index] as Dictionary).get("name", "")) if index >= 0 \
		and index < shots.size() else ""


func _black() -> float:
	return (_hud.get("_fade") as CanvasItem).modulate.a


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
	_check(false, "The bay 2 checks finish within 400 s")
	_finish()


func _finish() -> void:
	Input.action_release("handbrake")
	print("BAY TWO END RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
