extends SceneTree
## Rework Plan G, task 2 (C80, the author's "Playable drive"; GAME_STORY: "a warm, sunlit road with
## Maya and Lily beside him"): the drive Lily was promised, in the epilogue, the keys pressed as a
## player presses them:
## D1 after "They leave laughing" (27 s) the epilogue holds its clock and the drive begins: its
##    camera current, the van on the street facing along it, Ethan, Maya and Lily in it (each one's
##    head inside the van's cab, none above its roof), the music playing.
## D2 W takes the van along the road (10 m or more in 3 s: a van gathers about 2.6 m/s²), A turns
##    it left, and steered into the side it stays within the road's edge, still going on along the
##    road (it never turns back).
## D3 B shows the view from the driver's seat, Ethan hidden from it; B again, the one behind.
## D4 at the road's end it fades and the epilogue goes on at the empty driveway (35 s), the house's
##    van gone; then the watcher's four messages, black, and the title, in that order (C04).

const Epilogue = preload("res://features/missions/last_run/epilogue.gd")
const DRIVE_AT := 27.0
const BACK_AT := 35.0
const ROOF := 2.45
const EDGE := 5.6

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	var epilogue := Epilogue.new()
	root.add_child(epilogue)
	epilogue.call("play", Vector2i(640, 360))
	var frames := 0
	while float(epilogue.get("_clock")) < DRIVE_AT + 0.5 and frames < 3000:
		await process_frame
		frames += 1
	for frame in range(30):
		await process_frame
	var clock := float(epilogue.get("_clock"))
	var drive: Node3D = epilogue.get("road_drive")
	var driving := drive != null and bool(drive.get("driving"))
	var heads := "no drive"
	var inside := false
	var on_street := false
	var current := false
	var music := false
	if driving:
		var van := drive.get("van") as Node3D
		on_street = absf(van.global_position.z - float(drive.get("road_z"))) < 3.75 \
			and (-van.global_basis.z).dot(Vector3.RIGHT) > 0.95
		current = (epilogue.get("_viewport") as SubViewport).get_camera_3d() != null \
			and (drive.get("_chase") as Camera3D).current
		music = (epilogue.get("_music") as AudioStreamPlayer).playing
		var notes: Array[String] = []
		inside = true
		for skeleton: Skeleton3D in van.find_children("*", "Skeleton3D", true, false):
			var bone := skeleton.find_bone("mixamorig_Head")
			if bone < 0:
				bone = skeleton.find_bone("Bip01 Head")
			var head := (skeleton.global_transform * skeleton.get_bone_global_pose(bone)).origin
			var local := van.global_transform.affine_inverse() * head
			notes.append("%.2f up, %.2f across" % [local.y, local.x])
			inside = inside and local.y > 0.9 and local.y < ROOF and absf(local.x) < 1.0
		inside = inside and notes.size() == 3
		heads = ", ".join(notes)
	_check(driving and clock < DRIVE_AT + 1.0 and on_street and current and inside and music,
		("D1: at %.1f s the drive (%s): the van on the street facing along it %s, its camera "
		+ "current %s, three heads in the cab (%s), the music %s") % [clock, driving, on_street,
		current, heads, music])
	if not driving:
		_finish()
		return
	var van := drive.get("van") as Node3D
	var from := van.global_position
	Input.action_press("accelerate")
	await _seconds(3.0)
	var gone := van.global_position.distance_to(from)
	var yaw := van.rotation.y
	Input.action_press("steer_left")
	await _seconds(1.0)
	Input.action_release("steer_left")
	var turned := van.rotation.y - yaw
	Input.action_press("steer_right")
	var widest := 0.0
	for frame in range(240):
		await process_frame
		widest = maxf(widest, absf(van.global_position.z - float(drive.get("road_z"))))
	Input.action_release("steer_right")
	var heading := (-van.global_basis.z).dot(Vector3.RIGHT)
	_check(gone >= 10.0 and turned > 0.02 and widest <= EDGE + 0.01 and heading > 0.7, ("D2: W "
		+ "took the van %.1f m in 3 s, A turned it %.2f rad left, steered into the side it went "
		+ "%.2f m from the road's middle (edge %.1f), still heading along it (%.2f)") % [gone,
		turned, widest, EDGE, heading])
	await _press("switch_view")
	var cockpit := bool(drive.call("in_cockpit"))
	var hidden := not (drive.get("_ethan") as Node3D).visible
	await _press("switch_view")
	var back := not bool(drive.call("in_cockpit")) and (drive.get("_ethan") as Node3D).visible
	_check(cockpit and hidden and back, ("D3: B to the driver's seat %s, Ethan hidden from it %s; "
		+ "B again behind %s") % [cockpit, hidden, back])
	frames = 0
	while is_instance_valid(drive) and not bool(drive.get("done")) and frames < 6000:
		await process_frame
		frames += 1
	Input.action_release("accelerate")
	var ended := not is_instance_valid(drive) or bool(drive.get("done"))
	for frame in range(10):
		await process_frame
	var resumed := float(epilogue.get("_clock"))
	var house_van := (epilogue.get("_van") as Node3D).visible
	var order: Array[String] = []
	frames = 0
	while bool(epilogue.get("playing")) and frames < 6000:
		await process_frame
		frames += 1
		if bool(epilogue.call("is_black")) and not order.has("black"):
			order.append("black")
		if bool(epilogue.call("title_shown")) and not order.has("title"):
			order.append("title")
	var texts: Array = epilogue.call("texts_now")
	var messages := texts.filter(func(text: String) -> bool:
		return ["Found them.", "All three?", "Yes.", "Don't approach them. Not yet."].has(text))
	_check(ended and resumed >= BACK_AT and resumed < BACK_AT + 1.0 and not house_van
		and messages.size() == 4 and order == ["black", "title"], ("D4: the drive ended %s, the "
		+ "epilogue went on at %.1f s, the house's van shown %s; the messages %s, then %s")
		% [ended, resumed, house_van, messages, order])
	_finish()


func _seconds(length: float) -> void:
	var frames := int(length * 60.0)
	for frame in range(frames):
		await process_frame


func _press(action: String) -> void:
	Input.action_press(action)
	await process_frame
	Input.action_release(action)
	await process_frame


func _timeout() -> void:
	_check(false, "The drive's checks finish within 400 s")
	_finish()


func _finish() -> void:
	for action in ["accelerate", "steer_left", "steer_right"]:
		Input.action_release(action)
	print("EPILOGUE DRIVE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
