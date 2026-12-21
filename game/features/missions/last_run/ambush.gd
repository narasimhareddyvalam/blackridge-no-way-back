extends Node
## Dead Freight's ambush at berth 2 (spec §6.3, tasks 6-11; rework Plan C part 1, task 4; built on
## Mission 3's step 3, docs/PHASE_BRIEF.md, #359-#360). The van stopped in berth 2, the trap closes
## in a SCENE-second cutscene: two black SUVs light up between the stacks and swing in to box the
## van, four of Adrian's men step out, a shot cracks the windshield. Then play:
##   cover: GET TO COVER, unarmed; staying in the van STAY_IN_VAN seconds, he is shot. From
##     LIGHTS_OUT_AFTER every floodlight dies, FLOOD_EVERY apart, the masts' rain with them, and in
##     the dark the men see DARK_SIGHT metres;
##   takedown: TAKE ONE DOWN: a takedown from behind (the app's, spec §9.2) gives him the man's gun,
##     the rifle he keeps from here on (the hangar encounter's, shared);
##   fight: FIGHT YOUR WAY OUT; their leader has the phone;
##   phone: the leader down, CHECK HIS PHONE (the mission shows it, `read_phone`);
##   out: GET OUT: in the van out through the gate he is away (`escaped_now`).
## Down in the fight (the men's encounter alone changes his health), or shot in the van, he is
## caught (`caught`): it begins again in the van at the berth, unarmed, the lights on, without the
## cutscene. The cutscene's beats happen at their times even if it is skipped. The men are
## Assignment 9's armed guards with their pistols (no rifle hold for them yet). Who cut the lights
## stays a mystery here (spec §6.3). Words and choices are Claude Code's drafts (C03).

signal caught
signal escaped_now

const SUV = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const Encounter = preload("hangar_encounter.gd")
const SHOT = preload("res://features/audio/last_run/pistol_shot.wav")
const GLASS = preload("res://features/audio/last_run/glass_hit.wav")
const GATE := Vector3(840.0, 0.0, 200.0)
## The gate's moment (spec §6.3 step 11): within GATE_NEAR inside it, heading within GATE_LINED_UP
## degrees of straight out; its length, seconds.
const GATE_NEAR := 8.0
const GATE_LINED_UP := 30.0
const GATE_MOMENT := 2.0
const AT_BERTH := 3.0
const STOPPED := 0.4
## Where the SUVs wait between the stacks, and the way each swings in to stop at a front corner of
## the berth, nose in, boxing the van: out of its gap into the lane first, clear of the blocks.
const SUV_A := Transform3D(Basis(Vector3.UP, PI), Vector3(906.0, 0.0, 182.0))
const SUV_B := Transform3D(Basis.IDENTITY, Vector3(906.0, 0.0, 280.0))
const ROUTE_A: Array[Vector3] = [Vector3(906.0, 0.0, 197.0), Vector3(960.0, 0.0, 205.0),
	Vector3(990.0, 0.0, 221.0)]
const ROUTE_B: Array[Vector3] = [Vector3(906.0, 0.0, 263.0), Vector3(960.0, 0.0, 262.0),
	Vector3(990.0, 0.0, 243.0)]
const SWING_SPEED := 22.0
## The men: where each steps out beside the SUVs, and the points he walks, out into the dark; the
## first is their leader, the phone on him.
const POSTS := [
	[Vector3(984.0, 0.0, 223.0), [Vector3(984.0, 0.0, 223.0), Vector3(972.0, 0.0, 232.0),
		Vector3(984.0, 0.0, 241.0)]],
	[Vector3(997.0, 0.0, 225.0), [Vector3(997.0, 0.0, 225.0), Vector3(966.0, 0.0, 226.0),
		Vector3(956.0, 0.0, 200.0)]],
	[Vector3(984.0, 0.0, 241.5), [Vector3(984.0, 0.0, 241.5), Vector3(974.0, 0.0, 254.0),
		Vector3(972.0, 0.0, 271.0)]],
	[Vector3(997.0, 0.0, 240.0), [Vector3(997.0, 0.0, 240.0), Vector3(995.0, 0.0, 275.0),
		Vector3(960.0, 0.0, 292.0)]],
]
## Behind the crane's base, out of the berth's light: where GET TO COVER points.
const COVER_AT := Vector3(982.0, 0.0, 268.5)
## The cutscene's moments, seconds from its start, and its length.
const LIGHTS_AT := 0.6
const SWING_AT := 0.8
const MEN_AT := 3.6
const SHOT_AT := 5.0
const SCENE := 6.0
## Play: the floodlights die from LIGHTS_OUT_AFTER, FLOOD_EVERY apart; how far the men see then;
## how long he may sit in the van; how near the leader's body his phone is read.
const LIGHTS_OUT_AFTER := 4.0
const FLOOD_EVERY := 0.6
const DARK_SIGHT := 10.0
const STAY_IN_VAN := 8.0
const PHONE_REACH := 1.6

var suvs: Array[Node3D] = []
## The men's encounter (built in `setup`) and their leader.
var fight: Node
var leader: Node3D
var phase := "waiting"
var caught_count := 0
var escaped := false
var phone_read := false
var vehicle: CharacterBody3D
var driver: CharacterBody3D
var berth := Vector3.ZERO
var waterfront: Node3D
var gun: Node3D
## Plays a cutscene's shots (the app's director), and says whether one is playing.
var play_cutscene: Callable
## Plays a moment inside play by its name (the mission's, each once since its load; rework Plan E).
var play_moment: Callable
var cutscene_playing: Callable
## Whether one of the moments is playing (the app's, through the mission).
var moment_playing: Callable
var _clock := 0.0
var _events := 0
var _floods_out := 0
var _in_van := 0.0
var _held := false
var _shot_player: AudioStreamPlayer3D
var _glass_player: AudioStreamPlayer3D
var _flash: OmniLight3D


func _ready() -> void:
	for at in [SUV_A, SUV_B]:
		var suv := SUV.new()
		add_child(suv)
		suv.place(at)
		suvs.append(suv)
	_shot_player = AudioStreamPlayer3D.new()
	_shot_player.stream = SHOT
	_shot_player.unit_size = 30.0
	_shot_player.max_polyphony = 4
	add_child(_shot_player)
	_glass_player = AudioStreamPlayer3D.new()
	_glass_player.stream = GLASS
	_glass_player.unit_size = 6.0
	add_child(_glass_player)
	_flash = OmniLight3D.new()
	_flash.light_color = Color(1.0, 0.8, 0.45)
	_flash.omni_range = 7.0
	_flash.light_energy = 0.0
	add_child(_flash)


## The van, Ethan, the waterfront and his gun (the hangar encounter's); the men built once.
func setup(van: CharacterBody3D, ethan: CharacterBody3D, front: Node3D, shared: Node3D) -> void:
	vehicle = van
	driver = ethan
	waterfront = front
	berth = front.get("berth")
	gun = shared
	if fight != null:
		return
	fight = Encounter.new()
	fight.name = "WharfFight"
	add_child(fight)
	fight.set("hears_van", false)
	fight.call("build_at", front, ethan, van, POSTS, shared)
	fight.connect("down_and_out", _caught)
	leader = (fight.get("guards") as Array)[0] as Node3D
	leader.name = "Leader"


## All as before the van came: the SUVs dark in their places, the men out of sight, the lights on.
func reset() -> void:
	phase = "waiting"
	escaped = false
	phone_read = false
	_clock = 0.0
	_events = 0
	_floods_out = 0
	_in_van = 0.0
	_hold(false)
	suvs[0].call("place", SUV_A)
	suvs[1].call("place", SUV_B)
	for suv in suvs:
		suv.call("set_lights", false)
	if waterfront != null:
		waterfront.call("light_all")
	if fight != null:
		fight.call("reset")
		fight.call("set_running", false)


## Back in the van at the berth after he was caught: the trap sprung, the lights on, unarmed.
func retry() -> void:
	escaped = false
	phone_read = false
	_floods_out = 0
	_in_van = 0.0
	_hold(false)
	waterfront.call("light_all")
	fight.call("reset")
	gun.set("armed", false)
	fight.call("set_running", true)
	for suv in suvs:
		suv.call("set_lights", true)
	_box_in()
	phase = "cover"
	_clock = 0.0


## Whether Ethan at `at` is by the downed leader, his phone to read.
func near_leader(at: Vector3) -> bool:
	return phase == "phone" and leader.global_position.distance_to(at) < PHONE_REACH


## The leader's phone read (the mission showed it): GET OUT.
func read_phone() -> void:
	if phase == "phone":
		phone_read = true
		phase = "out"


func _physics_process(delta: float) -> void:
	if vehicle == null:
		return
	match phase:
		"waiting":
			if bool(vehicle.get("occupied")) and absf(float(vehicle.get("speed"))) < STOPPED \
					and Vector2(vehicle.global_position.x - berth.x,
					vehicle.global_position.z - berth.z).length() < AT_BERTH:
				_spring()
		"scene":
			_clock += delta
			_scene_events(false)
			if _clock > 1.0 and not bool(cutscene_playing.call()):
				_scene_events(true)
				_begin_play()
		"cover", "takedown", "fight", "phone", "out":
			_play(delta)


func _spring() -> void:
	phase = "scene"
	_clock = 0.0
	_events = 0
	_floods_out = 0
	_hold(false)
	waterfront.call("light_all")
	fight.call("reset")
	fight.call("set_running", false)
	play_cutscene.call(_shots())


## The cutscene's beats at their times; `all`, when it has ended (played or skipped), every one
## not yet happened, at once.
func _scene_events(all: bool) -> void:
	if _events == 0 and (all or _clock >= LIGHTS_AT):
		_events = 1
		for suv in suvs:
			suv.call("set_lights", true)
	if _events == 1 and (all or _clock >= SWING_AT):
		_events = 2
		suvs[0].call("drive", ROUTE_A, SWING_SPEED)
		suvs[1].call("drive", ROUTE_B, SWING_SPEED)
	if _events == 2 and (all or _clock >= MEN_AT):
		_events = 3
		fight.call("set_running", true)
	if _events == 3 and (all or _clock >= SHOT_AT):
		_events = 4
		_shoot(leader)
		var glass := vehicle.to_global(Vector3(0.35, 1.75, -1.75))
		(vehicle.get_node("VanPresentation") as Node).call("crack_at", glass, 0.45)
		_glass_player.global_position = glass
		_glass_player.play()


func _begin_play() -> void:
	_box_in()
	phase = "cover"
	_clock = 0.0
	_in_van = 0.0


## "Every floodlight dies, one by one. The dark saves him." (spec §6.3): high and wide over the
## berth from the land's side, behind his cover, its masts going dark.
func _floods_shot() -> Dictionary:
	var centre := Vector3.ZERO
	var lamps: Array = waterfront.get("floods")
	for lamp: Node3D in lamps:
		centre += lamp.global_position
	centre /= maxf(lamps.size(), 1)
	var away := COVER_AT - centre
	away.y = 0.0
	away = away.normalized()
	var eye := centre + away * 58.0 + Vector3.UP * 36.0
	return {"name": "the_floodlights", "seconds": 3.0, "fov": Vector2(62.0, 56.0),
		"exposure": 1.35, "gamma": 0.78,
		"from": Transform3D(Basis.looking_at(centre + Vector3.DOWN * 4.0 - eye, Vector3.UP), eye),
		"to": Transform3D(Basis.looking_at(centre + Vector3.DOWN * 5.0 - eye, Vector3.UP),
			eye + Vector3.UP * 1.0)}


## Each SUV where its swing ends, nose in at a front corner of the berth.
func _box_in() -> void:
	for index in range(suvs.size()):
		var route: Array[Vector3] = ROUTE_A if index == 0 else ROUTE_B
		var ahead := route[-1] - route[-2]
		suvs[index].call("place", Transform3D(Basis.looking_at(ahead.normalized(), Vector3.UP),
			route[-1]))


func _play(delta: float) -> void:
	_clock += delta
	var count := int(waterfront.call("flood_count"))
	if _floods_out < count and _clock >= LIGHTS_OUT_AFTER + _floods_out * FLOOD_EVERY:
		waterfront.call("put_out", _floods_out)
		_floods_out += 1
		if _floods_out == 1 and play_moment.is_valid():
			play_moment.call("floodlights", _floods_shot())
		if _floods_out == count:
			for man: Node3D in fight.get("guards"):
				man.set("sight_reach", DARK_SIGHT)
	_hold(phase != "out" and moment_playing.is_valid() and bool(moment_playing.call()))
	if not _held:
		if phase != "out" and bool(vehicle.get("occupied")) and bool(fight.call("any_up")):
			_in_van += delta
			if _in_van >= STAY_IN_VAN:
				_caught()
				return
		else:
			_in_van = 0.0
	match phase:
		"cover", "takedown":
			for man: Node3D in fight.get("guards"):
				if bool(man.get("knocked_out")):
					fight.call("arm")
					phase = "fight"
					return
			if phase == "cover" and _floods_out >= count:
				phase = "takedown"
		"fight":
			if String(leader.get("state")) == "down":
				phase = "phone"
		"out":
			if play_moment.is_valid() and _out_through_gate():
				play_moment.call("wharf_gate", _gate_shot())
			if bool(vehicle.get("occupied")) and vehicle.global_position.x < GATE.x - 2.0:
				phase = "away"
				escaped = true
				fight.call("set_running", false)
				escaped_now.emit()


## Whether the van is going out through the gate (spec §6.3's moment): within GATE_NEAR of it on
## the inside, between its posts, heading out, rolling forward, and its way clear for the shot.
func _out_through_gate() -> bool:
	var at := vehicle.global_position
	return (bool(vehicle.get("occupied")) and float(vehicle.get("speed")) > 1.0 and at.x > GATE.x
		and at.x < GATE.x + GATE_NEAR
		and absf(at.z - GATE.z) < float(waterfront.get("GATE_WIDE")) / 2.0
		and vehicle.global_basis.z.x > cos(deg_to_rad(GATE_LINED_UP))
		and bool(vehicle.call("clear_ahead", GATE_MOMENT)))


## "The van smashes out through the gate" (spec §6.3 step 11): low outside the gate on its north
## side, clear of the gatehouse, looking back in as the van bursts through.
func _gate_shot() -> Dictionary:
	var eye := GATE + Vector3(-7.0, 0.6, 3.5)
	return {"name": "the_wharf_gate", "seconds": GATE_MOMENT, "fov": Vector2(46.0, 52.0),
		"exposure": 1.3, "gamma": 0.8, "from": _look(eye, GATE + Vector3(2.0, 1.4, 0.0)),
		"to": _look(eye, GATE + Vector3(-3.0, 1.2, 0.0))}


## A moment inside play (spec §7.4: on foot it plays while he is still): the men hold where they
## stand, no step and no shot, and so does his time in the van, until it ends; the floodlights die
## on, as the shot shows. Not at GET OUT: the gate's moment finds him in the van, where no man can
## hurt him, and the men go on.
func _hold(on: bool) -> void:
	if on != _held:
		_held = on
		fight.call("hold", on)


func _caught() -> void:
	if phase in ["caught", "away"]:
		return
	phase = "caught"
	caught_count += 1
	caught.emit()


func _shoot(man: Node3D) -> void:
	var muzzle := man.global_position + Vector3.UP * 1.35 - man.global_basis.z * 0.6
	_shot_player.global_position = muzzle
	_shot_player.play()
	_flash.global_position = muzzle
	_flash.light_energy = 6.0
	create_tween().tween_property(_flash, "light_energy", 0.0, 0.08)


## The trap's shots (SCENE seconds), worked out from the van in its bay: in the cab, quiet, the SUVs'
## lights flaring between the stacks; high over the quay as they swing in to box it; low at the men
## stepping out; then the cab again as the windshield cracks, up to the player's own camera. The
## shots from the cab's eye hide Ethan, who sits at the wheel drawn for every camera but the
## cockpit's (C75).
func _shots() -> Array:
	var eye := vehicle.to_global(Vector3(-0.45, 1.8, -0.72))
	var ahead := vehicle.to_global(Vector3(0.0, 1.5, -20.0))
	var high := berth + Vector3(14.0, 9.0, -16.0)
	var low: Vector3 = POSTS[2][0] + Vector3(-5.0, 0.7, -3.0)
	var men: Vector3 = POSTS[2][0] + Vector3.UP * 1.3
	return [
		{"name": "berth", "seconds": 1.6, "fov": Vector2(48.0, 46.0), "exposure": 1.3,
			"gamma": 0.8, "hide_driver": true, "from": _look(eye, ahead),
			"to": _look(eye + Vector3(0.0, 0.02, 0.0), ahead)},
		{"name": "box", "seconds": 2.0, "fov": Vector2(42.0, 38.0), "exposure": 1.2,
			"gamma": 0.85, "from": _look(high, berth + Vector3.UP), "to": _look(high
			+ Vector3(-2.0, -1.0, 2.0), berth + Vector3.UP)},
		{"name": "men", "seconds": 1.4, "fov": Vector2(32.0, 30.0), "exposure": 1.3,
			"gamma": 0.8, "lights": [{"at": men + Vector3(2.5, 1.0, -1.5),
			"colour": Color(0.55, 0.7, 1.0), "energy": 1.5, "range": 5.0}],
			"from": _look(low, men), "to": _look(low + Vector3(0.0, 0.2, 0.6), men)},
		{"name": "go", "seconds": SCENE - 5.0, "fov": Vector2(44.0, 44.0), "hide_driver": true,
			"from": _look(eye, ahead), "to": "player"},
	]


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)
