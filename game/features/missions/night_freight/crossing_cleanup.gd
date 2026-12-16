extends Node3D
## Meanwhile at the crossing (spec §6.1, §7.3; C72; rework Plan D part 1, task 3): after Mission 1
## ends in bay 2, the scene the player sees and Ethan doesn't. The dark van that passed him turns
## back up the hill road; two of Adrian's men step out, crouch by the man on the road and cover
## him; the van's back doors close on him, the body never shown; the shelter camera's red light
## blinks, then goes out; by the van a phone lights a man's jaw: "BR zero four eight."; the van
## drives off and the camera rises over the empty road. Built when Mission 1 ends and freed after,
## it moves its van and plays its men's clips (their one writer) by its own clock, which runs with
## the shots. Words are drafts (C03).

signal spoke(speaker: String, words: String)
signal quiet

const OncomingVan = preload("res://features/vehicles/oncoming_van/oncoming_van.gd")
const MAN = preload("res://features/characters/syndicate_man/syndicate_man.glb")
## Road points below the crossing where the van turns back; how far short of the man it stops; its
## lane off the road's middle; and when (from the scene's start) it stops.
const FROM_BELOW := 60
const STOP_SHORT := 5.0
const LANE := 1.3
const STOPS_AT := 10.0
## The shots, each [name, seconds] (spec §7.3, about 45 s).
const SHOTS: Array = [["far", 7.0], ["boots", 6.0], ["through_glass", 8.0], ["doors", 5.0],
	["camera", 5.0], ["phone", 7.0], ["rise", 7.0]]
## Moments, seconds from the scene's start: the men step out; they crouch; the tarp; the doors
## close on him; the camera's light goes out; the words; the van drives off.
const OUT_AT := 10.6
const CROUCH_AT := 13.5
const TARP_AT := 16.0
const TAKEN_AT := 21.0
const LIGHT_OUT_AT := 29.0
const WORDS_AT := 33.0
const QUIET_AT := 36.0
const LEAVES_AT := 38.0
const WORDS: Array[String] = ["MAN", "BR zero four eight."]

var van: Node3D
var men: Array[Node3D] = []
var tarp: MeshInstance3D
var glow: OmniLight3D
var crossing: Node3D
var body: Node3D
var _road: RefCounted
var _path: Array[Transform3D] = []
var _clock := -1.0
var _beat := 0
var _players: Array[AnimationPlayer] = []


## Staged at `at` (the crossing) by `down` (the man on the road), the van's model from the oncoming
## van's (its own driving off).
func stage(road: RefCounted, at: Node3D, down: Node3D, player_van: Node3D) -> void:
	_road = road
	crossing = at
	body = down
	var points: PackedVector3Array = road.points
	var lying := _lying_at()
	var index := int(crossing.get("index"))
	var from := maxi(index - FROM_BELOW, 0)
	var stop := index
	for step in range(index, from, -1):
		if points[step].distance_to(lying) >= STOP_SHORT:
			stop = step
			break
	for step in range(from, stop + 1):
		var basis := Basis(Vector3.UP, road.call("heading_at", step))
		_path.append(Transform3D(basis, points[step] + basis.x * LANE + Vector3.UP * 0.02))
	van = OncomingVan.new()
	van.name = "DarkVan"
	add_child(van)
	van.call("configure", road, player_van, index, 0)
	van.set_physics_process(false)
	van.global_transform = _path[0]
	for index_man in range(2):
		var man := MAN.instantiate() as Node3D
		man.name = "AdriansMan%d" % (index_man + 1)
		add_child(man)
		man.visible = false
		var player := man.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		_players.append(player)
		men.append(man)
	tarp = MeshInstance3D.new()
	var sheet := BoxMesh.new()
	sheet.size = Vector3(1.0, 0.04, 2.0)
	tarp.mesh = sheet
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color("1f2a36")
	cloth.roughness = 0.6
	tarp.material_override = cloth
	add_child(tarp)
	tarp.global_position = lying + Vector3.UP * 0.12
	tarp.rotation.y = _path[-1].basis.get_euler().y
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
	var stop := _path[-1]
	var shelter := crossing.get_node("Shelter") as Node3D
	var lens: Vector3 = crossing.call("camera_point")
	var door := stop * Vector3(-1.4, 0.0, -1.2)
	var face := door + Vector3.UP * 1.62
	var away := (stop.origin - door).normalized()
	var high := centre + across * 55.0 + Vector3.UP * 30.0 + ahead * 15.0
	var far_down: Vector3 = _path[0].origin
	var low := stop * Vector3(-2.4, 0.35, -4.2)
	var glass := shelter.to_global(Vector3(0.4, 1.35, -1.15))
	var doors := stop * Vector3(0.9, 1.25, 4.4)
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
			"to": _look(glass + Vector3.UP * 0.05, lying + Vector3.UP * 0.3)},
		{"name": "doors", "seconds": float(SHOTS[3][1]), "fov": Vector2(30.0, 30.0),
			"exposure": 1.3, "gamma": 0.8, "from": _look(doors, stop * Vector3(0.0, 1.1, 2.8)),
			"to": _look(doors + Vector3.UP * -0.05, stop * Vector3(0.0, 1.05, 2.8))},
		{"name": "camera", "seconds": float(SHOTS[4][1]), "fov": Vector2(26.0, 24.0),
			"exposure": 1.35, "gamma": 0.78, "from": _look(lens + across * -0.9
			+ Vector3.DOWN * 0.25 + ahead * 0.3, lens), "to": _look(lens + across * -0.8
			+ Vector3.DOWN * 0.22 + ahead * 0.25, lens)},
		{"name": "phone", "seconds": float(SHOTS[5][1]), "fov": Vector2(30.0, 28.0),
			"exposure": 1.25, "gamma": 0.82, "from": _look(face - away * 0.7 + Vector3.UP * 0.12
			+ away.cross(Vector3.UP) * 0.35, face + away * 0.5 + Vector3.DOWN * 0.15),
			"to": _look(face - away * 0.62 + Vector3.UP * 0.1 + away.cross(Vector3.UP) * 0.32,
			face + away * 0.5 + Vector3.DOWN * 0.15)},
		{"name": "rise", "seconds": float(SHOTS[6][1]), "fov": Vector2(40.0, 44.0),
			"exposure": 1.35, "gamma": 0.78, "from": _look(rise, centre - ahead * 8.0),
			"to": _look(rise + across * 4.0 + Vector3.UP * 20.0, centre - ahead * 30.0)},
	]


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
		var stop := _path[-1]
		_place_man(0, stop * Vector3(-1.3, 0.0, -0.6), "Walk")
		_place_man(1, stop * Vector3(1.3, 0.0, -0.6), "Walk")
	if _beat >= 1 and _beat < 2:
		_walk_to_him(delta)
	if _beat == 1 and _clock >= CROUCH_AT:
		_beat = 2
		var lying := _lying_at()
		var side := _path[-1].basis.x
		_place_man(0, lying + side * 0.75, "Sit")
		_place_man(1, lying - side * 0.75, "Sit")
	if _beat == 2 and _clock >= TARP_AT:
		_beat = 3
		tarp.visible = true
	if _beat == 3 and _clock >= TAKEN_AT:
		_beat = 4
		tarp.visible = false
		if is_instance_valid(body):
			body.visible = false
		var stop := _path[-1]
		_place_man(0, stop * Vector3(-0.6, 0.0, 3.6), "Idle")
		_place_man(1, stop * Vector3(0.6, 0.0, 3.6), "Idle")
	if _beat == 4 and _clock >= LIGHT_OUT_AT:
		_beat = 5
		crossing.call("camera_light", false)
		men[0].visible = false
		_place_man(1, _path[-1] * Vector3(-1.4, 0.0, -1.2), "Idle")
		glow.global_position = _path[-1] * Vector3(-1.15, 1.5, -1.2)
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


## The van up the road to its stop, easing in; from LEAVES_AT off again the way it came.
func _drive() -> void:
	var share := 0.0
	if _clock < STOPS_AT:
		var t := clampf(_clock / STOPS_AT, 0.0, 1.0)
		share = 1.0 - (1.0 - t) * (1.0 - t)
	elif _clock < LEAVES_AT:
		share = 1.0
	else:
		var t := clampf((_clock - LEAVES_AT) / 6.0, 0.0, 1.0)
		share = 1.0 - t * t
	var at := share * (_path.size() - 1)
	var low := clampi(floori(at), 0, _path.size() - 1)
	var high := clampi(low + 1, 0, _path.size() - 1)
	van.global_transform = _path[low].interpolate_with(_path[high], at - low)


func _place_man(index: int, at: Vector3, clip: String) -> void:
	var man := men[index]
	man.visible = true
	man.global_position = at
	var look := _lying_at() - at
	if clip == "Idle":
		look = _path[-1].origin - at
	if Vector2(look.x, look.z).length() > 0.01:
		man.rotation.y = atan2(look.x, look.z)
	_players[index].play(clip, 0.2)


func _walk_to_him(delta: float) -> void:
	var lying := _lying_at()
	for man in men:
		var to := Vector3(lying.x - man.global_position.x, 0.0, lying.z - man.global_position.z)
		if to.length() > 0.9:
			man.global_position += to.normalized() * minf(to.length() - 0.9, 1.3 * delta)


func _lying_at() -> Vector3:
	if is_instance_valid(body) and body.has_method("hips_position"):
		return body.call("hips_position")
	return crossing.get("kerb")


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)
