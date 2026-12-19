extends SceneTree
## The mission map looked at in play (the author, 2026-12-19: "make sure map works correctly"): the
## game in its 1280x800 window, Mission 1 running as in play, the van set down at four places (the
## depot where the game starts, the loop road out in the hills, the town, the airfield's apron) and
## left there a moment, the whole screen saved each time, with the map's own reading (its route's
## length and its pin) beside it in a text file. A windowed run: the author's OK first.
## Run from the repository root (an absolute output folder):
##   HOME="$PWD/.scratch-home" /Applications/Godot.app/Contents/MacOS/Godot --path game \
##     --resolution 1280x800 --script ../tools/captures/capture_map_check.gd -- "$PWD/<folder>"

const WAIT := 2.5
const SPOTS: Array = [
	["the depot", Vector3(-28.0, 0.1, 93.0), PI],
	["the loop road", 300, 0.0],
	["the town", 640, 0.0],
	["the airfield's apron", Vector3(960.0, 0.1, -150.0), 0.0],
]


class InputGate extends Node:
	func _input(event: InputEvent) -> void:
		if event is InputEventMouse or event is InputEventKey:
			get_viewport().set_input_as_handled()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0] if not args.is_empty() else OS.get_temp_dir().path_join("map-check")
	DirAccess.make_dir_recursive_absolute(folder)
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").set("checkpoint_path", OS.get_temp_dir().path_join(
		"blackridge-map-check-%d.cfg" % OS.get_process_id()))
	root.add_child(app)
	var gate := InputGate.new()
	gate.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(gate)
	await process_frame
	app.call("_resume")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var van := app.get_node("FreightVan") as CharacterBody3D
	var road: RefCounted = app.get_node("IndustrialLoop").get("road")
	var hud := app.get("hud") as CanvasLayer
	var map := hud.get("mission_map") as Control
	var notes := PackedStringArray()
	await create_timer(3.0).timeout
	for index in range(SPOTS.size()):
		var spot: Array = SPOTS[index]
		var pose := Transform3D.IDENTITY
		if spot[1] is int:
			var points: PackedVector3Array = road.get("points")
			var basis := Basis(Vector3.UP, float(road.call("heading_at", int(spot[1]))))
			pose = Transform3D(basis, points[int(spot[1])] + basis.x + Vector3.UP * 0.1)
		else:
			pose = Transform3D(Basis(Vector3.UP, float(spot[2])), spot[1] as Vector3)
		van.call("recover", pose)
		DisplayServer.window_move_to_foreground()
		await create_timer(WAIT).timeout
		var shot := root.get_texture().get_image()
		var path := folder.path_join("map_%d.png" % (index + 1))
		shot.save_png(path)
		notes.append("%d %s: van at %s; objective %s; the map's route %s, its pin %s" % [index + 1,
			spot[0], van.global_position, hud.get("target"), map.call("route_label"),
			map.call("pin_at")])
	var file := FileAccess.open(folder.path_join("map_check.txt"), FileAccess.WRITE)
	file.store_string("\n".join(notes) + "\n")
	file.close()
	print("\n".join(notes))
	quit(0)
