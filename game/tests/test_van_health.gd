extends SceneTree
## The play screen trimmed and the van's health (the author, 2026-12-19, on the play screen:
## "remove these" of the objective's line "Freight depot, bay 2. Next: the switchbacks." and its
## distance "96 m"; "add vehicle health as well with health icon"; "make sure to add icons to make
## it obvious what it is health"; and of the help line, "it says click esc to pause menu and every
## control. what do you mean by every control? doesnt make sense"). Claude Code's design, approved
## ("go ahead with that design"): the van's health starts at 100; a crash takes 4 for each m/s of
## its impact above 2 m/s, so a parking bump takes nothing and a 50 km/h wall about half; at 0 the
## van limps at 20 km/h (15 at first; raised after the fresh review, the author's "Limp at 20 km/h")
## until it is recovered (the pause menu's Recover van, a retry or a loaded checkpoint), which
## mends it.
## V1 the line under the objective no longer gives the way ("Next: ...", "Freight depot, bay 2"):
##    each objective's title names where to go (Mission 1 opens on its first stop), and the line
##    shows only to say what to do there (an instruction); no distance beside the objective.
## V2 the help line says what Esc does in plain words ("to pause and see the controls"); no lesson
##    says "every control".
## V3 the van's health is 100 at the start; a bump under 2 m/s takes nothing; a crash takes 4 for
##    each m/s of its impact above 2 m/s (as the van reports the impact); it never goes below 0.
## V4 at 0 the van limps: driven flat out it holds 20 km/h, still fast enough for Mission 1's man to
##    step out (its MIN_STEP_SPEED); recovered, its health is 100 again and it drives faster.
## V5 the corner shows an analog speedometer in place of the number (the author: "remove the speed
##    and add a speedometer anolog with health integrated in the analog"; of the designs, "go with
##    G"): the van's health fills the dial's gap with the heart beside it, the gear and the
##    headlights' lamp shown, no number; Ethan's health bar has the heart (the author: "switch to
##    heart").

const DriveLessons = preload("res://features/ui/driving_hud/drive_lessons.gd")
const PAUSE_WORDS := "Press [ESC] at any time to pause and see the controls."
## Mission 1's first stop, named by its objective now that no line under it says "Next".
const FIRST_STOP := "DRIVE TO THE SWITCHBACKS"
const FULL := 100.0
const FROM := 2.0
const PER := 4.0
const LIMP := 20.0 / 3.6
## Mission 1's crossing: the man steps out only before a van this fast (the fresh review: a van that
## limped slower could never bring him out, and Mission 1 ended without its hit).
const NightFreight = preload("res://features/missions/night_freight/first_drive.gd")
## Open ground in the depot's yard, and the van's way across it to a wall the test puts down.
const YARD := Vector3(-8.0, 0.1, 90.0)
const WALL_AHEAD := 6.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _impacts: Array[float] = []
var _scratch := ""
## The van's health after the crash of V3, and how full its bar on the screen was then.
var _crashed_health := -1.0
var _crashed_share := -1.0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-van-health-%d.cfg" % OS.get_process_id())
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").set("checkpoint_path", _scratch)
	root.add_child(_app)
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_hud = _app.get("hud") as CanvasLayer
	await process_frame
	_app.call("_resume")
	_app.get_node("DrivingTrial").process_mode = Node.PROCESS_MODE_DISABLED
	for frame in range(10):
		await physics_frame
	_van.connect("collided", func(strength: float) -> void: _impacts.append(strength))
	_check_screen()
	_check_words()
	await _check_damage()
	await _check_limp()
	_check_icons()
	_finish()


func _check_screen() -> void:
	var detail: Variant = _hud.get("_detail") if _hud != null else null
	var distance: Variant = _hud.get("_distance") if _hud != null else null
	var title: Variant = _hud.get("_objective") if _hud != null else null
	if not (detail is Label and title is Label):
		_check(false, "V1: the objective on the play screen (no labels)")
		return
	var opening := (title as Label).text
	var opening_line := (detail as Label).is_visible_in_tree()
	_hud.call("set_objective", "DRIVE TO THE TRANSFER SHED", "")
	var hint_shown := (detail as Label).is_visible_in_tree()
	_hud.call("set_objective", "CHOCK THE WHEEL",
		"Get out and press E at the rear wheel on the driver's side.")
	var instruction_shown := (detail as Label).is_visible_in_tree()
	_hud.call("set_target", Vector3(-28.0, 0.0, 93.0), _van.global_position, _app.get_viewport()
		.get_camera_3d(), false)
	var distance_shown := distance is Label and (distance as Label).is_visible_in_tree()
	_check(opening == FIRST_STOP and not opening_line and not hint_shown and instruction_shown
		and not distance_shown, ("V1: the game opens on \"%s\" (wanted \"%s\"), no line under it "
		+ "(%s); a route's hint shown %s; an instruction shown %s; a distance beside the "
		+ "objective %s") % [opening, FIRST_STOP, not opening_line, hint_shown, instruction_shown,
		distance_shown])


func _check_words() -> void:
	var lessons: Dictionary = DriveLessons.TEXT
	var unclear: Array[String] = []
	for key: String in lessons:
		if String(lessons[key]).contains("every control"):
			unclear.append(key)
	_check(String(lessons.get("pause", "")) == PAUSE_WORDS and unclear.is_empty(), ("V2: the help "
		+ "line reads \"%s\" (wanted \"%s\"); lessons saying \"every control\": %s") % [
		lessons.get("pause", ""), PAUSE_WORDS, unclear])


## A wall across the van's way, `ahead` metres in front of it.
func _wall(ahead: float) -> StaticBody3D:
	var wall := StaticBody3D.new()
	wall.name = "TestWall"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8.0, 3.0, 0.6)
	shape.shape = box
	wall.add_child(shape)
	root.add_child(wall)
	var forward := -_van.global_basis.z
	wall.global_transform = Transform3D(_van.global_basis, _van.global_position + forward * ahead
		+ Vector3.UP * 1.5)
	return wall


## The van driven at `speed` into a wall put across its way; the impacts it reports.
func _crash(speed: float) -> Array[float]:
	var wall := _wall(WALL_AHEAD)
	await physics_frame
	_impacts.clear()
	var waited := 0
	while _impacts.is_empty() and waited < 240:
		_van.set("speed", speed)
		await physics_frame
		waited += 1
	_van.set("speed", 0.0)
	for frame in range(40):
		await physics_frame
	var seen := _impacts.duplicate()
	wall.queue_free()
	await physics_frame
	return seen


func _place() -> void:
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI / 2.0), YARD))
	for frame in range(20):
		await physics_frame


func _check_damage() -> void:
	await _place()
	var start: Variant = _van.get("health")
	if not (start is float):
		_check(false, "V3: the van's health (none)")
		return
	var bump := await _crash(1.6)
	var after_bump := float(_van.get("health"))
	await _place()
	var before := float(_van.get("health"))
	var crash := await _crash(10.0)
	var after_crash := float(_van.get("health"))
	var taken := before - after_crash
	for frame in range(3):
		await process_frame
	_crashed_health = after_crash
	_crashed_share = _bar_share()
	var wanted := 0.0
	for impact in crash:
		wanted += maxf(0.0, impact - FROM) * PER
	await _place()
	_check(absf(float(start) - FULL) < 0.01 and absf(after_bump - FULL) < 0.01 and not crash.is_empty()
		and absf(taken - wanted) <= 0.5 and wanted > 20.0, ("V3: the van's health %.1f at the "
		+ "start; after a bump (impacts %s) %.1f; a crash's impacts %s took %.1f (wanted %.1f: 4 "
		+ "for each m/s above 2)") % [float(start), bump, after_bump, crash, taken, wanted])


## Crashed again and again from where it stops (placing it would mend it), then driven.
func _check_limp() -> void:
	await _place()
	if not (_van.get("health") is float):
		_check(false, "V4: the van limps at 0 (no health)")
		return
	var crashes := 0
	while float(_van.get("health")) > 0.0 and crashes < 6:
		var set_health := float(_van.get("health"))
		await _crash(16.0)
		crashes += 1
		if float(_van.get("health")) >= set_health:
			break
	var floor_health := float(_van.get("health"))
	var limping := await _flat_out()
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI / 2.0), YARD))
	var mended := float(_van.get("health"))
	for frame in range(20):
		await physics_frame
	var running := await _flat_out()
	_check(absf(floor_health) < 0.01 and limping <= LIMP + 0.15 and limping >= LIMP - 1.0
		and limping >= NightFreight.MIN_STEP_SPEED and absf(mended - FULL) < 0.01
		and running > LIMP + 1.0, ("V4: after %d crashes its health %.1f, driven flat out it holds "
		+ "%.2f m/s (20 km/h is %.2f; Mission 1's man steps out from %.2f); recovered, %.1f, and flat "
		+ "out %.2f m/s") % [crashes, floor_health, limping, LIMP, NightFreight.MIN_STEP_SPEED,
		mended, running])


## The van's fastest speed (m/s) over 4 s with the accelerator held down.
func _flat_out() -> float:
	var fastest := 0.0
	Input.action_press("accelerate")
	for frame in range(240):
		await physics_frame
		fastest = maxf(fastest, float(_van.get("actual_speed")))
	Input.action_release("accelerate")
	for frame in range(90):
		await physics_frame
	return fastest


## How much of the dial's gap the van's health fills, as the gauge draws it.
func _bar_share() -> float:
	var gauge := _hud.find_child("VanGauge", true, false) as Control
	return float(gauge.call("health_share")) if gauge != null and gauge.has_method("health_share") \
		else -1.0


func _check_icons() -> void:
	var notes: Array[String] = []
	var readout := _hud.find_child("DriveReadout", true, false) as Control
	var gauge := _hud.find_child("VanGauge", true, false) as Control
	var heart := _hud.find_child("GaugeHeart", true, false) as Control
	var cross := _hud.find_child("HealthIcon", true, false) as Control
	if readout == null or gauge == null:
		notes.append("no dial in the corner (readout %s, gauge %s)" % [readout != null, gauge != null])
	else:
		if not readout.is_ancestor_of(gauge):
			notes.append("the dial is not the corner's")
		if heart == null or not gauge.is_ancestor_of(heart) or String(heart.get("kind")) != "heart":
			notes.append("the dial has no heart")
		if absf(_crashed_share - _crashed_health / FULL) > 0.03:
			notes.append("the gap filled %.2f for a health of %.1f" % [_crashed_share,
				_crashed_health])
		var numbers: Array[String] = []
		for found in readout.find_children("*", "Label", true, false):
			if (found as Label).is_visible_in_tree() and (found as Label).text.strip_edges().is_valid_int():
				numbers.append((found as Label).text)
		if not numbers.is_empty():
			notes.append("a number still shown (%s)" % ", ".join(numbers))
		if String(gauge.get("gear")) != "D" or String(gauge.get("beams")) != "low":
			notes.append("gear %s, lamp %s (wanted D, low beam)" % [gauge.get("gear"),
				gauge.get("beams")])
	if cross == null or String(cross.get("kind")) != "heart":
		notes.append("Ethan's health bar has no heart")
	var said := ("the van's health fills the dial's gap (%.2f for %.1f) with the heart, the gear "
		+ "and the low-beam lamp shown, no number; the heart by Ethan's bar") % [_crashed_share,
		_crashed_health]
	_check(notes.is_empty(), "V5: the corner's analog dial (G): %s" % ("; ".join(notes)
		if not notes.is_empty() else said))


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	print("VAN HEALTH RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
