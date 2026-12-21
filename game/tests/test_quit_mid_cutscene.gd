extends SceneTree
## Plan D part 1's final review, its critical finding: the pause menu's Main menu chosen in the
## middle of a cutscene. Mission 1 ended after the hit (as test_cleanup.gd plays it), then Esc and
## Main menu:
## Q1 during the cleanup at the crossing: on the title no cutscene plays on, its film's bars are
##    gone and the staging is freed; Continue plays Mission 2's opening, and after it the screen
##    isn't black, no bars, Ethan not held.
## Q2 during the held shot in bay 2: the same, Continue playing Mission 2's opening, the screen
##    clear after it.
## Q3 during the cleanup, then New game: after Mission 1's opening the screen isn't black, and no
##    staging is left.

const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
const AFTER := 60.0
const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")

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


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(880.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-quit-mid-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var title := await _quit_during("boots")
	var opened := await _choose("continue_chosen", "days_later")
	_check(title["clear"] and opened and _clear_after(), ("Q1: Main menu during the cleanup: on "
		+ "the title %s; Continue plays Mission 2's opening (%s); after it %s") % [title["words"],
		opened, _state()])
	title = await _quit_during("frozen")
	opened = await _choose("continue_chosen", "days_later")
	_check(title["clear"] and opened and _clear_after(), ("Q2: Main menu during the held shot in "
		+ "bay 2: on the title %s; Continue plays Mission 2's opening (%s); after it %s") % [
		title["words"], opened, _state()])
	title = await _quit_during("boots")
	await _choose("new_game_chosen", "", 80.0)
	_check(title["clear"] and _clear_after(), ("Q3: Main menu during the cleanup, then New game: "
		+ "on the title %s; after the opening %s") % [title["words"], _state()])
	_finish()


## Mission 1 ended after the hit, then Esc and Main menu in the shot named `shot`; what the
## title shows.
func _quit_during(shot: String) -> Dictionary:
	await _open()
	await _hit_and_park()
	await _until(func() -> bool: return _shot_name() == shot, 60.0)
	var reached := _shot_name() == shot
	_app.call("_toggle_pause")
	await _frames(10)
	(_hud.get("menu") as Node).emit_signal("main_menu_chosen")
	await _until(func() -> bool: return bool(_app.get("_on_title")) \
		and not bool(_app.get("_changing")), 10.0)
	await _frames(20)
	var playing := bool(_cutscene.get("playing"))
	var bars := bool(_film().call("bars_shown"))
	var staged := _app.get_node_or_null("CrossingCleanup") != null
	return {"clear": reached and bool(_app.get("_on_title")) and not playing and not bars
		and not staged, "words": "(in %s: %s; cutscene playing %s, bars %s, staging %s)" % [shot,
		reached, playing, bars, staged]}


## Chooses `signal_name` on the title; true when the cutscene's shot `first` then plays (always
## true when `first` is ""); then lets play run on for `after` seconds from the choice.
func _choose(signal_name: String, first: String, after: float = AFTER) -> bool:
	(_hud.get("menu") as Node).emit_signal(signal_name)
	await _until(func() -> bool: return not bool(_app.get("_changing")), 10.0)
	var seen := first.is_empty()
	var time := 0.0
	while time < after:
		seen = seen or _shot_name() == first
		await physics_frame
		time += 1.0 / 60.0
	return seen


func _clear_after() -> bool:
	var held := bool((_app.get("driver") as Node).get("held"))
	return _black() < 0.01 and not bool(_film().call("bars_shown")) \
		and not bool(_cutscene.get("playing")) and not held \
		and _app.get_node_or_null("CrossingCleanup") == null


func _state() -> String:
	return "black %.2f, bars %s, playing %s, held %s, staging %s" % [_black(),
		_film().call("bars_shown"), _cutscene.get("playing"),
		(_app.get("driver") as Node).get("held"), _app.get_node_or_null("CrossingCleanup") != null]


func _film() -> Node:
	return _cutscene.get("film") as Node


func _black() -> float:
	return (_hud.get("_fade") as CanvasItem).modulate.a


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The quit-mid-cutscene checks finish within 880 s")
	_finish()


func _finish() -> void:
	Input.action_release("handbrake")
	print("QUIT MID CUTSCENE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
