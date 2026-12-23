extends Node

signal objective_changed(title: String, detail: String)
signal seal_checked(words: String)
## A paper Ethan reads (the inspection's bill of lading, step 3), shown as the seal check is.
signal paper_shown(words: String)
signal checkpoint_reached(config: ConfigFile)
## The escape (step 6): a guard caught Ethan; the app puts all back as at its start.
signal escape_caught
## A text on Ethan's phone (the escape's anonymous warning, S3).
signal text_received(sender: String, words: String)
## Lines to play as subtitles (C73: the caption at the drivers' room's window).
signal lines_due(lines: Array)
## The mission's end (step 7): stopped where the hill road begins.
signal drive_completed
## The chase's shots took his health to 0 (spec §9.2): the app fades, then retry_chase().
signal chase_down
## Ethan stood somewhere for a scene (the window's, rework Plan D part 2), facing `toward`.
signal stand_ethan(at: Vector3, toward: Vector3)

const Escape = preload("escape.gd")
const Crew = preload("crew.gd")
const WindowScene = preload("window_scene.gd")
const LastRun = preload("res://features/missions/last_run/last_run.gd")

const MISSION := "the_wrong_cargo"
const NAME := "The Wrong Cargo"
## The checkpoints' places, reached and next, by stage (C73: no container yard; stage 2 unused).
const PLACES: Array[String] = ["The freight depot", "The transfer shed", "The transfer shed",
	"The warehouse compound", "Out of the compound"]
const NEXT: Array[String] = ["The transfer shed", "The warehouse compound",
	"The warehouse compound", "Out of the compound", "The hill road"]
const START := Transform3D(Basis(Vector3.UP, PI), Vector3(-28.0, 0.1, 93.0))
const TITLE_EYE := Vector3(3.2, 1.0, -9.5)
const TITLE_LOOK := Vector3(1.3, 1.3, 0.7)
const TITLE_FOV := 32.0
const VAN_REAR := 3.01
const REAR_REACH := Vector2(0.6, 1.8)
const REAR_WIDTH := 1.2
const MISSES := {
	"fast": "Too fast: you met the dock at %.1f m/s. Pull forward and back in at walking pace.",
	"far": "%.1f m short of the bumpers. Back in until the red line reaches them.",
	"crooked": "%.1f° off square. Pull forward, straighten up and back in.",
	"off_centre": "%.2f m off the bay's centre. Pull forward and line up between the guides.",
	"doors": "The rear doors are shut and can't open against the dock. Pull forward and open them.",
}
const MEASURES := {"fast": "arrived", "far": "gap", "crooked": "angle", "off_centre": "offset"}
const CLEAR_OF_DOCK := 2.5
const WINDOW_REACH := 0.4
const SEAL_NUMBER := "4182260"
const LOADED_AT := Transform3D(Basis(Vector3.UP, PI), Vector3(-47.75, 0.1, 26.14))
## Where the dark van waits in the container yard, nose to the gate (`container_yard.gd`).
const DARK_VAN := Transform3D(Basis(Vector3.UP, PI), Vector3(104.5, 0.1, 140.0))
## The dark van docked at the compound's door 3 (step 5): its rear 0.03 m off the bumpers.
const AT_DOOR_THREE := Transform3D(Basis(Vector3.UP, PI), Vector3(248.0, 0.1, 134.67))
## The opening's words (step 8; S2 and S3 decided by Claude Code at the author's word, #358,
## drafts): the new dispatcher's text bringing the job, and Maya's call once he drives off.
const DISPATCHER := "NORTHLINE DISPATCH · K. MARSH"
const DISPATCH := "BR 048: transfer tonight. Load at the transfer shed, bay 9; your run sheet " \
	+ "is in the cab. Sealed consignment: do not open, do not inspect. Rate as agreed."
const MAYA_CHECK_IN: Array = [
	["MAYA", "Hey. You're out again?"],
	["ETHAN", "New dispatcher. Better money."],
	["MAYA", "Good. That's good, Ethan. Keep at it."],
	["ETHAN", "You sound tired."],
	["MAYA", "I'm fine. Just take the work. Don't think about it too much."],
	["ETHAN", "Sunday still on?"],
	["MAYA", "We'll see. Drive safe."],
]
const CALL_AFTER := 80.0
## The getaway's end (step 7): within END_NEAR of the hill road's start PULL OVER, and stopped
## within END_STOP of it the mission ends.
const END_SAMPLE := 990
const END_NEAR := 60.0
const END_STOP := 12.0
const STOPPED := 0.5
## His van taken back in the container yard's bay (step 6), where stage 4 resumes.
const IN_THE_BAY := Transform3D(Basis.IDENTITY, Vector3(95.0, 0.1, 138.0))
## The father at the seal (C72): the dock hand's lines over his round, as subtitles. Their words are
## drafts for the author (C03); neither he nor his son is named.
const FATHER_LINES: Array = [
	["DOCK HAND", "Sorry. Long night. My head's not here."],
	["DOCK HAND", "My son hasn't come home since Thursday. Won't answer his phone."],
	["DOCK HAND", "Police say give it a few days. A few days for what?"],
	["DOCK HAND", "You drive the hill road?"],
	["ETHAN", "No."],
	["DOCK HAND", "He takes the night bus down from up there. If you ever see him..."],
	["DOCK HAND", "Seal log. Sign by the number."],
]
## The radio's appeal on the way to the compound (C72): once the van is this far from the transfer
## shed's gate, sealed; its words are drafts for the author (C03).
const RADIO_FROM := Vector3(-71.0, 0.0, 55.0)
const RADIO_CLEAR := 120.0
const RADIO_LINES: Array = [
	["RADIO", "...and police in Blackridge are asking for your help tonight."],
	["RADIO", "A local man hasn't been seen since Thursday night, near the bus shelter on the Hill Road."],
	["RADIO", "His family say it isn't like him. Anyone who drove the Hill Road that night is asked to call."],
]
## Mission 2's end (C72, C73): lose them up the switchbacks, go dark (in the forest track before
## the viewpoint since 2026-12-20, `forest_track.gd`), then over the pass to the crossing's shelter,
## where the poster is.
## The poster's words are a draft for the author (C03); the son is not named.
const VIEWPOINT := Vector3(458.48, 43.6, -114.17)
const LOSING_NEAR := 70.0
const SHELTER_NEAR := 12.0
const POSTER := "MISSING\n\nHAVE YOU SEEN HIM?\n\nLast seen Thursday night\nnear the bus shelter " \
	+ "on the Hill Road.\n\nHe takes the night bus home.\nHe is someone's son.\n\nPlease call " \
	+ "(360) 555-0172\n- his father"
## Door 3, on foot (C73; spec §6.2 steps 9-14, rework Plan C part 2): the dock office's hatch
## beside door 3, where drivers hand in their keys; the drivers' room in the east warehouse
## (`office_block.gd`), through its man door, where he gets a coffee from the machine by the window
## and waits; seen, out of it before Vale's crew (`crew.gd`) reach its door, up through the racking
## to the office floor, his keys from the key cabinet in the manager's office, down the fire escape
## to his van; the yard's patrols (`escape.gd`) outside. The caption stands in for Plan D's
## cutscene at the window. DRIVERS_ROOM is the room's middle, its height under the room's ceiling
## (the app looks for the floor from 3 m over it); KEY_BOARD the key cabinet. Words are drafts for
## the author (C03).
const KEY_HATCH := Vector3(245.0, 0.1, 132.6)
const DRIVERS_ROOM := Vector3(235.4, 0.8, 128.6)
const ROOM_FLOOR := 1.22
const KEY_BOARD := Vector3(234.0, 4.62, 115.6)
const MAN_DOOR := Vector3(234.6, 1.22, 132.2)
const COFFEE := Vector3(237.3, 1.22, 127.67)
const COFFEE_NEAR := 0.9
const ROOM_WAY_OUT := Vector3(237.2, 1.22, 125.6)
const OFFICE_FLOOR := Rect2(232.4, 108.6, 12.2, 10.2)
## The manager's office upstairs, where the keys are taken; the east warehouse's footprint, inside
## which the van at door 3 can't be boarded (through its wall).
const MANAGER_OFFICE := Rect2(232.5, 108.7, 5.8, 7.2)
const WAREHOUSE := Rect2(232.284, 108.5, 35.432, 23.0)
const UPSTAIRS := 4.32
const CLOSER_AFTER := 1.5
## How far inside the gate the van is when the gate's moment plays (rework Plan E part 1).
const GATE_MOMENT_FROM := 6.0
## The gate's moment: how far off straight out the van may head, degrees; its length and the
## spin's, seconds.
const GATE_LINED_UP := 30.0
const GATE_MOMENT := 2.0
const SPIN_MOMENT := 2.0
const KEY_NEAR := 1.8
const WAIT_SECONDS := 6.0
const WARNING_SENDER := "UNKNOWN NUMBER"
const WARNING := "They saw you. Get out. Your keys are on the board in the office."
const GATE_TEXT := "Gate's opening. Go."
## Out of the compound's gate on its driveway, facing the valley road: stage 4's place.
const OUTSIDE := Transform3D(Basis(Vector3.UP, PI), Vector3(198.75, 0.1, 160.0))
## The chase (spec §6.2 step 16, §9.2; rework Plan C part 3): the two SUVs' starts, waiting on the
## valley road just east of the compound's driveway (road samples; they never cross the gate),
## their gaps and grips (the second can't hold the hairpins) and seeds; the road sample where the
## first spins out (the gas station); his health and what a shot through the cab's glass costs (as
## the hangar's); how long a lost SUV drives on before it's taken away; the viewpoint's lay-by,
## its road sample and how far its outer edge lies off the road's middle.
const Pursuer = preload("res://features/vehicles/scripted_suv/pursuer.gd")
const ScriptedSuv = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const CHASE_SAMPLES := Vector2i(1266, 1276)
const CHASE_GAPS := Vector2(16.0, 28.0)
const CHASE_GRIPS := Vector2(8.0, 3.0)
const CHASE_SEEDS := Vector2i(4801, 4802)
const SPIN_SAMPLE := 1168
const HEALTH := 100.0
const GLASS_DAMAGE := 20.0
const GONE_AFTER := 12.0
## Going dark (spec §6.2 step 17; the author, 2026-12-20: "let ethan drive into small pathway in
## the forest and turn off lights so the suv wont recognise ... guide the gamer to drive to that
## point"): the forest track off the hill road just before the viewpoint (`forest_track.gd`), GO
## DARK asked within GO_DARK_NEAR of its mouth; on it within TRACK_REACH of its middle, and hidden
## from the road from its HIDE_FROM on. An SUV that loses him while he isn't hidden there turns back
## to search the road (`_search_back`), so a van stopped dark in plain sight is found.
const ForestTrack = preload("res://features/environments/industrial_loop/forest_track.gd")
const GO_DARK_NEAR := 90.0
const TRACK_REACH := 2.3
## Going dark's moment (rework Plan E part 2): a chasing SUV driving on faster than DARK_PASSING
## within DARK_NEAR, not knowing where he is, as the van stands hidden and dark on the track.
const DARK_NEAR := 30.0
const DARK_PASSING := 5.0
## The chase's shots (the author, 2026-12-20: "make sure the cars chasing ethan van should be nice
## cut scenes, smooth and realistic cinematic shots"), each a few seconds, its camera worked out
## again every frame so it keeps with the cars (`_tracked`), its aim easing after its subject at
## AIM_EASE a second: the SUVs appearing behind him (the hunt: a long lens low on the verge
## HUNT_AHEAD past where the van will be, HUNT_OUT beyond the asphalt), the first closing in beside
## him (low by its rear wheel, riding with it, CLOSE_FROM to CLOSE_TO in its own frame, aimed
## forward along its flank at CLOSE_LOOK and the van), and one passing the hideout (from the track
## PASS_DEEPER past the van, low, through the trees; then, under a dip, from the road's far verge
## at the track's mouth). Lenses, heights and lengths are Claude Code's choice.
const AIM_EASE := 3.5
const HUNT_MOMENT := 3.0
const HUNT_NEAR := 45.0
const HUNT_SPEED := 4.0
## The van must be going along the road (not still turning out of the driveway) for the hunt.
const HUNT_ALIGNED := 0.9
const HUNT_AHEAD := 18.0
const HUNT_OUT := 2.3
const HUNT_HEIGHT := 0.7
const HUNT_FOV := Vector2(22.0, 19.0)
const CLOSE_MOMENT := 2.4
const CLOSE_NEAR := 10.0
const CLOSE_SPEED := 8.0
const CLOSE_FROM := Vector3(-1.35, 0.7, 2.7)
const CLOSE_TO := Vector3(-1.35, 0.62, 1.5)
const CLOSE_LOOK := Vector3(0.0, 0.9, -10.0)
const CLOSE_FOV := Vector2(52.0, 46.0)
const PASS_SHOTS := Vector2(2.6, 2.4)
const PASS_DEEPER := 4.5
const PASS_ASIDE := 0.9
const PASS_HEIGHT := 1.0
const PASS_FOV := Vector2(34.0, 29.0)
const VERGE_FOV := Vector2(26.0, 22.0)
const VERGE_OUT := 1.6
const VERGE_HEIGHT := 0.6
const OUT_PAST := 6.0
## The cut in the compound's fence (step 6), where it steps round the container yard.
const CUT := Vector3(138.0, 1.0, 140.0)
const SEAL_CHECK := "BOLT SEAL CHECK\n\nBolt ............ %s\nCap ............. %s\n" \
	+ "Run sheet ....... %s\n\nViewed, verified, tugged and twisted:\nthe same number, whole " \
	+ "and tight.\n\nSEAL LOG, BAY 9\nVan ............. BR 048\nDriver .........."

var vehicle: CharacterBody3D
var stage: int = 0
var recovery_pose := START
var fleeing: bool = false
var active: bool = false:
	set(value):
		active = value
		if not value:
			_end_chase()
var shed: Node3D
## The container yard (step 4): its gate, its bay and the dark van; the app gives it.
var yard: Node3D
## The warehouse compound (step 5): its booth, gate and doors; the app gives it.
var compound: Node3D
## Ethan on foot, who works the van's rear doors by hand (part B); the app gives him.
var driver: Node3D
## The escape from the compound (step 6), once docked at door 3; null before.
var escape: Node
## Where the getaway ends (step 7): road sample 990, where the hill road begins; the app gives it.
var road_end := Vector3.INF
var road: RefCounted
var pursuers: Array[Node] = []
var chase_health := HEALTH
var _down := false
var _lost_for := -1.0
## How many times the SUVs have turned back to search for him since the chase began.
var _searches := 0
var _track_ground := {}
## Mission 2's opening still to play (step 8): set only in the save Mission 1's end leaves.
var opening_pending := false
## Maya's call still to come once he drives off, after the opening.
var call_pending := false
var _completed := false

var _shown := ""
var _title := ""
var _seal_checked := false
var _radio_played := false
## The crossing's shelter, where the poster is (the app gives it); dark at the viewpoint; read.
var shelter := Vector3.INF
var _dark := false
var poster_read := false
## Door 3 on foot (C73): his keys handed in, the warning sent, his keys taken back; the gate's text.
var keys_handed_in := false
var keys_taken := false
## Vale's crew in the east warehouse (`crew.gd`), its office block and the warehouse itself.
var crew: Node
var office: Node3D
var house: Node3D
## The app's: plays a scene's shots, and whether one is playing (rework Plan D part 2).
var play_cutscene: Callable
var cutscene_playing: Callable
## The app's (rework Plan E part 1): plays a moment inside play (spec §7.4).
var play_moment: Callable
## The moments played since this load, each once (a retry doesn't replay them).
var _moments := {}
## His pallet at door 3's bay: closed, from the keys handed in (the crew at work by it), then
## opened by the window's scene, until door 3 is reset.
var closed_pallet: Node3D
var opened_pallet: Node3D
var _window: Node3D
var _window_started := false
var _coffee := false
var _left_room := false
var _upstairs := false
var _closing := 0.0
var _texted := false
var _room_for := 0.0
var _gate_texted := false
## Whether the bill of lading has been read (step 3); false only once the seal is checked live.
var _hand_when_shut := false


static func valid_progress(config: ConfigFile) -> bool:
	var value: Variant = config.get_value("cargo", "stage", -1)
	return config.get_value("save", "mission", "") == MISSION and value is int and value >= 0 \
		and value < PLACES.size()


static func start_progress() -> ConfigFile:
	var config := ConfigFile.new()
	config.set_value("save", "mission", MISSION)
	config.set_value("cargo", "stage", 0)
	return config


func configure(van: CharacterBody3D, config: ConfigFile) -> void:
	vehicle = van
	_moments = {}
	stage = config.get_value("cargo", "stage")
	if stage == 2:
		stage = 1
	recovery_pose = [START, LOADED_AT, LOADED_AT, AT_DOOR_THREE, OUTSIDE][stage]
	vehicle.recover(recovery_pose)
	vehicle.call("unload")
	(vehicle.get_node("VanPresentation") as Node).call("set_paint", Color.WHITE)
	_seal_checked = stage >= 1
	opening_pending = stage == 0 and bool(config.get_value("cargo", "opening", false))
	call_pending = false
	_completed = false
	poster_read = false
	_dark = false
	_radio_played = false
	if yard != null:
		yard.call("reset")
		yard.call("watch", vehicle)
	if compound != null:
		compound.call("reset")
		compound.call("watch", vehicle)
		var judge := compound.get("judge") as Node
		if judge != null and not judge.is_connected("changed", _judged):
			judge.connect("changed", _judged)
	if shed != null:
		shed.reset()
		shed.watch(vehicle)
		if stage >= 1:
			shed.call("restore_loaded", vehicle, SEAL_NUMBER)
	if escape != null:
		escape.queue_free()
		escape = null
	_reset_door_three()
	if stage >= 3:
		vehicle.call("cut_seal")
	if stage == 3:
		vehicle.recover(recovery_pose)
		restore_place()
	_shown = ""
	chase_health = HEALTH
	_down = false
	(vehicle.get_node("VanPresentation") as Node).call("clear_holes")
	_end_chase()
	if stage == 4:
		_start_chase()
	_update_objective()


func wants_interact() -> bool:
	if active and stage == 4 and _dark and not poster_read:
		return _at_shelter()
	if active and (stage == 1 or stage == 2) and compound != null:
		return bool(compound.call("vehicle_at_window")) and bool(compound.call("gate_shut")) \
			and not bool(compound.call("checking")) and not bool(compound.call("gate_opening"))
	return active and stage == 0 and shed != null and shed.vehicle_at_window() \
		and not shed.barrier_open() and not shed.checking() and not shed.barrier_rising()


func interact() -> String:
	if stage == 4:
		poster_read = true
		paper_shown.emit(POSTER)
		_update_objective()
		return ""
	if absf(float(vehicle.get("speed"))) > 0.3:
		return "Stop at the line first."
	if stage == 1 or stage == 2:
		compound.call("hand_run_sheet")
		_update_objective()
		return "You hand the guard the run sheet."
	shed.hand_run_sheet()
	_update_objective()
	return "You hand the guard the run sheet."


## What E does at a gate from the driver's seat, for the key prompt (#358).
func interact_label() -> String:
	if stage == 4:
		return "Look at the poster"
	return "Hand over the run sheet"


## Where the objective shown sends him, for its marker and the map's pin (#358): the booth's
## window, the dock, the van's rear, the chock, the jack, the lift's pendant, the keypad, the
## marked bay, the dark van's door; Vector3.INF when it sends him nowhere (wait, pull forward,
## leave the van).
func objective_target() -> Vector3:
	if not active or vehicle == null:
		return Vector3.INF
	var rear := vehicle.to_global(Vector3(0.0, 1.0, VAN_REAR + 0.6))
	match _title:
		"DRIVE TO THE TRANSFER SHED", "STOP AT THE GATE" when stage == 0:
			return (shed.get("_booth_node") as Node3D).call("opening_centre")
		"DRIVE THROUGH THE GATE", "BACK ONTO BAY 9":
			return Vector3(-47.75, 1.2, 20.13)
		"OPEN THE REAR DOORS", "CLOSE THE REAR DOORS", "CHECK THE SEAL", "STRAP THE LOAD":
			return rear
		"CHOCK THE WHEEL", "TAKE THE CHOCK OUT":
			var chock := _bay().get("_chock") as Node3D
			return chock.global_position + Vector3.UP * 0.4 if chock != null else Vector3.INF
		"LOAD THE PALLET", "ROLL THE PALLET IN":
			var jack := _jack() as Node3D
			if jack == null or bool(jack.get("held")):
				return rear
			return jack.global_position + Vector3.UP * 1.0
		"RAISE THE LIFT", "LOWER THE LIFT":
			return shed.get_node("Building/DockLift9").call("pendant")
		"HAND IN YOUR KEYS":
			return KEY_HATCH + Vector3.UP * 1.2
		"WAIT IN THE DRIVERS' ROOM":
			if office == null or not bool(office.call("in_drivers_room", driver.global_position)):
				return MAN_DOOR + Vector3.UP * 1.2
			return COFFEE + Vector3(0.6, 1.2, 0.0) if not _coffee else Vector3.INF
		"GET OUT OF THE DRIVERS' ROOM":
			return ROOM_WAY_OUT + Vector3.UP * 1.2
		"GET UPSTAIRS TO THE OFFICE":
			return office.get("STAIR_FOOT") + Vector3.UP * 1.2 if office != null else Vector3.INF
		"TAKE YOUR KEYS":
			return KEY_BOARD + Vector3.UP * 1.2
		"GET DOWN TO YOUR VAN":
			if office != null and driver.global_position.y > UPSTAIRS:
				return (office.get("FIRE_DOOR") as Vector3) + Vector3.UP * 1.2
			if office != null and boarding_blocked(driver.global_position):
				return (office.get("STAIR_FOOT") as Vector3) + Vector3.UP * 1.2
			return vehicle.to_global(Vector3(-1.1, 1.2, -1.3))
		"DRIVE OUT":
			return Vector3(compound.GATE_X, 1.5, compound.GATE_Z)
		"LOSE THEM", "GO DARK":
			return _track_goal() + Vector3.UP * 1.5
		"PULL OVER AT THE BUS STOP", "LOOK AT THE POSTER":
			return shelter + Vector3.UP * 1.5 if shelter != Vector3.INF else Vector3.INF
		"DRIVE TO THE WAREHOUSE COMPOUND", "STOP AT THE BOOTH":
			return (compound.get("booth") as Node3D).call("opening_centre")
	if _title.begins_with("BACK ONTO DOOR") or (_title == "DRIVE IN" and stage <= 2):
		var judge := compound.get("judge") as Node
		return Vector3(float(judge.get("centre_x")), 1.2, float(judge.get("bumpers_z")))
	return Vector3.INF


## What Ethan, on foot at `at`, can do here with E, or "" when nothing: the van's rear doors
## from behind it, while it stands still.
func foot_action(at: Vector3) -> String:
	if not active or vehicle == null or bool(vehicle.get("occupied")):
		return ""
	if stage == 3:
		if not keys_handed_in and at.distance_to(KEY_HATCH) < KEY_NEAR:
			return "Hand in your keys"
		if keys_handed_in and not _texted and house != null and not bool(house.get(
				"man_door_open")) and bool(house.call("near_man_door", at)):
			return "Open the door"
		if keys_handed_in and not _texted and not _coffee and office != null \
				and bool(office.call("in_drivers_room", at)) and at.distance_to(COFFEE) < COFFEE_NEAR:
			return "Get a coffee"
		if _texted and not keys_taken and at.distance_to(KEY_BOARD) < KEY_NEAR \
				and MANAGER_OFFICE.has_point(Vector2(at.x, at.z)) and at.y > UPSTAIRS:
			return "Take your keys"
		if _texted and office != null and not bool(office.get("fire_door_open")) \
				and bool(office.call("near_fire_door", at)):
			return "Open the fire door"
	var jack := _jack()
	if jack != null and bool(jack.get("held")):
		return jack.call("action", at)
	var bay := _bay()
	var door: Node = shed.get("side_door") if shed != null else null
	if door != null and not bool(door.get("door_open")) and bool(door.call("near_door", at)):
		return "Open the door"
	var lift_text: String = bay.call("lift_action", at) if bay != null else ""
	var jack_text: String = jack.call("action", at) if jack != null else ""
	if not lift_text.is_empty() and not jack_text.is_empty():
		var lift_nearer := float(bay.call("pendant_reach", at)) < float(jack.call("reach", at))
		return lift_text if lift_nearer else jack_text
	if not lift_text.is_empty() or not jack_text.is_empty():
		return lift_text + jack_text
	if bay != null and bool(bay.call("can_chock", at)):
		return "Chock the rear wheel"
	if bay != null and bool(bay.call("can_unchock", at)):
		return "Take the chock out"
	if _behind_the_van(at) and absf(float(vehicle.get("speed"))) < 0.1:
		if bool(vehicle.get("sealed")):
			if not _seal_checked:
				return "Check the seal"
			return "Cut the seal" if compound != null \
				and bool(compound.call("vehicle_through")) else ""
		return "Close the rear doors" if bool(vehicle.get("rear_doors_open")) \
			else "Open the rear doors"
	return ""


func do_foot_action(at: Vector3) -> String:
	var action := foot_action(at)
	match action:
		"Take the pallet jack":
			_jack().call("take")
			return ""
		"Set the pallet down":
			_jack().call("set_down")
			return ""
		"Pump the handle":
			_jack().call("pump")
			return ""
		"Let go of the jack":
			_jack().call("let_go")
			return ""
		"Hook the strap to the floor ring", "Throw the strap over the load", \
				"Hook it to the far ring", "Ratchet the strap tight":
			if bool(_jack().call("strap")):
				return "You strap the load down to the floor rings."
			return ""
		"Push it fully in or out first", "Pull the jack out first", \
				"Push it in against the bulkhead first":
			return action
		"Open the door":
			if stage == 3 and house != null:
				house.call("open_man_door")
				return "You pull the man door open."
			(shed.get("side_door") as Node).call("open_door")
			return "You push the side door open."
		"Get a coffee":
			_coffee = true
			office.call("brew_coffee")
			_room_for = 0.0
			_update_objective()
			return "You get a coffee from the machine and stand at the window with it."
		"Open the fire door":
			office.call("open_fire_door")
			return "You push the bar. The fire door swings out onto the fire escape."
		"Hold to lower the lift", "Hold to raise the lift":
			_bay().call("operate_lift", driver)
			return ""
		"Chock the rear wheel":
			_bay().call("chock_wheel")
			return "You set the chock in front of the rear wheel."
		"Cut the seal":
			vehicle.call("cut_seal")
			return "You cut the bolt seal off the hasp. The guard has its number."
		"Take the chock out":
			_bay().call("unchock")
			return "You take the chock out and hang it back on the dock."
		"Open the rear doors":
			if not bool(vehicle.call("rear_swing_clear")):
				return "No room: the rear doors swing round past the sides as they open."
			vehicle.call("open_rear_doors", driver)
			return ""
		"Close the rear doors":
			if _clearance() < CLEAR_OF_DOCK:
				return "Pull forward first: the doors swing out past the sides as they close."
			if bool(vehicle.call("close_rear_doors", driver)):
				_hand_when_shut = _loaded()
			return ""
		"Check the seal":
			_check_seal()
			return "View, verify, tug, twist: the seal is whole and its number matches."
		"Hand in your keys":
			keys_handed_in = true
			_unload_at_the_bay()
			_update_objective()
			return "You hand your keys in through the hatch, as drivers do."
		"Take your keys":
			keys_taken = true
			_update_objective()
			return "Your keys, on their hook in the cabinet."
	return ""


## Ethan's check of the seal (H5): the numbers side by side and the seal log, which he signs in
## front of the dock hand (C72); then "loaded" saves stage 1 (H6).
func _check_seal() -> void:
	_seal_checked = true
	var number := str(vehicle.get("seal_number"))
	seal_checked.emit(SEAL_CHECK % [number, number, SEAL_NUMBER])
	stage = 1
	var config := start_progress()
	config.set_value("cargo", "stage", stage)
	checkpoint_reached.emit(config)
	_update_objective()


## The strapped load in the van and the lift back up: loading is done (step 2e).
func _loaded() -> bool:
	var stack: Node3D = _jack().call("in_van") as Node3D
	return stack != null and stack.has_meta("strapped") \
		and bool(shed.get_node("Building/DockLift9").call("at_top"))


func _clearance() -> float:
	var bay := _bay()
	return float(bay.call("clearance")) if bay != null else INF


func _jack() -> Node:
	return shed.get("pallet_jack") as Node if shed != null else null


func _bay() -> Node:
	return shed.get("bay_nine") as Node if shed != null else null


## The loading's objective, once the van is docked and chocked (step 2e), only ever going on as
## the job does (#245): the pallet set down on the lift waits for the lift to go down, then to be
## rolled in.
func _loading() -> Array[String]:
	var jack := _jack()
	var stack: Node3D = jack.call("in_van") as Node3D
	var lift := shed.get_node("Building/DockLift9")
	if stack != null and stack.has_meta("strapped"):
		if bool(lift.call("at_top")):
			return ["TAKE THE CHOCK OUT", "Press E at the chock by the rear wheel on the driver's side."]
		return ["RAISE THE LIFT", "Hold E at the pendant on the lift's deck until it is up."]
	if stack != null:
		return ["STRAP THE LOAD", "Beside the pallet in the hold, E hooks each strap to a floor "
			+ "ring, throws it over, hooks the far ring and ratchets it tight."]
	if bool(jack.get("held")):
		return ["ROLL THE PALLET IN",
			"Push the jack up the ramp into the hold; E sets it down at the bulkhead."]
	if jack.call("on_lift") != null:
		if bool(lift.call("at_bottom")):
			return ["ROLL THE PALLET IN",
				"Behind its handle E takes the jack again; W pushes the pallet into the hold."]
		return ["LOWER THE LIFT", "By the pendant on its deck, hold E to lower the lift with the "
			+ "pallet."]
	return ["LOAD THE PALLET",
		"Go in by the side door and up the stair; take the pallet jack at bay 9."]


## The objective once loaded and the chock is out: pull forward, close the doors, the seal.
func _sealing() -> Array[String]:
	if not _loaded() or bool(_bay().get("chocked")):
		return []
	if bool(vehicle.get("sealed")):
		return ["CHECK THE SEAL",
			"Press E at the doors: the bolt's and the cap's number against the run sheet's."]
	if not bool(vehicle.get("rear_doors_open")):
		return ["WAIT FOR THE SEAL", "The dock hand is coming out to seal the doors; stand clear."]
	if _clearance() < CLEAR_OF_DOCK:
		return ["PULL FORWARD",
			"Drive on until the van's rear is 2.5 m from the bumpers, so the doors can close."]
	return ["CLOSE THE REAR DOORS", "Get out and press E at the back of the van."]


## At a gate, how to bring Ethan's window level with the guard's (#348): `gap` his eye's distance
## to the booth's opening along the lane, positive before it, negative past it.
func _to_window(gap: float, in_reach: bool = true) -> String:
	if absf(gap) <= WINDOW_REACH and not in_reach:
		return "Pull in closer to the booth: the guard can't reach your window from there."
	if absf(gap) <= WINDOW_REACH:
		return "Stop here, level with the guard's window, then press E to hand the guard the run sheet."
	if gap > 0.0:
		return "Pull up level with the guard's window, then press E to hand the guard the run sheet."
	return "Back up level with the guard's window, then press E to hand the guard the run sheet."


## The objective from the seal to the loading bay (step 5; C73: no swap; drafts for the author, S3).
func _to_the_compound() -> Array[String]:
	if bool(compound.call("vehicle_through")):
		var judge := compound.get("judge") as Node
		var verdict := String(judge.get("verdict"))
		var title := "BACK ONTO DOOR %d" % compound.DOOR
		if MISSES.has(verdict):
			var words := String(MISSES[verdict]).replace("the bay's centre", "the door's centre")
			if MEASURES.has(verdict):
				words = words % float((judge.get("measured") as Dictionary)[MEASURES[verdict]])
			return [title, words]
		if bool(vehicle.get("sealed")):
			return ["CUT THE SEAL", "The guard logged its number at the gate: stop, get out and "
				+ "press E at the back."]
		if not bool(vehicle.get("rear_doors_open")):
			return ["OPEN THE REAR DOORS",
				"They can't open once docked: stop, get out and press E at the back."]
		return [title, "The east warehouse's open door: press Q until R lights, then back in "
			+ "slowly between the guides to the bumpers."]
	if bool(compound.call("checking")):
		return ["WAIT AT THE GATE", "The guard is checking the run sheet."]
	if bool(compound.call("gate_open")):
		return ["DRIVE IN", "The guard says door %d, the east warehouse." % compound.DOOR]
	if not bool(compound.call("gate_shut")) or bool(compound.call("gate_opening")):
		return ["WAIT FOR THE GATE", "The gate is sliding open."]
	if bool(compound.call("vehicle_near")):
		return ["STOP AT THE BOOTH", _to_window(float(compound.call("window_gap")),
			bool(compound.call("window_in_reach")))]
	return ["DRIVE TO THE WAREHOUSE COMPOUND", ""]


## Docked at door 3 (step 5): the guards' recognition is the escape's start (step 6, S1), so
## stage 3 is saved here.
func _judged() -> void:
	var judge := compound.get("judge") as Node
	if not active or (stage != 1 and stage != 2) or String(judge.get("verdict")) != "docked":
		_update_objective()
		return
	stage = 3
	recovery_pose = AT_DOOR_THREE
	var config := start_progress()
	config.set_value("cargo", "stage", stage)
	checkpoint_reached.emit(config)
	_reset_door_three()
	_update_objective()


## The escape begins (step 6), or begins again: the guards at their starts. The warning is the
## mission's (C73), so the escape's own is held; Ethan is out of the van, so the van is not a trap.
func _begin_escape() -> void:
	if escape == null:
		escape = Escape.new()
		escape.name = "Escape"
		add_child(escape)
		escape.connect("caught", func() -> void: escape_caught.emit())
		escape.connect("warning", func(sender: String, words: String) -> void:
			text_received.emit(sender, words))
	escape.set("vehicle", vehicle)
	escape.set("driver", driver)
	escape.set("area", PackedVector2Array(compound.OUTLINE))
	escape.call("reset")
	escape.set("warned", true)
	escape.set("in_van_catch", false)


## The wait over (spec §6.2's cutscene): the window's scene staged and played, Ethan at the window,
## the crew's own men out of sight while its actors play, his pallet out of the van.
func _play_window() -> void:
	_window = WindowScene.new()
	_window.name = "WindowScene"
	add_child(_window)
	_window.call("stage")
	_window_started = false
	stand_ethan.emit(WindowScene.AT_WINDOW, WindowScene.AT_WINDOW + Vector3.RIGHT)
	if crew != null:
		crew.call("hide")
	_show_load(false)
	if closed_pallet != null:
		closed_pallet.queue_free()
		closed_pallet = null
	play_cutscene.call(_window.call("shots"))
	_window.call("follow")


## The window's scene over, played through or skipped: his pallet left opened at the bay; the
## warning; the yard's patrols and the crew begin.
func _window_ends() -> void:
	opened_pallet = _window.call("keep_pallet") as Node3D
	if opened_pallet != null:
		add_child(opened_pallet)
	_end_window_scene()
	_texted = true
	text_received.emit(WARNING_SENDER, WARNING)
	_begin_escape()
	_begin_crew()
	_update_objective()


func _end_window_scene() -> void:
	if _window != null:
		_window.queue_free()
		_window = null


## His keys handed in: the crew unloads his pallet onto door 3's bay, where they work at it (as it
## stood in the van, closed), the van's hold empty.
func _unload_at_the_bay() -> void:
	var jack: Node = shed.get("pallet_jack") if shed != null else null
	var stack := jack.call("in_van") as Node3D if jack != null else null
	if stack == null or closed_pallet != null:
		return
	closed_pallet = stack.duplicate() as Node3D
	closed_pallet.name = "ClosedPallet"
	add_child(closed_pallet)
	closed_pallet.global_transform = Transform3D(Basis.IDENTITY, WindowScene.PALLET)
	closed_pallet.visible = true
	_show_load(false)


## His pallet in the van's hold shown (as loaded) or not (out on the bay's floor).
func _show_load(on: bool) -> void:
	var jack: Node = shed.get("pallet_jack") if shed != null else null
	var stack := jack.call("in_van") as Node3D if jack != null else null
	if stack != null:
		stack.visible = on


## Vale's crew in the warehouse begin, or begin again: each man at his post, deciding; the pallet's
## two coming for him at the drivers' room's door (the yard's patrols are `_begin_escape`'s).
func _begin_crew() -> void:
	_ensure_crew()
	crew.call("reset")
	crew.call("begin")
	crew.call("come_for_him")


## Vale's crew in the east warehouse, built once (its men and the way they walk).
func _ensure_crew() -> void:
	if crew != null or compound == null:
		return
	office = compound.get("office_block") as Node3D
	house = compound.call("door_house") as Node3D
	crew = Crew.new()
	crew.name = "Crew"
	add_child(crew)
	crew.call("setup", driver, vehicle, house, office)
	crew.connect("caught", func() -> void: escape_caught.emit())


## The crew's fight while it is on, for the app's health meter.
func fight() -> Node:
	return crew.get("fight") as Node if crew != null else null


## The opening played (step 8): the save no longer asks for it, and Maya's call is to come.
func opening_played() -> void:
	opening_pending = false
	call_pending = true
	checkpoint_reached.emit(start_progress())


## Whether Maya should call now: the opening played and the van CALL_AFTER from the depot.
func call_due() -> bool:
	if not call_pending or vehicle == null or not bool(vehicle.get("occupied")):
		return false
	var away := Vector2(vehicle.global_position.x - START.origin.x,
		vehicle.global_position.z - START.origin.z).length()
	if away < CALL_AFTER:
		return false
	call_pending = false
	return true


func _to_the_end() -> float:
	if road_end == Vector3.INF or vehicle == null:
		return INF
	return Vector2(vehicle.global_position.x - road_end.x,
		vehicle.global_position.z - road_end.z).length()


## Stopped where the hill road begins (step 7): Mission 3's start saved (#359, its opening to
## play), and the end as Mission 1's, a quiet beat in the cab with no title (C04).
## Stage 4's objectives (C72, C73; their words drafts for the author).
func _losing_them() -> Array[String]:
	if poster_read:
		return ["", ""]
	if _dark:
		if _at_shelter():
			return ["LOOK AT THE POSTER", "Press E."]
		return ["PULL OVER AT THE BUS STOP", ""]
	if _near_the_track():
		return ["GO DARK", _go_dark_words()]
	return ["LOSE THEM", "West on the valley road to the Hill Road, and up the switchbacks."]


## GO DARK's line as he goes (their words drafts for the author, C03): into the track, deep in,
## the lights, then still.
func _go_dark_words() -> String:
	var along := track_along(vehicle.global_position)
	if along < 0.0:
		return "Into the forest track off the road ahead, deep among the trees; then your lights " \
			+ "off (L)."
	if along < ForestTrack.HIDE_FROM:
		return "Deeper into the trees, out of sight of the road; then your lights off (L)."
	if bool(vehicle.get("headlights_on")):
		return "Your lights off (L)."
	if absf(float(vehicle.get("speed"))) >= STOPPED:
		return "Stop here, in the dark."
	return "Keep still. Let them pass."


## Near enough the forest track for GO DARK: within GO_DARK_NEAR of its mouth, on it, or by the
## viewpoint.
func _near_the_track() -> bool:
	if road == null:
		return vehicle.global_position.distance_to(VIEWPOINT) < LOSING_NEAR
	var mouth := ForestTrack.point_along(road, 0.0)
	var at := Vector2(vehicle.global_position.x, vehicle.global_position.z)
	return at.distance_to(mouth) < GO_DARK_NEAR or track_along(vehicle.global_position) >= 0.0 \
		or vehicle.global_position.distance_to(VIEWPOINT) < LOSING_NEAR


## How far along the forest track `at` is (on it within TRACK_REACH of its middle, or on its turning
## place), or -1 off it.
func track_along(at: Vector3) -> float:
	if road == null:
		return -1.0
	return ForestTrack.along(road, at, TRACK_REACH)


## Hidden in the trees (the author's hideout): at the wheel, stopped and dark on the forest track
## from its HIDE_FROM on, where its trees stand between him and the road.
func hidden() -> bool:
	return vehicle != null and bool(vehicle.get("occupied")) \
		and not bool(vehicle.get("headlights_on")) \
		and absf(float(vehicle.get("speed"))) < STOPPED \
		and track_along(vehicle.global_position) >= ForestTrack.HIDE_FROM


## Where GO DARK sends him: the track's mouth from the road, its hideout once he's on it.
func _track_goal() -> Vector3:
	if road == null:
		return VIEWPOINT
	var deep := track_along(vehicle.global_position) >= 0.0
	return _on_track_ground(ForestTrack.HIDE_AT if deep else 0.0)


## The point `distance` along the track, on the ground (found once by a ray).
func _on_track_ground(distance: float) -> Vector3:
	if _track_ground.has(distance):
		return _track_ground[distance]
	var flat := ForestTrack.point_along(road, distance)
	var points: PackedVector3Array = road.points
	var at := Vector3(flat.x, points[ForestTrack.MOUTH_SAMPLE].y, flat.y)
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 30.0, at + Vector3.DOWN * 30.0,
		1, [(vehicle as CollisionObject3D).get_rid()])
	var hit := vehicle.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		at.y = (hit["position"] as Vector3).y
		_track_ground[distance] = at
	return at


func _at_shelter() -> bool:
	return shelter != Vector3.INF and bool(vehicle.get("occupied")) \
		and absf(float(vehicle.get("speed"))) < STOPPED \
		and vehicle.global_position.distance_to(shelter) < SHELTER_NEAR


func _follow_the_end() -> void:
	if not pursuers.is_empty():
		return
	if not _dark and hidden():
		_dark = true


func _check_end() -> void:
	_follow_the_end()
	if _completed or not poster_read:
		return
	_end_chase()
	_completed = true
	var next := LastRun.start_progress()
	next.set_value("run", "opening", true)
	checkpoint_reached.emit(next)
	drive_completed.emit()


## Out of the compound's gate with his keys back (C73): the escape over, stage 4 saved.
func _drive_out() -> void:
	if escape != null:
		escape.queue_free()
		escape = null
	if crew != null:
		crew.call("hide")
	stage = 4
	recovery_pose = OUTSIDE
	var config := start_progress()
	config.set_value("cargo", "stage", stage)
	checkpoint_reached.emit(config)
	chase_health = HEALTH
	_down = false
	_start_chase()
	_update_objective()


## Door 3's objectives on foot (C73; their words drafts for the author, S3).
func _door_three() -> Array[String]:
	var occupied := bool(vehicle.get("occupied"))
	if not keys_handed_in:
		if occupied:
			return ["HAND IN YOUR KEYS",
				"Get out (E) and take them to the dock office's hatch beside door 3."]
		return ["HAND IN YOUR KEYS", "At the dock office's hatch beside door 3, as drivers do: E."]
	if not _texted:
		if office == null or not bool(office.call("in_drivers_room", driver.global_position)):
			return ["WAIT IN THE DRIVERS' ROOM", "Through the man door at the warehouse's west "
				+ "corner: up its steps, E."]
		if not _coffee:
			return ["WAIT IN THE DRIVERS' ROOM", "Get a coffee from the machine by the window: E."]
		return ["WAIT IN THE DRIVERS' ROOM", "Your coffee in hand, by the window."]
	if not keys_taken:
		if not _left_room:
			return ["GET OUT OF THE DRIVERS' ROOM", "Before they reach the door."]
		if not _upstairs:
			return ["GET UPSTAIRS TO THE OFFICE", "Through the racking and up the stairs. Ctrl "
				+ "crouches; E behind a man takes him down."]
		return ["TAKE YOUR KEYS", "The key cabinet in the manager's office."]
	if not occupied:
		return ["GET DOWN TO YOUR VAN", "The fire escape, then door 3. Keep clear of the yard's "
			+ "torches."]
	return ["DRIVE OUT", "The gate's opening."]


## Door 3 as he first finds it (C73): keys in his pocket, no warning, no patrols; the man door and
## the fire door shut; the crew at work, unaware of him, the pallet's two at it.
func _reset_door_three() -> void:
	keys_handed_in = false
	keys_taken = false
	_texted = false
	_room_for = 0.0
	_gate_texted = false
	_coffee = false
	_end_window_scene()
	for pallet: Node3D in [closed_pallet, opened_pallet]:
		if pallet != null:
			pallet.queue_free()
	closed_pallet = null
	opened_pallet = null
	_show_load(true)
	_restart_inside()
	if stage == 3:
		_ensure_crew()
	if crew != null:
		crew.call("reset")
		if stage == 3:
			crew.call("stand_by")


## The escape's places inside as at its start: out of the room and upstairs not yet, the doors shut.
func _restart_inside() -> void:
	_left_room = false
	_upstairs = false
	_closing = 0.0
	if compound != null and office == null:
		office = compound.get("office_block") as Node3D
		house = compound.call("door_house") as Node3D
	if office != null:
		office.call("reset")
	if house != null:
		house.call("shut_man_door")


## Door 3 as time passes (C73): the wait in the drivers' room, the caption, the warning and the
## patrols; with his keys back in the van, the gate opens; out of it, stage 4.
func _follow_door_three(delta: float) -> void:
	var at := driver.global_position if driver != null else Vector3.INF
	var inside := office != null and bool(office.call("in_drivers_room", at))
	if inside and house != null and bool(house.get("man_door_open")):
		_closing += delta
		if _closing >= CLOSER_AFTER:
			_closing = 0.0
			house.call("close_man_door")
	if keys_handed_in and not _texted and _coffee and _window == null and inside:
		_room_for += delta
		if _room_for >= WAIT_SECONDS:
			_play_window()
	if _window != null and cutscene_playing.is_valid():
		_window_started = _window_started or bool(cutscene_playing.call())
		if _window_started and not bool(cutscene_playing.call()):
			_window_ends()
	if _texted and not keys_taken:
		if not _left_room and not inside:
			_left_room = true
		if _left_room and not _upstairs and at.y > UPSTAIRS \
				and OFFICE_FLOOR.has_point(Vector2(at.x, at.z)):
			_upstairs = true
	if keys_taken and bool(vehicle.get("occupied")) and not _moments.has("gate") \
			and _bursting_out():
		_moment("gate", _gate_shot())
	if keys_taken and bool(vehicle.get("occupied")):
		if not _gate_texted:
			_gate_texted = true
			text_received.emit(WARNING_SENDER, GATE_TEXT)
			compound.call("let_out")
		if vehicle.global_position.z > compound.GATE_Z + OUT_PAST:
			_drive_out()


## Inside the east warehouse at door 3 (stage 3): the van behind its wall is not his to board
## from in there; his way out is the fire escape.
func boarding_blocked(at: Vector3) -> bool:
	return active and stage == 3 and WAREHOUSE.has_point(Vector2(at.x, at.z)) and at.y > 0.6


## Whether the van is going out through the opening gate (spec §6.2's moment): within
## GATE_MOMENT_FROM of it, between its posts and lined up through it, rolling forward, and its
## way clear for the shot.
func _bursting_out() -> bool:
	var at := vehicle.global_position
	var gate_z := float(compound.GATE_Z)
	return (float(vehicle.get("speed")) > 1.0 and (bool(compound.call("gate_open"))
		or bool(compound.call("gate_opening"))) and at.z > gate_z - GATE_MOMENT_FROM
		and at.z < gate_z and absf(at.x - float(compound.GATE_X)) < float(compound.GATE_WIDE)
		/ 2.0 and -vehicle.global_basis.z.z > cos(deg_to_rad(GATE_LINED_UP))
		and bool(vehicle.call("clear_ahead", GATE_MOMENT)))


## A moment (spec §7.4), once since this load.
func _moment(key: String, shot: Dictionary) -> void:
	if _moments.has(key) or not play_moment.is_valid():
		return
	_moments[key] = true
	play_moment.call(shot)


## "The van bursts through the opening gate" (spec §6.2): low outside the gate, looking back at it.
func _gate_shot() -> Dictionary:
	var gate := Vector3(float(compound.GATE_X), 0.0, float(compound.GATE_Z))
	var eye := gate + Vector3(3.5, 0.6, 7.0)
	return {"name": "the_gate", "seconds": GATE_MOMENT, "fov": Vector2(44.0, 50.0), "exposure": 1.3,
		"gamma": 0.8, "from": _view(eye, gate + Vector3(0.0, 1.4, -2.0)),
		"to": _view(eye, gate + Vector3(0.0, 1.2, 3.0))}


## "An SUV spins out on the wet road at the gas station" (spec §6.2): from beside the road, the SUV
## turning on the wet asphalt, from its side away from the van so the van never stands between.
func _spin_shot(suv: Node3D) -> Dictionary:
	var at := suv.global_position
	var across := suv.global_basis.x
	across.y = 0.0
	if across.dot(vehicle.global_position - at) > 0.0:
		across = -across
	var eye := at + across.normalized() * 9.0 + Vector3.UP * 1.6
	return {"name": "the_spin", "seconds": SPIN_MOMENT, "fov": Vector2(42.0, 38.0), "exposure": 1.3,
		"gamma": 0.8, "from": _view(eye, at + Vector3.UP * 0.6),
		"to": _view(eye, at + Vector3.UP * 0.5)}


## A chasing SUV driving past within DARK_NEAR, not knowing where he is, as the van stands hidden
## and dark on the forest track (going dark's moment, spec §6.2), else null.
func _passing_the_dark() -> Node3D:
	if not hidden():
		return null
	for chaser in pursuers:
		if is_instance_valid(chaser) and not bool(chaser.get("out")) \
				and float(chaser.get("speed")) > DARK_PASSING and not bool(chaser.call("knows")):
			var suv := chaser.get("suv") as Node3D
			if is_instance_valid(suv) and suv.global_position.distance_to(
					vehicle.global_position) < DARK_NEAR:
				return suv
	return null


## Whether the director is free for a shot (none playing).
func _free_to_cut() -> bool:
	return not cutscene_playing.is_valid() or not bool(cutscene_playing.call())


## The chase's first SUV after him and near, the van driving on along the road with its way clear
## for the hunt's shot, else null.
func _hunter() -> Node3D:
	if pursuers.is_empty() or not is_instance_valid(pursuers[0]):
		return null
	var lead: Node = pursuers[0]
	var suv := lead.get("suv") as Node3D
	if bool(lead.get("out")) or float(lead.get("speed")) < HUNT_SPEED or not is_instance_valid(suv) \
			or suv.global_position.distance_to(vehicle.global_position) > HUNT_NEAR:
		return null
	if absf(float(vehicle.get("speed"))) < HUNT_SPEED \
			or not bool(vehicle.call("clear_ahead", HUNT_MOMENT)):
		return null
	var points: PackedVector3Array = road.points
	var here := _nearest_sample(vehicle.global_position)
	var along := points[mini(here + 1, points.size() - 1)] - points[maxi(here - 1, 0)]
	along.y = 0.0
	var forward := -vehicle.global_basis.z
	forward.y = 0.0
	if absf(forward.normalized().dot(along.normalized())) < HUNT_ALIGNED:
		return null
	return suv


## A chasing SUV closed up within CLOSE_NEAR of the van, both driving on, the van's way clear for
## the shot, else null.
func _closer() -> Node3D:
	if absf(float(vehicle.get("speed"))) < CLOSE_SPEED \
			or not bool(vehicle.call("clear_ahead", CLOSE_MOMENT)):
		return null
	for chaser in pursuers:
		if not is_instance_valid(chaser) or bool(chaser.get("out")) or bool(chaser.get("lost")):
			continue
		var suv := chaser.get("suv") as Node3D
		if is_instance_valid(suv) and float(chaser.get("speed")) > CLOSE_SPEED \
				and suv.global_position.distance_to(vehicle.global_position) < CLOSE_NEAR:
			return suv
	return null


## A shot whose camera `frame` works out again each frame from the shot's time (null keeps it
## where it was).
func _tracked(shot: Dictionary, frame: Callable) -> Dictionary:
	var first: Variant = frame.call(0.0)
	shot["from"] = first
	shot["to"] = first
	shot["tick"] = func(time: float) -> void:
		var view: Variant = frame.call(time)
		if view is Transform3D:
			shot["from"] = view
			shot["to"] = view
	return shot


## A camera moving from `eye` to `eye_to` over `seconds`, eased, its aim easing after `aim`'s point
## (null once its subject is gone).
func _following(eye: Vector3, eye_to: Vector3, seconds: float, aim: Callable) -> Callable:
	var state := {"look": aim.call(), "time": 0.0}
	return func(time: float) -> Variant:
		var target: Variant = aim.call()
		if target is Vector3 and state["look"] is Vector3:
			var step := maxf(time - float(state["time"]), 0.0)
			state["look"] = (state["look"] as Vector3).lerp(target, 1.0 - exp(-AIM_EASE * step))
		state["time"] = time
		if not (state["look"] is Vector3):
			return null
		var share := smoothstep(0.0, 1.0, clampf(time / seconds, 0.0, 1.0))
		return _view(eye.lerp(eye_to, share), state["look"])


## A point following `body` (`lift` over its place), or null once it's gone.
func _aim_at(body: Node3D, lift: float) -> Callable:
	return func() -> Variant:
		return body.global_position + Vector3.UP * lift if is_instance_valid(body) else null


## The road sample nearest `at` (flat).
func _nearest_sample(at: Vector3) -> int:
	var points: PackedVector3Array = road.points
	var best := 0
	for index in range(points.size()):
		if Vector2(points[index].x - at.x, points[index].z - at.z).length_squared() \
				< Vector2(points[best].x - at.x, points[best].z - at.z).length_squared():
			best = index
	return best


## On the ground under `at` (a ray), lifted `lift`.
func _grounded(at: Vector3, lift: float) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 20.0, at + Vector3.DOWN * 20.0,
		1, [(vehicle as CollisionObject3D).get_rid()])
	var hit := vehicle.get_world_3d().direct_space_state.intersect_ray(query)
	return ((hit["position"] as Vector3) if not hit.is_empty() else at) + Vector3.UP * lift


## "They appear" (the author's chase shots): a long lens low on the road's far verge ahead of the
## van, past where it will be when the shot ends, its aim easing after the first SUV behind it, the
## SUVs' lamps flaring through the rain behind the van coming on.
func _hunt_shot(suv: Node3D) -> Dictionary:
	var points: PackedVector3Array = road.points
	var widths: PackedFloat32Array = road.half_widths
	var here := _nearest_sample(vehicle.global_position)
	var forward := -vehicle.global_basis.z
	var down := points[maxi(here - 1, 0)] - points[mini(here + 1, points.size() - 1)]
	var way := -1 if forward.dot(down) >= 0.0 else 1
	var reach := absf(float(vehicle.get("speed"))) * HUNT_MOMENT + HUNT_AHEAD
	var ahead := clampi(here + way * int(reach / ForestTrack.GhatRoad.SPACING), 1,
		points.size() - 2)
	var along := points[ahead + way] - points[ahead - way]
	var right := Vector3(along.x, 0.0, along.z).normalized().cross(Vector3.UP)
	var eye := _grounded(points[ahead] - right * (widths[ahead] + HUNT_OUT), HUNT_HEIGHT)
	var aim := func() -> Variant:
		if not is_instance_valid(suv):
			return null
		return suv.global_position.lerp(vehicle.global_position, 0.25) + Vector3.UP * 0.9
	var shot := {"name": "the_hunt", "seconds": HUNT_MOMENT, "fov": HUNT_FOV, "exposure": 1.3,
		"gamma": 0.8}
	return _tracked(shot, _following(eye, eye + Vector3.UP * 0.15, HUNT_MOMENT, aim))


## "They close in": low by the SUV's rear wheel, riding with it, drifting forward along its flank,
## aimed past its bonnet at the van it's coming up on.
func _closing_shot(suv: Node3D) -> Dictionary:
	var van := vehicle
	var frame := func(time: float) -> Variant:
		if not is_instance_valid(suv) or not is_instance_valid(van):
			return null
		var share := smoothstep(0.0, 1.0, clampf(time / CLOSE_MOMENT, 0.0, 1.0))
		var place := suv.global_transform
		var look := (place * CLOSE_LOOK).lerp(van.global_position + Vector3.UP * 1.2, 0.4)
		return _view(place * CLOSE_FROM.lerp(CLOSE_TO, share), look)
	var shot := {"name": "the_closing", "seconds": CLOSE_MOMENT, "fov": CLOSE_FOV,
		"exposure": 1.3, "gamma": 0.8}
	return _tracked(shot, frame)


## "They pass the hideout" (spec §6.2's beams sweeping over the dark van; the author's hideout): two
## shots, cut under a dip. From the track PASS_DEEPER past the van, low and aside, looking back
## past its dark nose through the trees to the SUV's lamps going by; then from the road's far verge
## at the track's mouth, a long lens after the SUV driving on, the track dark beside it.
func _pass_shots(suv: Node3D) -> Array:
	var along := track_along(vehicle.global_position)
	var deeper := ForestTrack.point_along(road, minf(along + PASS_DEEPER, ForestTrack.LENGTH))
	var beside := ForestTrack.point_along(road, minf(along + PASS_DEEPER + 0.5,
		ForestTrack.LENGTH)) - deeper
	var aside := beside.normalized().orthogonal() * PASS_ASIDE
	var eye := _grounded(Vector3(deeper.x + aside.x, vehicle.global_position.y, deeper.y
		+ aside.y), PASS_HEIGHT)
	var trees := {"name": "the_dark", "seconds": PASS_SHOTS.x, "fov": PASS_FOV, "exposure": 1.3,
		"gamma": 0.8}
	_tracked(trees, _following(eye, eye + Vector3.UP * 0.12, PASS_SHOTS.x, _aim_at(suv, 1.0)))
	var points: PackedVector3Array = road.points
	var widths: PackedFloat32Array = road.half_widths
	var mouth := ForestTrack.MOUTH_SAMPLE
	var way := points[mouth - 1] - points[mouth + 1]
	var right := Vector3(way.x, 0.0, way.z).normalized().cross(Vector3.UP)
	var verge := _grounded(points[mouth] - right * (widths[mouth] + VERGE_OUT), VERGE_HEIGHT)
	var road_shot := {"name": "the_pass", "seconds": PASS_SHOTS.y, "fov": VERGE_FOV,
		"exposure": 1.3, "gamma": 0.8}
	_tracked(road_shot, _following(verge, verge, PASS_SHOTS.y, _aim_at(suv, 0.8)))
	return [trees, road_shot]


## Plays the pass's shots once (going dark's moment), the van stopped in the dark.
func _play_pass(suv: Node3D) -> void:
	if _moments.has("dark") or not play_cutscene.is_valid() or not _free_to_cut():
		return
	_moments["dark"] = true
	play_cutscene.call(_pass_shots(suv))


## Lost while he isn't hidden among the trees (the author, 2026-12-20: an SUV going past a van in
## plain sight finds it): each SUV that lost him turns back to search the road, a new driver from
## where it stands, coming back past where he is; what it sees there is its own.
func _search_back() -> void:
	_searches += 1
	for index in range(pursuers.size()):
		var chaser: Node = pursuers[index]
		if not is_instance_valid(chaser) or bool(chaser.get("out")) or not bool(chaser.get("lost")):
			continue
		var suv := chaser.get("suv") as Node3D
		chaser.get_parent().remove_child(chaser)
		chaser.queue_free()
		var searcher := Pursuer.new()
		searcher.name = "Pursuer%d" % (index + 1)
		add_child(searcher)
		searcher.call("setup", suv, road, vehicle, suv.global_transform, CHASE_GAPS[index],
			CHASE_GRIPS[index], CHASE_SEEDS[index] + 10 * _searches)
		searcher.connect("fired", _hit)
		pursuers[index] = searcher
	for chaser in pursuers:
		for other in pursuers:
			if chaser != other and is_instance_valid(chaser) and is_instance_valid(other):
				chaser.call("ignore", other.get("suv"))


func _view(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)


## His keys are in the office (C73): the van can't be driven until he takes them back.
func keys_away() -> bool:
	return active and stage == 3 and keys_handed_in and not keys_taken


## Where a caught Ethan starts again (C73): the drivers' room once the patrols hunt, else nowhere
## (the app puts him in the van).
func retry_on_foot() -> Vector3:
	return DRIVERS_ROOM if active and stage == 3 and _texted else Vector3.INF


## What a reload puts back that recovering the van does not: docked at door 3, its rear doors
## open, as they had to be to dock.
func restore_place() -> void:
	if stage == 3 and vehicle != null:
		vehicle.set("rear_doors_open", true)


func _behind_the_van(at: Vector3) -> bool:
	var local := vehicle.to_local(at)
	return local.z > VAN_REAR + REAR_REACH.x and local.z < VAN_REAR + REAR_REACH.y \
		and absf(local.x) < REAR_WIDTH


func recover() -> void:
	vehicle.recover(recovery_pose)
	restore_place()
	if chasing():
		_start_chase()
	if stage != 3:
		return
	if escape != null:
		escape.call("reset")
	if _texted:
		keys_taken = false
		_gate_texted = false
		_restart_inside()
		if compound != null:
			compound.call("shut_now")
		if escape != null:
			escape.set("warned", true)
			escape.set("in_van_catch", false)
		_begin_crew()
	else:
		_reset_door_three()


func place_reached() -> String:
	return PLACES[stage]


func place_next() -> String:
	return NEXT[stage]


func _physics_process(delta: float) -> void:
	if _hand_when_shut and not bool(vehicle.call("rear_doors_busy")):
		_hand_when_shut = false
		if not bool(vehicle.get("rear_doors_open")):
			shed.call("call_dock_hand", vehicle, SEAL_NUMBER)
	if active and stage == 3:
		_follow_door_three(delta)
	if active and stage <= 4:
		_update_objective()
	if active and stage == 4:
		_follow_chase(delta)
		_check_end()


func _update_objective() -> void:
	var title := ""
	var detail := ""
	if (stage == 1 or stage == 2) and compound != null:
		var words := _to_the_compound()
		title = words[0]
		detail = words[1]
	if stage == 3:
		var words := _door_three()
		title = words[0]
		detail = words[1]
	if stage == 4:
		var words := _losing_them()
		title = words[0]
		detail = words[1]
	if stage == 0 and shed != null:
		if shed.vehicle_through():
			var bay := _bay()
			var verdict: String = bay.get("verdict")
			var sealing := _sealing()
			if not sealing.is_empty():
				title = sealing[0]
				detail = sealing[1]
			elif bool(bay.get("chocked")):
				var loading := _loading()
				title = loading[0]
				detail = loading[1]
			elif verdict == "docked":
				title = "CHOCK THE WHEEL"
				detail = "Get out and press E at the rear wheel on the driver's side."
			elif MISSES.has(verdict):
				title = "BACK ONTO BAY 9"
				detail = MISSES[verdict]
				if MEASURES.has(verdict):
					detail = detail % float((bay.get("measured") as Dictionary)[MEASURES[verdict]])
			elif not bool(vehicle.get("rear_doors_open")):
				title = "OPEN THE REAR DOORS"
				detail = "They can't open once docked: stop, get out and press E at the back."
			else:
				title = "BACK ONTO BAY 9"
				detail = ("Press Q until R lights, then back in slowly between the guides to the "
					+ "bumpers.")
		elif shed.checking():
			title = "WAIT AT THE GATE"
			detail = "The guard is checking the run sheet."
		elif shed.barrier_rising():
			title = "WAIT FOR THE BARRIER"
			detail = "The barrier is rising."
		elif shed.barrier_open():
			title = "DRIVE THROUGH THE GATE"
			detail = "The barrier is up."
		elif shed.vehicle_near():
			title = "STOP AT THE GATE"
			detail = _to_window(shed.window_gap(), shed.window_in_reach())
		else:
			title = "DRIVE TO THE TRANSFER SHED"
			detail = ""
	_title = title
	if title + detail != _shown:
		_shown = title + detail
		objective_changed.emit(title, detail)


## The dock hand's lines at the seal (C72), for the app to play over the seal's scene.
func father_lines() -> Array:
	return FATHER_LINES


## The radio's appeal is due (C72): sealed, at the wheel, well clear of the shed, not yet heard.
func radio_due() -> bool:
	return active and stage == 1 and not _radio_played and vehicle != null \
		and bool(vehicle.get("occupied")) and vehicle.global_position.distance_to(RADIO_FROM) \
		> RADIO_CLEAR


func radio_played() -> void:
	_radio_played = true


## The chase on: SUVs after him, not yet lost, not yet out.
func chasing() -> bool:
	return active and stage == 4 and not pursuers.is_empty() and not _dark and not poster_read


## After he's shot down (the app's fade): the van at the gate again, his health whole, its holes
## gone, and two SUVs behind it.
func retry_chase() -> void:
	recovery_pose = OUTSIDE
	vehicle.recover(OUTSIDE)
	(vehicle.get_node("VanPresentation") as Node).call("clear_holes")
	chase_health = HEALTH
	_down = false
	_dark = false
	_start_chase()
	_update_objective()


## Two SUVs from the yard behind the gate: the first (high grip) closes up beside the cab on the
## straights and spins out at the gas station; the second (low grip) falls back on the hairpins.
func _start_chase() -> void:
	_end_chase()
	_searches = 0
	if road == null or vehicle == null:
		return
	for index in range(2):
		var suv := ScriptedSuv.new()
		suv.name = "ChasingSuv%d" % (index + 1)
		add_child(suv)
		suv.call("set_lights", true)
		var chaser := Pursuer.new()
		chaser.name = "Pursuer%d" % (index + 1)
		add_child(chaser)
		chaser.call("setup", suv, road, vehicle, _waiting_at(CHASE_SAMPLES[index]),
			CHASE_GAPS[index], CHASE_GRIPS[index], CHASE_SEEDS[index])
		chaser.connect("fired", _hit)
		pursuers.append(chaser)
	pursuers[0].set("pulls_alongside", true)
	pursuers[0].call("spin_out_at", SPIN_SAMPLE)
	pursuers[0].call("ignore", pursuers[1].get("suv"))
	pursuers[1].call("ignore", pursuers[0].get("suv"))


## A chasing SUV waiting on the valley road at road sample `index`, facing west, in its lane.
func _waiting_at(index: int) -> Transform3D:
	var points: PackedVector3Array = road.points
	var basis := Basis.looking_at(points[index - 1] - points[index + 1], Vector3.UP)
	return Transform3D(basis, points[index] + basis.x * 1.4)


func _end_chase() -> void:
	for chaser in pursuers:
		if is_instance_valid(chaser):
			var suv := chaser.get("suv") as Node
			if is_instance_valid(suv):
				suv.get_parent().remove_child(suv)
				suv.queue_free()
			chaser.get_parent().remove_child(chaser)
			chaser.queue_free()
	pursuers.clear()
	_lost_for = -1.0


## A hit from the chase: its mark on the van; through the cab's glass, his health (the mission's,
## §9.3), and at 0 the app's retry.
func _hit(at: Vector3, normal: Vector3, glass: bool) -> void:
	if not active or stage != 4 or _down:
		return
	(vehicle.get_node("VanPresentation") as Node).call("add_hole", at, normal, glass)
	if not glass:
		return
	chase_health = maxf(0.0, chase_health - GLASS_DAMAGE)
	if chase_health <= 0.0:
		_down = true
		chase_down.emit()


## They've lost him when every SUV has lost him or is out: then GO DARK is done; the SUVs drive on
## and are taken away a little later.
func _follow_chase(delta: float) -> void:
	if pursuers.is_empty():
		return
	var lead: Node = pursuers[0]
	if not _moments.has("spin") and is_instance_valid(lead) and bool(lead.call("spinning")) \
			and bool(vehicle.call("clear_ahead", SPIN_MOMENT)):
		_moment("spin", _spin_shot(lead.get("suv") as Node3D))
	if not _moments.has("hunt") and not _dark and _free_to_cut():
		var hunter := _hunter()
		if hunter != null:
			_moment("hunt", _hunt_shot(hunter))
	if not _moments.has("closing") and not _dark and _free_to_cut():
		var closer := _closer()
		if closer != null:
			_moment("closing", _closing_shot(closer))
	if not _moments.has("dark"):
		var passing := _passing_the_dark()
		if passing != null:
			_play_pass(passing)
	if _dark:
		_lost_for += delta
		if _lost_for >= GONE_AFTER:
			_end_chase()
		return
	var gone := true
	for chaser in pursuers:
		gone = gone and (bool(chaser.get("lost")) or bool(chaser.get("out")))
	if gone and hidden():
		_dark = true
		_lost_for = 0.0
	elif gone:
		_search_back()
