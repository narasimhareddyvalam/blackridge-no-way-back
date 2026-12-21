extends SceneTree
## Rework Plan A's final review, findings 1-3 (C75; docs/superpowers/plans/2026-12-15-rework-a-camera.md):
## the camera behind the van never goes inside the van's own body, its hold included, once the rear
## doors have opened (finding 1); backed onto bay 9 in third person it rises over the roof rather
## than jamming against the van's rear at the dock (finding 2); and it never draws the door
## mirrors' glass, which only first person keeps live (finding 3).

const START := 1000
const LANE := 1.0
const DOCKED := Vector3(-47.75, 0.1, 23.16)
const MIRROR_LAYER := 8
const BODY := AABB(Vector3(-1.1, 0.0, -2.65), Vector3(2.2, 2.45, 5.8))
const VAN_REAR := 3.012

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _presentation: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-chase-walls-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_presentation = _van.get_node("VanPresentation")
	await process_frame
	_app.call("_resume")
	await _ticks(5)
	await _check_hold()
	await _check_dock()
	_check_mirrors()
	_finish()


func _camera() -> Camera3D:
	return _presentation.get("chase_camera") as Camera3D


func _inside(camera: Camera3D) -> bool:
	return BODY.has_point(_van.to_local(camera.global_position))


func _check_hold() -> void:
	var road: RefCounted = _app.get_node("IndustrialLoop").get("road")
	var points: PackedVector3Array = road.points
	var basis := Basis(Vector3.UP, road.call("heading_at", START))
	_van.call("recover", Transform3D(basis, points[START] + basis.x * LANE + Vector3.UP * 0.1))
	_van.set("rear_doors_open", true)
	await _ticks(30)
	_van.set("rear_doors_open", false)
	await _ticks(30)
	var held := _van.find_child("Hold", true, false) != null
	var camera := _camera()
	var inside_at: Array[String] = []
	for orbit: Vector2 in [Vector2(0.0, 0.1), Vector2(0.3, 0.0), Vector2(-0.3, 0.0),
			Vector2(0.6, 0.0), Vector2(1.2, 0.0), Vector2(0.0, 0.4)]:
		camera.set("orbit", orbit)
		camera.set("_idle", 0.0)
		await _ticks(3)
		if _inside(camera):
			inside_at.append(str(orbit))
	camera.call("recentre")
	_check(held and inside_at.is_empty(), "Finding 1: once the rear doors have opened (the hold "
		+ "built: %s), no swing round the van puts the camera inside it (inside at %s)" % [held,
		inside_at])


func _check_dock() -> void:
	_van.call("recover", Transform3D(Basis(Vector3.UP, PI), DOCKED))
	await _ticks(40)
	var camera := _camera()
	var local := _van.to_local(camera.global_position)
	var behind_rear := local.z - VAN_REAR
	_check(not _inside(camera) and (behind_rear > 2.5 or local.y > 2.6),
		"Finding 2: backed onto bay 9, the camera is not against or inside the van's rear: "
		+ "%.2f m behind it, %.2f m up" % [behind_rear, local.y])


func _check_mirrors() -> void:
	var camera := _camera()
	_check(camera.cull_mask & MIRROR_LAYER == 0, "Finding 3: the camera behind the van never draws "
		+ "the door mirrors' glass (mask %d)" % camera.cull_mask)


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The chase walls' checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("CHASE WALLS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
