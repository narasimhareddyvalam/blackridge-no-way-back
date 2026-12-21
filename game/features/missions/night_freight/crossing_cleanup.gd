extends Node3D
## Meanwhile at the crossing (spec §6.1, §7.3; C72; rework Plan D part 1, task 3): after Mission 1
## ends in bay 2, the scene the player sees and Ethan doesn't. The dark van that passed him turns
## back up the hill road; two of Adrian's men walk to the man on the road and cover him; the van's
## back doors take him, the body never shown; the shelter camera's red light blinks, then goes
## out; by the van a phone lights a man's jaw: "BR zero four eight."; the van drives off up the
## road and the camera rises over the empty crossing. Built when Mission 1 ends and freed after, it
## moves its van and plays its men's clips (their one writer) by its own clock, which runs with the
## shots. Everything stands on the road (the van pitched with its grade, the men on the ground),
## and every jump in place (a man appearing, or set somewhere new) falls on a cut, under its dip.
## The men stand where the spec has them crouch: their model has no crouch clip (the author's).
## Words are drafts (C03).

signal spoke(speaker: String, words: String)
signal quiet

const OncomingVan = preload("res://features/vehicles/oncoming_van/oncoming_van.gd")
const MAN = preload("res://features/characters/syndicate_man/syndicate_man.glb")
## Road points below the crossing where the van turns back; how far short of the man it stops; its
## lane off the road's middle; the road points past its stop it drives off along; and its pull
## away (m/s²).
const FROM_BELOW := 40
const STOP_SHORT := 5.0
const LANE := 1.3
const FORWARD := 40
const LEAVE_ACCEL := 2.5
const SPACING := 2.0
## The shots, each [name, seconds] (spec §7.3, about 45 s), cut at 7, 13, 21, 26, 31 and 38 s.
const SHOTS: Array = [["far", 7.0], ["boots", 6.0], ["through_glass", 8.0], ["doors", 5.0],
	["camera", 5.0], ["phone", 7.0], ["rise", 7.0]]
## Moments, seconds from the scene's start: the van stops and the men are out (the cut to
## "boots"); the tarp is on him (the cut to "through_glass"); the doors take him (the cut to
## "doors"); the camera's light goes out (in "camera"); the phone (the cut to "phone"); the words;
## the van drives off (the cut to "rise").
const STOPS_AT := 7.0
const OUT_AT := 7.0
const TARP_AT := 13.0
## The tarp thrown over him and settling in the rain as it is laid (C85).
const TARP_SOUND = preload("res://features/audio/scenes/tarp_rustle.wav")
const TAKEN_AT := 21.0
const LIGHT_OUT_AT := 29.0
const PHONE_AT := 31.0
const WORDS_AT := 33.0
const QUIET_AT := 36.0
const LEAVES_AT := 38.0
const WORDS: Array[String] = ["MAN", "BR zero four eight."]
## The men's walk, how far either side of him they stand, and the tarp's margin past his limbs.
const WALK_SPEED := 1.4
const BESIDE := 0.75
const TARP_MARGIN := 0.3
## The through-glass shot's eye, shelter-local: behind its back glass, from GLASS_EYE where its view
## is clear, else from the nearest place along that glass or beyond either end (GLASS_ENDS out,
## GLASS_HEIGHTS high) whose view is (from GLASS_EYE alone, posts or the timetable hid the men at
## some hits once the shelter stood past the crossing). It rises GLASS_RISE in the shot. A standing
## man's head is HEAD above the hips of the man on the road.
const GLASS_EYE := Vector3(0.4, 1.35, -1.15)
const GLASS_HEIGHTS: Array[float] = [1.35, 1.1, 1.6]
const GLASS_ENDS := 1.95
const GLASS_RISE := 0.05
const HEAD := 1.5

var van: Node3D
var men: Array[Node3D] = []
var tarp: MeshInstance3D
## How many times each of the scene's sounds has played, by name (the tests read it).
var played := {}
var glow: OmniLight3D
var crossing: Node3D
var body: Node3D
var _road: RefCounted
var _path: Array[Transform3D] = []
var _stop_at := 0
var _clock := -1.0
var _beat := 0
var _players: Array[AnimationPlayer] = []
var _spots: Array[Vector3] = []
var _walking: Array[bool] = []
var _skip: Array[RID] = []


## Staged at `at` (the crossing) by `down` (the man on the road), the van's model from the oncoming
## van's (its own driving off).
func stage(road: RefCounted, at: Node3D, down: Node3D, player_van: Node3D) -> void:
	_road = road
	crossing = at
	body = down
	var points: PackedVector3Array = road.points
	var lying := _lying_at()
	var index := int(crossing.get("index"))
	var from := maxi(index - FROM_BELOW, 1)
	var stop := index
	for step in range(index, from, -1):
		if points[step].distance_to(lying) >= STOP_SHORT:
			stop = step
			break
	var last := mini(stop + FORWARD, points.size() - 2)
	for step in range(from, last + 1):
		_path.append(_on_road(points, step))
	_stop_at = stop - from
	van = OncomingVan.new()
	van.name = "DarkVan"
	add_child(van)
	van.call("configure", road, player_van, index, 0)
	van.set_physics_process(false)
	van.global_transform = _path[0]
	_skip.append((van as CollisionObject3D).get_rid())
	for part: CollisionObject3D in van.find_children("*", "CollisionObject3D", true, false):
		_skip.append(part.get_rid())
	for index_man in range(2):
		var man := MAN.instantiate() as Node3D
		man.name = "AdriansMan%d" % (index_man + 1)
		add_child(man)
		man.visible = false
		var player := man.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.play("Idle")
		_players.append(player)
		men.append(man)
		_walking.append(false)
		_spots.append(Vector3.ZERO)
	tarp = MeshInstance3D.new()
	tarp.mesh = BoxMesh.new()
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color("1f2a36")
	cloth.roughness = 0.6
	tarp.material_override = cloth
	add_child(tarp)
	tarp.visible = false
	glow = OmniLight3D.new()
	glow.light_color = Color(0.7, 0.82, 1.0)
	glow.light_energy = 0.0
	glow.omni_range = 0.9
	add_child(glow)


## The scene's shots, worked out from the crossing, the man on the road and the van's way.
func shots() -> Array:
	var centre: Vector3 = crossing.get("centre")
	var ahead: Vector3 = crossing.get("forward")
	var across: Vector3 = crossing.get("right")
	var lying := _lying_at()
	var stop := _stop()
	var shelter := crossing.get_node("Shelter") as Node3D
	var close: Array = crossing.call("camera_close_up")
	var door := stop * Vector3(-1.4, 0.0, -1.2)
	var face := door + Vector3.UP * 1.62
	var away := (stop.origin - door).normalized()
	var high := centre + across * 55.0 + Vector3.UP * 30.0 + ahead * 15.0
	var far_down: Vector3 = _path[0].origin
	var low := stop * Vector3(-2.4, 0.35, -4.2)
	var glass := _glass_eye(shelter, lying)
	var doors := stop * Vector3(0.0, 1.4, 7.0)
	var rise := centre + across * 9.0 + Vector3.UP * 3.0
	return [
		{"name": "far", "seconds": float(SHOTS[0][1]), "fov": Vector2(22.0, 20.0),
			"exposure": 1.35, "gamma": 0.78, "from": _look(high, far_down.lerp(centre, 0.4)),
			"to": _look(high - across * 2.0, far_down.lerp(centre, 0.7))},
		{"name": "boots", "seconds": float(SHOTS[1][1]), "fov": Vector2(34.0, 32.0),
			"exposure": 1.3, "gamma": 0.8, "from": _look(low, stop * Vector3(-1.3, 0.4, -0.6)),
			"to": _look(low + Vector3.UP * 0.05, stop * Vector3(-1.4, 0.35, -0.2))},
		{"name": "through_glass", "seconds": float(SHOTS[2][1]), "fov": Vector2(30.0, 28.0),
			"exposure": 1.3, "gamma": 0.8, "from": _look(glass, lying + Vector3.UP * 0.4),
			"to": _look(glass + Vector3.UP * GLASS_RISE, lying + Vector3.UP * 0.3)},
		{"name": "doors", "seconds": float(SHOTS[3][1]), "fov": Vector2(30.0, 30.0),
			"exposure": 1.3, "gamma": 0.8, "from": _look(doors, stop * Vector3(0.0, 1.1, 2.8)),
			"to": _look(doors + Vector3.UP * -0.05, stop * Vector3(0.0, 1.05, 2.8))},
		{"name": "camera", "seconds": float(SHOTS[4][1]), "fov": Vector2(26.0, 24.0),
			"exposure": 1.35, "gamma": 0.78, "from": close[0], "to": close[1]},
		{"name": "phone", "seconds": float(SHOTS[5][1]), "fov": Vector2(30.0, 28.0),
			"exposure": 1.25, "gamma": 0.82, "from": _look(face - away * 0.7 + Vector3.UP * 0.12
			+ away.cross(Vector3.UP) * 0.35, face + away * 0.5 + Vector3.DOWN * 0.15),
			"to": _look(face - away * 0.62 + Vector3.UP * 0.1 + away.cross(Vector3.UP) * 0.32,
			face + away * 0.5 + Vector3.DOWN * 0.15)},
		{"name": "rise", "seconds": float(SHOTS[6][1]), "fov": Vector2(40.0, 44.0),
			"exposure": 1.35, "gamma": 0.78, "from": _look(rise, centre - ahead * 8.0),
			"to": _look(rise + across * 4.0 + Vector3.UP * 20.0, centre - ahead * 30.0)},
	]


## Where the men stand over him at `lying`: either side of him across the road.
func _spots_by(lying: Vector3) -> Array[Vector3]:
	var side := _stop().basis.x
	return [lying - side * BESIDE, lying + side * BESIDE]


## The through-glass shot's eye: GLASS_EYE, or the nearest of the other places tried, from which, as
## the shot starts and as it rises, he is seen through the shelter's glass and he and both men over
## him are clear of its other parts (bus_stop.gd); GLASS_EYE if none is.
func _glass_eye(shelter: Node3D, lying: Vector3) -> Vector3:
	var targets: Array[Vector3] = [lying + Vector3.UP * 0.4]
	for spot in _spots_by(lying):
		targets.append(spot + Vector3.UP * HEAD)
	for local in _glass_eyes():
		var eye := shelter.to_global(local)
		if _glass_view(eye, targets) and _glass_view(eye + Vector3.UP * GLASS_RISE, targets):
			return eye
	return shelter.to_global(GLASS_EYE)


func _glass_view(eye: Vector3, targets: Array[Vector3]) -> bool:
	if not crossing.call("through_glass", eye, targets[0]):
		return false
	for target in targets:
		if not crossing.call("clear_of_shelter", eye, target):
			return false
	return true


## The places tried for the through-glass shot's eye, shelter-local, the nearest GLASS_EYE first:
## along the back glass every 0.1 m, and beyond either end every 0.15 m across, GLASS_HEIGHTS high.
static func _glass_eyes() -> Array[Vector3]:
	var eyes: Array[Vector3] = []
	for height in GLASS_HEIGHTS:
		for step in range(-13, 14):
			eyes.append(Vector3(step * 0.1, height, GLASS_EYE.z))
		for end: float in [-GLASS_ENDS, GLASS_ENDS]:
			for step in range(-3, 4):
				eyes.append(Vector3(end, height, step * 0.15 - 0.05))
	eyes.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return a.distance_to(GLASS_EYE) < b.distance_to(GLASS_EYE))
	return eyes


## Starts the scene's clock, with the shots.
func follow() -> void:
	_clock = 0.0
	_beat = 0


func _process(delta: float) -> void:
	if _clock < 0.0:
		return
	_clock += delta
	_drive()
	if _beat == 0 and _clock >= OUT_AT:
		_beat = 1
		var stop := _stop()
		_spots = _spots_by(_lying_at())
		_place_man(0, stop * Vector3(-1.3, 0.0, -0.6), "Walk", _spots[0])
		_place_man(1, stop * Vector3(-1.3, 0.0, 0.4), "Walk", _spots[1])
		_walking[0] = true
		_walking[1] = true
	if _beat == 1:
		_walk(delta)
	if _beat == 1 and _clock >= TARP_AT:
		_beat = 2
		_walking[0] = false
		_walking[1] = false
		for index in range(2):
			_place_man(index, _spots[index], "Idle", _lying_at())
		_cover()
		var rustle := AudioStreamPlayer3D.new()
		rustle.name = "TarpSound"
		rustle.stream = TARP_SOUND
		rustle.volume_db = -6.0
		rustle.unit_size = 4.0
		add_child(rustle)
		rustle.global_position = tarp.global_position
		rustle.finished.connect(rustle.queue_free)
		rustle.play()
		played["tarp_rustle"] = int(played.get("tarp_rustle", 0)) + 1
	if _beat == 2 and _clock >= TAKEN_AT:
		_beat = 3
		tarp.visible = false
		if is_instance_valid(body):
			body.visible = false
		var stop := _stop()
		_place_man(0, stop * Vector3(-0.85, 0.0, 3.3), "Idle", stop.origin)
		_place_man(1, stop * Vector3(0.85, 0.0, 3.3), "Idle", stop.origin)
	if _beat == 3 and _clock >= LIGHT_OUT_AT:
		_beat = 4
		crossing.call("camera_light", false)
	if _beat == 4 and _clock >= PHONE_AT:
		_beat = 5
		var stop := _stop()
		men[0].visible = false
		var door := stop * Vector3(-1.4, 0.0, -1.2)
		_place_man(1, door, "Idle", door + (door - stop.origin))
		glow.global_position = stop * Vector3(-1.15, 1.5, -1.2)
		glow.light_energy = 1.2
	if _beat == 5 and _clock >= WORDS_AT:
		_beat = 6
		spoke.emit(WORDS[0], WORDS[1])
	if _beat == 6 and _clock >= QUIET_AT:
		_beat = 7
		quiet.emit()
	if _beat == 7 and _clock >= LEAVES_AT:
		_beat = 8
		men[1].visible = false
		glow.light_energy = 0.0


## The van up the road to its stop, easing in; from LEAVES_AT on along the road past it, pulling
## away forwards.
func _drive() -> void:
	var at := float(_stop_at)
	if _clock < STOPS_AT:
		var t := clampf(_clock / STOPS_AT, 0.0, 1.0)
		at = (1.0 - (1.0 - t) * (1.0 - t)) * _stop_at
	elif _clock >= LEAVES_AT:
		var away := _clock - LEAVES_AT
		at = minf(_stop_at + 0.5 * LEAVE_ACCEL * away * away / SPACING, _path.size() - 1.0)
	var low := clampi(floori(at), 0, _path.size() - 1)
	var high := clampi(low + 1, 0, _path.size() - 1)
	van.global_transform = _path[low].interpolate_with(_path[high], at - low)


## Each man walking on the ground to his place beside him, facing where he goes.
func _walk(delta: float) -> void:
	for index in range(2):
		if not _walking[index]:
			continue
		var man := men[index]
		var to := Vector3(_spots[index].x - man.global_position.x, 0.0,
			_spots[index].z - man.global_position.z)
		if to.length() <= 0.05:
			_walking[index] = false
			_place_man(index, _spots[index], "Idle", _lying_at())
			continue
		var step := to.normalized() * minf(to.length(), WALK_SPEED * delta)
		var at := man.global_position + step
		man.global_position = Vector3(at.x, _ground_y(at), at.z)
		man.rotation.y = atan2(to.x, to.z)


## The tarp laid over him: along his length (hips to head), as wide and long as his limbs reach
## with a margin, tilted with the road, its top above every part of him.
func _cover() -> void:
	var parts: Array[Vector3] = []
	if is_instance_valid(body):
		for bone: Node3D in (body.get("bones") as Dictionary).values():
			parts.append(bone.global_position)
	if parts.is_empty():
		parts.append(_lying_at())
	var head := parts[0]
	var hips := _lying_at()
	for part in parts:
		if Vector2(part.x - hips.x, part.z - hips.z).length() > Vector2(head.x - hips.x,
				head.z - hips.z).length():
			head = part
	var up := _road_up()
	var length := (head - hips).slide(up)
	if length.length() < 0.1:
		length = _stop().basis.z.slide(up)
	var along := length.normalized()
	var width := up.cross(along).normalized()
	var frame := Basis(width, up, along)
	var low := Vector3.INF
	var high := -Vector3.INF
	for part in parts:
		var local := frame.inverse() * (part - hips)
		low = low.min(local)
		high = high.max(local)
	var size := Vector3(high.x - low.x + TARP_MARGIN * 2.0, 0.04,
		high.z - low.z + TARP_MARGIN * 2.0)
	(tarp.mesh as BoxMesh).size = size
	var middle := Vector3((low.x + high.x) / 2.0, high.y + 0.06, (low.z + high.z) / 2.0)
	tarp.global_transform = Transform3D(frame, hips + frame * middle)
	tarp.visible = true


## A man set at `at` on the ground facing `facing`, playing `clip`: blended from his pose when he's
## in sight, posed at once when he appears (no frame of his rest pose).
func _place_man(index: int, at: Vector3, clip: String, facing: Vector3) -> void:
	var man := men[index]
	var shown := man.visible
	man.visible = true
	man.global_position = Vector3(at.x, _ground_y(at), at.z)
	var look := facing - man.global_position
	if Vector2(look.x, look.z).length() > 0.01:
		man.rotation.y = atan2(look.x, look.z)
	if shown:
		_players[index].play(clip, 0.2)
	else:
		_players[index].play(clip)
		_players[index].advance(0.0)
		(man.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D) \
			.force_update_all_bone_transforms()


## The van's place at a road point: in its lane, pitched with the road's grade, facing up the road.
func _on_road(points: PackedVector3Array, step: int) -> Transform3D:
	var ahead := (points[step + 1] - points[step - 1]).normalized()
	var basis := Basis.looking_at(ahead, Vector3.UP)
	return Transform3D(basis, points[step] + basis.x * LANE + Vector3.UP * 0.02)


func _stop() -> Transform3D:
	return _path[_stop_at]


## The road's up where he lies (its grade, no bank).
func _road_up() -> Vector3:
	var stop := _stop()
	return stop.basis.y


## The ground's height under `at` (the road or the land), the dark van not counted.
func _ground_y(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 2.0,
		at + Vector3.DOWN * 4.0, 1, _skip)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _lying_at() -> Vector3:
	if is_instance_valid(body) and body.has_method("hips_position"):
		return body.call("hips_position")
	return crossing.get("kerb")


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)
