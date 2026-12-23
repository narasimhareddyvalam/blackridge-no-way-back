extends RefCounted
## The cutscene that says why Ethan drives to the waterfront (the author's note at the film's
## 12:10): after the dispatcher's text and video and the call to the number on the poster, before
## DRIVE TO THE WATERFRONT. It is made only of what the story holds (docs/GAME_STORY.md, Mission
## 3; `last_run.gd`'s DISPATCH_TEXT): the text with its words on screen, "berth 2, 01:40. Do it
## and it disappears"; the van's lights coming up at the station; and the waterfront at night,
## berth 2 under its floodlights with the crane, a pair of headlights coming in from the gate.
## Ethan has no face rig, so the first shot stands by him with the phone's cold light on him;
## the van never moves, and the lights in the last shot are a stand-in for it (a rig this file
## makes and frees). Each cut dips through black (the director's). Its lens and framing, the
## shot lengths and the stand-in lights' pace are Claude Code's choices, drafts for the author
## (C03); the words are the story's. A shot's `subject` is what it keeps in frame (the test
## reads it); the director ignores the key.

const PHONE_SECONDS := 6.0
const LIGHTS_SECONDS := 5.0
const WATERFRONT_SECONDS := 7.0
const EYE_HEIGHT := 1.5
const PHONE_GLOW := Color(0.6, 0.75, 1.0)
const HEADLIGHT := Color(1.0, 0.94, 0.8)
const LANE_LEAD := 30.0
const LANE_REACH := 105.0
const LANE_HEIGHT := 0.8
const LANE_SIDE := 0.6
const APPROACH_AWAY := 45.0

var rig: Node3D


## The shots, for Ethan (`driver`) standing facing `facing`, the van `vehicle` at its pump, the
## waterfront's `gate` and `berth`; the stand-in headlights go under `parent`.
func shots(dispatcher: String, text: String, vehicle: CollisionObject3D, driver: Node3D,
		facing: Vector3, gate: Vector3, berth: Vector3, parent: Node) -> Array:
	var space := vehicle.get_world_3d().direct_space_state
	var skip: Array[RID] = [vehicle.get_rid()]
	if driver is CollisionObject3D:
		skip.append((driver as CollisionObject3D).get_rid())
	var ethan_at := driver.global_position
	_make_rig(parent, gate)
	return [
		_phone(space, skip, dispatcher, text, ethan_at, facing),
		_headlights(space, skip, vehicle),
		_waterfront(space, skip, gate, berth),
	]


func clear() -> void:
	if is_instance_valid(rig):
		rig.queue_free()
	rig = null


func _phone(space: PhysicsDirectSpaceState3D, skip: Array[RID], dispatcher: String, text: String,
		ethan_at: Vector3, facing: Vector3) -> Dictionary:
	var flat := Vector3(facing.x, 0.0, facing.z).normalized()
	if flat == Vector3.ZERO:
		flat = Vector3.BACK
	var subject := ethan_at + Vector3.UP * EYE_HEIGHT
	var eyes := _pick(space, skip, subject, [
		[_around(flat, 30.0, 2.4), _around(flat, 20.0, 1.7)],
		[_around(flat, -30.0, 2.4), _around(flat, -20.0, 1.7)],
		[_around(flat, 150.0, 2.4), _around(flat, 160.0, 1.7)],
		[_around(flat, -150.0, 2.4), _around(flat, -160.0, 1.7)],
		[_around(flat, 90.0, 2.4), _around(flat, 80.0, 1.7)],
		[_around(flat, -90.0, 2.4), _around(flat, -80.0, 1.7)],
		[_around(flat, 180.0, 3.4), _around(flat, 180.0, 2.4)],
	])
	var up := Vector3.UP * 0.15
	return {"name": "phone", "seconds": PHONE_SECONDS, "fov": Vector2(36.0, 30.0),
		"exposure": 1.3, "gamma": 0.8, "subject": subject,
		"caption": [dispatcher, text],
		"lights": [{"at": subject + flat * 0.4 - Vector3.UP * 0.25, "colour": PHONE_GLOW,
			"energy": 1.6, "range": 3.0}],
		"from": _look(ethan_at + eyes[0] + up, subject),
		"to": _look(ethan_at + eyes[1], subject)}


func _headlights(space: PhysicsDirectSpaceState3D, skip: Array[RID],
		vehicle: Node3D) -> Dictionary:
	var nose := vehicle.to_global(Vector3(0.0, 0.9, -2.4))
	var eyes := _pick_local(space, skip, nose, vehicle, [
		[Vector3(5.5, 0.9, -7.0), Vector3(-4.0, 1.1, -8.0)],
		[Vector3(-5.5, 0.9, -7.0), Vector3(4.0, 1.1, -8.0)],
		[Vector3(6.0, 1.2, -4.0), Vector3(3.0, 1.2, -9.0)],
		[Vector3(-6.0, 1.2, -4.0), Vector3(-3.0, 1.2, -9.0)],
		[Vector3(0.0, 1.4, -9.0), Vector3(2.0, 1.4, -10.0)],
	])
	var beams: Array = []
	for side in [-0.7, 0.7]:
		beams.append({"at": vehicle.to_global(Vector3(side, 0.8, -3.4)), "colour": HEADLIGHT,
			"energy": 5.0, "range": 16.0})
	return {"name": "headlights", "seconds": LIGHTS_SECONDS, "fov": Vector2(44.0, 38.0),
		"exposure": 1.25, "gamma": 0.8, "subject": nose, "lights": beams,
		"from": _look(eyes[0], nose), "to": _look(eyes[1], nose)}


func _waterfront(space: PhysicsDirectSpaceState3D, skip: Array[RID], gate: Vector3,
		berth: Vector3) -> Dictionary:
	var subject := berth + Vector3.UP * 1.2
	var along := Vector3(-24.0, 3.0, -2.0)
	var eyes := _pick(space, skip, subject, [
		[Vector3(40.0, 11.0, 22.0), Vector3(36.0, 9.5, 16.0)],
		[Vector3(40.0, 11.0, -22.0), Vector3(36.0, 9.5, -16.0)],
		[Vector3(-30.0, 12.0, 16.0), Vector3(-26.0, 10.0, 12.0)],
		[Vector3(-30.0, 12.0, -16.0), Vector3(-26.0, 10.0, -12.0)],
		[Vector3(-12.0, 14.0, -30.0), Vector3(-8.0, 12.0, -26.0)],
	], berth)
	return {"name": "waterfront", "seconds": WATERFRONT_SECONDS, "fov": Vector2(58.0, 50.0),
		"exposure": 1.35, "gamma": 0.78, "subject": subject,
		"tick": _drive_lights.bind(gate, berth),
		"from": _look(berth + eyes[0], berth + along),
		"to": _look(berth + eyes[1], berth + along * 1.3)}


func _make_rig(parent: Node, gate: Vector3) -> void:
	clear()
	rig = Node3D.new()
	rig.name = "WaterfrontReasonLights"
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = HEADLIGHT
	for side in [-LANE_SIDE, LANE_SIDE]:
		var lamp := OmniLight3D.new()
		lamp.light_color = HEADLIGHT
		lamp.light_energy = 6.0
		lamp.omni_range = 11.0
		lamp.position = Vector3(0.0, 0.0, side)
		rig.add_child(lamp)
		var bulb := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = 0.16
		ball.height = 0.32
		bulb.mesh = ball
		bulb.material_override = glow
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bulb.position = Vector3(0.0, 0.0, side)
		rig.add_child(bulb)
	parent.add_child(rig)
	rig.global_position = gate + Vector3(-LANE_LEAD, LANE_HEIGHT, 0.0)
	rig.visible = false


func _drive_lights(time: float, gate: Vector3, berth: Vector3) -> void:
	if not is_instance_valid(rig):
		return
	rig.visible = true
	var share := clampf(time / WATERFRONT_SECONDS, 0.0, 1.0)
	var start := gate + Vector3(-LANE_LEAD, LANE_HEIGHT, 0.0)
	var stop := Vector3(berth.x - APPROACH_AWAY, LANE_HEIGHT, berth.z - 8.0)
	var through := gate + Vector3(0.0, LANE_HEIGHT, 0.0)
	var here: Vector3
	if share < 0.25:
		here = start.lerp(through, share / 0.25)
	else:
		here = through.lerp(stop, smoothstep(0.0, 1.0, (share - 0.25) / 0.75))
	var heading := (stop - start) if share >= 0.25 else (through - start)
	rig.global_position = here
	rig.global_basis = Basis.looking_at(Vector3(heading.x, 0.0, heading.z).normalized(),
		Vector3.UP)


static func _around(flat: Vector3, degrees: float, reach: float) -> Vector3:
	return flat.rotated(Vector3.UP, deg_to_rad(degrees)) * reach + Vector3.UP * (EYE_HEIGHT + 0.1)


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	var up := Vector3.UP if absf((at - eye).normalized().y) < 0.98 else Vector3.FORWARD
	return Transform3D(Basis.looking_at(at - eye, up), eye)


static func _clear(space: PhysicsDirectSpaceState3D, skip: Array[RID], subject: Vector3,
		eye: Vector3) -> bool:
	var point := PhysicsPointQueryParameters3D.new()
	point.position = eye
	point.exclude = skip
	if not space.intersect_point(point, 1).is_empty():
		return false
	var ray := PhysicsRayQueryParameters3D.create(subject, eye, 1, skip)
	return space.intersect_ray(ray).is_empty()


## The first pair of offsets (from, to) from `base` (the subject unless given) whose two eyes
## see `subject` clear; the last pair when none does. Returns them as offsets.
func _pick(space: PhysicsDirectSpaceState3D, skip: Array[RID], subject: Vector3,
		pairs: Array, base: Vector3 = Vector3.INF) -> Array:
	var origin := base if base != Vector3.INF else subject - Vector3.UP * EYE_HEIGHT
	for pair: Array in pairs:
		if _clear(space, skip, subject, origin + (pair[0] as Vector3)) \
				and _clear(space, skip, subject, origin + (pair[1] as Vector3)):
			return pair
	return pairs[-1]


func _pick_local(space: PhysicsDirectSpaceState3D, skip: Array[RID], subject: Vector3,
		vehicle: Node3D, pairs: Array) -> Array:
	for pair: Array in pairs:
		var from := vehicle.to_global(pair[0] as Vector3)
		var to := vehicle.to_global(pair[1] as Vector3)
		if _clear(space, skip, subject, from) and _clear(space, skip, subject, to):
			return [from, to]
	return [vehicle.to_global((pairs[-1] as Array)[0] as Vector3),
		vehicle.to_global((pairs[-1] as Array)[1] as Vector3)]
