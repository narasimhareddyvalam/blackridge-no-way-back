extends SceneTree
## Rework Plan B, Part 1, task 5 (C72, C73; docs/superpowers/plans/
## 2026-12-16-rework-b1-missions-one-two.md): Mission 2's end. Out of the compound (stage 4), the
## objectives run LOSE THEM, then GO DARK in the forest track before the viewpoint until his lights
## are off (2026-12-20: GO DARK moved from the viewpoint's lay-by to the forest track at the
## author's word), then PULL OVER AT THE BUS STOP; at the crossing's shelter, stopped, E shows the
## MISSING poster with his father's number, and reading it ends the mission, Last Run's start
## saved.

const STAGE_FOUR := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=4\n"
const VIEWPOINT := Vector3(458.48, 43.6, -114.17)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _cargo: Node
var _completed := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-poster-end-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_FOUR)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	await process_frame
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(1.0)
	_cargo = _app.get("cargo")
	_cargo.connect("drive_completed", func() -> void: _completed = true)
	await _check_dark()
	await _check_shelter()
	await _check_end()
	_finish()


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


func _check_dark() -> void:
	var first := _objective()
	_van.call("recover", _in_the_track())
	_van.set("headlights_on", true)
	await _seconds(0.5)
	var at_view := _objective()
	var presses := 0
	while bool(_van.get("headlights_on")) and presses < 4:
		await _press("headlights")
		presses += 1
		await _seconds(0.2)
	await _seconds(4.5)
	await _chase_past()
	var after := _objective()
	_check(first == "LOSE THEM" and at_view == "GO DARK" and after == "PULL OVER AT THE BUS STOP",
		"W14: out of the compound, LOSE THEM (%s), in the forest track GO DARK (%s), and with the " % [
		first, at_view] + "lights off PULL OVER AT THE BUS STOP (%s)" % after)


func _shelter() -> Vector3:
	var crossing := _app.get_node("IndustrialLoop").get("crossing") as Node3D
	return (crossing.get_node("Shelter") as Node3D).global_position


func _check_shelter() -> void:
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	var crossing := _app.get_node("IndustrialLoop").get("crossing") as Node3D
	var index := int(crossing.get("index")) + 5
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", index))
	_van.call("recover", Transform3D(basis, points[index] + basis.x + Vector3.UP * 0.1))
	for tick in range(30):
		_van.set("speed", 10.0)
		await physics_frame
	var moving_asked := _objective()
	await _press("interact")
	await _seconds(0.3)
	var moving_doc := String(_hud.call("document_text"))
	_van.call("recover", Transform3D(basis, points[index] + basis.x + Vector3.UP * 0.1))
	_hold("handbrake", true)
	await _seconds(1.0)
	var stopped_asked := _objective()
	var where := "shelter %s, van %.1f m from it, speed %.2f" % [_cargo.get("shelter"),
		_van.global_position.distance_to(_cargo.get("shelter")), absf(float(_van.get("speed")))]
	await _press("interact")
	await _seconds(0.5)
	var poster := String(_hud.call("document_text"))
	_hold("handbrake", false)
	_check(moving_asked != "LOOK AT THE POSTER" and moving_doc.is_empty()
		and stopped_asked == "LOOK AT THE POSTER" and poster.contains("MISSING")
		and poster.contains("(360) 555-0172"),
		"W15: at the shelter at speed nothing happens (%s); stopped, LOOK AT THE POSTER, and E " %
		moving_asked + "shows the MISSING poster with his father's number (%s)" % poster.replace(
		"\n", " | ").left(120) + "; %s, stopped asked %s" % [where, stopped_asked])


func _check_end() -> void:
	await _seconds(1.0)
	var saved := ConfigFile.new()
	var read := saved.load(_scratch)
	_check(_completed and read == OK and saved.get_value("save", "mission", "") == "last_run"
		and int(saved.get_value("run", "stage", -1)) == 0,
		"W16: reading it ends the mission (%s), Last Run's start saved (%s)" % [_completed,
		saved.get_value("save", "mission", "")])


func _hold(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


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


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The poster end's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("POSTER END RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)

## The chase lost at the viewpoint (spec §6.2 step 17, as test_chase.gd X5 plays it): the first SUV
## out (it spun out at the gas station), the second coming down the road from 80 m above, past
## the dark van on the widened bend; up to 25 s for PULL OVER AT THE BUS STOP.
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


## The van stopped at the forest track's hideout, nose in along the track (the SUVs' 4 s memory
## of it at the gate fades before one is sent past).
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
