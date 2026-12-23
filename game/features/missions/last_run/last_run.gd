extends Node
## Mission 3, Last Run (docs/PHASE_BRIEF.md, 2026-11-21, #359-#360): the dispatcher's "last run"
## to the waterfront, its ambush, the truth about Maya, the convoy, the airfield and home. Its
## checkpoints are saved in the progress file's version 2 as `[run] stage`. Step 1 (missions in a
## row): its start at the freight depot, where Mission 2 began; each later step adds its places.
## The app drives it as it drives Mission 2, through the same small set of calls.

signal objective_changed(title: String, detail: String)
signal checkpoint_reached(config: ConfigFile)
## The ambush caught Ethan at the gate (step 3); the app puts him back at the berth.
signal ambush_caught
## A paper or screen Ethan reads (the attacker's phone, step 3; Maya's recording, step 4).
signal paper_shown(words: String)
## A scene's lines as subtitles, and their end (step 4).
signal line_spoken(speaker: String, words: String)
signal lines_cleared
## Ethan out of the van to stand at `at` facing `toward` for a scene, and back in after it.
signal stand_ethan(at: Vector3, toward: Vector3)
signal seat_ethan
## A text on Ethan's phone (Maya's, step 4).
signal text_received(sender: String, words: String)
## The convoy saw him, or he lost it (step 5); the app puts him back at the junction.
signal intercept_failed(words: String)
## Maya's call with the convoy's timing (step 5): the app starts it on Mission 1's phone.
signal call_now(lines: Array)
## Lines to play as subtitles (C74: the father on the payphone's line).
signal lines_due(lines: Array)
## Down in the hangar's encounter, or the van heard on the airfield (step 6): the app fades and
## calls `retry_hangar`.
signal hangar_lost(heard: bool)
## Too slow in the standoff (spec §6.4, task 12): Adrian fired first; the app fades and calls
## `retry_standoff`.
signal standoff_lost
## The ending (step 8): begun (the app stops play), and over (the app goes to the title screen).
signal ending_started
signal game_finished

const Ambush = preload("ambush.gd")
const PhoneCall = preload("res://features/missions/night_freight/phone_call.gd")
const Scenes = preload("story_scenes.gd")
const Convoy = preload("convoy.gd")
const FreightTrain = preload("res://features/vehicles/freight_train/freight_train.gd")
const Roadblock = preload("roadblock.gd")
const WaterfrontReason = preload("waterfront_reason.gd")
const Encounter = preload("hangar_encounter.gd")
const Lily = preload("res://features/characters/lily/lily.gd")
const OfficeScene = preload("office_scene.gd")
const Adrian = preload("res://features/characters/adrian/adrian.gd")
const ScriptedSuv = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const TrailFollower = preload("res://features/vehicles/scripted_suv/trail_follower.gd")
const Epilogue = preload("epilogue.gd")
const BackLots = preload("res://features/environments/harbour_flats/back_lots.gd")
const Roadworks = preload("res://features/environments/harbour_flats/roadworks.gd")
## Step 8: police lights up the freight track from POLICE_FROM to POLICE_STOP, flashing; the
## reunion's length (its shots), the epilogue begun just before its last card ends.
const POLICE_FROM := Vector3(0.0, 0.0, 42.0)
const POLICE_STOP := Vector3(0.0, 0.0, 20.0)
const POLICE_SPEED := 4.5
const FLASH := 0.22
## Step 7: where Lily waits in the office, how near E takes her hand, where Maya receives her,
## and the scene at the service gate: Ethan between Maya and the gate, Adrian from the airfield.
const LILY_IN_OFFICE := Vector3(-1.2, 0.0, 0.6)
const TAKE_WITHIN := 1.6
const AT_MAYA := 4.5
const ETHAN_AT_GATE := Vector3(0.5, 0.0, 1.5)
const ADRIAN_FROM := Vector3(0.0, 0.0, -18.0)
const ADRIAN_AT := Vector3(0.0, 0.0, -5.5)
## Adrian's SUV (spec §6.4 step 11, §7.3; rework Plan C part 3b): where it waits on the hangar's
## apron when Lily is aboard (west of the van, clear of the plane's wings and the hangar), facing
## east; its gap behind the van; its stop at the service gate, from the gate (3 m behind Adrian's
## start), facing the gate; and its driver's door, in its own frame.
const ADRIAN_SUV_FROM := Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(930.0, 0.1, -138.0))
const ADRIAN_SUV_GAP := 22.0
const ADRIAN_SUV_STOP := Vector3(0.0, 0.0, -15.0)
const SUV_DOOR := Vector3(-1.5, 0.0, -0.8)
const LEAD_PACE := 1.1
## The standoff (spec §6.4, task 12; §7: the game's one slow motion): game seconds from play coming
## back to Adrian's draw; the time scale from the draw, and for how many game seconds; and how
## long from the draw until he fires. Claude Code's numbers (spec §15).
const STANDOFF_DRAW_AFTER := 4.0
const SLOW_SCALE := 0.3
const SLOW_FOR := 1.2
const REACT_FOR := 1.4
## Maya at the service gate (step 6): where she stands from the gate, and her handover (its
## words a draft, #359): the office, the three men, Adrian's pistol, the van left outside.
const MAYA_AT_GATE := Vector3(-4.5, 0.0, 5.0)
## Where the van stands for the gate scene: just out of the gate, nose out, right of Maya's car,
## clear of the line between Ethan and Adrian (the standoff's line of fire).
const VAN_AT_GATE := Vector3(6.0, 0.0, 5.0)
const GATE_POSE_BACK := 14.0
const INSIDE_GATE := 4.0
const AT_OFFICE := 1.6
## The decoy (steps 8-9; drafts, C03): each car's boot, Ethan's word when both are searched, and
## Maya's text after it: where Lily is, why Maya doesn't go in herself (the author's call, #469,
## #470: Adrian's men know her face), and the van left at the gate (they'd hear it).
const LEAD_CAR := "THE LEAD CAR'S BOOT.\n\nTwo holdalls. Bundled cash, used notes, more than a " \
	+ "driver earns in ten years.\n\nNo Lily."
const SECOND_CAR := "THE SECOND CAR'S BOOT.\n\nA zip bag of passports: Adrian's, under another " \
	+ "name, and four more.\n\nNo Lily."
const DECOY_LINES: Array = [["ETHAN", "She was never in them."]]
const MAYA_HANGAR := "Not in the cars? Then he's kept her at the hangar, in the office. Three of " \
	+ "his men. They know my face. Leave the van at the gate: they'd hear it."
## Where the race begins (spec §6.4 step 5): the coastal road at the east road's end; the van
## within AT_JUNCTION of it, still in the cut, whose bank hides the coastal road from it, the
## convoy and the train set off (the convoy appears unseen); after a failure the van back on the
## east road (RETRY_POSE), the race again once it comes within AT_JUNCTION.
const JUNCTION := Vector3(726.0, 0.0, 151.7)
const AT_JUNCTION := 56.0
## The train's moment (spec §6.4), seconds.
const TRAIN_MOMENT := 2.5
const AT_SERVICE := 9.0
const RETRY_POSE := Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(666.0, 0.1, 151.7))
## The train reaches the coastal crossing T_COASTAL after the race begins; its consist and seed.
const T_COASTAL := 20.0
const WAGONS := 12
const TRAIN_SEED := 4127
## Blocked: the gap a car is left beside the van in the stretch, at most.
const BLOCK_GAP := 2.4
const CALL_AFTER := 3.0
## The roadblock (steps 6-7): where the van stands when it begins again there (the chute's middle,
## facing south), how far south of it the convoy comes from, the words when he is caught (a draft).
const ROADBLOCK_POSE := Transform3D(Basis(Vector3.UP, PI), Vector3(724.4, 0.1, -85.0))
const ARRIVE_BACK := 70.0
const CAUGHT_AT_ROADWORKS := "They got you. Again at the roadworks."
## Maya's call as the night begins (step 4; its words drafts, C03): the convoy's route, why the
## back lots, the service gate's code.
const MAYA_ROUTE: Array = [
	["MAYA", "It's tonight. Two cars from the compound, up the coastal road to the airfield."],
	["ETHAN", "Is she with them?"],
	["MAYA", "She has to be. He won't let her out of his sight."],
	["ETHAN", "They'll be ahead of me."],
	["MAYA", "Not if you know a quicker way."],
	["ETHAN", "The back lots. There's a freight due on the port line. If I beat it over, it "
		+ "holds them at the crossing."],
	["MAYA", "The airfield's service gate, off the freight track. Two, four, one, seven."],
	["MAYA", "When you have her, bring her there. I'll be waiting."],
]
const MAYA_MODEL = preload("res://features/characters/maya/maya.glb")
const CAR = preload("res://features/environments/industrial_loop/art/town/sedan.glb")
## Where Maya waits (step 4): at the depot by her car, then at the viewpoint on the hill road.
const DEPOT_MEETING := Vector3(-16.0, 0.02, 100.0)
const VIEWPOINT_MEETING := Vector3(461.5, 0.0, -111.0)
const VALLEY := Vector3(200.0, 8.0, 90.0)
const MEET_WITHIN := 11.0
const FACE_TO_FACE := 2.3
## Checkpoint 1 resumes on the coastal road, where the phone was read.
const AWAY_POSE := Transform3D(Basis.IDENTITY, Vector3(726.0, 0.1, 60.0))
## The attacker's phone (step 3; its words a draft, #359): his thread with "M", whose number is
## the one saved in Ethan's own phone as Maya.
const PHONE := "A PHONE, NOT YOURS. ITS SCREEN STILL ON.\n\nM  (360) 555-0148\n\n" \
	+ "M  23:36  BR 048 takes the waterfront job. Berth 2, 01:40. He'll come alone.\n" \
	+ "   23:39  He trusts the dispatcher?\n" \
	+ "M  23:42  He trusts me.\n\n" \
	+ "(360) 555-0148: the number saved in your phone as MAYA."
const PHONE_NOTE := "That's Maya's number."
const STOPPED := 0.4

const MISSION := "last_run"
const NAME := "Last Run"
## Mission 3 (C71): Last Run's code plays as two missions; this one until the confrontation at the
## depot has played.
const DEAD_FREIGHT := "Dead Freight"
const PLACES: Array[String] = ["The gas station", "Away from the waterfront", "The viewpoint",
	"The airfield gate", "The hangar"]
const NEXT: Array[String] = ["The waterfront", "The viewpoint", "The airfield", "The hangar",
	"Home"]
const START := Transform3D(Basis(Vector3.UP, PI), Vector3(-28.0, 0.1, 93.0))
## Dead Freight's opening at the 24-hour gas station (C74; `town_station.gd`): the van in the lane
## between the islands, facing east; the pump by its driver's door; the store's counter, inside,
## where he pays the cashier (the author, 2026-12-20: "where ethan can walk into and pay"); the
## payphone on the sidewalk. Words are drafts for the author (C03); neither the son nor the father
## is named.
const STATION_START := Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(15.0, 0.1, 181.0))
## Where Last Run opens, TWO DAYS LATER (spec §6.4: the gas station's lot before dawn, Ethan has
## been sleeping in the van): nose-in at the east end of the parking before the closed shops.
const TRUCK_LOT := Transform3D(Basis(Vector3.UP, PI), Vector3(50.9, 0.1, 184.6))
const PUMP_AT := Vector3(17.4, 0.1, 179.95)
const COUNTER_AT := Vector3(9.6, 0.25, 191.3)
const PAYPHONE_AT := Vector3(-1.2, 0.25, 187.85)
const SPOT_NEAR := 1.8
const DISPATCHER := "NORTHLINE DISPATCH · K. MARSH"
const DISPATCH_TEXT := "Talk to the police and this goes with you. One last pickup: berth 2, " \
	+ "01:40. Do it and it disappears."
const VIDEO := "VIDEO  ·  0:14\n\nA bus shelter's camera, Thursday, 23:52. Rain.\n\nA van comes " \
	+ "down the hill road, lights full on.\nA man steps onto the crossing.\nThe van: BR 048.\n\n" \
	+ "It does not stop."
const FATHER_ON_THE_LINE: Array = [
	["", "The phone rings four times."],
	["FATHER", "Hello?"],
	["FATHER", "...Is that you?"],
	["FATHER", "Hello? Please. Say something."],
	["", "You can't. You put the receiver back."],
]
## The ending played (C74): Ethan's call to the father, the number from the poster, before the
## police reach him; its words are drafts for the author (C03), the father unnamed.
const CALL_LINES: Array = [
	["", "The number from the poster. It rings once."],
	["FATHER", "Hello?"],
	["ETHAN", "The van on the hill road. Thursday night."],
	["ETHAN", "It was me."],
	["", "Neither of you hangs up. Far off, sirens."],
]
## Lily taken out without hand-holding (C74, C70's intent; the author's dislike of Ethan walking her
## by the hand): he kneels by her at the office door and says the line; after a fade he is at the
## wheel on the apron before the hangar, Lily with him (hidden until Plan C seats her); her lines in
## the van; at the service gate she is already in Maya's car. Words are drafts for the author (C03).
const AT_THE_WHEEL := Transform3D(Basis.IDENTITY, Vector3(960.0, 0.1, -140.0))
const WHEEL_LINES_AFTER := 3.0
const WHEEL_LINES: Array = [
	["LILY", "Are you really my uncle?"],
	["ETHAN", "I really am. I used to drive your mom to school in a truck like this."],
	["LILY", "Can we go for a drive? A real one?"],
	["ETHAN", "When this is over. I promise."],
]
const MAYA_PLEASE: Array = [
	["MAYA", "Ethan? Where are you?"],
	["ETHAN", "Getting gas."],
	["MAYA", "Whatever they want, do it. Please."],
	["ETHAN", "Maya. What do you know?"],
	["MAYA", "Just do it. Please."],
]
const TITLE_EYE := Vector3(3.2, 1.0, -9.5)
const TITLE_LOOK := Vector3(1.3, 1.3, 0.7)
const TITLE_FOV := 32.0

var vehicle: CharacterBody3D
var stage: int = 0
var recovery_pose := START
var fleeing: bool = false
var active: bool = false:
	set(value):
		active = value
		if not value:
			_free_adrians_suv()
		if not value and _slowed:
			_set_slow(false)
		if not value and encounter != null:
			encounter.call("set_running", false)
			encounter.call("stand_off", false)
			(encounter.get("handgun") as Node).set("armed", false)
var driver: Node3D
## The waterfront's terminal (step 3); the app gives it.
var waterfront: Node3D
## The ambush at berth 2 (step 3), at stage 0.
var ambush: Node
## The app's cutscene director: playing shots, and whether it is (the ambush's cutscene).
var play_cutscene: Callable
## The app's (rework Plan E part 1): plays a moment inside play, a one-shot shot (spec §7.4).
var play_moment: Callable
## The app's: whether one of the moments is playing (the ambush's men hold still for it).
var moment_playing: Callable
## The moments played since this load, each once (a retry doesn't replay them).
var _moments := {}
## The app's: keeps the screen black when the next scene ends (the hangar office's fade, so no frame
## of play shows before he is at the wheel).
var cover_after_cutscene: Callable
var cutscene_playing: Callable
## Maya and her car (step 4), and where she waits.
var maya: Node3D
var maya_car: Node3D
var depot_meeting := DEPOT_MEETING
var viewpoint_meeting := VIEWPOINT_MEETING
## Where stage 1 stands: "depot", "confrontation", "recording", "viewpoint", "reconciliation".
var story := ""
## The convoy (step 5) and the airfield it drives to; the app gives the airfield.
var convoy: Node
## The port line, the roadworks and the container yard (the world's), and the train.
var port_line: Node3D
var roadworks: Node3D
var container_yard: Node3D
var train: Node3D
var roadblock: Node
var _ring_clock := 0.0
var _rang := false
var _at_roadblock := false
var airfield: Node3D
## The hangar's guard encounter (step 6), from stage 3.
var encounter: Node
## Lily and Adrian (step 7).
var lily: Node3D
var adrian: Node3D
var adrian_suv: Node3D
var _adrian_follower: Node
var _adrian_from := Vector3.ZERO
var _adrian_out := true
var _scene_clock := 0.0
var _family_leaving := false
var _family_destination := Vector3.ZERO
var _lily_destination := Vector3.ZERO
## The ending (step 8): the police lights, the epilogue, and where it stands ("", "reunion",
## "epilogue", "done").
var police: Node3D
var epilogue: Node
var _ending_phase := ""
var _reunion_duration := 0.0
var _police_lights: Array[OmniLight3D] = []
var _lines: Array = []
var _line_clock := 0.0
var _line_next := 0
var _scene_started := false
## Its opening still to play: set only in the save Mission 2's end leaves.
var opening_pending := false
## Dead Freight's steps at the gas station before the drive (C74): "fill", "pay", "call",
## "listening", then "drive".
var station_step := "drive"
var _listen_left := -1.0
var _reason: WaterfrontReason
var _reason_seen := false
## The ending's call and the gun put down (C74).
var _call_left := -1.0
## The hangar office as Lily is found in it (rework Plan D part 2, `office_scene.gd`), from stage 4
## until she is aboard; and whether its scene has begun playing.
var _office_scene: Node3D
var _office_started := false
var _memo_left := -1.0
var _wheel_clock := -1.0
var _wheel_lines_sent := false
var _called := false
var _gun_down := false
## The standoff (spec §6.4, task 12): where Ethan and Adrian stand at the gate, its clock, the slow
## time left, the time left before Adrian fires, and how often it has been begun again.
var standoff_retries := 0
var _ethan_at := Vector3.ZERO
var _adrian_at := Vector3.ZERO
var _standoff_clock := 0.0
var _slow_left := 0.0
var _react_left := -1.0
var _standoff_over := false
var _slowed := false

var _shown := ""
var _title := ""


static func valid_progress(config: ConfigFile) -> bool:
	var value: Variant = config.get_value("run", "stage", -1)
	return config.get_value("save", "mission", "") == MISSION and value is int and value >= 0 \
		and value < PLACES.size()


static func start_progress() -> ConfigFile:
	var config := ConfigFile.new()
	config.set_value("save", "mission", MISSION)
	config.set_value("run", "stage", 0)
	return config


func configure(van: CharacterBody3D, config: ConfigFile) -> void:
	_moments = {}
	vehicle = van
	_free_adrians_suv()
	stage = config.get_value("run", "stage")
	recovery_pose = AWAY_POSE if stage == 1 else STATION_START
	station_step = "fill" if stage == 0 else "drive"
	_listen_left = -1.0
	if _reason != null:
		_reason.clear()
		_reason = null
	_call_left = -1.0
	_called = false
	_gun_down = false
	standoff_retries = 0
	_standoff_over = false
	_set_slow(false)
	_ending_phase = ""
	_reunion_duration = 0.0
	if epilogue != null:
		epilogue.queue_free()
		epilogue = null
	if police != null:
		police.visible = false
	opening_pending = stage == 0 and bool(config.get_value("run", "opening", false))
	vehicle.recover(recovery_pose)
	vehicle.call("unload")
	(vehicle.get_node("VanPresentation") as Node).call("set_paint", Color.WHITE)
	_place_maya(stage == 1)
	story = "depot" if stage == 1 else ""
	_at_roadblock = stage == 2 and String(config.get_value("run", "at", "")) == "roadblock"
	if stage == 2:
		story = "call"
		_ring_clock = 0.0
		_rang = false
		recovery_pose = Transform3D(Basis(Vector3.UP, PI / 2.0), _on_ground(VIEWPOINT_MEETING
			+ Vector3(-6.0, 0.0, 0.0)) + Vector3.UP * 0.1)
		vehicle.recover(recovery_pose)
	if stage >= 3 and airfield != null:
		var gate: Vector3 = airfield.get("service_gate")
		recovery_pose = Transform3D(Basis.IDENTITY, _on_ground(gate + Vector3(0.0, 0.0,
			GATE_POSE_BACK)) + Vector3.UP * 0.1)
		vehicle.recover(recovery_pose)
		airfield.call("open_service_now")
	if stage == 3:
		story = "hangar"
	if airfield != null:
		if stage == 3:
			airfield.call("start_engine", true)
		else:
			airfield.call("stop_engine")
	if stage == 4:
		story = "lily"
		_maya_at_gate()
	_ensure_convoy()
	_ensure_encounter()
	_ensure_roadblock()
	_ensure_ambush()
	_ensure_family()
	_drop_lines()
	if _at_roadblock:
		_to_roadblock()
	_shown = ""
	_update_objective()


## The ambush at berth 2 (Dead Freight's fight), at stage 0, sharing the hangar encounter's gun.
func _ensure_ambush() -> void:
	if stage == 0 and waterfront != null and encounter != null:
		if ambush == null:
			ambush = Ambush.new()
			ambush.name = "Ambush"
			add_child(ambush)
			ambush.connect("caught", func() -> void: ambush_caught.emit())
			ambush.connect("escaped_now", _away_from_wharf)
		ambush.set("play_cutscene", play_cutscene)
		ambush.set("play_moment", _moment)
		ambush.set("cutscene_playing", cutscene_playing)
		ambush.set("moment_playing", func() -> bool: return moment_playing.is_valid() \
			and bool(moment_playing.call()))
		ambush.call("setup", vehicle, driver, waterfront, encounter.get("handgun"))
		ambush.call("reset")
	elif ambush != null:
		ambush.queue_free()
		ambush = null


## Out through the wharf's gate with the leader's phone read (Dead Freight's end, spec §6.3):
## stage 1, the depot next.
func _away_from_wharf() -> void:
	stage = 1
	story = "depot"
	recovery_pose = AWAY_POSE
	_stand_maya(DEPOT_MEETING, true)
	ambush.queue_free()
	ambush = null
	var config := start_progress()
	config.set_value("run", "stage", stage)
	checkpoint_reached.emit(config)
	_update_objective()


## The fight Ethan is in: the wharf's while it runs, else the hangar's (the app's aim, fire and
## meters read it).
func fight() -> Node:
	if ambush != null and ambush.get("fight") != null \
			and bool((ambush.get("fight") as Node).get("running")):
		return ambush.get("fight")
	if roadblock != null and roadblock.get("fight") != null \
			and bool((roadblock.get("fight") as Node).get("running")):
		return roadblock.get("fight")
	return encounter


func recover() -> void:
	vehicle.recover(recovery_pose)


func _ensure_encounter() -> void:
	if encounter == null and airfield != null and driver != null:
		encounter = Encounter.new()
		encounter.name = "HangarEncounter"
		add_child(encounter)
		encounter.call("build", airfield, driver, vehicle)
		encounter.connect("down_and_out", func() -> void: hangar_lost.emit(false))
		encounter.connect("heard_van", func() -> void: hangar_lost.emit(true))
	if encounter != null:
		encounter.call("reset")
		encounter.get("handgun").set("armed", stage >= 1)
		encounter.call("set_running", stage == 3)


## Lily in the office and Adrian out of sight (step 7), from stage 4.
func _ensure_family() -> void:
	if airfield == null:
		return
	if lily == null:
		lily = Lily.new()
		lily.name = "Lily"
		add_child(lily)
		adrian = Adrian.new()
		adrian.name = "Adrian"
		add_child(adrian)
	lily.following = false
	lily.call("go_to", Vector3.INF, Vector3.ZERO)
	var office := airfield.get("office") as Node3D
	var door: Vector3 = airfield.get("office_door")
	lily.global_position = _on_ground(office.global_position + LILY_IN_OFFICE)
	var look := door - lily.global_position
	lily.rotation.y = atan2(look.x, look.z)
	lily.visible = stage == 4
	adrian.visible = false
	adrian.call("reset")
	if driver != null:
		driver.set("lead_pace", 0.0)
		driver.call("grip", Vector3.ZERO, Vector3.ZERO, 0.0)
	_free_office()
	if stage == 4 and lily.visible:
		_office_scene = OfficeScene.new()
		_office_scene.name = "OfficeScene"
		add_child(_office_scene)
		_office_scene.call("stage", airfield, lily)
		_office_scene.connect("spoke", func(speaker: String, words: String) -> void:
			line_spoken.emit(speaker, words))
		_office_scene.connect("quiet", func() -> void: lines_cleared.emit())


## E by Lily (spec §7.3, M4 the hangar office): Ethan in the doorway, the office's scene played.
func _play_office() -> void:
	if _office_scene == null:
		_lily_aboard()
		return
	_office_started = false
	stand_ethan.emit(_office_scene.call("doorway"), lily.global_position)
	if cover_after_cutscene.is_valid():
		cover_after_cutscene.call()
	play_cutscene.call(_office_scene.call("shots"))
	_office_scene.call("follow")


func _free_office() -> void:
	if _office_scene != null:
		_office_scene.queue_free()
		_office_scene = null


## Maya by her car just outside the service gate (step 6), facing the way he comes.
func _maya_at_gate() -> void:
	var gate: Vector3 = airfield.get("service_gate")
	_stand_maya(_on_ground(gate + MAYA_AT_GATE), true)
	var look := gate + Vector3(0.0, 0.0, GATE_POSE_BACK) - maya.global_position
	maya.rotation.y = atan2(look.x, look.z)


func _flat_to(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Where Ethan's left elbow points while he holds Lily's hand: out to his left and back.
func _ethan_elbow() -> Vector3:
	var yaw: float = driver.call("facing_yaw")
	var ahead := Vector3(sin(yaw), 0.0, cos(yaw))
	var left := Vector3.UP.cross(ahead).normalized()
	return driver.global_position + left * 0.45 + Vector3.UP * 1.0 - ahead * 0.25


## At Maya with Lily (step 7): Lily goes to her; Adrian comes through the gate; the scene.
func _gate_scene() -> void:
	story = "gate_scene"
	var gate: Vector3 = airfield.get("service_gate")
	vehicle.recover(Transform3D(Basis(Vector3.UP, PI), _on_ground(gate + VAN_AT_GATE)
		+ Vector3.UP * 0.1))
	driver.set("lead_pace", 0.0)
	driver.call("grip", Vector3.ZERO, Vector3.ZERO, 0.0)
	var maya_at := maya.global_position
	var ethan_at := _on_ground(gate + ETHAN_AT_GATE)
	_family_leaving = false
	_family_destination = _on_ground(maya_at + Scenes.FAMILY_RETREAT)
	_lily_destination = _on_ground(_family_destination + Vector3(0.7, 0.0, 0.3))
	var adrian_at := _on_ground(gate + ADRIAN_AT)
	var adrian_from := _on_ground(gate + ADRIAN_FROM)
	if is_instance_valid(adrian_suv):
		var stop := Transform3D(Basis(Vector3.UP, PI), _on_ground(gate + ADRIAN_SUV_STOP))
		_adrian_follower.call("stop_at", stop)
		adrian_from = _on_ground(stop * SUV_DOOR)
	_adrian_from = adrian_from
	_ethan_at = ethan_at
	_adrian_at = adrian_at
	var beside := (ethan_at - maya_at)
	beside.y = 0.0
	if lily.visible:
		lily.call("go_to", maya_at + beside.normalized() * 0.7 + Vector3(0.0, 0.0, 0.3), maya_at)
	_adrian_out = not is_instance_valid(_adrian_follower)
	adrian.visible = _adrian_out
	if _adrian_out:
		_step_out()
	var look := adrian_at - maya_at
	maya.rotation.y = atan2(look.x, look.z)
	stand_ethan.emit(ethan_at, adrian_at)
	_lines = Scenes.GATE_LINES
	_line_clock = 0.0
	_line_next = 0
	_scene_clock = 0.0
	_scene_started = false
	play_cutscene.call(Scenes.gate_confrontation(maya_at, ethan_at, adrian_at, adrian_from))
	_update_objective()


## Adrian out of his SUV's driver's door (or from where he walks in, with no SUV) and walking to
## where he speaks.
func _step_out() -> void:
	adrian.visible = true
	adrian.call("place", _adrian_from, _ethan_at)
	adrian.call("walk_to", _adrian_at)


## The gate scene's clock: its lines, Adrian's talk, Ethan's rifle raised on him at RAISE_AT; at
## its end, played or skipped, the standoff (spec §6.4, task 12).
func _run_gate_scene(delta: float) -> void:
	_scene_clock += delta
	_scene_started = _scene_started or bool(cutscene_playing.call())
	if not _adrian_out and (not is_instance_valid(_adrian_follower)
			or bool(_adrian_follower.get("stopped"))):
		_adrian_out = true
		_step_out()
	if not _lines.is_empty():
		_talk(delta)
	_retreat_family(delta)
	var talking := false
	for span: Array in Scenes.ADRIAN_TALKS:
		talking = talking or (_scene_clock >= float(span[0]) and _scene_clock < float(span[1]))
	adrian.call("talk", talking)
	if _scene_clock >= Scenes.RAISE_AT:
		driver.call("set_aiming", true, encounter.get("handgun"))
		driver.call("aim_toward", _adrian_chest())
	if _scene_started and not bool(cutscene_playing.call()):
		_begin_standoff()


## The standoff (spec §6.4, task 12): Maya away by her car with Lily in it, Adrian standing where he
## stopped, Ethan's rifle on him, play back; no round is fired until Adrian draws.
func _begin_standoff() -> void:
	story = "standoff"
	if is_instance_valid(_adrian_follower):
		_adrian_follower.call("finish")
	_adrian_out = true
	_drop_lines()
	lines_cleared.emit()
	maya.global_position = _family_destination
	var to_car := maya_car.global_position - maya.global_position
	maya.rotation.y = atan2(to_car.x, to_car.z)
	_maya_play("Idle")
	adrian.visible = true
	adrian.call("place", _adrian_at, driver.global_position)
	_standoff_clock = 0.0
	_react_left = -1.0
	_standoff_over = false
	_set_slow(false)
	_lines = Scenes.STANDOFF_LINES
	_line_clock = 0.0
	_line_next = 0
	encounter.call("stand_off", true)
	driver.call("aim_toward", _adrian_chest())
	_update_objective()


## The standoff's clock: Adrian's last words; his draw, time slowed and the fire unlocked; struck
## in the window, he goes down; else he fires first.
func _run_standoff(delta: float) -> void:
	if _standoff_over:
		return
	_standoff_clock += delta
	if not _lines.is_empty():
		_talk(delta)
	if bool(adrian.get("hit")):
		_adrian_down()
		return
	if not bool(adrian.get("drawn")):
		var talking := false
		for span: Array in Scenes.STANDOFF_TALKS:
			talking = talking or (_standoff_clock >= float(span[0])
				and _standoff_clock < float(span[1]))
		adrian.call("talk", talking)
		if _standoff_clock >= STANDOFF_DRAW_AFTER:
			adrian.call("draw_at", _ethan_chest())
			encounter.set("fire_locked", false)
			_react_left = REACT_FOR
			_slow_left = SLOW_FOR
			_set_slow(true)
		return
	_slow_left -= delta
	if _slowed and _slow_left <= 0.0:
		_set_slow(false)
	_react_left -= delta
	if _react_left <= 0.0:
		_standoff_over = true
		_set_slow(false)
		adrian.call("fire_at", _ethan_chest())
		driver.call("flinch")
		encounter.call("stand_off", false)
		standoff_lost.emit()


## Struck in the window: time normal again, his fall under a beat of black, then seen from far off
## with the rain between (`Scenes.adrian_falls`).
func _adrian_down() -> void:
	_standoff_over = true
	_set_slow(false)
	encounter.call("stand_off", false)
	_drop_lines()
	lines_cleared.emit()
	story = "fallen"
	_scene_started = false
	_lines = Scenes.FALL_LINES
	_line_clock = 0.0
	_line_next = 0
	play_cutscene.call(Scenes.adrian_falls(adrian.global_position, _ethan_at))
	adrian.call("fall")
	_update_objective()


## After the fall's shots, played or skipped: Maya and Lily together, and the story goes home
## (step 8).
func _run_fallen(delta: float) -> void:
	_scene_started = _scene_started or bool(cutscene_playing.call())
	if not _lines.is_empty():
		_talk(delta)
	if _scene_started and not bool(cutscene_playing.call()):
		maya.global_position = _family_destination
		lily.global_position = _lily_destination
		lily.visible = true
		lily.call("go_to", _lily_destination, _family_destination)
		_maya_play("Idle")
		lines_cleared.emit()
		_drop_lines()
		story = "home"
		_update_objective()


## Begun again after Adrian fired first (the app's fade): the rifle full, Ethan where he stood at
## the gate, Adrian standing, and no cutscene.
func retry_standoff() -> void:
	standoff_retries += 1
	(encounter.get("handgun") as Node).call("refill")
	stand_ethan.emit(_ethan_at, _adrian_at)
	_begin_standoff()


func _adrian_chest() -> Vector3:
	return adrian.global_position + Vector3.UP * 1.3


func _ethan_chest() -> Vector3:
	return driver.global_position + Vector3.UP * 1.4


## The game's one slow motion (spec §7): Engine.time_scale, this mission's alone; normal whenever
## the standoff ends, begins again or is left, and while the game is paused.
func _set_slow(on: bool) -> void:
	_slowed = on
	if not on:
		_slow_left = 0.0
	Engine.time_scale = SLOW_SCALE if on and is_inside_tree() and not get_tree().paused else 1.0


func _notification(what: int) -> void:
	if not _slowed:
		return
	if what == NOTIFICATION_PAUSED:
		Engine.time_scale = 1.0
	elif what == NOTIFICATION_UNPAUSED:
		Engine.time_scale = SLOW_SCALE
	elif what == NOTIFICATION_EXIT_TREE:
		_slowed = false
		Engine.time_scale = 1.0


func _retreat_family(delta: float) -> void:
	if _scene_clock < Scenes.FAMILY_LEAVES_AT:
		return
	if not _family_leaving:
		_family_leaving = true
		if lily.visible:
			lily.call("go_to", _lily_destination, _family_destination, LEAD_PACE)
	var to := _family_destination - maya.global_position
	var moving := to.length() > 0.03
	if moving:
		maya.global_position = maya.global_position.move_toward(_family_destination,
			LEAD_PACE * delta)
	else:
		to = maya_car.global_position - maya.global_position
	if Vector2(to.x, to.z).length_squared() > 0.0001:
		maya.rotation.y = lerp_angle(maya.rotation.y, atan2(to.x, to.z),
			1.0 - exp(-6.0 * delta))
	_maya_play("Walk" if moving else "Idle")


## The reunion (step 8): Ethan walks to Maya and Lily, they speak, police lights come up the
## track, the cards; the epilogue starts under the last card and ends the game.
func _run_ending(delta: float) -> void:
	if _ending_phase == "":
		if not _gun_down:
			_follow_call(delta)
			return
		_start_reunion()
		return
	_scene_clock += delta
	if _ending_phase == "reunion":
		if not _lines.is_empty():
			_talk(delta)
		_move_police(delta)
		if _scene_clock >= _reunion_duration - 0.15:
			_start_epilogue()
	elif _ending_phase == "epilogue" and not bool(cutscene_playing.call()):
		driver.set("held", true)


func _start_reunion() -> void:
	_ending_phase = "reunion"
	_scene_clock = 0.0
	ending_started.emit()
	var gate: Vector3 = airfield.get("service_gate")
	var maya_at := maya.global_position
	var ethan_at := driver.global_position
	var across := Vector3(ethan_at.x - maya_at.x, 0.0, ethan_at.z - maya_at.z).normalized()
	var to: Array[Vector3] = [maya_at + across * 1.2]
	driver.call("walk_to", to)
	var police_from := _on_ground(gate + POLICE_FROM)
	_ensure_police()
	police.global_position = police_from
	police.visible = true
	_lines = Scenes.REUNION_LINES
	_line_clock = 0.0
	_line_next = 0
	var shots := Scenes.reunion(maya_at, ethan_at, police_from)
	_reunion_duration = 0.0
	for shot: Dictionary in shots:
		_reunion_duration += float(shot["seconds"])
	play_cutscene.call(shots)


## Two lights, blue and red, on a bar a patrol car's height up, flashing in turn.
func _ensure_police() -> void:
	if police != null:
		return
	police = Node3D.new()
	police.name = "PoliceLights"
	add_child(police)
	for index in range(2):
		var light := OmniLight3D.new()
		light.light_color = Color(0.15, 0.3, 1.0) if index == 0 else Color(1.0, 0.08, 0.06)
		light.omni_range = 18.0
		light.light_energy = 0.0
		police.add_child(light)
		light.position = Vector3(0.45 * (1.0 if index == 0 else -1.0), 1.55, 0.0)
		_police_lights.append(light)


func _move_police(delta: float) -> void:
	var gate: Vector3 = airfield.get("service_gate")
	var stop := _on_ground(gate + POLICE_STOP)
	var to := stop - police.global_position
	to.y = 0.0
	police.global_position += to.normalized() * minf(to.length(), POLICE_SPEED * delta)
	var turn := int(_scene_clock / FLASH) % 2
	for index in range(_police_lights.size()):
		_police_lights[index].light_energy = 6.0 if index == turn else 0.0


func _start_epilogue() -> void:
	_ending_phase = "epilogue"
	epilogue = Epilogue.new()
	epilogue.name = "Epilogue"
	add_child(epilogue)
	epilogue.connect("finished", func() -> void:
		_ending_phase = "done"
		police.visible = false
		game_finished.emit())
	var size := Vector2i(driver.get_viewport().get_visible_rect().size)
	epilogue.call("play", size)


## Back at the service gate after he went down, or they heard the van (step 6): on foot just
## inside it, the van outside, every man at his post, the gun full.
func retry_hangar() -> void:
	var gate: Vector3 = airfield.get("service_gate")
	vehicle.recover(recovery_pose)
	encounter.call("reset")
	var hangar: Vector3 = airfield.get("hangar_at")
	stand_ethan.emit(_on_ground(gate + Vector3(0.0, 0.0, -INSIDE_GATE)), hangar)


## The handover's lines, without a cutscene: each shown its time, then cleared; true once the
## last has been shown its time.
func _talk(delta: float) -> bool:
	_line_clock += delta
	while _line_next < _lines.size() and _line_clock >= float(_lines[_line_next][0]):
		var line: Array = _lines[_line_next]
		line_spoken.emit(String(line[1]), String(line[2]))
		_maya_play("TalkSad" if String(line[1]) == "MAYA" else "Idle")
		_line_next += 1
	if _line_next > 0 and _line_next < _lines.size():
		var shown: Array = _lines[_line_next - 1]
		if _line_clock > float(shown[0]) + float(shown[3]):
			lines_cleared.emit()
	var last: Array = _lines[_lines.size() - 1]
	if _line_next >= _lines.size() and _line_clock > float(last[0]) + float(last[3]):
		lines_cleared.emit()
		_maya_play("Idle")
		_drop_lines()
		return true
	return false


## A scene's lines let go: a new empty list, as the scripts (`story_scenes.gd`) are constants and
## read-only.
func _drop_lines() -> void:
	_lines = []


## Maya and her car at the depot (`at_depot`), or out of sight.
func _place_maya(at_depot: bool) -> void:
	if maya == null:
		maya = MAYA_MODEL.instantiate() as Node3D
		maya.name = "Maya"
		maya.set_meta("model", MAYA_MODEL.resource_path)
		add_child(maya)
		maya_car = CAR.instantiate() as Node3D
		maya_car.name = "MayasCar"
		add_child(maya_car)
		_maya_play("Idle")
	viewpoint_meeting = _on_ground(VIEWPOINT_MEETING)
	_stand_maya(DEPOT_MEETING if at_depot else Vector3(0.0, -50.0, 0.0), at_depot)


func _stand_maya(at: Vector3, shown: bool) -> void:
	maya.visible = shown
	maya_car.visible = shown
	maya.global_position = at
	maya_car.global_position = at + Vector3(4.2, 0.0, 2.5)
	maya_car.rotation.y = PI / 2.0
	var look := START.origin - at if at == DEPOT_MEETING else VALLEY - at
	maya.rotation.y = atan2(look.x, look.z)


func _maya_play(clip: String) -> void:
	var player := maya.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	if player.current_animation != clip:
		player.play(clip, 0.3)


func _on_ground(at: Vector3) -> Vector3:
	if vehicle == null:
		return at
	var skip: Array[RID] = [vehicle.get_rid()]
	if is_instance_valid(adrian_suv):
		skip.append((adrian_suv as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 120.0, at
		+ Vector3.DOWN * 60.0, 1, skip)
	var hit := vehicle.get_world_3d().direct_space_state.intersect_ray(query)
	return hit["position"] if not hit.is_empty() else at


## A scene (step 4): Ethan out to stand facing Maya, its shots played, its lines spoken.
func _play_scene(shots: Array, lines: Array, ethan_at: Vector3) -> void:
	stand_ethan.emit(ethan_at, maya.global_position)
	var look := ethan_at - maya.global_position
	maya.rotation.y = atan2(look.x, look.z)
	_lines = lines
	_line_clock = 0.0
	_line_next = 0
	_scene_started = false
	play_cutscene.call(shots)


func _run_lines(delta: float) -> bool:
	if _lines.is_empty():
		return false
	_line_clock += delta
	_scene_started = _scene_started or bool(cutscene_playing.call())
	while _line_next < _lines.size() and _line_clock >= float(_lines[_line_next][0]):
		var line: Array = _lines[_line_next]
		line_spoken.emit(String(line[1]), String(line[2]))
		_maya_play("TalkSad" if String(line[1]) == "MAYA" else "Idle")
		_line_next += 1
	if _line_next > 0:
		var last: Array = _lines[_line_next - 1]
		if _line_clock > float(last[0]) + float(last[3]):
			lines_cleared.emit()
			_maya_play("Idle")
	if _scene_started and not bool(cutscene_playing.call()):
		lines_cleared.emit()
		_drop_lines()
		seat_ethan.emit()
		return true
	return false


func _near(at: Vector3) -> bool:
	return bool(vehicle.get("occupied")) and absf(float(vehicle.get("speed"))) < STOPPED \
		and Vector2(vehicle.global_position.x - at.x, vehicle.global_position.z - at.z).length() \
		< MEET_WITHIN


func _ensure_convoy() -> void:
	if convoy == null and airfield != null:
		convoy = Convoy.new()
		convoy.name = "Convoy"
		add_child(convoy)
		convoy.connect("failed", _failed)
	if convoy != null:
		convoy.set("vehicle", vehicle)
		convoy.set("line", port_line)
		convoy.set("blocker", _van_blocks)
		convoy.call("stop")
	if train == null and port_line != null:
		train = FreightTrain.new()
		train.name = "FreightTrain"
		add_child(train)
		train.call("setup", port_line, container_yard, WAGONS, TRAIN_SEED)
	if train != null:
		train.call("clear")
	if port_line != null:
		port_line.call("restore")


## The race begun (step 5): the line's crossings restored, the convoy setting off north, the
## train out of the tunnel to reach the coastal crossing T_COASTAL from now.
func _start_race() -> void:
	story = "race"
	recovery_pose = RETRY_POSE
	port_line.call("restore")
	convoy.call("start_race")
	var coastal := float(port_line.call("along_of", float(port_line.get("CROSSINGS")[0])))
	train.call("run", coastal - FreightTrain.CRUISE * T_COASTAL, FreightTrain.CRUISE)
	_update_objective()


## Each tick of the race: any of the van's body (its corners, sides, front and back) within the
## train's is a crash; the train halts there, before it can shove the van along the line. The
## train's moment waits until he is over the line, the train still across the coastal crossing
## and the van's way clear for the shot, never in the race's deciding seconds.
func _race_rules() -> void:
	if not _moments.has("train") and story == "block" and _train_on_coastal() \
			and bool(vehicle.call("clear_ahead", TRAIN_MOMENT)):
		_moment("train", _train_shot())
	if train == null:
		return
	var ahead := -vehicle.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var right := ahead.cross(Vector3.UP)
	for along in [2.52, 0.0, -3.01]:
		for side in [-1.0, 0.0, 1.0]:
			var point: Vector3 = vehicle.global_position + ahead * float(along) \
				+ right * float(side)
			if bool(train.call("occupies", point, 0.25)):
				train.call("halt")
				_failed("The train.")
				return


## Whether the train is across the coastal crossing now, between him and the convoy.
func _train_on_coastal() -> bool:
	if train == null or port_line == null:
		return false
	var crossing := Vector3(JUNCTION.x, 0.0, float(port_line.get("LINE_Z")))
	return bool(train.call("occupies", crossing, 0.0))


## The roadblock's men (step 7), built once, out of sight until the convoy stops short there.
func _ensure_roadblock() -> void:
	if roadblock == null and convoy != null and encounter != null:
		roadblock = Roadblock.new()
		roadblock.name = "Roadblock"
		add_child(roadblock)
		roadblock.connect("caught", func() -> void: _failed(CAUGHT_AT_ROADWORKS))
	if roadblock != null:
		roadblock.set("play_moment", _moment)
		roadblock.set("moment_playing", func() -> bool: return moment_playing.is_valid() \
			and bool(moment_playing.call()))
		roadblock.call("setup", vehicle, driver, port_line, convoy, encounter.get("handgun"))
		roadblock.call("reset")


## The roadblock again (its checkpoint loaded, or caught there): the van in the chute facing south,
## its lights off; the train gone, the crossings restored; the men in their cars, his health full;
## the convoy coming from ARRIVE_BACK south of the van. WAIT.
func _to_roadblock() -> void:
	story = "wait"
	vehicle.recover(Transform3D(ROADBLOCK_POSE.basis, _on_ground(ROADBLOCK_POSE.origin)
		+ Vector3.UP * 0.1))
	recovery_pose = ROADBLOCK_POSE
	vehicle.set("headlights_on", false)
	vehicle.set("high_beams", false)
	if train != null:
		train.call("clear")
	if port_line != null:
		port_line.call("restore")
	if roadblock != null:
		roadblock.call("reset")
	var front := ROADBLOCK_POSE.origin.z + (ROADBLOCK_POSE.basis * Vector3.FORWARD).z * 2.52
	convoy.call("arrive", maxf(front, ROADBLOCK_POSE.origin.z) + ARRIVE_BACK)
	_update_objective()


## Play given back after the title (the app's): at the roadblock the van's lights off again (the
## title's shot lit them).
func restore_place() -> void:
	if _at_roadblock and story == "wait":
		vehicle.set("headlights_on", false)
		vehicle.set("high_beams", false)


## Lost (the race, or caught at the roadblock): the race again, or the roadblock once it is reached.
func retry_intercept() -> void:
	if _at_roadblock:
		_to_roadblock()
	else:
		retry_race()


## The race or the roadblock lost (seen, through, the train, or caught): the app takes him back
## (`retry_intercept`).
func _failed(words: String) -> void:
	if story not in ["race", "block", "wait", "blind", "fight"]:
		return
	story = "lost"
	intercept_failed.emit(words)


## Back on the east road short of the junction after the race was lost: the convoy back in its
## places out of sight, the train back in the tunnel, the crossings restored; the race again once
## he comes within AT_JUNCTION.
func retry_race() -> void:
	vehicle.recover(Transform3D(RETRY_POSE.basis, _on_ground(RETRY_POSE.origin) + Vector3.UP
		* 0.1))
	recovery_pose = RETRY_POSE
	_ensure_convoy()
	story = "to_lots"
	_update_objective()


## Whether the van blocks the narrow stretch: stopped there, a car left no gap to pass it.
func _van_blocks() -> bool:
	return roadworks != null and absf(float(vehicle.get("speed"))) < STOPPED \
		and float(roadworks.call("passable_width", vehicle)) < BLOCK_GAP


## The stretch blocked with the lights off (step 6): the roadblock's checkpoint, and R (or a retry)
## brings the van back there; WAIT.
func _blocked() -> void:
	story = "wait"
	_at_roadblock = true
	recovery_pose = ROADBLOCK_POSE
	var reached := start_progress()
	reached.set_value("run", "stage", stage)
	reached.set_value("run", "at", "roadblock")
	checkpoint_reached.emit(reached)
	_update_objective()


## Both cars searched (step 8): neither carries Lily, a decoy. Ethan's word; across the flats the
## PC-12's engine starts; Maya's text; THE SERVICE GATE (step 9).
func _decoy() -> void:
	story = "service"
	roadblock.call("stand_down")
	lines_due.emit(DECOY_LINES)
	airfield.call("start_engine")
	_moment("propeller", _propeller_shot())
	text_received.emit("MAYA", MAYA_HANGAR)
	_update_objective()


## A moment (spec §7.4), once since this load.
func _moment(key: String, shot: Dictionary) -> void:
	if _moments.has(key) or not play_moment.is_valid():
		return
	_moments[key] = true
	play_moment.call(shot)


## "The barriers drop and the train thunders between you and the convoy" (spec §6.4): from the
## coastal crossing's north side, low, looking south across it past the train to the convoy held at
## the barriers.
func _train_shot() -> Dictionary:
	var crossing := Vector3(JUNCTION.x, 0.0, float(port_line.get("LINE_Z")))
	var eye := crossing + Vector3(-3.2, 1.15, -7.0)
	var at := crossing + Vector3(0.8, 1.6, 10.0)
	return {"name": "the_train", "seconds": TRAIN_MOMENT, "fov": Vector2(50.0, 46.0),
		"exposure": 1.3, "gamma": 0.8, "from": _view(eye, at),
		"to": _view(eye + Vector3(0.3, 0.05, 0.4), at)}


## "Across the flats, the plane's propeller spins up" (spec §6.4): a long lens from over the
## convoy's cars, high enough to see over the airfield's fence, to the PC-12's nose.
func _propeller_shot() -> Dictionary:
	var nose: Vector3 = airfield.call("nose")
	var eye := ROADBLOCK_POSE.origin + Vector3(1.8, 4.8, -6.0)
	return {"name": "the_propeller", "seconds": 2.5, "fov": Vector2(7.0, 6.0), "exposure": 1.3,
		"gamma": 0.8, "from": _view(eye, nose + Vector3.UP * 0.4), "to": _view(eye, nose)}


func _view(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)


## Maya's call has ended (the app's): the race is his to begin.
func call_ended() -> void:
	if story == "call" and _rang:
		story = "to_lots"
		_update_objective()


func _face_to_face(at: Vector3) -> Vector3:
	var toward := vehicle.global_position - at
	toward.y = 0.0
	return at + toward.normalized() * FACE_TO_FACE


func _story(delta: float) -> void:
	match story:
		"depot":
			if _near(DEPOT_MEETING):
				story = "confrontation"
				var ethan_at := _face_to_face(DEPOT_MEETING)
				_play_scene(Scenes.confrontation(DEPOT_MEETING, ethan_at,
					vehicle.global_position), Scenes.CONFRONTATION_LINES, ethan_at)
		"confrontation":
			if _run_lines(delta):
				story = "recording"
				_stand_maya(Vector3(0.0, -50.0, 0.0), false)
				recovery_pose = TRUCK_LOT
				vehicle.recover(TRUCK_LOT)
		"viewpoint":
			if _near(viewpoint_meeting):
				story = "reconciliation"
				var ethan_at := _face_to_face(viewpoint_meeting)
				_play_scene(Scenes.reconciliation(viewpoint_meeting, ethan_at, VALLEY),
					Scenes.RECONCILIATION_LINES, ethan_at)
		"call":
			_ring_clock += delta
			if not _rang and _ring_clock >= CALL_AFTER:
				_rang = true
				call_now.emit(MAYA_ROUTE)
		"to_lots":
			if Vector2(vehicle.global_position.x - JUNCTION.x,
					vehicle.global_position.z - JUNCTION.z).length() < AT_JUNCTION:
				_start_race()
		"race":
			_race_rules()
			if story == "race" and vehicle.global_position.z < float(port_line.get("LINE_Z")) \
					- 3.0:
				story = "block"
		"block":
			_race_rules()
			if story == "block" and _van_blocks() and not bool(vehicle.get("headlights_on")):
				_blocked()
		"wait", "blind", "fight":
			var phase := String(roadblock.get("phase")) if roadblock != null else ""
			if phase == "out" and story == "wait":
				story = "blind"
			elif phase == "fight" and story in ["wait", "blind"]:
				story = "fight"
			elif phase == "search":
				story = "search"
		"kneel":
			_office_started = _office_started or bool(cutscene_playing.call())
			if _office_started and not bool(cutscene_playing.call()):
				lines_cleared.emit()
				_lily_aboard()
		"memo":
			_memo_left -= delta
			if _memo_left <= 0.0:
				_after_memo()
		"out":
			_out_with_lily(delta)
		"gate_scene":
			_run_gate_scene(delta)
		"standoff":
			_run_standoff(delta)
		"fallen":
			_run_fallen(delta)
		"home":
			_run_ending(delta)
		"hangar":
			var door: Vector3 = airfield.get("office_door")
			if bool(driver.get("active")) and Vector2(driver.global_position.x - door.x,
					driver.global_position.z - door.z).length() < AT_OFFICE \
					and not bool(encounter.call("on_them")):
				story = "lily"
				stage = 4
				encounter.call("stand_down")
				airfield.call("stop_engine")
				_maya_at_gate()
				_ensure_family()
				var reached := start_progress()
				reached.set_value("run", "stage", stage)
				checkpoint_reached.emit(reached)
		"reconciliation":
			if _run_lines(delta):
				story = "call"
				_ring_clock = 0.0
				_rang = false
				_stand_maya(Vector3(0.0, -50.0, 0.0), false)
				stage = 2
				var config := start_progress()
				config.set_value("run", "stage", stage)
				checkpoint_reached.emit(config)


## Back at berth 2 after the ambush caught him (step 3): the van in its bay, the escape on again.
func retry_ambush() -> void:
	vehicle.recover(Transform3D(Basis(Vector3.UP, PI), (waterfront.get("berth") as Vector3)
		+ Vector3.UP * 0.1))
	ambush.call("retry")


func place_reached() -> String:
	return PLACES[stage]


func place_next() -> String:
	return NEXT[stage]


## Where the objective sends him, for its marker and the map's pin; Vector3.INF for none.
func objective_target() -> Vector3:
	if waterfront == null:
		return Vector3.INF
	if _title == "GET LILY OUT":
		return (airfield.get("service_gate") as Vector3) + Vector3.UP * 1.5
	if _title == "FILL UP":
		return PUMP_AT + Vector3.UP * 1.2
	if _title == "PAY INSIDE":
		return COUNTER_AT + Vector3.UP * 1.2
	if _title == "CALL THE NUMBER ON THE POSTER":
		return PAYPHONE_AT + Vector3.UP * 1.2
	if _title == "CUT THEM OFF":
		var mouth: Vector3 = BackLots.LANE[0]
		if vehicle.global_position.x < mouth.x + 2.0:
			return mouth + Vector3(6.0, 1.5, 0.0)
		return Vector3(float(port_line.get("CROSSINGS")[1]), 1.5, float(port_line.get("LINE_Z")))
	if _title == "BLOCK THE ROAD" and roadworks != null:
		var chute: Rect2 = Roadworks.CHUTE
		return Vector3(chute.get_center().x, 1.5, chute.get_center().y)
	if _title == "THE SERVICE GATE" and airfield != null:
		return (airfield.get("service_gate") as Vector3) + Vector3.UP * 1.5
	if _title == "TAKE LILY TO MAYA" and maya != null:
		return maya.global_position + Vector3.UP * 1.9
	if _title in ["GET INTO THE HANGAR", "FIND LILY"] and airfield != null:
		return (airfield.get("office_door") as Vector3) + Vector3.UP * 1.5
	if _title == "DRIVE TO THE DEPOT":
		return depot_meeting + Vector3.UP * 1.5
	if _title == "MEET MAYA AT THE VIEWPOINT":
		return viewpoint_meeting + Vector3.UP * 1.5
	if _title == "GET TO COVER":
		return Ambush.COVER_AT + Vector3.UP * 1.5
	if _title == "CHECK HIS PHONE" and ambush != null:
		return (ambush.get("leader") as Node3D).global_position + Vector3.UP * 0.6
	if _title == "GET OUT":
		return (waterfront.get("gate") as Vector3) + Vector3.UP * 1.5
	if _title == "PARK AT BERTH 2":
		return (waterfront.get("berth") as Vector3) + Vector3.UP * 1.2
	if _title == "DRIVE TO THE WATERFRONT":
		return (waterfront.get("gate") as Vector3) + Vector3.UP * 1.5
	return Vector3.INF


## Whether E does something from the driver's seat here, what, and doing it.
func wants_interact() -> bool:
	if _title == "THE SERVICE GATE":
		var gate: Vector3 = airfield.get("service_gate")
		return absf(float(vehicle.get("speed"))) < STOPPED and not bool(airfield.call(
			"service_open")) and Vector2(vehicle.global_position.x - gate.x,
			vehicle.global_position.z - gate.z).length() < AT_SERVICE
	return _title == "FIND WHAT'S BUZZING" and absf(float(vehicle.get("speed"))) < STOPPED


func interact_label() -> String:
	match _title:
		"FIND WHAT'S BUZZING":
			return "Find what's buzzing"
		"THE SERVICE GATE":
			return "Key in Maya's code"
	return ""


func interact() -> String:
	if _title == "THE SERVICE GATE":
		airfield.call("open_service")
		story = "hangar"
		stage = 3
		var gate: Vector3 = airfield.get("service_gate")
		recovery_pose = Transform3D(Basis.IDENTITY, _on_ground(gate + Vector3(0.0, 0.0,
			GATE_POSE_BACK)) + Vector3.UP * 0.1)
		if encounter != null:
			encounter.call("arm")
			encounter.call("set_running", true)
		var reached := start_progress()
		reached.set_value("run", "stage", stage)
		checkpoint_reached.emit(reached)
		_update_objective()
		return "Two, four, one, seven. The gate rolls aside."
	if _title == "FIND WHAT'S BUZZING":
		paper_shown.emit(Scenes.MEMO_PLAYING)
		story = "memo"
		_memo_left = 0.5
		for line: Array in Scenes.MEMO_LINES:
			_memo_left += PhoneCall.LINE_BASE + PhoneCall.LINE_PER_LETTER * String(line[1]).length()
		lines_due.emit(Scenes.MEMO_LINES)
		_update_objective()
		return ""
	return ""


## The memo played through, or skipped (the app's E): the rest of her phone, his one word, and her
## text asking to meet.
func skip_memo() -> void:
	if story == "memo":
		_after_memo()


func _after_memo() -> void:
	paper_shown.emit(Scenes.PHONE_REST)
	lines_due.emit(Scenes.MEMO_REACTION)
	story = "viewpoint"
	_stand_maya(viewpoint_meeting, true)
	text_received.emit("MAYA", Scenes.MAYA_TEXT)
	_update_objective()


## What Ethan on foot at `at` can do with E, or "", and doing it.
func foot_action(at: Vector3) -> String:
	if story == "home" and _called and not _gun_down and _ending_phase == "":
		return "Put the gun down"
	if ambush != null and bool(ambush.call("near_leader", at)):
		return "Check his phone"
	if stage == 0 and station_step != "drive":
		var spot := {"fill": PUMP_AT, "pay": COUNTER_AT, "call": PAYPHONE_AT}.get(station_step,
			Vector3.INF) as Vector3
		if spot != Vector3.INF and at.distance_to(spot) < SPOT_NEAR:
			return {"fill": "Fill up", "pay": "Pay inside",
				"call": "Call the number on the poster"}[station_step]
		return ""
	if story == "lily" and lily != null and lily.visible and Vector2(at.x
			- lily.global_position.x, at.z - lily.global_position.z).length() < TAKE_WITHIN:
		return "Kneel by her"
	if story == "search" and roadblock != null and int(roadblock.call("car_at", at)) >= 0:
		return "Search the car"
	return ""


func do_foot_action(at: Vector3) -> String:
	match foot_action(at):
		"Check his phone":
			ambush.call("read_phone")
			paper_shown.emit(PHONE)
			_update_objective()
			return PHONE_NOTE
		"Put the gun down":
			_gun_down = true
			if bool(driver.call("rifle_out")):
				driver.call("stow_rifle")
			_update_objective()
			return ""
		"Fill up":
			station_step = "pay"
			_update_objective()
			return "You fill the tank. The pump clicks off."
		"Pay inside":
			station_step = "call"
			var cashier := get_tree().get_first_node_in_group(&"station_cashier")
			if cashier != null:
				cashier.call("serve")
			text_received.emit(DISPATCHER, DISPATCH_TEXT)
			paper_shown.emit(VIDEO)
			_update_objective()
			return ""
		"Call the number on the poster":
			station_step = "listening"
			_listen_left = 0.0
			for line: Array in FATHER_ON_THE_LINE:
				_listen_left += PhoneCall.LINE_BASE + PhoneCall.LINE_PER_LETTER * String(line[1]) \
					.length()
			lines_due.emit(FATHER_ON_THE_LINE)
			_update_objective()
			return ""
	if foot_action(at) == "Kneel by her":
		story = "kneel"
		_play_office()
		_update_objective()
		return ""
	if foot_action(at) == "Search the car":
		var index := int(roadblock.call("car_at", at))
		roadblock.call("search", index)
		paper_shown.emit(LEAD_CAR if index == 0 else SECOND_CAR)
		if int(roadblock.call("searched")) >= 2:
			_decoy()
		return ""
	return ""


func _physics_process(delta: float) -> void:
	if active:
		_follow_station(delta)
		_story(delta)
		_update_objective()


## Dead Freight's fight, step by step (spec §6.3, tasks 7-11; drafts for the author, C03): its
## objective for the ambush's `phase`, or [] before and after it.
func _wharf_fight_words(phase: String) -> Array:
	match phase:
		"scene":
			return ["", ""]
		"cover", "caught":
			return ["GET TO COVER", "They have guns and the van is boxed in. Get out, and behind "
				+ "the crane's base."]
		"takedown":
			return ["TAKE ONE DOWN", "In the dark, get behind one of them and press E. Take his "
				+ "gun."]
		"fight":
			return ["FIGHT YOUR WAY OUT", "Their leader has the phone that brought you here. "
				+ "Right mouse aims, left mouse fires, R reloads."]
		"phone":
			return ["CHECK HIS PHONE", "On the leader, where he fell."]
		"out":
			return ["GET OUT", "Back in the van, and out through the gate."]
	return []


func _update_objective() -> void:
	var title := "DRIVE TO THE WATERFRONT"
	var detail := ""
	if waterfront != null and vehicle != null and bool(waterfront.call("inside",
			vehicle.global_position)):
		title = "PARK AT BERTH 2"
		detail = ""
	if ambush != null:
		var fight_words := _wharf_fight_words(String(ambush.get("phase")))
		if not fight_words.is_empty():
			title = fight_words[0]
			detail = fight_words[1]
	if stage == 1:
		title = "DRIVE TO THE DEPOT"
		detail = ""
		match story:
			"confrontation":
				title = "MAYA"
				detail = ""
			"recording":
				title = "FIND WHAT'S BUZZING"
				detail = "Under the passenger seat, where she leaned in at the depot: E."
			"memo":
				title = ""
				detail = ""
			"viewpoint", "reconciliation":
				title = "MEET MAYA AT THE VIEWPOINT"
				detail = ""
	if stage == 2:
		title = "ANSWER MAYA"
		detail = "T answers."
		match story:
			"to_lots", "race":
				title = "CUT THEM OFF"
				detail = "Straight over at the junction into the back lots, and over the port " \
					+ "line before the freight."
			"block":
				title = "BLOCK THE ROAD"
				detail = "Back into the one-lane stretch through the roadworks, facing the way " \
					+ "they'll come. Lights off (L)."
			"wait":
				title = "WAIT"
				detail = "Lights off. Let them come."
			"lost":
				title = "WAIT" if _at_roadblock else "CUT THEM OFF"
				detail = "Lights off. Let them come." if _at_roadblock else "Straight over at " \
					+ "the junction into the back lots, and over the port line before the freight."
			"blind":
				title = "BLIND THEM"
				detail = "High beams (L) as they climb out."
			"fight":
				title = "FIGHT"
				detail = "Out of the van (E). Right mouse aims, left mouse fires, R reloads."
			"search":
				title = "SEARCH THE CARS"
				detail = "Their boots, on foot (E)."
			"service":
				title = "THE SERVICE GATE"
				detail = "Her code: two, four, one, seven."
	if stage == 3:
		title = "GET INTO THE HANGAR"
		detail = "Lily is in the office at the back of the hangar. On foot: they'd hear the van. " \
			+ "Right mouse aims, left mouse fires, R reloads."
	if stage == 4:
		title = "FIND LILY"
		detail = "In the office at the back of the hangar."
		if story == "kneel":
			title = ""
			detail = ""
		elif story == "out":
			title = "GET LILY OUT"
			detail = "Out of the airfield to the service gate, where Maya waits."
		elif story == "home":
			var words := _ending_steps()
			title = words[0]
			detail = words[1]
		elif story == "standoff":
			title = "HOLD YOUR FIRE"
			detail = "Keep Adrian covered. Fire only if he draws."
		elif story in ["gate_scene", "fallen"]:
			title = ""
			detail = ""
	if stage == 0 and station_step != "drive":
		var words := _at_the_station()
		title = words[0]
		detail = words[1]
	_title = title
	if title + detail != _shown:
		_shown = title + detail
		objective_changed.emit(title, detail)


## The mission's name as the player meets it (C71): Dead Freight until the confrontation at the
## depot has played, Last Run after it.
func mission_name() -> String:
	if stage == 0 or (stage == 1 and story in ["", "depot", "confrontation"]):
		return DEAD_FREIGHT
	return NAME


## Dead Freight's opening played (C71): the save no longer asks for it.
func opening_played() -> void:
	opening_pending = false
	checkpoint_reached.emit(start_progress())


## Dead Freight's objectives at the gas station (C74; drafts for the author).
func _at_the_station() -> Array[String]:
	match station_step:
		"fill":
			return ["FILL UP", "The pump beside the van: get out and press E."]
		"pay":
			return ["PAY INSIDE", "Walk into the store across the forecourt: E at the counter."]
		"call":
			return ["CALL THE NUMBER ON THE POSTER", "The payphone on the sidewalk by the store."]
	return ["", ""]


## After the father's line ends, the cutscene of why (`waterfront_reason.gd`) plays, then Maya
## calls and the drive begins (C74).
func _follow_station(delta: float) -> void:
	if station_step == "reason":
		_reason_seen = _reason_seen or bool(cutscene_playing.call())
		if _reason_seen and not bool(cutscene_playing.call()):
			_start_the_drive()
		return
	if station_step != "listening":
		return
	_listen_left -= delta
	if _listen_left <= 0.0:
		if not play_cutscene.is_valid() or not cutscene_playing.is_valid() or waterfront == null:
			_start_the_drive()
			return
		station_step = "reason"
		_reason_seen = false
		_reason = WaterfrontReason.new()
		var facing := Vector3(sin(float(driver.call("facing_yaw"))), 0.0,
			cos(float(driver.call("facing_yaw"))))
		play_cutscene.call(_reason.shots(DISPATCHER, DISPATCH_TEXT, vehicle, driver, facing,
			waterfront.get("gate"), waterfront.get("berth"), self))
		_update_objective()


func _start_the_drive() -> void:
	if _reason != null:
		_reason.clear()
		_reason = null
	station_step = "drive"
	call_now.emit(MAYA_PLEASE)
	_update_objective()



## The ending's objectives before the reunion (C74; drafts for the author).
func _ending_steps() -> Array[String]:
	if _ending_phase != "":
		return ["", ""]
	if not _called and _call_left < 0.0:
		return ["CALL HIM", "The number from the poster: T."]
	if not _called:
		return ["", ""]
	if not _gun_down:
		return ["PUT THE GUN DOWN", "Lay the rifle down before they reach you: E."]
	return ["", ""]


## The ending's call is due (C74): Adrian down, the call not yet made.
func wants_call() -> bool:
	return active and story == "home" and _ending_phase == "" and not _called and _call_left < 0.0


## Ethan calls the father (C74): the lines play; when they end, the gun is to be put down.
func call_him() -> void:
	_call_left = 0.0
	for line: Array in CALL_LINES:
		_call_left += PhoneCall.LINE_BASE + PhoneCall.LINE_PER_LETTER * String(line[1]).length()
	lines_due.emit(CALL_LINES)
	_update_objective()


func _follow_call(delta: float) -> void:
	if _called or _call_left < 0.0:
		return
	_call_left -= delta
	if _call_left < 0.0:
		_called = true
		_update_objective()



## After the kneel (C74): a fade, and he is at the wheel on the apron, Lily with him, no hand held.
func _lily_aboard() -> void:
	_free_office()
	lily.visible = false
	driver.set("lead_pace", 0.0)
	driver.call("grip", Vector3.ZERO, Vector3.ZERO, 0.0)
	vehicle.recover(AT_THE_WHEEL)
	seat_ethan.emit()
	story = "out"
	_send_adrians_suv()
	_wheel_clock = 0.0
	_wheel_lines_sent = false
	_update_objective()


## Out with Lily (C74): her lines in the van; stopped at the service gate, the gate scene.
func _out_with_lily(delta: float) -> void:
	_wheel_clock += delta
	if not _wheel_lines_sent and _wheel_clock >= WHEEL_LINES_AFTER:
		_wheel_lines_sent = true
		lines_due.emit(WHEEL_LINES)
	var gate: Vector3 = airfield.get("service_gate")
	if bool(vehicle.get("occupied")) and _flat_to(vehicle.global_position, gate) < AT_SERVICE \
			and absf(float(vehicle.get("speed"))) < STOPPED:
		_gate_scene()


## Adrian's SUV comes from the hangar's apron after the van, lit on high beams; it doesn't shoot,
## his daughter is aboard (spec §6.4 step 11).
func _send_adrians_suv() -> void:
	_free_adrians_suv()
	adrian_suv = ScriptedSuv.new()
	adrian_suv.name = "AdriansSuv"
	add_child(adrian_suv)
	adrian_suv.call("set_lights", true)
	adrian_suv.call("place", Transform3D(ADRIAN_SUV_FROM.basis, _on_ground(
		ADRIAN_SUV_FROM.origin)))
	_adrian_follower = TrailFollower.new()
	_adrian_follower.name = "AdriansSuvDriver"
	add_child(_adrian_follower)
	_adrian_follower.call("setup", adrian_suv, vehicle, ADRIAN_SUV_GAP)


func _free_adrians_suv() -> void:
	for node: Node in [adrian_suv, _adrian_follower]:
		if is_instance_valid(node):
			node.get_parent().remove_child(node)
			node.queue_free()
	adrian_suv = null
	_adrian_follower = null
