extends SceneTree
## The van's neutral (the author, 2026-12-19, of the gear on dial G: "lets do this with N as well.
## N is for netural", then, asked when N should light, "A real neutral on Q"). Q moves the lever
## one notch, as on a real automatic's R N D: D to N to R, then R to N to D.
## G1 from D, Q gives N, then R, then N, then D, the van standing still, each notch heard once; the
##    van names its gear by the letter.
## G2 in N the engine drives nothing: standing in N, the accelerator moves the van no more than
##    standing without it, where in D it drives off; shifted from D to N at about 40 km/h the van
##    rolls on at its speed and slows, where in D it gains.
## G3 R only from a stop: rolling in N, Q gives D again, not R; stopped in N, it gives R.
## G4 the dial reads the lever: R, N and D side by side under KM/H, centred on the dial and above
##    the heart, the one in use lit (D amber, N white, R red) and the others dark grey; the
##    corner's reading ends in the letter.
## G5 the controls card names the lever's three places on Q, and Mission 2's two instructions for
##    backing onto the bays say to press Q until R lights, no longer "Q for reverse".
## G6 a gear against the way the van rolls needs a stop: backing up in R, Q gives N, then R again
##    while it still rolls back, never D (as Q never flipped D and R while moving before N came).
## G7 in N the engine turns free of the wheels: standing, the accelerator lifts its pitch from
##    idle and, let go, it falls back; shifted into N at 40 km/h it falls to idle while the van
##    rolls on, where in D it rises with the road speed.

const START := 1000
const LANE := 1.0
const CRUISE := 40.0 / 3.6
const LIT := {"R": Color("ff5a4f"), "N": Color("e2e5df"), "D": Color("ffb347")}
const DARK := Color("4a5156")

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
var _road: RefCounted
var _heard: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-neutral-gear-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	_road = _app.get_node("IndustrialLoop").get("road")
	_van.connect("gear_changed", _on_gear_changed)
	await process_frame
	_app.call("_resume")
	await _ticks(5)
	await _check_lever()
	await _check_free_roll()
	await _check_reverse_from_stop()
	await _check_dial()
	_check_controls_card()
	await _check_against_the_roll()
	await _check_engine()
	_finish()


func _check_lever() -> void:
	await _recover()
	var heard := _heard
	var seen: Array = []
	for press in range(4):
		await _press("change_gear")
		await _ticks(3)
		seen.append("%d %s" % [int(_van.get("gear")), _letter()])
	_check(seen == ["0 N", "-1 R", "0 N", "1 D"] and _heard - heard == 4,
		("G1: from D, Q gives N, then R, then N, then D, the van standing still, each notch heard "
		+ "once (%s; heard %d)") % [", ".join(seen), _heard - heard])


func _check_free_roll() -> void:
	var neutral_pushed := await _stand(0, true)
	var neutral_alone := await _stand(0, false)
	var drive_pushed := await _stand(1, true)
	var drive := await _roll(false)
	var neutral := await _roll(true)
	_check(absf(neutral_pushed - neutral_alone) < 0.05 and drive_pushed > 2.0
		and neutral[1] >= neutral[0] * 0.95 and neutral[2] < neutral[0] - 0.3
		and drive[2] > neutral[2] + 1.0,
		("G2: standing in N the accelerator moves the van %.3f m, without it %.3f m, in D %.2f m; "
		+ "from D to N at %.1f km/h it rolls on at %.1f and slows to %.1f km/h in 2 s with the "
		+ "accelerator held, where in D it reaches %.1f") % [neutral_pushed, neutral_alone,
		drive_pushed, neutral[0] * 3.6, neutral[1] * 3.6, neutral[2] * 3.6, drive[2] * 3.6])


func _check_reverse_from_stop() -> void:
	await _recover()
	await _cruise(20.0 / 3.6, 30)
	await _press("change_gear")
	await _ticks(3)
	var rolling_in := _letter()
	await _press("change_gear")
	await _ticks(3)
	var rolling_next := _letter()
	_van.set("speed", 0.0)
	await _ticks(30)
	await _press("change_gear")
	await _ticks(3)
	var stopped_in := _letter()
	await _press("change_gear")
	await _ticks(3)
	var stopped_next := _letter()
	_check(rolling_in == "N" and rolling_next == "D" and stopped_in == "N"
		and stopped_next == "R",
		("G3: rolling at 20 km/h Q gives %s, then %s (not R); stopped, Q gives %s, then %s")
		% [rolling_in, rolling_next, stopped_in, stopped_next])


func _check_dial() -> void:
	await _recover()
	var gauge := _hud.find_child("VanGauge", true, false) as Control
	var heart := gauge.find_child("GaugeHeart", true, false) as Control if gauge != null else null
	var drawn := gauge != null and gauge.has_method("gear_colour") and gauge.has_method("gear_spot")
	var right := drawn and heart != null
	var seen: Array = []
	for letter in ["D", "N", "R"]:
		await _gear_to({"D": 1, "N": 0, "R": -1}[letter])
		await _ticks(3)
		var read := String(_hud.call("drive_readout"))
		seen.append("%s: dial %s, read \"%s\"" % [letter, gauge.get("gear") if gauge else "-",
			read])
		right = right and gauge.get("gear") == letter and read.ends_with("  " + letter)
		if not drawn:
			continue
		for other in ["R", "N", "D"]:
			var colour: Color = gauge.call("gear_colour", other)
			right = right and colour.is_equal_approx(LIT[other] if other == letter else DARK)
	var spots: Array = []
	if drawn:
		for letter in ["R", "N", "D"]:
			spots.append(gauge.call("gear_spot", letter))
		var middle := gauge.size / 2.0
		right = right and spots[0].x < spots[1].x and spots[1].x < spots[2].x
		right = right and absf(spots[1].x - middle.x) < 1.0
		right = right and absf(spots[0].y - spots[1].y) < 0.5
		right = right and absf(spots[2].y - spots[1].y) < 0.5
		right = right and spots[1].y > middle.y and spots[1].y < heart.position.y - 8.0
	_check(right, ("G4: the dial reads the lever, R N D left to right under KM/H, centred, above "
		+ "the heart, the one in use lit and the others dark (%s; letters at %s; heart's top %s)")
		% ["; ".join(seen), spots, heart.position.y if heart != null else -1.0])
	await _gear_to(1)


func _check_controls_card() -> void:
	var menu := load("res://features/ui/menus/front_menu.gd") as Script
	var controls: Array = menu.get_script_constant_map().get("CONTROLS", [])
	var said := ""
	for row in controls:
		if row[0] == "Q":
			said = row[1]
	var words := said.replace(",", " ").replace(":", " ").split(" ", false)
	var cargo := FileAccess.get_file_as_string(
		"res://features/missions/the_wrong_cargo/the_wrong_cargo.gd")
	var told := cargo.count("Q until R lights")
	_check("D" in words and "N" in words and "R" in words and told == 2
		and not cargo.contains("Q for reverse"),
		("G5: the controls card names the lever's places on Q (\"%s\"); Mission 2's bay "
		+ "instructions say \"Q until R lights\" %d times of 2, \"Q for reverse\" %s")
		% [said, told, "still there" if cargo.contains("Q for reverse") else "gone"])


func _check_against_the_roll() -> void:
	await _recover()
	await _gear_to(-1)
	Input.action_press("accelerate")
	await _ticks(45)
	Input.action_release("accelerate")
	var backing: float = _van.get("speed")
	await _press("change_gear")
	await _ticks(3)
	var first := _letter()
	await _press("change_gear")
	await _ticks(3)
	var second := _letter()
	var rolling: float = _van.get("speed")
	Input.action_press("brake")
	await _ticks(60)
	Input.action_release("brake")
	await _gear_to(1)
	_check(backing < -1.0 and rolling < -0.4 and first == "N" and second == "R",
		("G6: backing up at %.1f km/h, Q gives %s, then %s while the van still rolls back at "
		+ "%.1f km/h (never D)") % [-backing * 3.6, first, second, -rolling * 3.6])


func _check_engine() -> void:
	var audio: Node = _app.get("_audio")
	var engine := audio.get("_engine") as AudioStreamPlayer if audio != null else null
	if engine == null:
		_check(false, "G7: the engine's sound is there")
		return
	await _recover()
	await _gear_to(0)
	await _ticks(60)
	var idle := engine.pitch_scale
	Input.action_press("accelerate")
	await _ticks(60)
	var revved := engine.pitch_scale
	Input.action_release("accelerate")
	await _ticks(120)
	var settled := engine.pitch_scale
	await _recover()
	await _cruise(CRUISE, 60)
	var in_drive := engine.pitch_scale
	await _press("change_gear")
	await _ticks(90)
	var coasting := engine.pitch_scale
	var rolling: float = _van.get("speed")
	_van.set("speed", 0.0)
	await _ticks(20)
	await _gear_to(1)
	_check(revved > idle + 0.25 and absf(settled - idle) < 0.03 and in_drive > idle + 0.4
		and absf(coasting - idle) < 0.05 and rolling > 25.0 / 3.6,
		("G7: in N the engine's pitch %.2f at idle rises to %.2f with the accelerator and falls "
		+ "back to %.2f; at 40 km/h in D it is %.2f, and shifted into N it falls to %.2f while "
		+ "the van rolls on at %.1f km/h") % [idle, revved, settled, in_drive, coasting,
		rolling * 3.6])


## Standing at the start in `gear`, how far the van goes in 2 s, the accelerator held or not.
func _stand(gear: int, pushed: bool) -> float:
	await _recover()
	await _gear_to(gear)
	var from := _van.global_position
	if pushed:
		Input.action_press("accelerate")
	await _ticks(120)
	Input.action_release("accelerate")
	var moved := _van.global_position - from
	_van.set("speed", 0.0)
	return Vector2(moved.x, moved.z).length()


## At 40 km/h in D, then on in D or shifted to N, the accelerator held 2 s: its speed before the
## shift, just after it and at the end (m/s).
func _roll(neutral: bool) -> Array:
	await _recover()
	var keeper: RefCounted = await _cruise(CRUISE, 60)
	var before: float = _van.get("speed")
	if neutral:
		await _press("change_gear")
	await _ticks(2)
	var after_shift: float = _van.get("speed")
	Input.action_press("accelerate")
	for tick in range(120):
		keeper.call("steer", _van, LANE)
		await physics_frame
	Input.action_release("accelerate")
	keeper.call("release")
	var end: float = _van.get("speed")
	_van.set("speed", 0.0)
	await _ticks(20)
	return [before, after_shift, end]


func _cruise(speed: float, ticks: int) -> RefCounted:
	var keeper: RefCounted = preload("res://tests/lane_keeper.gd").new(_road, START)
	for tick in range(ticks):
		_van.set("speed", speed)
		keeper.call("steer", _van, LANE)
		await physics_frame
	keeper.call("release")
	return keeper


func _recover() -> void:
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", START))
	_van.call("recover", Transform3D(basis, points[START] + basis.x * LANE + Vector3.UP * 0.1))
	await _ticks(20)


func _gear_to(gear: int) -> void:
	for press in range(3):
		if int(_van.get("gear")) == gear:
			return
		await _press("change_gear")
		await _ticks(3)


func _letter() -> String:
	return String(_van.call("gear_letter")) if _van.has_method("gear_letter") else "<none>"


func _on_gear_changed() -> void:
	_heard += 1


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


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The neutral's checks finish within 240 s")
	_finish()


func _finish() -> void:
	print("NEUTRAL GEAR RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
