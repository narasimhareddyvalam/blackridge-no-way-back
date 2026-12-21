extends SceneTree
## The props and clips made for the game (docs/superpowers/specs/2026-12-18-made-props-design.md;
## the author, 2026-12-18: "lets do ourselves few things and add them"): each model built in
## Blender by tools/art/build_harbour_props.py, each clip written by
## tools/art/make_harbour_clips.py.
## P1 the airfield's windsock is the model made for it, where P8 sites it: an FAA L-807 size
##    2 wind cone (AC 150/5345-27F), its sock 3.66 m long with a 0.91 m throat, its first
##    three-eighths held in the frame (the free sock begins 1.37 m back), its swivel 4.5-6.5 m up.
## P2 it flies with its own clip: an AnimationPlayer under it plays "fly" from
##    res://animations/windsock_fly.tres, looping, its swivel and the four free segments keyed and
##    the framed part never, the loop closing without a jump (the wrap from the last key to the
##    first no bigger than 1.5 times the clip's largest step); no game script names those parts
##    (one writer).
## P3 it moves as a wind cone in a storm: the frame swings 3-10 degrees either side with the gusts,
##    the tail more than the first free segment, and the tail never more than 0.6 m below the
##    throat.
## P4 the channel buoy is the model made for it, afloat in the harbour on the channel's green side:
##    a USCG 5x11 lighted buoy (COMDTINST M16500.3A's table: a 5 ft hull, its light 8 ft above the
##    water), at BUOY_AT, 20 m or more off the quay, its hull 1.52 m across, its lens 2.44 m up,
##    on the same side of the channel as the green pile beacon.
## P5 the harbour mouth's pile beacons as charted ("red right returning", IALA B): a ship coming
##    in from the east (heading -x) has the red beacon on its right, at the smaller z.
## P6 the buoy rides its own clip: an AnimationPlayer under it plays "ride" from
##    res://animations/channel_buoy_ride.tres, 8 s, looping without a jump; it heaves 0.1-0.6 m
##    and rolls no more than 8 degrees; its lens lights for 0.4 s in every 4 s ("Fl G 4s":
##    Bowditch, "0.4 second period of light followed by a 3.6 second eclipse"), by emission with no
##    light, as the airfield's rotating beacon (test_place_machines K4 holds the world's lights),
##    sampled forward from the clip's start as it plays (a seek backward across a discrete key
##    applies the key it crossed).
## P7 eight traffic cones made for the game mark off the harbour crane's working area: MUTCD 28 in
##    (0.711 m) cones on a 13.875 in (0.352 m) base, each standing on the slab, 1.5-4 m outside the
##    crane's base, 18 m or more from berth 2, none with a collider (as the roadworks' drums), each
##    with its white retroreflective collars; and none in Mission 3's way (ambush.gd): 2.5 m or
##    more from COVER_AT, where Ethan hides behind the base, 1.5 m or more from every man's walk
##    (POSTS) and 2.5 m or more from the SUVs' swing (ROUTE_A, ROUTE_B).
## P8 the windsock stands where the FAA puts a primary wind cone (the author, 2026-12-19: "fix
##    them"): outside the runway's safety area, object-free area and obstacle-free zone, which a
##    primary wind cone may not stand in (AC 150/5340-30J 6.6.3.1.2; AC 150/5300-13B Chg 1,
##    Table 6-1), sized for the PC-12 (design group II, small aircraft: the object-free area
##    500 ft wide, Table G-3), even with its sock swung toward the runway; alongside the runway,
##    readily visible to pilots (6.6.3.1.1); 5 m or more inside the fence; and 30 m or more from
##    the apron, the taxiway, the hangar, the PC-12 and Mission 4's marks (last_run.gd's
##    ADRIAN_SUV_FROM and AT_THE_WHEEL), where Adrian's men stand, walk and drive.

const WINDSOCK_GLB := "res://features/environments/harbour_flats/art/windsock/windsock.glb"
const WINDSOCK_CLIPS := "res://animations/windsock_fly.tres"
const WINDSOCK_AT := Vector3(1060.0, -0.1, -165.0)
const SOCK_LENGTH := 3.66
const THROAT := 0.91
const RIGID := SOCK_LENGTH * 3.0 / 8.0
const SWIVEL := "WindsockSwivel"
const BUOY_GLB := "res://features/environments/harbour_flats/art/channel_buoy/channel_buoy.glb"
const BUOY_CLIPS := "res://animations/channel_buoy_ride.tres"
const BUOY_AT := Vector3(1045.0, -2.6, 250.0)
const QUAY_X := 1000.0
const HULL := 1.52
const FOCAL := 2.44
const CHANNEL_Z := 210.0
const CONE_GLB := "res://features/environments/harbour_flats/art/traffic_cone/traffic_cone.glb"
const CONE_TALL := 0.711
const CONE_BASE := 0.352
const SLAB_TOP := -0.1
const CRANE_BASE := Rect2(977.5, 257.5, 9.0, 9.0)
const Ambush = preload("res://features/missions/last_run/ambush.gd")
const BERTH := Rect2(990.3, 228.0, 3.4, 8.0)
const SEGMENTS := 5
## The PC-12's runway object-free area, 500 ft wide (AC 150/5300-13B Chg 1, Table G-3).
const ROFA_WIDTH := 500.0 * 0.3048
## How far the sock reaches from its mast when it flies: its length and half a metre more.
const SOCK_REACH := SOCK_LENGTH + 0.5
const CLEAR := 30.0
const LastRun = preload("res://features/missions/last_run/last_run.gd")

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
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(_app)
	await process_frame
	await physics_frame
	var flats := _app.get_node("IndustrialLoop").get("harbour_flats") as Node3D
	var field := flats.get("airfield") as Node3D if flats != null else null
	_check_windsock(field)
	_check_siting(field)
	_check_buoy(flats)
	_check_cones(flats.get("waterfront") as Node3D if flats != null else null)
	_finish()


## The sock's segments from the throat back, as paths under the model.
func _segment_paths() -> Array[String]:
	var paths: Array[String] = []
	var path := SWIVEL
	for index in range(1, SEGMENTS + 1):
		path += "/WindsockSock%d" % index
		paths.append(path)
	return paths


func _check_windsock(field: Node3D) -> void:
	var holder := field.get("windsock") as Node3D if field != null else null
	var model := holder.get_node_or_null("Model") as Node3D if holder != null else null
	var swivel := model.get_node_or_null(SWIVEL) as Node3D if model != null else null
	var segments: Array[MeshInstance3D] = []
	for path in _segment_paths():
		var segment := model.get_node_or_null(path) as MeshInstance3D if model != null else null
		if segment != null:
			segments.append(segment)
	if model == null or swivel == null or segments.size() != SEGMENTS:
		_check(false, "P1: the windsock made for the game (model %s, swivel %s, %d segments)" % [
			model != null, swivel != null, segments.size()])
		_check(false, "P2: the windsock's own clip (no model)")
		_check(false, "P3: the windsock flies in the storm (no model)")
		return
	var length := segments[SEGMENTS - 1].get_aabb().end.x
	for index in range(1, SEGMENTS):
		length += segments[index].position.x
	var throat := segments[0].get_aabb().size
	var framed := segments[1].position.x
	_check(model.scene_file_path == WINDSOCK_GLB and holder.position.distance_to(WINDSOCK_AT)
		< 0.01 and absf(length - SOCK_LENGTH) <= 0.03 and absf(throat.y - THROAT) <= 0.02
		and absf(throat.z - THROAT) <= 0.02 and absf(framed - RIGID) <= 0.02
		and swivel.position.y >= 4.5 and swivel.position.y <= 6.5, ("P1: the windsock made for "
		+ "the game (%s) at %s, its sock %.3f m long with a %.3f x %.3f m throat, framed for its "
		+ "first %.3f m, its swivel %.2f m up") % [model.scene_file_path, holder.position, length,
		throat.y, throat.z, framed, swivel.position.y])
	var player := model.get_node_or_null("SockAnimation") as AnimationPlayer
	_check_clip(player)
	_check_flight(player, swivel, segments)


func _check_clip(player: AnimationPlayer) -> void:
	if player == null or not player.has_animation_library(""):
		_check(false, "P2: the windsock's own clip (no SockAnimation with a library)")
		return
	var library := player.get_animation_library("")
	var clip := library.get_animation("fly") if library.has_animation("fly") else null
	if clip == null:
		_check(false, "P2: the windsock's own clip (no \"fly\" in %s)" % library.resource_path)
		return
	var wanted: Array[String] = [SWIVEL + ":rotation"]
	for path in _segment_paths().slice(1):
		wanted.append(path + ":rotation")
	wanted.sort()
	var paths: Array[String] = []
	var seam := 0.0
	for track in range(clip.get_track_count()):
		paths.append(str(clip.track_get_path(track)))
		seam = maxf(seam, _seam(clip, track))
	paths.sort()
	var writers := _scripts_naming(["WindsockSock", "WindsockSwivel"])
	_check(player.is_playing() and player.current_animation == "fly"
		and library.resource_path == WINDSOCK_CLIPS and clip.loop_mode == Animation.LOOP_LINEAR
		and paths == wanted and seam <= 1.5 and writers.is_empty(), ("P2: the windsock plays "
		+ "\"%s\" from %s, looping (%s), tracks %s, the wrap from its last key to its first %.2f "
		+ "times its largest step; game scripts naming its parts %s") % [
		player.current_animation, library.resource_path, clip.loop_mode == Animation.LOOP_LINEAR,
		paths, seam, writers])


## How far a looping track jumps from its last key back to its first, as a multiple of the largest
## step between two keys inside it: about 1 when the loop closes on itself.
func _seam(clip: Animation, track: int) -> float:
	var count := clip.track_get_key_count(track)
	if count < 3:
		return INF
	var largest := 0.0
	for key in range(count - 1):
		var a: Vector3 = clip.track_get_key_value(track, key)
		var b: Vector3 = clip.track_get_key_value(track, key + 1)
		largest = maxf(largest, a.distance_to(b))
	var last: Vector3 = clip.track_get_key_value(track, count - 1)
	var first: Vector3 = clip.track_get_key_value(track, 0)
	return last.distance_to(first) / maxf(largest, 0.000001)


func _check_flight(player: AnimationPlayer, swivel: Node3D,
		segments: Array[MeshInstance3D]) -> void:
	if player == null or not player.has_animation("fly"):
		_check(false, "P3: the windsock flies in the storm (no clip to play)")
		return
	var clip := player.get_animation("fly")
	var swing := Vector2(INF, -INF)
	var first_turn := Vector2(INF, -INF)
	var tail_turn := Vector2(INF, -INF)
	var lowest := INF
	var tail := segments[SEGMENTS - 1]
	var tail_end := Vector3(tail.get_aabb().end.x, 0.0, 0.0)
	var time := 0.0
	while time < clip.length:
		player.seek(time, true)
		swing = Vector2(minf(swing.x, swivel.rotation.y), maxf(swing.y, swivel.rotation.y))
		first_turn = Vector2(minf(first_turn.x, segments[1].rotation.y),
			maxf(first_turn.y, segments[1].rotation.y))
		tail_turn = Vector2(minf(tail_turn.x, tail.rotation.y), maxf(tail_turn.y,
			tail.rotation.y))
		lowest = minf(lowest, (tail.global_transform * tail_end).y
			- segments[0].global_position.y)
		time += 0.05
	var half_swing := rad_to_deg(swing.y - swing.x) / 2.0
	_check(half_swing >= 3.0 and half_swing <= 10.0 and tail_turn.y - tail_turn.x
		> first_turn.y - first_turn.x and lowest >= -0.6, ("P3: the frame swings %.1f degrees "
		+ "either side; the tail turns through %.1f degrees, the first free segment %.1f; the tail "
		+ "at most %.2f m below the throat") % [half_swing, rad_to_deg(tail_turn.y - tail_turn.x),
		rad_to_deg(first_turn.y - first_turn.x), -lowest])


func _check_buoy(flats: Node3D) -> void:
	var listed: Variant = flats.get("_beacons") if flats != null else null
	var beacons: Array = listed if listed is Array else []
	var red_z := INF
	var green_z := INF
	for light: OmniLight3D in beacons:
		if light.light_color.r > light.light_color.g:
			red_z = light.position.z
		else:
			green_z = light.position.z
	var holder := flats.get("channel_buoy") as Node3D if flats != null else null
	var model := holder.get_node_or_null("Model") as Node3D if holder != null else null
	var body := model.get_node_or_null("BuoyBody") as Node3D if model != null else null
	var hull := body.get_node_or_null("BuoyHull") as MeshInstance3D if body != null else null
	var lit := body.get_node_or_null("BuoyLensLit") as MeshInstance3D if body != null else null
	if hull == null or lit == null:
		_check(false, "P4: the channel buoy made for the game (model %s, hull %s, lens %s)" % [
			model != null, hull != null, lit != null])
	else:
		var across := hull.get_aabb().size
		var focal := lit.get_aabb().get_center().y
		_check(model.scene_file_path == BUOY_GLB and holder.position.distance_to(BUOY_AT) < 0.01
			and holder.position.x >= QUAY_X + 20.0 and absf(across.x - HULL) <= 0.05
			and absf(across.z - HULL) <= 0.05 and absf(focal - FOCAL) <= 0.1
			and signf(holder.position.z - CHANNEL_Z) == signf(green_z - CHANNEL_Z), ("P4: the "
			+ "channel buoy made for the game (%s) at %s, its hull %.2f x %.2f m, its lens %.2f m "
			+ "up, the green beacon at z %.0f") % [model.scene_file_path, holder.position,
			across.x, across.z, focal, green_z])
	_check(beacons.size() == 2 and red_z < green_z, ("P5: the mouth's beacons as charted: red at "
		+ "z %.0f, green at z %.0f (red on the right of a ship heading -x is the smaller z)") % [
		red_z, green_z])
	var player := model.get_node_or_null("BuoyAnimation") as AnimationPlayer if model != null \
		else null
	_check_ride(player, body)


func _check_ride(player: AnimationPlayer, body: Node3D) -> void:
	if player == null or body == null or not player.has_animation_library(""):
		_check(false, "P6: the buoy's own clip (no BuoyAnimation with a library)")
		return
	var library := player.get_animation_library("")
	var clip := library.get_animation("ride") if library.has_animation("ride") else null
	var lens := body.get_node_or_null("BuoyLensLit") as MeshInstance3D
	if clip == null or lens == null:
		_check(false, "P6: the buoy's own clip (clip %s, lens %s)" % [clip != null, lens != null])
		return
	var seam := 0.0
	for track in range(clip.get_track_count()):
		if clip.track_get_key_count(track) > 4:
			seam = maxf(seam, _seam(clip, track))
	var heave := Vector2(INF, -INF)
	var roll := 0.0
	var lit := 0
	player.seek(0.0, true)
	for step in range(160):
		player.seek((step + 0.5) * 0.05, true)
		heave = Vector2(minf(heave.x, body.position.y), maxf(heave.y, body.position.y))
		roll = maxf(roll, maxf(absf(body.rotation.x), absf(body.rotation.z)))
		if lens.visible:
			lit += 1
	var lights := body.find_children("*", "Light3D", true, false)
	_check(player.is_playing() and player.current_animation == "ride"
		and library.resource_path == BUOY_CLIPS and clip.loop_mode == Animation.LOOP_LINEAR
		and is_equal_approx(clip.length, 8.0) and seam <= 1.5 and heave.y - heave.x >= 0.1
		and heave.y - heave.x <= 0.6 and rad_to_deg(roll) <= 8.0 and lit == 16
		and lights.is_empty(), ("P6: the buoy plays \"%s\" from %s, %.1f s, looping (%s), its "
		+ "wrap %.2f times its largest step; it heaves %.2f m and rolls up to %.1f degrees; its "
		+ "lens lit on %d of 160 samples (16 is 0.4 s in every 4 s); lights in it %d") % [
		player.current_animation, library.resource_path, clip.length,
		clip.loop_mode == Animation.LOOP_LINEAR, seam, heave.y - heave.x, rad_to_deg(roll), lit,
		lights.size()])


func _check_cones(waterfront: Node3D) -> void:
	var found: Variant = waterfront.get("cones") if waterfront != null else null
	var cones: Array = found if found is Array else []
	if cones.size() != 8:
		_check(false, "P7: eight cones round the crane (%d)" % cones.size())
		return
	var space := _app.get_world_3d().direct_space_state
	var made := 0
	var sized := 0
	var standing := 0
	var placed := 0
	var clear := 0
	var loose := 0
	var collared := 0
	var unhindered := 0
	var report: Array[String] = []
	for cone: Node3D in cones:
		if cone.scene_file_path == CONE_GLB:
			made += 1
		var meshes := cone.find_children("*", "MeshInstance3D", true, false)
		var mesh := meshes[0] as MeshInstance3D if not meshes.is_empty() else null
		if mesh != null:
			var box := mesh.get_aabb()
			if absf(box.size.y - CONE_TALL) <= 0.01 and absf(maxf(box.size.x, box.size.z)
					- CONE_BASE) <= 0.01:
				sized += 1
			for index in range(mesh.mesh.get_surface_count()):
				var surface := mesh.mesh.surface_get_material(index)
				if surface != null and surface.resource_name == "ConeCollar":
					collared += 1
		var at := cone.global_position
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 2.0,
			at + Vector3.DOWN * 2.0, 1))
		if not hit.is_empty() and absf((hit.position as Vector3).y - SLAB_TOP) <= 0.03 \
				and absf(at.y - SLAB_TOP) <= 0.001:
			standing += 1
		var flat := Vector2(at.x, at.z)
		var outside := maxf(maxf(CRANE_BASE.position.x - flat.x, flat.x - CRANE_BASE.end.x),
			maxf(CRANE_BASE.position.y - flat.y, flat.y - CRANE_BASE.end.y))
		if outside >= 1.5 and outside <= 4.0:
			placed += 1
		var gap := Vector2(maxf(maxf(BERTH.position.x - flat.x, 0.0), flat.x - BERTH.end.x),
			maxf(maxf(BERTH.position.y - flat.y, 0.0), flat.y - BERTH.end.y)).length()
		if gap >= 18.0:
			clear += 1
		if not cone is CollisionObject3D and cone.find_children("*", "CollisionObject3D", true,
				false).is_empty():
			loose += 1
		var cover := flat.distance_to(Vector2(Ambush.COVER_AT.x, Ambush.COVER_AT.z))
		var walks := INF
		for post: Array in Ambush.POSTS:
			walks = minf(walks, _to_path(flat, post[1]))
		var swings := minf(_to_path(flat, Ambush.ROUTE_A), _to_path(flat, Ambush.ROUTE_B))
		if cover >= 2.5 and walks >= 1.5 and swings >= 2.5:
			unhindered += 1
		report.append("(%.1f, %.1f) %.1f m out, %.1f m from cover, %.1f from a walk, %.1f from a "
			% [flat.x, flat.y, outside, cover, walks, swings] + "swing")
	_check(made == 8 and sized == 8 and standing == 8 and placed == 8 and clear == 8
		and loose == 8 and collared == 8 and unhindered == 8, ("P7: cones made for the game %d "
		+ "of 8, sized %d, standing on the slab %d, 1.5-4 m outside the crane's base %d, 18 m or "
		+ "more from the berth %d, with no collider %d, collared %d, out of Mission 3's way %d: "
		+ "%s") % [made, sized, standing, placed, clear, loose, collared, unhindered, report])


## The least distance on the ground from `at` to the path through `points`.
func _to_path(at: Vector2, points: Array) -> float:
	var least := INF
	for index in range(points.size() - 1):
		var a := Vector2((points[index] as Vector3).x, (points[index] as Vector3).z)
		var b := Vector2((points[index + 1] as Vector3).x, (points[index + 1] as Vector3).z)
		var along := clampf((at - a).dot(b - a) / maxf((b - a).length_squared(), 0.000001), 0.0,
			1.0)
		least = minf(least, at.distance_to(a.lerp(b, along)))
	return least


func _check_siting(field: Node3D) -> void:
	var holder := field.get("windsock") as Node3D if field != null else null
	if holder == null:
		_check(false, "P8: the windsock sited as the FAA would (no windsock)")
		return
	var at := Vector2(holder.position.x, holder.position.z)
	var from: Vector3 = field.get("runway_from")
	var to: Vector3 = field.get("runway_to")
	var start := Vector2(from.x, from.z)
	var along := (at - start).dot((Vector2(to.x, to.z) - start).normalized())
	var off := _to_path(at, [from, to])
	var constants := (field.get_script() as Script).get_script_constant_map()
	var area: Rect2 = constants["AREA"]
	var hangar: Vector3 = field.get("hangar_at")
	var size: Vector3 = field.get("hangar_size")
	var plane: Transform3D = constants["PLANE_AT"]
	var nearest := minf(_to_rect(at, field.get("apron")), _to_rect(at, Rect2(hangar.x - size.x
		/ 2.0, hangar.z - size.z / 2.0, size.x, size.z)))
	nearest = minf(nearest, _to_path(at, field.get("taxiway")))
	for mark: Vector3 in [plane.origin, LastRun.ADRIAN_SUV_FROM.origin, LastRun.AT_THE_WHEEL.origin]:
		nearest = minf(nearest, at.distance_to(Vector2(mark.x, mark.z)))
	_check(off - SOCK_REACH >= ROFA_WIDTH / 2.0 and along >= 0.0 and along <= from.distance_to(to)
		and area.grow(-5.0).has_point(at) and nearest >= CLEAR, ("P8: the windsock outside the "
		+ "runway's object-free area (%.1f m from the centreline, its sock reaching %.1f m; the "
		+ "area's edge %.1f m), alongside the runway (%.0f m of %.0f), inside the fence (%s), "
		+ "%.1f m from the nearest of the apron, taxiway, hangar, PC-12 and Mission 4's marks") % [
		off, off - SOCK_REACH, ROFA_WIDTH / 2.0, along, from.distance_to(to),
		area.grow(-5.0).has_point(at), nearest])


## How far `at` is from `rect` (0 inside it).
func _to_rect(at: Vector2, rect: Rect2) -> float:
	var dx := maxf(maxf(rect.position.x - at.x, at.x - rect.end.x), 0.0)
	var dz := maxf(maxf(rect.position.y - at.y, at.y - rect.end.y), 0.0)
	return Vector2(dx, dz).length()


## Game scripts (outside tests) whose source contains any of `needles`.
func _scripts_naming(needles: Array) -> Array[String]:
	var hits: Array[String] = []
	var folders: Array[String] = ["res://"]
	while not folders.is_empty():
		var folder: String = folders.pop_back()
		var dir := DirAccess.open(folder)
		if dir == null:
			continue
		for sub in dir.get_directories():
			if not sub.begins_with(".") and sub != "tests" and sub != "addons":
				folders.append(folder.path_join(sub))
		for file in dir.get_files():
			if file.ends_with(".gd"):
				var text := FileAccess.get_file_as_string(folder.path_join(file))
				for needle in needles:
					if text.contains(needle):
						hits.append(folder.path_join(file))
						break
	return hits


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("MADE PROPS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
