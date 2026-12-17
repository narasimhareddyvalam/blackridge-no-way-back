extends Node3D
## The port line's freight train (rework Plan C part 4; spec §6.4 step 5: "beat a freight train to
## the port rail crossing"; §9.4: "a freight train (locomotive and wagons)"). Inbound to the port: a
## six-axle road locomotive built to an SD40-2's proportions (21 m, 3.1 m wide, 4.7 m high, plain
## dark grey, yellow safety stripes, no railroad's name, "4127" on its number boards) leading
## `wagons` 60 ft container flatcars, each a 40 ft container from the container yard's own (its
## livery and wear). `run` sets it rolling along the line, the one writer of its cars' places and of
## the crossings' warnings: each crossing warns WARN_AHEAD before its front arrives (constant warning
## time; with the crossing's 3 s and 8 s its arms are down 9 s before the train, as the US rules ask:
## lamps 20 s ahead, arms down 5 s ahead) and stops once its tail is CLEAR past. From BRAKE_FROM_X it
## brakes at DECEL to a stand in the yard. Cars more than PORTAL_HIDE inside the portal are not
## drawn (they are in the hill). Its cars are solid. The horn's long, long, short, long ends at the
## first crossing; its engine's rumble goes with it. Claude Code's make-up and numbers, drafts.

const Build = preload("res://shared/components/mesh_builder.gd")
const HORN = preload("res://features/audio/intercept/train_horn.wav")
const RUMBLE = preload("res://features/audio/intercept/train_rumble.wav")
const LOCO_LENGTH := 21.0
const CAR_LENGTH := 18.3
const BETWEEN := 0.9
const CRUISE := 13.0
const BRAKE_FROM_X := 860.0
const DECEL := 0.35
const WARN_AHEAD := 20.0
const CLEAR := 3.0
const PORTAL_HIDE := 30.0
const HORN_AHEAD := 10.0
const HALF_WIDTH := 1.55
## Container kinds a flatcar may carry (the container yard's), high cubes in HIGH_CUBES of them.
const HIGH_CUBES := 0.6
const BODY := Color(0.16, 0.18, 0.2)
const SAFETY := Color(0.86, 0.68, 0.08)

## The flatcars' paint, shared by every one (frame, running gear, wheels).
static var _flat_paint: Array = []

var line: Node3D
var cars: Array[Node3D] = []
var front_along := 0.0
var speed := 0.0
var rolling := false
var _offsets: Array[float] = []
var _halves: Array[float] = []
var _length := 0.0
var _horned := false
var _horn: AudioStreamPlayer3D
var _rumble: AudioStreamPlayer3D


## The train for `port_line`, `wagons` flatcars long, its containers from `yard` (container_yard.gd)
## by `seed`; standing out of sight in the tunnel until `run`.
func setup(port_line: Node3D, yard: Node3D, wagons: int, seed: int) -> void:
	line = port_line
	var draw := RandomNumberGenerator.new()
	draw.seed = seed
	var loco := _car("Locomotive", LOCO_LENGTH, Vector3(3.1, 4.7, LOCO_LENGTH))
	_locomotive(loco)
	_add(loco, LOCO_LENGTH)
	for index in range(wagons):
		var flat := _car("Flatcar%d" % (index + 1), CAR_LENGTH, Vector3(2.9, 4.15, CAR_LENGTH))
		build_flatcar(flat, yard, draw)
		_add(flat, CAR_LENGTH)
	_horn = AudioStreamPlayer3D.new()
	_horn.stream = HORN
	_horn.unit_size = 40.0
	_horn.max_distance = 900.0
	_horn.position = Vector3(0.0, 4.9, -5.6)
	loco.add_child(_horn)
	_rumble = AudioStreamPlayer3D.new()
	var looped := RUMBLE.duplicate() as AudioStreamWAV
	looped.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looped.loop_begin = 0
	looped.loop_end = roundi(looped.get_length() * looped.mix_rate)
	_rumble.stream = looped
	_rumble.unit_size = 14.0
	_rumble.max_distance = 500.0
	_rumble.position = Vector3(0.0, 2.5, 2.0)
	loco.add_child(_rumble)
	clear()


## Rolling, its front `along` metres down the line at `metres_per_second`.
func run(along: float, metres_per_second: float) -> void:
	front_along = along
	speed = metres_per_second
	rolling = true
	_horned = false
	for car in cars:
		(car as CollisionObject3D).collision_layer = 1
	_place()
	_rumble.play()


## Gone: back out of sight in the tunnel, still, every warning it gave off.
func clear() -> void:
	rolling = false
	speed = 0.0
	front_along = 0.0
	for car in cars:
		(car as CollisionObject3D).collision_layer = 0
	_place()
	if _rumble != null:
		_rumble.stop()
	if _horn != null:
		_horn.stop()
	if line != null:
		for index in range((line.get("CROSSINGS") as Array).size()):
			line.call("set_warning", index, false)


## Stopped where it is at once (the van struck: the race lost); its warnings left as they are.
func halt() -> void:
	rolling = false
	speed = 0.0
	if _rumble != null:
		_rumble.stop()


func tail_along() -> float:
	return front_along - _length


## Whether `at` lies within the train's body: along it between its tail and front, and within its
## half width and `margin` of the line.
func occupies(at: Vector3, margin: float) -> bool:
	if not rolling and front_along <= 0.01:
		return false
	var along := float(line.call("along_of", at.x))
	var off := absf(at.z - float(line.get("LINE_Z")))
	return along >= tail_along() - margin and along <= front_along + margin \
		and off <= HALF_WIDTH + margin


func _physics_process(delta: float) -> void:
	if not rolling:
		return
	var front_x := (line.call("point_at", front_along) as Vector3).x
	if front_x >= BRAKE_FROM_X:
		speed = maxf(speed - DECEL * delta, 0.0)
	front_along += speed * delta
	_place()
	_warn()
	if not _horned and speed > 0.1:
		var first: float = (line.get("CROSSINGS") as Array)[0]
		var ahead := float(line.call("along_of", first)) - front_along
		if ahead > 0.0 and ahead / speed <= HORN_AHEAD:
			_horned = true
			_horn.play()
	_rumble.pitch_scale = 0.85 + 0.2 * speed / CRUISE
	if speed <= 0.0:
		rolling = false
		_rumble.stop()
		_warn()


func _warn() -> void:
	var crossings: Array = line.get("CROSSINGS")
	for index in range(crossings.size()):
		var at := float(line.call("along_of", float(crossings[index])))
		var cleared := tail_along() > at + CLEAR
		var coming := front_along <= at and speed > 0.1 and (at - front_along) / speed <= WARN_AHEAD
		var on_it := front_along > at and not cleared
		if coming or on_it:
			line.call("set_warning", index, true)
		elif cleared or not rolling:
			line.call("set_warning", index, false)


func _place() -> void:
	if line == null:
		return
	var portal := float(line.call("along_of", float(line.get("PORTAL_X"))))
	for index in range(cars.size()):
		var middle := front_along - _offsets[index]
		var at: Vector3 = line.call("point_at", middle)
		cars[index].global_transform = Transform3D(Basis.looking_at(Vector3.RIGHT, Vector3.UP), at)
		cars[index].visible = middle + _halves[index] > portal - PORTAL_HIDE


func _add(car: Node3D, length: float) -> void:
	var offset := length / 2.0 if cars.is_empty() else _length + BETWEEN + length / 2.0
	_offsets.append(offset)
	_halves.append(length / 2.0)
	_length = offset + length / 2.0
	cars.append(car)


## A car, solid, `size` its body (width, height, length), its local -z ahead, its origin on the
## rails' top.
func _car(label: String, length: float, size: Vector3) -> AnimatableBody3D:
	var car := AnimatableBody3D.new()
	car.name = label
	car.sync_to_physics = true
	car.collision_layer = 0
	car.collision_mask = 0
	add_child(car)
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, size.y - 0.3, length)
	var solid := CollisionShape3D.new()
	solid.shape = shape
	solid.position = Vector3(0.0, 0.3 + (size.y - 0.3) / 2.0, 0.0)
	car.add_child(solid)
	return car


func _locomotive(loco: Node3D) -> void:
	var body := Build.material(BODY, 0.55)
	var dark := Build.material(Color(0.05, 0.05, 0.06), 0.8)
	var safety := Build.material(SAFETY, 0.6)
	var glass := Build.material(Color(0.03, 0.05, 0.07), 0.15)
	var steel := Build.material(Color(0.22, 0.22, 0.23), 0.5)
	steel.metallic = 0.6
	var front := -LOCO_LENGTH / 2.0
	Build.box(loco, Vector3(0.0, 1.55, 0.0), Vector3(3.1, 0.35, 20.2), body)
	for side in [-1.0, 1.0]:
		Build.box(loco, Vector3(side * 1.52, 1.72, 0.0), Vector3(0.06, 0.06, 20.0), safety)
		for post in range(9):
			Build.box(loco, Vector3(side * 1.5, 2.25, -9.0 + post * 2.25), Vector3(0.04, 1.0,
				0.04), safety)
		Build.box(loco, Vector3(side * 1.5, 2.75, 0.0), Vector3(0.04, 0.04, 19.0), safety)
	Build.box(loco, Vector3(0.0, 0.95, 0.0), Vector3(2.6, 1.0, 7.0), dark)
	for end in [-6.6, 6.6]:
		Build.box(loco, Vector3(0.0, 0.62, end), Vector3(2.7, 0.75, 4.1), dark)
		for axle in [-1.4, 0.0, 1.4]:
			for side in [-1.0, 1.0]:
				var wheel := Build.cylinder(loco, Vector3(side * 0.82, 0.53, end + axle), 0.53,
					0.14, steel)
				wheel.rotation.z = PI / 2.0
	Build.box(loco, Vector3(0.0, 2.35, front + 1.55), Vector3(2.3, 1.25, 2.0), body)
	Build.box(loco, Vector3(0.0, 3.17, front + 4.25), Vector3(3.0, 2.9, 3.4), body)
	Build.box(loco, Vector3(0.0, 3.9, front + 2.53), Vector3(2.6, 0.9, 0.04), glass)
	for side in [-1.0, 1.0]:
		Build.box(loco, Vector3(side * 1.51, 3.9, front + 4.4), Vector3(0.04, 0.85, 2.0), glass)
	Build.box(loco, Vector3(0.0, 3.1, front + 13.0), Vector3(2.6, 2.75, 13.8), body)
	for fan in range(3):
		var top := Build.cylinder(loco, Vector3(0.0, 4.5, front + 15.6 + fan * 1.6), 0.6, 0.06,
			dark)
		top.name = "RadiatorFan"
	Build.box(loco, Vector3(0.0, 4.6, front + 9.6), Vector3(0.5, 0.35, 0.9), dark)
	Build.box(loco, Vector3(0.0, 4.75, front + 4.9), Vector3(0.5, 0.2, 0.3), dark)
	for end in [front + 0.15, -front - 0.15]:
		Build.box(loco, Vector3(0.0, 1.05, end), Vector3(3.0, 0.7, 0.3), safety)
	var headlight := SpotLight3D.new()
	headlight.name = "Headlight"
	headlight.light_color = Color(1.0, 0.93, 0.8)
	headlight.light_energy = 12.0
	headlight.spot_range = 120.0
	headlight.spot_angle = 14.0
	headlight.shadow_enabled = false
	headlight.position = Vector3(0.0, 3.05, front + 0.5)
	loco.add_child(headlight)
	Build.cylinder(loco, Vector3(0.0, 3.05, front + 0.53), 0.16, 0.04,
		Build.luminous(Color(1.0, 0.95, 0.85), 6.0)).rotation.x = PI / 2.0
	for side in [-1.0, 1.0]:
		var ditch := SpotLight3D.new()
		ditch.name = "DitchLight"
		ditch.light_color = Color(1.0, 0.93, 0.8)
		ditch.light_energy = 5.0
		ditch.spot_range = 40.0
		ditch.spot_angle = 24.0
		ditch.shadow_enabled = false
		ditch.position = Vector3(side * 1.1, 1.45, front - 0.05)
		ditch.rotation.y = -side * 0.12
		loco.add_child(ditch)
		Build.cylinder(loco, Vector3(side * 1.1, 1.45, front - 0.02), 0.11, 0.04,
			Build.luminous(Color(1.0, 0.95, 0.85), 5.0)).rotation.x = PI / 2.0
	var number := Build.text(loco, "4127", Vector3(0.0, 2.85, front + 0.53), 28,
		Color(0.95, 0.95, 0.9))
	number.rotation.y = PI
	number.name = "NumberBoard"


## A 60 ft container flatcar on `car`: deck, sills, two two-axle trucks, couplers, and a 40 ft
## container from `yard` (one of its painted boxes, a high cube or not by `draw`).
static func build_flatcar(car: Node3D, yard: Node3D, draw: RandomNumberGenerator) -> void:
	if _flat_paint.is_empty():
		_flat_paint = [Build.material(Color(0.24, 0.17, 0.12), 0.75),
			Build.material(Color(0.05, 0.05, 0.06), 0.8), Build.material(Color(0.22, 0.22, 0.23),
			0.5)]
		(_flat_paint[2] as StandardMaterial3D).metallic = 0.6
	var frame: Material = _flat_paint[0]
	var dark: Material = _flat_paint[1]
	var steel: Material = _flat_paint[2]
	Build.box(car, Vector3(0.0, 1.0, 0.0), Vector3(2.9, 0.22, CAR_LENGTH - 0.4), frame)
	Build.box(car, Vector3(0.0, 0.78, 0.0), Vector3(0.6, 0.3, CAR_LENGTH - 1.2), dark)
	for end in [-7.0, 7.0]:
		Build.box(car, Vector3(0.0, 0.5, end), Vector3(2.5, 0.55, 2.7), dark)
		for axle in [-0.9, 0.9]:
			for side in [-1.0, 1.0]:
				var wheel := Build.cylinder(car, Vector3(side * 0.8, 0.42, end + axle), 0.42,
					0.13, steel)
				wheel.rotation.z = PI / 2.0
	for end in [-CAR_LENGTH / 2.0 + 0.1, CAR_LENGTH / 2.0 - 0.1]:
		Build.box(car, Vector3(0.0, 0.85, end), Vector3(0.3, 0.25, 0.5), dark)
	if yard == null:
		return
	var kind := "Container40HC" if draw.randf() < HIGH_CUBES else "Container40"
	var stand := StaticBody3D.new()
	var base := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0.0, 1.11, 0.0))
	yard.call("stack", car, stand, [[kind, base, 1]], draw.randi() % 100000)
	stand.free()
