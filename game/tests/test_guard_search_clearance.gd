extends SceneTree
## Assignment 10's audit (audit_guard_search.gd) found Mission 2's patrol guards walking through
## the warehouse: from a point on their round a guard sees Ethan's chest over the building's lower
## part, and after a good look he walked to that spot in a straight line, his body inside the
## building for up to 4.4 s. Rule R8, revised (CHANGE-BRIEF.md, Assignment 10): he walks toward
## where he last saw Ethan only as far as the straight way at his waist is clear, stopping short
## of anything solid, and looks about from there.
##
## On Mission 2's stage 3 save (the escape as Assignment 9 met it, as test_ai_stealth.gd sets it),
## guard 1 is posted on his round at (243.0, 136.4), facing on along it (labelled: a placement);
## the other two are held far off. Ethan is placed at (233.0, 131.9), the spot the audit found
## (labelled), until the guard's meter passes 0.35, then 25 m behind the guard. Then:
## G1 he searches (Investigate) and walks toward the spot, ending at least 2 m nearer to it;
## G2 on the way and while he looks about, his body (0.25 m radius, 1.6 m tall, its foot 5 cm up,
##    the audit's) is never inside anything solid (layers 1 and 2);
## G3 he looks about where he stopped for 4 s and goes back to his round (Patrol).
## Ethan in the open (test_ai_stealth.gd's S2) is still walked to all the way.

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const POST := Vector3(243.0, 0.02, 136.4)
const SPOT := Vector3(233.0, 0.02, 131.9)
const FAR_OFF := Vector3(330.0, 0.02, 60.0)
const SOLID := 1 | 2
const BODY_RADIUS := 0.25
const BODY_HEIGHT := 1.6

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D
var _escape: Node
var _body := CapsuleShape3D.new()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_body.radius = BODY_RADIUS
	_body.height = BODY_HEIGHT
	await _open_app()
	_escape = (_app.get("cargo") as Node).get("escape") as Node
	await _frames(30)
	await _press("interact")
	await _seconds(2.5)
	var guards: Array = _escape.get("guards")
	var guard := guards[1] as Node3D
	for other in [0, 2]:
		(guards[other] as Node3D).call("hold", Transform3D(Basis(Vector3.UP, PI),
			FAR_OFF + Vector3.RIGHT * 3.0 * other))
	var yaw := atan2(-(228.0 - POST.x), -(136.0 - POST.z))
	var none: Array[Vector3] = []
	var round: Array[Vector3] = [POST, Vector3(228.0, 0.02, 136.0)]
	guard.call("setup", Transform3D(Basis(Vector3.UP, yaw), POST), none, 0.0, 0.0)
	_place(SPOT, POST)
	var looked := 0
	while float(guard.get("sight")) < 0.35 and looked < 120:
		await physics_frame
		looked += 1
	var meter := float(guard.get("sight"))
	guard.set("route", round)
	_place(POST + Basis(Vector3.UP, yaw) * Vector3.BACK * 25.0, POST)
	await physics_frame
	var space := guard.get_world_3d().direct_space_state
	var searched := false
	var inside := 0
	var met: Array[String] = []
	var ticks := 0
	var stopped := Vector3.INF
	var still_for := 0
	var last := guard.global_position
	while ticks < 1500:
		await physics_frame
		ticks += 1
		var state := String(guard.get("state"))
		searched = searched or state == "investigate"
		if searched and state != "investigate":
			break
		for hit: Dictionary in _inside(space, guard.global_position):
			inside += 1
			var name := String((hit.collider as Node).name)
			if not met.has(name):
				met.append(name)
		var moved := _flat(guard.global_position, last)
		last = guard.global_position
		still_for = still_for + 1 if moved < 0.0001 else 0
		if still_for == 30 and stopped == Vector3.INF:
			stopped = guard.global_position
	var nearer := _flat(POST, SPOT) - (_flat(stopped, SPOT) if stopped != Vector3.INF else INF)
	_check(meter >= 0.35 and searched and nearer >= 2.0, ("G1: after a good look (meter %.2f) he "
		+ "searched (%s) and walked toward the spot, ending %.1f m nearer to it (at least 2)")
		% [meter, searched, nearer])
	_check(inside == 0, ("G2: his body was inside something solid for %d ticks of the search "
		+ "(none)%s") % [inside, (": " + ", ".join(met)) if inside > 0 else ""])
	_check(String(guard.get("state")) == "patrol" and ticks < 1500, ("G3: he looked about and "
		+ "went back to his round (%s, after %.1f s)") % [guard.get("state"), ticks / 60.0])
	_finish()


func _inside(space: PhysicsDirectSpaceState3D, feet: Vector3) -> Array[Dictionary]:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body
	query.collision_mask = SOLID
	query.transform = Transform3D(Basis.IDENTITY, feet + Vector3.UP * (0.05 + BODY_HEIGHT / 2.0))
	query.exclude = [_driver.get_rid()]
	return space.intersect_shape(query, 8)


func _open_app() -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-search-clearance-%d-%d.cfg" % [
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
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("GUARD SEARCH CLEARANCE RESULT: %d/%d passed; %d failed" % [_checks - _failures,
		_checks, _failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)
