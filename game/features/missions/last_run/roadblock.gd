extends Node
## Mission 4's roadblock (spec §6.4 steps 6-8: "Block the road (the narrow stretch). Park across
## it, lights off, rain on the roof, and wait." "Blind them, then fight. As their men climb out,
## your high beams hit their eyes." "Search the cars"; §9.2; rework Plan C part 4), built as Dead
## Freight's ambush is. The convoy stopped short of the van (`convoy.stopped_short`, both cars
## still), OUT_AFTER later four of its men climb out beside their doors and walk up (Assignment 9's
## armed guards, an encounter of their own sharing Ethan's rifle):
##   waiting: the convoy coming;
##   out: BLIND THEM: the van's high beams on, a man within DAZZLE_REACH ahead of it, within
##     DAZZLE_HALF_ANGLE of its axis, facing it within DAZZLE_FACING, is dazzled: he sees
##     DAZZLED_SIGHT metres (the mission writes his `sight_reach`, as the ambush's dark does), and
##     RECOVER after the glare leaves him; lit for LOOK_AWAY on end, he looks away and sees again;
##   fight: Ethan out of the van, FIGHT;
##   search: every man down (left lying where he fell), SEARCH THE CARS: each car's boot
##     (`car_at`, `search`), once; then `stand_down`.
## Staying in the van STAY_IN_VAN with a man up who isn't dazzled, he is shot (`caught`); down in the
## fight (the encounter alone changes his health), caught. Words and choices are Claude Code's
## drafts (C03).

signal caught

const Encounter = preload("hangar_encounter.gd")
const OUT_AFTER := 1.0
const DAZZLE_REACH := 60.0
const DAZZLE_HALF_ANGLE := deg_to_rad(25.0)
const DAZZLE_FACING := deg_to_rad(75.0)
const DAZZLED_SIGHT := 1.0
const SIGHT := 25.0
const RECOVER := 3.0
const LOOK_AWAY := 10.0
const STAY_IN_VAN := 8.0
## The beams' moment (spec §6.4 step 7), seconds.
const BEAMS_MOMENT := 2.0
## Where its camera may stand behind the dazzled man's shoulder: metres back, metres aside.
const BEAMS_EYES: Array[Vector2] = [Vector2(0.75, 0.4), Vector2(0.4, 0.7)]
## A car's boot: where it is behind the car (m), and how near Ethan comes to open it.
const BOOT_BEHIND := 3.4
const BOOT_REACH := 2.2
const VAN_FRONT := 2.52
## Each man: where he steps out and the points he walks, in the lead SUV's frame where it stopped
## (-z ahead, towards the van); the second car stands STOP_GAP + its length behind it, and its men
## come up beside the first to its front corners.
const POSTS := [
	[Vector3(-1.35, 0.0, -0.6), [Vector3(-1.1, 0.0, -5.0), Vector3(-0.9, 0.0, -8.6)]],
	[Vector3(1.35, 0.0, -0.6), [Vector3(1.1, 0.0, -5.4), Vector3(0.9, 0.0, -9.0)]],
	[Vector3(-1.35, 0.0, 13.1), [Vector3(-1.5, 0.0, 6.0), Vector3(-1.5, 0.0, -2.2)]],
	[Vector3(1.35, 0.0, 13.1), [Vector3(1.5, 0.0, 6.4), Vector3(1.5, 0.0, -1.8)]],
]
## The chute's walls (x), inside which a man keeps clear of them.
const CHUTE_X := Vector2(721.9, 726.9)
const CHUTE_Z := Vector2(-103.0, -68.0)

var phase := "waiting"
var fight: Node
var men: Array = []
var caught_count := 0
var vehicle: CharacterBody3D
var driver: CharacterBody3D
var convoy: Node
var _clock := 0.0
var _in_van := 0.0
var _glare: Array[float] = []
var _blind: Array[float] = []
var _searched: Array[bool] = [false, false]
## Plays a moment inside play by its name (the mission's, each once since its load; rework Plan E),
## and says whether one is playing.
var play_moment: Callable
var moment_playing: Callable
var _held := false


## The van, Ethan, a node of the world to stand the men on (`ground`), the convoy and Ethan's rifle
## (shared); the men built once, out of sight.
func setup(van: CharacterBody3D, ethan: CharacterBody3D, ground: Node3D, cars: Node,
		gun: Node3D) -> void:
	vehicle = van
	driver = ethan
	convoy = cars
	if fight != null:
		return
	fight = Encounter.new()
	fight.name = "RoadblockFight"
	add_child(fight)
	fight.set("hears_van", false)
	var nominal := Transform3D(Basis.IDENTITY, Vector3(724.4, 0.0, -60.0))
	fight.call("build_at", ground, ethan, van, _posts(nominal), gun)
	fight.connect("down_and_out", _caught)
	men = fight.get("guards")
	for index in range(men.size()):
		(men[index] as Node3D).name = "ConvoyMan%d" % (index + 1)
		_glare.append(0.0)
		_blind.append(0.0)
	reset()


## Before the convoy comes: the men out of sight in their cars, whole; his health full.
func reset() -> void:
	phase = "waiting"
	_clock = 0.0
	_in_van = 0.0
	_searched = [false, false]
	_hold(false)
	if fight != null:
		fight.call("reset")
		fight.call("set_running", false)
	for index in range(_glare.size()):
		_glare[index] = 0.0
		_blind[index] = 0.0


func _physics_process(delta: float) -> void:
	if vehicle == null or fight == null:
		return
	match phase:
		"waiting":
			if convoy != null and bool(convoy.get("stopped_short")) \
					and not bool(convoy.get("running")):
				_clock += delta
				if _clock >= OUT_AFTER:
					_climb_out()
		"out", "fight":
			_hold(moment_playing.is_valid() and bool(moment_playing.call()))
			_dazzle(delta)
			if not _held:
				_play(delta)


## The men out beside their cars' doors, each walking up to his post towards the van and holding
## it there (armed men at a roadblock don't pace back); Ethan's rifle in his hands.
func _climb_out() -> void:
	var lead := (convoy.get("suvs") as Array)[0] as Node3D
	var posts := _posts(lead.global_transform)
	for index in range(men.size()):
		var man := men[index] as Node3D
		var at: Vector3 = posts[index][0]
		var last: Array = posts[index][1]
		var points: Array[Vector3] = [_on_ground(last[-1] as Vector3)]
		var toward := (points[0] - at)
		toward.y = 0.0
		man.call("setup", Transform3D(Basis.looking_at(toward.normalized(), Vector3.UP),
			_on_ground(at)), points)
	fight.call("arm")
	fight.call("set_running", true)
	phase = "out"
	_in_van = 0.0


func _play(delta: float) -> void:
	if not bool(fight.call("any_up")):
		phase = "search"
		return
	if phase == "out" and not bool(vehicle.get("occupied")):
		phase = "fight"
	var watched := false
	for index in range(men.size()):
		var man := men[index] as Node3D
		if String(man.get("state")) != "down" and not bool(man.get("knocked_out")) \
				and _blind[index] <= 0.0:
			watched = true
	if bool(vehicle.get("occupied")) and watched:
		_in_van += delta
		if _in_van >= STAY_IN_VAN:
			_caught()
	else:
		_in_van = 0.0


## Each man's glare from the van's high beams, and what he can see for it.
func _dazzle(delta: float) -> void:
	var high := bool(vehicle.get("headlights_on")) and bool(vehicle.get("high_beams"))
	for index in range(men.size()):
		var man := men[index] as Node3D
		var was := _blind[index] > 0.0
		if high and _in_the_glare(man):
			_glare[index] += delta
			_blind[index] = RECOVER if _glare[index] < LOOK_AWAY else 0.0
		else:
			_glare[index] = 0.0
			_blind[index] = maxf(_blind[index] - delta, 0.0)
		man.set("sight_reach", DAZZLED_SIGHT if _blind[index] > 0.0 else SIGHT)
		if not was and _blind[index] > 0.0 and play_moment.is_valid():
			var beams := _beams_shot(man)
			if not beams.is_empty():
				play_moment.call("beams", beams)


## A moment inside play (the beams': he is in the van, where no man can hurt him): his time in the
## van holds until it ends; the men go on, the glare in their eyes.
func _hold(on: bool) -> void:
	_held = on


## "Your high beams in the men's eyes, seen from their side" (spec §6.4 step 7): from behind a
## dazzled man's shoulder into the van's lamps, at the first of BEAMS_EYES, either side, that stands
## clear of the cars with a clear way to the lamps; none (empty) when the lamps are hidden from him.
func _beams_shot(man: Node3D) -> Dictionary:
	var lamps := vehicle.to_global(Vector3(0.0, 0.85, -VAN_FRONT))
	var back := man.global_position - lamps
	back.y = 0.0
	back = back.normalized()
	var across := back.cross(Vector3.UP)
	for place: Vector2 in BEAMS_EYES:
		for side: float in [1.0, -1.0]:
			var eye := man.global_position + back * place.x + across * place.y * side \
					+ Vector3.UP * 1.75
			if _sees_lamps(eye, lamps):
				var view := Transform3D(Basis.looking_at(lamps - eye, Vector3.UP), eye)
				return {"name": "the_beams", "seconds": BEAMS_MOMENT, "fov": Vector2(40.0, 34.0),
					"exposure": 1.3, "gamma": 0.8, "from": view, "to": view}
	return {}


## Whether a camera at `eye` stands outside anything solid with a clear way to the van's `lamps`.
func _sees_lamps(eye: Vector3, lamps: Vector3) -> bool:
	var space := vehicle.get_world_3d().direct_space_state
	var point := PhysicsPointQueryParameters3D.new()
	point.position = eye
	if not space.intersect_point(point, 1).is_empty():
		return false
	var ray := PhysicsRayQueryParameters3D.create(eye, lamps, 1, [vehicle.get_rid()])
	return space.intersect_ray(ray).is_empty()


## Whether `man` stands in the van's beams, looking into them.
func _in_the_glare(man: Node3D) -> bool:
	var ahead := -vehicle.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var lamps := vehicle.global_position + ahead * VAN_FRONT
	var to := man.global_position - lamps
	to.y = 0.0
	if to.length() > DAZZLE_REACH or to.length() < 0.3:
		return false
	if ahead.angle_to(to.normalized()) > DAZZLE_HALF_ANGLE:
		return false
	var facing: Vector3 = man.call("facing")
	facing.y = 0.0
	return facing.normalized().angle_to(-to.normalized()) <= DAZZLE_FACING


## The search done (the decoy): the fight over, its men left lying where they fell (they go on a
## retry or a reload, `reset`).
func stand_down() -> void:
	if fight != null:
		fight.call("stand_down")


## The car whose boot Ethan at `at` is by, not yet searched, every man down; or -1.
func car_at(at: Vector3) -> int:
	if phase != "search" or convoy == null:
		return -1
	var suvs: Array = convoy.get("suvs")
	for index in range(suvs.size()):
		var boot := (suvs[index] as Node3D).global_transform * Vector3(0.0, 0.0, BOOT_BEHIND)
		if not _searched[index] and Vector2(at.x - boot.x, at.z - boot.z).length() <= BOOT_REACH:
			return index
	return -1


## Car `index`'s boot gone through (the mission shows what is in it).
func search(index: int) -> void:
	if index >= 0 and index < _searched.size():
		_searched[index] = true


func searched() -> int:
	return _searched.count(true)


func _caught() -> void:
	if phase in ["caught", "search"]:
		return
	phase = "caught"
	caught_count += 1
	fight.call("set_running", false)
	caught.emit()


## The men's posts in the world from the lead SUV's transform where it stopped, kept off the
## chute's walls.
func _posts(lead: Transform3D) -> Array:
	var placed := []
	for post: Array in POSTS:
		var points: Array[Vector3] = []
		for point: Vector3 in post[1]:
			points.append(_clear(lead * point))
		placed.append([_clear(lead * (post[0] as Vector3)), points])
	return placed


func _clear(at: Vector3) -> Vector3:
	if at.z >= CHUTE_Z.x and at.z <= CHUTE_Z.y:
		at.x = clampf(at.x, CHUTE_X.x + 0.35, CHUTE_X.y - 0.35)
	return at


func _on_ground(at: Vector3) -> Vector3:
	var skip: Array[RID] = [vehicle.get_rid()]
	for suv: Node3D in convoy.get("suvs"):
		skip.append((suv as CollisionObject3D).get_rid())
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0, at + Vector3.DOWN * 3.0,
		1, skip)
	var hit := vehicle.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3) if not hit.is_empty() else at
