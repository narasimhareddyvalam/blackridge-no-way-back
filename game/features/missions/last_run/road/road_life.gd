extends Node3D
## Life along the drive Lily was promised (rework Plan G; C81, the author: "cars should drive by,
## traffic should be there etc all those things ... add props more props, i want realistic things.
## create props if you want to add in blender"). Built by `epilogue_drive.gd` beside its road and
## stepped by it while the drive plays; each prop named by its kind and a number (Barn1, Bale7...).
## - Traffic the other way (`cars`): sedans in everyday paints, box trucks, white vans and semis
##   with their trailers, out of the haze ahead every few seconds once the van is out on the open
##   road, at a country road's speeds, each one's engine heard as it passes (a looping 3D sound
##   whose pitch drops as it goes by). Each keeps STOP_GAP behind whatever is in its lane ahead (the
##   vehicle before it, or the van when the van is on the wrong side, braking for the van's own
##   approach too), never comes within MIN_GAP of the van, stops short and waits, and goes on when
##   the way clears; it eases out round a car parked on its side. The van stops short of any of
##   them and of the parked cars (`blocks`).
## - Two farms on the open road, each a farmhouse (the family's house built again, C82, in a farm's
##   paint) with its gravel drive through a gap in the fence (`gates`) and its mailbox at the road,
##   a red barn built for the game (`tools/art/build_farm.py`), the first a silo, hay bales; fields
##   of young corn and cut hay (`crop_rows.gdshader`); the road's signs; forested hills along the
##   horizon (`forested_hills.gdshader`); a wide ground under all of it. The trees keep off the
##   farms and the fields (`kept_clear`).

const HOUSE = preload("res://features/missions/last_run/art/house/built_house.glb")
const HouseLook = preload("res://features/missions/last_run/house/house_look.gd")
const BARN = preload("res://features/missions/last_run/art/farm/barn.glb")
const SILO = preload("res://features/missions/last_run/art/farm/silo.glb")
const MAILBOX = preload("res://features/missions/last_run/art/home/home_mailbox.glb")
const CROPS = preload("crop_rows.gdshader")
const HILLS = preload("forested_hills.gdshader")
const SEDAN = preload("res://features/environments/industrial_loop/art/town/sedan.glb")
const BOX_TRUCK = preload("res://features/environments/industrial_loop/art/depot/box_truck.glb")
const TRACTOR = preload("res://features/environments/industrial_loop/art/depot/tractor_1980.glb")
const TRAILER = preload("res://features/environments/industrial_loop/art/depot/trailer_dryvan.glb")
const VAN = preload("res://features/vehicles/freight_van/art/iveco/iveco_exterior.glb")
const ENGINE = preload("res://features/audio/first_drive/engine.wav")
const GRAVEL = preload("res://features/environments/industrial_loop/polyhaven/textures/"
	+ "leaf_scattered_gravel/leaf_scattered_gravel_diff_2k.jpg")
const LETTERING = preload("res://features/ui/driving_hud/fonts/barlow_condensed_semibold.ttf")
## The other lane's middle from the road's; the gap a car leaves before what stands in its lane,
## and the least gap the van keeps to a car ahead of it; the van's half length and half width.
const LANE := 1.9
const STOP_GAP := 6.0
const MIN_GAP := 1.0
const VAN_GAP := 1.5
const VAN_HALF := 2.95
const VAN_HALF_WIDE := 1.0
## Where the traffic starts ahead of the van and leaves behind it; the first one's wait and the
## waits between; how hard they brake and how they gather speed.
const AHEAD := 260.0
const BEHIND := 80.0
const FIRST := 2.0
const EVERY := Vector2(5.0, 11.0)
const BRAKE_HARD := 6.5
const GATHER := 2.2
## How far a passing engine is heard (past where the traffic starts); how fast a car eases out
## round a parked car, and the room it leaves it.
const HEARD_TO := 320.0
const EASE := 1.5
const PARKED_ROOM := 0.25
## The kinds: [half length, half width, slowest and fastest cruise (m/s), engine pitch, share].
const SEDAN_KIND := 0
const KINDS: Array = [[2.5, 0.92, Vector2(15.0, 20.0), 1.7, 0.45], [3.01, 1.14,
	Vector2(13.0, 17.0), 1.1, 0.15], [2.95, 1.0, Vector2(14.0, 19.0), 1.35, 0.2],
	[9.9, 1.3, Vector2(13.0, 16.0), 0.8, 0.2]]
const PAINTS: Array[Color] = [Color(0.55, 0.08, 0.07), Color(0.12, 0.18, 0.32),
	Color(0.62, 0.63, 0.62), Color(0.18, 0.28, 0.2), Color(0.75, 0.7, 0.58), Color(0.9, 0.9, 0.88)]
## The semi as the yard couples it (`yard_vehicles.gd`): the trailer's kingpin and rear axle, the
## tractor's fifth wheel; the pair's middle from the tractor's.
const KINGPIN := Vector3(0.0, 1.21, 5.95)
const REAR_AXLE := -4.9
const FIFTH_WHEEL := Vector3(0.0, 1.11, -2.7)
const SEMI_MIDDLE := -5.63
const VAN_PLACE := Vector3(0.0, 0.0, 0.5)
const VAN_TYRE := 0.359
const VAN_WHEELS: Array[String] = ["WheelFrontLeft", "WheelFrontRight", "WheelRearLeft",
	"WheelRearRight"]
## The farms: [the house's place along the road, its side (-1 north, 1 south), its distance from
## the road's middle, its paint; the barn's place (x, distance), a silo's (x, distance) or none].
const FARMS: Array = [
	[250.0, -1.0, 40.0, {"siding": Color(0.92, 0.91, 0.87), "trim": Color(0.95, 0.94, 0.9),
		"roof": Color(0.16, 0.22, 0.17), "door": Color(0.2, 0.3, 0.22),
		"shutters": Color(0.18, 0.26, 0.2)}, Vector2(214.0, 62.0), Vector2(232.0, 72.0)],
	[480.0, 1.0, 42.0, {"siding": Color(0.88, 0.8, 0.55), "trim": Color(0.95, 0.94, 0.9),
		"roof": Color(0.2, 0.19, 0.19), "door": Color(0.5, 0.1, 0.08),
		"shutters": Color(0.95, 0.95, 0.92)}, Vector2(515.0, 64.0), Vector2.ZERO],
]
## Where a built house's garage door stands along its front, from its origin.
const GARAGE_FROM_ORIGIN := -9.5
## The road's shoulders end this far from its middle; the fence stands at FENCE.
const SHOULDER_OUT := 5.25
const FENCE := 11.0
## The fields: [x from, x to, side, from the road's middle, depth, kind (0 corn across the road,
## 1 cut hay along it, 2 corn along it)].
const FIELDS: Array = [[280.0, 440.0, -1.0, 13.0, 137.0, 0], [150.0, 410.0, 1.0, 13.0, 137.0, 1],
	[545.0, 690.0, 1.0, 13.0, 127.0, 2], [470.0, 660.0, -1.0, 13.0, 107.0, 0]]

var cars: Array[Node3D] = []
## The cars parked beside the street (x, z), which the traffic passes and the van stops short of.
var parked: Array[Rect2] = []
var _road_z := 0.0
var _road_from := 0.0
var _engine_loop: AudioStreamWAV
var _road_end := 0.0
var _next_in := FIRST
var _random := RandomNumberGenerator.new()
var _traffic: Node3D
var _counts := {}
var _kept: Array[Rect2] = []
var _gates := {-1.0: [], 1.0: []}
var _van_at := Vector3.ZERO
## The sedans' paints, made once and shared, so none goes with a car that leaves.
var _paints: Array[StandardMaterial3D] = []


## One vehicle of the traffic: its speed, the speed it keeps when the way is clear, its size, and
## the wheels it turns (the vans').
class Vehicle extends Node3D:
	var speed := 0.0
	var cruise := 15.0
	var half_length := 2.5
	var half_width := 0.92
	var wheels: Array[Node3D] = []


## Builds the farms, fields, signs and hills along the road from `road_from` to `road_end` at
## `road_z`.
func build(road_z: float, road_from: float, road_end: float) -> void:
	_road_z = road_z
	_road_from = road_from
	_road_end = road_end
	_random.seed = 81024
	_engine_loop = looped(ENGINE)
	_traffic = Node3D.new()
	_traffic.name = "Traffic"
	add_child(_traffic)
	for colour in PAINTS:
		var paint := StandardMaterial3D.new()
		paint.albedo_color = colour
		paint.metallic = 0.5
		paint.roughness = 0.32
		_paints.append(paint)
	_ground()
	for farm: Array in FARMS:
		_farm(farm)
	for field: Array in FIELDS:
		_field(field)
	_signs()
	_hills()
	_van_at = Vector3(road_from, 0.0, road_z + LANE)


## The places the road's tree stands keep clear of (x, z), the farms and fields.
func kept_clear() -> Array[Rect2]:
	return _kept


## The gaps in the road's fences for the farms' drives: side (-1 north, 1 south) to the x ranges.
func gates() -> Dictionary:
	return _gates


## A WAV made to loop from its start to its end (the engines' own files play once).
static func looped(source: AudioStreamWAV) -> AudioStreamWAV:
	var stream := source.duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	return stream


## Runs the traffic for `delta` seconds round `van`, moving at `velocity`.
func step(delta: float, van: Node3D, velocity := Vector3.ZERO) -> void:
	_van_at = van.position
	_next_in -= delta
	if _next_in <= 0.0:
		_next_in = _random.randf_range(EVERY.x, EVERY.y)
		if _van_at.x >= _road_from and _van_at.x + AHEAD < _road_end + 40.0:
			send(_pick_kind(), AHEAD)
	cars.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.x < b.position.x)
	var closing := maxf(0.0, velocity.x)
	for index in range(cars.size()):
		var car := cars[index] as Vehicle
		var front := car.position.x - car.half_length
		var room := INF
		if index > 0:
			var before := cars[index - 1] as Vehicle
			room = front - (before.position.x + before.half_length)
		var to_van := INF
		if _van_at.x < car.position.x \
				and absf(_van_at.z - car.position.z) < VAN_HALF_WIDE + car.half_width + 0.3:
			to_van = front - (_van_at.x + VAN_HALF)
			var meeting := closing * car.speed / BRAKE_HARD
			room = minf(room, to_van - meeting)
		var want := minf(car.cruise, sqrt(maxf(0.0, 2.0 * BRAKE_HARD * (room - STOP_GAP))))
		if want < car.speed:
			car.speed = maxf(want, car.speed - BRAKE_HARD * 1.5 * delta)
		else:
			car.speed = minf(want, car.speed + GATHER * delta)
		var move := car.speed * delta
		if to_van < INF:
			move = minf(move, maxf(0.0, to_van - MIN_GAP))
			if move < car.speed * delta:
				car.speed = move / maxf(delta, 0.0001)
		car.position.x -= move
		car.position.z = move_toward(car.position.z, _lane_for(car), EASE * delta)
		for wheel: Node3D in car.wheels:
			wheel.rotation.x -= car.speed / VAN_TYRE * delta
	for car: Node3D in cars.duplicate():
		if car.position.x < _van_at.x - BEHIND:
			cars.erase(car)
			car.queue_free()


## Where a car keeps across the road: its lane, eased out toward the middle round a car parked on
## its side beside it.
func _lane_for(car: Vehicle) -> float:
	var keep := _road_z - LANE
	for rect in parked:
		if rect.get_center().y < _road_z and absf(rect.get_center().x - car.position.x) \
				< rect.size.x / 2.0 + car.half_length + 8.0:
			keep = maxf(keep, rect.end.y + car.half_width + PARKED_ROOM)
	return keep


## Whether the van at `at`, going `ahead` (backing up, it points behind), would come within VAN_GAP
## of a vehicle before it, or touch a parked car.
func blocks(at: Vector3, ahead: Vector3) -> bool:
	var side := Vector3(-ahead.z, 0.0, ahead.x) * VAN_HALF_WIDE
	for corner: Vector3 in [at + ahead * (VAN_HALF + 0.3) + side, at + ahead * (VAN_HALF + 0.3)
			- side, at + ahead * (VAN_HALF + 0.3), at + side, at - side]:
		for rect in parked:
			if rect.grow(0.2).has_point(Vector2(corner.x, corner.z)):
				return true
	for node: Node3D in cars:
		var car := node as Vehicle
		var offset := car.position - at
		var along := offset.dot(ahead)
		var across := (offset - ahead * along).length()
		if along > 0.0 and across < car.half_width + VAN_HALF_WIDE + 0.1 \
				and along - car.half_length - VAN_HALF < VAN_GAP:
			return true
	return false


## A vehicle of `kind` coming the other way, `ahead` metres before the van, at its cruising speed.
func send(kind: int, ahead: float) -> Node3D:
	var spec: Array = KINDS[kind]
	var car := Vehicle.new()
	car.name = _next("Car")
	car.half_length = spec[0]
	car.half_width = spec[1]
	var cruise: Vector2 = spec[2]
	car.cruise = _random.randf_range(cruise.x, cruise.y)
	car.speed = car.cruise
	_traffic.add_child(car)
	car.position = Vector3(_van_at.x + ahead, 0.0, _road_z - LANE)
	match kind:
		0:
			_dress_sedan(car)
		1:
			_model(car, BOX_TRUCK, Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3.ZERO))
		2:
			var van := _model(car, VAN, Transform3D(Basis(Vector3.UP, PI / 2.0),
				Basis(Vector3.UP, PI / 2.0) * VAN_PLACE))
			for wheel in VAN_WHEELS:
				var part := van.get_node_or_null(wheel) as Node3D
				if part != null:
					car.wheels.append(part)
		3:
			_semi(car)
	var engine := AudioStreamPlayer3D.new()
	engine.stream = _engine_loop
	engine.pitch_scale = float(spec[3]) * _random.randf_range(0.92, 1.08)
	engine.unit_size = 7.0
	engine.max_distance = HEARD_TO
	engine.volume_db = 2.0 if kind == 3 else -2.0
	engine.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_IDLE_STEP
	car.add_child(engine)
	engine.position = Vector3(0.0, 0.8, 0.0)
	engine.play(_random.randf_range(0.0, 1.0))
	cars.append(car)
	return car


func _pick_kind() -> int:
	var roll := _random.randf()
	for kind in range(KINDS.size()):
		roll -= float(KINDS[kind][4])
		if roll <= 0.0:
			return kind
	return SEDAN_KIND


func _model(car: Node3D, scene: PackedScene, place: Transform3D) -> Node3D:
	var model := scene.instantiate() as Node3D
	car.add_child(model)
	model.transform = place
	return model


func _dress_sedan(car: Node3D) -> void:
	var model := _model(car, SEDAN, Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3.ZERO))
	var paint := _paints[_random.randi() % _paints.size()]
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for index in range(mesh.mesh.get_surface_count()):
			var own := mesh.mesh.surface_get_material(index)
			if own != null and own.resource_name.begins_with("Fairheaven_LT80_Body"):
				mesh.set_surface_override_material(index, paint)


## The 1980 tractor with its dry van coupled behind, the trailer's nose on the fifth wheel and
## tipped about its rear axle as the yard couples them; the pair's middle at the vehicle's.
func _semi(car: Node3D) -> void:
	var turn := Basis(Vector3.UP, -PI / 2.0)
	var tractor_at := Vector3(0.0, 0.0, -SEMI_MIDDLE)
	_model(car, TRACTOR, Transform3D(turn, turn * tractor_at))
	var standing := tractor_at + FIFTH_WHEEL - KINGPIN
	standing.y = 0.0
	var axle := standing + Vector3(0.0, 0.0, REAR_AXLE)
	var pitch := atan((KINGPIN.y - FIFTH_WHEEL.y) / (KINGPIN.z - REAR_AXLE))
	var tipped := Basis(Vector3.RIGHT, pitch)
	var trailer_at := axle + tipped * (standing - axle)
	var trailer := _model(car, TRAILER, Transform3D(turn * tipped, turn * trailer_at))
	var gear := trailer.find_child("LandingGear", true, false) as Node3D
	if gear != null:
		gear.position.y += 0.28


func _next(kind: String) -> String:
	_counts[kind] = int(_counts.get(kind, 0)) + 1
	return "%s%d" % [kind, _counts[kind]]


func _place(kind: String, node: Node3D, at: Vector3, turn: float) -> Node3D:
	node.name = _next(kind)
	add_child(node)
	node.position = at
	node.rotation.y = turn
	return node


func _slab(kind: String, centre: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	var slab := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	slab.mesh = mesh
	slab.material_override = surface
	_place(kind, slab, centre, 0.0)
	return slab


## The ground under the farms, the fields and the hills, past the road's own grass.
func _ground() -> void:
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.3, 0.38, 0.19)
	grass.roughness = 1.0
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(5200.0, 5200.0)
	ground.mesh = plane
	ground.material_override = grass
	ground.name = "Ground"
	add_child(ground)
	ground.position = Vector3(400.0, -0.08, _road_z)


## A farm: its house facing the road, its gravel drive from the shoulder to its garage through a
## gap in the fence, its mailbox at the drive's end, its barn and silo, and hay bales.
func _farm(farm: Array) -> void:
	var x: float = farm[0]
	var side: float = farm[1]
	var away: float = farm[2]
	var turn := PI if side < 0.0 else 0.0
	var house := _place("Farmhouse", HOUSE.instantiate() as Node3D, Vector3(x, 0.0, _road_z
		+ side * away), turn)
	HouseLook.dress(house, farm[3])
	var garage_x := x - GARAGE_FROM_ORIGIN if side < 0.0 else x + GARAGE_FROM_ORIGIN
	var garage_front := away + 0.5
	var gravel := StandardMaterial3D.new()
	gravel.albedo_texture = GRAVEL
	gravel.uv1_triplanar = true
	gravel.uv1_scale = Vector3(0.4, 0.4, 0.4)
	gravel.albedo_color = Color(0.9, 0.88, 0.82)
	gravel.roughness = 1.0
	var length := garage_front - SHOULDER_OUT
	_slab("Drive", Vector3(garage_x, 0.012, _road_z + side * (SHOULDER_OUT + length / 2.0)),
		Vector3(3.6, 0.02, length), gravel)
	(_gates[side] as Array).append(Vector2(garage_x - 2.3, garage_x + 2.3))
	_place("Mailbox", MAILBOX.instantiate() as Node3D, Vector3(garage_x + 2.6, 0.0, _road_z
		+ side * 6.0), 0.0 if side < 0.0 else PI)
	var barn_at: Vector2 = farm[4]
	_dress_barn(_place("Barn", BARN.instantiate() as Node3D, Vector3(barn_at.x, 0.0, _road_z
		+ side * barn_at.y), turn))
	var silo_at: Vector2 = farm[5]
	var near := minf(x - 62.0, barn_at.x - 10.0)
	var deep := maxf(maxf(away + 14.0, barn_at.y + 20.0), 58.0)
	if silo_at != Vector2.ZERO:
		_place("Silo", SILO.instantiate() as Node3D, Vector3(silo_at.x, 0.0, _road_z + side
			* silo_at.y), turn + PI / 2.0)
		near = minf(near, silo_at.x - 5.0)
		deep = maxf(deep, silo_at.y + 6.0)
	_bales(x, side)
	var far := maxf(x + 14.0, barn_at.x + 10.0)
	_kept.append(Rect2(near, _road_z + (SHOULDER_OUT if side > 0.0 else -deep), far - near,
		deep - SHOULDER_OUT))


## Wrapped round bales standing on end in a row by the farm, white with a few black, and loose
## straw bales lying on their sides in the field beyond.
func _bales(x: float, side: float) -> void:
	var wrapped := CylinderMesh.new()
	wrapped.top_radius = 0.72
	wrapped.bottom_radius = 0.72
	wrapped.height = 1.2
	wrapped.radial_segments = 20
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.9, 0.9, 0.88)
	white.roughness = 0.35
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.05, 0.05, 0.05)
	black.roughness = 0.3
	for index in range(8):
		var bale := MeshInstance3D.new()
		bale.mesh = wrapped
		bale.material_override = black if index % 5 == 3 else white
		_place("Bale", bale, Vector3(x - 58.0 + index * 1.5, 0.6, _road_z + side * 26.0), 0.0)
	var straw := StandardMaterial3D.new()
	straw.albedo_color = Color(0.66, 0.54, 0.3)
	straw.roughness = 1.0
	var loose := CylinderMesh.new()
	loose.top_radius = 0.75
	loose.bottom_radius = 0.75
	loose.height = 1.5
	loose.radial_segments = 20
	for index in range(5):
		var bale := MeshInstance3D.new()
		bale.mesh = loose
		bale.material_override = straw
		_place("Bale", bale, Vector3(x - 36.0 + index * 7.0 + _random.randf_range(-1.5, 1.5),
			0.75, _road_z + side * (52.0 + _random.randf_range(-3.0, 3.0))), _random.randf() * TAU)
		bale.rotation.z = PI / 2.0


func _dress_barn(barn: Node3D) -> void:
	var boards := ShaderMaterial.new()
	boards.shader = HouseLook.WOOD
	boards.set_shader_parameter("paint", Color(0.55, 0.12, 0.08))
	boards.set_shader_parameter("board", 0.25)
	boards.set_shader_parameter("variation", 0.08)
	boards.set_shader_parameter("grain", 0.08)
	boards.set_shader_parameter("grime", 0.5)
	var trim := ShaderMaterial.new()
	trim.shader = HouseLook.WOOD
	trim.set_shader_parameter("paint", Color(0.93, 0.92, 0.88))
	trim.set_shader_parameter("laps", 0.0)
	trim.set_shader_parameter("grime", 0.3)
	var looks := {"BarnBoards": boards, "BarnTrim": trim}
	for mesh: MeshInstance3D in barn.find_children("*", "MeshInstance3D", true, false):
		for index in range(mesh.mesh.get_surface_count()):
			var own := mesh.mesh.surface_get_material(index)
			if own != null and looks.has(own.resource_name):
				mesh.set_surface_override_material(index, looks[own.resource_name])


## A field beside the road behind its fence, its rows (`crop_rows.gdshader`).
func _field(field: Array) -> void:
	var from_x: float = field[0]
	var to_x: float = field[1]
	var side: float = field[2]
	var near: float = field[3]
	var depth: float = field[4]
	var look := ShaderMaterial.new()
	look.shader = CROPS
	match int(field[5]):
		0:
			look.set_shader_parameter("rows_along_x", 0.0)
		1:
			look.set_shader_parameter("soil", Color(0.55, 0.5, 0.3))
			look.set_shader_parameter("leaf", Color(0.62, 0.56, 0.32))
			look.set_shader_parameter("spacing", 5.5)
			look.set_shader_parameter("growth", 0.14)
		2:
			look.set_shader_parameter("rows_along_x", 1.0)
			look.set_shader_parameter("growth", 0.55)
	var middle_z := _road_z + side * (near + depth / 2.0)
	_slab("Field", Vector3((from_x + to_x) / 2.0, 0.006, middle_z), Vector3(to_x - from_x, 0.012,
		depth), look)
	_kept.append(Rect2(from_x - 3.0, middle_z - depth / 2.0 - 3.0, to_x - from_x + 6.0,
		depth + 6.0))


## The road's signs: the speed limits and the no-passing pennant facing the van's way, a farm's
## hand-painted eggs sign, and a speed limit for the other way, its back to the van.
func _signs() -> void:
	_sign(Vector3(80.0, 0.0, _road_z + 6.3), -PI / 2.0, "SPEED\nLIMIT", "45", Color.WHITE)
	_sign(Vector3(200.0, 0.0, _road_z + 6.3), -PI / 2.0, "SPEED\nLIMIT", "55", Color.WHITE)
	_pennant(Vector3(330.0, 0.0, _road_z - 6.3))
	_sign(Vector3(640.0, 0.0, _road_z - 6.3), PI / 2.0, "SPEED\nLIMIT", "45", Color.WHITE)
	_eggs(Vector3(466.0, 0.0, _road_z + 6.8))


func _metal() -> StandardMaterial3D:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.6, 0.62, 0.63)
	metal.metallic = 0.7
	metal.roughness = 0.4
	return metal


func _label(text: String, size: int, colour: Color) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = LETTERING
	label.font_size = size
	label.pixel_size = 0.0032
	label.modulate = colour
	label.outline_size = 0
	label.shaded = true
	label.double_sided = false
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	label.line_spacing = -6.0
	return label


## A regulatory sign on its post at `at`, its face turned by `turn` (its +z out of the face).
func _sign(at: Vector3, turn: float, small: String, big: String, face: Color) -> void:
	var sign := Node3D.new()
	_place("Sign", sign, at, turn)
	var post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.07, 2.6, 0.07)
	post.mesh = post_mesh
	post.material_override = _metal()
	sign.add_child(post)
	post.position = Vector3(0.0, 1.3, -0.05)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.61, 0.76, 0.025)
	board.mesh = board_mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = face
	paint.roughness = 0.5
	board.material_override = paint
	sign.add_child(board)
	board.position = Vector3(0.0, 2.15, 0.0)
	var words := _label(small, 34, Color(0.04, 0.04, 0.04))
	sign.add_child(words)
	words.position = Vector3(0.0, 2.36, 0.014)
	var number := _label(big, 92, Color(0.04, 0.04, 0.04))
	sign.add_child(number)
	number.position = Vector3(0.0, 2.0, 0.014)


## The yellow "NO PASSING ZONE" pennant on the road's left, pointing into the road.
func _pennant(at: Vector3) -> void:
	var sign := Node3D.new()
	_place("Sign", sign, at, -PI / 2.0)
	var post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.07, 2.5, 0.07)
	post.mesh = post_mesh
	post.material_override = _metal()
	sign.add_child(post)
	post.position = Vector3(-0.5, 1.25, -0.05)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.BACK)
	for vertex: Vector3 in [Vector3(-0.55, 2.55, 0.0), Vector3(0.75, 2.15, 0.0),
			Vector3(-0.55, 1.75, 0.0)]:
		tool.add_vertex(vertex)
	var yellow := StandardMaterial3D.new()
	yellow.albedo_color = Color(0.95, 0.78, 0.12)
	yellow.roughness = 0.5
	yellow.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pennant := MeshInstance3D.new()
	pennant.mesh = tool.commit()
	pennant.material_override = yellow
	sign.add_child(pennant)
	var words := _label("NO PASSING\nZONE", 30, Color(0.04, 0.04, 0.04))
	sign.add_child(words)
	words.position = Vector3(-0.2, 2.15, 0.012)


## A farm's own sign: a white board on two stakes, hand-lettered in red.
func _eggs(at: Vector3) -> void:
	var sign := Node3D.new()
	_place("Sign", sign, at, -2.0 * PI / 3.0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.45, 0.36, 0.26)
	wood.roughness = 0.95
	for x: float in [-0.38, 0.38]:
		var stake := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.06, 1.2, 0.06)
		stake.mesh = mesh
		stake.material_override = wood
		sign.add_child(stake)
		stake.position = Vector3(x, 0.6, -0.04)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.95, 0.5, 0.02)
	board.mesh = board_mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.92, 0.9, 0.84)
	paint.roughness = 0.9
	board.material_override = paint
	sign.add_child(board)
	board.position = Vector3(0.0, 0.95, 0.0)
	var words := _label("FRESH EGGS\n$5 DOZEN", 44, Color(0.62, 0.08, 0.06))
	sign.add_child(words)
	words.position = Vector3(0.0, 0.95, 0.012)


## Forested hills round the valley, a kilometre and more off, two ridges, the farther higher, soft
## and blue in the haze as far hills are: each a strip from its foot to its crest, the crest's
## height wandering (`forested_hills.gdshader`).
func _hills() -> void:
	var look := ShaderMaterial.new()
	look.shader = HILLS
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centre := Vector3(420.0, 0.0, _road_z)
	for ridge: Vector3 in [Vector3(1300.0, 1.2, 0.0), Vector3(1900.0, 2.0, 2.1)]:
		var steps := 120
		var previous: Array[Vector3] = []
		for step in range(steps + 1):
			var angle := deg_to_rad(-165.0 + 330.0 * step / steps)
			var wander := sin(angle * 3.0 + ridge.z) * 0.5 + sin(angle * 7.0 + 1.3 + ridge.z) \
				* 0.3 + sin(angle * 13.0 + 0.4) * 0.2
			var reach := ridge.x + 150.0 * sin(angle * 2.0 + ridge.z)
			var high := (95.0 + 70.0 * wander) * ridge.y
			var out := Vector3(cos(angle), 0.0, sin(angle))
			var foot := centre + out * (reach - 420.0) + Vector3.DOWN * 3.0
			var crest := centre + out * reach + Vector3.UP * high
			var back := centre + out * (reach + 300.0) + Vector3.UP * high * 0.4
			var row: Array[Vector3] = [foot, crest, back]
			if not previous.is_empty():
				for k in range(2):
					for vertex: Vector3 in [previous[k], row[k], row[k + 1], previous[k],
							row[k + 1], previous[k + 1]]:
						tool.add_vertex(vertex)
			previous = row
	tool.generate_normals()
	var hills := MeshInstance3D.new()
	hills.mesh = tool.commit()
	hills.material_override = look
	hills.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_place("Hills", hills, Vector3.ZERO, 0.0)
