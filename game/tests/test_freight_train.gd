extends SceneTree
## Rework Plan C, Part 4, task 2 (spec §6.4 step 5: "beat a freight train to the port rail
## crossing"; §9.4 "a freight train (locomotive and wagons)"; §13 "the train blocking the convoy"):
## the freight train on the port line, the app's world loaded.
## T1 rolling at 13 m/s its front goes 52 ± 1 m in 4 s; every car on the rails (its middle within
##    0.1 m of the line, its floor at the rails' top); a car more than 30 m inside the portal is not
##    drawn, one nearer is.
## T2 the coastal crossing warns 20 ± 0.5 s before the front reaches it (the US minimum), its arms
##    are down at least 5 s before, and up within 7 s of the tail passing.
## T3 `occupies` the crossing's middle while a car spans it, not 1 s after the tail; the van driven
##    north into a passing car's side never gets its middle past the line's.
## T4 it comes to a stand in the yard on the main track, its front at x 1100 ± 15 and its tail past
##    x 806, every warning off.

const TRAIN := "res://features/vehicles/freight_train/freight_train.gd"
const LINE_Z := -10.0
const COASTAL := 726.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _line: Node3D
var _train: Node3D
var _van: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	if not ResourceLoader.exists(TRAIN):
		for label in ["T1", "T2", "T3", "T4"]:
			_check(false, "%s: there is no freight train (%s)" % [label, TRAIN])
		_finish()
		return
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-freight-train-%d.cfg" % OS.get_process_id())
	root.add_child(_app)
	await process_frame
	_app.call("_resume")
	await _frames(3)
	var world := _app.get("world") as Node
	_line = (world.get("harbour_flats") as Node).get("port_line") as Node3D
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_train = (load(TRAIN) as GDScript).new() as Node3D
	_train.name = "FreightTrain"
	_app.add_child(_train)
	_train.call("setup", _line, world.get("container_yard"), 12, 4127)
	await _rolling()
	await _into_its_side()
	await _warning_and_stand()
	_finish()


func _rolling() -> void:
	var start := float(_line.call("along_of", 650.0))
	_train.call("run", start, 13.0)
	await _seconds(4.0)
	var went := float(_train.get("front_along")) - start
	var off := 0.0
	var drawn := true
	var portal := float(_line.get("PORTAL_X")) - 30.0
	var hidden := 0
	var shown := 0
	for car: Node3D in _train.get("cars"):
		off = maxf(off, maxf(absf(car.global_position.z - LINE_Z), absf(car.global_position.y
			- (-0.12 + 0.2))))
		var half := 10.5 if String(car.name) == "Locomotive" else 9.15
		var ought := car.global_position.x + half > portal
		drawn = drawn and car.visible == ought
		if car.visible:
			shown += 1
		else:
			hidden += 1
	_check(absf(went - 52.0) <= 1.0 and off <= 0.1 and drawn and shown > 0 and hidden > 0, (
		"T1: went %.1f m in 4 s (52 ± 1), cars at most %.3f m off the rails, drawn only within 30 m "
		+ "of the portal (%s: %d shown, %d not)") % [went, off, drawn, shown, hidden])
	_train.call("clear")


func _into_its_side() -> void:
	var at := float(_line.call("along_of", COASTAL))
	_train.call("run", at - 13.0 * 3.0, 13.0)
	var start := Vector3(727.6, 0.0, LINE_Z + 12.0)
	start.y = _ground(start) + 0.1
	_van.call("recover", Transform3D(Basis.IDENTITY, start))
	await _until(func() -> bool: return float(_train.get("front_along")) >= at + 20.0, 8.0)
	var furthest := INF
	var time := 0.0
	while time < 6.0:
		Input.action_press("accelerate", 0.6)
		await physics_frame
		time += 1.0 / 60.0
		furthest = minf(furthest, _van.global_position.z)
	Input.action_release("accelerate")
	_check(furthest > LINE_Z, ("T3: the van driven north into a passing car's side: its middle "
		+ "never past the line's (furthest z %.2f, the line's %.1f)") % [furthest, LINE_Z])
	_train.call("clear")
	_van.call("recover", Transform3D(Basis.IDENTITY, Vector3(727.6, start.y, 40.0)))


func _warning_and_stand() -> void:
	var at := float(_line.call("along_of", COASTAL))
	_train.call("run", at - 13.0 * 24.0, 13.0)
	var middle := Vector3(COASTAL, 0.0, LINE_Z)
	var warned := INF
	var down := INF
	var front := INF
	var tail := INF
	var up := INF
	var spans_wrong := false
	var after_wrong := false
	var time := 0.0
	while bool(_train.get("rolling")) and time < 120.0:
		await physics_frame
		time += 1.0 / 60.0
		var front_along := float(_train.get("front_along"))
		var tail_along := float(_train.call("tail_along"))
		if warned == INF and bool(_line.call("warning", 0)):
			warned = time
		if down == INF and bool(_line.call("gates_down", 0)):
			down = time
		if front == INF and front_along >= at:
			front = time
		if tail == INF and tail_along > at:
			tail = time
		if tail != INF and up == INF and bool(_line.call("gates_up", 0)):
			up = time
		var spans := front_along >= at and tail_along <= at
		if spans and not bool(_train.call("occupies", middle, 0.0)):
			spans_wrong = true
		if tail != INF and time > tail + 1.0 and bool(_train.call("occupies", middle, 0.0)):
			after_wrong = true
	_check(absf(front - warned - 20.0) <= 0.5 and front - down >= 5.0 and up - tail <= 7.0, (
		"T2: warned %.1f s before the front (20 ± 0.5), the arms down %.1f s before it (5), up "
		+ "%.1f s after the tail (7)") % [front - warned, front - down, up - tail])
	_check(not spans_wrong and not after_wrong, ("T3: occupies the crossing while a car spans it "
		+ "(%s), not 1 s after the tail (%s)") % [not spans_wrong, not after_wrong])
	var cars: Array = _train.get("cars")
	var front_x := (cars[0] as Node3D).global_position.x + 10.5
	var tail_x := (cars[-1] as Node3D).global_position.x - 9.15
	var quiet := not bool(_line.call("warning", 0)) and not bool(_line.call("warning", 1))
	_check(not bool(_train.get("rolling")) and absf(front_x - 1100.0) <= 15.0 and tail_x > 806.0
		and quiet, ("T4: at a stand (%s) with its front at x %.1f (1100 ± 15), its tail at x %.1f "
		+ "(past 806), every warning off (%s)") % [not bool(_train.get("rolling")), front_x,
		tail_x, quiet])


func _ground(at: Vector3) -> float:
	var query := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 30.0,
		at + Vector3.DOWN * 30.0, 1, [_van.get_rid()])
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _seconds(seconds: float) -> void:
	await _until(func() -> bool: return false, seconds)


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The freight train's checks finish within 300 s")
	_finish()


func _finish() -> void:
	Input.action_release("accelerate")
	print("FREIGHT TRAIN RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
