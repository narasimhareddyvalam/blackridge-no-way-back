extends SceneTree
## Rework Plan C, Part 2, task 2 (spec §6.2, "The escape's rules"): Vale's crew walk only where a
## man can inside the east warehouse (`crew.gd`'s navigation mesh, each man's `walker`), their tree
## deciding as ever. From a stage 3 save, the crew out, the other men held, Ethan in the van (so no
## man sees him), a man given where Ethan was:
## C1 the racking's man in the aisle north of row B, Ethan last seen in the aisle south of it: he
##    runs round the row's end, never inside it, and gets there within 20 s.
## C2 one of the pallet's men, Ethan last seen in the corridor upstairs: he goes up the stair
##    (his feet on the office floor, 4.62 m) within 30 s, never inside a wall of the block.
## C3 the airfield's men keep their own way of walking: no walker given them.
## C4 (the final review's I1) Ethan last seen out on the fire escape, where no man can walk: the
##    corridor's man goes as near as he can, searches there and gives up, back on his round,
##    within 15 s.

const STAGE_THREE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const ROW_B := Rect2(250.5, 116.1, 15.45, 2.5)
const BLOCK := Rect2(232.484, 108.7, 12.016, 9.0)
const NORTH_OF_B := Vector3(258.0, 1.22, 120.05)
const SOUTH_OF_B := Vector3(258.0, 1.22, 114.7)
const BY_THE_PALLET := Vector3(247.0, 1.22, 126.5)
const IN_THE_CORRIDOR := Vector3(238.0, 4.62, 116.8)
const IN_THE_OFFICE := Vector3(235.0, 4.62, 113.0)
const ON_THE_FIRE_ESCAPE := Vector3(231.4, 4.62, 111.0)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _cargo: Node


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-crew-walk-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_THREE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	(_app.get_node("DrivingHud") as CanvasLayer).resume_requested.emit()
	await _seconds(1.5)
	_cargo = _app.get("cargo")
	var crew := _cargo.get("crew") as Node if _cargo != null else null
	if crew == null:
		for label in ["C1", "C2", "C3"]:
			_check(false, "%s: Mission 2 has no crew at stage 3" % label)
		_finish()
		return
	crew.call("begin")
	var men: Array = crew.get("men")
	await _check_round_the_row(men)
	await _check_up_the_stair(men)
	await _check_out_of_reach(men)
	_check_airfield()
	_finish()


func _check_round_the_row(men: Array) -> void:
	var man := _only(men, 2)
	_put(man, NORTH_OF_B, SOUTH_OF_B)
	man.set("last_known", SOUTH_OF_B)
	var time := 0.0
	var inside := false
	while _flat(man.global_position, SOUTH_OF_B) > 1.0 and time < 20.0:
		await physics_frame
		time += 1.0 / 60.0
		var at := man.global_position
		inside = inside or ROW_B.has_point(Vector2(at.x, at.z))
	_check(time < 20.0 and not inside, ("C1: the racking's man runs round row B's end to where "
		+ "Ethan was across it in %.1f s (20), inside the row %s") % [time, inside])


func _check_up_the_stair(men: Array) -> void:
	var man := _only(men, 0)
	_put(man, BY_THE_PALLET, IN_THE_CORRIDOR)
	man.set("last_known", IN_THE_CORRIDOR)
	var time := 0.0
	var walled := false
	while _flat(man.global_position, IN_THE_CORRIDOR) > 1.05 and time < 30.0:
		await physics_frame
		time += 1.0 / 60.0
		var at := man.global_position
		walled = walled or (BLOCK.grow(-0.2).has_point(Vector2(at.x, at.z)) and at.y < 4.3)
	var feet := man.global_position.y
	_check(time < 30.0 and absf(feet - 4.62) < 0.1 and not walled, ("C2: a pallet man goes up "
		+ "the stair and along the corridor to where Ethan was (feet %.2f m on the office floor, "
		+ "in %.1f s of 30), never through the block's walls (%s)") % [feet, time, walled])


func _check_out_of_reach(men: Array) -> void:
	var man := _only(men, 3)
	_put(man, IN_THE_OFFICE, ON_THE_FIRE_ESCAPE)
	man.set("last_known", ON_THE_FIRE_ESCAPE)
	var time := 0.0
	while time < 15.0 and not (String(man.get("state")) == "patrol"
			and (man.get("last_known") as Vector3) == Vector3.INF):
		await physics_frame
		time += 1.0 / 60.0
	_check(time < 15.0, ("C4: Ethan last seen on the fire escape, out of every man's reach: the "
		+ "corridor's man searched as near as he could and was back on his round in %.1f s (15), "
		+ "%s") % [time, man.get("state")])


func _check_airfield() -> void:
	var run := _app.get("run") as Node
	run.call("_ensure_encounter")
	var encounter := run.get("encounter") as Node
	var plain := encounter != null and not (encounter.get("guards") as Array).is_empty()
	if plain:
		for guard: Node in encounter.get("guards"):
			plain = plain and not (guard.get("walker") as Callable).is_valid()
	_check(plain, "C3: the airfield's men are given no walker (%s)" % plain)


## Man `index` the only one deciding: the others held where they stand.
func _only(men: Array, index: int) -> Node3D:
	for other in range(men.size()):
		(men[other] as Node).set_physics_process(other == index)
	return men[index] as Node3D


func _put(man: Node3D, at: Vector3, facing: Vector3) -> void:
	var none: Array[Vector3] = []
	var toward := Vector3(facing.x - at.x, 0.0, facing.z - at.z).normalized()
	man.call("setup", Transform3D(Basis.looking_at(toward, Vector3.UP), at), none)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The crew's walking checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("CREW WALK RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
