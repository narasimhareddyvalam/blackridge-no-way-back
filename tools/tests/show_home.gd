extends SceneTree

## The ending's home and its street (rework Plan G, task 1) in a real window, for a look: stills
## from views round the street, then from the middle of each of the epilogue's own shots, saved as
## PNG files into the folder SHOW_OUT names. Nothing runs it in the suites.
## Usage, from the repository root:
##   SHOW_OUT=<folder> HOME=$PWD/.scratch-home Godot --path game --resolution 1280x720 \
##     --script ../tools/tests/show_home.gd

const Epilogue = preload("res://features/missions/last_run/epilogue.gd")
const VIEWS: Array = [
	["above", Vector3(-4.0, 26.0, -46.0), Vector3(0.0, 0.0, -10.0)],
	["front_left", Vector3(-22.0, 2.0, -24.0), Vector3(-6.0, 1.0, -8.0)],
	["front_right", Vector3(16.0, 1.8, -22.0), Vector3(0.0, 1.2, -4.0)],
	["porch", Vector3(2.0, 1.6, -8.5), Vector3(4.0, 0.8, -1.5)],
	["drive_end", Vector3(-3.0, 1.5, -25.0), Vector3(-8.0, 0.8, -19.0)],
	["left_neighbour", Vector3(-12.0, 2.0, -26.0), Vector3(-30.0, 2.5, 2.0)],
	["right_neighbour", Vector3(12.0, 2.0, -26.0), Vector3(30.0, 2.5, 2.0)],
	["across", Vector3(0.0, 1.7, -16.0), Vector3(10.0, 2.0, -40.0)],
	["door", Vector3(3.6, 1.7, -5.0), Vector3(4.6, 1.5, 0.5)],
	["windows", Vector3(-2.2, 1.8, -6.5), Vector3(-3.4, 2.4, 0.5)],
	["garage", Vector3(-4.0, 1.7, -11.0), Vector3(-9.5, 1.3, -0.5)],
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var out := OS.get_environment("SHOW_OUT")
	var epilogue := Epilogue.new()
	root.add_child(epilogue)
	epilogue.call("play", Vector2i(1280, 720))
	for frame in range(10):
		await process_frame
	epilogue.set_process(false)
	epilogue.set("_driven", true)
	(epilogue.get("_black") as ColorRect).visible = false
	var camera := epilogue.get("_camera") as Camera3D
	for view: Array in VIEWS:
		camera.global_transform = Transform3D(Basis.looking_at(view[2] - view[1], Vector3.UP),
			view[1])
		await _snap(out.path_join("view_%s.png" % view[0]))
	var shots: Array = epilogue.get("_shots")
	for shot: Array in shots:
		epilogue.set("_clock", (float(shot[0]) + float(shot[1])) / 2.0)
		epilogue.call("_process", 0.0)
		await _snap(out.path_join("shot_%02d.png" % int(shot[0])))
	print("SHOW: %d stills in %s" % [VIEWS.size() + shots.size(), out])
	quit(0)


func _snap(path: String) -> void:
	for frame in range(40):
		await process_frame
	root.get_texture().get_image().save_png(path)
