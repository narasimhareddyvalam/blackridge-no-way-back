extends SceneTree
## Rework Plan C, Part 2, task 1 (spec §6.2, "The escape's rules": "the warehouse floor with tall
## racking for cover; the drivers' room by the dock; stairs up to an office floor (the manager's
## office with the key cabinet, a corridor, a break room); a fire escape down to the yard. It's an
## office block on two floors inside the shed, as real warehouses are built."). The east
## warehouse's office block, walked with the real move input (W, the mouse turning him), as
## test_on_foot.gd walks Ethan:
## F1 from the yard up the man door's stair onto its landing, the door opened, through it into the
##    drivers' room (in it, his feet on its floor); out of its door onto the warehouse floor.
## F2 from the stair's foot up its flight to the upper floor (his feet at 4.62 +- 0.1) within 20 s
##    (a stair's 76 steps a minute, walking), through the landing's door, along the corridor and
##    into the manager's office, to its key cabinet.
## F3 the fire door opened, from the manager's office through it and down the fire escape's two
##    flights to the yard (his feet at the paving's 0.02 +- 0.1) within 25 s.
## F4 each rack row solid across (a ray across it is stopped); from the corridor's windows the
##    floor is seen; from the floor the manager's office is not; from the drivers' room, door 3's
##    bay is seen through its window, and its walls stop a ray.
## F5 the block inside the east warehouse and clear of door 3's bay, its fire escape outside the
##    west wall; its stairs given to Ethan's feet.

const EAST_INNER := Rect2(232.484, 108.7, 35.032, 22.6)
const DOCK_FLOOR := 1.22
const UPPER := 4.62
const PAVING := 0.02
const ROOM := Rect2(232.5, 126.0, 5.8, 5.3)
const OFFICE := Rect2(232.5, 108.7, 5.8, 7.2)
const DOOR_THREE_BAY := Rect2(245.5, 124.0, 5.0, 7.3)
const FIRE_ESCAPE := Rect2(230.4, 109.6, 1.9, 10.4)
const STAIR_FOOT := Vector3(238.6, DOCK_FLOOR, 118.22)
const KEY_CABINET := Vector3(234.0, UPPER, 115.6)
## F1's way: in the yard east of the man door's stair, up it west onto the landing, in through the
## man door (x 234.6) and on into the room; then out of the room's door (x 237.2) to the floor.
const YARD_START := Vector3(238.2, PAVING, 132.06)
const UP_TO_THE_DOOR: Array[Vector3] = [Vector3(234.6, 0.0, 132.35)]
const INTO_THE_ROOM: Array[Vector3] = [Vector3(234.6, 0.0, 130.3), Vector3(235.6, 0.0, 128.6)]
const OUT_OF_THE_ROOM: Array[Vector3] = [Vector3(237.2, 0.0, 127.0), Vector3(237.2, 0.0, 124.6)]
## F2's way: from the floor west of the stair's foot up it east to its landing, south through the
## landing's door into the corridor, west along it to the manager's office's door, in, and to the
## key cabinet on its north wall.
const BELOW_THE_STAIR := Vector3(237.6, DOCK_FLOOR, 118.22)
const UP_THE_STAIR: Array[Vector3] = [Vector3(243.7, 0.0, 118.22)]
const TO_THE_CABINET: Array[Vector3] = [Vector3(243.87, 0.0, 117.0), Vector3(243.87, 0.0, 116.8),
	Vector3(236.07, 0.0, 116.8), Vector3(236.07, 0.0, 115.3), Vector3(234.0, 0.0, 115.2)]
## F3's way: across the office to the fire door (z 111), out onto its landing and north down the
## fire escape to the yard.
const DOWN_THE_FIRE_ESCAPE: Array[Vector3] = [Vector3(233.0, 0.0, 111.0),
	Vector3(231.4, 0.0, 111.0), Vector3(231.4, 0.0, 121.0)]

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _compound: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-office-block-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_driver = _app.get("driver") as CharacterBody3D
	_hud = _app.get_node("DrivingHud") as CanvasLayer
	_compound = _app.get_node("IndustrialLoop").get("compound") as Node3D
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(0.5)
	await _press("interact")
	await _seconds(0.5)
	var office := _compound.get("office_block") as Node3D if _compound != null else null
	var east := _compound.get_node_or_null("WarehouseEast") as Node3D if _compound != null \
		else null
	if office == null or east == null or not east.has_method("open_man_door"):
		for label in ["F1", "F2", "F3", "F4", "F5"]:
			_check(false, "%s: the east warehouse has no office block (or no man door to open)"
				% label)
		_finish()
		return
	await _check_room(east, office)
	await _check_stair(office)
	await _check_fire_escape(office)
	_check_sight()
	_check_place(office)
	_finish()


func _check_room(east: Node3D, office: Node3D) -> void:
	_app.call("_stand_ethan", YARD_START, YARD_START + Vector3.LEFT)
	await _seconds(0.3)
	var climbed := await _walk(UP_TO_THE_DOOR, 12.0)
	var on_landing := _driver.global_position
	east.call("open_man_door")
	await _seconds(1.2)
	var entered := await _walk(INTO_THE_ROOM, 10.0)
	var inside := _driver.global_position
	var in_room := bool(office.call("in_drivers_room", inside))
	_check(climbed >= 0.0 and absf(on_landing.y - DOCK_FLOOR) < 0.1 and entered >= 0.0 and in_room
		and ROOM.has_point(Vector2(inside.x, inside.z)) and absf(inside.y - DOCK_FLOOR) < 0.1,
		("F1: up the man door's stair onto its landing (feet %.2f m, %.1f s), through the opened "
		+ "door into the drivers' room (%s, at %.1f, %.1f, feet %.2f m)") % [on_landing.y, climbed,
		in_room, inside.x, inside.z, inside.y])
	var left := await _walk(OUT_OF_THE_ROOM, 8.0)
	var out := _driver.global_position
	_check(left >= 0.0 and out.z < 125.4 and absf(out.y - DOCK_FLOOR) < 0.1
		and not bool(office.call("in_drivers_room", out)), ("F1: out of the room's door onto the "
		+ "warehouse floor (%.1f, %.1f, feet %.2f m, %.1f s)") % [out.x, out.z, out.y, left])


func _check_stair(office: Node3D) -> void:
	_app.call("_stand_ethan", BELOW_THE_STAIR, BELOW_THE_STAIR + Vector3.RIGHT)
	await _seconds(0.3)
	var started := _driver.global_position.y
	var time := 0.0
	var top := -1.0
	Input.action_press("accelerate")
	for point in UP_THE_STAIR:
		while _flat(point - _driver.global_position).length() > 0.35 and time < 20.0:
			_driver.call("look_toward", _flat(point - _driver.global_position).normalized())
			await physics_frame
			time += 1.0 / 60.0
			if top < 0.0 and _driver.global_position.y > UPPER - 0.1:
				top = time
	Input.action_release("accelerate")
	var landing := _driver.global_position
	_check(absf(started - DOCK_FLOOR) < 0.1 and top >= 0.0 and top <= 20.0
		and absf(landing.y - UPPER) < 0.1, ("F2: from the stair's foot (feet %.2f m) up its flight "
		+ "to the upper floor in %.1f s (20), feet %.2f m on its landing") % [started, top,
		landing.y])
	var along := await _walk(TO_THE_CABINET, 25.0)
	var at := _driver.global_position
	_check(along >= 0.0 and OFFICE.has_point(Vector2(at.x, at.z)) and absf(at.y - UPPER) < 0.1
		and _flat(at - KEY_CABINET).length() < 1.0, ("F2: through the landing's door, along the "
		+ "corridor into the manager's office, by the key cabinet (%.1f, %.1f, feet %.2f m, "
		+ "%.1f s)") % [at.x, at.z, at.y, along])


func _check_fire_escape(office: Node3D) -> void:
	office.call("open_fire_door")
	await _seconds(1.2)
	var time := await _walk(DOWN_THE_FIRE_ESCAPE, 25.0)
	var at := _driver.global_position
	_check(time >= 0.0 and time <= 25.0 and absf(at.y - PAVING) < 0.1 and at.z > 119.5, ("F3: "
		+ "through the fire door and down the fire escape to the yard (%.1f, %.1f, feet %.2f m) "
		+ "in %.1f s (25)") % [at.x, at.z, at.y, time])


func _check_sight() -> void:
	var rows := {"row A west": [Vector3(242.8, 2.5, 125.0), Vector3(242.8, 2.5, 120.3)],
		"row A east": [Vector3(258.0, 2.5, 125.0), Vector3(258.0, 2.5, 120.3)],
		"row B": [Vector3(258.0, 2.5, 119.7), Vector3(258.0, 2.5, 115.0)],
		"row C": [Vector3(258.0, 2.5, 114.4), Vector3(258.0, 2.5, 109.7)]}
	var open: Array[String] = []
	for row: String in rows:
		if not _blocked(rows[row][0], rows[row][1]):
			open.append(row)
	_check(open.is_empty(), "F4: each rack row stops a ray across it (not: %s)" % ", ".join(open))
	var window_sees := not _blocked(Vector3(236.0, UPPER + 1.62, 116.8),
		Vector3(236.0, DOCK_FLOOR + 1.2, 125.0))
	var floor_sees := not _blocked(Vector3(237.0, DOCK_FLOOR + 1.62, 121.0),
		Vector3(235.0, UPPER + 1.2, 112.0))
	var bay_seen := not _blocked(Vector3(237.0, DOCK_FLOOR + 1.6, 129.4),
		Vector3(248.0, DOCK_FLOOR + 1.2, 126.2))
	var room_walled := _blocked(Vector3(236.0, DOCK_FLOOR + 1.6, 128.0),
		Vector3(236.0, DOCK_FLOOR + 1.6, 123.0))
	_check(window_sees and not floor_sees and bay_seen and room_walled, ("F4: from the corridor's "
		+ "window the floor is seen (%s); from the floor the manager's office is not (seen: %s); "
		+ "from the drivers' room door 3's bay through its window (%s), its wall solid (%s)") % [
		window_sees, floor_sees, bay_seen, room_walled])


func _check_place(office: Node3D) -> void:
	var outside: Array[String] = []
	var in_bay: Array[String] = []
	for body: Node in office.find_children("*", "StaticBody3D", true, false):
		var escape := String(body.name).begins_with("FireEscape")
		for shape: Node in body.get_children():
			var collision := shape as CollisionShape3D
			if collision == null:
				continue
			var box := _box_of(collision)
			var flat := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
			var room := FIRE_ESCAPE if escape else EAST_INNER
			if not room.grow(0.05).encloses(flat):
				outside.append("%s/%s" % [body.name, collision.name])
			if not escape and DOOR_THREE_BAY.intersects(flat):
				in_bay.append("%s/%s" % [body.name, collision.name])
	var stairs: Array = _driver.get("stairs")
	var given := false
	for stair: Dictionary in stairs:
		given = given or _flat((stair["foot"] as Vector3) - STAIR_FOOT).length() < 0.05
	_check(outside.is_empty() and in_bay.is_empty() and stairs.size() >= 4 and given, ("F5: the "
		+ "block inside the east warehouse (out of place: %s), clear of door 3's bay (in it: %s), "
		+ "its fire escape outside the west wall; %d stairs given to Ethan's feet, the office "
		+ "stair's among them (%s)") % [", ".join(outside), ", ".join(in_bay), stairs.size(),
		given])


## Walks Ethan with W toward each of `points` in turn, the mouse turning him toward the next, as a
## player does; the seconds it took, or -1 if he didn't get there within `limit`.
func _walk(points: Array[Vector3], limit: float) -> float:
	var time := 0.0
	Input.action_press("accelerate")
	for point in points:
		while _flat(point - _driver.global_position).length() > 0.35 and time < limit:
			_driver.call("look_toward", _flat(point - _driver.global_position).normalized())
			await physics_frame
			time += 1.0 / 60.0
	Input.action_release("accelerate")
	return time if _flat(points[-1] - _driver.global_position).length() <= 0.35 else -1.0


func _blocked(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, 3)
	return not _app.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _box_of(collision: CollisionShape3D) -> AABB:
	var convex := collision.shape as ConvexPolygonShape3D
	if convex != null:
		var points := convex.points
		var box := AABB(points[0], Vector3.ZERO)
		for point in points:
			box = box.expand(point)
		return collision.global_transform * box
	var size := (collision.shape as BoxShape3D).size
	return collision.global_transform * AABB(-size / 2.0, size)


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _seconds(seconds: float) -> void:
	var time := 0.0
	while time < seconds:
		await physics_frame
		time += 1.0 / 60.0


func _timeout() -> void:
	_check(false, "The office block's checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("OFFICE BLOCK RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
