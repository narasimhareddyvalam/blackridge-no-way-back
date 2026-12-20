extends SceneTree
## P9 on the final build (CHANGE-BRIEF.md: "A 10-minute windowed drive at 1280x800 stays at or
## above 45 FPS"; the Assignment 8 pitch's "measured on power and battery"). The game in its
## 1280x800 window, MetalFX as the project sets it, vsync off so the true cost shows (in play vsync
## caps it at 60). The van is driven round the loop road for DRIVE seconds by the tests' lane keeper
## (`game/tests/lane_keeper.gd`), at a speed set by the road's curvature (FAST on the straights,
## down to SLOW in the hairpins), in the default third-person view; Mission 1's route is paused, so
## no scene stops the drive. Then PARKED seconds at each of the harbour flats' places from C87: the
## airfield's apron facing the hangar, its derelict corner, the track by the service gate facing the
## moored rig. Every frame's time is kept. The report gives, for each part, the average FPS, the
## slowest one-second stretch, the median frame time, the slowest 5% and 1% of frames and the
## longest frame; how often the van was set back on the road; and the power source (pmset) at the
## start and the end. It brings its window to the front every FRONT_EVERY seconds, since macOS
## slows a window it cannot see. It writes no save (the route's checkpoint goes to a temporary file) and
## swallows the keyboard and mouse, so a touch on the Mac does not steer it. A windowed run: the
## author's OK first (CLAUDE.md).
## Run from the repository root (an absolute output folder; `--drive=<seconds>` for a short trial;
## `--try=scale50,nossr,noshadows,nomoon,noforest` to time settings for that run only):
##   HOME="$PWD/.scratch-home" /Applications/Godot.app/Contents/MacOS/Godot --path game \
##     --resolution 1280x800 --script ../tools/captures/measure_frame_rate.gd -- "$PWD/<folder>"

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const DRIVE := 600.0
const WARM_UP := 8.0
const PARKED := 12.0
const SETTLE := 3.0
const LANE := 1.0
const FAST := 14.0
const MIDDLE := 9.0
const SLOW := 6.0
## How far ahead the curvature is read (road samples), and the bends that slow the van (radians).
const LOOK := 15
const BEND := 0.6
const HAIRPIN := 1.2
const ACCEL := 3.0
const STRAY := 6.0
const STUCK := 2.0
## How often the window is brought back to the front (macOS slows a window it cannot see).
const FRONT_EVERY := 10.0
const PLACES: Array = [
	["the airfield's apron, facing the hangar", Vector3(960.0, 0.1, -150.0), Vector3(0.0, 0.0,
		1.0)],
	["the airfield's derelict corner", Vector3(1172.0, 0.1, -128.0), Vector3(1.0, 0.0, 0.25)],
	["the track by the service gate, facing the rig", Vector3(990.0, 0.1, -60.0), Vector3(1.0,
		0.0, 1.0)],
]


class InputGate extends Node:
	func _input(event: InputEvent) -> void:
		if event is InputEventMouse or event is InputEventKey:
			get_viewport().set_input_as_handled()


## Each frame's time in milliseconds, by the part of the run it fell in.
class FrameLog extends Node:
	var part := ""
	var times := {}
	var _last := 0

	func _process(_delta: float) -> void:
		var now := Time.get_ticks_usec()
		if _last > 0 and not part.is_empty():
			if not times.has(part):
				times[part] = []
			(times[part] as Array).append((now - _last) / 1000.0)
		_last = now


var _app: Node3D
var _van: CharacterBody3D
var _road: RefCounted
var _log: FrameLog
var _report := PackedStringArray()
var _recovered := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0] if not args.is_empty() and not args[0].begins_with("--") else \
		OS.get_temp_dir().path_join("blackridge-frame-rate")
	var drive := DRIVE
	var tries := PackedStringArray()
	for arg in args:
		if arg.begins_with("--drive="):
			drive = float(arg.trim_prefix("--drive="))
		if arg.begins_with("--try="):
			tries = arg.trim_prefix("--try=").split(",", false)
	DirAccess.make_dir_recursive_absolute(folder)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_report.append("power at the start: " + _power())
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").set("checkpoint_path", OS.get_temp_dir().path_join(
		"blackridge-frame-rate-%d.cfg" % OS.get_process_id()))
	root.add_child(_app)
	var gate := InputGate.new()
	gate.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(gate)
	_log = FrameLog.new()
	_log.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(_log)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	_app.get_node("DrivingTrial").process_mode = Node.PROCESS_MODE_DISABLED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_try(tries)
	_report.append("renderer %s, 3D scaling mode %d at %.2f, window %s, vsync off, %s" % [
		ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		root.scaling_3d_mode, root.scaling_3d_scale, str(root.get_visible_rect().size),
		RenderingServer.get_video_adapter_name()])
	await _drive(drive)
	for place: Array in PLACES:
		await _park(String(place[0]), place[1] as Vector3, place[2] as Vector3)
	_report.append("the van set back on the road %d times" % _recovered)
	_report.append("power at the end: " + _power())
	for part: String in _log.times:
		_report.append(_summary(part, _log.times[part] as Array))
	var text := "\n".join(_report)
	print(text)
	var file := FileAccess.open(folder.path_join("frame_rate.txt"), FileAccess.WRITE)
	file.store_string(text + "\n")
	file.close()
	_save_seconds(folder)
	quit(0)


## Settings tried for this run only, nothing saved (`--try=` a comma list): "scale50" the 3D render
## scale at 0.5, "nossr" no screen-space reflections, "noshadows" no shadows but the moon's,
## "nomoon" no shadows from the moon, "noforest" the forest, its floor and the grass hidden, or one
## of them alone: "notrees", "nofloor", "nograss"; "rainonce" the lamp rain's heightfield colliders
## updated only when moved, "norain" the lamp rain hidden.
func _try(tries: PackedStringArray) -> void:
	if tries.is_empty():
		_report.append("tried: nothing (the game as it is)")
		return
	if tries.has("scale50"):
		root.scaling_3d_scale = 0.5
	if tries.has("nossr"):
		for found in _app.find_children("*", "WorldEnvironment", true, false):
			var world := found as WorldEnvironment
			if world.environment != null:
				world.environment.ssr_enabled = false
	if tries.has("noshadows"):
		for found in _app.find_children("*", "Light3D", true, false):
			if not (found is DirectionalLight3D):
				(found as Light3D).shadow_enabled = false
	if tries.has("nomoon"):
		for found in _app.find_children("*", "DirectionalLight3D", true, false):
			(found as Light3D).shadow_enabled = false
	if tries.has("rainonce"):
		for found in _app.find_children("*", "GPUParticlesCollisionHeightField3D", true, false):
			(found as GPUParticlesCollisionHeightField3D).update_mode = \
				GPUParticlesCollisionHeightField3D.UPDATE_MODE_WHEN_MOVED
	if tries.has("norain"):
		for found in _app.find_children("*", "GPUParticlesCollisionHeightField3D", true, false):
			(found as Node3D).get_parent().set("visible", false)
	_report.append("heightfield colliders in the world: %d" % _app.find_children("*",
		"GPUParticlesCollisionHeightField3D", true, false).size())
	var hidden := {"noforest": ["forest", "forest_floor", "grass"], "notrees": ["forest"],
		"nofloor": ["forest_floor"], "nograss": ["grass"]}
	for key: String in hidden:
		if tries.has(key):
			for part: String in hidden[key]:
				var node: Variant = _app.get_node("IndustrialLoop").get(part)
				if node is Node3D:
					(node as Node3D).visible = false
	_report.append("tried: " + ", ".join(tries))


func _power() -> String:
	var output: Array = []
	OS.execute("pmset", ["-g", "batt"], output)
	return " / ".join(String(output[0]).strip_edges().split("\n")) if not output.is_empty() else "?"


func _place(index: int) -> void:
	var points: PackedVector3Array = _road.get("points")
	var basis := Basis(Vector3.UP, float(_road.call("heading_at", index)))
	_van.call("recover", Transform3D(basis, points[index] + basis.x * LANE + Vector3.UP * 0.1))


func _drive(seconds: float) -> void:
	var points: PackedVector3Array = _road.get("points")
	var start := 0
	var nearest := INF
	for index in range(points.size()):
		var gap := Vector2(points[index].x - _van.global_position.x, points[index].z
			- _van.global_position.z).length()
		if gap < nearest:
			nearest = gap
			start = index
	_place(start)
	var keeper := LaneKeeper.new(_road, start)
	var speed := 0.0
	var still := 0.0
	var clock := 0.0
	var step := 1.0 / Engine.physics_ticks_per_second
	while clock < WARM_UP + seconds:
		if clock >= WARM_UP and _log.part.is_empty():
			_log.part = "the loop road, %d s" % int(seconds)
		var here := int(keeper.get("_index"))
		var turn := absf(angle_difference(float(_road.call("heading_at", here)), float(_road.call(
			"heading_at", (here + LOOK) % points.size()))))
		var wanted := SLOW if turn > HAIRPIN else (MIDDLE if turn > BEND else FAST)
		speed = move_toward(speed, wanted, ACCEL * step) if speed < wanted else wanted
		_van.set("speed", speed)
		var lateral := keeper.steer(_van, LANE)
		if fmod(clock, FRONT_EVERY) < step:
			DisplayServer.window_move_to_foreground()
		await physics_frame
		clock += step
		still = still + step if absf(float(_van.get("actual_speed"))) < 1.0 else 0.0
		if absf(lateral - LANE) > STRAY or still > STUCK:
			_recovered += 1
			var ahead := (here + 8) % points.size()
			_place(ahead)
			keeper = LaneKeeper.new(_road, ahead)
			speed = SLOW
			still = 0.0
	keeper.release()
	_van.set("speed", 0.0)
	_log.part = ""


func _park(label: String, at: Vector3, facing: Vector3) -> void:
	var look := facing.normalized()
	_van.call("recover", Transform3D(Basis(Vector3.UP, atan2(-look.x, -look.z)), at))
	DisplayServer.window_move_to_foreground()
	await create_timer(SETTLE).timeout
	_log.part = "parked: " + label
	await create_timer(PARKED).timeout
	_log.part = ""


func _summary(part: String, frames: Array) -> String:
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	for ms: float in frames:
		total += ms
	var count := frames.size()
	if count == 0:
		return "%s: no frames" % part
	var slowest := INF
	var window := 0.0
	var first := 0
	var in_window := 0
	for index in range(count):
		window += float(frames[index])
		in_window += 1
		while window > 1000.0 and first < index:
			window -= float(frames[first])
			first += 1
			in_window -= 1
		if window >= 990.0:
			slowest = minf(slowest, in_window * 1000.0 / window)
	return ("%s: %d frames in %.1f s, %.1f FPS on average, slowest one-second stretch %.1f FPS; "
		+ "frame time median %.2f ms, slowest 5%% from %.2f ms, slowest 1%% from %.2f ms, longest "
		+ "%.2f ms") % [part, count, total / 1000.0, count * 1000.0 / total, slowest,
		float(sorted[int(count / 2.0)]), float(sorted[int(count * 0.95)]), float(sorted[int(count * 0.99)]),
		float(sorted[count - 1])]


func _save_seconds(folder: String) -> void:
	var file := FileAccess.open(folder.path_join("frames_per_second.csv"), FileAccess.WRITE)
	file.store_line("part,second,frames")
	for part: String in _log.times:
		var second := 0
		var elapsed := 0.0
		var frames := 0
		for ms: float in _log.times[part]:
			elapsed += ms
			frames += 1
			if elapsed >= 1000.0:
				file.store_line("\"%s\",%d,%d" % [part, second, frames])
				second += 1
				elapsed -= 1000.0
				frames = 0
	file.close()
