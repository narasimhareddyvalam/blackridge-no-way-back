extends SceneTree
## Rework Plan C, Part 3, task 2 (spec §9.2: "bullet holes appear on the body and the glass"; §9.3:
## health shows in a chase): the marks on the van and the HUD's health alone. The van in the world:
## H1 a hole on the body shows a mark at that point, facing out along its normal, and it moves
##    with the van.
## H2 on the windshield the first hole stars the glass (its crack set where it hit), and the next
##    leaves a frosted mark.
## H3 clear_holes() removes every mark and the star.
## H4 no more than 24 marks: past that the oldest go first.
## H5 show_meters(80, -1, -1) shows the health row alone, and meters() reads (80, -1, -1). The
##    rows are found by name (HealthRow, StealthRow, StrengthRow) since the meters became icon
##    rows (the author's H2, 2026-12-19), each row one node in place of a name and a bar.
## The van is let land and settle first: its body's marks hang on the presentation, which follows
## the ground, so while the van still falls from its start a mark drifts with it.

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _look: Node3D
var _hud: CanvasLayer


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(120.0, true, false, true).timeout.connect(_timeout)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-holes-%d.cfg" % OS.get_process_id())
	root.add_child(_app)
	await process_frame
	_app.call("_resume")
	await physics_frame
	_van = _app.get_node("FreightVan")
	_look = _van.get_node("VanPresentation")
	_hud = _app.get("hud")
	_van.set("held", true)
	var settle := 0
	while settle < 180 and not (_van.is_on_floor() and absf(_van.velocity.y) < 0.6):
		await physics_frame
		settle += 1
	await _frames(60)
	if not _look.has_method("add_hole"):
		for label in ["H1", "H2", "H3", "H4"]:
			_check(false, "%s: the van has no add_hole" % label)
	else:
		await _body()
		await _glass()
		await _cleared()
		await _many()
	_meters()
	_finish()


func _body() -> void:
	var spot := Vector3(-1.0, 1.0, 1.0)
	var side := Vector3(-1.0, 0.0, 0.0)
	var before := int(_look.call("holes"))
	_look.call("add_hole", _van.global_transform * spot, _van.global_basis * side, false)
	await _frames(2)
	var mark := _newest()
	var placed := mark != null and mark.global_position.distance_to(_van.global_transform
		* spot) < 0.02 and mark.global_basis.z.normalized().dot(_van.global_basis * side) > 0.95
	_van.call("recover", _van.global_transform.translated(Vector3(3.0, 0.0, 0.0)))
	await _frames(2)
	var follows := mark != null \
		and mark.global_position.distance_to(_van.global_transform * spot) < 0.05
	_check(int(_look.call("holes")) == before + 1 and placed and follows, ("H1: a hole on the "
		+ "body makes a mark at the point, facing out (%s), moving with the van (%s)") % [placed,
		follows])


func _glass() -> void:
	var glass := _look.get("_windshield") as Node3D
	var at := glass.global_position
	var normal := -_van.global_basis.z
	var count := int(_look.call("holes"))
	_look.call("add_hole", at, normal, true)
	await _frames(2)
	var crack: Dictionary = _look.call("crack_state")
	var starred := float(crack.get("amount", 0.0)) > 0.0
	var first_marks := int(_look.call("holes"))
	_look.call("add_hole", glass.global_transform * Vector3(0.3, 0.1, 0.0), normal, true)
	await _frames(2)
	var frosted := int(_look.call("holes")) == first_marks + 1
	_check(starred and first_marks == count and frosted, ("H2: the windshield's first hole stars "
		+ "it (%s, marks %d -> %d), the next leaves a frosted mark (%s)") % [starred, count,
		first_marks, frosted])


func _cleared() -> void:
	_look.call("clear_holes")
	await _frames(2)
	var crack: Dictionary = _look.call("crack_state")
	_check(int(_look.call("holes")) == 0 and float(crack.get("amount", 0.0)) <= 0.0, ("H3: "
		+ "clear_holes() leaves %d marks and the star at %.2f") % [_look.call("holes"),
		float(crack.get("amount", 0.0))])


func _many() -> void:
	var first: Node3D = null
	for index in range(30):
		var at := _van.global_transform * Vector3(-1.0, 0.6 + index * 0.04, 0.5)
		_look.call("add_hole", at, _van.global_basis * Vector3(-1.0, 0.0, 0.0), false)
		await process_frame
		if index == 0:
			first = _newest()
	await _frames(2)
	_check(int(_look.call("holes")) == 24 and not is_instance_valid(first), ("H4: after 30 holes "
		+ "%d marks, the first gone (%s)") % [_look.call("holes"), not is_instance_valid(first)])
	_look.call("clear_holes")


func _meters() -> void:
	_hud.call("show_meters", 80.0, -1.0, -1.0)
	var strip := _hud.get("_meters") as Control
	var shown: Array[bool] = []
	for row_name in ["HealthRow", "StealthRow", "StrengthRow"]:
		var row := strip.find_child(row_name, true, false) as CanvasItem
		shown.append(row != null and row.visible)
	var reading: Vector3 = _hud.call("meters")
	var alone := shown[0] and not shown[1] and not shown[2]
	_check(alone and reading.is_equal_approx(Vector3(80.0, -1.0, -1.0)), ("H5: show_meters(80, "
		+ "-1, -1) shows the rows %s (health alone), reads %s") % [shown, reading])
	_hud.call("hide_meters")


func _newest() -> Node3D:
	var marks: Array = _look.call("hole_marks") if _look.has_method("hole_marks") else []
	return marks[-1] as Node3D if not marks.is_empty() else null


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The bullet holes' checks finish within 120 s")
	_finish()


func _finish() -> void:
	print("BULLET HOLES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
