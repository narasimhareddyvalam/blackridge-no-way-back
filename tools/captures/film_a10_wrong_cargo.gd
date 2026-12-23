extends SceneTree
## Mission 2, The Wrong Cargo, for Assignment 10's walkthrough film (beats 2.2 to 2.5 of
## youtube/claude-liam-blackridge-walkthrough/SCRIPT.md). Each take starts from the game's own
## checkpoint (a save text, then Enter on the title to Continue) and plays through the real
## controls only: keys held and released (W, S, A, D, Shift, C), E, Q, L and Enter as Input
## actions and key events, and the view turned as a mouse turns it (`film_kit.gd`). Nobody and
## nothing is moved by hand, no state is set, no guard is held. The player reads the game (the
## objective, a guard's state and place) to time its keys, as a player watches the screen.
##   -- t5  stage 0 (the freight depot): out of the depot and up the spur to the transfer shed's
##          booth (stopped level with the guard's window, E, the barrier); round the yard, the rear
##          doors opened, B to the driver's seat, backed onto bay 9 with the lever (Q until R lights;
##          the rear camera and its guides) slowly between the guides to the bumpers, B back; the
##          chock; in by the side door, the pallet onto the lift, the lift down, the pallet into the
##          hold, strapped, the jack out, the lift up; the chock out, forward, the doors shut; the
##          dock hand's seal (his lines); the seal checked (E) and its log (stage 1 saved).
##   -- t6a stage 1 (the transfer shed, loaded and sealed): out of the shed's yard and round the
##          valley road (the radio's appeal) to the warehouse compound's booth, the run sheet
##          through its window, the gate; in past door 3; the seal cut, the rear doors opened; swung
##          round and backed onto door 3 from the driver's seat (rear camera); docked (stage 3).
##   -- t6b stage 3 (docked at door 3): the keys in at the hatch, up the man door's steps, a
##          coffee, the window's scene; a first try straight out of the drivers' room into
##          the pallet men's sight: noticed, shot down, caught, back in the drivers' room (the keys
##          still on the board); the second try out of their sight, low up the office stair, after
##          the corridor man and a takedown from behind, the keys, the fire escape, across the yard
##          once the patrol has walked away, into the van, out through the gate (stage 4).
##   -- t6  t6a then t6b in one take.
##   -- t7  stage 4 (out of the compound): the SUVs behind; west along the valley road holding its
##          middle (the lead can't pull alongside), the lead's spin-out at the gas station; up the
##          hill road; right into the forest track before the viewpoint (2026-12-20, the author's
##          hideout), round its bend, lights off (L) while still rolling, stopped deep among its
##          trees; the second SUV passes on the road and loses him; backed out of the track onto
##          the road, lights on, back over the pass to the crossing's bus stop; the poster (E); the
##          title.
## Every key is printed as an INPUT line with its physics frame, every event as a FILM line, and
## film_labels.gd prints STATE lines for the corner labels. The take ends "RESULT ok" (exit 0) or
## "RESULT FAILED: <why>" (exit 1).
## Headless dry run, from the repository root, with an empty HOME:
##   HOME=<empty> Godot --headless --path game --fixed-fps 30 \
##     --script ../tools/captures/film_a10_wrong_cargo.gd -- <t5|t6|t6a|t6b|t7>
## Recorded windowed with Movie Maker from a copy of game/ (its override.cfg sets the 4K window):
##   HOME=<empty> Godot --path <copy of game> --fixed-fps 30 --write-movie <absolute .avi> \
##     --script <absolute path of this file> -- <t5|t6|t6a|t6b|t7>

const Kit = preload("film_kit.gd")
const Labels = preload("film_labels.gd")
const SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=%d\n"
const STAGES := {"t5": 0, "t6": 1, "t6a": 1, "t6b": 3, "t7": 4}
const LIMITS := {"t5": 900.0, "t6": 2400.0, "t6a": 1200.0, "t6b": 1500.0, "t7": 1200.0}
## The getaway (the loop road's samples, falling west from the compound's driveway): the forest
## track's mouth (`forest_track.gd`, GO DARK since 2026-12-20), how far before it the van leaves
## the road's run, and the crossing's shelter.
const ForestTrack = preload("res://features/environments/industrial_loop/forest_track.gd")
const TRACK_APPROACH := 22
const TRACK_PACE := 4.5
const SHELTER_STOP := 790
## On the valley road from the driveway to past the gas station (samples), the van holds the
## middle of the 4.5 m road (its centre this far right of the road's middle), leaving no room for
## the lead SUV to pull alongside the cab, as a driver blocks a car trying to come up beside him.
const HOLD_MIDDLE := 0.6
const HOLD_MIDDLE_FROM := 1262
const HOLD_MIDDLE_UNTIL := 1150
## The lane on the 4.5 m road: the van's centre this far right of its middle (a 2.0 m van with a
## hand's width to the edge; the kit's 1.5 m clips the hill road's roadside on the hairpins).
const ROAD_LANE := 1.0
## The hill road (samples below this one) is driven at no more than HILL_CRUISE m/s: a narrow
## mountain road at night (and the van's body, which doesn't pitch, catches the road's surface on
## its steeper rises at speed).
const HILL_ROAD_FROM := 990
const HILL_CRUISE := 12.0
const VAN_REAR := Vector3(0.0, 1.0, 3.01)
## The transfer shed (film_mission_two.gd's way, #448-#450): the spur's turn into the gate's lane,
## the line along the booth's island where the guard reaches the driver's window, bay 9's centre
## line and its bumpers.
const TURN_FROM := -66.8
const TUCK_X := -71.62
const LANE_X := -71.0
const BAY := -47.75
const BUMPERS := 20.13
## Round the van (its own frame): to its rear doors, beside it, by its rear wheel, at its door.
const TO_THE_REAR: Array[Vector3] = [Vector3(-1.7, 0.0, 1.5), Vector3(-1.5, 0.0, 4.3),
	Vector3(0.0, 0.0, 4.3)]
const BESIDE := Vector3(-1.6, 0.0, 0.5)
## From behind the van round its opened door (folded back along its side) to beside it.
const ROUND_THE_OPEN_DOOR: Array[Vector3] = [Vector3(-1.6, 0.0, 4.4), Vector3(-1.75, 0.0, 1.5),
	Vector3(-1.6, 0.0, 0.5)]
const BY_THE_WHEEL := Vector3(-1.5, 0.0, 1.5)
const AT_THE_DOOR := Vector3(-2.0, 0.0, -0.5)
## Into the shed by its side door, up the stair onto the dock, round to the jack, and back out.
const TO_THE_SIDE_DOOR: Array[Vector3] = [Vector3(-39.0, 0.0, 22.0), Vector3(-39.0, 0.0, 17.5)]
const INTO_THE_DOCK: Array[Vector3] = [Vector3(-41.2, 0.0, 17.5), Vector3(-44.2, 0.0, 16.0),
	Vector3(-44.2, 0.0, 14.8), Vector3(-44.2, 0.0, 13.4), Vector3(-45.6, 0.0, 13.4)]
const OUT_OF_THE_DOCK: Array[Vector3] = [Vector3(-46.0, 0.0, 13.4), Vector3(-44.2, 0.0, 13.4),
	Vector3(-44.2, 0.0, 14.8), Vector3(-44.2, 0.0, 16.0), Vector3(-41.2, 0.0, 17.5),
	Vector3(-39.0, 0.0, 17.5), Vector3(-39.0, 0.0, 22.0)]
const ROUND_THE_LOAD: Array[Vector3] = [Vector3(-46.3, 0.0, 15.0), Vector3(-47.2, 0.0, 15.15)]
const PAST_THE_GUARD := Vector2(-47.75, 20.6)
const TO_THE_BULKHEAD := Vector2(-47.75, 22.9)
const BEHIND_THE_HANDLE := 0.3
const TRAVEL := 8.0
const STROKE := 0.6
const LOWERED := 1.6
const PULL_OUT := 3.4
const STEER_GAIN := 3.0
const STEER_EASE := 1.5
const STEER_MOST := deg_to_rad(35.0)
const STEER_HOLD := deg_to_rad(2.0)

var kit: Kit
var app: Node3D
var van: CharacterBody3D
var driver: CharacterBody3D
var hud: CanvasLayer
var cargo: Node
var shed: Node3D
var compound: Node3D
var _take := "t5"
var _done := false
var _last_objective := ""


func _initialize() -> void:
	call_deferred("_run")


func _log(text: String) -> void:
	print("FILM %6d  %s" % [Engine.get_physics_frames(), text])


func _input_log(what: String) -> void:
	print("INPUT %6d  %s" % [Engine.get_physics_frames(), what])


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	_take = args[0] if not args.is_empty() else "t5"
	if not STAGES.has(_take):
		_finish("no take %s (t5, t6, t6a, t6b, t7)" % _take)
		return
	create_timer(float(LIMITS[_take]), true, false, true).timeout.connect(func() -> void:
		_finish("the take ran out of time (%.0f s)" % float(LIMITS[_take])))
	var progress := OS.get_user_data_dir().path_join("film_a10_wrong_cargo.cfg")
	var file := FileAccess.open(progress, FileAccess.WRITE)
	file.store_string(SAVE % int(STAGES[_take]))
	file.close()
	_log("take %s from the stage %d save (%s)" % [_take, int(STAGES[_take]), progress])
	app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").checkpoint_path = progress
	root.add_child(app)
	root.add_child(Labels.new(app))
	await process_frame
	await process_frame
	kit = Kit.new(self, app)
	van = kit.van
	driver = kit.driver
	hud = kit.hud
	cargo = app.get("cargo") as Node
	var world := app.get_node("IndustrialLoop")
	shed = world.get("transfer_shed")
	compound = world.get("compound")
	physics_frame.connect(_watch_objective)
	var corner := root.get_visible_rect().size - Vector2(2.0, 2.0)
	_input_log("the mouse pointer moved to the window's bottom-right corner %s, off the menus"
		% corner)
	Input.warp_mouse(corner)
	await kit.seconds(2.0)
	_input_log("Enter (Continue from the checkpoint)")
	await kit.key(KEY_ENTER)
	if not await kit.until(func() -> bool: return bool(van.get("occupied")) and not bool(app.get(
			"_on_title")), 20.0):
		_finish("not in the van after Continue")
		return
	await kit.seconds(2.0)
	var why := ""
	match _take:
		"t5":
			why = await _take_five()
		"t6":
			why = await _take_six_a()
			if why.is_empty():
				why = await _take_six_b()
		"t6a":
			why = await _take_six_a()
		"t6b":
			why = await _take_six_b()
		"t7":
			why = await _take_seven()
	_finish(why)


## Every objective the screen shows, as it changes.
func _watch_objective() -> void:
	if hud == null:
		return
	var now := kit.objective() + " / " + (hud.get("_detail") as Label).text
	if now != _last_objective:
		_last_objective = now
		_log("OBJECTIVE %s" % now)


func _finish(why: String) -> void:
	if _done:
		return
	_done = true
	kit_release()
	_log("game time %.1f s (%d physics frames)" % [Engine.get_physics_frames() / 60.0,
		Engine.get_physics_frames()])
	if why.is_empty():
		print("RESULT ok")
		quit(0)
	else:
		print("RESULT FAILED: %s" % why)
		quit(1)


func kit_release() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right", "sprint", "crouch",
			"handbrake", "aim"]:
		Input.action_release(action)


# --- t5: the transfer shed, bay 9, the load and the seal -----------------------------------------


func _take_five() -> String:
	var why := await _out_of_the_depot()
	if why.is_empty():
		why = await _shed_gate()
	if why.is_empty():
		why = await _onto_bay_nine()
	if why.is_empty():
		why = await _load()
	if why.is_empty():
		why = await _seal()
	return why


## From the depot's bay, backed out, turned toward the spur, onto the road west.
func _out_of_the_depot() -> String:
	_log("in the van at %s facing %s, gear %s" % [_here(), _facing(), van.call("gear_letter")])
	await _gear(-1)
	var start := van.global_position
	_input_log("W held (half), the lever in R: backing out of the bay")
	Input.action_press("accelerate", 0.5)
	await kit.until(func() -> bool: return van.global_position.distance_to(start) > 5.0, 12.0)
	Input.action_release("accelerate")
	await _gear(1)
	_input_log("D held full right, W held (half): turning out toward the spur")
	await _turn_until(Vector3.FORWARD, false, 0.5)
	_log("turned at %s facing %s" % [_here(), _facing()])
	_input_log("W, A and D: driving out of the depot onto the road west")
	await kit.drive_points([Vector3(van.global_position.x, 0.0, 78.0), Vector3(-50.0, 0.0, 72.5)]
		as Array[Vector3], 5.0, false)
	_log("on the road at %s" % _here())
	return ""


## Up the spur to the shed's gate, stopped level with the guard's window, the sheet handed over,
## the barrier up.
func _shed_gate() -> String:
	_input_log("W, A and D: up the road to the spur's turn, slowing")
	await kit.drive_points([Vector3(-60.0, 0.0, 72.0), Vector3(TURN_FROM, 0.0, 72.0)]
		as Array[Vector3], 1.5, false)
	_input_log("D held full right, W and S to keep about 1.4 m/s: the turn into the gate's lane")
	var turned := 0
	while rad_to_deg(van.global_rotation.y) > 2.0 and turned < 900:
		turned += 1
		Input.action_release("steer_left")
		Input.action_press("steer_right", 1.0)
		var speed := float(van.get("speed"))
		Input.action_release("brake")
		Input.action_release("accelerate")
		if speed < 1.2:
			Input.action_press("accelerate", 0.3)
		elif speed > 1.6:
			Input.action_press("brake", 0.3)
		await physics_frame
	Input.action_release("steer_right")
	_log("in the lane at %s heading %.1f" % [_here(), rad_to_deg(van.global_rotation.y)])
	_input_log("W, A and D: along the booth's island to the guard's window, S to stop level with it")
	var tick := 0
	while tick < 1800:
		var gap: float = shed.call("window_gap")
		tick += 1
		if absf(float(van.get("speed"))) < 0.05 and absf(gap) <= 0.3:
			break
		var aim := Vector3(TUCK_X, 0.0, van.global_position.z - 2.5)
		kit.steer_for(aim, clampf(gap * 0.6, 0.6, 1.2) if gap > 0.3 else 0.0)
		if gap <= 0.3:
			Input.action_release("accelerate")
			Input.action_press("brake")
		await physics_frame
	await _stop()
	await kit.seconds(1.5)
	_log("at the window (%s, reach %s, gap %.2f, x %.2f)" % [shed.call("vehicle_at_window"),
		shed.call("window_in_reach"), shed.call("window_gap"), van.global_position.x])
	if not bool(cargo.call("wants_interact")):
		return "the booth's guard does not take the sheet here (%s)" % kit.objective()
	_input_log("E (hand the guard the run sheet)")
	await kit.press("interact")
	if not await kit.until(func() -> bool: return bool(shed.call("barrier_open")), 30.0):
		return "the barrier did not rise"
	await kit.seconds(1.0)
	_log("barrier up")
	return ""


## Round the yard to the court before bay 9, facing out; the rear doors opened by hand; backed on
## with the lever in R; the wheel chocked.
func _onto_bay_nine() -> String:
	_input_log("W, A and D: through the gate and round the yard to the court before bay 9, S to stop")
	await kit.drive_points([Vector3(LANE_X, 0.0, 44.0), Vector3(-69.0, 0.0, 33.0),
		Vector3(-62.0, 0.0, 27.0), Vector3(-55.0, 0.0, 26.5), Vector3(-50.5, 0.0, 28.5),
		Vector3(BAY, 0.0, 33.0), Vector3(BAY, 0.0, 36.0)] as Array[Vector3], 3.5, true)
	_log("in the court at %s facing %s" % [_here(), _facing()])
	await _get_out()
	await _walk_van(TO_THE_REAR, "to the van's rear doors")
	if _hint() != "E  Open the rear doors":
		return "the rear doors are not offered behind the van (%s)" % _hint()
	_input_log("E (open the rear doors)")
	await kit.press("interact")
	await kit.until(func() -> bool: return not bool(van.call("rear_doors_busy")), 30.0)
	await kit.seconds(0.5)
	await _walk_van(ROUND_THE_OPEN_DOOR, "round the opened door to beside the van")
	await _get_in()
	_log("doors open (%s)" % van.get("rear_doors_open"))
	await _view("first", "the driver's seat: in R the view is the van's rear camera and its guides")
	await _back_onto(BAY, BUMPERS)
	await kit.seconds(1.0)
	var verdict := String((shed.get("bay_nine") as Node).get("verdict"))
	_log("backed on: %s" % verdict)
	await _view("third", "back to the view behind the van")
	if verdict != "docked":
		return "not docked at bay 9 (%s: %s)" % [verdict, _last_objective]
	await _get_out()
	await _walk_van([BY_THE_WHEEL], "to the rear wheel")
	if _hint() != "E  Chock the rear wheel":
		return "the chock is not offered by the wheel (%s)" % _hint()
	_input_log("E (chock the rear wheel)")
	await kit.press("interact")
	await kit.seconds(1.5)
	_log("chocked: %s" % (shed.get("bay_nine") as Node).get("chocked"))
	return ""


## In by the side door and up the stair; the pallet onto the lift, down, into the hold, strapped;
## the jack out; the lift up.
func _load() -> String:
	await _walk(TO_THE_SIDE_DOOR, "to the shed's side door")
	_input_log("E (open the side door)")
	await kit.press("interact")
	await kit.seconds(1.5)
	await _walk(INTO_THE_DOCK, "in by the side door and up the stair onto the dock")
	_log("on the dock at %s" % _here_foot())
	await _walk(ROUND_THE_LOAD, "round the load to the jack's handle")
	if _hint() != "E  Take the pallet jack":
		return "the jack is not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (take the pallet jack)")
	await kit.press("interact")
	await kit.seconds(0.5)
	await _pump()
	_input_log("W held, A and D swinging the jack's steering: onto the lift's deck")
	await _push_to(PAST_THE_GUARD, 25.0, 2.0)
	_input_log("E (set the pallet down)")
	await kit.press("interact")
	await kit.seconds(LOWERED)
	_input_log("E (let go of the jack)")
	await kit.press("interact")
	await kit.seconds(0.5)
	_log("pallet on the lift: %s" % kit.objective())
	await _to_the_pendant()
	_input_log("E held %.0f s at the pendant (lower the lift)" % TRAVEL)
	await _hold_key(KEY_E, TRAVEL)
	await _walk([_behind_the_handle()], "behind the jack's handle")
	_input_log("E (take the pallet jack)")
	await kit.press("interact")
	await kit.seconds(0.5)
	await _pump()
	_input_log("W held, A and D swinging the jack's steering: into the hold to the bulkhead")
	await _push_to(TO_THE_BULKHEAD, 25.0, 0.8)
	_input_log("E (set the pallet down at the bulkhead)")
	await kit.press("interact")
	await kit.seconds(LOWERED)
	_log("in the hold: %s" % kit.objective())
	var presses := 0
	while _hint().begins_with("E  ") and _hint() != "E  Let go of the jack" \
			and _hint() != "E  Pull the jack out first" and presses < 20:
		_input_log("E (%s)" % _hint().trim_prefix("E  "))
		await kit.press("interact")
		presses += 1
		await kit.seconds(0.6)
	_log("strapped (%d presses): %s" % [presses, kit.objective()])
	_input_log("S held, A and D swinging the jack's steering: pulling the jack back out")
	var pulled_from := driver.global_position
	var pulled_at := Engine.get_physics_frames()
	await _pull_back(PULL_OUT)
	_log("pulled back %.2f m in %.1f s; hint %s" % [_flat(driver.global_position
		- pulled_from).length(), (Engine.get_physics_frames() - pulled_at) / 60.0, _hint()])
	_input_log("E (let go of the jack)")
	await kit.press("interact")
	await kit.seconds(2.0)
	await _to_the_pendant()
	_input_log("E held %.0f s at the pendant (raise the lift)" % TRAVEL)
	await _hold_key(KEY_E, TRAVEL)
	_log("lift up: %s" % kit.objective())
	if not kit.objective().begins_with("TAKE THE CHOCK OUT"):
		return "the load is not done (%s)" % _last_objective
	return ""


## Out of the shed, the chock out, forward, the doors shut, the dock hand's seal, the seal checked.
func _seal() -> String:
	await _walk(OUT_OF_THE_DOCK, "down the stair and out of the side door")
	await _walk_van([BY_THE_WHEEL], "to the rear wheel")
	if _hint() != "E  Take the chock out":
		return "the chock is not offered (%s)" % _hint()
	_input_log("E (take the chock out)")
	await kit.press("interact")
	await kit.seconds(1.0)
	await _walk_van([AT_THE_DOOR], "to the van's door")
	await _get_in()
	var bay := shed.get("bay_nine") as Node
	await _gear(1)
	_input_log("W held (0.4), the lever in D: pulling forward off the dock")
	Input.action_press("accelerate", 0.4)
	await kit.until(func() -> bool: return float(bay.call("clearance")) > 2.9, 10.0)
	Input.action_release("accelerate")
	await _stop()
	_log("pulled forward (clearance %.2f m)" % float(bay.call("clearance")))
	await _get_out()
	await _walk_van(TO_THE_REAR, "to the van's rear doors")
	if _hint() != "E  Close the rear doors":
		return "closing the doors is not offered (%s)" % _hint()
	_input_log("E (close the rear doors)")
	await kit.press("interact")
	await kit.until(func() -> bool: return not bool(van.call("rear_doors_busy")), 30.0)
	var sealing := app.get("seal_cutscene") as Node
	var began := await kit.until(func() -> bool: return bool(sealing.get("playing")), 15.0)
	_log("the dock hand's round to the seal begins (%s)" % began)
	await kit.until(func() -> bool: return not bool(sealing.get("playing")), 120.0)
	await kit.until(func() -> bool: return bool(van.get("sealed")), 30.0)
	_log("sealed: %s; %s" % [van.get("sealed"), kit.objective()])
	await kit.seconds(1.0)
	await _walk_van([Vector3(0.0, 0.0, 4.3)], "to the van's rear doors")
	if _hint() != "E  Check the seal":
		return "the seal check is not offered (%s)" % _hint()
	_input_log("E (check the seal)")
	await kit.press("interact")
	await kit.until(func() -> bool: return bool(hud.call("document_visible")), 5.0)
	_log("the seal's log shown")
	await kit.until(func() -> bool: return not bool(hud.call("document_visible")), 30.0)
	await kit.seconds(2.0)
	var saved := ConfigFile.new()
	saved.load(OS.get_user_data_dir().path_join("film_a10_wrong_cargo.cfg"))
	_log("seal checked; stage %s saved; %s" % [saved.get_value("cargo", "stage", -1),
		kit.objective()])
	if int(saved.get_value("cargo", "stage", -1)) != 1:
		return "the seal check did not save stage 1"
	return ""


# --- t6a: to the warehouse compound, its booth and gate, the seal cut, backed onto door 3 --------


## The van's centre line past the compound's booth, from its service opening: half the van's width
## and 0.45 m, its left side just clear of the corner bollards on the booth's island (x 198.25,
## 0.15 m square) and the guard's reach to its window (at 0.6 m she can't); out of the shed's yard
## by its exit lane, clear of the booth's island (film_mission_two.gd's
## way); in through the compound's gate to past door 3.
const BOOTH_LINE := 1.45
const OUT_OF_THE_SHED: Array[Vector3] = [Vector3(-47.75, 0.0, 36.0), Vector3(-55.0, 0.0, 42.0),
	Vector3(-64.0, 0.0, 44.0), Vector3(-69.6, 0.0, 46.8), Vector3(-70.6, 0.0, 50.5),
	Vector3(-70.6, 0.0, 62.0), Vector3(-71.5, 0.0, 66.5), Vector3(-73.0, 0.0, 70.0)]
const INTO_THE_COMPOUND: Array[Vector3] = [Vector3(199.5, 0.0, 142.0), Vector3(206.0, 0.0, 139.5),
	Vector3(225.0, 0.0, 140.5), Vector3(250.0, 0.0, 141.5), Vector3(256.0, 0.0, 141.5)]
const COMPOUND_TURN := 1250
## The compound's fence along the yard's gate side (z), which the van's nose stops short of.
const YARD_FENCE_Z := 146.0
## How far short of the booth's line (x) the van, eastbound at 2 m/s, puts the wheel full left to
## come out of the quarter turn heading north on the line (its turning circle at that speed).
const DRIVEWAY_TURN := 6.6


func _take_six_a() -> String:
	var why := await _to_the_compound()
	if why.is_empty():
		why = await _door_three()
	return why


## Out of the shed's yard and east along the valley road (the radio's appeal on the way) to the
## compound's booth, stopped level with the guard's window; the run sheet through it; the gate.
func _to_the_compound() -> String:
	_log("loaded and sealed at the shed, at %s facing %s; %s" % [_here(), _facing(), kit.objective()])
	_input_log("W, A and D: out of the shed's yard by its exit lane, under the barrier")
	await kit.drive_points(OUT_OF_THE_SHED, 3.0, false)
	_input_log("W, A and D: west, north and east along the valley road to the compound")
	await _drive_road(COMPOUND_TURN, 1, 14.0)
	var booth := compound.get("booth") as Node3D
	var out := booth.global_basis.x
	out.y = 0.0
	var line_x := ((booth.call("opening_centre") as Vector3) + out.normalized() * BOOTH_LINE).x
	_log("at the compound's turn at %s; the booth's line x %.2f" % [_here(), line_x])
	_input_log("W, A and D: east along the road to the driveway, slowing")
	var road_z := van.global_position.z
	var turn_at := line_x - DRIVEWAY_TURN
	while van.global_position.x < turn_at:
		kit.steer_for(Vector3(van.global_position.x + 8.0, 0.0, road_z), 2.0)
		await physics_frame
	_input_log("A held full, W to keep 2 m/s: the left turn into the compound's driveway")
	while (-van.global_basis.z).z > -0.995:
		Input.action_release("steer_right")
		Input.action_press("steer_left", 1.0)
		var turning := float(van.get("speed"))
		_hold("accelerate", turning < 1.85)
		Input.action_release("brake")
		if turning > 2.3:
			Input.action_press("brake", 0.3)
		await physics_frame
	kit.release()
	_log("turned into the driveway at x %.2f z %.2f (the line %.2f)" % [van.global_position.x,
		van.global_position.z, line_x])
	_input_log("W and S, A and D to hold the van on the booth's line: up to the guard's window, S to "
		+ "stop level with it")
	var ticks := 0
	while ticks < 60 * 60:
		ticks += 1
		var gap: float = compound.call("window_gap")
		if absf(float(van.get("speed"))) < 0.05 and absf(gap) <= 0.3:
			break
		var wanted := clampf(gap * 0.5, 0.6, 1.8) if gap > 0.12 else 0.0
		kit.steer_for(Vector3(line_x, 0.0, van.global_position.z - 7.0), wanted)
		if wanted == 0.0:
			Input.action_release("accelerate")
			Input.action_press("brake", 1.0)
		if ticks % 30 == 1:
			_log("booth: x %.2f z %.2f heading %.3f gap %.2f" % [van.global_position.x,
				van.global_position.z, atan2((-van.global_basis.z).x, van.global_basis.z.z), gap])
		await physics_frame
	kit.release()
	var against: Array[String] = []
	for index in range(van.get_slide_collision_count()):
		var hit := van.get_slide_collision(index)
		against.append("%s at %s" % [(hit.get_collider() as Node).get_path() if hit.get_collider()
			is Node else "?", hit.get_position().snapped(Vector3.ONE * 0.1)])
	_log("creeping to the window ended at %s facing %s, %.2f m/s, against %s" % [_here(),
		_facing(), float(van.get("speed")), against])
	await _stop()
	await kit.seconds(1.0)
	_log("at the booth (%s, gap %.2f); the radio's appeal heard on the way: %s; %s" % [
		compound.call("vehicle_at_window"), float(compound.call("window_gap")), cargo.get(
		"_radio_played"), kit.objective()])
	if not bool(cargo.call("wants_interact")):
		return "the booth's guard does not take the sheet here (%s)" % _last_objective
	_input_log("E (hand the guard the run sheet)")
	await kit.press("interact")
	if not await kit.until(func() -> bool: return bool(compound.call("gate_open")), 40.0):
		return "the compound's gate did not open (%s)" % _last_objective
	await kit.seconds(1.0)
	_log("the gate open; %s" % kit.objective())
	return ""


## In past door 3; the seal cut; the rear doors opened; swung round and backed onto door 3 with
## the lever in R from the driver's seat (the rear camera); docked, stage 3 saved.
func _door_three() -> String:
	_input_log("W, A and D: in through the gate and across the yard past door 3, S to stop")
	await kit.drive_points(INTO_THE_COMPOUND, 4.0, true)
	_log("past door 3 at %s facing %s; %s" % [_here(), _facing(), kit.objective()])
	await _get_out()
	await _walk_van(TO_THE_REAR, "to the van's rear doors")
	if _hint() != "E  Cut the seal":
		return "cutting the seal is not offered (%s)" % _hint()
	_input_log("E (cut the seal)")
	await kit.press("interact")
	await kit.seconds(1.5)
	if _hint() != "E  Open the rear doors":
		return "the rear doors are not offered (%s)" % _hint()
	_input_log("E (open the rear doors)")
	await kit.press("interact")
	await kit.until(func() -> bool: return not bool(van.call("rear_doors_busy")), 30.0)
	await kit.seconds(0.5)
	await _walk_van(ROUND_THE_OPEN_DOOR, "round the opened door to beside the van")
	await _get_in()
	var judge := compound.get("judge") as Node
	var centre := float(judge.get("centre_x"))
	var bumpers := float(judge.get("bumpers_z"))
	_log("door 3's line x %.2f, bumpers z %.2f; %s" % [centre, bumpers, kit.objective()])
	await _swing_back(centre)
	await _view("first", "the driver's seat: in R the view is the van's rear camera and its guides")
	var verdict := ""
	for attempt in range(3):
		await _back_onto(centre, bumpers)
		await kit.seconds(1.5)
		verdict = String(judge.get("verdict"))
		_log("at door 3: %s; stage %s; %s" % [verdict, cargo.get("stage"), _last_objective])
		if int(cargo.get("stage")) == 3:
			break
		await _line_up(centre, 7.0, "pull forward and straighten up, as the game asks")
	await _view("third", "back to the view behind the van")
	if int(cargo.get("stage")) != 3:
		return "not docked at door 3 (%s: %s)" % [verdict, _last_objective]
	await kit.seconds(1.5)
	return ""


## From past door 3 heading east: backs round on full left lock until the van faces out from the
## door, then pulls forward to straighten in line with it (film_mission_two.gd's way).
func _swing_back(centre_x: float) -> void:
	await _gear(-1)
	_input_log("W held (the lever in R), A held full: backing round to face out from door 3")
	var time := 0.0
	while time < 20.0:
		var ahead := -van.global_basis.z
		if ahead.z > 0.94:
			break
		Input.action_press("steer_left", 1.0)
		_hold("accelerate", absf(float(van.get("speed"))) < 1.0)
		await physics_frame
		time += 1.0 / 60.0
	kit.release()
	await _stop()
	await _line_up(centre_x, 6.0, "forward to straighten in line with door 3")


## Forward (the lever in D) along a dock's centre line `centre_x` (the van facing +z) for `metres`,
## aiming well ahead on the line so the van comes out straight on it, then stopped.
func _line_up(centre_x: float, metres: float, what: String) -> void:
	await _gear(1)
	_input_log("W, A and D: %s" % what)
	var from := van.global_position
	var spent := 0.0
	while _flat(van.global_position - from).length() < metres and spent < 15.0 \
			and van.to_global(Vector3(0.0, 0.0, -2.6)).z < YARD_FENCE_Z - 1.0:
		kit.steer_for(Vector3(centre_x, 0.0, van.global_position.z + 9.0), 1.6)
		await physics_frame
		spent += 1.0 / 60.0
	await _stop()
	_log("lined up at %s facing %s" % [_here(), _facing()])


# --- t6b: door 3 on foot, the drivers' room, the window, the escape -----------------------------


## Door 3 on foot (test_office_escape.gd's way, walked by the keys): round the van's front to the
## dock office's hatch; along the dock face and up the man door's steps; in, to the coffee machine.
const TO_THE_HATCH: Array[Vector3] = [Vector3(250.4, 0.0, 138.4), Vector3(245.8, 0.0, 138.4),
	Vector3(245.3, 0.0, 133.4)]
const UP_TO_THE_MAN_DOOR: Array[Vector3] = [Vector3(239.4, 0.0, 132.5),
	Vector3(238.4, 0.0, 132.2), Vector3(234.7, 0.0, 132.3)]
const TO_THE_MACHINE: Array[Vector3] = [Vector3(234.6, 0.0, 130.3), Vector3(237.25, 0.0, 127.67)]
## The way out (office_block.gd): the drivers' room's door onto the floor, down the floor to the
## office stair's foot, up it east to its landing, the corridor's door, west along the corridor to
## the manager's office, the key cabinet, the fire door, the fire escape down to the yard.
const OUT_OF_THE_ROOM: Array[Vector3] = [Vector3(237.25, 0.0, 127.2), Vector3(237.3, 0.0, 124.6)]
const TO_THE_STAIR: Array[Vector3] = [Vector3(237.6, 0.0, 119.4), Vector3(238.6, 0.0, 118.3)]
const UP_THE_STAIR: Array[Vector3] = [Vector3(243.6, 0.0, 118.25)]
const INTO_THE_CORRIDOR: Array[Vector3] = [Vector3(243.87, 0.0, 117.2), Vector3(243.6, 0.0, 116.8)]
const ALONG_THE_CORRIDOR: Array[Vector3] = [Vector3(236.07, 0.0, 116.8)]
const TO_THE_CABINET: Array[Vector3] = [Vector3(236.07, 0.0, 115.3), Vector3(234.0, 0.0, 115.2)]
const TO_THE_FIRE_DOOR: Array[Vector3] = [Vector3(233.2, 0.0, 111.0)]
const DOWN_THE_FIRE_ESCAPE: Array[Vector3] = [Vector3(231.4, 0.0, 111.0),
	Vector3(231.4, 0.0, 121.0)]
## The second try (office_block.gd's geometry): out of the room along the room's side of the floor,
## west of the corridor man's sight to the east and, near the block, under his windows' sills;
## the stair's foot and its middle (x 240.5, its rail's stop beside him); the rest of it, the
## manager's office's door.
const OUT_OF_THE_ROOM_LOW: Array[Vector3] = [Vector3(237.25, 0.0, 127.2),
	Vector3(237.2, 0.0, 125.4), Vector3(236.3, 0.0, 122.4), Vector3(236.6, 0.0, 120.4)]
const TO_THE_STAIR_MIDDLE: Array[Vector3] = [Vector3(238.4, 0.0, 118.4),
	Vector3(240.5, 0.0, 118.22)]
const TO_THE_STAIR_TOP: Array[Vector3] = [Vector3(242.6, 0.0, 118.22)]
const UP_TO_THE_LANDING: Array[Vector3] = [Vector3(243.6, 0.0, 118.25)]
const TO_THE_OFFICE_DOOR: Array[Vector3] = [Vector3(236.07, 0.0, 116.8)]
## The yard: from the fire escape's foot along the warehouse's west wall and its dock face to the
## van's front (E there: the game's own walk takes him round to the door); the van out across the
## yard's south side and through the gate's right half (the gate x 197-203; its guard stands at
## x 200) to the driveway.
const TO_THE_VAN_ON_FOOT: Array[Vector3] = [Vector3(231.4, 0.0, 121.8), Vector3(231.3, 0.0, 131.2),
	Vector3(232.6, 0.0, 133.4), Vector3(245.9, 0.0, 133.6), Vector3(245.9, 0.0, 136.6)]
const OUT_OF_THE_YARD: Array[Vector3] = [Vector3(248.0, 0.0, 138.2), Vector3(240.0, 0.0, 137.6),
	Vector3(215.0, 0.0, 137.6), Vector3(206.0, 0.0, 138.4), Vector3(201.6, 0.0, 141.8),
	Vector3(201.6, 0.0, 148.5), Vector3(201.0, 0.0, 156.0), Vector3(199.5, 0.0, 160.5)]
## The second of the pallet's two west of this x before Ethan leaves the room: where they stand to
## shoot (they keep to it, attack.gd's branch never ending), the van at door 3 hides its driver's
## door from them.
const PALLET_MAN_NEAR := 246.8
## The corridor man walking west between these x (just past the landing's door, Ethan low at the
## stair's top): up and after him, to reach him before he turns at the corridor's west end (the last
## treads and the landing's door take about 5 s).
const CORRIDOR_PAST := Vector2(241.0, 242.3)

var _escape_on := false


func _take_six_b() -> String:
	var why := await _keys_and_coffee()
	if why.is_empty():
		why = await _window()
	if why.is_empty():
		why = await _escape()
	return why


## Out of the van; the keys in at the hatch; up the man door's steps, the door, the coffee.
func _keys_and_coffee() -> String:
	await _get_out()
	_log("out of the van at %s" % _here_foot())
	await _walk(TO_THE_HATCH, "round the van's front to the dock office's hatch")
	if _hint() != "E  Hand in your keys":
		return "the hatch is not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (hand in your keys)")
	await kit.press("interact")
	await kit.seconds(1.0)
	await _walk(UP_TO_THE_MAN_DOOR, "along the dock face and up the man door's steps")
	if _hint() != "E  Open the door":
		return "the man door is not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (open the man door)")
	await kit.press("interact")
	await kit.seconds(1.2)
	await _walk(TO_THE_MACHINE, "through the man door into the drivers' room, to the coffee machine")
	if _hint() != "E  Get a coffee":
		return "the coffee is not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (get a coffee)")
	await kit.press("interact")
	return ""


## The wait at the window and its scene; then the warning, and the escape begins.
func _window() -> String:
	var began := await kit.until(func() -> bool: return kit.cutscene_playing(), 20.0)
	_log("the window's scene: %s" % began)
	if not began:
		return "the window's scene never played (%s)" % _last_objective
	await kit.until(func() -> bool: return not kit.cutscene_playing(), 30.0)
	await kit.until(func() -> bool: return kit.objective() == "GET OUT OF THE DRIVERS' ROOM", 5.0)
	_log("the escape begins at %s; %s" % [_here_foot(), kit.objective()])
	physics_frame.connect(_watch_guards)
	_escape_on = true
	return ""


## The escape: a first try straight out of the room and up the stair, in the pallet men's sight
## (caught: the game puts him back in the drivers' room, the keys on the board); then out of their
## sight behind the racking, up the stair behind the corridor man, a takedown, the keys, the fire
## escape, and across the yard to the van while the patrols walk away; out through the gate.
func _escape() -> String:
	var tries := _caught_total()
	_log("FIRST TRY: straight out of the room, down the floor and up the stair")
	var caught := func() -> bool: return _caught_total() > tries
	await _walk(OUT_OF_THE_ROOM, "out of the drivers' room", true, false, 10.0, 0.3, 0.3, caught)
	await _walk(TO_THE_STAIR, "down the floor to the stair's foot", true, false, 10.0, 0.3, 0.3,
		caught)
	await _walk(UP_THE_STAIR, "up the office stair", false, false, 15.0, 0.3, 0.3, caught)
	await _walk(INTO_THE_CORRIDOR, "through the landing's door into the corridor", false, false,
		10.0, 0.3, 0.3, caught)
	await _walk(ALONG_THE_CORRIDOR, "west along the corridor", true, false, 15.0, 0.3, 0.3, caught)
	if not await kit.until(caught, 20.0):
		return "the first try was never caught"
	_log("CAUGHT (%s): the screen fades" % _caught_total())
	var office := compound.get("office_block") as Node
	await kit.until(func() -> bool: return bool(office.call("in_drivers_room",
		driver.global_position)) and kit.objective() == "GET OUT OF THE DRIVERS' ROOM", 10.0)
	await kit.seconds(2.5)
	_log("back in the drivers' room at %s; %s; keys taken %s" % [_here_foot(), kit.objective(),
		cargo.get("keys_taken")])
	return await _careful_escape()


func _caught_total() -> int:
	var total := 0
	for holder: Node in [cargo.get("crew"), cargo.get("escape")]:
		if holder != null:
			total += int(holder.get("caught_count"))
	return total


## The second try, timed on the men as a player watches them: out of the room along the room's
## side of the floor (outside the corridor man's sight to the east and under his windows' sills),
## up to the office stair's middle and down low there (its rail's solid stop hides him from the
## floor, and the windows can't look down so steeply), while the pallet's two search where they
## last saw him; once they are back at the room's door and the corridor man walks west past him,
## up and after him along the corridor, and a takedown from behind; the keys; the fire escape.
func _careful_escape() -> String:
	var crew := cargo.get("crew") as Node
	var men: Array = crew.get("men")
	var corridor := men[3] as Node3D
	var tries := _caught_total()
	var caught := func() -> bool: return _caught_total() > tries
	_log("SECOND TRY: along the room's side of the floor and up to the stair's middle")
	_input_log("still in the room, the view on its window: the pallet's two coming for its door")
	var watched := 0.0
	while watched < 8.0 and (men[1] as Node3D).global_position.x > PALLET_MAN_NEAR:
		kit.turn_view((Vector3(240.0, 0.0, 128.6) - driver.global_position).normalized(), 0.08)
		await physics_frame
		watched += 1.0 / 60.0
	_log("the pallet's two at %s and %s; out" % [(men[0] as Node3D).global_position.snapped(
		Vector3.ONE * 0.1), (men[1] as Node3D).global_position.snapped(Vector3.ONE * 0.1)])
	await _walk(OUT_OF_THE_ROOM_LOW + TO_THE_STAIR_MIDDLE, "out of the drivers' room along its "
		+ "side of the floor, and up to the stair's middle", true, false, 14.0, 0.35, 0.3, caught)
	_input_log("C held: down low on the stair, behind its rail")
	_hold("crouch", true)
	await _walk(TO_THE_STAIR_TOP, "low (C held) up the stair to its top treads, under the corridor "
		+ "windows' sight", false, true, 30.0, 0.35, 0.2, caught)
	_log("low at the stair's top at %s; the corridor man at %s (%s)" % [_here_foot(),
		corridor.global_position.snapped(Vector3.ONE * 0.1), corridor.get("state")])
	_input_log("C held, still: waiting for the corridor man to walk west past the landing's door")
	var waited := 0.0
	while waited < 90.0 and not bool(caught.call()):
		kit.turn_view((Vector3(238.0, 0.0, 117.2) - driver.global_position).normalized(), 0.06)
		await physics_frame
		waited += 1.0 / 60.0
		var going_west := (corridor.call("facing") as Vector3).x < -0.95
		if going_west and corridor.global_position.x < CORRIDOR_PAST.y and corridor.global_position.x \
				> CORRIDOR_PAST.x and String(corridor.get("state")) == "patrol":
			break
	_log("the corridor man walks west at %s (%s, meter %.2f) after %.0f s; up and after him" % [
		corridor.global_position.snapped(Vector3.ONE * 0.1), corridor.get("state"), float((
		corridor.get("meter") as RefCounted).get("value")), waited])
	if bool(caught.call()):
		return "caught on the stair"
	_input_log("C let go")
	_hold("crouch", false)
	await _walk(UP_TO_THE_LANDING + INTO_THE_CORRIDOR, "up the last treads behind him and through "
		+ "the landing's door", false, false, 12.0, 0.35, 0.3, caught)
	_log("in the corridor at %s; the corridor man at %s (%s, meter %.2f); strength %.0f" % [
		_here_foot(), corridor.global_position.snapped(Vector3.ONE * 0.1), corridor.get("state"),
		float((corridor.get("meter") as RefCounted).get("value")), float(driver.get("strength"))])
	_input_log("W held + Shift: after him along the corridor, behind him; E when he can be taken")
	var chased := 0.0
	while chased < 12.0 and not bool(caught.call()) and String(corridor.get("state")) != "down":
		var behind := corridor.global_position - (corridor.call("facing") as Vector3) * 0.7
		var to := Vector3(behind.x - driver.global_position.x, 0.0, behind.z
			- driver.global_position.z)
		kit.turn_view(to.normalized() if to.length() > 0.05 else Vector3.LEFT, 0.35)
		_hold("accelerate", to.length() > 0.3)
		_hold("sprint", to.length() > 1.6)
		if _hint() == "E  Take him down":
			_hold("accelerate", false)
			_hold("sprint", false)
			_input_log("E (take him down)")
			await kit.press("interact")
			await kit.seconds(1.5)
			continue
		await physics_frame
		chased += 1.0 / 60.0
	_hold("accelerate", false)
	_hold("sprint", false)
	_log("the corridor man: %s (knocked out %s)" % [corridor.get("state"), corridor.get(
		"knocked_out")])
	if bool(caught.call()):
		return "caught in the corridor"
	if String(corridor.get("state")) != "down":
		return "the corridor man was not taken down (%s)" % corridor.get("state")
	await _walk(TO_THE_OFFICE_DOOR + TO_THE_CABINET, "into the manager's office to the key cabinet",
		false, false, 15.0, 0.35, 0.3, caught)
	if _hint() != "E  Take your keys":
		return "the keys are not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (take your keys)")
	await kit.press("interact")
	await kit.seconds(0.6)
	await _walk(TO_THE_FIRE_DOOR, "to the fire door", false, false, 10.0, 0.35, 0.3, caught)
	if _hint() != "E  Open the fire door":
		return "the fire door is not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (open the fire door)")
	await kit.press("interact")
	await kit.seconds(1.0)
	await _walk(DOWN_THE_FIRE_ESCAPE, "out and down the fire escape", false, false, 20.0, 0.35,
		0.3, caught)
	_log("at the fire escape's foot: %s; %s" % [_here_foot(), kit.objective()])
	if bool(caught.call()):
		return "caught inside on the second try"
	var why := await _across_the_yard(caught)
	if not why.is_empty():
		return why
	return await _drive_out()


## From the fire escape's foot (out of the yard patrols' sight round the warehouse's side) across
## the yard to the van once the patrol on the north strip has turned and walked away west, past
## the warehouse: along the west wall, along the dock face, and E by the van's front, where the game
## walks him round to its door; in.
func _across_the_yard(caught: Callable) -> String:
	var escape := cargo.get("escape") as Node
	var guards: Array = escape.get("guards")
	var strip := guards[0] as Node3D
	var far := guards[1] as Node3D
	_input_log("still at the fire escape's foot, the view on the yard: waiting for the patrol on "
		+ "the north strip to walk away west")
	var waited := 0.0
	while waited < 120.0 and not bool(caught.call()):
		kit.turn_view((Vector3(240.0, 0.0, 140.0) - driver.global_position).normalized(), 0.05)
		await physics_frame
		waited += 1.0 / 60.0
		var away := (strip.call("facing") as Vector3).x < -0.5 and strip.global_position.x < 231.0 \
			and String(strip.get("state")) == "patrol"
		var clear := far.global_position.x < 222.0 or (far.call("facing") as Vector3).x < -0.5 \
			and far.global_position.x < 226.0
		if away and clear:
			break
	_log("the strip's patrol walks west at %s, the other at %s; across the yard after %.0f s"
		% [strip.global_position.snapped(Vector3.ONE * 0.1), far.global_position.snapped(
		Vector3.ONE * 0.1), waited])
	if bool(caught.call()):
		return "caught at the fire escape"
	await _walk(TO_THE_VAN_ON_FOOT, "along the warehouse's west wall and the dock face to the van's "
		+ "front", true, false, 30.0, 0.3, 0.4, caught)
	if bool(caught.call()):
		return "caught crossing the yard"
	if _hint() != "E  Get in the van":
		return "the van is not offered (%s at %s)" % [_hint(), _here_foot()]
	_input_log("E (get in the van: the game walks him round its front to the door)")
	await kit.get_in()
	await kit.seconds(0.5)
	_log("in the van: %s; %s" % [van.get("occupied"), kit.objective()])
	if not bool(van.get("occupied")):
		return "not in the van"
	return ""


## Out through the opening gate: along the yard's south side, clear of the north strip's patrol,
## through the gate's right half, clear of the guard who stands inside it; stage 4 is saved.
func _drive_out() -> String:
	await kit.until(func() -> bool: return kit.objective() == "DRIVE OUT", 6.0)
	await _gear(1)
	_input_log("W, A and D: across the yard and out through the opening gate")
	await kit.drive_points(OUT_OF_THE_YARD, 6.0, false)
	var out := await kit.until(func() -> bool: return int(cargo.get("stage")) == 4, 15.0)
	_input_log("S held to a stop")
	await _stop()
	await kit.seconds(3.0)
	_log("out of the gate at %s: stage %s; %s" % [_here(), cargo.get("stage"), kit.objective()])
	return "" if out else "not out of the gate (stage %s)" % cargo.get("stage")


var _guard_seen := {}


## Each guard's branch and meter as they change (and a snapshot every half second), for the log.
func _watch_guards() -> void:
	if not _escape_on:
		return
	var all: Array = []
	var escape := cargo.get("escape") as Node
	if escape != null:
		all.append_array(escape.get("guards"))
	var crew := cargo.get("crew") as Node
	if crew != null:
		all.append_array(crew.get("men"))
	var snapshot := Engine.get_physics_frames() % 30 == 0
	var words := ""
	for guard: Node3D in all:
		var meter := float(guard.get("sight")) if guard.get("sight") != null else float((guard.get(
			"meter") as RefCounted).get("value"))
		var state := String(guard.get("state"))
		var word := "%s %.1f" % [state, snappedf(meter, 0.25)]
		if String(_guard_seen.get(guard.name, "")) != word:
			_guard_seen[guard.name] = word
			_log("guard %s: %s (meter %.2f) at %s, %.1f m from Ethan" % [guard.name, state, meter,
				guard.global_position.snapped(Vector3.ONE * 0.1), guard.global_position.distance_to(
				driver.global_position)])
		if snapshot:
			words += " %s=%s@%s" % [guard.name.trim_prefix("ValesMan").trim_prefix("PatrolGuard"),
				word, Vector2(guard.global_position.x, guard.global_position.z).snapped(Vector2.ONE
				* 0.1)]
	if snapshot:
		var fight := cargo.call("fight") as Node
		_log("snap Ethan %s health %s;%s" % [_here_foot(), fight.get("health") if fight != null
			else "-", words])


# --- t7: the chase, dark on the viewpoint, the bus stop's poster ---------------------------------


func _take_seven() -> String:
	var downs := [0]
	cargo.connect("chase_down", func() -> void:
		downs[0] += 1
		_log("SHOT DOWN in the chase (%d): the game starts it again from the gate" % downs[0]))
	var chasers := func() -> Array: return (cargo.get("pursuers") as Array).filter(
		func(chaser: Node) -> bool: return is_instance_valid(chaser))
	var watch := func() -> void:
		for chaser: Node in chasers.call():
			var word := "out" if bool(chaser.get("out")) else ("lost" if bool(chaser.get("lost"))
				else ("knows" if bool(chaser.call("knows")) else "searching"))
			var key := "%s=%s" % [chaser.name, word]
			if not _seen_words.has(key):
				_seen_words[key] = true
				_log("chase: %s %s at %s, %.0f m from the van; health %.0f" % [chaser.name, word,
					((chaser.get("suv") as Node3D).global_position).snapped(Vector3.ONE * 0.1),
					(chaser.get("suv") as Node3D).global_position.distance_to(van.global_position),
					float(cargo.get("chase_health"))])
	physics_frame.connect(watch)
	var tries := 0
	while tries < 3:
		tries += 1
		var before := int(downs[0])
		_seen_words.clear()
		_log("out of the compound at %s facing %s; %s" % [_here(), _facing(), kit.objective()])
		_input_log("W, A and D: down the driveway and right onto the valley road, west")
		await kit.drive_points([Vector3(198.75, 0.0, 166.0), Vector3(196.0, 0.0, 170.0),
			Vector3(186.0, 0.0, 170.6)] as Array[Vector3], 6.0, false)
		_input_log("W, A and D: west on the valley road to the Hill Road and up its switchbacks")
		var road_ok := await _drive_road(ForestTrack.MOUTH_SAMPLE + TRACK_APPROACH, -1, 19.0,
				func() -> bool:
			return int(downs[0]) > before)
		if int(downs[0]) > before:
			await kit.until(func() -> bool: return bool(van.get("occupied")) and float(cargo.get(
				"chase_health")) >= 100.0 and van.global_position.distance_to(Vector3(198.75, 0.1,
				160.0)) < 2.0, 15.0)
			await kit.seconds(2.0)
			continue
		if not road_ok:
			return "did not reach the forest track (%s, sample %d)" % [_here(),
				kit.nearest_anywhere(van.global_position)]
		break
	if tries >= 3 and kit.nearest_anywhere(van.global_position) \
			> ForestTrack.MOUTH_SAMPLE + TRACK_APPROACH + 10:
		return "shot down three times in the chase"
	_log("near the forest track at %s (sample %d), health %.0f; %s" % [_here(),
		kit.nearest_anywhere(van.global_position), float(cargo.get("chase_health")),
		kit.objective()])
	var why := await _into_the_track()
	if not why.is_empty():
		return why
	while bool(van.get("headlights_on")):
		_input_log("L (the headlights: %s -> next)" % ("high" if bool(van.get("high_beams"))
			else "low"))
		await kit.press("headlights")
		await kit.seconds(0.3)
	_log("dark in the forest track (hidden: %s); %s" % [cargo.call("hidden"), kit.objective()])
	var lost := await kit.until(func() -> bool:
		return kit.objective() == "PULL OVER AT THE BUS STOP", 150.0)
	_log("the chase lost him: %s; %s" % [lost, kit.objective()])
	if not lost:
		return "the chase never lost him in the forest track (%s)" % _last_objective
	await kit.seconds(3.0)
	why = await _out_of_the_track()
	if not why.is_empty():
		return why
	_input_log("L (the headlights back on, low)")
	await kit.press("headlights")
	_input_log("W, A and D: back over the pass and down to the crossing")
	await _drive_road(SHELTER_STOP - 14, 1, 13.0)
	var stop_at := _lane_at(SHELTER_STOP, 1, ROAD_LANE)
	_input_log("W, A and D, S to stop: to the bus stop at the crossing")
	await kit.drive_points([_lane_at(SHELTER_STOP - 6, 1, ROAD_LANE), stop_at] as Array[Vector3],
		5.0, true)
	_input_log("Space held (the handbrake: stopped on the hill)")
	Input.action_press("handbrake")
	await kit.seconds(1.0)
	_log("at the shelter: %s, %.1f m from it; %s" % [_here(), van.global_position.distance_to(
		cargo.get("shelter")), kit.objective()])
	if not bool(cargo.call("wants_interact")):
		return "the poster is not offered (%s)" % _last_objective
	_input_log("E (look at the poster)")
	await kit.press("interact")
	await kit.until(func() -> bool: return bool(hud.call("document_visible")), 5.0)
	_log("the poster shown")
	var titled := await kit.until(func() -> bool: return bool(app.get("_on_title")), 90.0)
	_log("the title screen: %s" % titled)
	await kit.seconds(4.0)
	return "" if titled else "no title screen after the poster"


var _seen_words := {}


## Drives the loop road from where the van is to sample `to`, rising (`dir` 1) or falling (-1),
## ROAD_LANE right of the road's middle (less on bends), slowing for bends from `cruise` to
## `slowest`, as film_kit.gd's drive_road (its steer_for and look-ahead) but with the narrower lane
## the 4.5 m road wants (the kit's 1.5 m puts the van's right side over its edge); round a wreck;
## stops early when `stop` holds (shot down). True if it got there.
func _drive_road(to: int, dir: int, cruise: float, stop: Callable = Callable(),
		slowest: float = 4.5, limit: float = 600.0) -> bool:
	var road: PackedVector3Array = kit.road
	var here := kit.nearest_anywhere(van.global_position)
	var mark := van.global_position
	var since := 0.0
	var waited := 0.0
	while (to - here) * dir > 0 and waited < limit:
		await physics_frame
		waited += 1.0 / 60.0
		if stop.is_valid() and bool(stop.call()):
			kit.release()
			return false
		if not bool(van.get("occupied")) or bool(van.get("held")) or bool(van.get("scripted")):
			kit.release()
			continue
		here = kit.nearest(van.global_position, here, 12)
		if Engine.get_physics_frames() % 300 == 0:
			_log("road: sample %d at %s, %.1f m/s, van health %.0f, chase health %.0f;%s" % [here,
				_here(), float(van.get("speed")), float(van.get("health")), float(cargo.get(
				"chase_health")), _chase_words()])
		var speed := float(van.get("speed"))
		var look := clampi(int(3 + absf(speed) * 0.55), 3, 10)
		var a := clampi(here, 2, road.size() - 3)
		var b := clampi(here + 18 * dir, 2, road.size() - 3)
		var first := road[a + dir] - road[a]
		var last := road[b + dir] - road[b]
		var bend := absf(Vector2(first.x, first.z).angle_to(Vector2(last.x, last.z)))
		var top := minf(cruise, HILL_CRUISE) if here < HILL_ROAD_FROM else cruise
		var wanted := clampf(top / (1.0 + bend * 2.6), minf(slowest, top), top)
		var offset := _lane_for(here, dir) * clampf(1.0 - bend * 0.9, 0.4, 1.0)
		if not is_equal_approx(_lane_for(here, dir), ROAD_LANE) \
				and not is_equal_approx(_lane_for(here, dir), HOLD_MIDDLE):
			wanted = minf(wanted, 9.0)
		var aim := _lane_at(clampi(here + look * dir, 2, road.size() - 3), dir, offset)
		since += 1.0 / 60.0
		if since >= 1.5:
			if van.global_position.distance_to(mark) < 0.4:
				var against: Array[String] = []
				for index in range(van.get_slide_collision_count()):
					var hit := van.get_slide_collision(index)
					against.append("%s at %s" % [(hit.get_collider() as Node).name if hit.get_collider()
						is Node else "?", hit.get_position().snapped(Vector3.ONE * 0.1)])
				_log("stuck at %s facing %s, lane %.1f, aim %s, against %s: backing off" % [
					_here(), _facing(), offset, aim.snapped(Vector3.ONE * 0.1), against])
				await kit._back_off(aim)
			mark = van.global_position
			since = 0.0
		if not is_equal_approx(float(cargo.get("chase_health")), _health_seen):
			_health_seen = float(cargo.get("chase_health"))
			_log("chase health %.0f (sample %d)" % [_health_seen, here])
		if not is_equal_approx(float(van.get("health")), _van_health_seen):
			_van_health_seen = float(van.get("health"))
			var hits: Array[String] = []
			for index in range(van.get_slide_collision_count()):
				var hit := van.get_slide_collision(index)
				var mesh := (hit.get_collider() as Node).get_parent() as MeshInstance3D \
					if hit.get_collider() is Node else null
				var road_here := kit.road[kit.nearest_anywhere(hit.get_position())]
				hits.append("%s at %s normal %s (%.1f m right of the road's middle, %.2f m over it; "
					% [(hit.get_collider() as Node).name if hit.get_collider() is Node else "?",
					hit.get_position().snapped(Vector3.ONE * 0.1), hit.get_normal().snapped(
					Vector3.ONE * 0.01), (hit.get_position() - road_here).dot(_right_at(here, dir)),
					hit.get_position().y - road_here.y] + "mesh %s)" % (mesh.get_aabb().size.snapped(
					Vector3.ONE) if mesh != null else Vector3.ZERO))
			hits.append("van at %.2f m right of the middle" % (van.global_position - kit.road[here]
				).dot(_right_at(here, dir)))
			_log("van health %.0f (sample %d, %.1f m/s, lane %.1f, facing %s) against %s" % [
				_van_health_seen, here, speed, offset, _facing(), hits])
		kit.steer_for(aim, wanted)
	kit.release()
	return (to - here) * dir <= 0


var _health_seen := 100.0
var _van_health_seen := 100.0


## The lane to keep (metres right of the road's middle, by the way the van goes): ROAD_LANE; the
## valley road's middle while the chase can still pull alongside; round a spun-out SUV standing
## ahead near the van's way on the side away from it, as a driver steers round a wreck.
func _lane_for(here: int, dir: int) -> float:
	var road: PackedVector3Array = kit.road
	var right := _right_at(here, dir)
	if dir < 0 and here > HOLD_MIDDLE_UNTIL and here < HOLD_MIDDLE_FROM and bool(cargo.call(
			"chasing")):
		return HOLD_MIDDLE
	for chaser: Node in cargo.get("pursuers"):
		if not is_instance_valid(chaser) or not bool(chaser.get("out")):
			continue
		var suv := chaser.get("suv") as Node3D
		if not is_instance_valid(suv):
			continue
		var to := suv.global_position - van.global_position
		var ahead := to.dot(-van.global_basis.z)
		if ahead < -7.0 or ahead > 30.0:
			continue
		var side := (suv.global_position - road[here]).dot(right)
		if absf(side - ROAD_LANE) < 3.6:
			return side - 3.6 if side > -0.5 else side + 3.6
	return ROAD_LANE


## The right-hand side of the road at sample `index`, going its way `dir` (1 rising, -1 falling).
func _right_at(index: int, dir: int) -> Vector3:
	var road: PackedVector3Array = kit.road
	var ahead := road[clampi(index + dir, 0, road.size() - 1)] - road[index]
	return Vector3(-ahead.z, 0.0, ahead.x).normalized()


## A point `offset` metres right of the road's middle at sample `index`, going its way `dir`.
func _lane_at(index: int, dir: int, offset: float) -> Vector3:
	var road: PackedVector3Array = kit.road
	return road[index] + _right_at(index, dir) * offset


## Right off the road into the forest track (its mouth on the right going up to the viewpoint),
## round its bend at walking pace, the lights killed while still rolling once round the bend and out
## of sight of the road, and braked to a stop at its hideout, dark among the trees: the SUVs keep a
## van they saw stop, or one still rolling within 25 m, so it must stand still, unseen, before they
## come on looking for it (pursuer.gd).
func _into_the_track() -> String:
	var track := app.get_node("IndustrialLoop").get("forest_track") as Node3D
	var line: PackedVector3Array = track.get("centre_line")
	var hideout: Vector3 = track.get("hideout")
	var mouth := ForestTrack.MOUTH_SAMPLE
	_input_log("W, A and D: up the road to the forest track's mouth, then right into it")
	await kit.drive_points([_lane_at(mouth + 8, -1, ROAD_LANE), _lane_at(mouth + 3, -1,
		ROAD_LANE * 0.5)] as Array[Vector3], 7.0, false)
	var points: Array[Vector3] = []
	for index in range(2, line.size(), 2):
		if line[index].distance_to(line[0]) > hideout.distance_to(line[0]) - 3.0 \
				and index > ForestTrack.HIDE_FROM:
			break
		points.append(line[index])
	_input_log("W, A and D: along the forest track and round its bend at about %.1f m/s" %
		TRACK_PACE)
	await kit.drive_points(points, TRACK_PACE, false, 40.0)
	_input_log("L while rolling, then S to a stop at the hideout")
	var spent := 0.0
	while spent < 15.0:
		var left := _flat(hideout - van.global_position).length()
		if bool(van.get("headlights_on")):
			_log("lights off %.1f m short of the hideout, %.1f m/s;%s" % [left, float(van.get(
				"speed")), _chase_words()])
			_input_log("L (the headlights: %s -> next), still rolling" % ("high" if bool(van.get(
				"high_beams")) else "low"))
			await kit.press("headlights")
			continue
		if left < 1.2:
			break
		kit.steer_for(hideout, clampf(left * 0.7, 1.2, TRACK_PACE))
		await physics_frame
		spent += 1.0 / 60.0
	_input_log("S held: stopped at the hideout")
	await _stop()
	await kit.seconds(0.5)
	_log("in the forest track: %.1f m along it, hidden %s, at %s; %s;%s" % [float(cargo.call(
		"track_along", van.global_position)), cargo.call("hidden"), _here(), kit.objective(),
		_chase_words()])
	if not bool(cargo.call("hidden")):
		return "not hidden in the forest track (%s)" % _here()
	return ""


## The SUVs still chasing, in words for the log.
func _chase_words() -> String:
	var words := ""
	for chaser: Node in cargo.get("pursuers"):
		if is_instance_valid(chaser) and not bool(chaser.get("out")):
			var suv := chaser.get("suv") as Node3D
			words += " %s %.0f m off (%.1f m/s, sees %s, knows %s, lost %s)" % [chaser.name,
				suv.global_position.distance_to(van.global_position), float(chaser.get("speed")),
				chaser.call("sees"), chaser.call("knows"), chaser.get("lost")]
	return words


## Out of the forest track the way a driver backs out of one (its landing at the end lies on the
## hillside, too steep to turn on): in R along its middle back round the bend to its mouth, then
## its tail swung east onto the road, and forward, west (rising samples).
func _out_of_the_track() -> String:
	var track := app.get_node("IndustrialLoop").get("forest_track") as Node3D
	var line: PackedVector3Array = track.get("centre_line")
	var along := int(float(cargo.call("track_along", van.global_position)))
	var back: Array[Vector3] = []
	for index in range(mini(along - 3, line.size() - 1), 2, -2):
		back.append(line[index])
	var mouth := ForestTrack.MOUTH_SAMPLE
	back.append(_lane_at(mouth - 4, -1, -ROAD_LANE * 0.3))
	await _gear(-1)
	_input_log("S held (the lever in R), A and D: backing out along the forest track, round its "
		+ "bend, and the tail swung east onto the road")
	var done := await _back_along(back, 2.2, 90.0)
	_log("backed out of the forest track to %s (sample %d) facing %s: %s" % [_here(),
		kit.nearest_anywhere(van.global_position), _facing(), done])
	if not done:
		return "did not back out of the forest track (%s)" % _here()
	await _gear(1)
	_input_log("W, A and D: forward, west on the road")
	var west := await kit.drive_points([_lane_at(mouth + 4, 1, ROAD_LANE), _lane_at(mouth + 10,
		1, ROAD_LANE)] as Array[Vector3], 5.0, false, 40.0)
	_log("on the road west of the forest track at %s (sample %d): %s" % [_here(),
		kit.nearest_anywhere(van.global_position), west])
	if not west:
		return "did not get back on the road west (%s)" % _here()
	return ""


## Backs the van (the lever in R) through `points` at about `pace` m/s, steering its tail at a
## point a few metres on along them (wheel toward the side the tail must go), and stops at the last;
## whether it got there within `limit` seconds.
func _back_along(points: Array[Vector3], pace: float, limit: float) -> bool:
	var index := 0
	var waited := 0.0
	while index < points.size() and waited < limit:
		await physics_frame
		waited += 1.0 / 60.0
		var tail := van.to_global(Vector3(0.0, 0.0, 1.6))
		while index < points.size() - 1 and _flat(points[index] - tail).length() < 3.5:
			index += 1
		var last := index == points.size() - 1
		if last and _flat(points[index] - tail).length() < 1.5:
			break
		var local := van.global_basis.inverse() * (points[index] - tail)
		var angle := atan2(local.x, maxf(local.z, 0.5))
		var wheel := clampf(-angle * 2.2, -1.0, 1.0)
		Input.action_release("steer_left")
		Input.action_release("steer_right")
		if wheel > 0.02:
			Input.action_press("steer_left", wheel)
		elif wheel < -0.02:
			Input.action_press("steer_right", -wheel)
		var gap := pace - absf(float(van.get("speed")))
		Input.action_release("accelerate")
		Input.action_release("brake")
		if gap > 0.3:
			Input.action_press("accelerate", clampf(gap * 0.4, 0.25, 0.8))
		elif gap < -0.6:
			Input.action_press("brake", 0.4)
	await _stop()
	return index >= points.size() - 1 and waited < limit


# --- shared moves ---------------------------------------------------------------------------------


func _get_out() -> void:
	_input_log("S held to a stop, E (get out of the van)")
	await kit.get_out()
	await kit.seconds(0.3)


func _get_in() -> void:
	_input_log("E (get in the van)")
	await kit.get_in()
	await kit.seconds(0.5)


## B tapped to the view `mode` ("first", the driver's seat; "third", behind the van or Ethan).
func _view(mode: String, what: String) -> void:
	if String(app.get("view_mode")) == mode:
		return
	_input_log("B (tap: %s)" % what)
	await kit.press("switch_view")
	await kit.seconds(0.6)
	var camera := app.get_viewport().get_camera_3d()
	_log("view %s, camera %s" % [app.get("view_mode"), camera.name if camera != null else "none"])


## S held until the van stands still (film_kit.gd's stop), logged.
func _stop() -> void:
	if absf(float(van.get("speed"))) > 0.05:
		_input_log("S held to a stop (from %.1f m/s)" % absf(float(van.get("speed"))))
	await kit.stop()


## Into gear `want` (1 D, -1 R) by Q, a notch a press, stopped first.
func _gear(want: int) -> void:
	await _stop()
	if int(van.get("gear")) == want:
		return
	for step in range(3):
		if int(van.get("gear")) == want:
			break
		_input_log("Q (the lever: %s -> next notch)" % van.call("gear_letter"))
		await kit.press("change_gear")
		await kit.seconds(0.15)
	_log("the lever in %s" % van.call("gear_letter"))
	await kit.seconds(0.3)


## Drives with the wheel hard over (left, or right) until the van faces `facing`.
func _turn_until(facing: Vector3, left: bool, pedal: float) -> void:
	var time := 0.0
	while time < 20.0 and (-van.global_basis.z).dot(facing) < 0.95:
		kit.release()
		Input.action_press("steer_left" if left else "steer_right", 1.0)
		Input.action_press("accelerate", pedal)
		if absf(float(van.get("speed"))) > 3.0:
			Input.action_release("accelerate")
		await physics_frame
		time += 1.0 / 60.0
	kit.release()


## Backs the van (the lever in R, slowly) square onto a dock whose centre line is `centre_x` and
## bumpers at `bumpers` (the van facing +z, its rear to the dock), easing the last metre and a half.
func _back_onto(centre_x: float, bumpers: float) -> void:
	await _gear(-1)
	await kit.frames(3)
	_log("backing with the camera %s" % app.get_viewport().get_camera_3d().name)
	_input_log("W held lightly (the lever in R), A and D to keep between the guides, S to ease: "
		+ "backing onto the dock")
	var still := 0.0
	var time := 0.0
	while time < 60.0 and still < 1.2:
		var rear := van.to_global(VAN_REAR)
		var gap := rear.z - bumpers
		var speed := absf(float(van.get("actual_speed")))
		var wanted := 1.0 if gap > 1.5 else 0.6
		_hold("accelerate", speed < wanted - 0.15)
		_hold("brake", speed > wanted + 0.4)
		var ahead := -van.global_basis.z
		var heading := atan2(ahead.x, ahead.z)
		var want := clampf((rear.x - centre_x) * 0.6, -0.3, 0.3)
		var command := clampf((heading - want) * 3.0, -1.0, 1.0)
		Input.action_release("steer_left")
		Input.action_release("steer_right")
		if command > 0.02:
			Input.action_press("steer_left", command)
		elif command < -0.02:
			Input.action_press("steer_right", -command)
		await physics_frame
		time += 1.0 / 60.0
		still = still + 1.0 / 60.0 if speed < 0.03 and gap < 1.0 else 0.0
	kit.release()
	await kit.seconds(0.8)


## Walks Ethan by the keys through `points`: the view turned toward the next point as a mouse turns
## it, W held (Shift too to run, C to crouch); round a corner he is stuck on. True if he got there.
func _walk(points: Array[Vector3], what: String, run := false, crouch := false,
		limit: float = 40.0, rate: float = 0.3, near: float = 0.3, stop := Callable()) -> bool:
	_input_log("W held%s%s, the view turned to each point: %s" % [" + Shift" if run else "",
		" + C" if crouch else "", what])
	var index := 0
	var spent := 0.0
	var mark := driver.global_position
	var since := 0.0
	while index < points.size() and spent < limit:
		await physics_frame
		spent += 1.0 / 60.0
		if stop.is_valid() and bool(stop.call()):
			break
		if not bool(driver.get("active")) or bool(driver.get("held")):
			_hold("accelerate", false)
			continue
		var target := points[index]
		var to := Vector3(target.x - driver.global_position.x, 0.0, target.z
			- driver.global_position.z)
		if to.length() < near:
			index += 1
			continue
		kit.turn_view(to.normalized(), rate)
		_hold("accelerate", true)
		_hold("sprint", run)
		_hold("crouch", crouch)
		since += 1.0 / 60.0
		if since >= 2.0:
			if driver.global_position.distance_to(mark) < 0.2:
				_log("stuck at %s on the way to %s" % [_here_foot(), target])
			mark = driver.global_position
			since = 0.0
	_hold("accelerate", false)
	_hold("sprint", false)
	if not crouch:
		_hold("crouch", false)
	await kit.frames(12)
	return index >= points.size()


## Walks through points given in the van's frame.
func _walk_van(points: Array[Vector3], what: String) -> bool:
	var world: Array[Vector3] = []
	for point in points:
		world.append(van.to_global(point))
	return await _walk(world, what)


func _hold(action: String, on: bool) -> void:
	if on and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not on and Input.is_action_pressed(action):
		Input.action_release(action)


## A key held down for `seconds`, as a hand on a hold-to-run button.
func _hold_key(code: Key, seconds: float) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	await kit.seconds(seconds)
	var up := InputEventKey.new()
	up.keycode = code
	up.physical_keycode = code
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame
	await process_frame


func _pump() -> void:
	var strokes := 0
	while _hint() == "E  Pump the handle" and strokes < 10:
		_input_log("E (pump the handle)")
		await kit.press("interact")
		await kit.seconds(STROKE + 0.25)
		strokes += 1
	await kit.seconds(1.0)


## Pushes the jack (W, steered with A and D) until its load is at `goal`.
func _push_to(goal: Vector2, limit: float, lead := INF) -> void:
	var rig: Node = shed.get("pallet_jack")
	var jack := shed.find_child("PalletJack", true, false) as Node3D
	var time := 0.0
	var still := 0.0
	var last := Vector2.INF
	var last_turn := INF
	while time < limit and still < 1.0:
		var centre: Vector2 = rig.call("load_centre")
		var ahead: Vector2 = rig.call("heading")
		if (goal - centre).length() < 0.05 or centre.y >= goal.y:
			break
		var to := Vector2(goal.x, minf(centre.y + lead, goal.y)) - centre
		var turn := ahead.angle_to(to)
		var closing := (turn - last_turn) * 60.0 if last_turn != INF else 0.0
		last_turn = turn
		var want := clampf(turn * STEER_GAIN + closing * STEER_EASE, -STEER_MOST, STEER_MOST) \
			if absf(turn) > 0.03 else 0.0
		var swung := (jack.get_node("Steering") as Node3D).rotation.y
		_hold("steer_left", swung > want + STEER_HOLD)
		_hold("steer_right", want != 0.0 and swung < want - STEER_HOLD)
		Input.action_press("accelerate")
		await physics_frame
		time += 1.0 / 60.0
		still = still + 1.0 / 60.0 if centre.distance_to(last) < 0.001 else 0.0
		last = centre
	for action: String in ["steer_left", "steer_right", "accelerate"]:
		Input.action_release(action)
	await kit.seconds(0.3)


## Pulls the jack back out of the hold (S), keeping it square to the van.
func _pull_back(metres: float) -> void:
	var jack := shed.find_child("PalletJack", true, false) as Node3D
	var start := driver.global_position
	var time := 0.0
	var last_turn := INF
	var out_for := -1.0
	Input.action_press("brake")
	while _flat(driver.global_position - start).length() < metres and time < 25.0:
		if Engine.get_physics_frames() % 120 == 0:
			_log("pulling: %.2f m, hint %s" % [_flat(driver.global_position - start).length(),
				_hint()])
		if out_for < 0.0 and _hint() == "E  Let go of the jack":
			out_for = 0.0
		if out_for >= 0.0:
			out_for += 1.0 / 60.0
			if out_for > 0.6:
				break
		var rig: Node = shed.get("pallet_jack")
		var ahead: Vector2 = rig.call("heading")
		var axis := van.global_basis * Vector3.FORWARD
		var turn := ahead.angle_to(Vector2(axis.x, axis.z))
		var closing := (turn - last_turn) * 60.0 if last_turn != INF else 0.0
		last_turn = turn
		var want := -clampf(turn * STEER_GAIN + closing * STEER_EASE, -STEER_MOST, STEER_MOST) \
			if absf(turn) > 0.03 else 0.0
		var swung := (jack.get_node("Steering") as Node3D).rotation.y
		_hold("steer_left", swung > want + STEER_HOLD)
		_hold("steer_right", want != 0.0 and swung < want - STEER_HOLD)
		await physics_frame
		time += 1.0 / 60.0
	for action: String in ["brake", "steer_left", "steer_right"]:
		Input.action_release(action)
	await kit.seconds(0.3)


## To the lift's pendant on its deck (W, the view on it), close enough to work it.
func _to_the_pendant() -> void:
	var pendant: Vector3 = shed.get_node("Building/DockLift9").call("pendant")
	var from := _flat(driver.global_position - pendant)
	var spot := pendant + (from.normalized() if from.length() > 0.01 else Vector3.LEFT) * 0.35
	_input_log("W held, the view on the lift's pendant")
	var time := 0.0
	Input.action_press("accelerate")
	while _flat(spot - driver.global_position).length() > 0.08 and time < 4.0:
		kit.turn_view(_flat(spot - driver.global_position).normalized(), 0.5)
		await physics_frame
		time += 1.0 / 60.0
	Input.action_release("accelerate")
	await kit.seconds(0.4)


func _behind_the_handle() -> Vector3:
	var rig: Node = shed.get("pallet_jack")
	var grip: Vector3 = rig.call("handle")
	var ahead: Vector2 = rig.call("heading")
	return Vector3(grip.x - ahead.x * BEHIND_THE_HANDLE, 0.0, grip.z - ahead.y * BEHIND_THE_HANDLE)


func _hint() -> String:
	return (hud.get("_hint") as Label).text


func _flat(value: Vector3) -> Vector3:
	return Vector3(value.x, 0.0, value.z)


func _here() -> Vector3:
	return van.global_position.snapped(Vector3.ONE * 0.1)


func _here_foot() -> Vector3:
	return driver.global_position.snapped(Vector3.ONE * 0.01)


func _facing() -> Vector3:
	return (-van.global_basis.z).snapped(Vector3.ONE * 0.01)
