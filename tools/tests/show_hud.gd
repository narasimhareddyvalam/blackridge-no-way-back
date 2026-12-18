extends SceneTree

## The play screen's HUD in a real window, for a look (the author's ask for GTA-like instructions,
## 2026-12-17): stills of Mission 1 as a player meets it (the clipboard, walking, at the van, at the
## wheel, driving) and of the HUD's other faces shown on demand (the pistol's rounds and health,
## the escape's meters, a subtitle, the pause menu), saved as PNG files into the folder SHOW_OUT
## names. Nothing runs it in the suites.
## Usage, from the repository root:
##   SHOW_OUT=<folder> HOME=$PWD/.scratch-home Godot --path game --resolution 1280x720 \
##     --always-on-top --script ../tools/tests/show_hud.gd

const NEAR_DOOR := Vector3(-3.4, 0.0, 0.6)
const WALK_FACING := Vector3(1.0, 0.0, -0.37)

var _out := ""
var _app: Node3D
var _hud: CanvasLayer
var _van: CharacterBody3D
var _driver: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_out = OS.get_environment("SHOW_OUT")
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-show-hud.cfg")
	root.add_child(_app)
	_hud = _app.get_node("DrivingHud")
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(0.5)
	await _tap("interact")
	await _seconds(1.5)
	await _snap("hud_01_clipboard")
	await _tap("interact")
	await _seconds(1.8)
	await _tap("interact")
	await _seconds(0.6)
	await _snap("hud_02_walk")
	_driver.global_position = _van.to_global(NEAR_DOOR)
	var along := _van.global_basis * WALK_FACING
	_driver.call("face", along)
	_driver.call("look_toward", along)
	await _seconds(0.6)
	await _snap("hud_03_van")
	await _tap("interact")
	var waited := 0
	while not _van.occupied and waited < 600:
		await process_frame
		waited += 1
	await _seconds(3.5)
	await _snap("hud_04_wheel")
	Input.action_press("accelerate")
	await _seconds(1.0)
	(_app.get("_lessons") as RefCounted).call("offer", "view")
	await _seconds(1.5)
	await _snap("hud_05_driving")
	Input.action_release("accelerate")
	_app.process_mode = Node.PROCESS_MODE_DISABLED
	_hud.call("show_combat", 9, 24, 72.0, true, false)
	_hud.call("show_meters", 72.0, 40.0, 85.0)
	await _snap("hud_06_combat")
	_hud.call("hide_combat")
	_hud.call("hide_meters")
	_hud.call("show_subtitle", "MAYA", "You don't have to look after me anymore, Ethan.")
	await _snap("hud_07_subtitle")
	_hud.call("clear_subtitle")
	_app.process_mode = Node.PROCESS_MODE_INHERIT
	await _tap("pause")
	await _seconds(0.6)
	await _snap("hud_08_pause")
	print("SHOW: the HUD's stills in %s" % _out)
	quit(0)


func _tap(action: String) -> void:
	for pressed in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await physics_frame


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await process_frame


func _snap(name: String) -> void:
	for frame in range(40):
		await process_frame
	root.get_texture().get_image().save_png(_out.path_join(name + ".png"))
