extends Node3D
## Mission 2's office block (spec §6.2, "The escape's rules": "the warehouse floor with tall
## racking for cover; the drivers' room by the dock; stairs up to an office floor (the manager's
## office with the key cabinet, a corridor, a break room); a fire escape down to the yard. It's an
## office block on two floors inside the shed, as real warehouses are built"; rework Plan C part
## 2), built inside the east warehouse (`warehouse.gd`, x 232.3-267.7, z 108.5-131.5, its floor at
## the docks' 1.22 m):
##   the drivers' room in its north-west corner behind its man door (x 234.6): a coffee machine by
##     its window, which looks onto door 3's bay in its east wall; a TV, a table and chairs; its
##     door onto the floor in its south wall, standing open;
##   the office block in its south-west corner, two floors of painted block and board walls: on the
##     upper floor (4.62 m, 3.4 m over the warehouse's) a corridor along its north side with
##     windows onto the floor, the manager's office at its west end (the key cabinet on its north
##     wall, the fire door in the warehouse's west wall) and the break room at its east end; an open
##     steel stair along its north face rising east to a landing and the corridor's door;
##   the racking: double rows of the transfer shed's teardrop racking (`racking.gd`'s parts) running
##     along the warehouse, 3 m aisles between them: row A behind the dock's staging lane, broken
##     at door 3's main aisle, rows B and C beyond it east of the block; each row solid;
##   the fire escape: the fire door out onto a steel landing on the west wall and two steel flights
##     down it northward to the yard, a landing between (IBC 1011.8: no flight rises more than
##     12 ft), railed both sides.
## Every stair is 0.2 m risers and 0.28 m treads, underfoot one hidden incline along its nosings
## (as `dock_access.gd`'s), and is given to Ethan's feet (`stairs()`, `stair_steps.gd`); the fire
## door opens outward with E (the mission offers it), as an exit door does. The layout is Claude
## Code's draft for the author's look.

const Build = preload("res://shared/components/mesh_builder.gd")
const PlaceSound = preload("res://features/audio/life/place_sound.gd")
## The office's sounds (C85): each ceiling fixture's tubes buzzing, the fire door's push bar as it
## is opened, the coffee machine brewing when Ethan gets a coffee.
const FIRE_BAR = preload("res://features/audio/scenes/fire_door_bar.wav")
const BREWING = preload("res://features/audio/life/coffee_machine.wav")
const BUZZ_DB := -24.0
const Racking = preload("racking.gd")
const DOCK_FLOOR := 1.22
const UPPER := 4.62
const PAVING := 0.02
## The warehouse's walls' inner faces (west, south) and its west wall's outer face.
const WEST_IN := 232.484
const WEST_OUT := 232.284
const SOUTH_IN := 108.7
const NORTH_IN := 131.3
const PARTITION := 0.12
const BLOCKWORK := 0.15
const DOOR := Vector2(0.95, 2.13)
const SILL := 1.0
const HEAD := 2.1
const INCLINE_THICK := 0.3
const RAIL := 1.07
const HANDRAIL := 0.9
const RISE := 0.2
const TREAD := 0.28
const STAIR_WIDTH := 1.0
## The drivers' room: its door onto the floor and its window (each at its wall's outer face, its
## middle), the window's span along the east wall (z) and the room's ceiling over its floor.
const DRIVERS_ROOM := Rect2(232.5, 126.0, 5.8, 5.3)
const ROOM_DOOR := Vector3(237.2, DOCK_FLOOR, 126.0)
const ROOM_WINDOW := Vector3(238.3, DOCK_FLOOR, 129.4)
const ROOM_WINDOW_SPAN := Vector2(128.2, 130.6)
const ROOM_HIGH := 2.7
## The coffee machine by the window, made for the game (`tools/art/build_coffee_machine.py`, after
## Necta's Kikko Max Classic, 1830 mm high, 540 wide, 650 deep): its size as it stands, deep (x,
## its front toward the room) by high by wide, and its back's gap off the east wall.
const COFFEE_MACHINE = preload(
	"res://features/environments/industrial_loop/art/coffee_machine/coffee_machine.glb")
const COFFEE_MACHINE_SIZE := Vector3(0.65, 1.83, 0.54)
const COFFEE_MACHINE_OFF_WALL := 0.01
## The office block (x, z), its upper floor's slab and ceiling, the corridor's walls (z) and the
## partition between the manager's office and the break room (x).
const BLOCK := Rect2(232.484, 108.7, 12.016, 9.0)
const SLAB := 0.3
const STOREY := 2.75
const CORRIDOR := Vector2(116.02, 117.58)
const OFFICE_EAST := 238.3
const MANAGER_DOOR_X := 236.075
const BREAK_DOOR_X := 241.475
const LANDING_DOOR_X := 243.875
const CORRIDOR_WINDOWS := Vector2(233.0, 242.9)
const KEY_CABINET := Vector3(234.0, UPPER, 115.6)
## The open steel stair: the middle of its first riser's foot, its risers, its landing (x).
const STAIR_FOOT := Vector3(238.6, DOCK_FLOOR, 118.22)
const STAIR_RISERS := 17
const TOP_LANDING := Vector2(243.08, 244.5)
## The fire escape: the fire door's middle at the wall's outer face and its opening in the wall
## (z, y; `warehouse.gd` cuts it), the stair's span off the wall (x, clear of the downpipe at
## z 112.5), its top landing, its flights (each its first riser's z and its risers) and where its
## foot meets the yard.
const FIRE_DOOR := Vector3(WEST_OUT, UPPER, 111.0)
const FIRE_OPENING := Rect2(110.525, UPPER, 0.95, 2.13)
const ESCAPE_X := Vector2(230.9, 231.9)
const ESCAPE_TOP := Rect2(230.9, 110.2, 1.384, 1.7)
const FLIGHTS: Array[Vector2] = [Vector2(114.98, 12), Vector2(119.28, 11)]
const FIRE_FOOT := Vector3(231.4, 0.0, 120.8)
const OPEN_ANGLE := 95.0
const OPEN_SECONDS := 0.8
const DOOR_REACH := 1.3
## The racking's rows: each its west end (x), its bays and its north face (z); a double row's
## depth, back to back with a flue.
const ROWS: Array[Vector3] = [Vector3(240.29, 2, 123.79), Vector3(250.6, 6, 123.79),
	Vector3(250.6, 6, 118.5), Vector3(250.6, 6, 113.21)]
const ROW_DEEP := Racking.FRAME_DEEP * 2.0 + Racking.FLUE
const STOCK_SEED := 2602
const LIGHT := Color(0.98, 0.97, 0.92)

var fire_door_open := false
## How many times each of the office's event sounds has played, by name (the tests read it).
var played := {}
var _office_sound: AudioStreamPlayer3D
var _coffee_at := Vector3.ZERO

var _body: StaticBody3D
var _escape_body: StaticBody3D
var _fire_leaf: Node3D
var _swing := 0.0
var _stairs: Array[Dictionary] = []
var _meshes := {}
var _board := Build.material(Color(0.84, 0.82, 0.77), 0.85)
var _blockwork := Build.material(Color(0.7, 0.71, 0.69), 0.9)
var _grating := Build.material(Color(0.33, 0.34, 0.34), 0.5)
var _yellow := Build.material(Color(0.86, 0.66, 0.08), 0.45)
var _door_paint := Build.material(Color(0.42, 0.45, 0.47), 0.45)
var _dark := Build.material(Color(0.08, 0.08, 0.09), 0.5)
var _wood := Build.material(Color(0.55, 0.42, 0.3), 0.7)
var _glass: StandardMaterial3D
var _metal: Material
var _concrete: Material


func build(concrete: Material, metal: Material) -> void:
	_concrete = concrete
	_metal = metal
	_glass = Build.material(Color(0.62, 0.72, 0.78, 0.22), 0.08)
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_body = StaticBody3D.new()
	_body.name = "OfficeBlockBody"
	add_child(_body)
	_escape_body = StaticBody3D.new()
	_escape_body.name = "FireEscapeBody"
	add_child(_escape_body)
	_drivers_room()
	_ground_floor()
	_upper_floor()
	_office_stair()
	_racking()
	_fire_escape()
	_lights()
	_office_sounds()
	for node in find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_physics_process(false)


## Whether `at` stands in the drivers' room, on its floor.
func in_drivers_room(at: Vector3) -> bool:
	var room := Rect2(DRIVERS_ROOM.position.x, DRIVERS_ROOM.position.y + PARTITION,
		DRIVERS_ROOM.size.x - PARTITION, DRIVERS_ROOM.size.y - PARTITION)
	return room.has_point(Vector2(at.x, at.z)) and at.y > DOCK_FLOOR - 0.3 \
		and at.y < DOCK_FLOOR + ROOM_HIGH


## The block's stairs as Ethan's feet take them (`dock_access.gd`'s `stair()`): the office stair
## and the fire escape's two flights.
func stairs() -> Array[Dictionary]:
	return _stairs.duplicate()


func near_fire_door(at: Vector3) -> bool:
	return Vector2(at.x - (FIRE_DOOR.x + 0.6), at.z - FIRE_DOOR.z).length() < DOOR_REACH \
		and absf(at.y - UPPER) < 0.6


func open_fire_door() -> void:
	fire_door_open = true
	set_physics_process(true)
	_sounded(FIRE_BAR, FIRE_DOOR + Vector3.UP * 1.0, -4.0, "fire_door_bar")


## The coffee machine brewing as Ethan gets a coffee (the mission asks).
func brew_coffee() -> void:
	_sounded(BREWING, _coffee_at, -12.0, "coffee_machine")


## Each ceiling fixture's tubes buzzing, heard a few metres off.
func _office_sounds() -> void:
	var index := 0
	for child in get_children():
		if String(child.name).contains("CeilingFixture"):
			index += 1
			PlaceSound.place(self, "FixtureBuzz%d" % index, "fluorescent_buzz", BUZZ_DB,
				(child as Node3D).global_position, 2.0, 12.0)
	_office_sound = AudioStreamPlayer3D.new()
	_office_sound.name = "OfficeSound"
	_office_sound.unit_size = 4.0
	add_child(_office_sound)


func _sounded(stream: AudioStream, at: Vector3, volume: float, name: String) -> void:
	_office_sound.stream = stream
	_office_sound.volume_db = volume
	_office_sound.global_position = at
	_office_sound.play()
	played[name] = int(played.get(name, 0)) + 1


## As it stands before the night: the fire door shut.
func reset() -> void:
	fire_door_open = false
	_swing = 0.0
	if _fire_leaf != null:
		_fire_leaf.rotation.y = 0.0


func _physics_process(delta: float) -> void:
	var wanted := 1.0 if fire_door_open else 0.0
	_swing = move_toward(_swing, wanted, delta / OPEN_SECONDS)
	_fire_leaf.rotation.y = -deg_to_rad(OPEN_ANGLE) * smoothstep(0.0, 1.0, _swing)
	if is_equal_approx(_swing, wanted):
		set_physics_process(false)


func _drivers_room() -> void:
	var top := DOCK_FLOOR + ROOM_HIGH
	var east := DRIVERS_ROOM.end.x - PARTITION / 2.0
	var south := DRIVERS_ROOM.position.y + PARTITION / 2.0
	var window := Rect2(ROOM_WINDOW_SPAN.x, DOCK_FLOOR + SILL, ROOM_WINDOW_SPAN.y
		- ROOM_WINDOW_SPAN.x, HEAD - SILL)
	var windows: Array[Rect2] = [window]
	_wall(false, east, Vector2(DRIVERS_ROOM.position.y + PARTITION, NORTH_IN),
		Vector2(DOCK_FLOOR, top), PARTITION, windows, _board, "DriversRoomWall")
	_pane(Vector3(DRIVERS_ROOM.end.x - 0.012, window.get_center().y, window.get_center().x),
		Vector3(0.012, window.size.y, window.size.x), "DriversRoomWindow")
	var door := Rect2(ROOM_DOOR.x - DOOR.x / 2.0, DOCK_FLOOR, DOOR.x, DOOR.y)
	var doors: Array[Rect2] = [door]
	_wall(true, south, Vector2(WEST_IN, DRIVERS_ROOM.end.x), Vector2(DOCK_FLOOR, top), PARTITION,
		doors, _board, "DriversRoomWall")
	_solid_box(Vector3(door.position.x + 0.03, DOCK_FLOOR + DOOR.y / 2.0, south + PARTITION / 2.0
		+ DOOR.x / 2.0), Vector3(0.045, DOOR.y - 0.02, DOOR.x - 0.04), _wood, "DriversRoomDoor")
	_solid_box(Vector3((WEST_IN + DRIVERS_ROOM.end.x) / 2.0, top + 0.04, (DRIVERS_ROOM.position.y
		+ NORTH_IN) / 2.0), Vector3(DRIVERS_ROOM.end.x - WEST_IN, 0.08, NORTH_IN
		- DRIVERS_ROOM.position.y), _board, "DriversRoomCeiling")
	var machine := Vector3(DRIVERS_ROOM.end.x - PARTITION - COFFEE_MACHINE_OFF_WALL
		- COFFEE_MACHINE_SIZE.x / 2.0, DOCK_FLOOR, 127.67)
	_coffee_at = machine + Vector3.UP * 1.0
	var coffee_machine := COFFEE_MACHINE.instantiate() as Node3D
	coffee_machine.name = "CoffeeMachine"
	add_child(coffee_machine)
	coffee_machine.transform = Transform3D(Basis(Vector3.UP, -PI / 2.0), machine)
	_solid_box(machine + Vector3.UP * COFFEE_MACHINE_SIZE.y / 2.0, COFFEE_MACHINE_SIZE, null,
		"CoffeeMachine")
	Build.box(self, Vector3(WEST_IN + 0.04, DOCK_FLOOR + 1.75, 128.7), Vector3(0.05, 0.62,
		1.05), _dark).name = "Television"
	Build.box(self, Vector3(WEST_IN + 0.07, DOCK_FLOOR + 1.75, 128.7), Vector3(0.005, 0.56,
		0.98), Build.luminous(Color(0.35, 0.45, 0.6), 0.6)).name = "TelevisionScreen"
	var table := Vector3(233.9, DOCK_FLOOR, 129.0)
	_solid_box(table + Vector3.UP * 0.375, Vector3(0.8, 0.75, 1.2), _wood, "DriversRoomTable")
	for chair: Vector3 in [Vector3(234.55, 0.0, 128.6), Vector3(234.55, 0.0, 129.45),
			Vector3(233.25, 0.0, 129.0)]:
		var seat := Vector3(chair.x, DOCK_FLOOR, chair.z)
		Build.box(self, seat + Vector3.UP * 0.45, Vector3(0.42, 0.04, 0.42), _door_paint).name = \
			"Chair"
		var back := signf(chair.x - table.x) * 0.2
		Build.box(self, seat + Vector3(back, 0.7, 0.0), Vector3(0.03, 0.45, 0.4),
			_door_paint).name = "ChairBack"
	Build.box(self, Vector3(234.6, DOCK_FLOOR + 1.6, south + PARTITION / 2.0 + 0.012),
		Vector3(1.0, 0.7, 0.015), Build.material(Color(0.72, 0.6, 0.42), 0.9)).name = \
		"NoticeBoard"


func _ground_floor() -> void:
	var low := Vector2(DOCK_FLOOR, UPPER - SLAB)
	var none: Array[Rect2] = []
	_wall(true, BLOCK.end.y - BLOCKWORK / 2.0, Vector2(WEST_IN, BLOCK.end.x), low, BLOCKWORK, none,
		_blockwork, "BlockWall")
	_wall(false, BLOCK.end.x - BLOCKWORK / 2.0, Vector2(BLOCK.position.y, BLOCK.end.y
		- BLOCKWORK), low, BLOCKWORK, none, _blockwork, "BlockWall")
	Build.box(self, Vector3(234.0, DOCK_FLOOR + DOOR.y / 2.0, BLOCK.end.y + 0.025), Vector3(DOOR.x,
		DOOR.y, 0.04), _door_paint).name = "ShippingOfficeDoor"
	Build.text(self, "SHIPPING", Vector3(234.0, DOCK_FLOOR + 2.4, BLOCK.end.y + 0.03), 24,
		Color(0.1, 0.1, 0.1)).name = "ShippingOfficeSign"
	_solid_box(Vector3(BLOCK.get_center().x, UPPER - SLAB / 2.0, BLOCK.get_center().y),
		Vector3(BLOCK.size.x, SLAB, BLOCK.size.y), _concrete, "UpperFloor")


func _upper_floor() -> void:
	var storey := Vector2(UPPER, UPPER + STOREY)
	var windows := Rect2(CORRIDOR_WINDOWS.x, UPPER + SILL, CORRIDOR_WINDOWS.y - CORRIDOR_WINDOWS.x,
		HEAD - SILL)
	var landing_door := Rect2(LANDING_DOOR_X - DOOR.x / 2.0, UPPER, DOOR.x, DOOR.y)
	var north := BLOCK.end.y - PARTITION / 2.0
	var holes: Array[Rect2] = [windows, landing_door]
	var none: Array[Rect2] = []
	_wall(true, north, Vector2(WEST_IN, BLOCK.end.x), storey, PARTITION, holes, _board,
		"CorridorWall")
	for index in range(4):
		var share := float(index) / 3.0
		var x := lerpf(windows.position.x, windows.end.x, share)
		Build.box(self, Vector3(x, windows.get_center().y, north), Vector3(0.05, windows.size.y,
			PARTITION + 0.01), _metal).name = "WindowMullion"
	_pane(Vector3(windows.get_center().x, windows.get_center().y, north), Vector3(windows.size.x,
		windows.size.y, 0.012), "CorridorWindow")
	_wall(false, BLOCK.end.x - PARTITION / 2.0, Vector2(BLOCK.position.y, BLOCK.end.y - PARTITION),
		storey, PARTITION, none, _board, "OfficeWall")
	var doors: Array[Rect2] = [Rect2(MANAGER_DOOR_X - DOOR.x / 2.0, UPPER, DOOR.x, DOOR.y),
		Rect2(BREAK_DOOR_X - DOOR.x / 2.0, UPPER, DOOR.x, DOOR.y)]
	var corridor_wall := CORRIDOR.x - PARTITION / 2.0
	_wall(true, corridor_wall, Vector2(WEST_IN, BLOCK.end.x - PARTITION), storey, PARTITION, doors,
		_board, "OfficeWall")
	_wall(false, OFFICE_EAST + PARTITION / 2.0, Vector2(BLOCK.position.y, CORRIDOR.x - PARTITION),
		storey, PARTITION, none, _board, "OfficeWall")
	_solid_box(Vector3(BLOCK.get_center().x, UPPER + STOREY + 0.075, BLOCK.get_center().y),
		Vector3(BLOCK.size.x, 0.15, BLOCK.size.y), _concrete, "BlockRoof")
	Build.text(self, "MANAGER", Vector3(MANAGER_DOOR_X, UPPER + 2.35, CORRIDOR.x + 0.005), 20,
		Color(0.1, 0.1, 0.1)).name = "ManagerSign"
	_manager_office()
	_break_room()


func _manager_office() -> void:
	var desk := Vector3(236.4, UPPER, 110.6)
	_solid_box(desk + Vector3.UP * 0.375, Vector3(1.6, 0.75, 0.75), _wood, "ManagerDesk")
	Build.box(self, desk + Vector3(0.0, 0.95, 0.15), Vector3(0.55, 0.38, 0.04), _dark).name = \
		"ManagerMonitor"
	Build.box(self, desk + Vector3(0.0, 0.47, 0.75), Vector3(0.5, 0.06, 0.5), _dark).name = \
		"ManagerChair"
	_solid_box(Vector3(237.9, UPPER + 0.66, 114.9), Vector3(0.6, 1.32, 0.5), _door_paint,
		"FilingCabinet")
	var cabinet := Build.box(self, Vector3(KEY_CABINET.x, UPPER + 1.5, CORRIDOR.x - PARTITION
		- 0.045), Vector3(0.5, 0.6, 0.09), _door_paint)
	cabinet.name = "KeyCabinet"
	Build.box(self, Vector3(KEY_CABINET.x, UPPER + 1.5, CORRIDOR.x - PARTITION - 0.092),
		Vector3(0.46, 0.56, 0.004), _glass).name = "KeyCabinetGlass"
	var brass := Build.material(Color(0.72, 0.58, 0.28), 0.35)
	for index in range(8):
		var hook := Vector3(KEY_CABINET.x - 0.18 + (index % 4) * 0.12, UPPER + 1.65
			- floorf(index / 4.0) * 0.25, CORRIDOR.x - PARTITION - 0.07)
		Build.box(self, hook, Vector3(0.025, 0.06, 0.008), brass).name = "KeyTag"
	_fire_door_inside()


func _break_room() -> void:
	_solid_box(Vector3(241.2, UPPER + 0.375, 112.2), Vector3(1.2, 0.75, 1.2), _wood,
		"BreakRoomTable")
	_solid_box(Vector3(240.5, UPPER + 0.45, SOUTH_IN + 0.3), Vector3(3.0, 0.9, 0.6), _board,
		"BreakRoomCounter")
	_solid_box(Vector3(243.9, UPPER + 0.9, SOUTH_IN + 0.4), Vector3(0.7, 1.8, 0.7),
		Build.material(Color(0.88, 0.88, 0.86), 0.4), "BreakRoomFridge")
	Build.box(self, Vector3(240.0, UPPER + 1.05, SOUTH_IN + 0.3), Vector3(0.5, 0.3, 0.38),
		_dark).name = "Microwave"


## The fire door from the inside: its frame, its panic bar and the lit EXIT sign over it.
func _fire_door_inside() -> void:
	var z := FIRE_DOOR.z
	Build.box(self, Vector3(WEST_IN + 0.08, UPPER + 1.0, z), Vector3(0.06, 0.06, DOOR.x - 0.15),
		_metal).name = "PanicBar"
	Build.box(self, Vector3(WEST_IN + 0.04, UPPER + DOOR.y + 0.25, z), Vector3(0.05, 0.16, 0.4),
		Build.luminous(Color(0.1, 0.95, 0.35), 2.0)).name = "ExitSign"


func _office_stair() -> void:
	var up := Vector3.RIGHT
	var stair := _stair(STAIR_FOOT, up, STAIR_RISERS, TOP_LANDING.y - TOP_LANDING.x)
	_stairs.append(stair)
	_treads(_body, stair, _grating)
	var landing_y := DOCK_FLOOR + STAIR_RISERS * RISE
	var landing := Vector3((TOP_LANDING.x + TOP_LANDING.y) / 2.0, landing_y - 0.05,
		STAIR_FOOT.z)
	_solid_box(landing, Vector3(TOP_LANDING.y - TOP_LANDING.x, 0.1, STAIR_WIDTH), _grating,
		"StairLanding")
	var open_side := STAIR_FOOT.z + STAIR_WIDTH / 2.0 + 0.03
	_rail_stop(_body, stair, -1.0)
	_handrail(stair, -1.0, RAIL)
	_handrail(stair, 1.0, HANDRAIL)
	_guard(_body, Vector3(TOP_LANDING.x, landing_y, open_side), Vector3(TOP_LANDING.y,
		landing_y, open_side))
	_guard(_body, Vector3(TOP_LANDING.y - 0.03, landing_y, open_side), Vector3(TOP_LANDING.y
		- 0.03, landing_y, BLOCK.end.y + 0.02))
	for at: Vector3 in [Vector3(TOP_LANDING.x + 0.05, 0.0, open_side), Vector3(TOP_LANDING.y
			- 0.05, 0.0, open_side)]:
		Build.box(self, Vector3(at.x, (DOCK_FLOOR + landing_y - 0.1) / 2.0, at.z), Vector3(0.08,
			landing_y - 0.1 - DOCK_FLOOR, 0.08), _metal).name = "StairPost"


func _fire_escape() -> void:
	var top := UPPER
	var landing := Vector3(ESCAPE_TOP.get_center().x, top - 0.05, ESCAPE_TOP.get_center().y)
	_solid_box(landing, Vector3(ESCAPE_TOP.size.x, 0.1, ESCAPE_TOP.size.y), _grating,
		"FireEscapeLanding", _escape_body)
	var middle_x := (ESCAPE_X.x + ESCAPE_X.y) / 2.0
	var floor_y := top
	for index in range(FLIGHTS.size()):
		var flight := FLIGHTS[index]
		var risers := int(flight.y)
		floor_y -= risers * RISE
		var foot := Vector3(middle_x, floor_y, flight.x)
		var next_top := FLIGHTS[index + 1].x - (int(FLIGHTS[index + 1].y) - 1) * TREAD \
			if index + 1 < FLIGHTS.size() else foot.z
		var landing_depth := next_top - foot.z
		var stair := _stair(foot, Vector3.FORWARD, risers, ESCAPE_TOP.size.y if index == 0
			else (foot.z - (risers - 1) * TREAD) - FLIGHTS[index - 1].x)
		_stairs.append(stair)
		_treads(_escape_body, stair, _grating)
		_rail_stop(_escape_body, stair, 1.0)
		_rail_stop(_escape_body, stair, -1.0)
		_handrail(stair, 1.0, RAIL)
		_handrail(stair, -1.0, RAIL)
		if index + 1 < FLIGHTS.size():
			var between := Vector3(middle_x, floor_y - 0.05, foot.z + landing_depth / 2.0)
			_solid_box(between, Vector3(STAIR_WIDTH, 0.1, landing_depth), _grating,
				"FireEscapeLanding", _escape_body)
			for side: float in [ESCAPE_X.x - 0.03, ESCAPE_X.y + 0.03]:
				_guard(_escape_body, Vector3(side, floor_y, foot.z), Vector3(side, floor_y,
					next_top))
			for corner: Vector2 in [Vector2(ESCAPE_X.x + 0.05, foot.z + 0.05),
					Vector2(ESCAPE_X.x + 0.05, next_top - 0.05)]:
				Build.box(self, Vector3(corner.x, (floor_y - 0.1) / 2.0, corner.y), Vector3(0.08,
					floor_y - 0.1, 0.08), _metal).name = "FireEscapePost"
	_guard(_escape_body, Vector3(ESCAPE_TOP.position.x, top, ESCAPE_TOP.position.y + 0.03),
		Vector3(WEST_OUT, top, ESCAPE_TOP.position.y + 0.03))
	_guard(_escape_body, Vector3(ESCAPE_TOP.position.x + 0.03, top, ESCAPE_TOP.position.y),
		Vector3(ESCAPE_TOP.position.x + 0.03, top, ESCAPE_TOP.end.y))
	_guard(_escape_body, Vector3(ESCAPE_X.y + 0.03, top, ESCAPE_TOP.end.y - 0.03),
		Vector3(WEST_OUT, top, ESCAPE_TOP.end.y - 0.03))
	for corner: Vector2 in [Vector2(ESCAPE_TOP.position.x + 0.05, ESCAPE_TOP.position.y + 0.05),
			Vector2(ESCAPE_TOP.position.x + 0.05, ESCAPE_TOP.end.y - 0.05)]:
		Build.box(self, Vector3(corner.x, (top - 0.1) / 2.0, corner.y), Vector3(0.08, top - 0.1,
			0.08), _metal).name = "FireEscapePost"
	_fire_door_outside()


## The fire door: a steel leaf hinged at the opening's south jamb, swinging out onto the landing;
## its frame and the light over it.
func _fire_door_outside() -> void:
	var hinge := Node3D.new()
	hinge.name = "FireDoorHinge"
	add_child(hinge)
	hinge.position = Vector3(WEST_OUT - 0.02, UPPER, FIRE_OPENING.position.x)
	_fire_leaf = hinge
	var width := FIRE_OPENING.size.x - 0.03
	var height := FIRE_OPENING.size.y - 0.02
	Build.box(hinge, Vector3(0.0, height / 2.0 + 0.01, width / 2.0), Vector3(0.045, height, width),
		_door_paint).name = "FireDoor"
	var body := StaticBody3D.new()
	body.name = "FireEscapeDoor"
	hinge.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.05, height, width)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(0.0, height / 2.0 + 0.01, width / 2.0)
	body.add_child(collision)
	for edge: float in [FIRE_OPENING.position.x - 0.03, FIRE_OPENING.end.x + 0.03]:
		Build.box(self, Vector3(WEST_OUT - 0.01, UPPER + FIRE_OPENING.size.y / 2.0, edge),
			Vector3(0.04, FIRE_OPENING.size.y + 0.06, 0.06), _metal).name = "FireDoorFrame"
	Build.box(self, Vector3(WEST_OUT - 0.01, UPPER + FIRE_OPENING.size.y + 0.03, FIRE_DOOR.z),
		Vector3(0.04, 0.06, FIRE_OPENING.size.x + 0.12), _metal).name = "FireDoorFrame"
	Build.box(self, Vector3(WEST_OUT - 0.08, UPPER + FIRE_OPENING.size.y + 0.4, FIRE_DOOR.z),
		Vector3(0.14, 0.12, 0.24), _metal).name = "FireDoorLamp"


func _racking() -> void:
	var parts := Racking.Parts.instantiate() as Node3D
	for found in parts.find_children("*", "MeshInstance3D", true, false):
		_meshes[String(found.name)] = (found as MeshInstance3D).mesh
	parts.free()
	var placed := {"Frames": [], "Beams": [], "Decks": [], "Spacers": [], "Pallets": []}
	var loads := {}
	var draw := RandomNumberGenerator.new()
	draw.seed = STOCK_SEED
	var floor_y := DOCK_FLOOR
	for index in range(ROWS.size()):
		var row := ROWS[index]
		var bays := int(row.y)
		var west := row.x
		var east := west + bays * Racking.BAY + Racking.POST
		var lines: Array[float] = [row.z - Racking.FRAME_DEEP / 2.0, row.z - Racking.FRAME_DEEP
			- Racking.FLUE - Racking.FRAME_DEEP / 2.0]
		for line in lines:
			for k in range(bays + 1):
				var x := west + Racking.POST / 2.0 + k * Racking.BAY
				(placed["Frames"] as Array).append(Transform3D(Basis.IDENTITY, Vector3(x, floor_y,
					line)))
			for k in range(bays):
				var from := west + Racking.POST + k * Racking.BAY
				for level in Racking.LEVELS:
					var y := floor_y + level - Racking.BEAM_TALL
					(placed["Beams"] as Array).append(Transform3D(Basis.IDENTITY, Vector3(from, y,
						line + Racking.FRAME_DEEP / 2.0)))
					(placed["Beams"] as Array).append(Transform3D(Basis(Vector3.UP, PI),
						Vector3(from + Racking.BEAM_CLEAR, y, line - Racking.FRAME_DEEP / 2.0)))
					for quarter: float in [0.25, 0.75]:
						(placed["Decks"] as Array).append(Transform3D(Basis.IDENTITY, Vector3(from
							+ Racking.BEAM_CLEAR * quarter, floor_y + level - Racking.DECK_STEP,
							line)))
				_stock(draw, from, line, placed, loads)
		var middle := row.z - ROW_DEEP / 2.0
		for k in range(bays + 1):
			for height: float in [Racking.FRAME_TALL * 0.4, Racking.FRAME_TALL * 0.8]:
				(placed["Spacers"] as Array).append(Transform3D(Basis.IDENTITY, Vector3(west
					+ Racking.POST / 2.0 + k * Racking.BAY, floor_y + height, middle)))
		_solid_box(Vector3((west + east) / 2.0, floor_y + Racking.FRAME_TALL / 2.0, middle),
			Vector3(east - west, Racking.FRAME_TALL, ROW_DEEP + Racking.OVERHANG * 2.0), null,
			"RackRow%d" % (index + 1))
		for end: Array in [[west, -PI / 2.0], [east, PI / 2.0]]:
			var guard := MeshInstance3D.new()
			guard.name = "RackEndGuard%d" % (get_child_count())
			guard.mesh = _meshes["RowEndGuardDouble"]
			add_child(guard)
			guard.transform = Transform3D(Basis(Vector3.UP, float(end[1])), Vector3(float(end[0]),
				floor_y, middle))
	_many("RackFrames", "RackFrame", placed["Frames"])
	_many("RackBeams", "RackBeam", placed["Beams"])
	_many("RackDecks", "RackDeck", placed["Decks"])
	_many("RackSpacers", "RowSpacer", placed["Spacers"])
	_many("RackPallets", "RackPallet", placed["Pallets"])
	for part: String in loads:
		_many("Rack" + part, part, loads[part])


## What one bay of a frame line holds at each level, on its pallets: drawn as the shed's stock.
func _stock(draw: RandomNumberGenerator, from: float, line: float, placed: Dictionary,
		loads: Dictionary) -> void:
	var heights: Array[float] = [0.0]
	heights.append_array(Racking.LEVELS)
	for level in heights:
		for slot in Racking.SLOTS:
			var stock: Array[Array] = Racking.FLOOR_STOCK if level == 0.0 else Racking.UPPER_STOCK
			var load := _pick(draw, stock)
			var turn := Basis(Vector3.UP, deg_to_rad(draw.randf_range(-Racking.TURN_OFF,
				Racking.TURN_OFF)))
			if load == "":
				continue
			var at := Vector3(from + Racking.BEAM_CLEAR * slot + draw.randf_range(-Racking.OFF_TRUE,
				Racking.OFF_TRUE), DOCK_FLOOR + level, line)
			(placed["Pallets"] as Array).append(Transform3D(turn, at))
			var on := Transform3D(turn, at + Vector3.UP * Racking.PALLET_TALL)
			for part: String in [load, String(Racking.WRAPS.get(load, ""))]:
				if part != "":
					if not loads.has(part):
						loads[part] = []
					(loads[part] as Array).append(on)


func _pick(draw: RandomNumberGenerator, stock: Array[Array]) -> String:
	var roll := draw.randf()
	for choice: Array in stock:
		roll -= float(choice[1])
		if roll < 0.0:
			return String(choice[0])
	return ""


func _many(label: String, part: String, placed: Array) -> void:
	var node := MultiMeshInstance3D.new()
	node.name = label
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = _meshes[part]
	multimesh.instance_count = placed.size()
	for index in placed.size():
		multimesh.set_instance_transform(index, placed[index])
	node.multimesh = multimesh
	add_child(node)


func _lights() -> void:
	var places := {"DriversRoomLight": [Vector3(235.4, DOCK_FLOOR + ROOM_HIGH - 0.15, 128.65), 5.0],
		"CorridorLight": [Vector3(238.5, UPPER + STOREY - 0.2, (CORRIDOR.x + CORRIDOR.y) / 2.0),
			6.5],
		"ManagerOfficeLight": [Vector3(235.4, UPPER + STOREY - 0.2, 112.3), 5.0],
		"BreakRoomLight": [Vector3(241.4, UPPER + STOREY - 0.2, 112.3), 5.0],
		"FireEscapeLight": [Vector3(WEST_OUT - 0.4, UPPER + 2.4, FIRE_DOOR.z), 7.0]}
	for label: String in places:
		var light := OmniLight3D.new()
		light.name = label
		light.position = places[label][0]
		light.light_color = LIGHT
		light.light_energy = 1.1
		light.omni_range = float(places[label][1])
		light.shadow_enabled = false
		add_child(light)
		if label != "FireEscapeLight":
			Build.box(self, light.position + Vector3.UP * 0.12, Vector3(1.2, 0.05, 0.3),
				Build.luminous(LIGHT, 1.4)).name = "CeilingFixture"


## A stair as Ethan's feet take it: the middle of its first riser's foot, its way up, its risers
## (the last up onto its landing) and its landing's depth; underfoot one hidden incline along its
## nosings, from a tread before its first riser up to its landing's edge.
func _stair(foot: Vector3, up: Vector3, risers: int, landing: float) -> Dictionary:
	var across := Vector3.UP.cross(up).normalized()
	var stair := {"foot": foot, "up": up, "across": across, "rise": RISE, "tread": TREAD,
		"risers": risers, "width": STAIR_WIDTH, "landing": landing}
	var low := foot - up * TREAD
	var high := foot + up * TREAD * (risers - 1) + Vector3.UP * RISE * risers
	var along := (high - low).normalized()
	var normal := along.cross(across).normalized()
	var shape := BoxShape3D.new()
	shape.size = Vector3(STAIR_WIDTH, INCLINE_THICK, low.distance_to(high))
	var incline := CollisionShape3D.new()
	incline.name = "StairIncline"
	incline.shape = shape
	incline.transform = Transform3D(Basis(across, normal, along), (low + high) / 2.0 - normal
		* INCLINE_THICK / 2.0)
	(_escape_body if foot.x < WEST_OUT else _body).add_child(incline)
	return stair


## Each tread of `stair` (steel grating with a yellow nosing) and its stringers.
func _treads(_owner_body: StaticBody3D, stair: Dictionary, surface: Material) -> void:
	var foot: Vector3 = stair["foot"]
	var up: Vector3 = stair["up"]
	var across: Vector3 = stair["across"]
	var risers := int(stair["risers"])
	var flat := Basis(across, Vector3.UP, up)
	for k in range(1, risers):
		var centre := foot + up * TREAD * (k - 0.5) + Vector3.UP * (RISE * k - 0.02)
		var tread := Build.box(self, centre, Vector3(STAIR_WIDTH, 0.035, TREAD - 0.01), surface)
		tread.basis = flat
		tread.name = "Tread"
		var nosing := Build.box(self, foot + up * TREAD * (k - 1) + up * 0.025 + Vector3.UP
			* (RISE * k - 0.001), Vector3(STAIR_WIDTH, 0.004, 0.05), _yellow)
		nosing.basis = flat
		nosing.name = "Nosing"
	var low := foot - up * TREAD
	var high := foot + up * TREAD * (risers - 1) + Vector3.UP * RISE * risers
	var along := (high - low).normalized()
	var normal := along.cross(across).normalized()
	for side: float in [-1.0, 1.0]:
		var stringer := Build.box(self, (low + high) / 2.0 - normal * 0.14 + across * side
			* (STAIR_WIDTH / 2.0 + 0.01), Vector3(0.02, 0.25, low.distance_to(high)), _metal)
		stringer.basis = Basis(across, normal, along)
		stringer.name = "Stringer"


## An invisible stop along `stair`'s side `side` (1 its across side, -1 the other), RAIL over its
## nosings with upright ends, as a rail's posts stand, so that Ethan cannot walk off it; sight
## passes over it.
func _rail_stop(body: StaticBody3D, stair: Dictionary, side: float) -> void:
	var foot: Vector3 = stair["foot"]
	var up: Vector3 = stair["up"]
	var across: Vector3 = stair["across"]
	var risers := int(stair["risers"])
	var offset := across * side * (STAIR_WIDTH / 2.0 + 0.03)
	var low := foot - up * TREAD + offset
	var high := foot + up * TREAD * (risers - 1) + Vector3.UP * RISE * risers + offset
	var points := PackedVector3Array()
	for end: Vector3 in [low, high]:
		for edge: float in [-0.03, 0.03]:
			points.append(end + across * edge)
			points.append(end + across * edge + Vector3.UP * RAIL)
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	var stop := CollisionShape3D.new()
	stop.name = "RailStop"
	stop.shape = shape
	body.add_child(stop)


## The rail along `stair`'s side `side`, `tall` over its nosings: its top rail, a middle rail on
## the open side and its posts.
func _handrail(stair: Dictionary, side: float, tall: float) -> void:
	var foot: Vector3 = stair["foot"]
	var up: Vector3 = stair["up"]
	var across: Vector3 = stair["across"]
	var risers := int(stair["risers"])
	var offset := across * side * (STAIR_WIDTH / 2.0 + 0.03)
	var low := foot + offset
	var high := foot + up * TREAD * (risers - 1) + Vector3.UP * RISE * risers + offset
	var heights: Array[float] = [tall]
	if tall >= RAIL:
		heights.append(tall / 2.0)
	for height in heights:
		var a := low + Vector3.UP * height
		var b := high + Vector3.UP * height
		var rail := Build.box(self, (a + b) / 2.0, Vector3(0.04, 0.04, a.distance_to(b)), _yellow)
		rail.look_at_from_position((a + b) / 2.0, b, Vector3.UP)
		rail.name = "Handrail"
	var posts := maxi(2, ceili(low.distance_to(high) / 1.5) + 1)
	for index in range(posts):
		var at := low.lerp(high, float(index) / float(posts - 1))
		Build.box(self, at + Vector3.UP * tall / 2.0, Vector3(0.04, tall, 0.04), _yellow).name = \
			"RailPost"


## A guard rail from `from` to `to` (on the floor it stands on) RAIL high, with its stop.
func _guard(body: StaticBody3D, from: Vector3, to: Vector3) -> void:
	var length := Vector2(to.x - from.x, to.z - from.z).length()
	if length < 0.01:
		return
	var middle := (from + to) / 2.0
	var along_x := absf(to.x - from.x) > absf(to.z - from.z)
	for height: float in [RAIL, RAIL / 2.0]:
		Build.box(self, middle + Vector3.UP * height, Vector3(length, 0.04, 0.04) if along_x
			else Vector3(0.04, 0.04, length), _yellow).name = "GuardRail"
	for at: Vector3 in [from, to]:
		Build.box(self, at + Vector3.UP * RAIL / 2.0, Vector3(0.04, RAIL, 0.04), _yellow).name = \
			"GuardPost"
	var shape := BoxShape3D.new()
	shape.size = Vector3(length, RAIL, 0.06) if along_x else Vector3(0.06, RAIL, length)
	var stop := CollisionShape3D.new()
	stop.name = "GuardStop"
	stop.shape = shape
	stop.position = middle + Vector3.UP * RAIL / 2.0
	body.add_child(stop)


## A wall along x (`along_x`) or z at `line`, over `span` along it and `rise` up it, `thick`
## through, with `holes` cut through it (each Rect2(along, y, width, height)); solid.
func _wall(along_x: bool, line: float, span: Vector2, rise: Vector2, thick: float,
		holes: Array[Rect2], surface: Material, label: String) -> void:
	var edges: Array[float] = [span.x, span.y]
	for hole in holes:
		edges.append(hole.position.x)
		edges.append(hole.end.x)
	edges.sort()
	for index in range(edges.size() - 1):
		var a := edges[index]
		var b := edges[index + 1]
		if b - a < 0.001:
			continue
		var middle := (a + b) / 2.0
		var pieces: Array[Vector2] = [rise]
		for hole in holes:
			if middle > hole.position.x and middle < hole.end.x:
				pieces = [Vector2(rise.x, hole.position.y), Vector2(hole.end.y, rise.y)]
		for piece in pieces:
			if piece.y - piece.x < 0.001:
				continue
			var centre := Vector3(middle, (piece.x + piece.y) / 2.0, line) if along_x \
				else Vector3(line, (piece.x + piece.y) / 2.0, middle)
			var size := Vector3(b - a, piece.y - piece.x, thick) if along_x \
				else Vector3(thick, piece.y - piece.x, b - a)
			_solid_box(centre, size, surface, label)


func _pane(centre: Vector3, size: Vector3, label: String) -> void:
	Build.box(self, centre, size, _glass).name = label


## A box drawn with `surface` (none drawn without one) and solid, in `body` (the block's own unless
## given).
func _solid_box(centre: Vector3, size: Vector3, surface: Material, label: String,
		body: StaticBody3D = null) -> void:
	if surface != null:
		Build.box(self, centre, size, surface).name = label
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.name = label
	collision.shape = shape
	collision.position = centre
	(body if body != null else _body).add_child(collision)
