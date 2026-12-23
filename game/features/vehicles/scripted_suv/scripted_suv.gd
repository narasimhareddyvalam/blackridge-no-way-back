extends AnimatableBody3D
## A scripted black SUV (Mission 3, #359; its look the author's word, 2026-12-20: "download the
## cars from internet, nice looking large suvs realistic cars"): "2021 Cadillac Escalade" by
## David_Holiday (Sketchfab, CC BY 4.0), converted by tools/art/convert_suv.py to GM's size
## (5.382 m long, 2.059 m wide without its mirrors, 1.948 m high, wheelbase 3.071 m), painted
## black, its windows tinted. It drives the points it is given at a set speed, turning to its way
## as it goes, solid to the van (the body moves it, so the van is pushed or stopped as by a real
## car; the box is the body's, mirrors aside); its headlights (low beams, as the van's) and tail
## lamps light when `set_lights` says, the model's own lamps glowing (HeadLampLeft/Right,
## TailLampLeft/Right): the beams start inside the head lamps, the red lights inside the tail
## lamps (measured from the model). The node faces its -Z, as Godot's vehicles do. Hidden, it is
## not solid (the convoy waits hidden on the coastal road, #448).

const MODEL = preload("res://features/vehicles/scripted_suv/art/escalade/escalade.glb")
const RoadSound = preload("res://shared/components/road_sound.gd")
const SIZE := Vector3(2.09, 1.97, 5.382)
const HEADLIGHT_AT := Vector3(0.76, 1.1, -2.5)
const TAIL_AT := Vector3(0.8, 1.35, 2.42)
const HEADLIGHT_ENERGY := 6.0
const HEADLIGHT_REACH := 45.0
## High beams (a chase): their reach and strength.
const HIGH_REACH := 90.0
const HIGH_ENERGY := 9.0
const TURN_RATE := 1.6
## The model's lamps, lit by `set_lights`.
const HEAD_LAMPS: Array[String] = ["HeadLampLeft", "HeadLampRight"]
const TAIL_LAMPS: Array[String] = ["TailLampLeft", "TailLampRight"]
const TAIL_RED := Color(1.0, 0.04, 0.02)
const HEAD_WHITE := Color(1.0, 0.95, 0.86)

var model_path := MODEL.resource_path
var lights_on := false
var high_beams := false
var speed := 0.0
var route: Array[Vector3] = []
var _leg := 0
var _headlights: Array[SpotLight3D] = []
var _tails: Array[OmniLight3D] = []
var _tail_glass: StandardMaterial3D
var _head_glass: StandardMaterial3D
var _head_lamps: Array[MeshInstance3D] = []
var _tail_lamps: Array[MeshInstance3D] = []
var _collision: CollisionShape3D


func _ready() -> void:
	sync_to_physics = false
	var road := RoadSound.new()
	road.name = "RoadSound"
	add_child(road)
	road.position = Vector3(0.0, 0.8, -1.5)
	var model := MODEL.instantiate() as Node3D
	model.name = "Model"
	add_child(model)
	var shape := BoxShape3D.new()
	shape.size = SIZE
	_collision = CollisionShape3D.new()
	_collision.shape = shape
	_collision.position = Vector3(0.0, SIZE.y / 2.0, 0.0)
	_collision.disabled = not is_visible_in_tree()
	add_child(_collision)
	visibility_changed.connect(_on_visibility_changed)
	for side in [-1.0, 1.0]:
		var beam := SpotLight3D.new()
		beam.light_color = Color(1.0, 0.95, 0.86)
		beam.spot_range = HEADLIGHT_REACH
		beam.spot_angle = 32.0
		beam.spot_attenuation = 1.2
		add_child(beam)
		beam.position = Vector3(HEADLIGHT_AT.x * side, HEADLIGHT_AT.y, HEADLIGHT_AT.z)
		beam.rotation.x = deg_to_rad(-4.0)
		_headlights.append(beam)
		var tail := OmniLight3D.new()
		tail.light_color = Color(1.0, 0.06, 0.04)
		tail.omni_range = 2.5
		add_child(tail)
		tail.position = Vector3(TAIL_AT.x * side, TAIL_AT.y, TAIL_AT.z)
		_tails.append(tail)
	_tail_glass = _glass(Color(0.28, 0.02, 0.02), TAIL_RED, 3.0)
	_head_glass = _glass(Color(0.55, 0.56, 0.58), HEAD_WHITE, 6.0)
	for named in HEAD_LAMPS:
		_head_lamps.append(model.get_node(named) as MeshInstance3D)
	for named in TAIL_LAMPS:
		_tail_lamps.append(model.get_node(named) as MeshInstance3D)
	set_lights(false)


## A lamp's glass lit: its colour, and its glow's colour and strength.
func _glass(colour: Color, glow: Color, strength: float) -> StandardMaterial3D:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = colour
	glass.roughness = 0.15
	glass.emission_enabled = true
	glass.emission = glow
	glass.emission_energy_multiplier = strength
	return glass


func set_lights(on: bool) -> void:
	lights_on = on
	for beam in _headlights:
		beam.light_energy = (HIGH_ENERGY if high_beams else HEADLIGHT_ENERGY) if on else 0.0
		beam.visible = on
	for tail in _tails:
		tail.light_energy = 0.6 if on else 0.0
	for lamp in _head_lamps:
		lamp.material_override = _head_glass if on else null
	for lamp in _tail_lamps:
		lamp.material_override = _tail_glass if on else null


## Its headlights on high beam (a chase's, lighting far up the road) or back on low.
func set_high(on: bool) -> void:
	high_beams = on
	for beam in _headlights:
		beam.spot_range = HIGH_REACH if on else HEADLIGHT_REACH
		beam.rotation.x = deg_to_rad(-1.0 if on else -4.0)
		beam.light_energy = (HIGH_ENERGY if on else HEADLIGHT_ENERGY) if lights_on else 0.0


## Drives `points` at `metres_per_second`, from where it stands.
func drive(points: Array[Vector3], metres_per_second: float) -> void:
	route = points
	speed = metres_per_second
	_leg = 0


func arrived() -> bool:
	return route.is_empty() or _leg >= route.size()


func _on_visibility_changed() -> void:
	_collision.set_deferred("disabled", not is_visible_in_tree())


## Stands it at `at` at once (a reset's). Its route is let go, not cleared: the routes it is
## given are often constants, which are read-only.
func place(at: Transform3D) -> void:
	route = []
	_leg = 0
	global_transform = at


func _physics_process(delta: float) -> void:
	if arrived():
		return
	var target := route[_leg]
	var to := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	if to.length() < 0.3:
		_leg += 1
		return
	var wanted := atan2(-to.x, -to.z)
	var yaw := global_rotation.y
	yaw += clampf(wrapf(wanted - yaw, -PI, PI), -TURN_RATE * delta, TURN_RATE * delta)
	var step := minf(speed * delta, to.length())
	global_transform = Transform3D(Basis(Vector3.UP, yaw), global_position + to.normalized()
		* step)
