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
## L5 head on at speed (the final review): the van at 16 m/s in the other lane and a car coming at
##    it never overlap.
## L6 no traffic comes while the van waits on the town street (where the watcher's sedan and the
##    neighbours' cars are parked), and along the whole drive no car ever runs through a parked car.
## L7 the van is kept to the road (EDGE): every pole, sign, mailbox, hydrant and tree beside it
##    stands beyond its reach, and driven at the watcher's sedan it stops short of it.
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
## The van's side its half width beyond its middle, which `epilogue_drive.gd`'s EDGE holds to the
## road; a tree's or pole's trunk taken TRUNK across.
const VAN_SIDE := 1.0
const TRUNK := 0.4
const STANDING: Array[String] = ["Pole", "Hydrant", "Mailbox", "Sign", "Tree"]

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
	while epilogue.get("road_drive") == null and frames < 3000:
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
	await _check_waiting(epilogue, drive, life)
	_check_reach(epilogue, drive, life, road_z)
	await _check_sedan(epilogue, drive, life, road_z)
	await _check_yield(drive, life, road_z)
	await _check_head_on(drive, life, road_z)
	await _check_traffic(epilogue, drive, life, road_z)
	_finish()


## The parked cars beside the street: the watcher's sedan and the neighbours' cars at the kerbs.
func _parked(epilogue: Node, road_z: float) -> Array[Rect2]:
	var cars: Array[Node3D] = [epilogue.get("_sedan") as Node3D]
	var dressing := (epilogue.get("world") as Node).get_node_or_null("Dressing")
	if dressing != null:
		for child: Node in dressing.get_children():
			if _kind(child) == "Car" and absf((child as Node3D).global_position.z - road_z) < 6.0:
				cars.append(child as Node3D)
	var rects: Array[Rect2] = []
	for car in cars:
		var box := _box(car)
		rects.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))
	return rects


func _van_rect(van: Node3D) -> Rect2:
	var half := Vector2(VAN_SIDE, 2.95)
	var corners: Array[Vector2] = []
	for x: float in [-half.x, half.x]:
		for z: float in [-half.y, half.y]:
			var at := van.global_transform * Vector3(x, 0.0, z)
			corners.append(Vector2(at.x, at.z))
	var rect := Rect2(corners[0], Vector2.ZERO)
	for corner in corners:
		rect = rect.expand(corner)
	return rect


func _check_waiting(epilogue: Node, drive: Node3D, life: Node3D) -> void:
	var cars := (life.get("cars") as Array).size()
	await _seconds(15.0)
	var came := (life.get("cars") as Array).size() - cars
	var van := drive.get("van") as Node3D
	_check(came == 0, ("L6: waiting 15 s on the town street (the van at x %.0f), %d cars came the "
		+ "other way") % [van.global_position.x, came])


func _check_reach(epilogue: Node, drive: Node3D, life: Node3D, road_z: float) -> void:
	var reach := float(drive.get("EDGE")) + VAN_SIDE
	var within: Array[String] = []
	var standing: Array[Node3D] = []
	var dressing := (epilogue.get("world") as Node).get_node_or_null("Dressing")
	for owner: Node in [dressing, life]:
		if owner == null:
			continue
		for child: Node in owner.get_children():
			if STANDING.has(_kind(child)):
				standing.append(child as Node3D)
	for child: Node in drive.get_children():
		if child is Node3D and child != life and (child.scene_file_path.ends_with("home_pole.glb")
				or _box(child as Node3D).size.y > 4.0) and not child.name.begins_with("Drive"):
			standing.append(child as Node3D)
	for thing in standing:
		var near: float
		if _kind(thing) in ["Tree", "Pole"] or thing.get_parent() == drive:
			near = absf(thing.global_position.z - road_z) - TRUNK / 2.0
		else:
			var box := _box(thing)
			near = minf(absf(box.position.z - road_z), absf(box.end.z - road_z))
			if box.position.z < road_z and box.end.z > road_z:
				near = 0.0
		if near < reach:
			within.append("%s (%.0f) %.2f" % [thing.name, thing.global_position.x, near])
	_check(standing.size() > 20 and within.is_empty(), ("L7: %d things standing beside the street "
		+ "and the road, each beyond the van's reach (%.1f m from the middle); within it %s")
		% [standing.size(), reach, within])


func _check_sedan(epilogue: Node, drive: Node3D, life: Node3D, road_z: float) -> void:
	var van := drive.get("van") as Node3D
	var sedan := epilogue.get("_sedan") as Node3D
	var home := van.position
	van.position = Vector3(sedan.global_position.x - 14.0, van.position.y,
		sedan.global_position.z)
	drive.set("_steer", 0.0)
	var touched := false
	Input.action_press("accelerate")
	for frame in range(240):
		await process_frame
		var box := _box(sedan)
		if _van_rect(van).intersects(Rect2(box.position.x, box.position.z, box.size.x,
				box.size.z)):
			touched = true
	Input.action_release("accelerate")
	var gap := sedan.global_position.x - van.global_position.x
	drive.set("_speed", 0.0)
	van.position = home
	_check(not touched and gap > 2.5, ("L7: driven at the watcher's sedan the van stopped short "
		+ "of it (touched %s; %.1f m between their middles)") % [touched, gap])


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
	van.position = Vector3(110.0, van.position.y, road_z + lane)
	drive.set("_steer", 0.0)
	drive.set("_speed", 0.0)
	await _seconds(0.5)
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
	var before := van.global_position.x
	Input.action_press("brake")
	await _seconds(2.0)
	Input.action_release("brake")
	var backed := before - van.global_position.x
	var waited_at := car.global_position.x if stopped else 0.0
	var went := false
	var cleared := 99.0
	Input.action_press("accelerate")
	Input.action_press("steer_right")
	for frame in range(900):
		await process_frame
		if van.global_position.z > road_z + 0.4:
			Input.action_release("steer_right")
		if stopped and is_instance_valid(car) and waited_at - car.global_position.x > 10.0:
			went = true
			cleared = frame / 60.0
			break
	Input.action_release("steer_right")
	Input.action_release("accelerate")
	drive.set("_speed", 0.0)
	_check(stopped and left >= length + gap - 0.5 and held and backed >= 2.0 and went, ("L3: a "
		+ "car met the van in its lane and stopped %s, %.1f m ahead of it (gap %.1f m wanted); the "
		+ "van held short of it under W %s; S backed it %.1f m; steered back into its lane the way "
		+ "cleared and the car went on %s (%.1f s)") % [stopped, left, gap, held, backed, went,
		cleared])


func _check_head_on(drive: Node3D, life: Node3D, road_z: float) -> void:
	var van := drive.get("van") as Node3D
	var lane := float(life.get("LANE"))
	for each: Node3D in life.get("cars"):
		each.queue_free()
	(life.get("cars") as Array).clear()
	life.set("_next_in", 1.0e9)
	van.position = Vector3(220.0, van.position.y, road_z - lane)
	van.rotation.y = -PI / 2.0
	drive.set("_yaw", -PI / 2.0)
	drive.set("_steer", 0.0)
	drive.set("_speed", 16.0)
	await process_frame
	await process_frame
	var car: Node3D = life.call("send", 0, 45.0)
	car.set("cruise", 20.0)
	car.set("speed", 20.0)
	var inside := 0.0
	Input.action_press("accelerate")
	for frame in range(420):
		await process_frame
		for each: Node3D in life.get("cars"):
			var along := absf(each.global_position.x - van.global_position.x) \
				- float(each.get("half_length")) - float(life.get("VAN_HALF"))
			var across := absf(each.global_position.z - van.global_position.z) \
				- float(each.get("half_width")) - VAN_SIDE
			if across < 0.0:
				inside = minf(inside, along)
	Input.action_release("accelerate")
	van.position = Vector3(70.0, van.position.y, road_z + lane)
	van.rotation.y = -PI / 2.0
	drive.set("_yaw", -PI / 2.0)
	drive.set("_speed", 0.0)
	await _seconds(6.0)
	life.set("_next_in", 1.0)
	_check(inside >= 0.0, ("L5: head on at 16 m/s against a car at its cruise, they never "
		+ "overlapped (deepest %.2f m)") % inside)


func _check_traffic(epilogue: Node, drive: Node3D, life: Node3D, road_z: float) -> void:
	var lane := float(life.get("LANE"))
	var van_half := float(life.get("VAN_HALF"))
	var listens := (epilogue.get("_viewport") as SubViewport).audio_listener_enable_3d
	var van := drive.get("van") as Node3D
	var parked := _parked(epilogue, road_z)
	var through: Array[String] = []
	var looping := true
	var heard_far := true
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
			var near_parked := false
			var footprint := Rect2(car.global_position.x - float(car.get("half_length")),
				car.global_position.z - float(car.get("half_width")),
				float(car.get("half_length")) * 2.0, float(car.get("half_width")) * 2.0)
			for rect in parked:
				near_parked = near_parked or absf(rect.get_center().x - car.global_position.x) < 12.0
				if footprint.intersects(rect) and not through.has(String(car.name)):
					through.append(String(car.name))
			if not near_parked and absf(car.global_position.z - (road_z - lane)) > 0.6:
				out_of_lane.append(String(car.name))
			var engines := car.find_children("*", "AudioStreamPlayer3D", true, false)
			if not engines.is_empty():
				var stream := (engines[0] as AudioStreamPlayer3D).stream as AudioStreamWAV
				looping = looping and stream != null \
					and stream.loop_mode != AudioStreamWAV.LOOP_DISABLED
				heard_far = heard_far and (engines[0] as AudioStreamPlayer3D).max_distance \
					>= float(life.get("AHEAD"))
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
		and silent.is_empty() and touched.is_empty() and listens and looping and heard_far,
		("L4: %d vehicles passed the van the other way %s; out of their lane %s; at odd speeds %s; "
		+ "unheard %s; touching the van %s; the drive's world listens in 3D %s; their engines "
		+ "loop %s and carry as far as they come from %s") % [passed.size(), passed, out_of_lane,
		speeds, silent, touched, listens, looping, heard_far])
	_check(through.is_empty(), "L6: no car ran through a parked car along the drive (%s)"
		% [through])


func _seconds(length: float) -> void:
	var frames := int(length * 60.0)
	for frame in range(frames):
		await process_frame


func _timeout() -> void:
	_check(false, "The road's checks finish within 500 s")
	_finish()


func _finish() -> void:
	for action in ["accelerate", "brake", "steer_right"]:
		Input.action_release(action)
	print("ROAD LIFE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
