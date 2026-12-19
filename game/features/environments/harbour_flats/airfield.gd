extends Node3D
## The airfield (Mission 3's step 5, part A, docs/PHASE_BRIEF.md, 2026-11-21, #359-#360), after
## Commons photos of William R. Fairchild airport at Port Angeles: on the harbour flats north of the
## waterfront, a general-aviation strip and its hangar. The runway (09/27) runs east-west, 18 m
## wide, white edge lights every 60 m along both sides (inset points, as seen at night) and green
## threshold bars at both ends; a windsock beside it. A taxiway joins it to the apron, where the
## PC-12 waits (helijah's "Pilatus PC 12/47", CC BY 4.0, repainted white as a private charter's; its
## airstair down, its beacon flashing red as before a start). The hangar is a steel portal frame
## clad in ribbed metal, its sliding door's leaves stacked aside to leave an opening wider than a
## PC-12's wings, high-bay lights inside and a small office in its back corner with a lit window. A
## chain-link fence with barbed wire (`chain_link_fence.gd`) closes it, with a keypad gate off the
## coastal road and a service gate on its south side; an access road runs from the coastal road to
## the gate.

const Build = preload("res://shared/components/mesh_builder.gd")
const Fence = preload("res://features/environments/industrial_loop/chain_link_fence.gd")
const SlidingGate = preload("res://features/environments/industrial_loop/sliding_gate.gd")
const PLANE = preload("art/pc12/pc12.glb")
const RotatingBeacon = preload("rotating_beacon.gd")
const PlaceSound = preload("res://features/audio/life/place_sound.gd")
## The derelict east corner, the props in the hangar and the office's furniture (C87).
const AirfieldDressing = preload("airfield_dressing.gd")
const Worker = preload("res://features/characters/worker/worker.gd")
const PILOT = preload("res://features/characters/pilot/pilot.glb")
## The charter pilot in the PC-12's left seat while its engine runs (rework Plan E part 4; spec
## §9.4), in the plane's own frame: its fuselage runs along its -x to the nose, its left is +z;
## seated as the booth's guard is (his seat 0.64 m above where he stands), his head behind the
## windshield.
const PILOT_SEAT := Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(-1.7, 0.81, 0.35))
const WHINE = preload("res://features/audio/intercept/prop_whine.wav")
## The PC-12's propeller at its nose (its local -z, the model has none of its own: a disc, 2.67 m
## across, as a turning propeller shows at night), how long it takes to turn up, where its whine
## loops from once it has (Mission 4's decoy, rework Plan C part 4).
## The propeller's hub, given (as the nav lights and the beacon are) in the parts' frame, whose -z
## runs to the nose: `_frame`, a quarter turn under the plane, whose model's fuselage runs along
## its own -x.
const PROP_AT := Vector3(0.0, 2.0, -7.15)
const PROP_RADIUS := 1.335
const SPIN_UP := 6.0
const WHINE_LOOP_FROM := 6.0
const PROP_HAZE := 0.22
const AREA := Rect2(760.0, -295.0, 530.0, 215.0)
const TOP := -0.1
const RUNWAY_FROM := Vector3(775.0, 0.0, -250.0)
const RUNWAY_TO := Vector3(1280.0, 0.0, -250.0)
const RUNWAY_WIDTH := 18.0
const EDGE_EVERY := 60.0
const APRON := Rect2(905.0, -178.0, 110.0, 48.0)
const TAXIWAY: Array[Vector3] = [Vector3(940.0, 0.0, -178.0), Vector3(940.0, 0.0, -241.0)]
const TAXI_WIDTH := 10.5
const HANGAR_AT := Vector3(960.0, 0.0, -112.0)
const HANGAR_SIZE := Vector3(32.0, 8.0, 26.0)
const RIDGE := 1.8
## The rotating beacon on the hangar ridge's south end, over the apron (rework Plan E part 3).
const BEACON_AT := Vector3(960.0, 9.8, -122.0)
const DOOR_OPENING := Vector2(22.0, 6.8)
const BAY := 6.5
const OFFICE_SIZE := Vector3(6.0, 3.0, 4.5)
## The office's door, a real one's width, toward the hangar's middle along its front.
const OFFICE_DOOR := 0.95
const APRON_POLE := 10.0
const APRON_FLOOD := Color(0.95, 0.96, 1.0)
const OFFICE_DOOR_AT := 1.1
const PLANE_AT := Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(960.0, 0.0, -155.0))
const GATE := Vector3(760.0, 0.0, -150.0)
const GATE_WIDE := 7.0
const SERVICE_GATE := Vector3(990.0, 0.0, -80.0)
const SERVICE_WIDE := 5.0
## The gates' counterweight tail and travel, as the compound's (`compound.gd`).
const GATE_TAIL := 3.0
const GATE_SPEED := 0.6
## The windsock, sited as the FAA sites a primary wind cone: outside the runway's safety area,
## object-free area and obstacle-free zone, which a primary wind cone may not stand in (AC
## 150/5340-30J 6.6.3.1.2; AC 150/5300-13B Chg 1, Table 6-1), and readily visible to pilots
## (6.6.3.1.1). The PC-12 (16.3 m span, 4,740 kg) is a small aircraft of design group II, whose
## object-free area is 500 ft (152.4 m) wide (Table G-3): the windsock stands 85 m south of the
## centreline, its sock clear of that area when it swings toward the runway, east of the apron,
## alongside the runway between its ends. Claude Code's pick of the spot (2026-12-19); it stood
## 24 m off the centreline before.
const WINDSOCK := Vector3(1060.0, 0.0, -165.0)
const WINDSOCK_MODEL = preload("art/windsock/windsock.glb")
const WINDSOCK_CLIPS = preload("res://animations/windsock_fly.tres")
## The windsock's bearing above its foot (the model's swivel) and its floodlights' light.
const WINDSOCK_TOP := 4.88
const WINDSOCK_FLOOD := 2.0
## The airfield's own sounds (C85) and their levels.
const FLUTTER_DB := -14.0
const BEACON_MOTOR_DB := -22.0
const FIELD_WIND_DB := -16.0
const RATTLE_DB := -16.0
## Maya's code keyed in at the service gate (C85): four quick beeps as the gate starts; each gate's
## motor heard while its leaf moves.
const KEY_BEEP = preload("res://features/audio/scenes/keypad_beep.wav")
const GATE_MOTOR = preload("res://features/audio/scenes/gate_motor.wav")
const CODE_LENGTH := 4
const BEEP_EVERY := 0.2
const WHITE := Color(1.0, 0.95, 0.85)
const GREEN := Color(0.2, 1.0, 0.45)

var runway_from := RUNWAY_FROM
var runway_to := RUNWAY_TO
var runway_width := RUNWAY_WIDTH
var edge_lights: Array[Node3D] = []
var threshold_lights: Array[Node3D] = []
var runway_numbers: Array[String] = []
var windsock: Node3D
var apron := APRON
var taxiway := TAXIWAY
var door_opening := DOOR_OPENING
var hangar_at := HANGAR_AT
var hangar_size := HANGAR_SIZE
var hangar_lights: Array[Node3D] = []
## The apron's own floods: LED heads on poles along its hangar side, and wall packs over the
## hangar's door, as a general-aviation apron is lit for night work.
var apron_lights: Array[Node3D] = []
var office: Node3D
var dressing: Node3D
## The office's door way, in the world (its middle on the floor), and how wide it is.
var office_door := Vector3.ZERO
var office_door_width := OFFICE_DOOR
var plane: Node3D
var pilot: Node3D
var _frame: Node3D
var fence_runs: Array = []
var gate := GATE
var service_gate := SERVICE_GATE
var keypad: Node3D
var _body: StaticBody3D
var _gates := {}
## How many times each of the airfield's event sounds has played, by name (the tests read it).
var played := {}
var _gate_motors := {}
var _keypad_sound: AudioStreamPlayer3D
var _beeps_left := 0
var _beep_in := 0.0
## The freight track from the coastal road along the flats to the service gate (step 5).
const TRACK: Array[Vector3] = [Vector3(726.0, 0.0, -40.0), Vector3(990.0, 0.0, -40.0),
	Vector3(990.0, 0.0, -78.0)]
var _beacon: OmniLight3D
var _clock := 0.0
## Whether the PC-12's engine is running, and how far its propeller has turned up (0 to 1).
var engine_running := false
var _spin := 0.0
var _prop: MeshInstance3D
var _prop_haze: StandardMaterial3D
var _whine: AudioStreamPlayer3D


## Builds it: `asphalt` the roads', `slab` the hangar's floor, `cladding` its walls, `metal` its
## frame and fittings, `concrete` the kerbs; `lamp_post` the valley road's lamp.
func build(asphalt: Material, slab: Material, cladding: Material, metal: Material,
		concrete: Material, lamp_post: Callable) -> void:
	_body = StaticBody3D.new()
	_body.name = "AirfieldBody"
	add_child(_body)
	_runway(asphalt)
	_apron_and_taxiway(asphalt)
	_windsock()
	_hangar(slab, cladding, metal)
	_rotating_beacon(metal)
	_office(cladding)
	_apron_lights(metal)
	_plane()
	_fence(concrete, metal)
	_access(asphalt, lamp_post)
	_airfield_sounds()
	dressing = AirfieldDressing.new()
	dressing.name = "Dressing"
	add_child(dressing)
	dressing.call("build", self, slab, cladding, metal, concrete)


## The airfield's own sounds (C85): the windsock's fabric flapping at the sock, the beacon's motor
## on the hangar's ridge, the wind across the open field, the fence rattling by the gate.
func _airfield_sounds() -> void:
	PlaceSound.place(self, "WindsockFlutter", "windsock_flutter", FLUTTER_DB, windsock.to_global(
		Vector3(2.2, WINDSOCK_TOP, 0.0)), 3.0, 35.0)
	PlaceSound.place(self, "BeaconMotor", "beacon_motor", BEACON_MOTOR_DB, to_global(BEACON_AT),
		2.0, 15.0)
	PlaceSound.place(self, "FieldWind", "airfield_wind", FIELD_WIND_DB, to_global(Vector3(
		AREA.get_center().x, 2.0, AREA.get_center().y)), 60.0, 300.0)
	PlaceSound.place(self, "FenceRattle", "fence_rattle", RATTLE_DB, to_global(GATE
		+ Vector3(0.0, 1.2, 8.0)), 3.0, 30.0, Vector2(14.0, 35.0), 9.0, 8511)


## The aerodrome's rotating beacon on the hangar's ridge (spec §9.4).
func _rotating_beacon(metal: Material) -> void:
	var beacon := RotatingBeacon.new()
	beacon.name = "RotatingBeacon"
	add_child(beacon)
	beacon.global_position = to_global(BEACON_AT)
	beacon.call("build", metal)


func inside(at: Vector3) -> bool:
	return AREA.has_point(Vector2(at.x, at.z))


func _strip(from: Vector3, to: Vector3, width: float, surface: Material, label: String) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var right := (to - from).normalized().cross(Vector3.UP) * width / 2.0
	var corners := [from - right, to - right, from + right, to + right]
	for index in [0, 1, 2, 2, 1, 3]:
		var at: Vector3 = corners[index]
		tool.set_color(Color(0.5, 0.0, 0.0))
		tool.set_normal(Vector3.UP)
		tool.set_uv(Vector2(at.x, at.z))
		tool.add_vertex(at + Vector3.UP * (TOP + 0.11))
	var strip := MeshInstance3D.new()
	strip.name = label
	strip.mesh = tool.commit()
	strip.material_override = surface
	add_child(strip)


func _runway(asphalt: Material) -> void:
	_strip(RUNWAY_FROM, RUNWAY_TO, RUNWAY_WIDTH, asphalt, "Runway")
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.86, 0.86, 0.84)
	paint.roughness = 0.75
	var along := (RUNWAY_TO - RUNWAY_FROM).normalized()
	var length := RUNWAY_FROM.distance_to(RUNWAY_TO)
	var dash := 0.0
	while dash < length - 60.0:
		var at := RUNWAY_FROM + along * (40.0 + dash)
		Build.box(self, at + Vector3.UP * (TOP + 0.12), Vector3(30.0, 0.01, 0.9), paint).name = \
			"CentreLine"
		dash += 50.0
	for end: Array in [[RUNWAY_FROM + along * 22.0, "09", -PI / 2.0],
			[RUNWAY_TO - along * 22.0, "27", PI / 2.0]]:
		var label := Label3D.new()
		label.name = "RunwayNumber" + String(end[1])
		label.text = end[1]
		label.font_size = 512
		label.pixel_size = 0.02
		label.modulate = Color(0.86, 0.86, 0.84)
		label.shaded = true
		add_child(label)
		label.position = (end[0] as Vector3) + Vector3.UP * (TOP + 0.125)
		label.rotation = Vector3(-PI / 2.0, float(end[2]), 0.0)
		runway_numbers.append(String(end[1]))
	var side := along.cross(Vector3.UP) * (RUNWAY_WIDTH / 2.0 + 1.0)
	var steps := ceili(length / EDGE_EVERY)
	for step in range(steps + 1):
		var at := RUNWAY_FROM + along * (length * step / steps)
		for sign in [-1.0, 1.0]:
			edge_lights.append(_inset(at + side * sign, WHITE, "EdgeLight"))
	for end in [RUNWAY_FROM, RUNWAY_TO]:
		for offset in [-6.0, -2.0, 2.0, 6.0]:
			threshold_lights.append(_inset(end + along.cross(Vector3.UP) * offset, GREEN,
				"ThresholdLight"))


## A runway light as seen at night: a small fitting with a bright glowing lens, no light cast.
func _inset(at: Vector3, colour: Color, label: String) -> Node3D:
	var fitting := Node3D.new()
	fitting.name = label
	add_child(fitting)
	fitting.position = at + Vector3.UP * TOP
	var lens := StandardMaterial3D.new()
	lens.albedo_color = colour
	lens.emission_enabled = true
	lens.emission = colour
	lens.emission_energy_multiplier = 6.0
	Build.cylinder(fitting, Vector3.UP * 0.2, 0.08, 0.4, lens)
	return fitting


func _apron_and_taxiway(asphalt: Material) -> void:
	var middle := APRON.get_center()
	_strip(Vector3(APRON.position.x, 0.0, middle.y), Vector3(APRON.end.x, 0.0, middle.y),
		APRON.size.y, asphalt, "Apron")
	_strip(TAXIWAY[0], TAXIWAY[1], TAXI_WIDTH, asphalt, "Taxiway")
	_strip(Vector3(HANGAR_AT.x, 0.0, APRON.end.y), Vector3(HANGAR_AT.x, 0.0, HANGAR_AT.z
		- HANGAR_SIZE.z / 2.0), DOOR_OPENING.x, asphalt, "HangarFront")


## The windsock made for the game (tools/art/build_harbour_props.py, an FAA L-807 size 2 wind cone)
## where the old one stood, flying toward +x in the storm by its own clip ("fly",
## tools/art/make_harbour_clips.py), which its player alone keys; its floodlights' light falls on
## the sock from the lamps at the mast's top, and its mast is solid.
func _windsock() -> void:
	windsock = Node3D.new()
	windsock.name = "Windsock"
	add_child(windsock)
	windsock.position = WINDSOCK + Vector3.UP * TOP
	var model := WINDSOCK_MODEL.instantiate() as Node3D
	model.name = "Model"
	windsock.add_child(model)
	var sway := AnimationPlayer.new()
	sway.name = "SockAnimation"
	sway.add_animation_library("", WINDSOCK_CLIPS)
	model.add_child(sway)
	sway.play("fly")
	var flood := SpotLight3D.new()
	flood.name = "SockFlood"
	flood.light_color = WHITE
	flood.light_energy = WINDSOCK_FLOOD
	flood.spot_range = 5.0
	flood.spot_angle = 50.0
	windsock.add_child(flood)
	flood.position = Vector3(0.0, WINDSOCK_TOP + 0.55, 0.0)
	flood.basis = Basis.looking_at(Vector3(2.4, WINDSOCK_TOP, 0.0) - flood.position, Vector3.UP)
	var shape := CylinderShape3D.new()
	shape.radius = 0.06
	shape.height = WINDSOCK_TOP
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = windsock.position + Vector3.UP * WINDSOCK_TOP / 2.0
	_body.add_child(collision)


## A steel portal-frame hangar: floor, ribbed walls, a pitched roof on frames every BAY, the front's
## header over the door opening, the sliding door's leaves stacked aside, high-bay lights.
func _hangar(slab: Material, cladding: Material, metal: Material) -> void:
	var c := HANGAR_AT
	var half := HANGAR_SIZE / 2.0
	Build.box(self, c + Vector3(0.0, TOP + 0.05, 0.0), Vector3(HANGAR_SIZE.x, 0.1,
		HANGAR_SIZE.z), slab).name = "HangarFloor"
	_wall(c + Vector3(0.0, half.y, half.z), Vector3(HANGAR_SIZE.x, HANGAR_SIZE.y, 0.25), cladding)
	_wall(c + Vector3(-half.x, half.y, 0.0), Vector3(0.25, HANGAR_SIZE.y, HANGAR_SIZE.z), cladding)
	_wall(c + Vector3(half.x, half.y, 0.0), Vector3(0.25, HANGAR_SIZE.y, HANGAR_SIZE.z), cladding)
	var front := c.z - half.z
	var header := HANGAR_SIZE.y - DOOR_OPENING.y
	_wall(Vector3(c.x, DOOR_OPENING.y + header / 2.0, front), Vector3(HANGAR_SIZE.x, header, 0.25),
		cladding)
	var post := (HANGAR_SIZE.x - DOOR_OPENING.x) / 2.0
	for side in [-1.0, 1.0]:
		_wall(Vector3(c.x + side * (DOOR_OPENING.x + post) / 2.0, DOOR_OPENING.y / 2.0, front),
			Vector3(post, DOOR_OPENING.y, 0.25), cladding)
		for leaf in range(2):
			Build.box(self, Vector3(c.x + side * (DOOR_OPENING.x / 2.0 + post / 2.0),
				DOOR_OPENING.y / 2.0, front - 0.35 - leaf * 0.25), Vector3(post - 0.2,
				DOOR_OPENING.y - 0.1, 0.12), cladding).name = "DoorLeaf"
	var slope := atan2(RIDGE, half.x)
	var run := sqrt(half.x * half.x + RIDGE * RIDGE)
	for side in [-1.0, 1.0]:
		var roof := Build.box(self, c + Vector3(side * half.x / 2.0, HANGAR_SIZE.y + RIDGE / 2.0,
			0.0), Vector3(run, 0.15, HANGAR_SIZE.z + 0.6), cladding)
		roof.rotation.z = -side * slope
		roof.name = "Roof"
	var frames := int(HANGAR_SIZE.z / BAY)
	for index in range(frames + 1):
		var z := c.z - half.z + HANGAR_SIZE.z * index / frames
		for side in [-1.0, 1.0]:
			Build.box(self, Vector3(c.x + side * (half.x - 0.35), HANGAR_SIZE.y / 2.0, z),
				Vector3(0.3, HANGAR_SIZE.y, 0.45), metal).name = "Column"
			var rafter := Build.box(self, Vector3(c.x + side * half.x / 2.0, HANGAR_SIZE.y
				+ RIDGE / 2.0 - 0.45, z), Vector3(run, 0.55, 0.25), metal)
			rafter.rotation.z = -side * slope
			rafter.name = "Rafter"
	for row in [-1.0, 1.0]:
		for column in [-1.0, 0.0, 1.0]:
			var lamp := SpotLight3D.new()
			lamp.name = "HighBay"
			lamp.light_color = Color(0.92, 0.95, 1.0)
			lamp.light_energy = 12.0
			lamp.spot_range = 16.0
			lamp.spot_angle = 60.0
			add_child(lamp)
			lamp.position = c + Vector3(column * 9.0, HANGAR_SIZE.y + 0.4, row * 6.0)
			lamp.rotation.x = -PI / 2.0
			hangar_lights.append(lamp)


func _wall(at: Vector3, size: Vector3, cladding: Material) -> void:
	Build.box(self, at, size, cladding).name = "HangarWall"
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	_body.add_child(collision)


## Two flood poles at the apron's hangar side, their heads tipped out over it, and two wall packs
## over the hangar's door shining down onto its front.
func _apron_lights(metal: Material) -> void:
	var lens := StandardMaterial3D.new()
	lens.albedo_color = Color(0.9, 0.9, 0.88)
	lens.emission_enabled = true
	lens.emission = APRON_FLOOD
	lens.emission_energy_multiplier = 6.0
	var front := HANGAR_AT.z - HANGAR_SIZE.z / 2.0
	for x: float in [APRON.position.x + 12.0, APRON.end.x - 12.0]:
		var foot := Vector3(x, TOP, APRON.end.y + 2.0)
		Build.box(self, foot + Vector3.UP * APRON_POLE / 2.0, Vector3(0.22, APRON_POLE, 0.22),
			metal).name = "ApronPole"
		var head := Node3D.new()
		head.name = "ApronFlood"
		add_child(head)
		head.position = foot + Vector3(0.0, APRON_POLE, -0.35)
		head.rotation.x = deg_to_rad(-55.0)
		Build.box(head, Vector3.ZERO, Vector3(0.62, 0.42, 0.12), metal)
		Build.box(head, Vector3(0.0, 0.0, -0.065), Vector3(0.54, 0.34, 0.01), lens)
		var beam := SpotLight3D.new()
		beam.light_color = APRON_FLOOD
		beam.light_energy = 30.0
		beam.spot_range = 50.0
		beam.spot_angle = 50.0
		beam.spot_attenuation = 0.9
		beam.shadow_enabled = true
		head.add_child(beam)
		beam.position = Vector3(0.0, 0.0, -0.12)
		apron_lights.append(beam)
	for x: float in [HANGAR_AT.x - DOOR_OPENING.x / 2.0 - 1.5, HANGAR_AT.x + DOOR_OPENING.x / 2.0
			+ 1.5]:
		var pack := Node3D.new()
		pack.name = "WallPack"
		add_child(pack)
		pack.position = Vector3(x, DOOR_OPENING.y + 0.6, front - 0.2)
		pack.rotation.x = deg_to_rad(-60.0)
		Build.box(pack, Vector3.ZERO, Vector3(0.36, 0.26, 0.18), metal)
		Build.box(pack, Vector3(0.0, 0.0, -0.095), Vector3(0.3, 0.2, 0.01), lens)
		var beam := SpotLight3D.new()
		beam.light_color = APRON_FLOOD
		beam.light_energy = 6.0
		beam.spot_range = 22.0
		beam.spot_angle = 60.0
		pack.add_child(beam)
		beam.position = Vector3(0.0, 0.0, -0.14)
		apron_lights.append(beam)


## The office in the hangar's back right corner: walls, a door way toward the floor, a lit window.
func _office(cladding: Material) -> void:
	var half := HANGAR_SIZE / 2.0
	var at := HANGAR_AT + Vector3(half.x - OFFICE_SIZE.x / 2.0 - 0.3, 0.0, half.z
		- OFFICE_SIZE.z / 2.0 - 0.3)
	office = Node3D.new()
	office.name = "Office"
	add_child(office)
	office.position = at
	var front := -OFFICE_SIZE.z / 2.0
	_wall(at + Vector3(-OFFICE_SIZE.x / 2.0, OFFICE_SIZE.y / 2.0, 0.0), Vector3(0.15,
		OFFICE_SIZE.y, OFFICE_SIZE.z), cladding)
	var left := -OFFICE_SIZE.x / 2.0
	var door_from := OFFICE_DOOR_AT - OFFICE_DOOR / 2.0
	var door_to := OFFICE_DOOR_AT + OFFICE_DOOR / 2.0
	var right := OFFICE_SIZE.x / 2.0
	_wall(at + Vector3((left + door_from) / 2.0, OFFICE_SIZE.y / 2.0, front), Vector3(door_from
		- left, OFFICE_SIZE.y, 0.15), cladding)
	_wall(at + Vector3((door_to + right) / 2.0, OFFICE_SIZE.y / 2.0, front), Vector3(right
		- door_to, OFFICE_SIZE.y, 0.15), cladding)
	office_door = at + Vector3(OFFICE_DOOR_AT, TOP + 0.1, front)
	Build.box(self, at + Vector3(0.0, OFFICE_SIZE.y + 0.05, 0.0), Vector3(OFFICE_SIZE.x, 0.1,
		OFFICE_SIZE.z), cladding).name = "OfficeCeiling"
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.25, 0.22, 0.17)
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.88, 0.66)
	glass.emission_energy_multiplier = 1.4
	Build.box(office, Vector3(-1.4, 1.6, front - 0.09), Vector3(1.6, 1.0, 0.02), glass).name = \
		"OfficeWindow"
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.88, 0.66)
	lamp.light_energy = 1.0
	lamp.omni_range = 5.0
	office.add_child(lamp)
	lamp.position = Vector3(0.0, 2.6, 0.0)


func _plane() -> void:
	plane = PLANE.instantiate() as Node3D
	plane.name = "PC12"
	add_child(plane)
	plane.global_transform = PLANE_AT.translated(Vector3.UP * TOP)
	pilot = Worker.new()
	pilot.name = "Pilot"
	plane.add_child(pilot)
	pilot.call("setup", PILOT, plane.global_transform * PILOT_SEAT, [["SitIdle", 0.0]], 5105)
	pilot.visible = false
	_frame = Node3D.new()
	_frame.name = "PartsFrame"
	plane.add_child(_frame)
	_frame.rotation.y = PI / 2.0
	var shape := BoxShape3D.new()
	shape.size = Vector3(13.0, 2.3, 1.7)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.transform = PLANE_AT.translated(Vector3.UP * 1.3)
	_body.add_child(collision)
	for lamp: Array in [[Vector3(-8.1, 1.4, 0.4), Color(1.0, 0.08, 0.05)],
			[Vector3(8.1, 1.4, 0.4), Color(0.1, 1.0, 0.3)]]:
		var nav := OmniLight3D.new()
		nav.light_color = lamp[1]
		nav.light_energy = 0.6
		nav.omni_range = 3.0
		_frame.add_child(nav)
		nav.position = lamp[0]
	_beacon = OmniLight3D.new()
	_beacon.light_color = Color(1.0, 0.08, 0.05)
	_beacon.omni_range = 9.0
	_frame.add_child(_beacon)
	_beacon.position = Vector3(0.0, 4.4, 5.8)
	_propeller()


func _propeller() -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = PROP_RADIUS
	disc.bottom_radius = PROP_RADIUS
	disc.height = 0.02
	disc.radial_segments = 32
	_prop_haze = StandardMaterial3D.new()
	_prop_haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_prop_haze.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_prop_haze.cull_mode = BaseMaterial3D.CULL_DISABLED
	_prop_haze.albedo_color = Color(0.62, 0.64, 0.67, 0.0)
	_prop = MeshInstance3D.new()
	_prop.name = "PropellerDisc"
	_prop.mesh = disc
	_prop.material_override = _prop_haze
	_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_frame.add_child(_prop)
	_prop.position = PROP_AT
	_prop.rotation.x = PI / 2.0
	_prop.visible = false
	_whine = AudioStreamPlayer3D.new()
	var looped := WHINE.duplicate() as AudioStreamWAV
	looped.loop_mode = AudioStreamWAV.LOOP_FORWARD
	looped.loop_begin = roundi(WHINE_LOOP_FROM * looped.mix_rate)
	looped.loop_end = roundi(looped.get_length() * looped.mix_rate)
	_whine.stream = looped
	_whine.unit_size = 18.0
	_whine.max_distance = 600.0
	_frame.add_child(_whine)
	_whine.position = PROP_AT


## Where the PC-12's propeller turns, in the world (its moment's shot aims there).
func nose() -> Vector3:
	return _prop.global_position


## The PC-12's engine started: its propeller turning up over SPIN_UP (`at_once`: already turning),
## its whine rising.
func start_engine(at_once := false) -> void:
	if engine_running and not at_once:
		return
	engine_running = true
	_spin = 1.0 if at_once else 0.0
	if pilot != null:
		pilot.visible = true
	_prop.visible = true
	_prop_haze.albedo_color.a = PROP_HAZE * _spin
	_whine.play(WHINE_LOOP_FROM if at_once else 0.0)


## Its engine stopped, its propeller still.
func stop_engine() -> void:
	engine_running = false
	_spin = 0.0
	if pilot != null:
		pilot.visible = false
	if _prop != null:
		_prop.visible = false
		_whine.stop()


## How far the PC-12's propeller has turned up (0 to 1; 0 with its engine stopped).
func propeller_turning() -> float:
	return _spin if engine_running else 0.0


func _fence(concrete: Material, metal: Material) -> void:
	var fence := Fence.new()
	var a := AREA
	var pieces := [
		[Vector2(a.position.x, a.position.y), Vector2(a.end.x - 6.0, a.position.y),
			Vector3.FORWARD],
		[Vector2(a.position.x, GATE.z - GATE_WIDE / 2.0), Vector2(a.position.x, a.position.y),
			Vector3.LEFT],
		[Vector2(a.position.x, a.end.y), Vector2(a.position.x, GATE.z + GATE_WIDE / 2.0),
			Vector3.LEFT],
		[Vector2(a.position.x, a.end.y), Vector2(SERVICE_GATE.x - SERVICE_WIDE / 2.0, a.end.y),
			Vector3.BACK],
		[Vector2(SERVICE_GATE.x + SERVICE_WIDE / 2.0, a.end.y), Vector2(a.end.x - 6.0, a.end.y),
			Vector3.BACK],
	]
	for piece: Array in pieces:
		var from: Vector2 = piece[0]
		var to: Vector2 = piece[1]
		fence.run(self, _body, Vector3(from.x, TOP, from.y), Vector3(to.x, TOP, to.y), piece[2])
		fence_runs.append({"from": from, "to": to})
	for opening: Array in [[GATE, GATE_WIDE, Vector3.FORWARD], [SERVICE_GATE, SERVICE_WIDE,
			Vector3.RIGHT]]:
		var at: Vector3 = opening[0]
		var wide: float = opening[1]
		var sliding := SlidingGate.new()
		sliding.name = "SlidingGate"
		add_child(sliding)
		sliding.position = Vector3(at.x, TOP, at.z)
		sliding.rotation.y = -PI / 2.0 if opening[2] == Vector3.FORWARD else 0.0
		sliding.call("build", wide, GATE_TAIL, concrete)
		_gates[at] = [sliding, 0.0, 0.0, wide]
		var motor := AudioStreamPlayer3D.new()
		motor.name = "GateMotor"
		motor.stream = GATE_MOTOR
		motor.bus = &"Ambience"
		motor.volume_db = -12.0
		motor.unit_size = 3.0
		sliding.add_child(motor)
		var housing := sliding.find_child("Motor", true, false) as Node3D
		motor.global_position = (housing.global_position if housing != null
			else sliding.global_position) + Vector3.UP * 0.25
		_gate_motors[at] = motor
	_keypad_sound = AudioStreamPlayer3D.new()
	_keypad_sound.name = "ServiceKeypad"
	_keypad_sound.stream = KEY_BEEP
	_keypad_sound.bus = &"Ambience"
	_keypad_sound.volume_db = -6.0
	_keypad_sound.unit_size = 2.0
	add_child(_keypad_sound)
	_keypad_sound.position = SERVICE_GATE + Vector3(-SERVICE_WIDE / 2.0 - 0.6, 1.3, 0.0)
	keypad = Node3D.new()
	keypad.name = "Keypad"
	add_child(keypad)
	keypad.position = GATE + Vector3(-3.4, 0.0, GATE_WIDE / 2.0 + 0.6)
	Build.box(keypad, Vector3.UP * 0.55, Vector3(0.2, 1.1, 0.2), concrete)
	var face := StandardMaterial3D.new()
	face.albedo_color = Color(0.1, 0.1, 0.1)
	face.emission_enabled = true
	face.emission = Color(0.4, 0.9, 0.5)
	face.emission_energy_multiplier = 0.6
	Build.box(keypad, Vector3(0.11, 1.15, 0.0), Vector3(0.02, 0.18, 0.12), face)


## The main gate and the service gate: open (slid aside, passable) or shut.
func open_gate() -> void:
	_slide(GATE, true)


func close_gate() -> void:
	_slide(GATE, false)


## Whether the main gate stands fully open (it slides at GATE_SPEED).
func gate_open() -> bool:
	return float(_gates[GATE][1]) >= float(_gates[GATE][3]) - 0.01


func open_service() -> void:
	_beeps_left = CODE_LENGTH
	_beep_in = 0.0
	_slide(SERVICE_GATE, true)


## The service gate standing open at once (a reload at the checkpoint past it).
func open_service_now() -> void:
	_gates[SERVICE_GATE][1] = float(_gates[SERVICE_GATE][3])
	_gates[SERVICE_GATE][2] = float(_gates[SERVICE_GATE][3])


func service_open() -> bool:
	return float(_gates[SERVICE_GATE][1]) >= float(_gates[SERVICE_GATE][3]) - 0.01


func _slide(at: Vector3, open: bool) -> void:
	_gates[at][2] = float(_gates[at][3]) if open else 0.0


## Each gate's leaf toward where it was sent, its lamp flashing while it moves; the leaf's own
## body blocks the opening wherever it stands.
func _move_gates(delta: float) -> void:
	for at: Vector3 in _gates:
		var entry: Array = _gates[at]
		var was: float = entry[1]
		entry[1] = move_toward(was, float(entry[2]), GATE_SPEED * delta)
		var sliding := entry[0] as Node3D
		var moving := not is_equal_approx(was, float(entry[1]))
		sliding.call("moving_now", moving)
		sliding.call("set_open", float(entry[1]))
		var motor := _gate_motors.get(at) as AudioStreamPlayer3D
		if motor != null and moving != motor.playing:
			if moving:
				motor.play()
				played["gate_motor"] = int(played.get("gate_motor", 0)) + 1
			else:
				motor.stop()


func _access(asphalt: Material, lamp_post: Callable) -> void:
	_strip(Vector3(726.0, 0.0, GATE.z), GATE, 6.6, asphalt, "AirfieldRoad")
	_strip(GATE, Vector3(APRON.position.x, 0.0, GATE.z), 6.6, asphalt, "AirfieldDrive")
	lamp_post.call(Vector3(742.0, 0.0, GATE.z - 4.9), PI)
	var gravel := StandardMaterial3D.new()
	gravel.albedo_color = Color(0.36, 0.35, 0.33)
	gravel.roughness = 0.95
	for leg in range(TRACK.size() - 1):
		_strip(TRACK[leg], TRACK[leg + 1], 4.5, gravel, "FreightTrack")


func _physics_process(delta: float) -> void:
	_move_gates(delta)
	if _beeps_left > 0:
		_beep_in -= delta
		if _beep_in <= 0.0:
			_keypad_sound.play()
			played["keypad_beep"] = int(played.get("keypad_beep", 0)) + 1
			_beeps_left -= 1
			_beep_in = BEEP_EVERY


func _process(delta: float) -> void:
	if _beacon == null:
		return
	if engine_running and _spin < 1.0:
		_spin = minf(_spin + delta / SPIN_UP, 1.0)
		_prop_haze.albedo_color.a = PROP_HAZE * _spin
	_clock = fmod(_clock + delta, 1.2)
	_beacon.light_energy = 3.0 if _clock < 0.12 else 0.0
