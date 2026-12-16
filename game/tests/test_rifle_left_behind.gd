extends SceneTree
## Plan C part 1's final review, Important 1 (spec §9.2: "Ethan has no gun in Missions 1-2"): the
## rifle, his from Last Run's stage 1, followed him into Mission 1 after New game: the gun Last
## Run's encounters share stayed armed, and he walked the depot with the M16 slung. Leaving Last Run
## puts it away; Last Run set up again arms it again.
## G1 from a stage 1 save the rifle is his (armed); after New game, on foot in Mission 1, it is
##    neither armed nor shown.
## G2 the title's Continue back into Last Run at stage 1: armed again.

const STAGE_ONE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=1\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _driver: CharacterBody3D
var _run: Node


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-rifle-left-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_ONE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(20)
	_driver = _app.get("driver") as CharacterBody3D
	_run = _app.get("run") as Node
	var gun := (_run.get("encounter") as Node).get("handgun") as Node
	var armed_before := bool(gun.get("armed"))
	_app.call("_new_drive")
	await _frames(90)
	var shown := _rifle_shown()
	var mission := String((_app.get("_mission") as Node).get("NAME")) \
		if (_app.get("_mission") as Node).get("NAME") != null else "?"
	_check(armed_before and not bool(gun.get("armed")) and not shown and _driver.get("active"),
		("G1: armed at Last Run's stage 1 (%s); after New game, on foot in %s, the rifle neither "
		+ "armed (%s) nor shown (%s)") % [armed_before, mission, gun.get("armed"), shown])
	var file_again := FileAccess.open(_scratch, FileAccess.WRITE)
	file_again.store_string(STAGE_ONE)
	file_again.close()
	_app.call("_back_to_title")
	await _frames(5)
	_app.call("_begin")
	await _frames(20)
	_check(bool(gun.get("armed")), "G2: Continue into Last Run at stage 1 arms it again (%s)"
		% gun.get("armed"))
	_finish()


func _rifle_shown() -> bool:
	var carry := _driver.get("_rifle") as Object
	var rifle := carry.get("rifle") as Node3D if carry != null else null
	return rifle != null and rifle.is_visible_in_tree()


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The rifle checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("RIFLE LEFT BEHIND RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
