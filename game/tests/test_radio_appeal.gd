extends SceneTree
## Rework Plan B, Part 1, task 3 (C72; docs/superpowers/plans/2026-12-16-rework-b1-missions-one-two.md):
## the radio appeal. Sealed and on his way from the transfer shed (Mission 2's stage 1), once the van
## is well clear of the shed's gate the radio asks for help finding the missing man, last seen on
## the Hill Road; it plays once.

const STAGE_ONE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=1\n"
const SHED_GATE := Vector3(-71.0, 0.0, 55.0)
const CLEAR := 150.0

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _hud: CanvasLayer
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
	_scratch = OS.get_temp_dir().path_join("blackridge-radio-appeal-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(STAGE_ONE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_hud = _app.get_node("DrivingHud")
	await process_frame
	await process_frame
	_hud.resume_requested.emit()
	await _seconds(1.0)
	_cargo = _app.get("cargo")
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	var points: PackedVector3Array = road.points
	var index := 950
	while index < points.size() - 1 and points[index].distance_to(SHED_GATE) < CLEAR:
		index += 1
	var basis := Basis(Vector3.UP, road.call("heading_at", index))
	_van.call("recover", Transform3D(basis, points[index] + basis.x + Vector3.UP * 0.1))
	var heard := ""
	var waited := 0.0
	while waited < 25.0 and not heard.contains("Hill Road"):
		var said := String(_hud.call("subtitle"))
		if said.begins_with("RADIO:") and not heard.contains(said):
			heard += said + " "
		await physics_frame
		waited += 1.0 / 60.0
	_check(heard.contains("Hill Road"), "W5: well clear of the shed, the radio asks for help "
		+ "finding the missing man, last seen on the Hill Road (\"%s\")" % heard)
	waited = 0.0
	while waited < 40.0 and String(_hud.call("subtitle")).begins_with("RADIO:"):
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(0.5)
	var again := false
	for tick in range(300):
		again = again or String(_hud.call("subtitle")).begins_with("RADIO:")
		await physics_frame
	_check(not again and not bool(_cargo.call("radio_due")), "W6: it plays once")
	_finish()


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await physics_frame


func _timeout() -> void:
	_check(false, "The radio appeal's checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("RADIO APPEAL RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
