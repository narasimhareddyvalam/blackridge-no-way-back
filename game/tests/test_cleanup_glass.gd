extends SceneTree
## Rework Plan E part 6, task 4's final review, finding 3: the crossing cleanup's through-glass
## shot (spec §7.3, shot 3: the two men over the man on the road, seen through the bus shelter's
## glass) with the shelter past the crossing, for him lying anywhere a hit leaves him: from 4 m to
## 36 m past the crossing (ALONG, road samples) and across the road (ACROSS). Each place staged
## as the app stages the scene (crossing_cleanup.gd's stage()):
## G1 the shot is seen from the shelter camera's lens (within 0.6 m of it), and from there, as it
##    starts and as it ends, the lines to him and to both men's heads cross no part of the shelter,
##    neither its glass nor any other (every shelter mesh, read here).
## Changed 2026-12-20 (the author: "make it clear visible like a night vision camera of what they
## are doing"): the shot is now the shelter camera's own night view from its lens on the shelter's
## roof corner, so it no longer looks through the glass from behind the shelter; G1 asked for glass
## between, and now asks for the camera's lens and nothing of the shelter between.

const Cleanup = preload("res://features/missions/night_freight/crossing_cleanup.gd")
const ALONG: Array[int] = [2, 4, 6, 8, 10, 12, 14, 16, 18]
const ACROSS: Array[float] = [-2.0, 0.0, 2.0]
## His hips above the road where he lies; the shot looks this high over them; a standing man's head
## this high over them.
const HIPS := 0.15
const LOOK := 0.4
const HEAD := 1.5

var _checks: int = 0
var _failures: int = 0
var _scratch: String


class Lying extends Node3D:
	var at := Vector3.ZERO

	func hips_position() -> Vector3:
		return at


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-cleanup-glass-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(app)
	await process_frame
	await process_frame
	var world := app.get_node("IndustrialLoop")
	var road: RefCounted = world.get("road")
	var crossing := world.get("crossing") as Node3D
	var van := app.get_node("FreightVan") as Node3D
	var shelter := crossing.get_node("Shelter") as Node3D
	var panes: Array[MeshInstance3D] = []
	var solid: Array[MeshInstance3D] = []
	for part: MeshInstance3D in shelter.find_children("*", "MeshInstance3D", true, false):
		var surface := part.material_override as BaseMaterial3D
		if surface != null and surface.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			panes.append(part)
		else:
			solid.append(part)
	var points: PackedVector3Array = road.points
	var index := int(crossing.get("index"))
	var lying := Lying.new()
	app.add_child(lying)
	var blocked: Array[String] = []
	var places := 0
	for step in ALONG:
		var basis := Basis(Vector3.UP, road.call("heading_at", index + step))
		for side in ACROSS:
			lying.at = points[index + step] + basis.x * side + Vector3.UP * HIPS
			var cleanup := Cleanup.new()
			app.add_child(cleanup)
			cleanup.call("stage", road, crossing, lying, van)
			var shot: Dictionary = {}
			for each: Dictionary in cleanup.call("shots"):
				if each["name"] == "through_glass":
					shot = each
			var across: Vector3 = (cleanup.call("_stop") as Transform3D).basis.x
			var targets: Array[Vector3] = [lying.at + Vector3.UP * LOOK,
				lying.at - across * Cleanup.BESIDE + Vector3.UP * HEAD,
				lying.at + across * Cleanup.BESIDE + Vector3.UP * HEAD]
			var place := "%d m past, %+.0f m across" % [step * 2, side]
			var lens: Vector3 = crossing.call("camera_point")
			for view: Transform3D in [shot["from"], shot["to"]]:
				if view.origin.distance_to(lens) > 0.6:
					blocked.append("%s: %.2f m from the shelter camera" % [place,
						view.origin.distance_to(lens)])
				for target in targets:
					if _crossed(panes, view.origin, target) != null:
						blocked.append("%s: its glass across" % place)
					var part := _crossed(solid, view.origin, target)
					if part != null:
						blocked.append("%s: a part %s across" % [place, part.get_aabb().size])
			places += 1
			cleanup.free()
	_check(places == ALONG.size() * ACROSS.size() and blocked.is_empty(), ("G1: the through-glass "
		+ "shot is seen from the shelter camera's lens, him and both men clear of every part of "
		+ "the shelter at %d places (%d blocked views: %s)") % [places, blocked.size(),
		blocked.slice(0, 8)])
	app.queue_free()
	_finish()


## The first of `parts` the line from `from` to `to` crosses (each in its own box), or null.
func _crossed(parts: Array[MeshInstance3D], from: Vector3, to: Vector3) -> MeshInstance3D:
	for part in parts:
		var inverse := part.global_transform.affine_inverse()
		if part.get_aabb().intersects_segment(inverse * from, inverse * to) != null:
			return part
	return null


func _timeout() -> void:
	_check(false, "The through-glass checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("CLEANUP GLASS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
