extends SceneTree
## Rework Plan G, the drive's life (C81, the author: "cars should drive by, traffic should be there
## etc all those things ... add props more props, i want realistic things"): the drive Lily was
## promised, the keys pressed as a player presses them.
## L1 the open road has farms beside it: farmhouses with their gravel drives and mailboxes, barns,
##    a silo, wrapped hay bales, fields of crops, road signs and hills along the horizon (each kind
##    named and counted); every one stands on the ground, and none is on the road or its shoulders
##    (signs and mailboxes beside them, within 9 m of the middle).
## L2 the stands of trees keep off the farms and the fields.
## L3 a car coming the other way finds the van in its lane: it stops short of it (STOP_GAP) and
##    waits; the van cannot drive on into it; once the van is back in its own lane, the car goes
##    on its way.
## L4 driving the road from end to end, traffic comes the other way: three or more vehicles pass
##    the van, each in its own lane at a country road's speed (11-25 m/s), its engine heard (a 3D
##    sound in the drive's world, which listens in 3D), and none ever touches the van (the cars
##    that waited in L3 left out: they pass still gathering speed).

const Epilogue = preload("res://features/missions/last_run/epilogue.gd")
const DRIVE_AT := 27.0
const LEAST := {"Farmhouse": 2, "Drive": 2, "Mailbox": 2, "Barn": 2, "Silo": 1, "Bale": 10,
	"Field": 3, "Sign": 3, "Hills": 1}
const BESIDE: Array[String] = ["Sign", "Mailbox"]
const FLAT: Array[String] = ["Field", "Drive", "Hills"]
## Buildings sink their foundations into the ground (up to a metre), but none floats.
const ROOTED: Array[String] = ["Farmhouse", "Barn", "Silo"]
const ROAD_HALF := 5.25
const BESIDE_WITHIN := 9.0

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
	create_timer(500.0, true, false, true).timeout.connect(_timeout)
	var epilogue := Epilogue.new()
	root.add_child(epilogue)
	epilogue.call("play", Vector2i(640, 360))
	var frames := 0
	while float(epilogue.get("_clock")) < DRIVE_AT + 0.5 and frames < 3000:
		await process_frame
		frames += 1
	for frame in range(30):
		await process_frame
	var drive: Node3D = epilogue.get("road_drive")
	var life: Node3D = drive.get("life") if drive != null else null
	if life == null:
		_check(false, "L1: the road has its life (`epilogue_drive.gd`'s `life`): none")
		_finish()
		return
	var road_z := float(drive.get("road_z"))
	_check_props(life, road_z)
	_check_trees(drive, life)
	await _check_yield(drive, life, road_z)
	await _check_traffic(epilogue, drive, life, road_z)
	_finish()


func _kind(node: Node) -> String:
	var name := String(node.name)
	var end := name.length()
	while end > 0 and name[end - 1] >= "0" and name[end - 1] <= "9":
		end -= 1
	return name.substr(0, end)


func _box(node: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for part: VisualInstance3D in node.find_children("*", "VisualInstance3D", true, false):
		if not part.is_visible_in_tree():
			continue
		var each := part.global_transform * part.get_aabb()
		box = each if first else box.merge(each)
		first = false
	if node is VisualInstance3D:
		var own := node.global_transform * (node as VisualInstance3D).get_aabb()
		box = own if first else box.merge(own)
	return box


func _check_props(life: Node3D, road_z: float) -> void:
	var counts := {}
	var floating: Array[String] = []
	var on_road: Array[String] = []
	var far: Array[String] = []
	for prop: Node in life.get_children():
		var kind := _kind(prop)
		if not LEAST.has(kind) or not prop is Node3D:
			continue
		counts[kind] = int(counts.get(kind, 0)) + 1
		var box := _box(prop as Node3D)
		var bottom := box.position.y
		var grounded := bottom >= -1.0 and bottom <= 0.05 if ROOTED.has(kind) \
			else absf(bottom) <= 0.15
		if not FLAT.has(kind) and not grounded:
			floating.append("%s %.2f" % [prop.name, bottom])
		if kind == "Hills":
			continue
		var near := minf(absf(box.position.z - road_z), absf(box.end.z - road_z))
		var across := box.position.z < road_z and box.end.z > road_z
		if across or near < ROAD_HALF - 0.01:
			on_road.append("%s %.2f" % [prop.name, near])
		elif BESIDE.has(kind) and near > BESIDE_WITHIN:
			far.append("%s %.2f" % [prop.name, near])
	var short: Array[String] = []
	for kind: String in LEAST:
		if int(counts.get(kind, 0)) < int(LEAST[kind]):
			short.append("%s %d" % [kind, int(counts.get(kind, 0))])
	_check(short.is_empty() and floating.is_empty() and on_road.is_empty() and far.is_empty(),
		("L1: the road's farms and things, by kind %s; short %s; off the ground %s; on the road "
		+ "%s; signs or mailboxes too far from it %s") % [counts, short, floating, on_road, far])


func _check_trees(drive: Node3D, life: Node3D) -> void:
	var kept: Array = life.call("kept_clear")
	var inside: Array[String] = []
	var trees := 0
	for child: Node in drive.get_children():
		if not child is Node3D or child == life or _box(child as Node3D).size.y < 4.0:
			continue
		var at := (child as Node3D).global_position
		if at.y > 0.5 or child.name.begins_with("Drive"):
			continue
		trees += 1
		for area: Rect2 in kept:
			if area.has_point(Vector2(at.x, at.z)):
				inside.append("%s at (%.0f, %.0f)" % [child.name, at.x, at.z])
	_check(not kept.is_empty() and trees > 20 and inside.is_empty(), ("L2: %d places kept clear, "
		+ "%d tall things along the road, inside one %s") % [kept.size(), trees, inside])


func _check_yield(drive: Node3D, life: Node3D, road_z: float) -> void:
	var van := drive.get("van") as Node3D
	var lane := float(life.get("LANE"))
	var gap := float(life.get("STOP_GAP"))
	var van_half := float(life.get("VAN_HALF"))
	var home := van.position
	van.position = Vector3(van.position.x, van.position.y, road_z - lane)
	var car: Node3D = life.call("send", 0, 70.0)
	await _seconds(9.0)
	var stopped := car != null and is_instance_valid(car) and float(car.get("speed")) < 0.2
	var left := (car.global_position.x - van.global_position.x) if stopped else -1.0
	var length := float(car.get("half_length")) + van_half if stopped else 0.0
	Input.action_press("accelerate")
	await _seconds(2.0)
	Input.action_release("accelerate")
	var held := stopped and car.global_position.x - van.global_position.x >= length - 0.05
	van.position = Vector3(van.position.x, van.position.y, home.z)
	var waited_at := car.global_position.x if stopped else 0.0
	await _seconds(4.0)
	var went := stopped and is_instance_valid(car) and waited_at - car.global_position.x > 10.0
	_check(stopped and left >= length + gap - 0.5 and held and went, ("L3: a car met the van in "
		+ "its lane and stopped %s, %.1f m ahead of it (gap %.1f m between them wanted); the van "
		+ "held short of it under W %s; with the lane clear the car went on %s") % [stopped,
		left, gap, held, went])


func _check_traffic(epilogue: Node, drive: Node3D, life: Node3D, road_z: float) -> void:
	var lane := float(life.get("LANE"))
	var van_half := float(life.get("VAN_HALF"))
	var listens := (epilogue.get("_viewport") as SubViewport).audio_listener_enable_3d
	var van := drive.get("van") as Node3D
	var earlier := {}
	for car: Node3D in life.get("cars"):
		earlier[car.get_instance_id()] = true
	var ahead_of := {}
	var passed: Array[String] = []
	var out_of_lane: Array[String] = []
	var speeds: Array[String] = []
	var silent: Array[String] = []
	var touched: Array[String] = []
	Input.action_press("accelerate")
	var frames := 0
	while is_instance_valid(drive) and not bool(drive.get("done")) and frames < 7000:
		await process_frame
		frames += 1
		if not is_instance_valid(drive) or bool(drive.get("done")):
			break
		for car: Node3D in life.get("cars"):
			var id := car.get_instance_id()
			if earlier.has(id):
				continue
			var x := car.global_position.x - van.global_position.x
			if x > 10.0:
				ahead_of[id] = true
			var speed := float(car.get("speed"))
			if absf(car.global_position.z - (road_z - lane)) > 0.6:
				out_of_lane.append(String(car.name))
			var sideways := absf(car.global_position.z - van.global_position.z)
			var along := absf(x)
			if sideways < float(car.get("half_width")) + 1.0 and along < float(car.get(
					"half_length")) + van_half:
				touched.append(String(car.name))
			if ahead_of.has(id) and x < -8.0 and not passed.has(String(car.name)):
				passed.append(String(car.name))
				if speed < 11.0 or speed > 25.0:
					speeds.append("%s %.1f" % [car.name, speed])
				var sound := car.find_children("*", "AudioStreamPlayer3D", true, false)
				if sound.is_empty() or not (sound[0] as AudioStreamPlayer3D).playing:
					silent.append(String(car.name))
	Input.action_release("accelerate")
	_check(passed.size() >= 3 and out_of_lane.is_empty() and speeds.is_empty()
		and silent.is_empty() and touched.is_empty() and listens, ("L4: %d vehicles passed the "
		+ "van the other way %s; out of their lane %s; at odd speeds %s; unheard %s; touching the "
		+ "van %s; the drive's world listens in 3D %s") % [passed.size(), passed, out_of_lane,
		speeds, silent, touched, listens])


func _seconds(length: float) -> void:
	var frames := int(length * 60.0)
	for frame in range(frames):
		await process_frame


func _timeout() -> void:
	_check(false, "The road's checks finish within 500 s")
	_finish()


func _finish() -> void:
	Input.action_release("accelerate")
	print("ROAD LIFE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
