extends SceneTree
## The gas station's store, walked into (the author, 2026-12-20, watching Mission 3 in the
## walkthrough film: "the drocery store is fake as fuck. get already available assets where ethan
## can walk into and pay. add a new cashier character."; `town_station.gd`'s `_store`,
## tools/art/convert_station_store.py):
## T2 the store's furniture is downloaded models (art/store/), each at its real size within 10%
##    (a 60 in gondola shelf, a 78 5/8 in glass-door cooler, a 36 in counter, a 0.42 m register),
##    and solid where it stands: shelves stocked with products, coolers along a wall, the counter
##    with the register on it.
## T3 a store he walks into: its door shut and solid, and open once Ethan comes to it; holding W
##    from the sidewalk takes him in through it; a body his size passes from the door to the
##    counter without touching anything; the walls and windows stop him elsewhere.
## T4 a cashier behind the counter (Rocketbox's Female_Adult_02, `characters/cashier/`): her model
##    and her Idle loaded and playing, Take ready, the counter between her and the customer.
## T5 PAY INSIDE is paid at the counter: E outside at the store's front offers nothing; inside, at
##    the counter, E pays: the dispatcher's threat and the video come, she takes the money (Take),
##    and the mission moves on to CALL THE NUMBER ON THE POSTER, as before.
## T6 out of the way: the store's furniture, the cashier and the door's swing inside the store's
##    walls or clear of the payphone, the bin and the ice chest; nothing within 1 m of the van's
##    way through the forecourt or of the mission's marks (the pump, the payphone, the van's
##    places at the station and the lot, the man fuelling and his car).
## T7 no new light: the town's lights number as before (twelve: eight downlights under the
##    canopy, the store's one and the three shops' security lights), none casting shadows, and
##    the world's shadow casters stay 55 (its 197 lights in a new game are `test_place_machines`
##    K4's).

const TownStation = preload("res://features/environments/industrial_loop/town_station.gd")
const LastRun = preload("res://features/missions/last_run/last_run.gd")
const STATION := "res://features/environments/industrial_loop/town_station.gd"
const START_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"
const ART := "res://features/environments/industrial_loop/art/store/"
const CASHIER := "res://features/characters/cashier/cashier.glb"
## Each kind's real size, by its height or its length (its longest side across).
const SIZES := {"SnackShelf": ["height", 1.52], "DrinksCooler": ["height", 1.997],
	"Counter": ["height", 0.915], "Register": ["length", 0.42]}
const LEAST := {"SnackShelf": 6, "DrinksCooler": 3, "Counter": 1, "Register": 1}
const TOLERANCE := 0.1
const BODY := Vector3(0.6, 1.6, 0.6)
const CLEAR := 1.0
const VAN_BOX := Vector3(2.3, 2.2, 5.6)
const TOWN_LIGHTS := 12
const SHADOWS := 55

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run: Node
var _town: Node3D


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-station-store-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	_town = _app.get_node("IndustrialLoop").find_child("TownStation", true, false) as Node3D
	var props := _props()
	_check_models(props)
	await _fill_up()
	await _check_walk_in()
	_check_cashier()
	await _check_paying()
	_check_clear(props)
	_check_lights()
	_finish()


func _start() -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(START_SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(20)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_hud = _app.get("hud")
	_run = _app.get("run")


func _props() -> Dictionary:
	var found: Variant = _town.get("store_props") if _town != null else null
	return found as Dictionary if found is Dictionary else {}


func _constant(label: String) -> Variant:
	var script := load(STATION) as Script
	return script.get_script_constant_map().get(label, null)


func _box_in(node: Node3D, to: Transform3D) -> AABB:
	var meshes: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	var box := AABB()
	var first := true
	for found in meshes:
		var mesh := found as MeshInstance3D
		if not mesh.is_visible_in_tree() or mesh.mesh == null:
			continue
		var part := to * mesh.global_transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _footprint(node: Node3D) -> Rect2:
	var box := _box_in(node, Transform3D.IDENTITY)
	return Rect2(box.position.x, box.position.z, box.size.x, box.size.z)


func _kind(label: String) -> String:
	for kind: String in SIZES:
		if label.begins_with(kind):
			return kind
	return ""


func _blocked(at: Vector3, exclude: Array[RID] = []) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.2, 0.2, 0.2)
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, at)
	query.collision_mask = 1
	query.exclude = exclude
	return not _town.get_world_3d().direct_space_state.intersect_shape(query, 4).is_empty()


func _check_models(props: Dictionary) -> void:
	var notes: Array[String] = []
	var counts := {}
	for label: String in props:
		var prop := props[label] as Node3D
		var kind := _kind(label)
		if kind == "" or prop == null:
			notes.append("%s unknown" % label)
			continue
		counts[kind] = int(counts.get(kind, 0)) + 1
		if not prop.scene_file_path.begins_with(ART):
			notes.append("%s not a downloaded model (%s)" % [label, prop.scene_file_path])
		var own := _box_in(prop, prop.global_transform.affine_inverse())
		var by: String = SIZES[kind][0]
		var size := own.size.y if by == "height" else maxf(own.size.x, own.size.z)
		var wanted: float = SIZES[kind][1]
		if absf(size - wanted) > wanted * TOLERANCE:
			notes.append("%s %s %.2f m (real %.2f)" % [label, by, size, wanted])
		var box := _box_in(prop, Transform3D.IDENTITY)
		var at := box.get_center()
		at.y = box.position.y + minf(0.5, box.size.y / 2.0)
		if not _blocked(at):
			notes.append("%s not solid" % label)
	for kind: String in LEAST:
		if int(counts.get(kind, 0)) < int(LEAST[kind]):
			notes.append("%d %s (at least %d)" % [int(counts.get(kind, 0)), kind, LEAST[kind]])
	_check(not props.is_empty() and notes.is_empty(), ("T2: the store's furniture downloaded, "
		+ "real-sized and solid: %s (%s)") % [counts, "; ".join(notes) if not notes.is_empty()
		else "each within 10% of the real thing"])


## Out of the van and E at the pump (placed there, as `test_gas_station` does): PAY INSIDE.
func _fill_up() -> void:
	await _press("interact")
	await _until(func() -> bool: return not _van.occupied and not bool(_app.get("_boarding")),
		10.0)
	var pump: Vector3 = _run.get("PUMP_AT")
	_app.call("_stand_ethan", pump, pump + Vector3.FORWARD)
	await _ticks(20)
	await _press("interact")
	await _ticks(10)


func _door() -> Node3D:
	var found: Variant = _town.get("store_door") if _town != null else null
	return found as Node3D if found is Node3D else null


func _check_walk_in() -> void:
	var door := _door()
	var door_at: Variant = _constant("DOOR_AT")
	if door == null or not (door_at is Vector3):
		_check(false, "T3: the store's door (none: %s, its place %s)" % [door == null, door_at])
		return
	var way := door_at as Vector3
	var shut_angle := float(door.get("opened"))
	var shut_solid := _blocked(way + Vector3.UP * 1.0)
	var outside := way + Vector3(0.0, 0.0, -1.3)
	_app.call("_stand_ethan", outside, way)
	await _ticks(90)
	var open_angle := float(door.get("opened"))
	var counter: Vector3 = _run.get("COUNTER_AT")
	var clear := _sweep(way + Vector3(0.0, 0.0, -1.0), way + Vector3(0.0, 0.0, 0.8)) \
		and _sweep(way + Vector3(0.0, 0.0, 0.8), counter)
	_driver.call("look_toward", Vector3(0.0, 0.0, 1.0))
	Input.action_press("accelerate")
	await _ticks(150)
	Input.action_release("accelerate")
	await _ticks(5)
	var inside := _inside(_driver.global_position)
	var walls := _walls_stop(way)
	_check(shut_angle < 2.0 and shut_solid and open_angle >= 80.0 and clear and inside
		and walls, ("T3: the door shut (%.0f degrees) and solid (%s), open as he comes (%.0f); "
		+ "W takes him in (%s, at %s); a body his size from the door to the counter meets "
		+ "nothing (%s); the walls and windows stop him (%s)") % [shut_angle, shut_solid,
		open_angle, inside, _driver.global_position, clear, walls])


func _inside(at: Vector3) -> bool:
	var store: Rect2 = TownStation.STORE
	return store.grow(-0.2).has_point(Vector2(at.x, at.z))


func _sweep(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = BODY
	query.shape = shape
	var lift := Vector3.UP * (BODY.y / 2.0 + 0.2)
	query.transform = Transform3D(Basis.IDENTITY, from + lift)
	query.motion = to - from
	query.collision_mask = 1
	query.exclude = [_driver.get_rid(), _van.get_rid()]
	var free := _town.get_world_3d().direct_space_state.cast_motion(query)
	return free.size() == 2 and free[0] >= 1.0


func _walls_stop(way: Vector3) -> bool:
	var store: Rect2 = TownStation.STORE
	var space := _town.get_world_3d().direct_space_state
	var middle := Vector3(store.get_center().x, way.y + 1.2, store.get_center().y)
	var stopped := 0
	var tried := 0
	for start: Vector3 in [Vector3(store.position.x + 1.5, middle.y, store.position.y - 1.0),
			Vector3(store.position.x + 4.5, middle.y, store.position.y - 1.0),
			Vector3(store.end.x + 1.0, middle.y, store.get_center().y),
			Vector3(store.position.x - 1.0, middle.y, store.get_center().y),
			Vector3(store.get_center().x, middle.y, store.end.y + 1.0)]:
		tried += 1
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(start, middle, 1))
		if not hit.is_empty() and _town.is_ancestor_of(hit["collider"] as Node):
			stopped += 1
	return tried > 0 and stopped == tried


func _cashier() -> Node3D:
	var found: Variant = _town.get("cashier") if _town != null else null
	return found as Node3D if found is Node3D else null


func _player(of: Node3D) -> AnimationPlayer:
	var found := of.find_children("*", "AnimationPlayer", true, false)
	return found[0] as AnimationPlayer if not found.is_empty() else null


func _check_cashier() -> void:
	var cashier := _cashier()
	var counter := _props().get("Counter") as Node3D
	if cashier == null or counter == null:
		_check(false, "T4: a cashier behind the counter (cashier %s, counter %s)" % [
			cashier != null, counter != null])
		return
	var model := cashier.find_child("Body", true, false) as Node3D
	var player := _player(cashier)
	var idle := player != null and player.current_animation == "Idle" and player.is_playing()
	var take := player != null and player.has_animation("Take")
	var from_file := model != null and model.scene_file_path == CASHIER
	var customer: Vector3 = _run.get("COUNTER_AT")
	var middle := _box_in(counter, Transform3D.IDENTITY).get_center()
	var her := cashier.global_position
	var across := Vector2(customer.x - middle.x, customer.z - middle.z).normalized()
	var behind := Vector2(her.x - middle.x, her.z - middle.z).dot(across) < -0.3 \
		and Vector2(her.x - middle.x, her.z - middle.z).length() < 1.6
	var facing := cashier.global_basis.z
	var faces := Vector2(facing.x, facing.z).normalized().dot(across) > 0.7
	_check(from_file and idle and take and behind and faces and _inside(her), ("T4: the cashier "
		+ "(%s): Idle playing %s, Take ready %s; behind the counter from the customer %s, facing "
		+ "him %s, inside the store %s") % [model.scene_file_path if model != null else "no model",
		idle, take, behind, faces, _inside(her)])


func _check_paying() -> void:
	var asked := _objective()
	var front: Rect2 = TownStation.STORE
	var outside := Vector3(front.get_center().x, 0.25, front.position.y - 0.7)
	var offered_outside := String(_run.call("foot_action", outside))
	var counter: Vector3 = _run.get("COUNTER_AT")
	var door_at: Variant = _constant("DOOR_AT")
	if door_at is Vector3:
		_app.call("_stand_ethan", (door_at as Vector3) + Vector3(0.0, 0.0, 0.8), counter)
		await _ticks(10)
		var to := counter - _driver.global_position
		_driver.call("look_toward", Vector3(to.x, 0.0, to.z).normalized())
		Input.action_press("accelerate")
		await _until(func() -> bool: return Vector2(_driver.global_position.x - counter.x,
			_driver.global_position.z - counter.z).length() < 0.6, 6.0)
		Input.action_release("accelerate")
		await _ticks(10)
	var reached := _driver.global_position.distance_to(counter) < LastRun.SPOT_NEAR
	var offered := String(_run.call("foot_action", _driver.global_position))
	await _press("interact")
	await _ticks(30)
	var text := String(_hud.call("text_message"))
	var video := String(_hud.call("document_text"))
	var cashier := _cashier()
	var player := _player(cashier) if cashier != null else null
	var took := player != null and player.current_animation == "Take"
	await _ticks(30)
	_check(asked == "PAY INSIDE" and offered_outside == "" and _inside(counter) and reached
		and offered == "Pay inside" and text.contains("berth 2") and video.contains("BR 048")
		and took and _objective() == "CALL THE NUMBER ON THE POSTER", ("T5: PAY INSIDE (%s); "
		+ "outside the front E offers nothing (\"%s\"); the counter inside the store (%s), "
		+ "walked to (%s), E there \"%s\": the threat (%s) and the video (%s), she takes the "
		+ "money (%s), then %s") % [asked, offered_outside, _inside(counter), reached, offered,
		text.contains("berth 2"), video.contains("BR 048"), took, _objective()])


func _check_clear(props: Dictionary) -> void:
	var notes: Array[String] = []
	var store: Rect2 = TownStation.STORE
	var things := {}
	for label: String in props:
		things[label] = props[label]
	if _cashier() != null:
		things["Cashier"] = _cashier()
	for label: String in things:
		var rect := _footprint(things[label] as Node3D)
		if not store.grow(-0.15).encloses(rect):
			notes.append("%s outside the walls" % label)
	var door := _door()
	if door != null:
		var swing := _footprint(door)
		for name in ["Payphone", "Bin", "IceChest", "NewspaperBox", "Bench"]:
			var other := _town.find_child(name, false, false) as Node3D
			if other != null and swing.intersects(_footprint(other).grow(0.1)):
				notes.append("the door's swing on the %s" % name)
	var marks: Array[Vector3] = [LastRun.PUMP_AT, LastRun.PAYPHONE_AT,
		LastRun.STATION_START.origin, LastRun.TRUCK_LOT.origin, TownStation.CUSTOMER_AT,
		TownStation.FUELLING_CAR]
	for label: String in things:
		var rect := _footprint(things[label] as Node3D).grow(CLEAR)
		for mark in marks:
			if rect.has_point(Vector2(mark.x, mark.z)):
				notes.append("%s by the mark at %s" % [label, mark])
	var path: Array = TownStation.DRIVE_PATH
	for index in range(path.size() - 1):
		var from: Vector2 = path[index]
		var to: Vector2 = path[index + 1]
		var reach := Vector2(VAN_BOX.x, VAN_BOX.x) / 2.0 + Vector2(CLEAR, CLEAR)
		var along := Vector2(VAN_BOX.z, VAN_BOX.z) / 2.0
		var leg := Rect2(from.min(to), (to - from).abs()).grow_individual(
			reach.x if from.x == to.x else along.x, along.y if from.x == to.x else reach.y,
			reach.x if from.x == to.x else along.x, along.y if from.x == to.x else reach.y)
		for label: String in things:
			if _footprint(things[label] as Node3D).intersects(leg):
				notes.append("%s in the van's way" % label)
	_check(not things.is_empty() and door != null and notes.is_empty(), ("T6: out of the way "
		+ "(%d things): %s") % [things.size(), "; ".join(notes) if not notes.is_empty() else
		"each inside the walls, the door's swing clear, nothing by the marks or the van's way"])


func _check_lights() -> void:
	var lights := root.find_children("*", "Light3D", true, false)
	var shadows := 0
	for light: Light3D in lights:
		shadows += 1 if light.shadow_enabled else 0
	var own := _town.find_children("*", "Light3D", true, false) if _town != null else []
	var shaded := 0
	for light: Light3D in own:
		shaded += 1 if light.shadow_enabled else 0
	_check(own.size() == TOWN_LIGHTS and shaded == 0 and shadows == SHADOWS, ("T7: the town's "
		+ "lights %d (as before: %d), %d casting shadows; the world's shadow casters %d (as "
		+ "before: %d)") % [own.size(), TOWN_LIGHTS, shaded, shadows, SHADOWS])


func _objective() -> String:
	return (_hud.get("_objective") as Label).text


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


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not done.call() and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The store's checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("STATION STORE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
