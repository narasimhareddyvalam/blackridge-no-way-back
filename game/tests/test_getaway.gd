extends SceneTree
## Mission 2's getaway and its ending, re-pinned for the rework (C72, C73; design §6.2): on Mission
## 2's stage 4 save (out of the compound): LOSE THEM; in the forest track before the viewpoint GO
## DARK (2026-12-20: GO DARK moved from the viewpoint's lay-by to the forest track at the author's
## word), and with the lights off, once the chase has passed and lost him (Plan C part 3), PULL OVER
## AT THE BUS STOP; passing
## the crossing's shelter at speed does not end the mission;
## stopped there with the poster read it ends as Mission 1 does, the cab quiet, the screen fading to
## black with no title (C04), and the save holds Mission 3's start (#359).

const STAGE_FOUR := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=4\n"
const VIEWPOINT := Vector3(458.48, 43.6, -114.17)
const STOP_WITHIN := 12.0
## Long enough after the van leaves the gate (where the SUVs saw it) for their memory of it (the
## pursuer's MEMORY, 4 s) to fade, so what they know at the track is new.
const MEMORY_FRAMES := 270

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-getaway-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_app.call("_begin")
	await _frames(20)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	var white := (_van.get_node("VanPresentation").call("paint") as Color).is_equal_approx(
		Color.WHITE)
	_check(_objective() == "LOSE THEM" and bool(_van.get("occupied")) and white
		and not bool(_van.get("sealed")), ("G1: out of the compound, in his van, white, its seal "
		+ "cut at the warehouse's door (the Plan B review's C1): LOSE THEM (%s)") % _objective())
	_van.call("recover", _in_the_track())
	_van.set("headlights_on", true)
	await _frames(20)
	var go_dark := _objective() == "GO DARK"
	var presses := 0
	while bool(_van.get("headlights_on")) and presses < 4:
		await _press("headlights")
		presses += 1
		await _frames(10)
	await _frames(MEMORY_FRAMES)
	await _chase_past()
	_check(go_dark and _objective() == "PULL OVER AT THE BUS STOP", ("G2: deep in the forest "
		+ "track, GO DARK; the lights off, PULL OVER AT THE BUS STOP (%s)") % _objective())
	var crossing := _app.get_node("IndustrialLoop").get("crossing") as Node3D
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	var points: PackedVector3Array = road.points
	var shelter := (crossing.get_node("Shelter") as Node3D).global_position
	var at_index := int(crossing.get("index")) + 5
	var basis := Basis(Vector3.UP, road.call("heading_at", at_index - 30))
	_van.call("recover", Transform3D(basis, points[at_index - 30] + basis.x + Vector3.UP * 0.1))
	await _frames(10)
	var keeper: RefCounted = preload("res://tests/lane_keeper.gd").new(road, at_index - 30)
	var passed := false
	var ended_at_speed := false
	var waited := 0.0
	while waited < 25.0:
		_van.set("speed", 9.0)
		keeper.call("steer", _van, 1.0)
		await physics_frame
		waited += 1.0 / 60.0
		if _van.global_position.distance_to(shelter) < STOP_WITHIN \
				and absf(float(_van.get("speed"))) > 3.0:
			passed = true
		ended_at_speed = ended_at_speed or bool(_app.get("_ending"))
		if passed and _van.global_position.distance_to(shelter) > STOP_WITHIN + 3.0:
			break
	keeper.call("release")
	_van.set("speed", 0.0)
	_check(passed and not ended_at_speed, ("G3: driving past the shelter at speed does not end "
		+ "the mission (passed %s, ended %s)") % [passed, ended_at_speed])
	basis = Basis(Vector3.UP, road.call("heading_at", at_index))
	_van.call("recover", Transform3D(basis, points[at_index] + basis.x + Vector3.UP * 0.1))
	Input.action_press("handbrake")
	await _frames(30)
	await _press("interact")
	var ending := false
	var cinematic := false
	waited = 0.0
	while waited < 5.0 and not ending:
		await physics_frame
		waited += 1.0 / 60.0
		ending = bool(_app.get("_ending"))
	await _frames(5)
	cinematic = not (_hud.get("_objective") as Label).is_visible_in_tree()
	var quiet := not bool(_van.get("engine_on"))
	var saved := ConfigFile.new()
	saved.load(_scratch)
	var stage: int = saved.get_value("run", "stage", -1)
	var mission: String = saved.get_value("save", "mission", "")
	_check(ending and cinematic and quiet and mission == "last_run" and stage == 0,
		("G4: stopped at the shelter, the poster read, the mission ends as Mission 1's: the HUD gone (%s), the engine off "
		+ "(%s); the save holds Mission 3's start (%s, stage %d)") % [cinematic, quiet,
		mission, stage])
	var titled := false
	waited = 0.0
	while waited < 20.0 and not titled:
		await process_frame
		waited += 1.0 / 60.0
		titled = bool(_app.get("_on_title"))
	var said := ""
	var cutscene := _app.get("cutscene") as Node
	if cutscene != null:
		said = " ".join(cutscene.call("all_texts"))
	Input.action_release("handbrake")
	_check(titled and not said.contains("BLACKRIDGE: NO WAY BACK"), ("G5: then black, and back "
		+ "to the title screen, with no title card on the way (title %s)") % titled)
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


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("GETAWAY RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)

## The chase lost at the forest track (spec §6.2 step 17, as test_chase.gd X5 plays it): the first
## SUV out (it spun out at the gas station), the second coming up the road from 80 m back, past
## the track where the van stands dark; up to 25 s for PULL OVER AT THE BUS STOP.
func _chase_past() -> void:
	var chasers: Array = (_app.get("cargo") as Node).get("pursuers")
	if chasers.size() == 2:
		(chasers[0] as Node).set("out", true)
		var tail := chasers[1] as Node
		tail.set("_joining", false)
		tail.set("_dir", -1)
		var mouth: int = (_app.get_node("IndustrialLoop").get("forest_track") as Node3D).get(
			"MOUTH_SAMPLE")
		tail.set("distance", (mouth + 40) * 2.0)
		tail.set("speed", 15.0)
	var time := 0.0
	while time < 25.0 and _objective() != "PULL OVER AT THE BUS STOP":
		await physics_frame
		time += 1.0 / 60.0


## The van stopped at the forest track's hideout, nose in along the track.
func _in_the_track() -> Transform3D:
	var track := _app.get_node("IndustrialLoop").get("forest_track") as Node3D
	var line: PackedVector3Array = track.get("centre_line")
	var hideout: Vector3 = track.get("hideout")
	var index := 0
	for at in range(line.size()):
		if line[at].distance_to(hideout) < line[index].distance_to(hideout):
			index = at
	var ahead := line[mini(index + 1, line.size() - 1)] - line[maxi(index - 1, 0)]
	ahead.y = 0.0
	return Transform3D(Basis.looking_at(ahead.normalized(), Vector3.UP), hideout
		+ Vector3.UP * 0.3)
