extends Node3D
## Meanwhile at the crossing (spec §6.1, §7.3; C72; rework Plan D part 1, task 3; made clear at
## the author's word, 2026-12-20: "make it clear visible like a night vision camera of what they
## are doing", "make sure the shots are cinematic"): after Mission 1 ends in bay 2, the scene the
## player sees and Ethan doesn't. The dark van that passed him comes back up the hill road and
## stops; two of Adrian's men walk down to the man on the road; the bus shelter's camera, in its
## night view (the shot keeps the spec's name, through_glass), watches them draw a tarp over him
## and one of them turn toward it; the van's back doors bang shut, the body never shown; the
## camera's red light blinks, then goes out; by the van, over a shoulder, a phone lights a man's
## jaw: "BR zero four eight."; the van drives off and the camera rises over the empty crossing.
## Built when Mission 1 ends and freed after, it moves its van and its back doors and plays its
## men's clips (their one writer) by its own clock, which runs with the shots. Everything stands
## on the road (the van pitched with its grade, the men on the ground), and every jump in place (a
## man appearing, or set somewhere new) falls on a cut, under its dip. The men stand where the
## spec has them crouch: their model has no crouch clip (the author's). Words are drafts (C03).
## Each shot is filmed through its own camera environment, set on the director's camera by the
## shot's tick and taken off when the scene is freed; the world's own (AgX at exposure 1.3, no
## volumetric fog) is untouched. The film's night lifts the world's moonlit ambient, so what the
## van's lamps don't reach still reads; the shelter camera's night view lights the road with its
## infrared lamp and turns the picture to a night view's grey-green, under the frame of that
## camera's footage of the hit (`hit_replay.gd`): its name, REC and its clock. Every camera looks
## along the road's open edge or a clearing, never through the roadside crowns.
signal spoke(speaker: String, words: String)
signal quiet

const OncomingVan = preload("res://features/vehicles/oncoming_van/oncoming_van.gd")
const MAN = preload("res://features/characters/syndicate_man/syndicate_man.glb")
const Mission = preload("first_drive.gd")
const HitReplay = preload("hit_replay.gd")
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
## "boots"); the tarp is held over him (the cut to "through_glass"); one man turns toward the
## shelter camera; the doors take him (the cut to "doors"); the left door is pushed shut; the men
## walk off along the van; the camera's light goes out (in "camera"); the phone (the cut to
## "phone"); the words; the van drives off (the cut to "rise").
const STOPS_AT := 7.0
const OUT_AT := 7.0
const TARP_AT := 13.0
## The tarp thrown over him and settling in the rain as it is laid (C85).
const TARP_SOUND = preload("res://features/audio/scenes/tarp_rustle.wav")
const TURNS_AT := 18.6
const TAKEN_AT := 21.0
const SLAM_AT := 22.0
const AWAY_AT := 23.4
const LIGHT_OUT_AT := 29.0
const PHONE_AT := 31.0
const WORDS_AT := 33.0
const QUIET_AT := 36.0
const LEAVES_AT := 38.0
const WORDS: Array[String] = ["MAN", "BR zero four eight."]
## The men's walk, how far either side of him they stand, and the tarp's margin past his limbs. A
## standing man's head is HEAD above the hips of the man on the road.
const WALK_SPEED := 1.4
const BESIDE := 0.75
const TARP_MARGIN := 0.3
const HEAD := 1.5
## The tarp (a faded blue poly tarp, Claude Code's choice): held between the men at their hands,
## about HELD above his hips (never less than HELD_LEAST over where it lies) and as wide as their
## reach, then from LAY_FROM into the shot brought down over him in LAY_SECONDS, swaying SWAY
## (radians) about its length as it comes, still once laid.
const TARP_COLOUR := Color("56697b")
const HELD := 0.7
const HELD_LEAST := 0.55
const LAY_FROM := 0.5
const LAY_SECONDS := 2.4
const SWAY := 0.09
## Footsteps on the wet road while a man walks, one every STEP_EVERY seconds (about 1.9 steps a
## second at the walk's 1.4 m/s), the three in turn.
const STEPS: Array = [preload("res://features/audio/foley/step_wet.wav"),
	preload("res://features/audio/foley/step_wet_2.wav"),
	preload("res://features/audio/foley/step_wet_3.wav")]
const STEP_EVERY := 0.53
## The back doors (the Iveco's own, as the freight van's swing): ajar AJAR (radians) as the doors
## shot opens, the left pushed shut at SLAM_AT over SLAM_SECONDS and the right SLAM_GAP after it,
## each gathering speed until it bangs.
const DOOR_BANG = preload("res://features/audio/foley/rear_door_close.wav")
const AJAR := 0.5
const SLAM_SECONDS := 0.32
const SLAM_GAP := 0.6
## Where the men step out (van-local), where they stand by the back doors and where they walk off
## to along the van's sides; the man who turns walks this far toward the shelter camera, stopping
## short of it.
const OUT: Array[Vector3] = [Vector3(-1.3, 0.0, -0.6), Vector3(-1.3, 0.0, 0.4)]
const AT_DOORS: Array[Vector3] = [Vector3(-1.35, 0.0, 3.35), Vector3(1.35, 0.0, 3.35)]
const ALONG_SIDES: Array[Vector3] = [Vector3(-1.6, 0.0, -0.3), Vector3(1.6, 0.0, -0.3)]
const TURN_WALK := 3.2
## The shelter camera's footage runs this long after the hit (Claude Code's choice; canon gives
## only the hit's time, 23:52:07).
const AFTER_HIT := 360
## The film's night: the world's moonlit ambient (0.08) lifted to FILL, PHONE_FILL for the phone,
## whose glow is its key.
const FILL := 1.3
const PHONE_FILL := 0.6
## The shelter camera's night view: its infrared lamp (a security camera's ring of IR LEDs,
## lighting what it faces) as white ambient light LAMP strong; the picture's grey turned to a night
## view's green (VISION_RAMP's shades at VISION_STEPS), brightened and its contrast raised a
## little.
const LAMP := 1.1
const VISION_STEPS: Array[float] = [0.0, 0.25, 0.65, 1.0]
const VISION_RAMP: Array[Color] = [Color(0.0, 0.0, 0.0), Color(0.03, 0.16, 0.05),
	Color(0.32, 0.8, 0.36), Color(0.86, 1.0, 0.86)]
const VISION_BRIGHTNESS := 1.15
const VISION_CONTRAST := 1.1
## Its view: from its lens on the shelter, LENS_OUT toward him (clear of its own housing; higher by
## the next of LENS_RISES if the shelter is in the way), aimed AIM above his hips, its lens wide
## enough that VISION_HALF either side of that fills the frame's height, closing on it as it
## watches until VISION_TIGHT does; never narrower than VISION_NARROW, nor wider than the lens of
## its footage of the hit (the mission's FOOTAGE_FOV).
const LENS_OUT := 0.3
const LENS_RISES: Array[float] = [0.0, 0.15, 0.3]
const AIM := 0.7
const VISION_HALF := 2.3
const VISION_TIGHT := 2.0
const VISION_NARROW := 14.0
## The far shot: high over the road FAR_BACK road points before the crossing, FAR_HIGH up, sinking
## to FAR_LOW as it creeps FAR_CREEP points on; first on the empty crossing, then on the van
## stopped there, each FAR_BEYOND past it.
const FAR_BACK := 13
const FAR_CREEP := 2
const FAR_HIGH := 34.0
const FAR_LOW := 30.0
const FAR_BEYOND := 4.0
## The boots shot: low over the road ahead of the men, BOOTS_AHEAD along the first man's way and
## BOOTS_SIDE off it, on its side nearer the road's middle, BOOTS_LOW up, creeping BOOTS_CREEP;
## first on their boots as they step out (BOOTS_KNEE high), then where they are coming, BOOTS_TO
## along.
const BOOTS_AHEAD := 9.0
const BOOTS_SIDE := 1.5
const BOOTS_LOW := 0.32
const BOOTS_CREEP := 0.4
const BOOTS_KNEE := 0.5
const BOOTS_TO := 6.0
## The phone: the man by the driver's door (van-local) facing up the road, his face FACE high, the
## phone's glow PHONE_AHEAD in front of it and PHONE_DROP below; the camera over his left shoulder.
const DOOR := Vector3(-1.5, 0.0, -0.9)
const FACE := 1.62
const PHONE_AHEAD := 0.28
const PHONE_DROP := 0.2
## The doors' red light, the van's tail lamps: its colour, strength and reach, and how far behind
## the lamps it stands.
const TAIL_RED := Color(1.0, 0.1, 0.06)
const TAIL_ENERGY := 1.8
const TAIL_RANGE := 3.6
const TAIL_BEHIND := 0.3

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
var _faces: Array[Vector3] = []
var _walking: Array[bool] = []
var _strides: Array[float] = []
var _feet: Array[AudioStreamPlayer3D] = []
var _step := 0
var _skip: Array[RID] = []
var _doors: Array[Node3D] = []
var _banged: Array[bool] = [false, false]
var _tail_lamps: Array[Vector3] = []
var _laid := Transform3D.IDENTITY
var _laid_size := Vector3.ONE
var _held := 0.0
var _night: Environment
var _phone_night: Environment
var _vision: Environment
var _filming: Camera3D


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
		_faces.append(Vector3.ZERO)
		_strides.append(0.0)
		var feet := AudioStreamPlayer3D.new()
		feet.name = "Footsteps"
		feet.volume_db = -9.0
		feet.unit_size = 2.5
		man.add_child(feet)
		_feet.append(feet)
	tarp = MeshInstance3D.new()
	tarp.mesh = BoxMesh.new()
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = TARP_COLOUR
	cloth.roughness = 0.5
	tarp.material_override = cloth
	add_child(tarp)
	tarp.visible = false
	glow = OmniLight3D.new()
	glow.light_color = Color(0.7, 0.82, 1.0)
	glow.light_energy = 0.0
	glow.omni_range = 0.9
	add_child(glow)
	for door in ["Iveco/RearDoorLeft", "Iveco/RearDoorRight"]:
		var swung := van.get_node_or_null(door) as Node3D
		if swung != null:
			_doors.append(swung)
	_tail_lamps = _lamps_on(van)
	_night = _environment(FILL)
	_phone_night = _environment(PHONE_FILL)
	_vision = _night_vision()


## The scene's shots, worked out from the crossing, the man on the road and the van's way; each
## with its subject (where it looks as it starts and as it ends) and its camera environment.
func shots() -> Array:
	var centre: Vector3 = crossing.get("centre")
	var ahead: Vector3 = crossing.get("forward")
	var points: PackedVector3Array = _road.points
	var index := int(crossing.get("index"))
	var lying := _lying_at()
	var stop := _stop()
	var close: Array = crossing.call("camera_close_up")
	var lens: Vector3 = crossing.call("camera_point")
	var far_from := points[maxi(index - FAR_BACK, 0)] + Vector3.UP * FAR_HIGH
	var far_to := points[maxi(index - FAR_BACK + FAR_CREEP, 0)] + Vector3.UP * FAR_LOW
	var van_at := stop.origin + Vector3.UP * 1.0
	var boots := _boots(stop, lying)
	var aim := lying + Vector3.UP * AIM
	var spots := _spots_by(lying)
	var targets: Array[Vector3] = [lying + Vector3.UP * 0.4, spots[0] + Vector3.UP * HEAD,
		spots[1] + Vector3.UP * HEAD]
	var eye := _lens_eye(lens, aim, targets)
	var wide := _lens_for(VISION_HALF, eye.distance_to(aim))
	var tight := _lens_for(VISION_TIGHT, eye.distance_to(aim))
	var doors := stop * Vector3(0.0, 1.1, 2.8)
	var face := _on_ground(stop * DOOR) + Vector3.UP * FACE
	var forward := -stop.basis.z
	var left := -stop.basis.x
	var phone := face + forward * 0.7 + Vector3.DOWN * 0.28
	var rise := _on_ground(stop * Vector3(-LANE, 0.0, 7.5)) + Vector3.UP * 2.4
	var below := centre + ahead * 9.0
	return [
		_filmed({"name": "far", "seconds": float(SHOTS[0][1]), "fov": Vector2(24.0, 21.0),
			"exposure": 1.3, "gamma": 0.8, "from": _look(far_from, centre + ahead * FAR_BEYOND),
			"to": _look(far_to, van_at + ahead * FAR_BEYOND), "subject": [centre, van_at]},
			_night),
		_filmed({"name": "boots", "seconds": float(SHOTS[1][1]), "fov": Vector2(34.0, 30.0),
			"exposure": 1.3, "gamma": 0.8, "from": boots["from"], "to": boots["to"],
			"subject": boots["subject"]}, _night),
		_filmed({"name": "through_glass", "seconds": float(SHOTS[2][1]),
			"fov": Vector2(wide, tight), "from": _look(eye, aim),
			"to": _look(eye, aim), "subject": [aim, aim],
			"cctv": {"label": Mission.SHELTER_CAMERA, "stamp": _stamp}}, _vision),
		_filmed({"name": "doors", "seconds": float(SHOTS[3][1]), "fov": Vector2(30.0, 28.0),
			"exposure": 1.3, "gamma": 0.8, "from": _look(stop * Vector3(0.0, 1.35, 7.0), doors),
			"to": _look(stop * Vector3(0.0, 1.3, 6.6), doors), "subject": [doors, doors],
			"lights": _tail_lights(stop)}, _night),
		_filmed({"name": "camera", "seconds": float(SHOTS[4][1]), "fov": Vector2(26.0, 24.0),
			"exposure": 1.35, "gamma": 0.78, "from": close[0], "to": close[1],
			"subject": [lens, lens]}, _night),
		_filmed({"name": "phone", "seconds": float(SHOTS[5][1]), "fov": Vector2(34.0, 31.0),
			"exposure": 1.25, "gamma": 0.82,
			"from": _look(face - forward * 0.62 + left * 0.34 + Vector3.UP * 0.1, phone),
			"to": _look(face - forward * 0.56 + left * 0.3 + Vector3.UP * 0.08, phone),
			"subject": [face, face]}, _phone_night),
		_filmed({"name": "rise", "seconds": float(SHOTS[6][1]), "fov": Vector2(38.0, 46.0),
			"exposure": 1.35, "gamma": 0.78, "from": _look(rise, van_at),
			"to": _look(centre - ahead * 2.0 + Vector3.UP * 22.0, below),
			"subject": [van_at, below]}, _night),
	]


## A shot filmed through `night`: kept with it, and put on the camera filming it each frame.
func _filmed(shot: Dictionary, night: Environment) -> Dictionary:
	shot["environment"] = night
	shot["tick"] = _film.bind(night)
	return shot


## The boots shot's views and subjects: low over the road ahead on the first man's way (from where
## he steps out to his place by the man on the road), off to its side, the men walking at it.
func _boots(stop: Transform3D, lying: Vector3) -> Dictionary:
	var start := _on_ground(stop * OUT[0])
	var spot: Vector3 = _spots_by(lying)[0]
	var way := Vector3(spot.x - start.x, 0.0, spot.z - start.z).normalized()
	var side := way.cross(Vector3.UP).normalized() * BOOTS_SIDE
	if _off_road(start + way * BOOTS_AHEAD + side) < _off_road(start + way * BOOTS_AHEAD - side):
		side = -side
	var eye := _on_ground(start + way * BOOTS_AHEAD - side) + Vector3.UP * BOOTS_LOW
	var later := _on_ground(start + way * (BOOTS_AHEAD + BOOTS_CREEP) - side) \
		+ Vector3.UP * (BOOTS_LOW - 0.02)
	var first := start + Vector3.UP * BOOTS_KNEE
	var last := _on_ground(start + way * BOOTS_TO) + Vector3.UP * (BOOTS_KNEE - 0.05)
	return {"from": _look(eye, first), "to": _look(later, last), "subject": [first, last]}


## How far `at` is off the road's middle (the nearest of its points on the van's way).
func _off_road(at: Vector3) -> float:
	var nearest := INF
	for place in _path:
		var middle := place.origin - place.basis.x * LANE
		nearest = minf(nearest, Vector2(at.x - middle.x, at.z - middle.z).length())
	return nearest


## The shelter camera's field of view for `half` either side of its aim to fill the frame's height
## `distance` away, between VISION_NARROW and its footage's lens.
static func _lens_for(half: float, distance: float) -> float:
	return clampf(rad_to_deg(2.0 * atan(half / maxf(distance, 0.1))), VISION_NARROW,
		Mission.FOOTAGE_FOV)


## The doors shot's red light: one at each of the van's tail lamps, just behind it.
func _tail_lights(stop: Transform3D) -> Array:
	var lights := []
	for lamp in _tail_lamps:
		lights.append({"colour": TAIL_RED, "energy": TAIL_ENERGY, "range": TAIL_RANGE,
			"at": stop * (lamp + Vector3.BACK * TAIL_BEHIND)})
	return lights


## The van's two tail lamps, van-local: either end of its lamps' mesh, at its back.
func _lamps_on(dark: Node3D) -> Array[Vector3]:
	var lamps := dark.get_node_or_null("Iveco/TailLamps") as MeshInstance3D
	if lamps == null:
		return [Vector3(-0.85, 1.0, 2.95), Vector3(0.85, 1.0, 2.95)]
	var box := dark.global_transform.affine_inverse() * lamps.global_transform * lamps.get_aabb()
	var middle := box.get_center()
	return [Vector3(box.position.x, middle.y, box.end.z), Vector3(box.end.x, middle.y, box.end.z)]


## Where the men stand over him at `lying`: either side of him across the road.
func _spots_by(lying: Vector3) -> Array[Vector3]:
	var side := _stop().basis.x
	return [lying - side * BESIDE, lying + side * BESIDE]


## The shelter camera's eye for its night view: LENS_OUT from its lens toward `aim`, at the first
## of LENS_RISES from which the lines to every target cross no part of the shelter, none of its
## glass and nothing solid; the first if none does.
func _lens_eye(lens: Vector3, aim: Vector3, targets: Array[Vector3]) -> Vector3:
	var out := (aim - lens).normalized() * LENS_OUT
	for rise in LENS_RISES:
		var eye := lens + out + Vector3.UP * rise
		if targets.all(func(target: Vector3) -> bool: return _seen(eye, target)):
			return eye
	return lens + out


func _seen(eye: Vector3, target: Vector3) -> bool:
	if not crossing.call("clear_of_shelter", eye, target) \
			or crossing.call("through_glass", eye, target):
		return false
	var query := PhysicsRayQueryParameters3D.create(eye, target, 1, _skip)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or (hit.position as Vector3).distance_to(target) < 0.4


## The film's night for a shot: the world's environment with its moonlit ambient at `fill`.
func _environment(fill: float) -> Environment:
	var night := _world_environment().duplicate() as Environment
	night.ambient_light_energy = fill
	return night


## The shelter camera's night view: the world's environment lit by the camera's infrared lamp and
## shown in a night view's grey-green.
func _night_vision() -> Environment:
	var seen := _world_environment().duplicate() as Environment
	seen.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	seen.ambient_light_color = Color.WHITE
	seen.ambient_light_energy = LAMP
	seen.adjustment_enabled = true
	seen.adjustment_brightness = VISION_BRIGHTNESS
	seen.adjustment_contrast = VISION_CONTRAST
	seen.adjustment_saturation = 0.0
	var shades := Gradient.new()
	shades.offsets = PackedFloat32Array(VISION_STEPS)
	shades.colors = PackedColorArray(VISION_RAMP)
	var ramp := GradientTexture1D.new()
	ramp.gradient = shades
	seen.adjustment_color_correction = ramp
	return seen


func _world_environment() -> Environment:
	var world := get_world_3d()
	if world != null and world.environment != null:
		return world.environment
	return Environment.new()


## The shelter camera's clock on its frame `t` seconds into its shot, as its footage of the hit
## shows it (`hit_replay.gd`).
func _stamp(t: float) -> String:
	var clock := HitReplay.IMPACT_CLOCK + AFTER_HIT + floori(TARP_AT + t)
	return "%s  %02d:%02d:%02d" % [HitReplay.DAY, clock / 3600 % 24, clock / 60 % 60, clock % 60]


## Starts the scene's clock, with the shots, the first shot's night on the camera filming it.
func follow() -> void:
	_clock = 0.0
	_beat = 0
	_film(0.0, _night)


## A shot's tick: its night on the camera filming it (the director's, while it plays).
func _film(_t: float, night: Environment) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	_filming = camera
	camera.environment = night


func _exit_tree() -> void:
	if is_instance_valid(_filming) and [_night, _phone_night, _vision].has(_filming.environment):
		_filming.environment = null


func _process(delta: float) -> void:
	if _clock < 0.0:
		return
	_clock += delta
	_drive()
	if _beat == 0 and _clock >= OUT_AT:
		_beat = 1
		var stop := _stop()
		_spots = _spots_by(_lying_at())
		for index in range(2):
			_place_man(index, stop * OUT[index], "Walk", _spots[index])
			_walk_to(index, _spots[index], _lying_at())
	_walk(delta)
	if _beat == 1 and _clock >= TARP_AT:
		_beat = 2
		for index in range(2):
			_walking[index] = false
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
	if _beat == 2 or _beat == 3:
		_lay()
	if _beat == 2 and _clock >= TURNS_AT:
		_beat = 3
		var lens: Vector3 = crossing.call("camera_point")
		var from := men[0].global_position
		var toward := Vector3(lens.x - from.x, 0.0, lens.z - from.z)
		_walk_to(0, from + toward.normalized() * clampf(toward.length() - 2.0, 0.0, TURN_WALK),
			lens)
	if _beat == 3 and _clock >= TAKEN_AT:
		_beat = 4
		tarp.visible = false
		if is_instance_valid(body):
			body.visible = false
		var stop := _stop()
		for index in range(2):
			_walking[index] = false
			_place_man(index, stop * AT_DOORS[index], "Idle",
				stop * Vector3(AT_DOORS[index].x * 0.45, 0.0, 2.8))
		_swing(AJAR, AJAR)
	if _beat == 4 or _beat == 5:
		_slam()
	if _beat == 4 and _clock >= AWAY_AT:
		_beat = 5
		var stop := _stop()
		for index in range(2):
			_walk_to(index, stop * ALONG_SIDES[index],
				stop * (ALONG_SIDES[index] + Vector3.FORWARD))
	if _beat == 5 and _clock >= LIGHT_OUT_AT:
		_beat = 6
		crossing.call("camera_light", false)
	if _beat == 6 and _clock >= PHONE_AT:
		_beat = 7
		var stop := _stop()
		men[0].visible = false
		_walking[0] = false
		_walking[1] = false
		var door := stop * DOOR
		var forward := -stop.basis.z
		_place_man(1, door, "Idle", door + forward)
		glow.global_position = _on_ground(door) + Vector3.UP * (FACE - PHONE_DROP) \
			+ forward * PHONE_AHEAD
		glow.light_energy = 1.2
	if _beat == 7 and _clock >= WORDS_AT:
		_beat = 8
		spoke.emit(WORDS[0], WORDS[1])
	if _beat == 8 and _clock >= QUIET_AT:
		_beat = 9
		quiet.emit()
	if _beat == 9 and _clock >= LEAVES_AT:
		_beat = 10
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


## A man walking on the ground to `to` (his walk blended in), to stand there facing `facing`.
func _walk_to(index: int, to: Vector3, facing: Vector3) -> void:
	_spots[index] = to
	_faces[index] = facing
	_walking[index] = true
	if _players[index].current_animation != "Walk":
		_players[index].play("Walk", 0.25)


## Each walking man on the ground on his way, facing where he goes, his footsteps heard; standing
## where he was going once there.
func _walk(delta: float) -> void:
	for index in range(2):
		if not _walking[index]:
			continue
		var man := men[index]
		var to := Vector3(_spots[index].x - man.global_position.x, 0.0,
			_spots[index].z - man.global_position.z)
		if to.length() <= 0.05:
			_walking[index] = false
			_place_man(index, _spots[index], "Idle", _faces[index])
			continue
		var step := to.normalized() * minf(to.length(), WALK_SPEED * delta)
		var at := man.global_position + step
		man.global_position = Vector3(at.x, _ground_y(at), at.z)
		man.rotation.y = atan2(to.x, to.z)
		_tread(index, delta)


## A walking man's footsteps, one every STEP_EVERY seconds while he is seen.
func _tread(index: int, delta: float) -> void:
	_strides[index] += delta
	if _strides[index] < STEP_EVERY or not men[index].visible:
		return
	_strides[index] = 0.0
	_feet[index].stream = STEPS[_step % STEPS.size()]
	_step += 1
	_feet[index].play()
	played["step_wet"] = int(played.get("step_wet", 0)) + 1


## The tarp laid over him: along his length (hips to head), as wide and long as his limbs reach
## with a margin, tilted with the road, its top above every part of him; held up between the men
## first, to be brought down (_lay).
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
	_laid_size = Vector3(high.x - low.x + TARP_MARGIN * 2.0, 0.04,
		high.z - low.z + TARP_MARGIN * 2.0)
	var middle := Vector3((low.x + high.x) / 2.0, high.y + 0.06, (low.z + high.z) / 2.0)
	_laid = Transform3D(frame, hips + frame * middle)
	_held = maxf(hips.y + HELD - _laid.origin.y, HELD_LEAST)
	tarp.visible = true
	_lay()


## The tarp brought down over him on the scene's clock: held up between the men, as wide as their
## reach, then lowered onto him, swaying about its length as it comes, still once laid.
func _lay() -> void:
	var t := clampf((_clock - TARP_AT - LAY_FROM) / LAY_SECONDS, 0.0, 1.0)
	var down := smoothstep(0.0, 1.0, t)
	var size := _laid_size
	size.x = lerpf(maxf(_laid_size.x, BESIDE * 2.0 - 0.3), _laid_size.x, down)
	(tarp.mesh as BoxMesh).size = size
	var sway := Basis(_laid.basis.z.normalized(), sin(t * PI * 2.5) * SWAY * (1.0 - t))
	tarp.global_transform = Transform3D(sway * _laid.basis,
		_laid.origin + _road_up() * _held * (1.0 - down))


## The back doors pushed shut in turn from ajar, each gathering speed until it bangs.
func _slam() -> void:
	var angles: Array[float] = []
	for index in range(2):
		var t := clampf((_clock - SLAM_AT - SLAM_GAP * index) / SLAM_SECONDS, 0.0, 1.0)
		angles.append(AJAR * (1.0 - t * t))
		if t >= 1.0 and not _banged[index]:
			_banged[index] = true
			var at := _doors[index].global_position if index < _doors.size() \
				else van.global_position
			_sound(DOOR_BANG, "rear_door_close", at, -4.0)
	_swing(angles[0], angles[1])


## The back doors open `left` and `right` (radians), each about its hinge.
func _swing(left: float, right: float) -> void:
	if _doors.size() == 2:
		_doors[0].rotation.y = -left
		_doors[1].rotation.y = right


## A one-off sound of the scene at `at`, counted in `played`.
func _sound(stream: AudioStream, name: String, at: Vector3, volume: float) -> void:
	var sound := AudioStreamPlayer3D.new()
	sound.stream = stream
	sound.volume_db = volume
	sound.unit_size = 4.0
	add_child(sound)
	sound.global_position = at
	sound.finished.connect(sound.queue_free)
	sound.play()
	played[name] = int(played.get(name, 0)) + 1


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


## `at` set down on the ground (the road or the land), the dark van not counted.
func _on_ground(at: Vector3) -> Vector3:
	return Vector3(at.x, _ground_y(at), at.z)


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
