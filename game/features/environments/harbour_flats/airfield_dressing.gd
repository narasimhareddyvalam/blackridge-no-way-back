extends Node3D
## The airfield made livelier (C87; the author, 2026-12-19: "make the locations more lively, add
## lot of props, make it interesting, download already existing old abondanded places or oil rig
## places etc for those locations", then "i dont like airfield and the hanger office"; design
## docs/superpowers/specs/2026-12-19-lively-places-design.md), built by `airfield.gd`:
## - The field's east corner, inside its fence and well south of the runway's object-free area,
##   gone derelict as an old general-aviation corner does: a second hangar, older and smaller than
##   the charter's, its cladding rusted, panels gone from its back, its east side and its roof, one
##   door leaf hanging half across its opening and the other fallen in front of it; a disused fuel
##   farm, its rusted tank, a skid of two pressure tanks and a 500-gallon propane tank inside a
##   concrete kerb (an oil store's secondary containment, 40 CFR 112.7(c)), a pipe run beside it;
##   a worn shed with gas bottles by it, a site trailer, a rusty car trailer, a burn barrel, and
##   drums about them, some on their sides. No lamp lights the corner.
## - In the charter's hangar, under its high-bay lights: an old plane's wreck (a Piaggio P.166's
##   fuselage, its wings gone) along the west wall, kept for parts, and drums and gas bottles by the
##   back wall, clear of the way from the door to the office.
## - The office furnished as a small airfield's operations office: two filing cabinets and a locker,
##   a work desk with a monitor, keyboard, desk phone, a handheld radio, notepads and a thermos, an
##   office chair, a notice board with notices pinned to it, a wall chart, a clock, a first-aid box,
##   a fire extinguisher (its top 1.2 m up, under NFPA 10's 1.53 m), a bin; clear of where Lily
##   waits, the way from the door to her, the door's swing and the office scene's own desk, chair
##   and minder (`office_scene.gd`).
## Each prop is solid where a real one would be (a box round it), each standing on the ground or
## its hangar's floor. The spots, turns and clusters are Claude Code's choices; the models are
## `tools/art/convert_lively_places.py`'s, at their real sizes.

const Build = preload("res://shared/components/mesh_builder.gd")
const Prop = preload("res://shared/components/prop_placer.gd")
const ART := "res://features/environments/harbour_flats/art/%s/%s.glb"
const BOOTH := "res://features/environments/industrial_loop/art/booth/models/%s/%s.%s"
const CHAIR = preload("res://features/environments/industrial_loop/art/depot/office_chair.glb")
## The ground the corner stands on (the flats' land, `harbour_flats.gd`'s LAND_TOP), and the
## hangars' floors (their slabs' top).
const LAND := -0.12
const TOP := -0.1
const FLOOR := TOP + 0.1
## The derelict hangar: its middle, its size (its walls 7 m to the eaves), its door opening, its
## roof's rise, its bays along its length and its back wall's panels; which panels are gone (the
## back wall's counted from the west, the east wall's and the roof's east slope's from the front).
const DERELICT_AT := Vector3(1225.0, 0.0, -110.0)
const DERELICT_SIZE := Vector3(24.0, 7.0, 20.0)
const DERELICT_DOOR := Vector2(18.0, 6.0)
const DERELICT_RIDGE := 1.5
const DERELICT_BAY := 5.0
const PANEL := 4.8
const BACK_GONE: Array[int] = [3]
const EAST_GONE: Array[int] = [0]
const ROOF_GONE: Array[int] = [1, 2]
const RUST := Color(0.66, 0.42, 0.3)
const FRAME_RUST := Color(0.45, 0.3, 0.22)
## The fuel farm's kerb: the ground it closes in (x, z), its height and thickness.
const KERB := Rect2(1113.0, -105.5, 22.5, 14.5)
const KERB_SIZE := Vector2(0.6, 0.3)
## Each prop: its name, its model, where it stands (x, z), its turn about the vertical and, for a
## drum on its side, its roll about its own axis (degrees); in the corner, then in the hangar.
const CORNER: Array = [
	["FuelTank", "rusted_tank", Vector2(1118.0, -100.5), 15.0, 0.0],
	["TankSkid", "chemical_tanks", Vector2(1130.0, -100.5), 90.0, 0.0],
	["PropaneTank", "propane_tank", Vector2(1125.0, -94.0), 90.0, 0.0],
	["FuelPipes", "rusted_pipes", Vector2(1124.5, -109.0), 0.0, 0.0],
	["Shed", "worn_shed", Vector2(1160.0, -92.0), 180.0, 0.0],
	["GasBottles", "gas_bottles", Vector2(1154.6, -90.2), 20.0, 0.0],
	["SiteTrailer", "site_trailer", Vector2(1196.0, -94.0), 90.0, 0.0],
	["CarTrailer", "car_trailer", Vector2(1180.0, -102.0), 70.0, 0.0],
	["BurnBarrel", "barrel_stove", Vector2(1190.5, -100.8), 0.0, 0.0],
	["OilDrum1", "red_oil_drum", Vector2(1139.6, -97.0), 0.0, 0.0],
	["OilDrum2", "blue_oil_drum", Vector2(1140.4, -97.7), 40.0, 0.0],
	["OilDrum3", "red_oil_drum", Vector2(1141.6, -96.2), 30.0, 90.0],
	["OilDrum4", "blue_oil_drum", Vector2(1200.6, -98.0), 10.0, 0.0],
	["OilDrum5", "red_oil_drum", Vector2(1201.4, -98.7), 75.0, 0.0],
	["OilDrum6", "blue_oil_drum", Vector2(1238.6, -122.6), 0.0, 0.0],
	["OilDrum7", "red_oil_drum", Vector2(1239.8, -123.6), 110.0, 90.0],
	["OilDrum8", "blue_oil_drum", Vector2(1210.8, -121.0), 20.0, 0.0],
	["OilDrum9", "red_oil_drum", Vector2(1229.0, -104.0), 0.0, 0.0],
	["OilDrum10", "blue_oil_drum", Vector2(1230.2, -103.2), 60.0, 90.0],
	["OilDrum11", "red_oil_drum", Vector2(1163.6, -94.6), 50.0, 0.0],
	["OilDrum12", "blue_oil_drum", Vector2(1126.0, -112.5), 0.0, 0.0],
]
const HANGAR: Array = [
	["PlaneWreck", "plane_wreck", Vector2(948.8, -110.0), 180.0, 0.0],
	["HangarGasBottles", "gas_bottles", Vector2(956.0, -100.1), 0.0, 0.0],
	["OilDrum13", "red_oil_drum", Vector2(952.4, -100.2), 0.0, 0.0],
	["OilDrum14", "blue_oil_drum", Vector2(953.2, -100.1), 30.0, 0.0],
	["OilDrum15", "red_oil_drum", Vector2(952.8, -101.5), 80.0, 90.0],
]
## The office's furniture, in its own frame (`airfield.gd`'s office: 6.0 x 3.0 x 4.5 m, its door
## at x 1.1 in its front wall at z -2.25; the hangar's walls behind it, their faces at x 3.175 and
## z 2.425). A four-drawer letter file about 15 x 25 x 52 in, a steel locker about 15 x 18 x 72
## in, a desk 1.4 x 0.7 m with its top 0.76 m up, as the office scene's (Claude Code's figures).
const BACK_FACE := 2.425
const SIDE_FACE := 3.175
const FRONT_FACE := -2.175
const LEFT_FACE := -2.925
const CABINETS: Array[float] = [-0.35, 0.08]
const CABINET := Vector3(0.38, 1.32, 0.64)
const LOCKER_Z := -1.93
const LOCKER := Vector3(0.46, 1.83, 0.38)
const DESK_AT := Vector2(2.55, 0.35)
const DESK := Vector3(0.7, 0.76, 1.4)
const CHAIR_AT := Vector3(1.85, 0.0, 0.35)
const BOARD_AT := Vector3(-1.5, 1.55, BACK_FACE)
const BOARD := Vector2(1.2, 0.9)
const CHART_AT := Vector3(LEFT_FACE, 1.6, 1.0)
const CHART := Vector2(1.1, 0.8)
const CLOCK_AT := Vector3(-0.2, 2.3, FRONT_FACE)
const FIRST_AID_AT := Vector3(SIDE_FACE, 1.45, -1.0)
const EXTINGUISHER_AT := Vector3(2.0, 1.2, FRONT_FACE)
const BIN_AT := Vector3(2.4, 0.0, 1.3)

## Every prop on the airfield by name, those in the charter's hangar, the office's furniture.
var props := {}
var in_hangar: Array[String] = []
var office_furniture := {}
var derelict: Node3D
var derelict_at := DERELICT_AT
var derelict_size := DERELICT_SIZE


## Dresses `field`: `slab` the hangars' floors, `cladding` their walls, `metal` their frames,
## `concrete` the kerb's.
func build(field: Node3D, slab: Material, cladding: Material, metal: Material,
		concrete: Material) -> void:
	_derelict(slab, cladding, metal)
	_kerb(concrete)
	var inside := Rect2(DERELICT_AT.x - DERELICT_SIZE.x / 2.0, DERELICT_AT.z - DERELICT_SIZE.z / 2.0,
		DERELICT_SIZE.x, DERELICT_SIZE.z)
	for item: Array in CORNER:
		_prop(item, FLOOR if inside.has_point(item[2] as Vector2) else LAND)
	for item: Array in HANGAR:
		_prop(item, FLOOR)
		in_hangar.append(String(item[0]))
	_furnish(field.get("office") as Node3D)


func _tinted(surface: Material, colour: Color) -> Material:
	if surface is StandardMaterial3D:
		var tinted := (surface as StandardMaterial3D).duplicate() as StandardMaterial3D
		tinted.albedo_color = tinted.albedo_color * colour
		tinted.roughness = maxf(tinted.roughness, 0.85)
		return tinted
	return Build.material(colour, 0.85)


## A prop from `item` ([name, model, where, turn, roll]) standing on `ground`, solid.
func _prop(item: Array, ground: float) -> Node3D:
	var at := item[2] as Vector2
	var model := Prop.place(self, ART % [item[1], item[1]], String(item[0]), Vector3(at.x, ground,
		at.y), float(item[3]), float(item[4]))
	props[model.name] = model
	return model


## The derelict hangar, built as the charter's is (`airfield.gd`'s `_hangar`), older.
func _derelict(slab: Material, cladding: Material, metal: Material) -> void:
	derelict = Node3D.new()
	derelict.name = "DerelictHangar"
	add_child(derelict)
	derelict.position = DERELICT_AT
	var body := StaticBody3D.new()
	body.name = "DerelictBody"
	derelict.add_child(body)
	var rust := _tinted(cladding, RUST)
	var frame := _tinted(metal, FRAME_RUST)
	var half := DERELICT_SIZE / 2.0
	Build.box(derelict, Vector3(0.0, TOP + 0.05, 0.0), Vector3(DERELICT_SIZE.x, 0.1,
		DERELICT_SIZE.z), _tinted(slab, Color(0.72, 0.68, 0.62))).name = "DerelictFloor"
	for index in range(roundi(DERELICT_SIZE.x / PANEL)):
		if not BACK_GONE.has(index):
			_panel(body, Vector3(-half.x + PANEL * (index + 0.5), half.y, half.z), Vector3(PANEL,
				DERELICT_SIZE.y, 0.2), rust)
	var bays := roundi(DERELICT_SIZE.z / DERELICT_BAY)
	for side: float in [-1.0, 1.0]:
		for index in range(bays):
			if side > 0.0 and EAST_GONE.has(index):
				continue
			_panel(body, Vector3(side * half.x, half.y, -half.z + DERELICT_BAY * (index + 0.5)),
				Vector3(0.2, DERELICT_SIZE.y, DERELICT_BAY), rust)
	var front := -half.z
	var header := DERELICT_SIZE.y - DERELICT_DOOR.y
	_panel(body, Vector3(0.0, DERELICT_DOOR.y + header / 2.0, front), Vector3(DERELICT_SIZE.x,
		header, 0.2), rust)
	var post := (DERELICT_SIZE.x - DERELICT_DOOR.x) / 2.0
	for side: float in [-1.0, 1.0]:
		_panel(body, Vector3(side * (DERELICT_DOOR.x + post) / 2.0, DERELICT_DOOR.y / 2.0, front),
			Vector3(post, DERELICT_DOOR.y, 0.2), rust)
	_panel(body, Vector3(DERELICT_DOOR.x / 4.0, (DERELICT_DOOR.y - 0.1) / 2.0, front - 0.35),
		Vector3(DERELICT_DOOR.x / 2.0, DERELICT_DOOR.y - 0.1, 0.12), rust).name = "HangingLeaf"
	var fallen := Build.box(derelict, Vector3(-DERELICT_DOOR.x / 4.0 - 0.5, LAND + 0.06, front
		- 4.0), Vector3(DERELICT_DOOR.x / 2.0, 0.12, DERELICT_DOOR.y - 0.1), rust)
	fallen.rotation.y = deg_to_rad(8.0)
	fallen.name = "FallenLeaf"
	var slope := atan2(DERELICT_RIDGE, half.x)
	var run := sqrt(half.x * half.x + DERELICT_RIDGE * DERELICT_RIDGE)
	for side: float in [-1.0, 1.0]:
		for index in range(bays):
			if side > 0.0 and ROOF_GONE.has(index):
				continue
			var roof := Build.box(derelict, Vector3(side * half.x / 2.0, DERELICT_SIZE.y
				+ DERELICT_RIDGE / 2.0, -half.z + DERELICT_BAY * (index + 0.5)), Vector3(run, 0.15,
				DERELICT_BAY), rust)
			roof.rotation.z = -side * slope
			roof.name = "DerelictRoof"
	for index in range(bays + 1):
		var z := -half.z + DERELICT_BAY * index
		for side: float in [-1.0, 1.0]:
			Build.box(derelict, Vector3(side * (half.x - 0.35), half.y, z), Vector3(0.3,
				DERELICT_SIZE.y, 0.4), frame).name = "DerelictColumn"
			var rafter := Build.box(derelict, Vector3(side * half.x / 2.0, DERELICT_SIZE.y
				+ DERELICT_RIDGE / 2.0 - 0.4, z), Vector3(run, 0.5, 0.22), frame)
			rafter.rotation.z = -side * slope
			rafter.name = "DerelictRafter"
	props["DerelictHangar"] = derelict


func _panel(body: StaticBody3D, at: Vector3, size: Vector3, surface: Material) -> MeshInstance3D:
	var panel := Build.box(derelict, at, size, surface)
	panel.name = "DerelictWall"
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	body.add_child(collision)
	return panel


## The fuel farm's concrete kerb, a low wall round its tanks.
func _kerb(concrete: Material) -> void:
	var kerb := Node3D.new()
	kerb.name = "ContainmentKerb"
	add_child(kerb)
	var y := LAND + KERB_SIZE.x / 2.0
	var thick := KERB_SIZE.y
	var middle := KERB.get_center()
	for wall: Array in [[Vector3(middle.x, y, KERB.position.y + thick / 2.0), Vector3(KERB.size.x,
			KERB_SIZE.x, thick)], [Vector3(middle.x, y, KERB.end.y - thick / 2.0),
			Vector3(KERB.size.x, KERB_SIZE.x, thick)], [Vector3(KERB.position.x + thick / 2.0, y,
			middle.y), Vector3(thick, KERB_SIZE.x, KERB.size.y)], [Vector3(KERB.end.x - thick
			/ 2.0, y, middle.y), Vector3(thick, KERB_SIZE.x, KERB.size.y)]]:
		Build.box(kerb, wall[0] as Vector3, wall[1] as Vector3, concrete).name = "Kerb"
		Prop.solid(kerb, wall[0] as Vector3, wall[1] as Vector3)
	props["ContainmentKerb"] = kerb


func _furnish(office: Node3D) -> void:
	var room := Node3D.new()
	room.name = "Furniture"
	office.add_child(room)
	var steel := Build.material(Color(0.55, 0.56, 0.52), 0.55)
	var dark := Build.material(Color(0.16, 0.17, 0.18), 0.5)
	var wood := Build.material(Color(0.47, 0.36, 0.26), 0.7)
	for index in range(CABINETS.size()):
		_cabinet(room, "FilingCabinet%d" % (index + 1), Vector3(CABINETS[index], 0.0, BACK_FACE
			- 0.01 - CABINET.z / 2.0), steel, dark)
	_locker(room, steel, dark)
	_desk(room, wood, dark)
	var chair := CHAIR.instantiate() as Node3D
	chair.name = "OfficeChair"
	room.add_child(chair)
	chair.rotation.y = PI / 2.0
	Prop.fit(chair, office, CHAIR_AT)
	var chair_box := Prop.box_in(chair, chair.global_transform.affine_inverse())
	Prop.solid(chair, chair_box.get_center(), chair_box.size * Vector3(0.8, 1.0, 0.8))
	office_furniture["OfficeChair"] = chair
	var top := DESK.y
	for item: Array in [["Monitor", "dell_monitor", "glb", Vector3(2.72, top, 0.35), -PI / 2.0],
			["Keyboard", "keyboard", "glb", Vector3(2.4, top, 0.35), -PI / 2.0],
			["Phone", "desk_phone", "glb", Vector3(2.68, top, 0.9), -PI / 2.0 + 0.3],
			["Radio", "walkie_talkie", "glb", Vector3(2.6, top, -0.18), -PI / 2.0 - 0.4],
			["Notepads", "office_notepads", "gltf", Vector3(2.36, top, 0.74), -PI / 2.0 + 0.2],
			["Thermos", "modified_thermos", "gltf", Vector3(2.78, top, -0.05), 0.0]]:
		var model := (load(BOOTH % [item[1], item[1], item[2]]) as PackedScene).instantiate() \
			as Node3D
		model.name = String(item[0])
		room.add_child(model)
		model.rotation.y = float(item[4])
		Prop.fit(model, office, item[3] as Vector3)
		office_furniture[model.name] = model
	var clock := (load(BOOTH % ["wall_clock", "wall_clock", "gltf"]) as PackedScene).instantiate() \
		as Node3D
	clock.name = "WallClock"
	room.add_child(clock)
	Prop.fit(clock, office, CLOCK_AT, Vector3.FORWARD)
	office_furniture["WallClock"] = clock
	var first_aid := (load(BOOTH % ["medical_box", "medical_box", "gltf"]) as PackedScene) \
		.instantiate() as Node3D
	first_aid.name = "FirstAid"
	room.add_child(first_aid)
	first_aid.rotation.z = PI / 2.0
	Prop.fit(first_aid, office, FIRST_AID_AT, Vector3.RIGHT)
	office_furniture["FirstAid"] = first_aid
	_board(room, wood)
	_chart(room, dark)
	_extinguisher(room, dark)
	_bin(room, dark)


func _cabinet(room: Node3D, label: String, at: Vector3, steel: Material, dark: Material) -> void:
	var cabinet := Node3D.new()
	cabinet.name = label
	room.add_child(cabinet)
	cabinet.position = at
	Build.box(cabinet, Vector3(0.0, CABINET.y / 2.0, 0.0), CABINET, steel).name = "Body"
	for drawer in range(4):
		var y := CABINET.y * (drawer + 0.5) / 4.0
		Build.box(cabinet, Vector3(0.0, y, -CABINET.z / 2.0 - 0.006), Vector3(CABINET.x - 0.04,
			CABINET.y / 4.0 - 0.03, 0.012), steel).name = "Drawer"
		Build.box(cabinet, Vector3(0.0, y + 0.08, -CABINET.z / 2.0 - 0.02), Vector3(0.12, 0.02,
			0.02), dark).name = "Handle"
	Prop.solid(cabinet, Vector3(0.0, CABINET.y / 2.0, 0.0), CABINET)
	office_furniture[label] = cabinet


func _locker(room: Node3D, steel: Material, dark: Material) -> void:
	var locker := Node3D.new()
	locker.name = "Locker"
	room.add_child(locker)
	locker.position = Vector3(SIDE_FACE - 0.01 - LOCKER.x / 2.0, 0.0, LOCKER_Z)
	Build.box(locker, Vector3(0.0, LOCKER.y / 2.0, 0.0), LOCKER, steel).name = "Body"
	for vent in range(3):
		Build.box(locker, Vector3(-LOCKER.x / 2.0 - 0.004, LOCKER.y - 0.25 - vent * 0.05, 0.0),
			Vector3(0.008, 0.015, LOCKER.z - 0.14), dark).name = "Vent"
	Build.box(locker, Vector3(-LOCKER.x / 2.0 - 0.015, 1.05, LOCKER.z / 2.0 - 0.06), Vector3(0.02,
		0.14, 0.03), dark).name = "Handle"
	Prop.solid(locker, Vector3(0.0, LOCKER.y / 2.0, 0.0), LOCKER)
	office_furniture["Locker"] = locker


func _desk(room: Node3D, wood: Material, dark: Material) -> void:
	var desk := Node3D.new()
	desk.name = "WorkDesk"
	room.add_child(desk)
	desk.position = Vector3(DESK_AT.x, 0.0, DESK_AT.y)
	Build.box(desk, Vector3(0.0, DESK.y - 0.02, 0.0), Vector3(DESK.x, 0.04, DESK.z), wood).name = \
		"Top"
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0),
			Vector2(1.0, 1.0)]:
		Build.box(desk, Vector3(corner.x * (DESK.x / 2.0 - 0.04), (DESK.y - 0.04) / 2.0, corner.y
			* (DESK.z / 2.0 - 0.04)), Vector3(0.04, DESK.y - 0.04, 0.04), dark).name = "Leg"
	Build.box(desk, Vector3(DESK.x / 2.0 - 0.06, 0.45, 0.0), Vector3(0.02, 0.5, DESK.z - 0.12),
		dark).name = "ModestyPanel"
	Prop.solid(desk, Vector3(0.0, DESK.y / 2.0, 0.0), DESK)
	office_furniture["WorkDesk"] = desk


## A cork board with notices pinned on the back wall, over the office scene's desk.
func _board(room: Node3D, wood: Material) -> void:
	var board := Node3D.new()
	board.name = "NoticeBoard"
	room.add_child(board)
	board.position = BOARD_AT + Vector3(0.0, 0.0, -0.0125)
	Build.box(board, Vector3.ZERO, Vector3(BOARD.x, BOARD.y, 0.02), Build.material(Color(0.62,
		0.45, 0.28), 0.95)).name = "Cork"
	for edge: Array in [[Vector3(0.0, BOARD.y / 2.0, 0.0), Vector3(BOARD.x + 0.04, 0.03, 0.025)],
			[Vector3(0.0, -BOARD.y / 2.0, 0.0), Vector3(BOARD.x + 0.04, 0.03, 0.025)],
			[Vector3(BOARD.x / 2.0, 0.0, 0.0), Vector3(0.03, BOARD.y, 0.025)],
			[Vector3(-BOARD.x / 2.0, 0.0, 0.0), Vector3(0.03, BOARD.y, 0.025)]]:
		Build.box(board, edge[0] as Vector3, edge[1] as Vector3, wood).name = "Frame"
	var paper := Build.material(Color(0.92, 0.91, 0.86), 0.9)
	var yellow := Build.material(Color(0.95, 0.85, 0.4), 0.9)
	for sheet: Array in [[Vector2(-0.38, 0.15), 0.05, paper], [Vector2(-0.05, 0.2), -0.04, paper],
			[Vector2(0.3, 0.12), 0.08, yellow], [Vector2(-0.25, -0.22), -0.06, paper],
			[Vector2(0.2, -0.2), 0.03, paper]]:
		var at := sheet[0] as Vector2
		var note := Build.box(board, Vector3(at.x, at.y, -0.012), Vector3(0.21, 0.297, 0.002),
			sheet[2] as Material)
		note.rotation.z = float(sheet[1])
		note.name = "Notice"
	office_furniture["NoticeBoard"] = board


## A wall chart on the side wall: the local area's aeronautical chart, framed.
func _chart(room: Node3D, dark: Material) -> void:
	var chart := Node3D.new()
	chart.name = "WallChart"
	room.add_child(chart)
	chart.position = CHART_AT + Vector3(0.012, 0.0, 0.0)
	Build.box(chart, Vector3.ZERO, Vector3(0.02, CHART.y, CHART.x), dark).name = "Frame"
	Build.box(chart, Vector3(0.011, 0.0, 0.0), Vector3(0.002, CHART.y - 0.05, CHART.x - 0.05),
		Build.material(Color(0.78, 0.84, 0.7), 0.85)).name = "Land"
	Build.box(chart, Vector3(0.0125, 0.12, 0.25), Vector3(0.002, 0.3, 0.45), Build.material(Color(
		0.55, 0.7, 0.85), 0.85)).name = "Water"
	office_furniture["WallChart"] = chart


func _extinguisher(room: Node3D, dark: Material) -> void:
	var holder := Node3D.new()
	holder.name = "Extinguisher"
	room.add_child(holder)
	holder.position = EXTINGUISHER_AT + Vector3(0.0, 0.0, 0.08)
	var red := Build.material(Color(0.75, 0.06, 0.04), 0.4)
	Build.cylinder(holder, Vector3(0.0, -0.27, 0.0), 0.065, 0.42, red).name = "Cylinder"
	Build.cylinder(holder, Vector3(0.0, -0.03, 0.0), 0.02, 0.06, dark).name = "Valve"
	Build.box(holder, Vector3(0.0, 0.0, 0.0), Vector3(0.1, 0.02, 0.03), dark).name = "Lever"
	Build.box(holder, Vector3(0.055, -0.2, 0.0), Vector3(0.012, 0.32, 0.012), dark).name = "Hose"
	Build.box(holder, Vector3(0.0, -0.3, -0.07), Vector3(0.06, 0.12, 0.02), dark).name = "Bracket"
	office_furniture["Extinguisher"] = holder


func _bin(room: Node3D, dark: Material) -> void:
	var bin := Build.cylinder(room, BIN_AT + Vector3.UP * 0.16, 0.13, 0.32, dark, 0.15)
	bin.name = "Bin"
	office_furniture["Bin"] = bin
