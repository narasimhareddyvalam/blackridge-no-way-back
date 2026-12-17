extends SceneTree

## Plays Mission 1's hit and the shelter camera's footage of it in a real window, for a look (rework
## Plan E part 6). The van is set 60 m before the crossing and driven into the man at 40 km/h in
## third person; then the game plays its own replay, Ethan's shock and "DRIVE.". It quits a few
## seconds after "DRIVE.", printing when the footage began and ended (in drawn frames).
## Usage, from the repository root, Movie Maker recording it:
##   HOME=$PWD/.scratch-home Godot --path game --resolution 1280x720 --fixed-fps 30 \
##     --write-movie <out.avi> --script ../tools/tests/show_replay.gd

const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const RUN_IN := 30
const LANE := 1.0
const KMH := 40.0
const AFTER := 3.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save := OS.get_temp_dir().path_join("blackridge-show-replay.cfg")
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
	await physics_frame
	app.call("set_view", "third")
	route.set("stage", Mission.ENCOUNTER_STAGE)
	route.call("_spawn_pedestrian")
	var man: Node3D = route.get("pedestrian")
	var crossing: Node3D = route.get("crossing")
	var start := int(crossing.get("index")) - RUN_IN
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", start))
	van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var keeper := LaneKeeper.new(road, start)
	var waited := 0
	while not bool(man.get("hit")) and waited < 900:
		van.set("speed", KMH / 3.6)
		keeper.steer(van, LANE)
		await physics_frame
		waited += 1
	keeper.release()
	print("SHOW: the hit at frame %d" % Engine.get_frames_drawn())
	var cutscene: Node = app.get("cutscene")
	var footage := false
	waited = 0
	while not bool(route.get("fleeing")) and waited < 1800:
		await physics_frame
		waited += 1
		var playing := bool(cutscene.get("playing"))
		var name := String((cutscene.call("shot_names") as Array)[int(cutscene.get("shot"))]) \
			if playing else ""
		if name == "shelter_camera" and not footage:
			footage = true
			print("SHOW: the footage began at frame %d" % Engine.get_frames_drawn())
		elif footage and name != "shelter_camera":
			footage = false
			print("SHOW: the footage ended at frame %d" % Engine.get_frames_drawn())
	print("SHOW: DRIVE. at frame %d" % Engine.get_frames_drawn())
	await create_timer(AFTER).timeout
	if FileAccess.file_exists(save):
		DirAccess.remove_absolute(save)
	quit(0)
