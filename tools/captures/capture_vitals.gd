extends SceneTree
## Dial G and the meters' strip looked at in play (the author, 2026-12-19: "open the window"): the
## game in its 1280x800 window, the van on the loop road in the view behind it; the dial at about
## 40 km/h in D, coasting in N, stopped in R and in D again with the van at a fifth of its health;
## then Ethan on foot with the meters' strip, the pistol's card and a text from Maya, the strip
## shown as a fight would show it (the app's own update paused for that, since it shows the strip
## only with guards about), and again at low health. The whole screen saved each time, with what the
## van and the HUD read beside it in a text file. A windowed run: the author's OK first.
## Run from the repository root (an absolute output folder):
##   HOME="$PWD/.scratch-home" /Applications/Godot.app/Contents/MacOS/Godot --path game \
##     --resolution 1280x800 --script ../tools/captures/capture_vitals.gd -- "$PWD/<folder>"

const START := 1000
const LANE := 1.0
const CRUISE := 40.0 / 3.6

var _folder := ""
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _road: RefCounted
var _notes := PackedStringArray()


class InputGate extends Node:
	func _input(event: InputEvent) -> void:
		if event is InputEventMouse or event is InputEventKey:
			get_viewport().set_input_as_handled()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_folder = args[0] if not args.is_empty() else OS.get_temp_dir().path_join("vitals")
	DirAccess.make_dir_recursive_absolute(_folder)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").set("checkpoint_path", OS.get_temp_dir().path_join(
		"blackridge-vitals-%d.cfg" % OS.get_process_id()))
	root.add_child(_app)
	var gate := InputGate.new()
	gate.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(gate)
	await process_frame
	_app.call("_resume")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_hud = _app.get("hud") as CanvasLayer
	_road = _app.get_node("IndustrialLoop").get("road")
	await create_timer(3.0).timeout
	var points: PackedVector3Array = _road.get("points")
	var basis := Basis(Vector3.UP, float(_road.call("heading_at", START)))
	_van.call("recover", Transform3D(basis, points[START] + basis.x * LANE + Vector3.UP * 0.1))
	await create_timer(1.5).timeout
	await _cruise(2.5)
	await _snap("dial_1_drive")
	await _press("change_gear")
	await create_timer(1.2).timeout
	await _snap("dial_2_neutral_coasting")
	Input.action_press("brake")
	await create_timer(2.5).timeout
	Input.action_release("brake")
	await _press("change_gear")
	await create_timer(1.0).timeout
	await _snap("dial_3_reverse")
	_van.set("health", 20.0)
	await _press("change_gear")
	await _press("change_gear")
	await create_timer(1.0).timeout
	await _snap("dial_4_low_health")
	_van.set("health", 100.0)
	await _press("interact")
	var waited := 0.0
	while bool(_van.get("occupied")) and waited < 10.0:
		await create_timer(0.2).timeout
		waited += 0.2
	await create_timer(1.5).timeout
	_app.set_process(false)
	_hud.call("set_drive_readout", false, 0.0, 1, 100.0, "low")
	_hud.call("show_combat", 9, 24, 64.0, false, false)
	_hud.call("show_meters", 64.0, 35.0, 80.0)
	_hud.call("show_text_message", "MAYA", "Hangar three. The side door is open.")
	await create_timer(1.5).timeout
	await _snap("strip_1_on_foot")
	_hud.call("show_combat", 9, 24, 20.0, false, false)
	_hud.call("show_meters", 20.0, 70.0, 40.0)
	await create_timer(1.0).timeout
	await _snap("strip_2_low_health")
	var file := FileAccess.open(_folder.path_join("vitals.txt"), FileAccess.WRITE)
	file.store_string("\n".join(_notes) + "\n")
	file.close()
	print("\n".join(_notes))
	quit(0)


func _cruise(seconds: float) -> void:
	var keeper: RefCounted = load("res://tests/lane_keeper.gd").new(_road, START)
	var left := seconds
	while left > 0.0:
		_van.set("speed", CRUISE)
		keeper.call("steer", _van, LANE)
		await physics_frame
		left -= 1.0 / Engine.physics_ticks_per_second
	keeper.call("release")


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
	await physics_frame


func _snap(name: String) -> void:
	DisplayServer.window_move_to_foreground()
	await process_frame
	await process_frame
	var shot := root.get_texture().get_image()
	shot.save_png(_folder.path_join(name + ".png"))
	var gauge := _hud.find_child("VanGauge", true, false)
	_notes.append("%s: the van at %.1f km/h, gear %s, health %.0f; the dial reads %s; the corner \"%s\"; meters %s"
		% [name, absf(float(_van.get("actual_speed"))) * 3.6, _van.call("gear_letter"),
		float(_van.get("health")), gauge.get("gear") if gauge != null else "-",
		_hud.call("drive_readout"), _hud.call("meters")])
