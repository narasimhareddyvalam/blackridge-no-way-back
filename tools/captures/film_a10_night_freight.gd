extends SceneTree
## Mission 1, Night Freight, and the save and Continue, filmed as played for Assignment 10's
## walkthrough film (youtube/claude-liam-blackridge-walkthrough/SCRIPT.md, beats 1.1 to 1.6).
## Each take plays through the real controls only: `film_kit.gd`'s primitives and Input actions
## (W, S, A and D held as analog actions, E, T, Q, Enter; the view turned as a mouse turns it). It
## reads the game's state to choose its keys, as a player watches the screen, and never sets
## anything in the game, moves anyone or calls a method that changes the game's state.
##   -- t1  From launch: the title by keyboard (Down and Up through it, SETTINGS, the Master volume
##          down and back up with Left and Right, the CONTROLS tab, Esc back), NEW GAME (Enter); the
##          opening in full; the run sheet by the office door (E, read, E); the walk to the van (W);
##          E by its door (the boarding clip); out of the yard behind the van (its exhaust, the
##          lamps' rain), the doe in the lights (the brake); B for the driver's seat: V to fast
##          wipers, L through high to off (the dash's night dimming goes) and back on to low; Maya's
##          call left to ring a few seconds on the dash, then T; one hard stop on the straight past
##          the first hairpin (the roof's water spills onto the glass); Esc to pause, its SETTINGS'
##          CONTROLS tab, Esc and RESUME; B back behind the van, on to the switchbacks' checkpoint.
##   -- t1b (optional, between t1 and t2) From the checkpoint at the switchbacks (stage 1, STOP AT
##          THE VIEWPOINT): up the hairpins, pulled over on the viewpoint's widened bend and stopped
##          (the valley's moment plays, the camera out over the valley), then on over the pass to
##          its checkpoint, where t2 begins.
##   -- t2  From the checkpoint at the pass (stage 3, DRIVE DOWN THE DESCENT): down to the crossing
##          at about 40 km/h in lane; the oncoming van; the man on the crossing, the brake held as
##          the game locks the wheels; the hit as the game scripts it, the bus shelter camera's
##          footage and the shock; then DRIVE.: backed off and round him (Q to R and back to D), on
##          to the descent's checkpoint.
##   -- t3  From the descent's checkpoint as the game wrote it in t2's dry run (the hit's state
##          saved with it): to the depot's bay 2, the bay-two shots, the crossing at night (the
##          watcher), the title screen. The progress file it leaves is t4's.
##   -- t4  Save and Continue: launched with the progress file Mission 1's end left (Mission 2 at
##          its start): Continue on the title (Enter), Mission 2's opening (DAYS LATER).
## A second argument names a save file to start from instead of the take's own (t2 to t4).
## Every key is printed as an INPUT line with the physics frame, notable events as FILM lines;
## `film_labels.gd` prints STATE lines for the corner labels; the last line is RESULT ok or
## RESULT FAILED: <why>, quitting 0 or 1.
## Run windowed with Movie Maker from an isolated copy of game/, with an empty HOME:
##   HOME=<empty> Godot --path <copy of game> --fixed-fps 30 --write-movie <absolute .avi> \
##     --script <absolute path of this file> -- <t1|t2|t3|t4>
## A headless dry run (no --write-movie) checks that the take reaches its end:
##   HOME=$(mktemp -d) Godot --headless --path game --fixed-fps 30 \
##     --script ../tools/captures/film_a10_night_freight.gd -- t1

const Kit = preload("film_kit.gd")
const Labels = preload("film_labels.gd")
const LIMIT := 900.0
## The game's own checkpoints at the switchbacks (stage 1, STOP AT THE VIEWPOINT) and at the pass
## (stage 3, DRIVE DOWN THE DESCENT), as Mission 1 writes them.
const SWITCHBACKS_SAVE := "[save]\nversion=2\nmission=\"night_freight\"\n\n[drive]\nstage=1\n"
const PASS_SAVE := "[save]\nversion=2\nmission=\"night_freight\"\n\n[drive]\nstage=3\n"
## The descent's checkpoint as the game wrote it after the hit in t2's dry run
## (logs/a10/films/dryrun/night_freight_t2_descent.cfg): stage 4, the van's place, the man's body
## as it lay and the windshield's crack.
const DESCENT_SAVE := "[save]\n" \
	+ "\n" \
	+ "version=2\n" \
	+ "mission=\"night_freight\"\n" \
	+ "\n" \
	+ "[drive]\n" \
	+ "\n" \
	+ "stage=4\n" \
	+ "recovery=Transform3D(-0.8866749, 0, -0.46239334, 0, 1, 0, 0.46239334, 0, -0.8866749," \
	+ " -20.05, 25.08, -50.67)\n" \
	+ "body=Array[Transform3D]([Transform3D(-0.11990085, -0.8563166, 0.5023402, 0.007211362" \
	+ "5, 0.5052259, 0.86295706, -0.99275976, 0.10709182, -0.054401804, 50.30447, 31.599966" \
	+ ", -80.26718), Transform3D(0.36207214, -0.8755644, -0.31982923, 0.22498842, -0.250878" \
	+ "42, 0.9415096, -0.90459055, -0.4128522, 0.10615575, 50.03586, 31.590166, -80.33947)," \
	+ " Transform3D(-0.08859227, -0.41346446, -0.90620005, -0.03094977, -0.90819544, 0.4174" \
	+ "0057, -0.99558705, 0.06502515, 0.067662455, 49.711082, 31.607523, -80.41874), Transf" \
	+ "orm3D(-0.72709256, 0.6767252, 0.11566963, -0.6790855, -0.6841572, -0.26602983, -0.10" \
	+ "089288, -0.27197787, 0.95699984, 50.08652, 31.589176, -80.59587), Transform3D(0.1110" \
	+ "30996, 0.98965013, -0.09091112, -0.96873933, 0.0873554, -0.23219195, -0.22184719, 0." \
	+ "11384969, 0.96841216, 50.286514, 31.514088, -80.61694), Transform3D(0.4581738, 0.859" \
	+ "43663, 0.2268159, 0.76655746, -0.25287372, -0.590292, -0.44996276, 0.4443237, -0.774" \
	+ "6677, 49.94948, 31.517494, -80.15143), Transform3D(0.012793387, 0.9853485, 0.1700726" \
	+ "4, 0.8098347, 0.0895567, -0.57978225, -0.58651865, 0.1451481, -0.7968237, 50.171974," \
	+ " 31.497478, -80.07901), Transform3D(0.0658747, 0.99207777, -0.10696846, 0.51860535, " \
	+ "0.05754504, 0.8530751, 0.8524723, -0.11167048, -0.51070607, 50.55162, 31.5812, -80.3" \
	+ "9434), Transform3D(0.038113493, 0.99550337, -0.0867209, 0.5274298, 0.05366994, 0.847" \
	+ "90176, 0.8487433, -0.07805568, -0.52301264, 50.96005, 31.604212, -80.43352), Transfo" \
	+ "rm3D(0.35798967, 0.9112695, -0.20354702, 0.3959418, 0.049271863, 0.9169528, 0.845620" \
	+ "2, -0.4088524, -0.34317082, 50.55759, 31.578112, -80.26305), Transform3D(0.38376543," \
	+ " 0.9020415, -0.19759886, 0.3876549, 0.036842503, 0.921068, 0.83812165, -0.43007421, " \
	+ "-0.3355419, 50.93086, 31.59616, -80.435265)])\n" \
	+ "crack={\n" \
	+ "\"amount\": 1.0,\n" \
	+ "\"point\": Vector2(0.50000006, -0.42),\n" \
	+ "\"seed\": 76.56355361938472\n" \
	+ "}\n"
## The progress file Mission 1's end left in t3's dry run
## (logs/a10/films/dryrun/night_freight_t3_end.cfg): Mission 2 at its start, its opening to play.
const MISSION_TWO_SAVE := "[save]\n" \
	+ "\n" \
	+ "version=2\n" \
	+ "mission=\"the_wrong_cargo\"\n" \
	+ "\n" \
	+ "[cargo]\n" \
	+ "\n" \
	+ "stage=0\n" \
	+ "opening=true\n"
const KMH := 3.6
## The hill road's pace and the crossing's run-in (the playthrough's and the hit's tests', 40 km/h).
const CRUISE := 12.5
const RUN_IN := 40.0 / KMH
## The lane's offset right of the road's middle where no traffic comes (t1, t1b, t3): the van,
## 2.0 m wide, on the 4.5 m road's right half, its right side clear of the roadside's edge (the
## kit's 1.5 m brushed the roadside's barriers on the hairpins). t2 keeps the kit's lane, clear of
## the oncoming van (its near side 0.4 m left of the middle on the straight).
const NARROW_LANE := 1.0
## Where the run's checkpoints are on the loop road (first_drive.gd's TARGETS, nearest samples).
const SWITCHBACKS := 266
const VIEWPOINT := 404
const PASS := 561
const DESCENT := 833
## The van's front, ahead of its middle (first_drive.gd's BUMPER_AHEAD), and its box's half
## width and half length (freight_van.tscn's collision box, 2.0 by 5.533 m).
const BUMPER := 2.52
const VAN_HALF_WIDTH := 1.0
const VAN_HALF_LENGTH := 2.77
## The driver's side of the van, a step out and ahead of its door, where he walks to (van space).
const DOOR_SIDE := Vector3(-2.6, 0.0, -2.4)
## Bay 2 at the depot (first_drive.gd's TARGETS[4], its lines at x -34 and -22 from z 87 to 99):
## in from the hill road's westbound lane, left through the driveway (x -37 to -19), nose in.
const INTO_BAY: Array[Vector3] = [Vector3(-19.5, 0.0, 70.6), Vector3(-25.0, 0.0, 76.0),
	Vector3(-27.6, 0.0, 83.0), Vector3(-28.0, 0.0, 92.6)]
const TURN_IN := 1029
## t1's beats: how long it drives behind the van before B (its exhaust, the lamps' rain), how long
## the call rings on the dash before T, and the straight past the first hairpin (samples 172 to
## 228, bending under 0.13 rad over 36 m, climbing 8.3%) where it stops hard from over 35 km/h
## (the roof's water spills from 8 m/s; van_particles.gd).
const BEHIND_THE_VAN := 16.0
const RING_BEFORE_ANSWER := 3.0
const HARD_STOP_FROM := 186
const HARD_STOP_TO := 226
const HARD_STOP_SPEED := 35.5 / KMH
## The help box's lessons a player at the wheel follows (drive_lessons.gd's words): its key's action
## and the INPUT line.
const HELP_KEYS := {
	"L for the high beams": ["headlights", "L (the high beams, as the help box says)"],
	"V to change the wipers": ["wipers", "V (the wipers faster, as the help box says)"],
}

var kit: Kit
var app: Node3D
var route: Node
var hud: CanvasLayer
var cutscene: Node
var _take := "t1"
var _progress := ""
var _failure := ""
var _start_frame := 0
var _seen := {}
var _shot := -1
var _shots_list: Array = []
var _texts := 0
var _clearance := INF
var _shots_seen: Array[String] = []
var _answer_calls := false
var _answering := false
var _call_connected := false
var _call_lines := 0
var _call_ended_frame := -1
var _deer_braked := false
var _brake_when_locked := false
var _lock_logged := false
var _helped := {}
var _bumps := 0
var _beats := {}
var _flicks_at_cockpit := 0
var _finished := false


func _initialize() -> void:
	call_deferred("_run")


func _log(text: String) -> void:
	print("FILM %6d  %s" % [Engine.get_physics_frames(), text])


func _input(what: String) -> void:
	print("INPUT %6d  %s" % [Engine.get_physics_frames(), what])


func _fail(why: String) -> void:
	if _failure.is_empty():
		_failure = why
	_log("FAILED: %s" % why)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_take = args[0] if not args.is_empty() else "t1"
	_progress = OS.get_user_data_dir().path_join("film_a10_night_freight.cfg")
	if FileAccess.file_exists(_progress):
		DirAccess.remove_absolute(_progress)
	var save: String = {"t1b": SWITCHBACKS_SAVE, "t2": PASS_SAVE, "t3": DESCENT_SAVE,
		"t4": MISSION_TWO_SAVE}.get(_take, "")
	if args.size() > 1:
		save = FileAccess.get_file_as_string(args[1])
	if _take != "t1" and save.is_empty():
		print("RESULT FAILED: no save to start take %s from" % _take)
		quit(1)
		return
	if not save.is_empty():
		var file := FileAccess.open(_progress, FileAccess.WRITE)
		file.store_string(save)
		file.close()
	create_timer(LIMIT, true, false, true).timeout.connect(func() -> void:
		_fail("the take ran out of time (%.0f s)" % LIMIT)
		_finish())
	app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").checkpoint_path = _progress
	root.add_child(app)
	root.add_child(Labels.new(app))
	await process_frame
	await process_frame
	kit = Kit.new(self, app)
	route = app.get_node("DrivingTrial")
	hud = app.get("hud") as CanvasLayer
	cutscene = app.get("cutscene") as Node
	_start_frame = Engine.get_physics_frames()
	_listen()
	physics_frame.connect(_watch)
	_log("take %s from %s" % [_take, "no save (a new game)" if save.is_empty()
		else "the save: " + save.replace("\n", " ").left(100)])
	match _take:
		"t1":
			await _new_game()
		"t1b":
			await _viewpoint()
		"t2":
			await _crossing()
		"t3":
			await _bay_two()
		"t4":
			await _continue_mission_two()
		_:
			_fail("no take named %s" % _take)
	_finish()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	if kit != null:
		kit.release()
	var frames := Engine.get_physics_frames() - _start_frame
	var health := float(kit.van.get("health")) if kit != null else -1.0
	_log("take %s over: %d physics frames, %.1f s of game time; the van bumped %d times, its "
		% [_take, frames, frames / float(Engine.physics_ticks_per_second), _bumps]
		+ "health %.0f" % health)
	if _failure.is_empty():
		print("RESULT ok")
		quit(0)
	else:
		print("RESULT FAILED: %s" % _failure)
		quit(1)


## t1: the title by keyboard, New game, the opening, the run sheet, the van, the hill road with the
## cockpit's switches, Maya's call, a hard stop, a pause, and on to the switchbacks.
func _new_game() -> void:
	if not await _title_by_keyboard():
		return
	if not await kit.until(kit.cutscene_playing, 10.0):
		_fail("the opening never began")
		return
	_log("the opening plays (nothing pressed while it plays)")
	if not await kit.until(func() -> bool: return not kit.cutscene_playing(), 150.0):
		_fail("the opening never ended")
		return
	_log("the opening over; shots %s" % [_shots_seen])
	await kit.seconds(1.5)
	if not await _run_sheet_and_van():
		return
	_answer_calls = true
	_cockpit_cues()
	_input("W, A and D held as analog actions: out of the yard onto the hill road behind the "
		+ "van, keeping right, about %d km/h, slower in the bends" % roundi(CRUISE * KMH))
	var at_the_straight := func() -> bool:
		var here := kit.nearest(kit.van.global_position, kit.nearest_anywhere(
			kit.van.global_position), 4)
		return here >= HARD_STOP_FROM and here <= HARD_STOP_TO \
			and absf(float(kit.van.get("speed"))) >= HARD_STOP_SPEED
	await _drive(HARD_STOP_TO, CRUISE, 5.0, 240.0, at_the_straight, _deer_pace, NARROW_LANE)
	if bool(at_the_straight.call()):
		await _hard_stop()
	else:
		_fail("never on the straight past the first hairpin at 35 km/h or more")
	var call_over := func() -> bool:
		return _call_ended_frame >= 0 and Engine.get_physics_frames() - _call_ended_frame \
			> 2 * Engine.physics_ticks_per_second
	_input("W, A and D held: on up the hill road, keeping right")
	await _drive(395, CRUISE, 5.0, 120.0, call_over, Callable(), NARROW_LANE)
	_answer_calls = false
	await _pause_by_keyboard()
	await kit.seconds(0.8)
	var particles := kit.van.get_node("VanPresentation").get("particles") as Node
	_log("the wipers' flick threw its spray %d times while in the driver's seat" % (
		int(particles.get("flicks_fired")) - _flicks_at_cockpit))
	_input("B (a tap: back to the view behind the van)")
	await kit.key(KEY_B)
	_log("the view: %s" % app.get("view_mode"))
	if String(app.get("view_mode")) != "third":
		_fail("the view behind the van did not come back")
	if int(route.get("stage")) < 1:
		_input("W, A and D held: on up to the switchbacks")
		await _drive(SWITCHBACKS + 6, CRUISE, 5.0, 120.0, Callable(), Callable(), NARROW_LANE)
	if int(route.get("stage")) < 1:
		_fail("never reached the switchbacks (stage %d)" % int(route.get("stage")))
		return
	_log("past the switchbacks' checkpoint: %s" % kit.objective())
	var here := kit.nearest_anywhere(kit.van.global_position)
	await _drive(maxi(here, SWITCHBACKS) + 18, CRUISE, 5.0, 20.0, Callable(), Callable(),
		NARROW_LANE)
	if not _call_connected or _call_lines < 13 or _call_ended_frame < 0:
		_fail("Maya's call not answered and heard (connected %s, %d lines, ended %s)" % [
			_call_connected, _call_lines, _call_ended_frame >= 0])
	if not _deer_braked:
		_log("note: the doe never stood in the lights")
	for beat: String in ["cockpit", "wipers fast", "lights off", "lights low", "spill", "pause",
			"controls"]:
		if not _beats.has(beat):
			_fail("a beat did not happen: %s (beats %s)" % [beat, _beats])


## From launch, the title by keyboard: Down and Up through it, SETTINGS, the Master volume down
## two steps and back up, the CONTROLS tab (its keys and their names), Esc back, NEW GAME.
func _title_by_keyboard() -> bool:
	await kit.seconds(2.0)
	var menu := hud.get("menu") as Node
	_log("the title: Continue offered %s; the focus on %s" % [menu.get("_has_save"), _focus()])
	if bool(menu.get("_has_save")):
		_fail("the title offers Continue on a new game")
		return false
	for step: Array in [[KEY_DOWN, "Down"], [KEY_DOWN, "Down"], [KEY_UP, "Up"]]:
		_input(step[1])
		await kit.key(step[0])
		await kit.seconds(0.7)
		_log("the focus on %s" % _focus())
	if not await _focus_on("TitleSettings", KEY_UP, "Up"):
		return false
	_input("Enter (SETTINGS)")
	await kit.key(KEY_ENTER)
	await kit.seconds(1.2)
	var slider := menu.get("_first_volume") as Range
	_log("the menu: %s; the focus on %s, the %s volume at %.0f" % [menu.call("screen"),
		_focus(), slider.name, slider.value])
	if String(menu.call("screen")) != "settings":
		_fail("SETTINGS did not open")
		return false
	var before := slider.value
	for step: Array in [[KEY_LEFT, "Left"], [KEY_LEFT, "Left"], [KEY_RIGHT, "Right"],
			[KEY_RIGHT, "Right"]]:
		_input("%s (the %s volume)" % [step[1], slider.name])
		await kit.key(step[0])
		await kit.seconds(0.55)
		_log("the %s volume at %.0f" % [slider.name, slider.value])
	if not is_equal_approx(slider.value, before):
		_fail("the volume did not come back to where it was")
	_input("Up (the AUDIO tab)")
	await kit.key(KEY_UP)
	await kit.seconds(0.7)
	_input("Right (the CONTROLS tab: the keys and their names)")
	await kit.key(KEY_RIGHT)
	await kit.seconds(0.3)
	var controls := (menu.get("_controls_list") as Control).is_visible_in_tree()
	_log("the focus on %s; the controls shown %s" % [_focus(), controls])
	if not controls:
		_fail("the title's CONTROLS tab did not show")
	await kit.seconds(3.5)
	_input("Esc (back to the title)")
	await kit.key(KEY_ESCAPE)
	await kit.seconds(1.0)
	_log("the menu: %s; the focus on %s" % [menu.call("screen"), _focus()])
	_input("Up (NEW GAME)")
	await kit.key(KEY_UP)
	await kit.seconds(0.8)
	_log("the focus on %s" % _focus())
	if not await _focus_on("NewGame", KEY_UP, "Up"):
		return false
	_input("Enter (NEW GAME)")
	await kit.key(KEY_ENTER)
	return true


## The run sheet at the office door (E, read, E), the walk to the van (W) and E by its door.
func _run_sheet_and_van() -> bool:
	if kit.objective() != "SIGN THE RUN SHEET":
		_fail("no run sheet to sign (%s)" % kit.objective())
		return false
	var sheet: Vector3 = app.get_node("IndustrialLoop").get("run_sheet_spot")
	_log("Ethan at the office door, %.2f m from the clipboard; the prompt: %s" % [
		kit.driver.global_position.distance_to(sheet), _hint()])
	if not _hint().begins_with("E  Sign"):
		_input("W held, the view toward the clipboard: to the office door")
		await kit.walk_keys([Vector3(sheet.x, 0.0, sheet.z)] as Array[Vector3])
	_input("E (sign the run sheet)")
	await kit.press("interact")
	if not await kit.until(func() -> bool: return bool(hud.call("document_visible")), 2.0):
		_fail("the run sheet never showed")
		return false
	await kit.until(func() -> bool: return kit.objective() == "GET IN THE VAN", 4.0)
	await kit.seconds(3.0)
	_input("E (put the signed run sheet away)")
	await kit.press("interact")
	await kit.until(func() -> bool: return not bool(hud.call("document_visible")), 2.0)
	await kit.seconds(1.0)
	var door := kit.van.to_global(DOOR_SIDE)
	_input("W held, the view turned toward the van's driver's door: across the yard to the van")
	if not await kit.walk_keys([Vector3(door.x, 0.0, door.z)] as Array[Vector3], false,
			Callable(), 40.0):
		_fail("did not reach the van")
		return false
	_log("by the van, %.1f m from it; the prompt: %s" % [
		kit.driver.global_position.distance_to(kit.van.global_position), _hint()])
	_input("E (get in the van)")
	await kit.get_in()
	if not bool(kit.van.get("occupied")):
		_fail("never got in the van")
		return false
	await kit.until(func() -> bool: return bool(kit.van.get("engine_on")), 8.0)
	_log("in the van, the engine on: %s" % kit.objective())
	await kit.seconds(2.0)
	return true


## While t1 drives out: behind the van for a while (not while the doe stands in the road), then B
## for the driver's seat; V until the wipers run fast; L through high to off, a moment dark (the
## dash's night dimming goes), and L back on to low.
func _cockpit_cues() -> void:
	var start := Engine.get_physics_frames()
	await kit.until(func() -> bool:
		var deer := _valid(route.get("deer"))
		var in_road := deer != null and String(deer.get("phase")) in ["stepping", "frozen"]
		return Engine.get_physics_frames() - start >= BEHIND_THE_VAN \
			* Engine.physics_ticks_per_second and not in_road, 60.0)
	_input("B (a tap: the driver's seat, the cockpit view)")
	await kit.key(KEY_B)
	_log("the view: %s" % app.get("view_mode"))
	_flicks_at_cockpit = int((kit.van.get_node("VanPresentation").get("particles") as Node).get(
		"flicks_fired"))
	if String(app.get("view_mode")) == "first":
		_beats["cockpit"] = true
	await kit.seconds(1.5)
	var presses := 0
	while int(kit.van.get("wiper_setting")) != 2 and presses < 3:
		_input("V (the wipers)")
		await kit.key(KEY_V)
		presses += 1
		await kit.seconds(0.6)
		_log("the wipers at setting %d (0 off, 1 slow, 2 fast)" % int(kit.van.get("wiper_setting")))
	if int(kit.van.get("wiper_setting")) == 2:
		_beats["wipers fast"] = true
	await kit.seconds(2.0)
	presses = 0
	while bool(kit.van.get("headlights_on")) and presses < 3:
		_input("L (the headlights)")
		await kit.key(KEY_L)
		presses += 1
		await kit.seconds(0.9)
		_log("the headlights %s" % _lights())
	if not bool(kit.van.get("headlights_on")):
		_beats["lights off"] = true
	await kit.seconds(2.5)
	_input("L (the headlights)")
	await kit.key(KEY_L)
	await kit.seconds(0.3)
	_log("the headlights %s" % _lights())
	if _lights() == "low":
		_beats["lights low"] = true


func _lights() -> String:
	if not bool(kit.van.get("headlights_on")):
		return "off"
	return "high" if bool(kit.van.get("high_beams")) else "low"


## One hard stop on the straight: off the pedals a moment, then the brake full on to a near stop,
## held a moment while the roof's water runs onto the glass, then let go.
func _hard_stop() -> void:
	var particles := kit.van.get_node("VanPresentation").get("particles") as Node
	var spills := int(particles.get("spills_fired"))
	var from := absf(float(kit.van.get("speed")))
	kit.release()
	await physics_frame
	_input("S held fully: a hard stop on the straight (road sample %d) from %.0f km/h" % [
		kit.nearest_anywhere(kit.van.global_position), from * KMH])
	Input.action_press("brake", 1.0)
	await kit.until(func() -> bool: return absf(float(kit.van.get("speed"))) < 0.4, 5.0)
	await kit.seconds(0.8)
	kit.release()
	var spilled := int(particles.get("spills_fired")) > spills
	_log("stopped from %.0f km/h; the roof's water spilled onto the glass: %s" % [from * KMH,
		spilled])
	if spilled:
		_beats["spill"] = true
	await kit.seconds(1.2)


## Esc to pause; Down, Down to SETTINGS, Enter; Up to the AUDIO tab, Right to the CONTROLS tab (the
## keys and their names); Esc back to the pause menu; Up, Up to RESUME, Enter.
func _pause_by_keyboard() -> void:
	kit.release()
	var menu := hud.get("menu") as Node
	_input("Esc (pause)")
	await kit.key(KEY_ESCAPE)
	await kit.seconds(1.2)
	_log("paused %s; the menu: %s; the focus on %s" % [paused, menu.call("screen"), _focus()])
	if not paused or String(menu.call("screen")) != "pause":
		_fail("the pause menu did not open")
		return
	_beats["pause"] = true
	for step: Array in [[KEY_DOWN, "Down"], [KEY_DOWN, "Down"]]:
		_input(step[1])
		await kit.key(step[0])
		await kit.seconds(0.6)
	_log("the focus on %s" % _focus())
	if not await _focus_on("PauseSettings", KEY_DOWN, "Down"):
		return
	_input("Enter (SETTINGS)")
	await kit.key(KEY_ENTER)
	await kit.seconds(1.0)
	_input("Up (the AUDIO tab)")
	await kit.key(KEY_UP)
	await kit.seconds(0.6)
	_input("Right (the CONTROLS tab: the keys and their names)")
	await kit.key(KEY_RIGHT)
	await kit.seconds(0.3)
	var controls := (menu.get("_controls_list") as Control).is_visible_in_tree()
	_log("the menu: %s; the focus on %s; the controls shown %s" % [menu.call("screen"),
		_focus(), controls])
	if controls:
		_beats["controls"] = true
	await kit.seconds(3.5)
	_input("Esc (back to the pause menu)")
	await kit.key(KEY_ESCAPE)
	await kit.seconds(1.0)
	_log("the menu: %s; the focus on %s" % [menu.call("screen"), _focus()])
	for step: Array in [[KEY_UP, "Up"], [KEY_UP, "Up"]]:
		_input(step[1])
		await kit.key(step[0])
		await kit.seconds(0.5)
	_log("the focus on %s" % _focus())
	if not await _focus_on("Resume", KEY_UP, "Up"):
		return
	_input("Enter (RESUME)")
	await kit.key(KEY_ENTER)
	await kit.until(func() -> bool: return not paused, 3.0)
	_log("resumed: paused %s" % paused)
	if paused:
		_fail("the game did not resume from the pause menu")


## Moves the menu's focus with `key` until it is on the item named `item` (a player watches the
## highlight), at most twice; false, and the take failed, if it never gets there.
func _focus_on(item: String, key: Key, name: String) -> bool:
	for attempt in range(2):
		if _focus() == item:
			return true
		_input(name)
		await kit.key(key)
		await kit.seconds(0.5)
	if _focus() == item:
		return true
	_fail("the menu's focus never reached %s (on %s)" % [item, _focus()])
	return false


## The name of the menu's control holding the keyboard's focus.
func _focus() -> String:
	var owner := root.gui_get_focus_owner()
	return String(owner.name) if owner != null else "nothing"


## t1b: from the switchbacks up to the viewpoint, stopped there for the valley's moment, then over
## the pass to its checkpoint.
func _viewpoint() -> void:
	if not await _continue_from_title():
		return
	if int(route.get("stage")) != 1:
		_fail("the switchbacks' checkpoint did not load (stage %d)" % int(route.get("stage")))
		return
	await kit.seconds(1.5)
	_input("W, A and D held as analog actions: up the hairpins toward the viewpoint, keeping "
		+ "right, slower in the bends")
	await _drive(VIEWPOINT - 7, CRUISE, 5.0, 200.0, Callable(), Callable(), NARROW_LANE)
	_input("S and D: slowing, pulled over onto the viewpoint's widened bend, S held to a stop")
	await _drive_to([kit.lane_point(VIEWPOINT - 4, 1.8), kit.lane_point(VIEWPOINT, 2.3)],
		4.0, 30.0)
	_log("stopped at the viewpoint, %.1f m from its mark: %s" % [Vector2(
		kit.van.global_position.x - kit.road[VIEWPOINT].x, kit.van.global_position.z
		- kit.road[VIEWPOINT].z).length(), kit.objective()])
	if not await kit.until(kit.cutscene_playing, 4.0):
		_fail("the valley's moment did not play at the stop")
		return
	_log("the valley's moment plays (nothing pressed)")
	await kit.until(func() -> bool: return not kit.cutscene_playing(), 20.0)
	await kit.seconds(2.5)
	_input("W, A and D held: back onto the road and on over the pass, keeping right")
	await _drive(PASS + 6, CRUISE, 5.0, 200.0, Callable(), Callable(), NARROW_LANE)
	if not await kit.until(func() -> bool: return int(route.get("stage")) == 3, 5.0):
		_fail("the pass's checkpoint was not reached (stage %d)" % int(route.get("stage")))
		return
	await _drive(PASS + 20, CRUISE, 5.0, 20.0, Callable(), Callable(), NARROW_LANE)
	if not "the_valley" in _shots_seen:
		_fail("no valley moment (%s)" % [_shots_seen])


## t2: from the pass down to the crossing, the hit, and on to the descent's checkpoint.
func _crossing() -> void:
	if not await _continue_from_title():
		return
	if int(route.get("stage")) != 3:
		_fail("the pass's checkpoint did not load (stage %d)" % int(route.get("stage")))
		return
	await kit.seconds(1.5)
	_brake_when_locked = true
	_input("W, A and D held as analog actions: down from the pass toward the crossing, keeping "
		+ "right, about %d km/h" % roundi(RUN_IN * KMH))
	var struck := func() -> bool:
		var man := _valid(route.get("pedestrian"))
		return man != null and bool(man.get("hit"))
	var crossing := app.get_node("IndustrialLoop").get("crossing") as Node3D
	await _drive(int(crossing.get("index")) + 8, RUN_IN, 6.0, 240.0, struck)
	_brake_when_locked = false
	if not bool(struck.call()):
		_fail("no hit at the crossing (oncoming %s, pedestrian %s)" % [
			_valid(route.get("oncoming")) != null, _valid(route.get("pedestrian")) != null])
		return
	kit.release()
	_log("THE HIT at %.1f km/h; the game holds the van" % (absf(float(kit.van.get("speed")))
		* KMH))
	if not await kit.until(func() -> bool: return bool(route.get("fleeing")) \
			and not bool(kit.van.get("held")) and not kit.cutscene_playing(), 40.0):
		_fail("the van was never given back after the hit")
		return
	_log("given back: %s; shots %s" % [kit.objective(), _shots_seen])
	if not ("shelter_camera" in _shots_seen and "shock" in _shots_seen):
		_fail("the shelter camera's footage or the shock did not play (%s)" % [_shots_seen])
	await kit.seconds(1.0)
	await _round_the_body()
	_input("W, A and D held: on down the descent, keeping right")
	await _drive(DESCENT + 6, CRUISE, 5.0, 120.0)
	if not await kit.until(func() -> bool: return int(route.get("stage")) == 4, 5.0):
		_fail("the descent's checkpoint was not reached (stage %d)" % int(route.get("stage")))
		return
	await _drive(DESCENT + 22, CRUISE, 5.0, 20.0)
	_keep_progress("night_freight_t2_descent.cfg")


## t3: from the descent's checkpoint to bay 2, the ending's shots and the title.
func _bay_two() -> void:
	if not await _continue_from_title():
		return
	if int(route.get("stage")) != 4 or not bool(route.get("fleeing")):
		_fail("the descent's checkpoint after the hit did not load (stage %d, fleeing %s)" % [
			int(route.get("stage")), route.get("fleeing")])
		return
	await kit.seconds(1.5)
	_input("W, A and D held as analog actions: down to the valley and along to the depot, "
		+ "keeping right")
	await _drive(TURN_IN, CRUISE, 5.0, 300.0, Callable(), Callable(), NARROW_LANE)
	_input("S and A: slowing, then left across the road into the depot's driveway and into bay 2")
	var parked := func() -> bool: return bool(route.get("complete"))
	await _drive_to(INTO_BAY, 4.5, 60.0, parked)
	if not await kit.until(parked, 6.0):
		_fail("not parked in bay 2 (%s, %.1f m from it)" % [kit.van.global_position,
			Vector2(kit.van.global_position.x + 28.0, kit.van.global_position.z - 93.0).length()])
		return
	kit.release()
	_log("parked in bay 2 at %s, heading %.2f (the bay's middle -28, 93, nose in at %.2f): the "
		% [kit.van.global_position.snapped(Vector3.ONE * 0.1), kit.van.global_rotation.y, PI]
		+ "mission's end plays (nothing pressed)")
	if not await kit.until(func() -> bool: return bool(app.get("_on_title")), 150.0):
		_fail("the title never came back")
		return
	_log("the title screen; shots %s" % [_shots_seen])
	if not ("bay_two" in _shots_seen and "phone" in _shots_seen):
		_fail("the bay-two shots or the watcher's did not play (%s)" % [_shots_seen])
	await kit.seconds(3.0)
	_keep_progress("night_freight_t3_end.cfg")


## t4: the progress file Mission 1's end left, Continue, Mission 2's opening. The title is held 6 s
## before Continue, so the film has clean frames of it offering Continue (the first recording showed
## a green glitch across the title for its first 2.4 s).
func _continue_mission_two() -> void:
	await kit.seconds(6.0)
	var menu := hud.get("menu") as Node
	_log("the title: Continue offered %s (%s; %s)" % [menu.get("_has_save"),
		(menu.get("_place") as Label).text, (menu.get("_saved") as Label).text])
	if not bool(menu.get("_has_save")):
		_fail("the title offers no Continue")
		return
	_input("Enter (CONTINUE)")
	await kit.key(KEY_ENTER)
	if not await kit.until(kit.cutscene_playing, 10.0):
		_fail("Mission 2's opening never began")
		return
	_log("Mission 2's opening plays (nothing pressed)")
	await kit.until(func() -> bool: return not kit.cutscene_playing(), 90.0)
	await kit.seconds(4.0)
	_log("after the opening: %s; shots %s" % [kit.objective(), _shots_seen])
	if not "days_later" in _shots_seen:
		_fail("no DAYS LATER")


## Continue on the title (Enter), waiting until he is at the wheel.
func _continue_from_title() -> bool:
	await kit.seconds(2.5)
	var menu := hud.get("menu") as Node
	_log("the title: Continue offered %s (%s)" % [menu.get("_has_save"),
		(menu.get("_place") as Label).text])
	_input("Enter (CONTINUE)")
	await kit.key(KEY_ENTER)
	if not await kit.until(func() -> bool: return bool(kit.van.get("occupied")) \
			and not bool(app.get("_on_title")), 20.0):
		_fail("never at the wheel after Continue")
		return false
	_log("at the wheel at %s: %s" % [kit.van.global_position.snapped(Vector3.ONE * 0.1),
		kit.objective()])
	return true


## After the hit he is given the van back with the man lying ahead of it: the brake, Q to R, back
## a few metres, Q to D, and round him on the road's other side, then back into the lane.
func _round_the_body() -> void:
	var man := _valid(route.get("pedestrian"))
	if man == null:
		_fail("no man lying in the road after the hit")
		return
	var near := _body_ahead(man)
	_log("the man lies %.1f m ahead of the bumper, %.1f to %.1f m across (van space)" % [
		near.x, near.y, near.z])
	if near.x > 9.0 or near.z < -1.6 or near.y > 1.6:
		return
	if near.x < 6.5:
		_input("Q, Q (the lever D, N, R), then W held: backing away from him")
		await kit.gear_to(-1)
		var backed := await kit.until(func() -> bool:
			Input.action_press("accelerate", 0.5)
			return _body_ahead(man).x >= 6.5, 6.0)
		kit.release()
		_input("S held to a stop, then Q, Q (R, N, D)")
		await kit.stop()
		await kit.gear_to(1)
		_log("backed off (%s): now %.1f m ahead" % [backed, _body_ahead(man).x])
	var centre := _body_centre(man)
	var road := kit.road
	var at := kit.nearest(centre, kit.nearest_anywhere(centre), 12)
	var ahead := road[mini(at + 1, road.size() - 1)] - road[at]
	var right := Vector3(-ahead.z, 0.0, ahead.x).normalized()
	var forward := Vector3(ahead.x, 0.0, ahead.z).normalized()
	var side := -right
	var past: Array[Vector3] = [centre + side * 3.0 - forward * 1.5, centre + side * 3.0
		+ forward * 3.5, kit.lane_point(mini(at + 9, road.size() - 2))]
	_input("W, A and D held: round him on the road's other side, then back into the lane")
	_clearance = INF
	await _drive_to(past, 4.0, 30.0, func() -> bool:
		_measure_clearance(man)
		return false, false)
	_log("round him: the van's side passed %.2f m from him at the nearest" % _clearance)
	if _clearance < 0.15:
		_fail("the van went over or through the man (%.2f m)" % _clearance)


## The nearest any of him comes to the van's sides while he is beside it (its box, 2.0 m by
## 5.5 m; negative inside it).
func _measure_clearance(man: Node3D) -> void:
	for bone: Node3D in (man.get("bones") as Dictionary).values():
		var local := kit.van.to_local(bone.global_position)
		if absf(local.z) < VAN_HALF_LENGTH:
			_clearance = minf(_clearance, absf(local.x) - VAN_HALF_WIDTH)


## How far ahead of the bumper the nearest of him is, and his reach across (van space, metres
## right of its middle): Vector3(ahead, leftmost, rightmost).
func _body_ahead(man: Node3D) -> Vector3:
	var nearest := INF
	var left := INF
	var right := -INF
	for bone: Node3D in (man.get("bones") as Dictionary).values():
		var local := kit.van.to_local(bone.global_position)
		nearest = minf(nearest, -local.z - BUMPER)
		left = minf(left, local.x)
		right = maxf(right, local.x)
	return Vector3(nearest, left, right)


func _body_centre(man: Node3D) -> Vector3:
	var sum := Vector3.ZERO
	var bones := (man.get("bones") as Dictionary).values()
	for bone: Node3D in bones:
		sum += bone.global_position
	return sum / maxf(bones.size(), 1.0)


## film_kit.gd's road driver (drive_road), steering through the kit's steer_for and lane_point,
## with a stop condition `done`, a pace hook `pace` (wanted speed in, speed out) and the lane's
## offset right of the middle on a straight (the kit's 1.5 m; the hairpins' narrow stretches want
## less, as the kit's lane puts the van's right side at the road's edge). While the game
## holds the van (a cutscene, the hit, the crossing's lock) the keys are let go, except that with
## `_brake_when_locked` the brake is held as the man steps out and the game locks the wheels.
func _drive(to: int, cruise: float, slowest: float, limit: float, done := Callable(),
		pace := Callable(), lane := Kit.LANE) -> bool:
	var road := kit.road
	var index := kit.nearest_anywhere(kit.van.global_position)
	if index >= to and index >= road.size() - Kit.SEAM:
		index = kit.nearest(kit.van.global_position, 0, Kit.SEAM)
	var waited := 0.0
	var mark := kit.van.global_position
	var since := 0.0
	while waited < limit and bool(kit.van.get("occupied")):
		await physics_frame
		var step := 1.0 / Engine.physics_ticks_per_second
		waited += step
		if done.is_valid() and bool(done.call()):
			kit.release()
			return true
		if bool(kit.van.get("held")) or bool(kit.van.get("scripted")) \
				or bool(kit.van.get("locked")):
			kit.release()
			if bool(kit.van.get("locked")) and _brake_when_locked:
				if not _lock_logged:
					_lock_logged = true
					_input("S held: braking as a man steps out into the lights (the game locks "
						+ "the wheels)")
				Input.action_press("brake", 1.0)
			mark = kit.van.global_position
			since = 0.0
			continue
		index = kit.nearest(kit.van.global_position, index, 12)
		if index >= to:
			kit.release()
			return true
		var speed := float(kit.van.get("speed"))
		var look := clampi(int(3 + absf(speed) * 0.55), 3, 10)
		var bend := kit._bend(index, 18)
		var wanted := clampf(cruise / (1.0 + bend * 2.6), slowest, cruise)
		if pace.is_valid():
			wanted = float(pace.call(wanted))
		var ahead := mini(index + look, road.size() - 2)
		var aim := kit.lane_point(ahead, clampf(1.0 - bend * 0.9, 0.15, 1.0) * lane / Kit.LANE)
		since += step
		if since >= 1.5:
			if kit.van.global_position.distance_to(mark) < 0.4 and wanted > 1.0:
				_input("stuck: S, Q to R, W with the wheel turned away, S, Q to D")
				await kit._back_off(aim)
			mark = kit.van.global_position
			since = 0.0
		kit.steer_for(aim, wanted)
	kit.release()
	_log("stopped driving at sample %d (occupied %s, %.0f s)" % [index,
		kit.van.get("occupied"), waited])
	return false


## film_kit.gd's drive_points with a stop condition: through `points` at `speed`, slowing to stop
## at the last if `stop_at_end`; returns when through, when `done` holds, or after `limit`.
func _drive_to(points: Array[Vector3], speed: float, limit: float, done := Callable(),
		stop_at_end := true) -> bool:
	var index := 0
	var waited := 0.0
	while index < points.size() and waited < limit and bool(kit.van.get("occupied")):
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if done.is_valid() and bool(done.call()):
			kit.release()
			return true
		if bool(kit.van.get("held")) or bool(kit.van.get("scripted")):
			kit.release()
			continue
		var target := points[index]
		var flat := Vector2(target.x - kit.van.global_position.x,
			target.z - kit.van.global_position.z)
		var last := index == points.size() - 1
		if flat.length() < (2.0 if last else 4.0):
			index += 1
			continue
		var pace := speed
		if last and stop_at_end:
			pace = clampf(flat.length() * 0.7, 1.2, speed)
		kit.steer_for(target, pace)
	if stop_at_end:
		await kit.stop()
	else:
		kit.release()
	return index >= points.size()


## A doe in the lights: the brake, to a crawl, until she bounds away.
func _deer_pace(wanted: float) -> float:
	var deer := _valid(route.get("deer"))
	if deer == null:
		return wanted
	if not String(deer.get("phase")) in ["stepping", "frozen"]:
		return wanted
	var local := kit.van.to_local(deer.global_position)
	if -local.z < 0.0 or -local.z > 45.0:
		return wanted
	if not _deer_braked:
		_deer_braked = true
		_input("S pressed: a doe walks out into the lights (%.0f m ahead)" % -local.z)
	return 2.5


## Keeps a copy of the progress file the take leaves, and prints it.
func _keep_progress(name: String) -> void:
	var text := FileAccess.get_file_as_string(_progress)
	_log("the progress file the take leaves:\n%s" % text)
	var folder := ProjectSettings.globalize_path("res://").path_join(
		"../logs/a10/films/dryrun").simplify_path()
	if not DirAccess.dir_exists_absolute(folder):
		return
	var out := FileAccess.open(folder.path_join(name), FileAccess.WRITE)
	if out != null:
		out.store_string(text)
		out.close()
		_log("kept as %s" % folder.path_join(name))


func _hint() -> String:
	return (hud.get("_hint") as Label).text


## The call's signals, read only: whether it was answered, its lines, its end.
func _listen() -> void:
	var call := route.get("phone_call") as Node
	call.connect("connected", func() -> void:
		_call_connected = true
		_log("the call connected"))
	call.connect("line_started", func(_speaker: String, _words: String) -> void:
		_call_lines += 1)
	call.connect("ended", func() -> void:
		_call_ended_frame = Engine.get_physics_frames()
		_log("the call ended"))
	kit.van.connect("collided", func(strength: float) -> void:
		_bumps += 1
		var at := kit.nearest_anywhere(kit.van.global_position)
		var ahead := kit.road[mini(at + 1, kit.road.size() - 1)] - kit.road[at]
		var right := Vector3(-ahead.z, 0.0, ahead.x).normalized()
		_log("the van bumped something solid (%.1f m/s) at sample %d, %.1f m right of the "
			% [strength, at, (kit.van.global_position - kit.road[at]).dot(right)]
			+ "middle, speed %.1f, at %s, against %s" % [float(kit.van.get("speed")),
			kit.van.global_position.snapped(Vector3.ONE * 0.1), _touched()]))


## Each physics frame: what the screen shows, logged when it changes (objective, prompt,
## subtitle, notice, text, document, cutscene shots and cards, the stage); and T for a ringing
## phone while the take answers calls (a moment after the prompt shows, as a player does).
func _watch() -> void:
	if hud == null:
		return
	var title := kit.objective()
	var detail := (hud.get("_detail") as Label).text
	_note("objective", title + (" | " + detail if not detail.is_empty() else ""))
	_note("prompt", _hint())
	_note("subtitle", String(hud.call("subtitle")))
	_note("text", String(hud.call("text_message")))
	var notice := hud.get("_notice") as Label
	_note("notice", notice.text if notice.is_visible_in_tree() else "")
	_note("document", String(hud.call("document_text")).replace("\n", " / ")
		if bool(hud.call("document_visible")) else "")
	_note("stage", "%d%s" % [int(route.get("stage")), " fleeing" if bool(route.get("fleeing"))
		else ""])
	if bool(cutscene.get("playing")):
		var shot := int(cutscene.get("shot"))
		var shots: Array = cutscene.get("_shots")
		var name := String((shots[shot] as Dictionary).get("name", "?")) \
			if shot >= 0 and shot < shots.size() else "?"
		if not is_same(shots, _shots_list):
			_shots_list = shots
			_texts = 0
			_shot = -1
		if shot != _shot:
			_shot = shot
			_shots_seen.append(name)
			_log("SHOT: %s (%.1f s)" % [name, float((shots[shot] as Dictionary).get(
				"seconds", 0.0)) if shot >= 0 and shot < shots.size() else 0.0])
		var texts: Array = cutscene.call("all_texts")
		while _texts < texts.size():
			_log("CARD: %s" % String(texts[_texts]).replace("\n", " / "))
			_texts += 1
	elif _shot != -1:
		_shot = -1
		_texts = 0
		_shots_list = []
		_log("(cutscene over)")
	var oncoming := _valid(route.get("oncoming"))
	if oncoming != null:
		var ahead := kit.van.to_local(oncoming.global_position).z < 0.0
		if ahead and String(_seen.get("oncoming", "")).is_empty():
			_note("oncoming", "the oncoming van coming up the road, its high beams on")
		elif not ahead and not String(_seen.get("oncoming", "")).is_empty():
			_note("oncoming", "the oncoming van past, on the left")
	var man := _valid(route.get("pedestrian"))
	if man != null:
		_note("man", "on the crossing" if not bool(man.get("waiting")) and not bool(man.get(
			"hit")) else ("struck" if bool(man.get("hit")) else "waiting at the kerb"))
	var deer := _valid(route.get("deer"))
	if deer != null and String(deer.get("phase")) != "grazing":
		_note("deer", "the doe %s" % String(deer.get("phase")))
	var help := String(hud.call("help_text"))
	_note("help", help)
	for words: String in HELP_KEYS:
		if help.contains(words) and not _helped.has(words):
			_helped[words] = true
			_press_after(1.5, (HELP_KEYS[words] as Array)[0], (HELP_KEYS[words] as Array)[1])
	if _answer_calls and not _answering and _hint().begins_with("T  Answer"):
		_answering = true
		_answer_after_a_ring()


## What the van's last move slid against (read from its slide collisions), for the log.
func _touched() -> String:
	var names: Array[String] = []
	for index in range(kit.van.get_slide_collision_count()):
		var hit := kit.van.get_slide_collision(index)
		var body := hit.get_collider() as Node
		if body != null and absf(hit.get_normal().y) < 0.6:
			var local := kit.van.to_local(hit.get_position())
			names.append("%s (%s, at %.1f m right, %.1f m ahead of the van's middle)" % [
				body.name, body.get_parent().name if body.get_parent() != null else "",
				local.x, -local.z])
	return ", ".join(names) if not names.is_empty() else "?"


## The node in `value` if it is one still in the game, else null (never a freed one).
func _valid(value: Variant) -> Node3D:
	if not is_instance_valid(value):
		return null
	return value as Node3D


func _note(kind: String, value: String) -> void:
	if String(_seen.get(kind, "")) == value:
		return
	_seen[kind] = value
	if not value.is_empty() or kind == "stage":
		_log("%s: %s" % [kind.to_upper(), value])


## A key the help box names, pressed a moment after it shows, as a player reads it and presses it.
func _press_after(delay: float, action: String, words: String) -> void:
	await kit.seconds(delay)
	if not bool(kit.van.get("occupied")):
		return
	_input(words)
	await kit.press(action)


func _answer_after_a_ring() -> void:
	await kit.seconds(RING_BEFORE_ANSWER)
	if _hint().begins_with("T  Answer"):
		_input("T (answer Maya's call)")
		await kit.press("answer_call")
	_answering = false
