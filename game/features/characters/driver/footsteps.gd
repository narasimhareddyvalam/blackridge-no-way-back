extends Node
## Ethan's footsteps (rework Plan G, task 3; C80, the author: "i need minute details like that
## alot"). Each time a foot comes down as he walks, runs, crouches along, climbs or steps out of the
## van (the foot, swung through the air faster than SWING, stops on the ground: slower than PLANT
## and its ankle by the ground; a foot swinging low late in its stride is not yet down), a step's
## sound at that foot, softer crouched, by what it comes down
## on (`surface_under`): a ground's own `surface` where it says one (gravel, grass, wood, metal); the
## van's body, metal; under a roof, dry concrete; out in the rain, wet ground. Each step a little
## different in pitch and loudness, louder running. Built by the app on the driver; it only reads
## his bones and the ground.

const ROOT := "res://features/audio/foley/"
const SURFACES: Array[String] = ["wet", "concrete", "metal", "gravel", "grass", "wood"]
const BONES: Array[String] = ["mixamorig_LeftFoot", "mixamorig_RightFoot"]
## The ankle's height over the ground with the foot down (`stair_steps.gd`'s ANKLE_UP); a foot is
## down within DOWN of it. A foot swings faster than SWING (m/s, over the ground) and is planted
## slower than PLANT.
const ANKLE_UP := 0.116
const DOWN := 0.06
const SWING := 1.0
const PLANT := 0.35
const CROUCHED_SOFTER := 6.0
## A foot moved farther than this in one frame was carried, not stepped (he was set somewhere).
const JUMP := 1.0
## A step is a swing of at least MIN_SWING seconds (a clip's blend moving a foot is not); two feet
## down within MIN_APART of each other are one footfall, the foot that did not step last heard.
const MIN_SWING := 0.12
const MIN_APART := 0.15
## How far the ground is looked for under an ankle; the layers it may be on.
const REACH := 0.7
const GROUND_LAYERS := 3
const LOUDNESS := -10.0
const RUNNING_LOUDER := 3.0
## The takes of each surface's step there may be (step_wet.wav, step_wet_2.wav, ...), one picked
## at random each step.
const TAKES := 3
## The most steps remembered (`feet`, `times`, `surfaces`), the oldest let go.
const REMEMBERED := 200

## The van, whose body rings as metal under him; how sheltered a point is, 0 to 1 (the app's).
var van: Node3D
var shelter := Callable()
var steps := 0
var feet: Array[int] = []
var times: Array[float] = []
var surfaces: Array[String] = []
var _driver: CharacterBody3D
var _skeleton: Skeleton3D
var _bones: Array[int] = []
var _swinging: Array[bool] = [false, false]
var _swung: Array[float] = [0.0, 0.0]
var _last: Array[Vector3] = [Vector3.INF, Vector3.INF]
var _last_side := -1
var _last_time := -INF
var _sounds := {}
var _players: Array[AudioStreamPlayer3D] = []
var _random := RandomNumberGenerator.new()
var _clock := 0.0
var _query := PhysicsRayQueryParameters3D.new()


## Listens to `driver`'s feet.
func setup(driver: CharacterBody3D) -> void:
	_driver = driver
	_random.seed = 4417
	for surface in SURFACES:
		var takes: Array[AudioStream] = [load(ROOT + "step_" + surface + ".wav")]
		for take in range(2, TAKES + 1):
			var path := ROOT + "step_%s_%d.wav" % [surface, take]
			if ResourceLoader.exists(path):
				takes.append(load(path))
		_sounds[surface] = takes
	for side in range(2):
		var player := AudioStreamPlayer3D.new()
		player.name = "Step%d" % side
		player.bus = "Ambience"
		player.unit_size = 2.0
		player.max_distance = 40.0
		add_child(player)
		_players.append(player)
	_query.collision_mask = GROUND_LAYERS
	_query.exclude = [driver.get_rid()]


## What a foot at `point` comes down on, given the `collider` found under it (or none) and how
## sheltered the point is, 0 to 1.
func surface_under(point: Vector3, collider: Object, covered: float) -> String:
	if collider != null and collider.has_meta("surface"):
		return String(collider.get_meta("surface"))
	if collider != null and van != null and collider is Node and (collider == van
			or van.is_ancestor_of(collider as Node)):
		return "metal"
	if covered > 0.5:
		return "concrete"
	return "wet"


func _physics_process(delta: float) -> void:
	_clock += delta
	if _driver == null or not _driver.is_visible_in_tree() or bool(_driver.get("riding")):
		_swinging = [false, false]
		_swung = [0.0, 0.0]
		_last = [Vector3.INF, Vector3.INF]
		return
	if _skeleton == null:
		var found := _driver.find_children("*", "Skeleton3D", true, false)
		if found.is_empty():
			return
		_skeleton = found[0] as Skeleton3D
		for bone in BONES:
			_bones.append(_skeleton.find_bone(bone))
	var space := _driver.get_world_3d().direct_space_state
	var down: Array = []
	for side in range(2):
		if _bones[side] < 0:
			continue
		var ankle := (_skeleton.global_transform * _skeleton.get_bone_global_pose(
			_bones[side])).origin
		_query.from = ankle + Vector3.UP * 0.3
		_query.to = ankle + Vector3.DOWN * REACH
		var hit := space.intersect_ray(_query)
		var pace := 0.0
		if _last[side] != Vector3.INF:
			var moved := Vector2(ankle.x - _last[side].x, ankle.z - _last[side].z).length()
			if moved > JUMP:
				_last[side] = ankle
				_swinging[side] = false
				_swung[side] = 0.0
				continue
			pace = moved / maxf(delta, 0.0001)
		_last[side] = ankle
		if hit.is_empty() or pace > SWING:
			if pace > SWING:
				_swinging[side] = true
				_swung[side] += delta
			continue
		var height := ankle.y - (hit["position"] as Vector3).y
		if _swinging[side] and pace < PLANT and height < ANKLE_UP + DOWN:
			if _swung[side] >= MIN_SWING:
				down.append([side, hit["position"], hit["collider"]])
			_swinging[side] = false
			_swung[side] = 0.0
	if down.size() == 2 and int(down[0][0]) == _last_side:
		down.reverse()
	if not down.is_empty() and _clock - _last_time >= MIN_APART:
		_step(int(down[0][0]), down[0][1], down[0][2])


func _step(side: int, at: Vector3, collider: Object) -> void:
	var covered := float(shelter.call(at)) if shelter.is_valid() else 0.0
	var surface := surface_under(at, collider, covered)
	_last_side = side
	_last_time = _clock
	steps += 1
	feet.append(side)
	times.append(_clock)
	surfaces.append(surface)
	if feet.size() > REMEMBERED:
		feet.pop_front()
		times.pop_front()
		surfaces.pop_front()
	var running := Vector2(_driver.velocity.x, _driver.velocity.z).length() > 3.0
	var crouched := bool(_driver.get("crouched"))
	var player := _players[side]
	player.global_position = at
	var takes: Array = _sounds.get(surface, _sounds["wet"])
	player.stream = takes[_random.randi() % takes.size()]
	player.pitch_scale = _random.randf_range(0.9, 1.1)
	player.volume_db = LOUDNESS + _random.randf_range(-1.5, 1.0) \
		+ (RUNNING_LOUDER if running else 0.0) - (CROUCHED_SOFTER if crouched else 0.0)
	player.play()
