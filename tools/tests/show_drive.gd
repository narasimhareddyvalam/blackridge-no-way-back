extends SceneTree

## The drive Lily was promised (rework Plan G, task 2) in a real window, for a look: the epilogue
## started just before the drive, W held, stills saved as PNG files into the folder SHOW_OUT
## names: behind the van at its start, beside its cab (the three of them through the glass), from
## the driver's seat, and on the open road. Nothing runs it in the suites.
## Usage, from the repository root:
##   SHOW_OUT=<folder> HOME=$PWD/.scratch-home Godot --path game --resolution 1280x720 \
##     --script ../tools/tests/show_drive.gd

const Epilogue = preload("res://features/missions/last_run/epilogue.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var out := OS.get_environment("SHOW_OUT")
	var epilogue := Epilogue.new()
	root.add_child(epilogue)
	epilogue.call("play", Vector2i(1280, 720))
	await process_frame
	epilogue.set("_clock", 26.9)
	var waited := 0
	while epilogue.get("road_drive") == null and waited < 200:
		await process_frame
		waited += 1
	var drive := epilogue.get("road_drive") as Node3D
	await _snap(out.path_join("drive_start.png"))
	var van := drive.get("van") as Node3D
	var side := Camera3D.new()
	side.fov = 40.0
	drive.add_child(side)
	var right := van.global_basis.x
	side.global_position = van.global_position + right * 3.2 - van.global_basis.z * 0.6 \
		+ Vector3.UP * 1.5
	side.look_at(van.global_position + Vector3.UP * 1.45 - van.global_basis.z * 0.6, Vector3.UP)
	side.make_current()
	await _snap(out.path_join("drive_cab_side.png"))
	(drive.get("_chase") as Camera3D).make_current()
	Input.action_press("switch_view")
	await process_frame
	Input.action_release("switch_view")
	await _snap(out.path_join("drive_cockpit.png"))
	Input.action_press("switch_view")
	await process_frame
	Input.action_release("switch_view")
	Input.action_press("accelerate")
	for second in [10, 25, 40]:
		while float(drive.get("_time")) < second and bool(drive.get("driving")):
			await process_frame
		await _snap(out.path_join("drive_%02d.png" % second))
	Input.action_release("accelerate")
	if bool(drive.get("driving")):
		await _views(drive, out)
	print("SHOW: the drive's stills in %s" % out)
	quit(0)


## The road's life (C81) from beside it: the farms, the signs, the hills, and a semi passing.
func _views(drive: Node3D, out: String) -> void:
	var road_z := float(drive.get("road_z"))
	var look := Camera3D.new()
	look.fov = 50.0
	look.far = 2500.0
	drive.add_child(look)
	look.make_current()
	for view: Array in [["farm1", Vector3(236.0, 1.7, road_z + 2.0), Vector3(238.0, 4.0,
			road_z - 50.0)], ["farm2", Vector3(462.0, 1.7, road_z - 2.0), Vector3(490.0, 3.0,
			road_z + 50.0)], ["signs", Vector3(55.0, 1.6, road_z + 1.9), Vector3(80.0, 1.8,
			road_z + 6.0)], ["hills", Vector3(300.0, 2.0, road_z), Vector3(900.0, 40.0, road_z
			- 150.0)], ["field", Vector3(300.0, 1.7, road_z - 6.0), Vector3(360.0, 0.0,
			road_z - 60.0)]]:
		look.global_position = view[1]
		look.look_at(view[2], Vector3.UP)
		await _snap(out.path_join("road_%s.png" % view[0]))
	var van := drive.get("van") as Node3D
	var life: Node3D = drive.get("life")
	life.call("send", 3, 45.0)
	look.global_position = van.global_position + Vector3(6.0, 1.4, 4.5)
	look.look_at(van.global_position + Vector3(30.0, 1.6, -1.9), Vector3.UP)
	await _snap(out.path_join("road_semi.png"))


func _snap(path: String) -> void:
	for frame in range(40):
		await process_frame
	root.get_texture().get_image().save_png(path)
