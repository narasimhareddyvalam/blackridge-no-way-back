extends Node3D
## The waterfront (Mission 3's step 3, part A, docs/PHASE_BRIEF.md, 2026-11-21, #359-#360): a small
## container terminal on the harbour flats, after Commons photos of Dublin's South Quays at night
## and a Liebherr mobile harbour crane. From the coastal road an access road runs east to its gate,
## which stands open beside a lit gatehouse; a chain-link fence (`chain_link_fence.gd`) closes it
## but on the quay. Inside on its slab, four blocks of containers stacked two to four high (the
## container yard's own boxes, `container_yard.gd`'s `stack`) leave a lane from the gate to the
## quay; the mobile harbour crane (TGVMisterH's "Harbor crane", CC BY 4.0) stands on the apron by
## berth 2, its boom out over the water; four 30 m high masts light it in warm sodium-coloured
## flood, rain falling in it; cast-iron mooring bollards line the quay's edge and rubber fenders
## hang on its wall; berth 2 is painted at the quay's edge, where the dispatcher sends the van.

const Build = preload("res://shared/components/mesh_builder.gd")
const Fence = preload("res://features/environments/industrial_loop/chain_link_fence.gd")
const CRANE = preload("art/harbour_crane/harbour_crane.glb")
const PlaceSound = preload("res://features/audio/life/place_sound.gd")
const Worker = preload("res://features/characters/worker/worker.gd")
const WATCHMAN = preload("res://features/characters/watchman/watchman.glb")
const CHAIR = preload("res://features/environments/industrial_loop/art/booth/models/"
	+ "draughtsman_chair/draughtsman_chair.glb")
const TERMINAL := Rect2(840.0, 160.0, 160.0, 150.0)
const QUAY_X := 1000.0
const SLAB_TOP := -0.1
const GATE := Vector3(840.0, 0.0, 200.0)
const GATE_WIDE := 7.0
const ACCESS: Array[Vector3] = [Vector3(726.0, 0.0, 200.0), Vector3(840.0, 0.0, 200.0)]
const GATEHOUSE := Vector3(835.5, 0.0, 192.5)
const GATEHOUSE_SIZE := Vector3(2.6, 2.6, 2.4)
## The gatehouse's walls, its window to the gate lane (east) and the night watchman seated at his
## desk behind it (rework Plan E part 4; spec §9.4's "a watchman").
const HUT_WALL := 0.12
const HUT_WINDOW := Vector3(0.0, 1.1, 0.0)
const HUT_WINDOW_SIZE := Vector2(1.4, 0.9)
## His seat (in the hut's frame) and the road side's window's middle: he faces the gate, seen
## through that window from the access road as the van comes in.
const WATCH_SEAT := Vector3(-0.3, 0.0, -0.25)
const NORTH_WINDOW_X := -0.25
## Berth 2: the bay the van stops in, parallel to the quay's edge, and its painted name.
const BERTH := Vector3(992.0, 0.0, 232.0)
## The reefers' row (rework Plan E part 3; spec §9.4): its middle, east of the south-east block,
## off the lane from the gate to the berth; their hum by their machinery ends. A ship's foghorn
## far out over the harbour, every 70-110 s.
const REEFERS := Vector3(964.6, 0.0, 178.3)
const REEFER_HUM_DB := -18.0
## The reefers (40 ft high cubes, white, turned with their machinery ends east to the plug posts):
## how many in the row, its pitch, their box, and each machinery unit's parts. The switched-off
## cameras: on the gatehouse's corner and on the south-east mast, aimed at the gate and the berth.
const REEFER_COUNT := 4
const REEFER_PITCH := 2.84
const REEFER_BOX := Vector3(12.192, 2.896, 2.438)
const REEFER_WHITE := Color(0.86, 0.87, 0.85)
const UNIT_SIZE := Vector3(0.05, 2.7, 2.3)
const PLUG_OUT := 1.9
const DISPLAY_GREEN := Color(0.25, 1.0, 0.4)
const CAMERAS: Array = [[Vector3(836.95, 2.45, 193.85), Vector3(840.0, 0.0, 200.0)],
	[Vector3(985.0, 6.0, 180.35), Vector3(992.0, 0.0, 232.0)]]
const MACHINE_RANGE := 140.0
const FOGHORN := Vector3(1400.0, 3.0, 232.0)
const FOGHORN_DB := -4.0
const BERTH_SIZE := Vector2(3.4, 8.0)
## The container blocks: each three boxes long along x and ROWS deep along z from its corner.
const BLOCKS: Array[Vector2] = [Vector2(860.0, 172.0), Vector2(915.0, 172.0),
	Vector2(860.0, 268.0), Vector2(915.0, 268.0)]
const ROWS := 7
const ROW_PITCH := 2.84
const BOX_GAP := 0.3
const CRANE_AT := Vector3(982.0, 0.0, 262.0)
const CRANE_BASE := Vector3(9.0, 3.0, 9.0)
## The crane's cordon (2026-12-18): eight traffic cones made for the game
## (tools/art/build_harbour_props.py: MUTCD 28 in, two retroreflective collars) marking off its
## working area, as ports do, on three sides of a rectangle 2 m outside the crane's base and the
## machinery house over it (east to x 988.2): four along the side facing the berth, two down each
## end. The side behind the base stays open: Mission 3's cover is there (`ambush.gd`'s COVER_AT),
## where Ethan hides and the men close in. They have no collider, as the roadworks' drums have
## none; each stands a little turned, as cones set down by hand.
const CONE = preload("art/traffic_cone/traffic_cone.glb")
const CORDON := Rect2(975.5, 255.5, 14.7, 8.6)
const CORDON_TURNS: Array[float] = [0.3, 1.1, 2.4, 0.7, 1.9, 2.8, 0.2, 1.4]
const MASTS: Array[Vector3] = [Vector3(868.0, 0.0, 230.0), Vector3(930.0, 0.0, 230.0),
	Vector3(985.0, 0.0, 180.0), Vector3(985.0, 0.0, 290.0)]
const MAST_TALL := 30.0
const SODIUM := Color(1.0, 0.72, 0.4)
const MAST_ENERGY := 45.0
const MAST_REACH := 85.0
const MAST_FLOODS := 3
## Where the masts' rain shows: the high-flood rain (`lamp_rain_flood_high.tscn`) falls from about
## 9 m, so it fills the lower part of each beam, where a man on the slab sees rain lit.
const RAIN_FROM := 9.0
const BOLLARD_EVERY := 15.0
const SEA_LEVEL := -2.6
## The harbour's own sounds (C85): where the water laps along the quay wall, the container set down
## beyond the terminal's north fence, the fence rattling by the gate, and their levels.
const WATER_AT: Array[float] = [200.0, 245.0, 290.0]
const WATER_DB := -10.0
const FENDER_DB := -14.0
const CRANE_HUM_DB := -14.0
const MAST_BUZZ_DB := -24.0
const CLANK_AT := Vector3(900.0, 4.0, 330.0)
const CLANK_DB := -6.0
const RATTLE_AT := Vector3(840.0, 1.2, 214.0)
const RATTLE_DB := -16.0

var gate := GATE
var berth := BERTH
var fence_runs: Array = []
var stacks: Array = []
var crane: Node3D
## Where the crane's base stands on the apron.
var crane_base := CRANE_AT
var cones: Array[Node3D] = []
var masts: Array[Node3D] = []
## The masts' floodlights, MAST_FLOODS to a mast in order, and each mast's rain in its light.
var floods: Array[SpotLight3D] = []
var mast_rain: Array[Node3D] = []
var _rain: Node
var bollards: Array[Node3D] = []
var fenders: Array[Node3D] = []
var terminal := TERMINAL
var _body: StaticBody3D


## Builds it: `slab` the yards' paving, `asphalt` the roads', `concrete` and `metal` its fittings,
## `yard` the container yard (for its boxes), `rain` the world's lamp rain, `lamp_post` the valley
## road's lamp (`(at, heading) -> Node3D`).
func build(slab: Material, asphalt: Material, concrete: Material, metal: Material, yard: Node3D,
		rain: Node, lamp_post: Callable) -> void:
	_body = StaticBody3D.new()
	_body.name = "WaterfrontBody"
	add_child(_body)
	_paving(slab)
	_access(asphalt, lamp_post)
	_fence()
	_gatehouse(concrete, metal)
	_containers(yard)
	_reefers(yard, metal)
	_cameras(metal)
	_crane()
	_cordon()
	_masts(metal, rain)
	_quay_edge(metal)
	_berth()
	PlaceSound.place(self, "ReeferHum", "reefer_hum", REEFER_HUM_DB, to_global(REEFERS
		+ Vector3(6.4, 1.5, 0.0)), 3.0, 25.0)
	PlaceSound.place(self, "Foghorn", "foghorn", FOGHORN_DB, to_global(FOGHORN), 60.0, 900.0,
		Vector2(70.0, 110.0), 25.0, 4102)
	_harbour_sounds()


## The harbour's own sounds (C85): the water at the quay wall, a fender creaking now and then by
## berth 2, the crane's machinery humming at its house, each high mast's ballast buzzing at its
## foot, a container set down beyond the north fence now and then, the fence rattling in the gusts.
func _harbour_sounds() -> void:
	for index in range(WATER_AT.size()):
		PlaceSound.place(self, "WaterLapping%d" % (index + 1), "water_lapping", WATER_DB,
			to_global(Vector3(QUAY_X + 0.6, SEA_LEVEL + 0.4, WATER_AT[index])), 4.0, 30.0)
	PlaceSound.place(self, "FenderCreak", "fender_creak", FENDER_DB, to_global(Vector3(QUAY_X
		+ 0.6, SLAB_TOP - 1.3, BERTH.z - 1.0)), 3.0, 25.0, Vector2(9.0, 21.0), 4.0, 8501)
	PlaceSound.place(self, "CraneHum", "crane_hum", CRANE_HUM_DB, to_global(CRANE_AT
		+ Vector3.UP * 6.0), 6.0, 60.0)
	for index in range(MASTS.size()):
		PlaceSound.place(self, "MastBuzz%d" % (index + 1), "sodium_buzz", MAST_BUZZ_DB,
			to_global(MASTS[index] + Vector3.UP * 1.5), 1.5, 8.0)
	PlaceSound.place(self, "ContainerClank", "container_clank", CLANK_DB, to_global(CLANK_AT),
		30.0, 400.0, Vector2(35.0, 80.0), 12.0, 8502)
	PlaceSound.place(self, "FenceRattle", "fence_rattle", RATTLE_DB, to_global(RATTLE_AT), 3.0,
		30.0, Vector2(12.0, 30.0), 6.0, 8503)


## The reefers' row (spec §9.4's "humming reefer containers with cables and lights"): four white
## 40 ft high cubes one high, doors west, each with its refrigeration unit on its east end (the
## panel, the condenser fan's grille, the controller with its lit display) and its power cable to
## a plug post with a red 400 V socket.
func _reefers(yard: Node3D, metal: Material) -> void:
	var row: Array = []
	var first := REEFERS.z - REEFER_PITCH * (REEFER_COUNT - 1) / 2.0
	for index in range(REEFER_COUNT):
		var z := first + index * REEFER_PITCH
		row.append(["Container40HC", Transform3D(Basis(Vector3.UP, PI), Vector3(REEFERS.x, SLAB_TOP,
			z)), 1, REEFER_WHITE])
		_reefer_unit(index, Vector3(REEFERS.x + REEFER_BOX.x / 2.0, SLAB_TOP, z), metal)
	yard.call("stack", self, _body, row, 35904)


## One reefer's refrigeration unit on its east end (`end`, its foot at the end's middle), its cable
## and its plug post.
func _reefer_unit(index: int, end: Vector3, metal: Material) -> void:
	var unit := Node3D.new()
	unit.name = "ReeferUnit%d" % (index + 1)
	add_child(unit)
	unit.global_position = to_global(end)
	var panel := Build.material(Color(0.74, 0.75, 0.73), 0.45)
	_machine(unit, "Panel", Vector3(UNIT_SIZE.x / 2.0, 0.1 + UNIT_SIZE.y / 2.0, 0.0), UNIT_SIZE,
		panel)
	var grille := _machine(unit, "Grille", Vector3(UNIT_SIZE.x + 0.01, 2.05, -0.45),
		Vector3(0.02, 0.64, 0.64), Build.material(Color(0.07, 0.07, 0.08), 0.8))
	grille.mesh = CylinderMesh.new()
	(grille.mesh as CylinderMesh).top_radius = 0.32
	(grille.mesh as CylinderMesh).bottom_radius = 0.32
	(grille.mesh as CylinderMesh).height = 0.02
	grille.rotation.z = PI / 2.0
	_machine(unit, "ControlBox", Vector3(UNIT_SIZE.x + 0.06, 1.2, 0.55), Vector3(0.12, 0.32, 0.45),
		Build.material(Color(0.5, 0.52, 0.52), 0.5))
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.05, 0.12, 0.06)
	glow.emission_enabled = true
	glow.emission = DISPLAY_GREEN
	glow.emission_energy_multiplier = 1.4
	_machine(unit, "Display", Vector3(UNIT_SIZE.x + 0.125, 1.25, 0.5), Vector3(0.01, 0.06, 0.14),
		glow)
	var socket := Vector3(PLUG_OUT, 1.05, 0.9)
	var plug := Vector3(UNIT_SIZE.x, 0.5, 0.9)
	var cable := _machine(unit, "Cable", (plug + socket) / 2.0, Vector3.ONE,
		Build.material(Color(0.03, 0.03, 0.03), 0.7))
	var wire := CylinderMesh.new()
	wire.top_radius = 0.016
	wire.bottom_radius = 0.016
	wire.height = plug.distance_to(socket)
	cable.mesh = wire
	cable.basis = Basis(Vector3.UP.cross(socket - plug).normalized(), Vector3.UP.angle_to(
		socket - plug))
	var post := _machine(unit, "PlugPost", Vector3(PLUG_OUT + 0.12, 0.6, 0.9),
		Vector3(0.1, 1.2, 0.1), metal)
	_machine(post, "Socket", Vector3(-0.09, 0.45, 0.0), Vector3(0.12, 0.2, 0.15),
		Build.material(Color(0.72, 0.08, 0.06), 0.5))
	var stop := CollisionShape3D.new()
	var stub := BoxShape3D.new()
	stub.size = Vector3(0.1, 1.2, 0.1)
	stop.shape = stub
	_body.add_child(stop)
	stop.global_position = post.global_position


## A machine's part under `parent`, at `at` in its frame, a box of `size` in `paint`, faded out
## past MACHINE_RANGE.
func _machine(parent: Node3D, label: String, at: Vector3, size: Vector3,
		paint: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var box := BoxMesh.new()
	box.size = size
	part.mesh = box
	part.material_override = paint
	part.visibility_range_end = MACHINE_RANGE
	parent.add_child(part)
	part.position = at
	return part


## The wharf's cameras (spec §9.4's "switched-off cameras"): each a housing with its sun shield
## on a wall bracket, aimed down at the gate or the berth, nothing lit on it.
func _cameras(metal: Material) -> void:
	for index in range(CAMERAS.size()):
		var at: Vector3 = CAMERAS[index][0]
		var aim: Vector3 = CAMERAS[index][1]
		var camera := Node3D.new()
		camera.name = "WharfCamera%d" % (index + 1)
		add_child(camera)
		camera.global_transform = Transform3D(Basis.looking_at(aim - at, Vector3.UP), to_global(at))
		var housing := Build.material(Color(0.86, 0.86, 0.83), 0.4)
		_machine(camera, "Housing", Vector3(0.0, 0.0, -0.05), Vector3(0.13, 0.12, 0.32), housing)
		_machine(camera, "SunShield", Vector3(0.0, 0.075, -0.08), Vector3(0.17, 0.01, 0.38),
			housing)
		_machine(camera, "Bracket", Vector3(0.0, -0.02, 0.18), Vector3(0.04, 0.04, 0.22), metal)


func inside(at: Vector3) -> bool:
	return TERMINAL.has_point(Vector2(at.x, at.z))


func _paving(slab: Material) -> void:
	var plane := PlaneMesh.new()
	plane.size = TERMINAL.size
	var paving := Build.instance(self, Vector3(TERMINAL.get_center().x, SLAB_TOP,
		TERMINAL.get_center().y), plane, slab)
	paving.name = "Slab"


func _access(asphalt: Material, lamp_post: Callable) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := ACCESS[0]
	var b := ACCESS[1]
	var right := (b - a).normalized().cross(Vector3.UP)
	var half := 3.3
	var corners := [a - right * half, b - right * half, a + right * half, b + right * half]
	var across := [0.0, 0.0, 1.0, 1.0]
	for index in [0, 1, 2, 2, 1, 3]:
		tool.set_color(Color(across[index], half / 8.0, 0.0))
		tool.set_normal(Vector3.UP)
		var at: Vector3 = corners[index]
		tool.set_uv(Vector2(at.x, at.z))
		tool.add_vertex(at + Vector3.UP * 0.005)
	var road := MeshInstance3D.new()
	road.name = "AccessRoad"
	road.mesh = tool.commit()
	road.material_override = asphalt
	add_child(road)
	for x in [766.0, 806.0]:
		lamp_post.call(Vector3(x, 0.0, ACCESS[0].z - half - 1.6), 0.0)


func _fence() -> void:
	var fence := Fence.new()
	var west := TERMINAL.position.x
	var south := TERMINAL.position.y
	var north := TERMINAL.end.y
	var pieces := [
		[Vector2(QUAY_X - 2.0, south), Vector2(west, south), Vector3.FORWARD],
		[Vector2(west, south), Vector2(west, GATE.z - GATE_WIDE / 2.0), Vector3.LEFT],
		[Vector2(west, GATE.z + GATE_WIDE / 2.0), Vector2(west, north), Vector3.LEFT],
		[Vector2(west, north), Vector2(QUAY_X - 2.0, north), Vector3.BACK],
	]
	for piece: Array in pieces:
		var a: Vector2 = piece[0]
		var b: Vector2 = piece[1]
		fence.run(self, _body, Vector3(a.x, SLAB_TOP, a.y), Vector3(b.x, SLAB_TOP, b.y), piece[2])
		fence_runs.append({"from": a, "to": b})
	var leaf := Build.box(self, Vector3(west - 0.35, 1.2, GATE.z + GATE_WIDE / 2.0 + 3.6),
		Vector3(0.08, 2.2, GATE_WIDE), fence.galvanised)
	leaf.name = "GateLeafOpen"


func _gatehouse(concrete: Material, metal: Material) -> void:
	var cladding := Build.material(Color(0.32, 0.34, 0.33), 0.7)
	var hut := Node3D.new()
	hut.name = "Gatehouse"
	add_child(hut)
	hut.global_position = to_global(GATEHOUSE)
	_hut(hut, cladding, concrete, metal)
	Build.box(self, GATEHOUSE + Vector3.UP * (GATEHOUSE_SIZE.y + 0.08),
		GATEHOUSE_SIZE + Vector3(0.5, 0.16 - GATEHOUSE_SIZE.y, 0.5), metal).name = "GatehouseRoof"
	var window := StandardMaterial3D.new()
	window.albedo_color = Color(0.2, 0.18, 0.14)
	window.emission_enabled = true
	window.emission = Color(1.0, 0.86, 0.6)
	window.emission_energy_multiplier = 1.2
	Build.box(hut, Vector3(-GATEHOUSE_SIZE.x / 2.0 + HUT_WALL + 0.01, GATEHOUSE_SIZE.y - 0.25,
		0.0), Vector3(0.02, 0.3, 1.2), window).name = "GatehouseGlow"
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.86, 0.6)
	lamp.light_energy = 0.35
	lamp.omni_range = 4.0
	add_child(lamp)
	lamp.position = GATEHOUSE + Vector3(GATEHOUSE_SIZE.x / 2.0 + 1.0, 1.8, 0.0)
	var shape := BoxShape3D.new()
	shape.size = GATEHOUSE_SIZE
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = GATEHOUSE + Vector3.UP * GATEHOUSE_SIZE.y / 2.0
	_body.add_child(collision)


## The gatehouse's shell (its floor, walls and ceiling, the east wall round its window and the
## glass), its desk and chair, and the watchman seated facing the gate lane.
func _hut(hut: Node3D, cladding: Material, concrete: Material, metal: Material) -> void:
	var half := GATEHOUSE_SIZE / 2.0
	var high := GATEHOUSE_SIZE.y
	Build.box(hut, Vector3(0.0, 0.05, 0.0), Vector3(GATEHOUSE_SIZE.x, 0.1, GATEHOUSE_SIZE.z),
		concrete)
	Build.box(hut, Vector3(0.0, high - HUT_WALL / 2.0, 0.0), Vector3(GATEHOUSE_SIZE.x, HUT_WALL,
		GATEHOUSE_SIZE.z), cladding)
	Build.box(hut, Vector3(-half.x + HUT_WALL / 2.0, high / 2.0, 0.0), Vector3(HUT_WALL, high,
		GATEHOUSE_SIZE.z), cladding)
	var north := half.z - HUT_WALL / 2.0
	Build.box(hut, Vector3(0.0, high / 2.0, -north), Vector3(GATEHOUSE_SIZE.x, high, HUT_WALL),
		cladding)
	var east := half.x - HUT_WALL / 2.0
	var sill := HUT_WINDOW.y
	var head := HUT_WINDOW.y + HUT_WINDOW_SIZE.y
	Build.box(hut, Vector3(0.0, sill / 2.0, north), Vector3(GATEHOUSE_SIZE.x, sill, HUT_WALL),
		cladding)
	Build.box(hut, Vector3(0.0, (head + high) / 2.0, north), Vector3(GATEHOUSE_SIZE.x, high - head,
		HUT_WALL), cladding)
	var left := NORTH_WINDOW_X - HUT_WINDOW_SIZE.x / 2.0
	var right := NORTH_WINDOW_X + HUT_WINDOW_SIZE.x / 2.0
	Build.box(hut, Vector3((left - half.x) / 2.0, (sill + head) / 2.0, north),
		Vector3(left + half.x, HUT_WINDOW_SIZE.y, HUT_WALL), cladding)
	Build.box(hut, Vector3((right + half.x) / 2.0, (sill + head) / 2.0, north), Vector3(half.x
		- right, HUT_WINDOW_SIZE.y, HUT_WALL), cladding)
	Build.box(hut, Vector3(east, sill / 2.0, 0.0), Vector3(HUT_WALL, sill, GATEHOUSE_SIZE.z),
		cladding)
	Build.box(hut, Vector3(east, (head + high) / 2.0, 0.0), Vector3(HUT_WALL, high - head,
		GATEHOUSE_SIZE.z), cladding)
	var jamb := (GATEHOUSE_SIZE.z - HUT_WINDOW_SIZE.x) / 2.0
	for side in [-1.0, 1.0]:
		Build.box(hut, Vector3(east, (sill + head) / 2.0, side * (half.z - jamb / 2.0)),
			Vector3(HUT_WALL, HUT_WINDOW_SIZE.y, jamb), cladding)
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.55, 0.62, 0.62, 0.22)
	glass.roughness = 0.05
	glass.metallic_specular = 0.8
	for pane_at: Array in [["GatehouseGlassEast", Vector3(east, (sill + head) / 2.0, 0.0),
		Vector3(0.012, HUT_WINDOW_SIZE.y, HUT_WINDOW_SIZE.x)], ["GatehouseGlassNorth",
		Vector3(NORTH_WINDOW_X, (sill + head) / 2.0, north), Vector3(HUT_WINDOW_SIZE.x,
		HUT_WINDOW_SIZE.y, 0.012)]]:
		var pane := Build.box(hut, pane_at[1], pane_at[2], glass)
		pane.name = pane_at[0]
		pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var seat := hut.to_global(WATCH_SEAT)
	var yaw := atan2(GATE.x - seat.x, GATE.z - seat.z)
	var front := Vector3(sin(yaw), 0.0, cos(yaw))
	var desk := Build.box(hut, WATCH_SEAT + front * 0.55 + Vector3.UP * 0.78, Vector3(1.3, 0.04,
		0.6), metal)
	desk.rotation.y = yaw
	var chair := CHAIR.instantiate() as Node3D
	chair.name = "WatchChair"
	hut.add_child(chair)
	chair.position = WATCH_SEAT - front * 0.06 + Vector3.UP * 0.1
	chair.rotation.y = yaw
	var watchman := Worker.new()
	watchman.name = "Watchman"
	hut.add_child(watchman)
	watchman.setup(WATCHMAN, Transform3D(Basis(Vector3.UP, yaw), seat + Vector3.UP * 0.1),
		[["SitIdle", 0.0]], 5104)


func _containers(yard: Node3D) -> void:
	var draw := RandomNumberGenerator.new()
	draw.seed = 35903
	for corner in BLOCKS:
		for row in range(ROWS):
			var z := corner.y + row * ROW_PITCH
			var x := corner.x
			for slot in range(3):
				var kind := "Container40HC" if draw.randf() < 0.3 else "Container40"
				var length := 12.192
				var high := draw.randi_range(2, 4)
				stacks.append([kind, Transform3D(Basis.IDENTITY, Vector3(x + length / 2.0, SLAB_TOP,
					z)), high])
				x += length + BOX_GAP
	yard.call("stack", self, _body, stacks, 35903)


func _crane() -> void:
	crane = CRANE.instantiate() as Node3D
	crane.name = "HarbourCrane"
	add_child(crane)
	crane.rotation.y = PI / 2.0
	crane.position = Vector3.UP * SLAB_TOP
	var house := _part(crane, "Crane_Installations_Mat")
	var middle := house.get_center() if house.size != Vector3.ZERO else Vector3.ZERO
	crane.position += Vector3(CRANE_AT.x - middle.x, 0.0, CRANE_AT.z - middle.z)
	var shape := BoxShape3D.new()
	shape.size = CRANE_BASE
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = CRANE_AT + Vector3.UP * CRANE_BASE.y / 2.0
	_body.add_child(collision)
	for height in [36.0, 20.0]:
		var warning := OmniLight3D.new()
		warning.light_color = Color(1.0, 0.1, 0.05)
		warning.light_energy = 1.2
		warning.omni_range = 4.0
		add_child(warning)
		warning.position = CRANE_AT + Vector3(0.0, height, 0.0)


func _cordon() -> void:
	var a := CORDON.position
	var b := CORDON.end
	var spots: Array[Vector2] = []
	for step in range(4):
		spots.append(Vector2(lerpf(a.x, b.x, step / 3.0), a.y))
	for side: float in [a.x, b.x]:
		for step in [1, 2]:
			spots.append(Vector2(side, lerpf(a.y, b.y, step / 2.0)))
	for index in range(spots.size()):
		var cone := CONE.instantiate() as Node3D
		cone.name = "TrafficCone"
		add_child(cone)
		cone.position = Vector3(spots[index].x, SLAB_TOP, spots[index].y)
		cone.rotation.y = CORDON_TURNS[index]
		cones.append(cone)


## The world box of the crane's part painted with `material` (its machinery house), to stand it by.
func _part(model: Node3D, material: String) -> AABB:
	for found in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		for index in range(mesh.mesh.get_surface_count()):
			var made := mesh.mesh.surface_get_material(index)
			if made != null and made.resource_name == material:
				return mesh.global_transform * mesh.get_aabb()
	return AABB()


## A high mast as ports use: a tapered galvanised pole and at its top a ring of floods.
func _masts(metal: Material, rain: Node) -> void:
	for index in range(MASTS.size()):
		var at := MASTS[index]
		var mast := Node3D.new()
		mast.name = "HighMast%d" % (index + 1)
		add_child(mast)
		mast.position = at
		var pole := MeshInstance3D.new()
		var taper := CylinderMesh.new()
		taper.top_radius = 0.16
		taper.bottom_radius = 0.38
		taper.height = MAST_TALL
		pole.mesh = taper
		pole.material_override = metal
		pole.position = Vector3.UP * MAST_TALL / 2.0
		mast.add_child(pole)
		var ring := MeshInstance3D.new()
		var crown := CylinderMesh.new()
		crown.top_radius = 1.2
		crown.bottom_radius = 1.2
		crown.height = 0.5
		ring.mesh = crown
		ring.material_override = metal
		ring.position = Vector3.UP * MAST_TALL
		mast.add_child(ring)
		for turn in range(MAST_FLOODS):
			var light := SpotLight3D.new()
			light.light_color = SODIUM
			light.light_energy = MAST_ENERGY
			light.spot_range = MAST_REACH
			light.spot_angle = 68.0
			light.spot_attenuation = 1.2
			light.shadow_enabled = index == 0 and turn == 0
			mast.add_child(light)
			light.position = Vector3(0.0, MAST_TALL - 0.4, 0.0)
			var heading := TAU * turn / MAST_FLOODS + index
			var aim := Vector3(cos(heading), 0.0, sin(heading)) * 16.0
			light.look_at(mast.global_position + aim, Vector3.UP)
			floods.append(light)
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.8, 3.0, 0.8)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = at + Vector3.UP * 1.5
		_body.add_child(collision)
		masts.append(mast)
		_rain = rain
		mast_rain.append(rain.call("add_volume", rain.get_script().get_script_constant_map()[
			"FLOOD_HIGH"], Transform3D(Basis.IDENTITY, at + Vector3(0.0, RAIN_FROM, 0.0))))


## Dead Freight's ambush (spec §6.3: every floodlight dies, one by one): flood `index` out; a
## mast's rain goes dark with its last flood.
func put_out(index: int) -> void:
	floods[index].visible = false
	var mast := int(index / float(MAST_FLOODS))
	for turn in range(MAST_FLOODS):
		if floods[mast * MAST_FLOODS + turn].visible:
			return
	if _rain != null:
		_rain.call("set_dark", mast_rain[mast], true)


## Every floodlight on again, the rain falling in them.
func light_all() -> void:
	for flood in floods:
		flood.visible = true
	if _rain != null:
		for volume in mast_rain:
			_rain.call("set_dark", volume, false)


func flood_count() -> int:
	return floods.size()


func lit_floods() -> int:
	return floods.filter(func(flood: SpotLight3D) -> bool: return flood.visible).size()


## Whether any mast's rain still falls in its light.
func rain_lit() -> bool:
	return _rain != null and mast_rain.any(func(volume: Node3D) -> bool:
		return not bool(_rain.call("is_dark", volume)))


## Cast-iron mooring bollards along the quay's edge every BOLLARD_EVERY, and rubber cylinder
## fenders hung on its wall between them.
func _quay_edge(metal: Material) -> void:
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.05, 0.05, 0.055)
	iron.roughness = 0.6
	iron.metallic = 0.4
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.03, 0.03, 0.03)
	rubber.roughness = 0.85
	var z := TERMINAL.position.y + 6.0
	while z < TERMINAL.end.y - 4.0:
		var post := Node3D.new()
		post.name = "Bollard"
		add_child(post)
		post.position = Vector3(QUAY_X - 0.9, SLAB_TOP, z)
		Build.cylinder(post, Vector3.UP * 0.3, 0.17, 0.6, iron)
		Build.cylinder(post, Vector3.UP * 0.62, 0.24, 0.08, iron)
		bollards.append(post)
		var shape := CylinderShape3D.new()
		shape.radius = 0.24
		shape.height = 0.7
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = post.position + Vector3.UP * 0.35
		_body.add_child(collision)
		var fender := MeshInstance3D.new()
		var roll := CylinderMesh.new()
		roll.top_radius = 0.3
		roll.bottom_radius = 0.3
		roll.height = 1.8
		fender.mesh = roll
		fender.material_override = rubber
		fender.name = "Fender"
		add_child(fender)
		fender.position = Vector3(QUAY_X + 0.6, SLAB_TOP - 1.3, z + BOLLARD_EVERY / 2.0)
		fenders.append(fender)
		z += BOLLARD_EVERY


func _berth() -> void:
	var yellow := StandardMaterial3D.new()
	yellow.albedo_color = Color(0.85, 0.68, 0.1)
	yellow.roughness = 0.7
	var half := BERTH_SIZE / 2.0
	for side in [[Vector3(-half.x, 0.0, 0.0), Vector3(0.12, 0.01, BERTH_SIZE.y)],
			[Vector3(half.x, 0.0, 0.0), Vector3(0.12, 0.01, BERTH_SIZE.y)],
			[Vector3(0.0, 0.0, -half.y), Vector3(BERTH_SIZE.x, 0.01, 0.12)],
			[Vector3(0.0, 0.0, half.y), Vector3(BERTH_SIZE.x, 0.01, 0.12)]]:
		Build.box(self, BERTH + side[0] + Vector3.UP * (SLAB_TOP + 0.01), side[1], yellow).name = \
			"BerthLine"
	var name_plate := Label3D.new()
	name_plate.name = "BerthName"
	name_plate.text = "BERTH 2"
	name_plate.font_size = 220
	name_plate.pixel_size = 0.004
	name_plate.modulate = Color(0.85, 0.68, 0.1)
	name_plate.shaded = true
	name_plate.double_sided = false
	add_child(name_plate)
	name_plate.position = BERTH + Vector3(-half.x - 1.6, SLAB_TOP + 0.015, 0.0)
	name_plate.rotation = Vector3(-PI / 2.0, PI / 2.0, 0.0)
