extends SceneTree
## Dead Freight's trap (spec §6.3: "two SUVs swing in and box him in"), found by Plan E part 3's
## final review: SUV A's swing from its wait between the south blocks drove straight through the
## south-east block's west slot, and SUV B's, mirrored, through the north-east block's.
## S1 each SUV's swing, from where it waits to where it boxes the van in, keeps its body clear of
##    every container stack (an SUV-sized box swept along each leg meets nothing in the wharf).

const Ambush = preload("res://features/missions/last_run/ambush.gd")
const BODY := Vector3(2.0, 1.6, 4.9)

var _checks: int = 0
var _failures: int = 0
var _app: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(120.0, true, false, true).timeout.connect(_timeout)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(_app)
	await process_frame
	await process_frame
	for frame in range(5):
		await physics_frame
	var space := _app.get_world_3d().direct_space_state
	var hits: Array[String] = []
	for side in range(2):
		var from: Vector3 = (Ambush.SUV_A if side == 0 else Ambush.SUV_B).origin
		var route: Array[Vector3] = Ambush.ROUTE_A if side == 0 else Ambush.ROUTE_B
		for target: Vector3 in route:
			var safe := _sweep(space, from, target)
			if safe < 1.0:
				hits.append("SUV %s from %s to %s, stopped at %.0f%%" % ["AB"[side], from, target,
					safe * 100.0])
			from = target
	_check(hits.is_empty(), "S1: both SUVs' swings keep clear of the containers (hits: %s)" % [
		hits])
	_finish()


## How far along the leg from `from` to `to` an SUV-sized box gets before it meets anything solid
## (1.0: the whole way).
func _sweep(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = BODY
	query.shape = box
	var way := Vector3(to.x - from.x, 0.0, to.z - from.z)
	query.transform = Transform3D(Basis.looking_at(way.normalized(), Vector3.UP), from
		+ Vector3.UP * (BODY.y / 2.0 + 0.3))
	query.motion = way
	var result := space.cast_motion(query)
	return result[0] if result.size() == 2 else 0.0


func _timeout() -> void:
	_check(false, "The trap's swing checks finish within 120 s")
	_finish()


func _finish() -> void:
	print("AMBUSH SWING RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
