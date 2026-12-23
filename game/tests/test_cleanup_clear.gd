extends SceneTree
## Meanwhile at the crossing, made clear (the author, 2026-12-20: "make it clear visible like a
## night vision camera of what they are doing"; "make sure the shots are cinematic"). The scene
## staged as the app stages it (crossing_cleanup.gd's stage()) for him lying anywhere a hit leaves
## him, 4 m to 36 m past the crossing (ALONG, road samples) and across the road (ACROSS), its clock
## run by hand through the shots:
## C1 the through-glass shot is the shelter camera's night view: its own camera environment, not
##    the world's (adjustment on, saturation about 0, a black to green to pale green colour
##    correction, its infrared lamp's light at least ten times the world's ambient), shown as that
##    camera's footage (its name and a clock from the hit's night); the shot sets it on the camera
##    filming it, and freeing the scene takes it off again; the world's environment is as built
##    (AgX at exposure 1.3, no volumetric fog, its ambient, no adjustment).
## C2 the two men and the tarp, while it is drawn over him, are inside the middle 80% of that
##    camera's frame, in front of it, seen from its lens on the shelter (within 0.6 m of it), the
##    lines to them crossing no part of the shelter and nothing solid.
## C3 every shot's subject is inside the middle 80% of its frame as the shot starts and as it
##    ends; no shot's camera is inside anything solid or under the ground; the line to its subject
##    crosses nothing solid and no tree's crown (each point of it lower than the tallest crown is
##    on the road's tree-free edge or in a clearing the forest leaves).
## C4 no shot is unlit: each is filmed through its own camera environment whose ambient light is at
##    least six times the world's; the doors are lit red by the van's tail lamps; the phone's glow
##    reaches the man's jaw.
## C5 the tarp is drawn over him on the scene's clock: held up at the men's hands as the shot
##    opens, coming down, and lying over him by the time it has settled.

const Cleanup = preload("res://features/missions/night_freight/crossing_cleanup.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const HitReplay = preload("res://features/missions/night_freight/hit_replay.gd")
const ALONG: Array[int] = [2, 4, 6, 8, 10, 12, 14, 16, 18]
const ACROSS: Array[float] = [-2.0, 0.0, 2.0]
const HIPS := 0.15
## The scene's clock is run in steps this long; the tarp is sampled held, coming down and laid.
const STEP := 1.0 / 30.0
const SAMPLES: Array[float] = [13.7, 15.0, 16.6]
## The frame's middle, as a share of its width and height either side of its centre.
const MIDDLE := 0.8
## The tallest crown of the roadside forest is under this; crowns stop this far short of the road's
## edge (roadside_forest.gd's CANOPY_GAP).
const CROWN_TOP := 30.0
const CANOPY_GAP := 0.5

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _terrain: Node3D
var _crossing: Node3D
var _open: Array[Rect2] = []
var _camera: Camera3D


class Lying extends Node3D:
	var at := Vector3.ZERO
	var bones := {}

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
	_scratch = OS.get_temp_dir().path_join("blackridge-cleanup-clear-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	var world := _app.get_node("IndustrialLoop")
	var road: RefCounted = world.get("road")
	_crossing = world.get("crossing") as Node3D
	_terrain = world.get("terrain") as Node3D
	_open.assign(world.get("clearings"))
	_open.append_array(_crossing.get("cleared_after"))
	var van := _app.get_node("FreightVan") as Node3D
	var sky := world.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment
	var built := sky.environment
	_camera = Camera3D.new()
	_app.add_child(_camera)
	_camera.make_current()
	var points: PackedVector3Array = road.points
	var index := int(_crossing.get("index"))
	var lying := Lying.new()
	_app.add_child(lying)
	for part in ["Head", "LeftFoot", "RightFoot", "LeftHand", "RightHand"]:
		var bone := Node3D.new()
		bone.name = part
		lying.add_child(bone)
		lying.bones[part] = bone
	var vision_faults: Array[String] = []
	var frame_faults: Array[String] = []
	var shot_faults: Array[String] = []
	var light_faults: Array[String] = []
	var tarp_faults: Array[String] = []
	var worn := ""
	var places := 0
	for step in ALONG:
		var basis := Basis(Vector3.UP, road.call("heading_at", index + step))
		for side in ACROSS:
			var place := "%d m past, %+.0f m across" % [step * 2, side]
			lying.at = points[index + step] + basis.x * side + Vector3.UP * HIPS
			(lying.bones["Head"] as Node3D).global_position = lying.at - basis.z * 0.8
			(lying.bones["LeftFoot"] as Node3D).global_position = lying.at + basis.z * 0.9 \
				- basis.x * 0.15
			(lying.bones["RightFoot"] as Node3D).global_position = lying.at + basis.z * 0.9 \
				+ basis.x * 0.15
			(lying.bones["LeftHand"] as Node3D).global_position = lying.at - basis.x * 0.35
			(lying.bones["RightHand"] as Node3D).global_position = lying.at + basis.x * 0.35
			var cleanup := Cleanup.new()
			_app.add_child(cleanup)
			cleanup.set_process(false)
			cleanup.call("stage", road, _crossing, lying, van)
			var shots: Array = cleanup.call("shots")
			var glass := _shot(shots, "through_glass")
			_vision(glass, built, place, vision_faults)
			if places == 0:
				worn = _worn(cleanup, glass)
			for each: Dictionary in shots:
				_framed(each, cleanup, place, shot_faults)
				_lit(each, built, place, light_faults)
			_run_clock(cleanup, glass, place, frame_faults, tarp_faults, light_faults)
			places += 1
			cleanup.free()
	var kept := _camera.environment == null
	var world_as_built := get_root().get_world_3d().environment == built \
		and built.tonemap_mode == Environment.TONE_MAPPER_AGX \
		and is_equal_approx(built.tonemap_exposure, 1.3) and not built.volumetric_fog_enabled \
		and is_equal_approx(built.ambient_light_energy, 0.08) and not built.adjustment_enabled
	_check(places == ALONG.size() * ACROSS.size() and vision_faults.is_empty()
		and worn.is_empty() and kept and world_as_built, ("C1: the through-glass shot is the "
		+ "shelter camera's night view at %d places (faults %d: %s); set on the camera filming "
		+ "it and taken off when the scene is freed (%s; %s); the world's environment as built "
		+ "(%s)") % [places, vision_faults.size(), vision_faults.slice(0, 4), _or_none(worn), kept,
		world_as_built])
	_check(frame_faults.is_empty(), ("C2: the men and the tarp inside the shelter camera's frame, "
		+ "seen from its lens, nothing between (%d faults: %s)") % [frame_faults.size(),
		frame_faults.slice(0, 5)])
	_check(shot_faults.is_empty(), ("C3: every shot's subject framed as it starts and ends, its "
		+ "camera in the open, the line to it clear of solids and crowns (%d faults: %s)") % [
		shot_faults.size(), shot_faults.slice(0, 6)])
	_check(light_faults.is_empty(), ("C4: no shot unlit: each through its own camera "
		+ "environment, the doors lit by the tail lamps, the phone's glow on his jaw (%d faults: "
		+ "%s)") % [light_faults.size(), light_faults.slice(0, 5)])
	_check(tarp_faults.is_empty(), ("C5: the tarp held up at the men's hands, coming down, then "
		+ "lying over him (%d faults: %s)") % [tarp_faults.size(), tarp_faults.slice(0, 5)])
	_app.queue_free()
	_finish()


func _or_none(found: String) -> String:
	return found if not found.is_empty() else "none"


func _shot(shots: Array, name: String) -> Dictionary:
	for each: Dictionary in shots:
		if each.get("name", "") == name:
			return each
	return {}


## C1 for one place: the through-glass shot's own environment and its footage's words.
func _vision(glass: Dictionary, built: Environment, place: String, faults: Array[String]) -> void:
	var found: Variant = glass.get("environment")
	if not found is Environment:
		faults.append("%s: no camera environment" % place)
		return
	var seen := found as Environment
	var ramp: Variant = seen.adjustment_color_correction
	var green := false
	if ramp is GradientTexture1D and (ramp as GradientTexture1D).gradient != null:
		var shades := (ramp as GradientTexture1D).gradient
		var low := shades.sample(0.0)
		var mid := shades.sample(0.6)
		var high := shades.sample(1.0)
		green = low.v <= 0.05 and mid.g > mid.r * 1.3 and mid.g > mid.b * 1.3 and high.v >= 0.8
	if seen == built or not seen.adjustment_enabled or seen.adjustment_saturation > 0.05 \
			or not green or seen.ambient_light_energy < built.ambient_light_energy * 10.0:
		faults.append("%s: saturation %.2f, green ramp %s, its lamp %.2f" % [place,
			seen.adjustment_saturation, green, seen.ambient_light_energy])
	var footage: Variant = glass.get("cctv")
	var label := ""
	var stamp := ""
	if footage is Dictionary:
		label = String((footage as Dictionary).get("label", ""))
		var clock: Variant = (footage as Dictionary).get("stamp")
		if clock is Callable:
			stamp = String((clock as Callable).call(1.0))
	if label != Mission.SHELTER_CAMERA or not stamp.begins_with(HitReplay.DAY) \
			or not stamp.contains(":"):
		faults.append("%s: footage \"%s\" \"%s\"" % [place, label, stamp])


## The through-glass shot's tick puts its environment on the camera filming it; freeing the scene
## takes it off. Empty if so.
func _worn(cleanup: Node, glass: Dictionary) -> String:
	var tick: Variant = glass.get("tick")
	if not tick is Callable:
		return "no tick"
	(tick as Callable).call(0.5)
	if _camera.environment == null or _camera.environment != glass.get("environment"):
		return "not set on the camera"
	var probe := Cleanup.new()
	_app.add_child(probe)
	probe.free()
	if _camera.environment == null:
		return "taken off by another scene"
	return ""


## C3 for one shot: its subject framed at its start and its end; its camera in the open; the line
## to the subject clear.
func _framed(each: Dictionary, cleanup: Node, place: String, faults: Array[String]) -> void:
	var name := String(each.get("name", ""))
	var subject: Variant = each.get("subject")
	if not subject is Array or (subject as Array).size() != 2:
		faults.append("%s %s: no subject" % [place, name])
		return
	var fov: Vector2 = each.get("fov", Vector2(40.0, 40.0))
	var skip := _skip(cleanup)
	for end in range(2):
		var view: Transform3D = each["from"] if end == 0 else each["to"]
		var at: Vector3 = (subject as Array)[end]
		var where := _in_frame(view, fov.x if end == 0 else fov.y, at)
		if not where.is_empty():
			faults.append("%s %s %s: subject %s" % [place, name, ["start", "end"][end], where])
		var inside := _inside(view.origin, skip)
		if not inside.is_empty():
			faults.append("%s %s %s: camera %s" % [place, name, ["start", "end"][end], inside])
		if not _clear(view.origin, at, skip):
			faults.append("%s %s %s: something solid before the subject" % [place, name,
				["start", "end"][end]])
		if not _clear_of_trees(view.origin, at):
			faults.append("%s %s %s: through a crown" % [place, name, ["start", "end"][end]])


## C4 for one shot: its own environment lifting the night.
func _lit(each: Dictionary, built: Environment, place: String, faults: Array[String]) -> void:
	var name := String(each.get("name", ""))
	var found: Variant = each.get("environment")
	if not found is Environment or found == built \
			or (found as Environment).ambient_light_energy < built.ambient_light_energy * 6.0:
		faults.append("%s %s: no lifting environment" % [place, name])
	if name == "doors":
		var red := 0
		var subject: Variant = each.get("subject")
		for lamp: Dictionary in each.get("lights", []):
			var colour: Color = lamp["colour"]
			var reach := float(lamp["range"])
			if colour.r > colour.g * 3.0 and subject is Array \
					and (lamp["at"] as Vector3).distance_to((subject as Array)[0]) < reach:
				red += 1
		if red < 2:
			faults.append("%s doors: %d red tail lamps reach the doors" % [place, red])


## The scene's clock run by hand to the end of the tarp and on to the phone: C2 and C5 at
## SAMPLES; C4's phone glow.
func _run_clock(cleanup: Node, glass: Dictionary, place: String, frames: Array[String],
		tarps: Array[String], lights: Array[String]) -> void:
	var lens: Vector3 = _crossing.call("camera_point")
	var from: Transform3D = glass.get("from", Transform3D.IDENTITY)
	if from.origin.distance_to(lens) > 0.6:
		frames.append("%s: the eye %.2f m from the shelter camera" % [place,
			from.origin.distance_to(lens)])
	cleanup.call("follow")
	var clock := 0.0
	var heights: Array[float] = []
	var laid := Transform3D.IDENTITY
	var skip := _skip(cleanup)
	for sample in SAMPLES:
		while clock < sample:
			cleanup.call("_process", STEP)
			clock += STEP
		var tarp := cleanup.get("tarp") as MeshInstance3D
		heights.append(tarp.global_position.y)
		laid = tarp.global_transform
		var view := _view_at(glass, (clock - Cleanup.TARP_AT) / float(Cleanup.SHOTS[2][1]))
		_camera.global_transform = view[0]
		_camera.fov = view[1]
		var targets := {"the tarp": tarp.global_position}
		for man: Node3D in cleanup.get("men"):
			targets["%s's feet" % man.name] = man.global_position + Vector3.UP * 0.1
			targets["%s's head" % man.name] = man.global_position + Vector3.UP * 1.7
		for label: String in targets:
			var at: Vector3 = targets[label]
			var where := _in_frame(view[0], view[1], at)
			if not where.is_empty():
				frames.append("%s at %.1f s: %s %s" % [place, sample, label, where])
			elif not bool(_crossing.call("clear_of_shelter", view[0].origin, at)):
				frames.append("%s at %.1f s: the shelter before %s" % [place, sample, label])
			elif not _clear(view[0].origin, at, skip):
				frames.append("%s at %.1f s: something solid before %s" % [place, sample, label])
	var body := cleanup.get("body") as Node3D
	var top := -INF
	for bone: Node3D in (body.get("bones") as Dictionary).values():
		top = maxf(top, (laid.affine_inverse() * bone.global_position).y)
	if heights.size() != 3 or heights[0] - heights[2] < 0.5 or heights[1] >= heights[0] - 0.05 \
			or heights[1] <= heights[2] + 0.02 or top > 0.02:
		tarps.append("%s: heights %s, his highest part %.2f m above it at the end" % [place,
			heights, top])
	while clock < Cleanup.PHONE_AT + 0.5:
		cleanup.call("_process", STEP)
		clock += STEP
	var glow := cleanup.get("glow") as OmniLight3D
	var talker := (cleanup.get("men") as Array)[1] as Node3D
	var jaw := talker.global_position + Vector3.UP * 1.55
	if glow.light_energy <= 0.0 or glow.global_position.distance_to(jaw) > glow.omni_range * 0.8:
		lights.append("%s phone: the glow %.2f m from his jaw, range %.2f" % [place,
			glow.global_position.distance_to(jaw), glow.omni_range])


## The director's camera `share` (0..1) into `shot`: its view and its field of view.
func _view_at(shot: Dictionary, share: float) -> Array:
	var eased := clampf(share, 0.0, 1.0)
	eased = eased * eased * (3.0 - 2.0 * eased)
	var from: Transform3D = shot.get("from", Transform3D.IDENTITY)
	var to: Transform3D = shot.get("to", Transform3D.IDENTITY)
	var fov: Vector2 = shot.get("fov", Vector2(40.0, 40.0))
	return [from.interpolate_with(to, eased), lerpf(fov.x, fov.y, eased)]


## Where `at` falls in the frame of a camera at `view` with `fov`: empty inside its middle,
## otherwise what is wrong.
func _in_frame(view: Transform3D, fov: float, at: Vector3) -> String:
	_camera.global_transform = view
	_camera.fov = fov
	if _camera.is_position_behind(at):
		return "behind the camera"
	var size := _camera.get_viewport().get_visible_rect().size
	var point := _camera.unproject_position(at) / size - Vector2(0.5, 0.5)
	if absf(point.x) > MIDDLE / 2.0 or absf(point.y) > MIDDLE / 2.0:
		return "at (%.2f, %.2f) of the frame" % [point.x + 0.5, point.y + 0.5]
	return ""


## The dark van's bodies, which the lines to the subjects pass (a subject may be on it).
func _skip(cleanup: Node) -> Array[RID]:
	var skip: Array[RID] = []
	var dark := cleanup.get("van") as CollisionObject3D
	if dark != null:
		skip.append(dark.get_rid())
		for part: CollisionObject3D in dark.find_children("*", "CollisionObject3D", true, false):
			skip.append(part.get_rid())
	return skip


## Empty if a camera at `eye` stands in the open: inside no solid shape, with ground under it.
func _inside(eye: Vector3, skip: Array[RID]) -> String:
	var space := _app.get_world_3d().direct_space_state
	var point := PhysicsPointQueryParameters3D.new()
	point.position = eye
	point.exclude = skip
	if not space.intersect_point(point, 1).is_empty():
		return "inside a solid"
	var down := PhysicsRayQueryParameters3D.create(eye + Vector3.UP * 0.05,
		eye + Vector3.DOWN * 80.0, 1, skip)
	var ground := space.intersect_ray(down)
	if ground.is_empty() or eye.y - (ground.position as Vector3).y < 0.2:
		return "under or on the ground"
	return ""


func _clear(eye: Vector3, at: Vector3, skip: Array[RID]) -> bool:
	var query := PhysicsRayQueryParameters3D.create(eye, at, 1, skip)
	var hit := _app.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or (hit.position as Vector3).distance_to(at) < 0.4


## Whether the line from `eye` to `at` stays out of the forest's crowns: every point of it lower
## than the tallest crown is on the road's tree-free edge or in a clearing the forest leaves.
func _clear_of_trees(eye: Vector3, at: Vector3) -> bool:
	var steps := maxi(int(eye.distance_to(at) / 0.5), 1)
	for step in range(steps + 1):
		var point := eye.lerp(at, float(step) / steps)
		if point.y - float(_terrain.call("height_at", point.x, point.z)) >= CROWN_TOP:
			continue
		if float(_terrain.call("road_clearance", point.x, point.z)) < CANOPY_GAP:
			continue
		var flat := Vector2(point.x, point.z)
		if _open.any(func(plot: Rect2) -> bool: return plot.has_point(flat)):
			continue
		return false
	return true


func _timeout() -> void:
	_check(false, "The clear cleanup's checks finish within 300 s")
	_finish()


func _finish() -> void:
	print("CLEANUP CLEAR RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
