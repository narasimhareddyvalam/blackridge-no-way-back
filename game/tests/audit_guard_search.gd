extends SceneTree
## Audit, Assignment 10 (CHANGE-BRIEF.md, the gap Assignment 9's tests do not cover in the finished
## game): where a Mission 2 patrol guard walks when he searches for Ethan, and whether his body
## stays out of solid things on the way.
##
## Assignment 9's S2 (test_ai_stealth.gd) showed Ethan to a guard at an open spot and checked only
## that the guard reached the place he last saw him. In the finished compound a guard sees Ethan's
## chest from his eyes, over anything lower than both (a pallet stack, a barrier, a bonnet), then
## walks to that place in a straight line by setting his position. He is not a physics body, so
## nothing stops him at a surface, and no test looked at what lies on his way.
##
## This audit measures; it asserts nothing. In the escape as Assignment 9 met it (Mission 2's
## stage 3 save), each of the three guards is posted at his own starting spot facing his own way,
## and then at each point of his round facing on along it, not walking (labelled: a placement, so
## the spots stay in his view); the other two are held far off, facing away. In his cone it looks for spots (3 m to 14 m out, every 1 m
## and 7.5 degrees) where his eye sees Ethan's chest but the straight way at waist height (0.9 m)
## meets something solid (the world and the vans, layers 1 and 2), and Ethan could stand. For up to
## SPOTS of them per guard, nearest first: Ethan is placed there facing him (labelled), seen until
## the guard's meter passes 0.35 (a good look, short of the 1.0 that catches), then placed 25 m
## behind him, out of sight. While the guard then walks to look, his body (a man-sized capsule,
## 0.25 m radius and 1.6 m tall, its foot 5 cm above his feet) is tested against layers 1 and 2
## every tick. Reported per spot: what he saw over, whether he walked to it, how many ticks his body
## spent inside something solid, and what. The time mode is 60 frames a second, as every guard test.

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const SOLID := 1 | 2
const WAIST := 0.9
const BODY_RADIUS := 0.25
const BODY_HEIGHT := 1.6
const NEAREST := 3.0
const FARTHEST := 14.0
const RING_STEP := 1.0
const ANGLE_STEP := 7.5
const HALF_SWEEP := 45.0
const SPOTS := 3
const GOOD_LOOK := 0.35
const BEHIND := 25.0
const FAR_OFF := Vector3(330.0, 0.02, 60.0)

var _app: Node3D
var _driver: CharacterBody3D
var _escape: Node
var _scratch := ""
var _body := CapsuleShape3D.new()
var _trials := 0
var _through := 0
var _inside_ticks := 0
var _sampled := 0
var _visible := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(900.0, true, false, true).timeout.connect(_timeout)
	_body.radius = BODY_RADIUS
	_body.height = BODY_HEIGHT
	await _open_app()
	_escape = (_app.get("cargo") as Node).get("escape") as Node
	await _frames(30)
	await _press("interact")
	await _seconds(2.5)
	var guards: Array = _escape.get("guards")
	var posts: Array = _escape.get_script().get_script_constant_map()["GUARDS"]
	print("AUDIT: Mission 2's escape at stage 3; Ethan out of the van (active %s); %d guards"
		% [_driver.get("active"), guards.size()])
	for index in range(guards.size()):
		var post: Dictionary = posts[index]
		var stands: Array = [[post["at"], float(post["yaw"])]]
		var route: Array = post["route"]
		for leg in range(route.size()):
			var point: Vector3 = route[leg]
			var toward: Vector3 = route[leg + 1] if leg + 1 < route.size() else route[leg - 1] \
				if leg > 0 else post["at"]
			stands.append([point, atan2(-(toward.x - point.x), -(toward.z - point.z))])
		for stand: Array in stands:
			await _audit_guard(guards, index, stand[0], float(stand[1]))
	print("AUDIT RESULT: %d searches from spots seen over something solid; in %d the guard's body "
		% [_trials, _through] + "went inside something solid, for %d ticks in all (%.1f s at 60 "
		% [_inside_ticks, _inside_ticks / 60.0] + "frames a second)")
	_finish()


## One guard standing at `at` facing `yaw`: the spots he sees over something, and a search from
## each.
func _audit_guard(guards: Array, index: int, at: Vector3, yaw: float) -> void:
	var guard := guards[index] as Node3D
	var none: Array[Vector3] = []
	for other in range(guards.size()):
		if other != index:
			(guards[other] as Node3D).call("hold", Transform3D(Basis(Vector3.UP, PI),
				FAR_OFF + Vector3.RIGHT * 3.0 * other))
	guard.call("setup", Transform3D(Basis(Vector3.UP, yaw), at), none, 0.0, 0.0)
	_place(at + _behind_of(yaw) * BEHIND, at)
	await _frames(3)
	var spots := _spots_over_something(guard, at, yaw)
	print(("AUDIT: guard %d at (%.1f, %.1f) facing %.0f degrees: of %d sampled spots he sees %d; "
		+ "%d of those he sees over something solid that a straight walk at waist height would "
		+ "meet") % [index, at.x, at.z, rad_to_deg(yaw), _sampled, _visible, spots.size()])
	for spot: Dictionary in spots.slice(0, SPOTS):
		await _search_from(guard, index, at, yaw, spot)


## Spots in his cone: seen chest-high from his eye, blocked at waist height, clear to stand in.
func _spots_over_something(guard: Node3D, at: Vector3, yaw: float) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	_sampled = 0
	_visible = 0
	var chest := float(_driver.call("chest_height"))
	var space := guard.get_world_3d().direct_space_state
	var ring := NEAREST
	while ring <= FARTHEST + 0.001:
		var angle := -HALF_SWEEP
		while angle <= HALF_SWEEP + 0.001:
			var way := Basis(Vector3.UP, yaw + deg_to_rad(angle)) * Vector3.FORWARD
			var spot := at + way * ring
			var exclude: Array[RID] = [_driver.get_rid()]
			_sampled += 1
			if bool(guard.call("sees", spot + Vector3.UP * chest, exclude)):
				_visible += 1
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
					at + Vector3.UP * WAIST, spot + Vector3.UP * WAIST, SOLID, exclude))
				if not hit.is_empty() and _inside(space, spot).is_empty():
					found.append({"spot": spot, "distance": ring, "over": _name_of(hit.collider)})
			angle += ANGLE_STEP
		ring += RING_STEP
	return found


## A good look at Ethan on `spot`, then Ethan gone; the guard's search measured tick by tick.
func _search_from(guard: Node3D, index: int, at: Vector3, yaw: float, spot: Dictionary) -> void:
	var none: Array[Vector3] = []
	guard.call("setup", Transform3D(Basis(Vector3.UP, yaw), at), none, 0.0, 0.0)
	var where: Vector3 = spot["spot"]
	_place(where, at)
	var looked := 0
	while float(guard.get("sight")) < GOOD_LOOK and looked < 120:
		await physics_frame
		looked += 1
	var meter := float(guard.get("sight"))
	if meter < GOOD_LOOK:
		print("AUDIT: guard %d, spot (%.1f, %.1f): not seen in 2 s (meter %.2f); skipped"
			% [index, where.x, where.z, meter])
		return
	_place(at + _behind_of(yaw) * BEHIND, at)
	await physics_frame
	var space := guard.get_world_3d().direct_space_state
	var walking := 0
	var inside := 0
	var met: Array[String] = []
	var closest := INF
	while walking < 900:
		await physics_frame
		var state := String(guard.get("state"))
		if state != "investigate":
			break
		walking += 1
		closest = minf(closest, _flat(guard.global_position, where))
		var touching := _inside(space, guard.global_position)
		if not touching.is_empty():
			inside += 1
			for hit: Dictionary in touching:
				var name := _name_of(hit.collider)
				if not met.has(name):
					met.append(name)
		if closest < 0.6 and _flat(guard.global_position, where) < 0.6 and inside == 0 \
				and walking > 30:
			break
	_trials += 1
	_through += 1 if inside > 0 else 0
	_inside_ticks += inside
	print(("AUDIT: guard %d, spot (%.1f, %.1f) %.0f m out, seen over %s (meter %.2f): searched "
		+ "for %d ticks, came within %.2f m of the spot; his body inside something solid for %d "
		+ "ticks%s") % [index, where.x, where.z, float(spot["distance"]), spot["over"], meter,
		walking, closest, inside, (": " + ", ".join(met)) if inside > 0 else ""])


## What a man-sized body standing at `feet` overlaps on layers 1 and 2.
func _inside(space: PhysicsDirectSpaceState3D, feet: Vector3) -> Array[Dictionary]:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body
	query.collision_mask = SOLID
	query.transform = Transform3D(Basis.IDENTITY, feet + Vector3.UP * (0.05 + BODY_HEIGHT / 2.0))
	query.exclude = [_driver.get_rid()]
	return space.intersect_shape(query, 8)


func _name_of(collider: Object) -> String:
	var node := collider as Node
	if node == null:
		return "something"
	var parent := node.get_parent()
	return "%s/%s" % [parent.name, node.name] if parent != null else String(node.name)


func _behind_of(yaw: float) -> Vector3:
	return Basis(Vector3.UP, yaw) * Vector3.BACK


func _open_app() -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-audit-search-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(ESCAPE_SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	var cargo := _app.get("cargo") as Node
	cargo.set("keys_handed_in", true)
	cargo.call("_begin_escape")
	var escape := cargo.get("escape") as Node
	escape.set("in_van_catch", true)
	escape.set("warned", false)
	await _frames(10)
	_driver = _app.get("driver") as CharacterBody3D


func _place(at: Vector3, look: Vector3) -> void:
	_driver.global_position = at
	_driver.velocity = Vector3.ZERO
	var facing := Vector3(look.x - at.x, 0.0, look.z - at.z).normalized()
	_driver.call("face", facing)
	_driver.call("look_toward", facing)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _seconds(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _timeout() -> void:
	print("AUDIT: timed out")
	_finish()


func _finish() -> void:
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(0)
