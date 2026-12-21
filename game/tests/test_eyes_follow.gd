extends SceneTree
## Plan A's final review, finding 4 (C75, design §9.1: in first person his own clips are what you
## see): while a clip carries Ethan's body (getting into the van), the camera at his eyes goes
## with his head instead of staying where he stood, so the view is never of his headless body.

const STAGE_ONE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=1\n"
const NEAR_HEAD := 0.35

var _checks: int = 0
var _failures: int = 0
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(120.0, true, false, true).timeout.connect(_finish)
	_scratch = OS.get_temp_dir().path_join("blackridge-eyes-follow-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_ONE)
	file.close()
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(app)
	var van := app.get_node("FreightVan") as CharacterBody3D
	var hud := app.get_node("DrivingHud") as CanvasLayer
	await process_frame
	await process_frame
	hud.resume_requested.emit()
	await _ticks(60)
	var driver := app.get("driver") as CharacterBody3D
	app.call("set_view", "first")
	await _press("interact")
	var waited := 0
	while (van.occupied or bool(app.get("_boarding"))) and waited < 600:
		await physics_frame
		waited += 1
	await _ticks(30)
	var skeleton := driver.get("_skeleton") as Skeleton3D
	var head := skeleton.find_bone("mixamorig_Head")
	var farthest := 0.0
	var frames := 0
	await _press("interact")
	waited = 0
	while not van.occupied and waited < 600:
		await process_frame
		waited += 1
		if bool(app.get("_boarding")) and root.get_camera_3d() == driver.call("get_camera"):
			var at := (skeleton.global_transform * skeleton.get_bone_global_pose(head)).origin
			farthest = maxf(farthest, (driver.call("get_camera") as Camera3D).global_position \
				.distance_to(at))
			frames += 1
	_check(frames > 20 and farthest < NEAR_HEAD, "Finding 4: getting into the van in first person, "
		+ "the camera at his eyes stays with his head (at most %.2f m off it over %d frames)" % [
		farthest, frames])
	_finish()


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


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _finish() -> void:
	print("EYES FOLLOW RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
