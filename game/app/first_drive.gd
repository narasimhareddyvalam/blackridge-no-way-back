extends Node3D

const Driver = preload("res://features/characters/driver/driver.gd")
const Audio = preload("res://features/audio/first_drive/driving_audio.gd")
const Footsteps = preload("res://features/characters/driver/footsteps.gd")
const ShedSounds = preload("res://features/environments/industrial_loop/shed_sounds.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const WrongCargo = preload("res://features/missions/the_wrong_cargo/the_wrong_cargo.gd")
const SealCutscene = preload("res://features/missions/the_wrong_cargo/seal_cutscene.gd")
const CutsceneDirector = preload("res://features/cinematics/cutscene_director.gd")
const DriveCamera = preload("res://features/cinematics/drive_camera.gd")
const PhoneCall = preload("res://features/missions/night_freight/phone_call.gd")
const Opening = preload("res://features/missions/night_freight/opening_cutscene.gd")
const Escape = preload("res://features/missions/the_wrong_cargo/escape.gd")
const CrossingCleanup = preload("res://features/missions/night_freight/crossing_cleanup.gd")
const CargoOpening = preload("res://features/missions/the_wrong_cargo/opening_cutscene.gd")
const FreightOpening = preload("res://features/missions/last_run/opening_cutscene.gd")
const LastRun = preload("res://features/missions/last_run/last_run.gd")
const DriveLessons = preload("res://features/ui/driving_hud/drive_lessons.gd")
const SaveFile = preload("res://shared/save/save_file.gd")
const Presentation = preload("res://features/vehicles/freight_van/van_presentation.gd")
const AiDebug = preload("res://features/ui/ai_debug/ai_debug_view.gd")
const PROGRESS_PATH := "user://progress.cfg"
const SETTINGS_PATH := "user://settings.cfg"
const SHEET_RANGE := 1.6
const SIGN_DELAY := 1.2
const SHEET_HOLD := 6.0
const SHEET_WALK_AWAY := 1.5
## The help box's view lesson waits for the van's first VIEW_LESSON metres; the prompt to recover a
## van stuck under W for STUCK_HINT seconds shows RECOVER_SHOWN seconds.
const VIEW_LESSON := 25.0
const RECOVER_SHOWN := 6.0
const FAST := 12.5
const STUCK_HINT := 3.0
const BOARD_SPOT := Vector3(-2.02, 0.0, -0.51)
const BOARD_RANGE := 4.5
## How long a moment waits for a page he is reading to be closed (rework Plan E part 1).
const MOMENT_WAIT := 20.0
## EnterVan's frame rate (ethan.glb.import); the boarding moments are its phase table's frames
## (CHANGE-BRIEF.md §4).
const CLIP_FPS := 30.0
const DOOR_GRAB := 32.0 / CLIP_FPS
const REACH_FROM := 22.0 / CLIP_FPS
const GRIP_ELBOW := Vector3(-1.85, 0.85, -0.95)
const DOOR_OPENED := 48.0 / CLIP_FPS
const CUT := 62.0 / CLIP_FPS
const FADE_OUT := 0.25
const CAUGHT_FADE := 0.5
## A takedown from behind (spec §9.2): its prompt and its close shot's length (§7.1); and how
## near a guard must be for the meters to show (§9.3).
const TAKE_DOWN := "Take him down"
const TAKEDOWN_SHOT := 1.0
## The takedown's struggle (C85), heard where the two men are.
const TAKEDOWN_STRUGGLE = preload("res://features/audio/combat/takedown_struggle.wav")
const DANGER_NEAR := 40.0
const FADE_IN := 0.5
const IGNITION_DELAY := 0.6
## A press and release of B closer than this is a tap, which switches the view (C75).
const VIEW_TAP := 0.3
## In third person, how long the hit is seen through the windshield before the camera behind
## the van comes back, unless the shock's shot (C67) takes the view first (design §6.1).
const HIT_CUT := 2.0
const EXIT_FROM := 2.6
const EXIT_SPOT := Vector3(-1.88, 0.0, -0.5)
const SEAT_FLOOR := Vector3(-0.45, 0.0, -0.5)
const PASSENGER_EXIT := Vector3(1.85, 0.2, -0.72)
const EXIT_DOOR := 2.26
const PUSH := Vector2(3.55, 4.35)
const SLAM := 0.2
## The shock's shot (C67): its length (inside the 4 s hold), its camera from and to in the van's
## space (off the front-left, a little above his eyes so it sees over the dash to his hands on
## the wheel, pushing in a little), the wheel's rim.
const SHOCK_SECONDS := 3.5
const SHOCK_FROM := Vector3(-1.05, 1.72, -3.4)
const SHOCK_TO := Vector3(-0.95, 1.70, -3.15)
## The share of the wheel's half-width where the rim's tube is held.
const SHOCK_RIM_SHARE := 0.9
## Where the shot looks: this far below his eye, between his face and his hands on the wheel.
const SHOCK_LOOK_DROP := 0.46
## The dash's glow on his face and hands in the shot (instrument lights at night, cool and dim),
## in the van's space, in front of him at the instruments' height.
const SHOCK_GLOW := Vector3(-0.45, 1.42, -1.25)
## Mission 1's end after the hit (spec §6.1 step 8; C78): held in bay 2, wide on the van in the
## rain from its front left, then close through the cracked windshield on Ethan at the wheel.
const BAY_WIDE_FROM := Vector3(-6.5, 3.2, -9.0)
const BAY_WIDE_TO := Vector3(-5.6, 2.8, -8.0)
const BAY_SECONDS := Vector2(4.0, 5.5)
const REACH_DOOR := 0.3
const IMPACT_SPEED := 9.0
const ENDING_HOLD := 9.0
const ENDING_FADE := 3.0
const ENDING_BLACK := 2.0
## His panic in bay 2, in "frozen" (the author, 2026-12-20: "make sure ethan face looks terrfied
## and like hes getting anxeity attack"; his face can't move, so his body shows it, driver.gd's
## panic()): close on him through the wet glass, from PANIC_FROM looking at PANIC_LOOK (his face to
## his hands on the wheel) in to PANIC_TO looking at PANIC_FACE, in the van's space, the lens
## narrowing; a hard cold key on his face from the front right and above (the yard's floodlights
## through the glass), the dash's glow dimmer; then a fade to black over PANIC_FADE.
const PANIC_FROM := Vector3(-0.92, 1.76, -2.22)
const PANIC_LOOK := Vector3(-0.45, 1.52, -0.95)
const PANIC_TO := Vector3(-0.82, 1.76, -2.02)
const PANIC_FACE := Vector3(-0.45, 1.69, -0.98)
const PANIC_LENS := Vector2(40.0, 24.0)
const PANIC_KEY := Vector3(-0.2, 1.92, -1.25)
const PANIC_KEY_COLOUR := Color(0.86, 0.92, 1.0)
const PANIC_KEY_ENERGY := 2.4
const PANIC_KEY_RANGE := 1.2
const PANIC_GLOW_ENERGY := 0.7
const PANIC_FADE := 1.5
## Then the depot yard in the rain under its lamps (the author, 2026-12-20, of the black after
## "frozen": "add some other shot in that gap"): from the van's front left, rising and drawing back
## over the yard (in the van's space), short of the building that faces the bay with its
## floodlights, about 19.6 m off; the lens widening, YARD_SECONDS long and fading to black over
## YARD_FADE; then a beat of black, CLEANUP_BLACK, before the crossing's first shot.
const YARD_FROM := Vector3(-7.0, 4.0, -11.0)
const YARD_TO := Vector3(-9.0, 9.5, -17.5)
const YARD_LENS := Vector2(40.0, 46.0)
const YARD_SECONDS := 5.0
const YARD_FADE := 0.5
const CLEANUP_BLACK := 0.2
const TITLE_FADE_OUT := 0.35
const TITLE_FADE_IN := 0.8
const DAY := 86400
const MONTHS: Array[String] = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep",
	"Oct", "Nov", "Dec"]

@onready var van: CharacterBody3D = $FreightVan
@onready var route: Node = $DrivingTrial
@onready var hud: CanvasLayer = $DrivingHud
@onready var world: Node3D = $IndustrialLoop
var driver: CharacterBody3D
## How many times each of the app's own sounds has played, by name (the tests read it).
var played := {}
var cargo: Node
## Mission 3, Last Run (#359): driven through the same calls as Mission 2.
var run: Node
var title_camera: Camera3D
## The dock hand's round to seal the van, shown as a cutscene (#333).
var seal_cutscene: Node
## Plays the story's cutscenes in the film look (#357): Mission 1's opening on a fresh start.
var cutscene: Node
## The cinematic camera while B is held at the wheel (spec §9.1, Plan E part 5).
var drive_camera: Camera3D
var _audio: Node
var _footsteps: Footsteps
var _on_title: bool = false
var _changing: bool = false
var _exit_query := PhysicsShapeQueryParameters3D.new()
var _hint_time: float = 0.0
var _begun: bool = false
var _boarding: bool = false
var _boarding_token: int = 0
## Whether one of the missions' moments is playing (rework Plan E), not a scene of their own.
var _moment_on: bool = false
var _awaiting_van: bool = false
var _route_title: String = ""
var _route_detail: String = ""
var _ending: bool = false
var _ended: bool = false
var _ending_token: int = 0
var _signed: bool = false
var _sheet_token: int = 0
var _lessons := DriveLessons.new()
var _document_at := Vector3.ZERO
var _odometer: float = 0.0
var _stuck_for: float = 0.0
var _recover_left: float = 0.0
var _call_done: bool = false
var _mission: Node
## The guards' debug view (Assignment 9; F3).
var ai_debug: Node3D
## The view the player chose (C75): "third", the default, or "first", on foot and in the van.
var view_mode: String = "third"
var _view_held: float = -1.0
var _drive_shot: bool = false
var _hit_cut_left: float = 0.0
var _lines_token: int = 0
var _sealing_seen: bool = false
var _named: String = ""


func _ready() -> void:
	if get_tree().current_scene == self:
		route.checkpoint_path = PROGRESS_PATH
		hud.settings_path = SETTINGS_PATH
	driver = Driver.new()
	driver.name = "Driver"
	add_child(driver)
	ai_debug = AiDebug.new()
	ai_debug.name = "AiDebug"
	ai_debug.guards_source = _all_guards
	add_child(ai_debug)
	var exit_shape := CapsuleShape3D.new()
	exit_shape.radius = 0.35
	exit_shape.height = 1.8
	_exit_query.shape = exit_shape
	_exit_query.collision_mask = 3
	_exit_query.exclude = [van.get_rid(), driver.get_rid()]
	_audio = Audio.new()
	add_child(_audio)
	_audio.configure(van)
	_footsteps = Footsteps.new()
	_footsteps.name = "Footsteps"
	driver.add_child(_footsteps)
	_footsteps.setup(driver)
	_footsteps.van = van
	route.objective_changed.connect(_route_objective)
	route.checkpoint_saved.connect(func() -> void:
		hud.notify("Checkpoint saved")
		hud.cue("checkpoint_saved"))
	route.checkpoint_save_failed.connect(_checkpoint_save_failed)
	route.drive_completed.connect(_drive_completed)
	route.struck.connect(_struck)
	route.came_to_rest.connect(_shock)
	route.phone_call.ringing.connect(_call_ringing)
	route.phone_call.missed.connect(_call_missed)
	route.phone_call.connected.connect(_call_connected)
	route.phone_call.line_started.connect(hud.show_subtitle)
	route.phone_call.ended.connect(_call_ended)
	route.road = world.road
	route.crossing = world.crossing
	route.playable_area = world.playable_area
	cargo = WrongCargo.new()
	cargo.name = "TheWrongCargo"
	add_child(cargo)
	cargo.objective_changed.connect(_route_objective)
	cargo.seal_checked.connect(_show_seal_log)
	cargo.lines_due.connect(func(lines: Array) -> void:
		_lines_token += 1
		_play_lines(lines, _lines_token))
	cargo.paper_shown.connect(_show_seal_check)
	cargo.checkpoint_reached.connect(route.save_progress)
	cargo.escape_caught.connect(_caught_escaping)
	cargo.chase_down.connect(_down_in_chase)
	cargo.road = world.road
	cargo.drive_completed.connect(_drive_completed)
	cargo.road_end = world.road_points[WrongCargo.END_SAMPLE]
	cargo.shelter = (world.crossing.get_node("Shelter") as Node3D).global_position
	cargo.text_received.connect(hud.show_text_message)
	cargo.shed = world.transfer_shed
	cargo.yard = world.container_yard
	cargo.compound = world.compound
	cargo.driver = driver
	run = LastRun.new()
	run.name = "LastRun"
	add_child(run)
	run.objective_changed.connect(_route_objective)
	run.checkpoint_reached.connect(route.save_progress)
	run.driver = driver
	run.waterfront = world.harbour_flats.waterfront
	run.airfield = world.harbour_flats.airfield
	run.intercept_failed.connect(_intercept_failed)
	run.port_line = world.harbour_flats.port_line
	run.roadworks = world.harbour_flats.roadworks
	run.container_yard = world.container_yard
	run.call_now.connect(func(lines: Array) -> void:
		if not route.phone_call.active:
			route.phone_call.start("MAYA", lines))
	run.ambush_caught.connect(_caught_in_ambush)
	run.paper_shown.connect(_show_seal_check)
	run.lines_due.connect(func(lines: Array) -> void:
		_lines_token += 1
		_play_lines(lines, _lines_token))
	run.line_spoken.connect(hud.show_subtitle)
	run.lines_cleared.connect(hud.clear_subtitle)
	run.text_received.connect(hud.show_text_message)
	run.stand_ethan.connect(_stand_ethan)
	run.seat_ethan.connect(_seat_ethan)
	run.hangar_lost.connect(_lost_in_hangar)
	run.standoff_lost.connect(_lost_standoff)
	run.ending_started.connect(_ending_begins)
	run.game_finished.connect(_game_finished)
	(world.transfer_shed.get("pallet_jack") as Node).set("driver", driver)
	(world.transfer_shed.get("forklift") as Node).set("walker", driver)
	_audio.set("shelter", func(at: Vector3) -> float: return ShedSounds.shelter(at))
	_footsteps.shelter = func(at: Vector3) -> float: return ShedSounds.shelter(at)
	var stairs: Array[Dictionary] = [(world.transfer_shed.get("side_door") as Node).call("stair")]
	for stair: Dictionary in (world.compound.get("office_block") as Node).call("stairs"):
		stairs.append(stair)
	driver.set("stairs", stairs)
	world.transfer_shed.set("driver_eye", van.get_node("VanPresentation").driving_camera)
	world.compound.set("driver_eye", van.get_node("VanPresentation").driving_camera)
	var lamps: Array[Light3D] = []
	for light in world.find_children("*", "Light3D", true, false):
		if light is SpotLight3D or light is OmniLight3D:
			lamps.append(light)
	van.get_node("VanPresentation").set("lamps", lamps)
	seal_cutscene = SealCutscene.new()
	seal_cutscene.name = "SealCutscene"
	add_child(seal_cutscene)
	seal_cutscene.call("setup", hud, driver, van, world.transfer_shed)
	cutscene = CutsceneDirector.new()
	cutscene.name = "CutsceneDirector"
	add_child(cutscene)
	drive_camera = DriveCamera.new()
	drive_camera.name = "DriveCamera"
	add_child(drive_camera)
	drive_camera.call("setup", van, van.get_node("VanPresentation").get("chase_camera"))
	run.play_cutscene = func(shots: Array) -> void:
		_lines_token += 1
		hud.clear_subtitle()
		cutscene.call("play", shots, hud, driver, _play_camera())
	run.cutscene_playing = func() -> bool: return bool(cutscene.get("playing"))
	run.play_moment = play_moment
	run.moment_playing = func() -> bool: return _moment_on
	cargo.play_moment = play_moment
	route.play_moment = play_moment
	route.cutscene_playing = func() -> bool: return bool(cutscene.get("playing"))
	run.cover_after_cutscene = func() -> void:
		cutscene.connect("finished", func(_skipped: bool) -> void: hud.cover(),
			CONNECT_ONE_SHOT)
	cargo.play_cutscene = func(shots: Array) -> void:
		_lines_token += 1
		hud.clear_subtitle()
		cutscene.call("play", shots, hud, driver, _play_camera())
	cargo.cutscene_playing = func() -> bool: return bool(cutscene.get("playing"))
	cargo.stand_ethan.connect(_stand_ethan)
	cutscene.connect("finished", _opening_done)
	route.configure(van)
	_pick_mission()
	_warn_about_progress()
	hud.load_settings()
	_navigation().follow(world.road, Mission.TARGETS[Mission.TARGETS.size() - 1],
		Mission.START.origin)
	hud.van_guide.road = world.road_points
	hud.mission_map.set_world(world.map_roads(), world.map_blocks())
	hud.van_guide.office = world.office_transform
	hud.resume_requested.connect(_begin)
	hud.pause_requested.connect(_toggle_pause)
	hud.restart_requested.connect(_new_drive)
	hud.recovery_requested.connect(_recover)
	var menu: Node = hud.menu
	menu.continue_chosen.connect(func() -> void: _through_black(_begin))
	menu.new_game_chosen.connect(_new_game_from_title)
	menu.resume_chosen.connect(_resume)
	menu.recover_chosen.connect(_recover)
	menu.main_menu_chosen.connect(func() -> void: _through_black(_back_to_title))
	title_camera = Camera3D.new()
	title_camera.name = "TitleCamera"
	title_camera.cull_mask = 0xFFFFF & ~Presentation.MIRROR_LAYER
	add_child(title_camera)
	_show_title()


func _show_title() -> void:
	_on_title = true
	get_tree().paused = true
	world.lamp_rain.visible = false
	van.input_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	driver.set_active(false)
	van.recover(_mission.START)
	van.engine_on = true
	van.headlights_on = true
	van.high_beams = false
	van.get_node("VanPresentation").settle()
	title_camera.fov = _mission.TITLE_FOV
	title_camera.look_at_from_position(_mission.START * _mission.TITLE_EYE,
		_mission.START * _mission.TITLE_LOOK, Vector3.UP)
	title_camera.make_current()
	_audio.title_ambience(true)
	hud.show_title(_continue_place(), _saved_when())


func _leave_title() -> void:
	if not _on_title:
		return
	_on_title = false
	world.lamp_rain.visible = true
	_audio.title_ambience(false)
	van.get_camera().make_current()


func _through_black(action: Callable) -> void:
	if _changing:
		return
	_changing = true
	await hud.fade(1.0, TITLE_FADE_OUT).finished
	action.call()
	hud.reveal(TITLE_FADE_IN)
	_changing = false


func _new_game_from_title() -> void:
	_through_black(_new_drive if _has_progress() else _begin)


func _back_to_title() -> void:
	_reset_session()
	route.reload()
	_pick_mission()
	_show_title()


func _pick_mission() -> void:
	_mission = route
	cargo.active = false
	run.active = false
	if route.handed_on != null:
		var later: String = route.handed_on.get_value("save", "mission", "")
		_mission = run if later == LastRun.MISSION else cargo
		_mission.active = true
		_mission.configure(van, route.handed_on)
	hud.set_mission(_mission_name())


func _has_progress() -> bool:
	return _mission != route or route.stage > 0 or route.fleeing


func _reset_session() -> void:
	if cutscene != null and cutscene.is_connected("finished", _after_replay):
		cutscene.disconnect("finished", _after_replay)
	route.phone_call.stop()
	van.holding_line = false
	_moment_on = false
	_ending_token += 1
	_ending = false
	_ended = false
	_begun = false
	_boarding_token += 1
	_boarding = false
	driver.grip(Vector3.ZERO, Vector3.ZERO, 0.0)
	van.driver_door = 0.0
	_close_run_sheet()
	_awaiting_van = false
	_signed = false
	_call_done = false
	_odometer = 0.0
	_stuck_for = 0.0
	hud.set_cinematic(false)
	if cutscene != null:
		cutscene.call("stop")
	var staging := get_node_or_null("CrossingCleanup")
	if staging != null:
		staging.queue_free()
	_lines_token += 1
	hud.clear_subtitle()
	hud.clear_text_message()
	hud.van_guide.hide_guide()
	_audio.restore()
	van.get_node("VanPresentation").look_target_node = null


func _begin() -> void:
	if _ended:
		_new_drive()
		return
	if not _begun:
		_begun = true
		_leave_title()
		van.recover(_mission.recovery_pose)
		if _mission.has_method("restore_place"):
			_mission.call("restore_place")
		van.foot_on_brake = _mission.fleeing
		if _has_progress():
			_continue_in_van()
			if _mission == cargo and cargo.opening_pending:
				_play_cargo_opening.call_deferred()
			elif _mission == run and run.opening_pending:
				_play_freight_opening.call_deferred()
		else:
			_begin_on_foot()
			_play_opening.call_deferred()
	_resume()


## Mission 1's opening cutscene, on a fresh start of Night Freight (#357): only rain under it,
## the music coming in once play is given back.
func _play_opening() -> void:
	if _mission != route or _has_progress() or cutscene == null:
		return
	_audio.silence_music()
	cutscene.call("play", Opening.shots(world, van, driver), hud, driver, driver.get_camera())


func _opening_done(_skipped: bool) -> void:
	if _mission == run and run.opening_pending:
		run.opening_played()
		return
	if _mission == cargo and cargo.opening_pending:
		cargo.opening_played()
		hud.show_text_message(WrongCargo.DISPATCHER, WrongCargo.DISPATCH)
		return
	if _mission == route and not van.occupied:
		_audio.play_music()


## The mission's name as the player meets it (C71: Last Run's code plays as Dead Freight first).
func _mission_name() -> String:
	return String(_mission.call("mission_name")) if _mission.has_method("mission_name") \
		else String(_mission.NAME)


## Mission 3's opening (C71: Dead Freight), once, when its start is continued from Mission 2's end.
func _play_freight_opening() -> void:
	if cutscene == null or bool(cutscene.get("playing")):
		return
	cutscene.call("play", FreightOpening.shots(van), hud, driver, van.get_camera())


## Mission 2's opening (step 8), once, when its start is continued from Mission 1's end.
func _play_cargo_opening() -> void:
	if cutscene == null or bool(cutscene.get("playing")):
		return
	cutscene.call("play", CargoOpening.shots(van), hud, driver, van.get_camera())


func _continue_in_van() -> void:
	_awaiting_van = false
	_signed = true
	_enter_van()
	van.start_engine()
	if _mission.fleeing:
		_audio.silence_music()


func _resume() -> void:
	_leave_title()
	_set_paused(false)


## A new drive: from the title a new game, with its opening; in play (the pause menu, or after
## the ending) a restart, straight back to the office as a game's restart skips its intro.
func _new_drive() -> void:
	var new_game := _on_title
	if new_game:
		_lessons.reset()
	_begun = true
	_leave_title()
	_ending_token += 1
	_ending = false
	_ended = false
	hud.set_cinematic(false)
	_audio.restore()
	_restart()
	_audio.play_music()
	_begin_on_foot()
	if new_game:
		_play_opening()


func _struck(speed: float) -> void:
	_audio.silence_music()
	_audio.body_impact()
	var presentation := van.get_node("VanPresentation")
	var strength := clampf(speed / IMPACT_SPEED, 0.3, 1.0)
	presentation.jolt(strength)
	presentation.watch_head(route.pedestrian.head_body(), strength)
	presentation.look_target_node = route.pedestrian.hips_body()
	if van.view == "third":
		(van.get_cockpit_camera() as Camera3D).make_current()
		_hit_cut_left = HIT_CUT


## As the van comes to rest after the hit: first the bus shelter camera's footage of it (the
## author's "a cctv camera shot ... giving a hint to user someone recorded it", Plan E part 6),
## then Ethan's shock. Neither plays again on continuing from the hit's checkpoint (no tape kept).
func _shock() -> void:
	var footage: Dictionary = route.call("replay_shot")
	if footage.is_empty():
		_play_shock()
		return
	cutscene.connect("finished", _after_replay, CONNECT_ONE_SHOT)
	cutscene.call("play", [footage], hud, driver, van.get_camera())


## The footage over, played or skipped: the van and the man as they are, the tape let go, then the
## shock at once.
func _after_replay(_skipped: bool) -> void:
	route.replay.clear()
	_play_shock()


## Ethan's shock after the hit (C67, Assignment 7's fourth clip): a shot from outside the van's
## front-left, at the windshield's height, looking in through the crack at him in the driver's seat
## (Shock, his hands closing on the wheel), for SHOCK_SECONDS inside the hold; then the cab's view.
func _play_shock() -> void:
	var eye := _cab_eye()
	var rim := _wheel_rim(van.get_node("VanPresentation").get("_wheel") as MeshInstance3D, eye)
	driver.call("play_seated", van, eye, rim)
	var at := eye + Vector3.DOWN * SHOCK_LOOK_DROP
	var shots := [{"name": "shock", "seconds": SHOCK_SECONDS, "fov": Vector2(37.0, 33.0),
		"from": _shock_view(van.to_global(SHOCK_FROM), at),
		"to": _shock_view(van.to_global(SHOCK_TO), at),
		"lights": [{"colour": Color(0.62, 0.74, 1.0), "energy": 1.6, "range": 1.4,
			"at": van.to_global(SHOCK_GLOW)}]}]
	cutscene.call("play", shots, hud, driver, van.get_camera())
	await cutscene.finished
	driver.call("end_seated")


## Where his hands hold the steering wheel (left, right), at ten to two: the wheel's middle, its
## disc's facing (its mesh's thinnest axis, toward his eye) and its radius from its mesh; each a
## point on the rim's tube, where his palm closes (driver.gd puts his wrist behind it).
## The cab's eye, where a driver's eyes are in the seat (the cockpit camera's place), in the world.
func _cab_eye() -> Vector3:
	return van.to_global(van.get_node("VanPresentation").get("EYE") as Vector3)


func _wheel_rim(wheel: MeshInstance3D, eye: Vector3) -> Array[Vector3]:
	var box := wheel.get_aabb()
	var centre := wheel.global_transform * box.get_center()
	var sizes := PackedFloat32Array([box.size.x, box.size.y, box.size.z])
	var thin := 0
	var wide := 0
	for axis in range(3):
		if sizes[axis] < sizes[thin]:
			thin = axis
		if sizes[axis] > sizes[wide]:
			wide = axis
	var unit := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	var facing: Vector3 = (wheel.global_basis.orthonormalized() * (unit[thin] as Vector3)).normalized()
	if facing.dot(eye - centre) < 0.0:
		facing = -facing
	var radius: float = 0.5 * sizes[wide] * wheel.global_basis.get_scale()[wide] * SHOCK_RIM_SHARE
	var across := van.global_basis.x.normalized()
	across = (across - facing * across.dot(facing)).normalized()
	var up := facing.cross(across).normalized()
	if up.y < 0.0:
		up = -up
	var rim: Array[Vector3] = []
	for side: float in [-1.0, 1.0]:
		rim.append(centre + (up * 0.5 + across * 0.866 * side) * radius)
	return rim


## Meanwhile at the crossing (spec §6.1, §7.3; C72): staged by the man on the road and played up
## from the black; played through or skipped, the man is gone and the staging freed, and the
## shelter's camera records again for the days after.
func _play_cleanup() -> void:
	var token := _ending_token
	var cleanup := CrossingCleanup.new()
	cleanup.name = "CrossingCleanup"
	add_child(cleanup)
	cleanup.call("stage", world.get("road"), world.get("crossing"), route.get("pedestrian"), van)
	cleanup.connect("spoke", func(speaker: String, words: String) -> void:
		hud.show_subtitle(speaker, words))
	cleanup.connect("quiet", hud.clear_subtitle)
	_audio.restore()
	cutscene.call("play", cleanup.call("shots"), hud, driver, van.get_camera())
	cleanup.call("follow")
	hud.fade(0.0, 0.6)
	await cutscene.finished
	if is_instance_valid(cleanup):
		cleanup.queue_free()
	(world.get("crossing") as Node).call("camera_light", true)
	if token != _ending_token:
		return
	hud.cover()
	hud.clear_subtitle()
	var lying := route.get("pedestrian") as Node3D
	if is_instance_valid(lying):
		lying.visible = false


## Held in bay 2 after the hit: the van in the rain; then close on Ethan at the wheel through the
## cracked glass, his panic attack (driver.gd's panic(), asked as the shot plays) under a hard key,
## as he doesn't get out; then the depot yard from above, the van small in the rain, before the
## crossing.
func _bay_two_shots() -> Array:
	var middle := van.to_global(Vector3(0.0, 1.4, 0.0))
	return [{"name": "bay_two", "seconds": BAY_SECONDS.x, "fov": Vector2(40.0, 38.0),
			"exposure": 1.3, "gamma": 0.8, "from": _shock_view(van.to_global(BAY_WIDE_FROM), middle),
			"to": _shock_view(van.to_global(BAY_WIDE_TO), middle)},
		{"name": "frozen", "seconds": BAY_SECONDS.y + PANIC_FADE, "out": PANIC_FADE,
			"fov": PANIC_LENS,
			"from": _shock_view(van.to_global(PANIC_FROM), van.to_global(PANIC_LOOK)),
			"to": _shock_view(van.to_global(PANIC_TO), van.to_global(PANIC_FACE)),
			"tick": func(_time: float) -> void: driver.call("panic"),
			"lights": [{"colour": PANIC_KEY_COLOUR, "energy": PANIC_KEY_ENERGY,
				"range": PANIC_KEY_RANGE, "at": van.to_global(PANIC_KEY)},
				{"colour": Color(0.62, 0.74, 1.0), "energy": PANIC_GLOW_ENERGY, "range": 1.4,
				"at": van.to_global(SHOCK_GLOW)}]},
		{"name": "yard", "seconds": YARD_SECONDS, "out": YARD_FADE, "fov": YARD_LENS,
			"exposure": 1.3, "gamma": 0.8,
			"from": _shock_view(van.to_global(YARD_FROM), middle),
			"to": _shock_view(van.to_global(YARD_TO), middle)}]


func _shock_view(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)


func _call_ringing(caller: String) -> void:
	_audio.ring()
	_navigation().ring(caller, route.phone_call.answers_itself())


func _call_connected() -> void:
	_audio.answer()
	_navigation().talk()


func _call_missed(caller: String) -> void:
	_audio.stop_ringing()
	_navigation().miss(caller)


func _call_ended() -> void:
	_call_done = true
	_audio.hang_up()
	hud.clear_subtitle()
	_navigation().end_call()
	if _mission == run:
		run.call("call_ended")


func _navigation() -> Control:
	return van.get_node("VanPresentation").navigation


func _drive_completed() -> void:
	hud.cue("mission_complete")
	_ending_token += 1
	var token := _ending_token
	_ending = true
	van.held = true
	van.get_node("VanPresentation").look_target_node = null
	hud.set_cinematic(true)
	van.switch_off()
	_audio.silence_music()
	_audio.cool_down()
	if route.fleeing:
		_audio.breathe()
	var after_the_hit: bool = _mission == route and route.fleeing
	if after_the_hit:
		cutscene.call("play", _bay_two_shots(), hud, driver, van.get_camera())
		await cutscene.finished
		if token != _ending_token:
			return
		hud.cover()
		driver.call("end_seated")
	else:
		await get_tree().create_timer(ENDING_HOLD, false).timeout
		if token != _ending_token:
			return
		await hud.fade(1.0, ENDING_FADE).finished
	if token != _ending_token:
		return
	var black := CLEANUP_BLACK if after_the_hit else ENDING_BLACK
	_audio.fade_out(black)
	await get_tree().create_timer(black, false).timeout
	await get_tree().physics_frame
	if token != _ending_token:
		return
	if after_the_hit:
		await _play_cleanup()
		await get_tree().physics_frame
		if token != _ending_token:
			return
	_back_to_title()
	hud.reveal(TITLE_FADE_IN)


func _begin_on_foot() -> void:
	_cancel_boarding()
	_close_run_sheet()
	van.switch_off()
	van.occupied = false
	_awaiting_van = true
	_signed = false
	_call_done = false
	_odometer = 0.0
	_stuck_for = 0.0
	hud.set_objective("SIGN THE RUN SHEET", "Take the run sheet from the clipboard by the office door.")
	driver.global_position = _on_ground(world.run_sheet_spot)
	driver.velocity = Vector3.ZERO
	driver.set_active(true)
	var facing: Vector3 = world.run_sheet_at - world.run_sheet_spot
	facing = Vector3(facing.x, 0.0, facing.z).normalized()
	driver.face(facing)
	driver.look_toward(facing)


func _sign_run_sheet() -> void:
	_sheet_token += 1
	var token := _sheet_token
	_document_at = world.run_sheet_spot
	hud.show_document(Mission.RUN_SHEET)
	await get_tree().create_timer(SIGN_DELAY, false).timeout
	if token != _sheet_token:
		return
	hud.sign_document(Mission.RUN_SHEET_SIGNATURE)
	_signed = true
	hud.set_objective("GET IN THE VAN", "Walk to the driver's door, on the left, and press E.")
	await get_tree().create_timer(SHEET_HOLD, false).timeout
	if token == _sheet_token:
		_close_run_sheet()


## Mission 2's seal check (step 2e-3): the bolt's, the cap's and the run sheet's numbers side by
## side on a sheet, put away with E or after a while, as the run sheet is.
## The seal check and the seal log (C72): shown, then signed "E. Cole" as the run sheet is, in front
## of the dock hand.
func _show_seal_log(words: String) -> void:
	_sheet_token += 1
	var token := _sheet_token
	_document_at = driver.global_position
	hud.show_document(words)
	await get_tree().create_timer(SIGN_DELAY, false).timeout
	if token != _sheet_token:
		return
	hud.sign_document(Mission.RUN_SHEET_SIGNATURE)
	await get_tree().create_timer(SHEET_HOLD, false).timeout
	if token == _sheet_token:
		_close_run_sheet()


## Lines as subtitles one after another, each held as a phone call's line is (phone_call.gd),
## until they end or `token` is overtaken (the scene skipped or over).
func _play_lines(lines: Array, token: int) -> void:
	for line: Array in lines:
		if token != _lines_token:
			return
		var words := String(line[1])
		hud.show_subtitle(String(line[0]), words)
		await get_tree().create_timer(PhoneCall.LINE_BASE + PhoneCall.LINE_PER_LETTER
			* words.length(), false).timeout
	if token == _lines_token:
		hud.clear_subtitle()


## The father's lines over the seal's scene (C72): begun as it begins, cleared as it ends or is
## skipped.
func _follow_seal_scene() -> void:
	var sealing := seal_cutscene != null and bool(seal_cutscene.get("playing"))
	if sealing == _sealing_seen:
		return
	_sealing_seen = sealing
	_lines_token += 1
	hud.clear_subtitle()
	if sealing and _mission == cargo:
		_play_lines(cargo.call("father_lines"), _lines_token)


func _show_seal_check(words: String) -> void:
	_sheet_token += 1
	var token := _sheet_token
	_document_at = driver.global_position
	hud.show_document(words)
	await get_tree().create_timer(SHEET_HOLD, false).timeout
	if token == _sheet_token and not _memo_playing():
		_close_run_sheet()


## Maya's memo playing over her phone (Last Run): its page stays until the rest of her phone
## replaces it, and E skips it.
func _memo_playing() -> bool:
	return _mission == run and String(run.get("story")) == "memo"


func _needs_sheet() -> bool:
	return _awaiting_van and not _signed


func _close_run_sheet() -> void:
	_sheet_token += 1
	hud.hide_document()


func _route_objective(title: String, detail: String) -> void:
	_route_title = title
	_route_detail = detail
	if not _awaiting_van:
		hud.set_objective(title, detail)


func _warn_about_progress() -> void:
	var words := ""
	if route.progress_read == SaveFile.Read.CORRUPT:
		words = "Saved progress could not be read, so a new drive has started. The old file was " \
			+ "kept."
	elif route.progress_read == SaveFile.Read.NEWER:
		words = "This save is from a newer version of the game. It was not loaded or changed, " \
			+ "and progress will not be saved this session."
	hud.warn("progress", words)


func _checkpoint_save_failed(_error: int) -> void:
	hud.notify("Checkpoint could not be saved. Recovery is available for this session.")


func _toggle_pause() -> void:
	if _ended or _on_title or _changing:
		return
	_lessons.learn("pause")
	_set_paused(not get_tree().paused)


func _set_paused(value: bool) -> void:
	get_tree().paused = value
	van.input_enabled = not value
	if value:
		hud.show_pause(_mission_name(), _next_checkpoint(), _last_saved())
	else:
		hud.set_menu(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED


func _continue_place() -> String:
	if not _has_progress():
		return ""
	return "%s · %s" % [_mission_name(), _last_place()]


func _last_place() -> String:
	if _mission != route:
		return _mission.place_reached()
	if route.fleeing:
		return "Where the van stopped"
	if route.stage == 0:
		return "The lumber yard"
	return _sentence(Mission.DIRECTIONS[route.stage - 1])


func _last_saved() -> String:
	var path: String = route.checkpoint_path
	if path.is_empty() or not FileAccess.file_exists(path):
		return "Nothing saved yet"
	return _last_place()


func _next_checkpoint() -> String:
	if _mission != route:
		return _mission.place_next()
	return _sentence(Mission.DIRECTIONS[mini(route.stage, Mission.DIRECTIONS.size() - 1)])


func _saved_when() -> String:
	var path: String = route.checkpoint_path
	if path.is_empty() or not FileAccess.file_exists(path):
		return ""
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var saved := int(FileAccess.get_modified_time(path)) + bias
	var now := int(Time.get_unix_time_from_system()) + bias
	var when := Time.get_datetime_dict_from_unix_time(saved)
	var clock := "%02d:%02d" % [when.hour, when.minute]
	var days_ago := floori(float(now) / DAY) - floori(float(saved) / DAY)
	if days_ago == 0:
		return "Saved today, " + clock
	if days_ago == 1:
		return "Saved yesterday, " + clock
	return "Saved %d %s, %s" % [when.day, MONTHS[int(when.month) - 1], clock]


func _sentence(words: String) -> String:
	var lower := words.to_lower()
	return lower.left(1).to_upper() + lower.substr(1)


func _restart() -> void:
	_cancel_boarding()
	var presentation := van.get_node("VanPresentation")
	presentation.clear_crack()
	van.get_node("VanPresentation").call("clear_holes")
	presentation.look_target_node = null
	_lines_token += 1
	hud.clear_subtitle()
	_enter_van()
	van.start_engine()
	route.restart()
	_pick_mission()
	_set_paused(false)


func _recover() -> void:
	if _ending or _ended or bool(cutscene.get("playing")):
		return
	_cancel_boarding()
	_lines_token += 1
	hud.clear_subtitle()
	var room: Vector3 = cargo.call("retry_on_foot") if _mission == cargo else Vector3.INF
	if room != Vector3.INF:
		cargo.recover()
		_stand_ethan(room, cargo.KEY_BOARD)
		_set_paused(false)
		hud.notify("Back in the drivers' room. Your keys are still on the board.")
		return
	_enter_van()
	van.start_engine()
	_mission.recover()
	_set_paused(false)
	hud.notify("Van recovered to the last safe checkpoint")


## Caught in the escape (Mission 2's step 6): the screen fades and all is as at its start, Ethan
## in the van at door 3, the guards where they came from, the warning unsent.
func _caught_escaping() -> void:
	hud.cue("caught_sting")
	await hud.fade(1.0, CAUGHT_FADE).finished
	_cancel_boarding()
	hud.clear_text_message()
	var room: Vector3 = cargo.call("retry_on_foot")
	if room != Vector3.INF:
		cargo.recover()
		_stand_ethan(room, cargo.KEY_BOARD)
		hud.fade(0.0, CAUGHT_FADE * 1.5)
		hud.notify("Caught. Try again: the keys are still on the board.")
		return
	_enter_van()
	van.start_engine()
	cargo.recover()
	hud.fade(0.0, CAUGHT_FADE * 1.5)
	hud.notify("Caught. The guards walked you back to the van.")


## Shot down in Mission 2's chase (spec §9.2: at 0 he retries from the checkpoint): a fade, the
## van at the gate again with two SUVs behind it. The words are a draft (C03).
func _down_in_chase() -> void:
	hud.cue("caught_sting")
	await hud.fade(1.0, CAUGHT_FADE).finished
	_cancel_boarding()
	_enter_van()
	van.start_engine()
	cargo.call("retry_chase")
	hud.fade(0.0, CAUGHT_FADE * 1.5)
	hud.notify("They shot you up. Again from the gate.")


## Ethan out of the van for a scene (Mission 3's step 4): standing at `at`, facing `toward`.
func _stand_ethan(at: Vector3, toward: Vector3) -> void:
	_cancel_boarding()
	van.occupied = false
	driver.set_active(true)
	driver.global_position = _on_ground(at)
	driver.velocity = Vector3.ZERO
	var facing := toward - at
	facing.y = 0.0
	driver.face(facing.normalized())


## A moment inside play (spec §7.4, rework Plan E part 1): one short shot through the director; at
## the wheel the van holds its line for it, and control is back the moment it ends (played or
## skipped); never over another scene, the ending, or a session's reset. Over a page he is reading
## (the decoy's second boot), or while he gets in or out of the van, it waits until that is done,
## MOMENT_WAIT at most, so the E that closes the page doesn't skip it and play's camera is his.
func play_moment(shot: Dictionary) -> void:
	var token := _ending_token
	var waited := 0.0
	while (hud.document_visible() or _boarding) and waited < MOMENT_WAIT:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if token != _ending_token or hud.document_visible() or _boarding:
		return
	if cutscene == null or bool(cutscene.get("playing")) or _ending or _ended:
		return
	van.holding_line = van.occupied
	_moment_on = true
	if not cutscene.is_connected("finished", _moment_over):
		cutscene.connect("finished", _moment_over, CONNECT_ONE_SHOT)
	cutscene.call("play", [shot], hud, driver, _play_camera())


func _moment_over(_skipped: bool) -> void:
	van.holding_line = false
	_moment_on = false


## A moment cut short where Ethan is put somewhere else (a retry, a scene), so play's camera and
## the van's line come back before he is moved.
func _end_moment() -> void:
	if _moment_on and bool(cutscene.get("playing")):
		cutscene.call("skip")
	_moment_on = false
	van.holding_line = false


## Back in the van after a scene.
func _seat_ethan() -> void:
	_enter_van()
	if hud.covered():
		hud.reveal(1.2)


## The race lost (Mission 4's step 5: seen, the convoy through, or the train), or caught at the
## roadblock (step 7): back where it begins again (the mission's), `words` the mission's, drafts.
func _intercept_failed(words: String) -> void:
	hud.cue("caught_sting")
	await hud.fade(1.0, CAUGHT_FADE).finished
	_cancel_boarding()
	_enter_van()
	run.call("retry_intercept")
	hud.fade(0.0, CAUGHT_FADE * 1.5)
	hud.notify(words)


## Down in the hangar's encounter, or the van heard on the airfield (Mission 3's step 6): the
## screen fades, Ethan on foot just inside the service gate, the van outside, every man at his post.
func _lost_in_hangar(heard: bool) -> void:
	hud.cue("caught_sting")
	await hud.fade(1.0, CAUGHT_FADE).finished
	_cancel_boarding()
	run.call("retry_hangar")
	hud.fade(0.0, CAUGHT_FADE * 1.5)
	hud.notify("They heard the van. Leave it outside the gate." if heard
		else "You went down. Back at the gate.")


## Too slow in the standoff (spec §6.4, task 12): Adrian fired first; the screen fades and the
## standoff begins again, the gate scene not played twice.
func _lost_standoff() -> void:
	hud.cue("caught_sting")
	await hud.fade(1.0, CAUGHT_FADE).finished
	run.call("retry_standoff")
	hud.fade(0.0, CAUGHT_FADE * 1.5)
	hud.notify("He fired first. Fire the moment he draws.")


## The camera play returns to after a mission's cutscene: Ethan's own on foot, else the van's.
func _play_camera() -> Camera3D:
	return driver.get_camera() if bool(driver.get("active")) else van.get_camera()


## The game's ending begins (Mission 3's step 8): play stops; the cutscenes and the epilogue run.
func _ending_begins() -> void:
	_ending = true
	van.held = true


## The game's end, after the title (Mission 3's step 8): the title screen, as after Mission 1's
## quiet ending; the save left at Last Run's last checkpoint.
func _game_finished() -> void:
	hud.fade(1.0, 0.01)
	_back_to_title()
	hud.reveal(TITLE_FADE_IN)


## Whether Ethan stands armed on the airfield (Mission 3's step 6): R reloads there.
func _armed_on_foot() -> bool:
	var fight := _fight()
	return fight != null and bool(fight.call("armed_on_foot"))


## The fight Ethan is in: in Last Run the wharf's while it runs, else the hangar's; in Mission 2
## Vale's crew's in the warehouse.
func _fight() -> Node:
	if _mission == cargo:
		return cargo.call("fight") as Node
	return run.call("fight") as Node if _mission == run else null


## His pistol's rounds, his health and the crosshair while he is armed on foot.
func _show_combat() -> void:
	if not _armed_on_foot():
		hud.hide_combat()
		return
	var gun: Node = _fight().get("handgun")
	hud.show_combat(int(gun.get("magazine")), int(gun.get("reserve")), float(_fight().get(
		"health")), bool(driver.get("aiming")), bool(gun.get("reloading")))


## Caught in the ambush (Mission 3's step 3): the screen fades, the van is back in berth 2 and the
## escape begins again, the cutscene not played twice.
func _caught_in_ambush() -> void:
	hud.cue("caught_sting")
	await hud.fade(1.0, CAUGHT_FADE).finished
	_cancel_boarding()
	_enter_van()
	van.start_engine()
	run.call("retry_ambush")
	hud.fade(0.0, CAUGHT_FADE * 1.5)
	hud.notify("They got you. Out of the van, and into the dark.")


func _toggle_vsync() -> void:
	var off := DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if off
		else DisplayServer.VSYNC_DISABLED)
	hud.notify("Vsync on" if off else "Vsync off (F9, for the FPS check)")


## The player's view, first or third person, on foot and in the van at once (C75): the van and Ethan
## each give the camera of it, and the one in play is made current.
func set_view(mode: String) -> void:
	view_mode = mode
	van.view = mode
	driver.call("set_view", mode)
	if van.occupied:
		(van.get_camera() as Camera3D).make_current()


## B: a tap switches the view; held at the wheel, the drive camera shows (_follow_drive_shot).
func _switch_view_key(pressed: bool) -> void:
	if pressed:
		_view_held = 0.0
		return
	var held := _view_held
	_view_held = -1.0
	if held < 0.0 or held >= VIEW_TAP or not _can_switch_view():
		return
	_lessons.learn("view")
	set_view("first" if view_mode == "third" else "third")


func _can_switch_view() -> bool:
	return not _on_title and not get_tree().paused and not _boarding and not _ending \
		and not _ended and not (cutscene != null and bool(cutscene.get("playing")))


## B held past VIEW_TAP at the wheel (spec §9.1, Plan E part 5): the drive camera shows, taking
## over from play's own view only. Let go, or let anything else take the camera (a scene, a moment,
## the hit's cut, getting out, the title), and play's own view is back; a hold that can't show it,
## or that something else ended, is spent until B is pressed again. Not while Mission 1's man is
## out: the glare and his stepping out too late stay in the player's own view.
func _follow_drive_shot() -> void:
	var held := _view_held >= VIEW_TAP and Input.is_action_pressed("switch_view")
	if _drive_shot:
		if held and _can_drive_shot() and drive_camera.current \
				and not String(drive_camera.get("angle")).is_empty():
			return
		_end_drive_shot()
	elif held:
		var own := get_viewport().get_camera_3d()
		if _can_drive_shot() and (own == van.get_camera()
				or own == van.get_node("VanPresentation").get("rear_camera")):
			_drive_shot = bool(drive_camera.call("begin"))
		if not _drive_shot:
			_view_held = -1.0


func _can_drive_shot() -> bool:
	return van.occupied and _can_switch_view() and not (_mission == route
		and is_instance_valid(route.pedestrian) and not bool(route.pedestrian.get("hit")))


func _end_drive_shot() -> void:
	_drive_shot = false
	_view_held = -1.0
	var showing := drive_camera.current
	drive_camera.call("end")
	if showing:
		_play_camera().make_current()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or _ending or _ended:
		return
	if seal_cutscene != null and bool(seal_cutscene.get("playing")):
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			seal_cutscene.call("skip")
			get_viewport().set_input_as_handled()
		return
	if event.is_action("switch_view"):
		_switch_view_key(event.is_pressed())
		return
	if event.is_action_pressed("recover") and not _armed_on_foot():
		_recover()
	elif event.is_action_pressed("vsync_debug"):
		_toggle_vsync()
	elif event.is_action_pressed("answer_call"):
		if _mission == run and bool(run.call("wants_call")):
			run.call("call_him")
		elif van.occupied and route.phone_call.can_answer():
			route.phone_call.answer()
	elif event.is_action_pressed("interact") and not _boarding:
		if van.occupied and _memo_playing():
			_lines_token += 1
			hud.clear_subtitle()
			run.call("skip_memo")
			return
		if van.occupied and hud.document_visible() and _mission != route:
			_close_run_sheet()
			return
		if van.occupied and _mission != route and _mission.wants_interact():
			var note: String = _mission.interact()
			if not note.is_empty():
				hud.notify(note)
			return
		if van.occupied and (route.fleeing or van.held):
			return
		if van.occupied:
			_exit_van()
		elif hud.document_visible():
			if _signed or _mission != route:
				_close_run_sheet()
		elif _needs_sheet() and driver.global_position.distance_to(world.run_sheet_spot) \
				< SHEET_RANGE:
			_sign_run_sheet()
		elif van.rear_doors_busy():
			return
		elif _foot_task() == TAKE_DOWN:
			_take_down(_takedown_target())
		elif not _foot_task().is_empty():
			var said: String = _mission.do_foot_action(driver.global_position)
			if not said.is_empty():
				hud.notify(said)
		elif driver.global_position.distance_to(van.global_position) < BOARD_RANGE:
			if _mission == cargo and bool(cargo.call("boarding_blocked", driver.global_position)):
				hud.notify("Not from in here: the fire escape, then round to door 3.")
			elif _mission == cargo and bool(cargo.call("keys_away")):
				hud.notify("Your keys are on the board in the office.")
			elif _needs_sheet():
				hud.notify("Sign the run sheet at the office first.")
			else:
				_board_van()


func _exit_van() -> void:
	if absf(van.speed) > 0.4:
		hud.notify("Stop before leaving the van")
		return
	if _clear(van.to_global(EXIT_SPOT) + Vector3.UP * 0.2):
		_step_out()
		return
	var other := van.to_global(PASSENGER_EXIT)
	if _clear(other):
		van.occupied = false
		driver.global_position = other
		driver.velocity = Vector3.ZERO
		driver.set_active(true)
		return
	hud.notify("Both doors are obstructed. Move the van before leaving.")


func _clear(at: Vector3) -> bool:
	_exit_query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.9)
	return get_world_3d().direct_space_state.intersect_shape(_exit_query, 1).is_empty()


func _step_out() -> void:
	_boarding = true
	hud.set_hint("")
	_boarding_token += 1
	var token := _boarding_token
	await hud.fade(1.0, FADE_OUT).finished
	if token != _boarding_token:
		return
	van.occupied = false
	van.driver_door = EXIT_DOOR
	driver.call("dismount")
	driver.set_active(true)
	driver.global_position = _on_ground(van.to_global(EXIT_SPOT))
	driver.velocity = Vector3.ZERO
	var shift := van.to_global(SEAT_FLOOR) - van.to_global(EXIT_SPOT)
	driver.play_clip("ExitVan", -van.global_basis.z, EXIT_FROM, Vector3(shift.x, 0.0, shift.z))
	driver.look_toward(van.global_basis.x)
	hud.fade(0.0, FADE_IN)
	while not driver.clip_finished():
		van.driver_door = _door_under_hand(driver.clip_time())
		await get_tree().process_frame
		if token != _boarding_token:
			return
	van.driver_door = 0.0
	driver.finish_clip()
	_boarding = false


func _door_under_hand(time: float) -> float:
	var pushed := clampf(van.door_opening_toward(driver.grip_point()), 0.0, EXIT_DOOR)
	if time < PUSH.x - REACH_DOOR:
		return EXIT_DOOR
	if time < PUSH.x:
		return lerpf(EXIT_DOOR, pushed, smoothstep(PUSH.x - REACH_DOOR, PUSH.x, time))
	if time > PUSH.y:
		return maxf(0.0, van.driver_door - get_process_delta_time() * EXIT_DOOR / SLAM)
	return minf(van.driver_door, pushed)


func _enter_van() -> void:
	van.occupied = true
	driver.set_active(false)
	var eye := _cab_eye()
	driver.call("ride", van, eye, _wheel_rim(van.get_node("VanPresentation").get("_wheel")
		as MeshInstance3D, eye))
	van.get_camera().make_current()
	if _awaiting_van:
		_awaiting_van = false
		hud.set_objective(_route_title, _route_detail)


func _board_van() -> void:
	_boarding = true
	hud.set_hint("")
	_boarding_token += 1
	var token := _boarding_token
	if bool(driver.call("rifle_out")):
		driver.call("stow_rifle")
		await Signal(driver, "rifle_stowed")
		if token != _boarding_token:
			return
	driver.walk_to(_path_to(_on_ground(van.to_global(BOARD_SPOT))))
	while driver.walking():
		await get_tree().physics_frame
		if token != _boarding_token:
			return
	driver.play_clip("EnterVan", van.global_basis.x)
	while driver.clip_time() < CUT:
		var time: float = driver.clip_time()
		van.driver_door = smoothstep(DOOR_GRAB, DOOR_OPENED, time)
		driver.grip(van.door_handle(), van.to_global(GRIP_ELBOW),
			smoothstep(REACH_FROM, DOOR_GRAB, time))
		await get_tree().process_frame
		if token != _boarding_token:
			return
	await hud.fade(1.0, FADE_OUT).set_pause_mode(Tween.TWEEN_PAUSE_STOP).finished
	if token != _boarding_token:
		return
	driver.grip(Vector3.ZERO, Vector3.ZERO, 0.0)
	van.driver_door = 0.0
	_boarding = false
	_enter_van()
	hud.fade(0.0, FADE_IN)
	if van.engine_on:
		return
	await get_tree().create_timer(IGNITION_DELAY).timeout
	if token == _boarding_token and van.occupied:
		van.start_engine()


func _cancel_boarding() -> void:
	_end_moment()
	_boarding_token += 1
	_boarding = false
	driver.grip(Vector3.ZERO, Vector3.ZERO, 0.0)
	van.driver_door = 0.0
	hud.fade(0.0, 0.0)


func _path_to(spot: Vector3) -> Array[Vector3]:
	var local := van.to_local(driver.global_position)
	var path: Array[Vector3] = []
	if local.x > -1.15:
		var end := -3.3 if local.z < 0.3 else 3.6
		if local.x > 0.0:
			path.append(_on_ground(van.to_global(Vector3(1.9, 0.0, end))))
		path.append(_on_ground(van.to_global(Vector3(-1.9, 0.0, end))))
	path.append(spot)
	return path


func _on_ground(point: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 3.0,
		point + Vector3.DOWN * 6.0, 3, [van.get_rid(), driver.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.position if not hit.is_empty() else point


func _process(delta: float) -> void:
	if _view_held >= 0.0:
		_view_held += delta
	_follow_drive_shot()
	_follow_seal_scene()
	if _mission == run and _mission_name() != _named:
		_named = _mission_name()
		hud.set_mission(_named)
	if _mission == cargo and cargo.call("radio_due") and not route.phone_call.active:
		cargo.call("radio_played")
		_lines_token += 1
		_play_lines(WrongCargo.RADIO_LINES, _lines_token)
	if _hit_cut_left > 0.0:
		_hit_cut_left -= delta
		if _hit_cut_left <= 0.0 and van.view == "third" and van.occupied \
				and not bool(cutscene.get("playing")):
			(van.get_camera() as Camera3D).make_current()
	hud.set_drive_readout(van.occupied and view_mode == "third" and not _on_title
		and not (cutscene != null and bool(cutscene.get("playing"))), absf(van.actual_speed) * 3.6,
		van.gear, van.health, "off" if not van.headlights_on else ("high" if van.high_beams
		else "low"))
	_show_combat()
	_show_meters()
	_guide_to_van()
	_follow_on_map(delta)
	_aim_marker()
	_mark_watchers()
	if _mission == cargo and cargo.call_due() and not route.phone_call.active:
		route.phone_call.start("MAYA", WrongCargo.MAYA_CHECK_IN)
	if route.phone_call.talking:
		_navigation().call_seconds = route.phone_call.elapsed
	_hint_time += delta
	if _hint_time < 0.2:
		return
	_hint_time = 0.0
	var ground := Vector2(van.global_position.x, van.global_position.z)
	if van.global_position.y < -5 or not world.playable(ground):
		_recover()
	if hud.document_visible() and driver.global_position.distance_to(_document_at) \
			> SHEET_WALK_AWAY + SHEET_RANGE and (_signed or _mission != route):
		_close_run_sheet()
	hud.set_hint(_hint(0.2))
	hud.set_help(_help(0.2))


## The mission map follows the player: the van while he drives, Ethan on foot (#356).
func _follow_on_map(delta: float) -> void:
	var on_foot: bool = not van.occupied and driver.active
	if on_foot:
		var camera := get_viewport().get_camera_3d()
		var view := -camera.global_basis.z if camera != null else Vector3.FORWARD
		hud.mission_map.follow(driver.global_position, atan2(view.x, view.z),
			driver.facing_yaw(), true, delta)
		return
	var forward := -van.global_basis.z
	var yaw := atan2(forward.x, forward.z)
	hud.mission_map.follow(van.global_position, yaw, yaw, false, delta)


## The objective's place (#358): its marker, its pin on the map and its distance, from the van
## or from Ethan on foot.
func _aim_marker() -> void:
	var on_foot: bool = not van.occupied and driver.active
	var from: Vector3 = driver.global_position if on_foot else van.global_position
	hud.set_target(_objective_point(on_foot), from, get_viewport().get_camera_3d(), on_foot)


## Every guard the missions have built: the escape's and the hangar's (for the debug view).
func _all_guards() -> Array:
	var all: Array = []
	var escape := cargo.get("escape") as Node if cargo != null else null
	if escape != null:
		all.append_array(escape.get("guards"))
	var encounter := run.get("encounter") as Node if run != null else null
	if encounter != null:
		all.append_array(encounter.get("guards"))
	var ambush := run.get("ambush") as Node if run != null else null
	if ambush != null and ambush.get("fight") != null:
		all.append_array((ambush.get("fight") as Node).get("guards"))
	var roadblock := run.get("roadblock") as Node if run != null else null
	if roadblock != null and roadblock.get("fight") != null:
		all.append_array((roadblock.get("fight") as Node).get("guards"))
	var crew := cargo.get("crew") as Node if cargo != null else null
	if crew != null and bool(crew.call("hunting")):
		all.append_array((crew.get("fight") as Node).get("guards"))
	return all


## Over each guard seeing Ethan in the escape, how near he is to being caught (#358); over each
## armed man about him on foot, how near the man is to shooting (Plan C part 1, task 3).
func _mark_watchers() -> void:
	var escape := cargo.get("escape") as Node if _mission == cargo else null
	var marks := []
	if escape != null:
		for guard: Node3D in escape.get("guards"):
			marks.append([guard.global_position, float(guard.get("sight")) / Escape.CATCH_AFTER])
	if driver.active and not van.occupied:
		for guard: Node3D in _guards_about():
			if guard.has_method("can_be_taken_down"):
				marks.append([guard.global_position, _suspicion_share(guard)])
	if marks.is_empty():
		hud.seen_marks.show_marks([], null)
		return
	hud.seen_marks.show_marks(marks, get_viewport().get_camera_3d())


func _objective_point(on_foot: bool) -> Vector3:
	if _boarding or _ending or _ended or hud.document_visible():
		return Vector3.INF
	if _mission != route:
		return _mission.objective_target()
	if _needs_sheet():
		return world.run_sheet_at
	if on_foot or route.fleeing or van.scripted or route.stage >= Mission.TARGETS.size():
		return Vector3.INF
	return Mission.TARGETS[route.stage] + Vector3.UP * 1.5


func _guide_to_van() -> void:
	if driver.active and not van.occupied and not _boarding and not _needs_sheet() \
			and not _ending and not _ended:
		hud.van_guide.guide(driver.get_camera(), van, driver.global_position)
	else:
		hud.van_guide.hide_guide()


## What can be done just now, as a key and its action for the prompt ("E  Get in the van"); "" for
## nothing. The van stuck under W asks for R.
func _hint(delta: float) -> String:
	if _boarding or _ending or _ended or hud.document_visible():
		return ""
	if not van.occupied:
		if _needs_sheet():
			if driver.global_position.distance_to(world.run_sheet_spot) < SHEET_RANGE:
				return "E  Sign the run sheet"
			return ""
		var task := _foot_task()
		if not task.is_empty():
			return "E  " + task
		if van.rear_doors_busy():
			return ""
		if driver.global_position.distance_to(van.global_position) < BOARD_RANGE and not (
				_mission == cargo and bool(cargo.call("boarding_blocked", driver.global_position))):
			return "E  Get in the van"
		return ""
	if _mission != route and _mission.wants_interact():
		return "E  " + _mission.interact_label()
	if route.phone_call.can_answer() and not route.phone_call.answers_itself():
		return "T  Answer the call"
	if not van.engine_on or van.scripted or van.held or route.fleeing:
		return ""
	var pushing := Input.is_action_pressed("accelerate") and absf(van.speed) < 0.5
	_stuck_for = _stuck_for + delta if pushing else 0.0
	if _stuck_for > STUCK_HINT:
		_recover_left = RECOVER_SHOWN
		_stuck_for = 0.0
	_recover_left = maxf(0.0, _recover_left - delta)
	return "R  Recover the van to the last checkpoint" if _recover_left > 0.0 else ""


## The help box's instruction just now, each once in a new game when it first matters (C83): at
## the wheel the view and the pause menu, the high beams on the dark climb after the call, the
## wipers at speed; on foot among armed men crouching, and with the pistol aiming and firing.
func _help(delta: float) -> String:
	if _boarding or _ending or _ended or hud.document_visible() or _on_title:
		return ""
	if van.occupied:
		if van.engine_on and not van.scripted and not van.held and not route.fleeing:
			_teach_driving(delta)
	elif driver.active:
		if _armed_on_foot():
			if Input.is_action_pressed("aim"):
				_lessons.learn("aim")
			_lessons.offer("aim")
		elif not _guards_about().is_empty():
			if bool(driver.get("crouched")):
				_lessons.learn("crouch")
			_lessons.offer("crouch")
	return _lessons.tick(delta)


func _foot_task() -> String:
	if not driver.active or van.occupied or van.rear_doors_busy():
		return ""
	if _takedown_target() != null:
		return TAKE_DOWN
	if _mission == route:
		return ""
	return _mission.foot_action(driver.global_position)


## The armed man Ethan can take down from where he stands (spec §9.2), if he has the strength;
## null if none.
func _takedown_target() -> Node3D:
	if bool(driver.get("_scripted")) or float(driver.get("strength")) < driver.TAKEDOWN_COST \
			or (cutscene != null and bool(cutscene.get("playing"))):
		return null
	for guard: Node3D in _guards_about():
		if guard.has_method("can_be_taken_down") \
				and bool(guard.call("can_be_taken_down", driver.global_position)):
			return guard
	return null


## The takedown: Ethan's strike (his own clip) and the man's fall (his), under a one-second close
## shot from beside them (§7.1).
## A one-shot heard at `at` in the world, freed when it ends (C85): the takedown's struggle.
func _sound_at(stream: AudioStream, at: Vector3, volume: float, label: String) -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.volume_db = volume
	player.unit_size = 5.0
	add_child(player)
	player.global_position = at
	player.finished.connect(player.queue_free)
	player.play()
	played[label] = int(played.get(label, 0)) + 1


func _take_down(guard: Node3D) -> void:
	if guard == null:
		return
	driver.call("take_down", guard)
	guard.call("taken_down")
	var middle := driver.global_position.lerp(guard.global_position, 0.5) + Vector3.UP * 1.1
	_sound_at(TAKEDOWN_STRUGGLE, middle, 0.0, "takedown_struggle")
	var across := guard.global_position - driver.global_position
	across.y = 0.0
	var side := across.normalized().cross(Vector3.UP) if across.length() > 0.01 else Vector3.RIGHT
	var eye := middle + side * 2.2 + Vector3.UP * 0.25
	var view := Transform3D(Basis.looking_at(middle - eye, Vector3.UP), eye)
	var later := Transform3D(Basis.looking_at(middle - (eye - side * 0.25), Vector3.UP),
		eye - side * 0.25)
	cutscene.call("play", [{"name": "takedown", "seconds": TAKEDOWN_SHOT,
		"fov": Vector2(42.0, 40.0), "from": view, "to": later}], hud, driver, _play_camera())


## The guards on their feet within DANGER_NEAR of Ethan, of every kind the missions have built.
func _guards_about() -> Array:
	var near: Array = []
	for guard: Node3D in _all_guards():
		if not guard.is_visible_in_tree() or String(guard.get("state")) == "down" \
				or guard.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if guard.global_position.distance_to(driver.global_position) <= DANGER_NEAR:
			near.append(guard)
	return near


## How near a guard is to acting on Ethan, 0..1: an escape guard to catching him, an armed man to
## shooting (his meter at ATTACK_AT).
func _suspicion_share(guard: Node3D) -> float:
	if guard.has_method("can_be_taken_down"):
		var meter := guard.get("meter") as Object
		return clampf(float(meter.get("value")) / float(guard.get("ATTACK_AT")), 0.0, 1.0)
	return clampf(float(guard.get("sight")) / Escape.CATCH_AFTER, 0.0, 1.0)


## Health, stealth and strength on foot while guards are about (spec §9.3), never in the van:
## stealth is how close the guard nearest to acting, among those who see him, is to it (full:
## they open fire).
func _show_meters() -> void:
	if _mission == cargo and bool(cargo.call("chasing")) and not _ending:
		hud.show_meters(float(cargo.get("chase_health")), -1.0, -1.0)
		return
	var guards := _guards_about() if driver.active and not van.occupied and not _ending else []
	if guards.is_empty():
		hud.hide_meters()
		driver.set("watched", false)
		return
	var most := 0.0
	for guard: Node3D in guards:
		if bool((guard.get("board") as Dictionary).get("seen", false)):
			most = maxf(most, _suspicion_share(guard))
	driver.set("watched", most > 0.0)
	var health := 100.0
	var fight := _fight()
	if fight != null and bool(fight.get("running")):
		health = float(fight.get("health"))
	hud.show_meters(health, 100.0 * most, float(driver.get("strength")))


func _teach_driving(delta: float) -> void:
	_odometer += absf(van.speed) * delta
	if _odometer > VIEW_LESSON:
		_lessons.offer("view")
	if _lessons.done("view"):
		_lessons.offer("pause")
	if van.high_beams:
		_lessons.learn("high_beams")
	if _call_done and van.headlights_on:
		_lessons.offer("high_beams")
	if absf(van.speed) > FAST:
		if _lessons.showing() == "wipers" and van.wiper_setting != 1:
			_lessons.learn("wipers")
		_lessons.offer("wipers")