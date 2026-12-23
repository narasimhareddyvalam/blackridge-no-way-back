extends SceneTree
## The author, 2026-12-20, of Mission 1's end in bay 2 after the hit (test_bay_two_end's
## "frozen"): "make sure ethan face looks terrfied and like hes getting anxeity attack"; and of the
## black after
## it: "after that scene there is just black screen for 1-2 seconds. add some other shot in that
## gap." His model has no face that moves (Mixamo's Ch33: no blend shapes, no face bones), so the
## panic is in his body, in a closer shot under a harder light:
## P1 the clip Panic (game/animations/ethan_panic.tres, written by tools/art/make_panic_clip.py) on
##    his rig: every track resolves to a bone, 30 fps, looping; it starts from his seated pose
##    (Shock's first frame, every one of its tracks); fast, shallow breaths 0.8 to 1.2 s apart, six
##    or more, his shoulders lifting 4 degrees or more and his chest 1.5 or more; his head dipping
##    toward the wheel and shaking; both hands trembling.
## P2 in bay 2 after the hit (played as test_bay_two_end plays it), "frozen" plays it on him: his
##    own player on panic/Panic and running, he seated at the wheel, his wrists held at the rim;
##    the app asks driver.gd, the one game script that names the clip.
## P3 the shot is close and clear on his face: its camera within 1.5 m of his head, his head in
##    front of it and in the middle of the frame; the shot's own key light on his face, harder than
##    the dash's glow it had (1.4), within 1 m of his head; no shot light casting shadows, and all
##    of them gone once the crossing plays.
## P4 after "frozen" a shot of the depot yard ("yard"), the van seen from above and nothing solid
##    between, the man on the road not in it and no words on screen; then the crossing ("far"):
##    from "frozen" to the crossing's first shot the screen is never black for more than 0.5 s.
## (The world's light budget is test_place_machines' K4.)

const LANE := 1.0
const RUN_IN := 30
const KMH := 40.0
const LaneKeeper = preload("res://tests/lane_keeper.gd")
const Mission = preload("res://features/missions/night_freight/first_drive.gd")
const Readback = preload("res://tests/animation_readback.gd")
const RIG := "res://features/characters/ethan/ethan.glb"
const LIBRARY := "res://animations/ethan_panic.tres"
const SEATED := "res://animations/ethan_shock.tres"
const CLIP := "panic/Panic"
const FPS := 30.0
const BREATH_GAP := Vector2(0.8, 1.2)
const BREATHS := 6
const SHOULDER_RANGE := 4.0
const CHEST_RANGE := 1.5
const DIP := 12.0
const SHAKE := 5.0
const NEAR := 1.5
const MIDDLE := Vector2(0.25, 0.75)
const KEY_ENERGY := 2.1
const KEY_NEAR := 1.0
const BLACK_MOST := 0.5
const APP := "res://app/first_drive.gd"
const DRIVER := "res://features/characters/driver/driver.gd"

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _route: Node
var _road: RefCounted
var _hud: CanvasLayer
var _cutscene: Node
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(300.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-bay-two-panic-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _clip_checks()
	await _open()
	await _hit()
	await _to_bay_two()
	await _ending_checks()
	_finish()


func _clip_checks() -> void:
	if not ResourceLoader.exists(LIBRARY):
		_check(false, "P1: the clip library %s exists" % LIBRARY)
		return
	var model := (load(RIG) as PackedScene).instantiate() as Node3D
	root.add_child(model)
	var player := model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var skeleton := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	player.add_animation_library("panic", load(LIBRARY))
	player.add_animation_library("shock", load(SEATED))
	var problems := Readback.track_problems(player)
	if not player.has_animation(CLIP):
		_check(false, "P1: the clip %s exists in %s" % [CLIP, LIBRARY])
		model.free()
		return
	var clip := player.get_animation(CLIP)
	var seated := player.get_animation("shock/Shock")
	var frames := int(roundf(clip.length * FPS))
	var start := _seated_start(clip, seated)
	var shoulder := _angles(clip, "mixamorig_LeftShoulder", frames)
	var chest := _angles(clip, "mixamorig_Spine2", frames)
	var gaps := _breath_gaps(shoulder)
	var even := gaps.size() >= BREATHS - 1
	for gap in gaps:
		even = even and gap >= BREATH_GAP.x and gap <= BREATH_GAP.y
	var trembles: Array[String] = []
	for side in ["Left", "Right"]:
		trembles.append(_tremble(clip, "mixamorig_%sHand" % side))
	var looks: Array[float] = []
	var turns: Array[float] = []
	var ahead := Vector3.ZERO
	for frame in [0, 85, 99, 106]:
		player.play(CLIP)
		player.seek(frame / FPS, true)
		player.pause()
		await process_frame
		var head := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(
			"mixamorig_Head"))
		var facing := head.basis.z.normalized()
		looks.append(rad_to_deg(-asin(facing.y)))
		var level := Vector3(facing.x, 0.0, facing.z).normalized()
		if frame == 0:
			ahead = level
		turns.append(rad_to_deg(ahead.signed_angle_to(level, Vector3.UP)))
	model.free()
	_check(problems.is_empty() and absf(clip.step - 1.0 / FPS) < 0.0001
		and clip.loop_mode == Animation.LOOP_LINEAR and start.is_empty(), ("P1: Panic on his rig: "
		+ "tracks resolve %s, step %.5f, loop mode %d, %d frames; from his seated pose (Shock's "
		+ "first frame, every track) %s") % [problems.slice(0, 2), clip.step, clip.loop_mode,
		frames, "yes" if start.is_empty() else start])
	_check(even and _most(shoulder) >= SHOULDER_RANGE and _most(chest) >= CHEST_RANGE, ("P1: "
		+ "fast, shallow breaths, %d gaps between them %s s (each %.1f to %.1f, %d or more "
		+ "breaths); his shoulders lift %.1f degrees (%.1f or more), his chest %.1f (%.1f or "
		+ "more)") % [gaps.size(), gaps.map(func(gap: float) -> String: return "%.2f" % gap),
		BREATH_GAP.x, BREATH_GAP.y, BREATHS, _most(shoulder), SHOULDER_RANGE, _most(chest),
		CHEST_RANGE])
	_check(looks[1] >= looks[0] + DIP and absf(turns[2]) >= SHAKE and absf(turns[3]) >= SHAKE
		and signf(turns[2]) != signf(turns[3]) and trembles.all(func(found: String) -> bool:
		return found.begins_with("yes")), ("P1: his head dips %.0f degrees toward the wheel "
		+ "(%.0f or more) and shakes, %.0f then %.0f degrees (%.0f or more each way); his hands "
		+ "tremble: %s") % [looks[1] - looks[0], DIP, turns[2], turns[3], SHAKE, trembles])


## The tracks of `clip` whose first frame differs from `seated`'s (or that `clip` lacks).
func _seated_start(clip: Animation, seated: Animation) -> Array[String]:
	var off: Array[String] = []
	for t in seated.get_track_count():
		var kind := seated.track_get_type(t)
		var found := clip.find_track(seated.track_get_path(t), kind)
		var bone := String(seated.track_get_path(t).get_concatenated_subnames())
		if found == -1:
			off.append("%s missing" % bone)
			continue
		match kind:
			Animation.TYPE_ROTATION_3D:
				var angle := rad_to_deg(seated.rotation_track_interpolate(t, 0.0).angle_to(
					clip.rotation_track_interpolate(found, 0.0)))
				if angle > 0.1:
					off.append("%s %.2f deg" % [bone, angle])
			Animation.TYPE_POSITION_3D:
				if seated.position_track_interpolate(t, 0.0).distance_to(
						clip.position_track_interpolate(found, 0.0)) > 0.01:
					off.append("%s moved" % bone)
	return off


## The bone's turn from the clip's first frame, in degrees, at each of its frames.
func _angles(clip: Animation, bone: String, frames: int) -> Array[float]:
	var angles: Array[float] = []
	var track := clip.find_track(NodePath("Armature/Skeleton3D:" + bone),
		Animation.TYPE_ROTATION_3D)
	if track == -1:
		return angles
	var first := clip.rotation_track_interpolate(track, 0.0)
	for frame in range(frames + 1):
		angles.append(rad_to_deg(first.angle_to(clip.rotation_track_interpolate(track,
			frame / FPS))))
	return angles


func _most(angles: Array[float]) -> float:
	return angles.max() if not angles.is_empty() else 0.0


## The seconds between the breaths in the shoulder's lift: its peaks, over a mean of four frames
## (a tremble's period), each rising 1.5 degrees or more above the low before it.
func _breath_gaps(lift: Array[float]) -> Array[float]:
	var smooth: Array[float] = []
	for frame in range(lift.size() - 3):
		smooth.append((lift[frame] + lift[frame + 1] + lift[frame + 2] + lift[frame + 3]) / 4.0)
	var peaks: Array[int] = []
	var low := INF
	for frame in range(1, smooth.size() - 1):
		low = minf(low, smooth[frame])
		if smooth[frame] > smooth[frame - 1] and smooth[frame] >= smooth[frame + 1] \
				and smooth[frame] - low >= 1.5:
			peaks.append(frame)
			low = INF
	var gaps: Array[float] = []
	for index in range(1, peaks.size()):
		gaps.append((peaks[index] - peaks[index - 1]) / FPS)
	return gaps


## Whether the hand trembles in frames 30 to 90: it turns 1 degree or more a frame on average, its
## turn reversing 10 times or more.
func _tremble(clip: Animation, bone: String) -> String:
	var track := clip.find_track(NodePath("Armature/Skeleton3D:" + bone),
		Animation.TYPE_ROTATION_3D)
	if track == -1:
		return "no track"
	var moved := 0.0
	var reversals := 0
	var last := Vector3.ZERO
	for frame in range(30, 90):
		var here := clip.rotation_track_interpolate(track, frame / FPS)
		var next := clip.rotation_track_interpolate(track, (frame + 1) / FPS)
		var step := here.inverse() * next
		var turn := step.get_axis() * step.get_angle() if step.get_angle() > 0.00001 \
			else Vector3.ZERO
		moved += rad_to_deg(step.get_angle())
		if last.dot(turn) < 0.0:
			reversals += 1
		last = turn
	var mean := moved / 60.0
	return "%s (%.1f deg a frame, %d reversals)" % ["yes" if mean >= 1.0 and reversals >= 10
		else "no", mean, reversals]


## From the bay 2 stop to the crossing's first shot shown, frame by frame.
func _ending_checks() -> void:
	var skeleton := _driver.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var player := _driver.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var head_bone := skeleton.find_bone("mixamorig_Head")
	var targets: Array = _driver.get("_hold_targets")
	var wrists: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	skeleton.skeleton_updated.connect(func() -> void:
		for side in range(2):
			wrists[side] = (skeleton.global_transform * skeleton.get_bone_global_pose(
				skeleton.find_bone("mixamorig_%sHand" % ["Left", "Right"][side]))).origin)
	var camera := _cutscene.get("camera") as Camera3D
	var shots: Array[String] = []
	var panicking := 0
	var frozen_frames := 0
	var clip_from := -1.0
	var clip_to := -1.0
	var seated := true
	var worst_grip := 0.0
	var farthest := 0.0
	var behind := false
	var outside := ""
	var keyed := false
	var shadowed := false
	var shot_lights: Array = []
	var yard_frames := 0
	var yard_seen := true
	var yard_clear := true
	var body_seen := false
	var words := false
	var run := 0
	var longest := 0
	var counting := false
	var shown := false
	var time := 0.0
	while time < 60.0 and not shown:
		var playing := bool(_cutscene.get("playing"))
		var name := _shot_name() if playing else ""
		if playing and (shots.is_empty() or shots[-1] != name):
			shots.append(name)
		var shot_time := float(_cutscene.get("_t"))
		if name == "frozen":
			counting = true
			if shot_time > 0.6:
				frozen_frames += 1
				if player.current_animation == CLIP and player.is_playing():
					panicking += 1
					clip_from = player.current_animation_position if clip_from < 0.0 \
						else clip_from
					clip_to = player.current_animation_position
				seated = seated and _driver.is_visible_in_tree() and bool(_driver.get("riding"))
				for side in range(2):
					worst_grip = maxf(worst_grip, wrists[side].distance_to(
						(targets[side] as Node3D).global_position))
			var head := skeleton.global_transform * skeleton.get_bone_global_pose(head_bone)
			farthest = maxf(farthest, camera.global_position.distance_to(head.origin))
			behind = behind or camera.is_position_behind(head.origin)
			var at := camera.unproject_position(head.origin) / camera.get_viewport() \
				.get_visible_rect().size
			if at.x < MIDDLE.x or at.x > MIDDLE.y or at.y < MIDDLE.x or at.y > MIDDLE.y:
				outside = "(%.2f, %.2f) at %.2f s" % [at.x, at.y, shot_time]
			for lamp: Node3D in _cutscene.get("_lights"):
				var light := lamp as OmniLight3D
				if not shot_lights.has(light):
					shot_lights.append(light)
				shadowed = shadowed or light.shadow_enabled
				keyed = keyed or (light.light_energy >= KEY_ENERGY
					and light.global_position.distance_to(head.origin) <= KEY_NEAR)
		if name == "yard":
			yard_frames += 1
			var roof := _van.to_global(Vector3(0.0, 2.6, 0.0))
			var on := camera.unproject_position(roof) / camera.get_viewport() \
				.get_visible_rect().size
			yard_seen = yard_seen and not camera.is_position_behind(roof) and on.x > 0.05 \
				and on.x < 0.95 and on.y > 0.2 and on.y < 0.8
			var query := PhysicsRayQueryParameters3D.create(camera.global_position, roof)
			var hit := _van.get_world_3d().direct_space_state.intersect_ray(query)
			yard_clear = yard_clear and (hit.is_empty() or hit.collider == _van
				or _van.is_ancestor_of(hit.collider as Node))
			var lying := _route.get("pedestrian") as Node3D
			if is_instance_valid(lying) and lying.is_visible_in_tree():
				var hips := lying.global_position
				body_seen = body_seen or (camera.is_position_in_frustum(hips)
					and camera.global_position.distance_to(hips) < 150.0)
			words = words or not (_cutscene.call("all_texts") as Array).is_empty()
		if counting:
			if _shade() >= 0.99:
				run += 1
				longest = maxi(longest, run)
			else:
				run = 0
		if name == "far" and _shade() < 0.5:
			shown = true
		await physics_frame
		time += 1.0 / 60.0
	var freed := true
	for light: Variant in shot_lights:
		freed = freed and not is_instance_valid(light)
	var source := FileAccess.get_file_as_string(APP)
	var naming := _files_naming(CLIP)
	_check(frozen_frames > 0 and panicking == frozen_frames and clip_to > clip_from and seated
		and worst_grip < 0.03 and source.contains("driver.call(\"panic\")") and naming == [DRIVER],
		("P2: in \"frozen\" his own player on %s in %d of %d frames, running (%.2f to %.2f s), "
		+ "seated (%s), his wrists within %.3f m of the rim (under 0.03); the app asks driver.gd "
		+ "(%s); the game scripts naming the clip %s") % [CLIP, panicking, frozen_frames,
		clip_from, clip_to, seated, worst_grip, source.contains("driver.call(\"panic\")"),
		naming])
	_check(frozen_frames > 0 and farthest <= NEAR and not behind and outside.is_empty() and keyed
		and not shadowed and freed, ("P3: the shot's camera at most %.2f m from his head (%.1f), "
		+ "his head in front of it (%s) and in the middle of the frame (%s); a key of %.1f or more "
		+ "within %.1f m of his head (%s), none casting shadows (%s), gone at the crossing "
		+ "(%s)") % [farthest, NEAR, not behind, "yes" if outside.is_empty() else outside,
		KEY_ENERGY, KEY_NEAR, keyed, not shadowed, freed])
	var order := shots.find("frozen") >= 0 and shots.find("yard") > shots.find("frozen") \
		and shots.find("far") > shots.find("yard")
	_check(order and yard_frames > 0 and yard_seen and yard_clear and not body_seen and not words
		and shown and longest / 60.0 <= BLACK_MOST, ("P4: the shots %s; in \"yard\" the van seen "
		+ "(%s), nothing solid between (%s), the man on the road not in it (%s), no words (%s); "
		+ "the crossing shown (%s), the longest black from \"frozen\" %.2f s (%.1f at most)") % [
		shots, yard_frames > 0 and yard_seen, yard_clear, not body_seen, not words, shown,
		longest / 60.0, BLACK_MOST])


## How black the screen is: the HUD's fade, or the cutscene's dip or black card while it plays.
func _shade() -> float:
	var shade := (_hud.get("_fade") as CanvasItem).modulate.a
	if bool(_cutscene.get("playing")):
		var film := _cutscene.get("film") as Node
		shade = maxf(shade, float(film.call("dip")))
		if (film.get("_black") as CanvasItem).visible:
			shade = 1.0
	return shade


## Game scripts (outside tests and tools) whose source contains `needle`.
func _files_naming(needle: String) -> Array[String]:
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
			if file.ends_with(".gd") and FileAccess.get_file_as_string(folder.path_join(file)) \
					.contains(needle):
				hits.append(folder.path_join(file))
	hits.sort()
	return hits


func _open() -> void:
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_route = _app.get_node("DrivingTrial")
	_road = _app.get_node("IndustrialLoop").get("road")
	await process_frame
	_app.call("_resume")
	await physics_frame
	_driver = _app.get("driver")
	_hud = _app.get("hud")
	_cutscene = _app.get("cutscene")
	_app.call("_enter_van")
	await _frames(5)


func _hit() -> void:
	_route.set("stage", Mission.ENCOUNTER_STAGE)
	_route.call("_spawn_pedestrian")
	var pedestrian: Node3D = _route.get("pedestrian")
	var crossing: Node3D = _route.get("crossing")
	var start := int(crossing.get("index")) - RUN_IN
	var points: PackedVector3Array = _road.points
	var basis := Basis(Vector3.UP, _road.call("heading_at", start))
	_van.call("recover", Transform3D(basis, points[start] + basis.x * LANE + Vector3.UP * 0.1))
	var keeper := LaneKeeper.new(_road, start)
	var waited := 0.0
	while not bool(pedestrian.get("hit")) and waited < 12.0:
		_van.set("speed", KMH / 3.6)
		keeper.steer(_van, LANE)
		await physics_frame
		waited += 1.0 / 60.0
	keeper.release()
	await _until(func() -> bool: return bool(_route.get("fleeing")), 30.0)


## The descent's checkpoint, then bay 2, stopped there (as test_bay_two_end places it).
func _to_bay_two() -> void:
	var targets: Array = Mission.TARGETS
	var headings: Array = Mission.HEADINGS
	if int(_route.get("stage")) < 4:
		_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[3])),
			(targets[3] as Vector3) + Vector3.UP * 0.1))
		await _until(func() -> bool: return int(_route.get("stage")) == 4, 5.0)
	_van.call("recover", Transform3D(Basis(Vector3.UP, float(headings[4])),
		(targets[4] as Vector3) + Vector3.UP * 0.1))
	Input.action_press("handbrake")
	await _until(func() -> bool: return bool(_route.get("complete")), 10.0)
	Input.action_release("handbrake")


func _shot_name() -> String:
	var shots: Array = _cutscene.get("_shots")
	var index := int(_cutscene.get("shot"))
	return String((shots[index] as Dictionary).get("name", "")) if index >= 0 \
		and index < shots.size() else ""


func _until(done: Callable, limit: float) -> void:
	var time := 0.0
	while not bool(done.call()) and time < limit:
		await physics_frame
		time += 1.0 / 60.0


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The bay 2 panic checks finish within 300 s")
	_finish()


func _finish() -> void:
	Input.action_release("handbrake")
	print("BAY TWO PANIC RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
