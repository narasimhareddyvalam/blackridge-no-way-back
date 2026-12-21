extends SceneTree

## Plays the deer on the hill road in a real window, for a look (rework Plan E part 7). The van is
## set 80 m before her place in Mission 1's stage 0 and driven up the straight at 13 m/s in third
## person (`view` "first" for the cab); it quits two seconds after she is gone, printing when she
## stepped out, froze, bounded and went (in drawn frames).
## Usage, from the repository root, Movie Maker recording it:
##   HOME=$PWD/.scratch-home Godot --path game --resolution 1280x720 --fixed-fps 30 \
##     --write-movie <out.avi> --script ../tools/tests/show_deer.gd [-- first]

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const DEER_AT := 54
const RUN_IN := 40
const LANE := 1.0
const SPEED := 13.0
const AFTER := 2.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save := OS.get_temp_dir().path_join("blackridge-show-deer.cfg")
	if FileAccess.file_exists(save):
		DirAccess.remove_absolute(save)
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	app.get_node("DrivingTrial").checkpoint_path = save
	root.add_child(app)
	var van := app.get_node("FreightVan") as CharacterBody3D
	var route := app.get_node("DrivingTrial")
	var road: RefCounted = app.get_node("IndustrialLoop").get("road")
	await process_frame
	app.call("_resume")
	for frame in range(5):
		await physics_frame
	var args := OS.get_cmdline_user_args()
	app.call("set_view", args[0] if not args.is_empty() else "third")
	var start := DEER_AT - RUN_IN
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", start))
	van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var deer: Node3D = route.get("deer")
	var keeper := LaneKeeper.new(road, start)
	var last := ""
	var waited := 0
	while deer != null and String(deer.get("phase")) != "gone" and waited < 900:
		van.set("speed", SPEED)
		keeper.steer(van, LANE)
		await physics_frame
		waited += 1
		var phase := String(deer.get("phase"))
		if phase != last:
			print("SHOW: %s at frame %d" % [phase, Engine.get_frames_drawn()])
			last = phase
	keeper.release()
	waited = 0
	while waited < int(AFTER * 60.0):
		van.set("speed", SPEED)
		await physics_frame
		waited += 1
	if FileAccess.file_exists(save):
		DirAccess.remove_absolute(save)
	quit(0)
