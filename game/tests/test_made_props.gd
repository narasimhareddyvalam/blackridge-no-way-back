extends SceneTree
## The props and clips made for the game (docs/superpowers/specs/2026-12-18-made-props-design.md;
## the author, 2026-12-18: "lets do ourselves few things and add them"): each model built in
## Blender by tools/art/build_harbour_props.py, each clip written by tools/art/make_harbour_clips.py.
## P1 the airfield's windsock is the model made for it, where the old one stood: an FAA L-807 size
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

const WINDSOCK_GLB := "res://features/environments/harbour_flats/art/windsock/windsock.glb"
const WINDSOCK_CLIPS := "res://animations/windsock_fly.tres"
const WINDSOCK_AT := Vector3(1060.0, -0.1, -274.0)
const SOCK_LENGTH := 3.66
const THROAT := 0.91
const RIGID := SOCK_LENGTH * 3.0 / 8.0
const SWIVEL := "WindsockSwivel"
const SEGMENTS := 5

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
