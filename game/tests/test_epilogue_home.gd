extends SceneTree
## Rework Plan G, task 1 (C80, the author: "make it more realistic add lot of realistic props around
## the house like trees, drive way, car fill it with props"): the ending's home and its street, as
## the epilogue builds them (play()), its props under the world's "Dressing":
## H1 the things the author named, and a lived-in street:
##    - trees about the house and along the street, the drive, the family's car beside the van;
##    - a mailbox, bins, fences, a garden, things on the porch, Lily's toy;
##    - neighbours' houses and their cars, power poles with their wires, a hydrant, sidewalks.
## H2 every prop stands on the ground under it: its lowest point within 5 cm of a surface's height
##    (the lawn, the street, the sidewalk, the drive), the hose and the wires excepted, hung on
##    the house and the poles; a tree's roots and a house's foundation may go below, but neither
##    floats.
## H3 no prop stands between any shot's camera and what it looks at (sampled through each shot,
##    within 25 m of the camera).
## H4 the home's triangles stay within TRIANGLES, each multimesh's instances counted (the lawn's
##    grass, the fences' boards).

const Epilogue = preload("res://features/missions/last_run/epilogue.gd")
const LEAST := {"Tree": 8, "Drive": 1, "Car": 2, "Mailbox": 1, "Bin": 2, "Fence": 2, "Garden": 6,
	"Porch": 3, "Toy": 1, "Neighbour": 2, "Pole": 2, "Wire": 2, "Hydrant": 1, "Sidewalk": 2}
## The lawn, the street, the sidewalks, the drives, the porch's deck.
const SURFACES: Array[float] = [0.0, 0.04, 0.06, 0.07, 0.45]
const HUNG: Array[String] = ["Hose", "Wire"]
const ROOTED: Array[String] = ["Tree", "Neighbour"]
const NEAR := 25.0
const TRIANGLES := 4500000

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
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	var epilogue := Epilogue.new()
	root.add_child(epilogue)
	epilogue.call("play", Vector2i(640, 360))
	await process_frame
	await process_frame
	epilogue.set_process(false)
	var world := epilogue.get("world") as Node3D
	var dressing := world.get_node_or_null("Dressing") as Node3D
	var props: Array[Node3D] = []
	if dressing != null:
		for child in dressing.get_children():
			props.append(child as Node3D)
	var counts := {}
	for prop in props:
		var kind := _kind(prop.name)
		counts[kind] = int(counts.get(kind, 0)) + 1
	var short: Array[String] = []
	for kind: String in LEAST:
		if int(counts.get(kind, 0)) < int(LEAST[kind]):
			short.append("%s %d of %d" % [kind, int(counts.get(kind, 0)), int(LEAST[kind])])
	_check(dressing != null and short.is_empty(), "H1: the home's props, by kind %s; short: %s"
		% [counts, short])
	var floating: Array[String] = []
	for prop in props:
		if HUNG.has(_kind(prop.name)):
			continue
		var low := _lowest(prop)
		var near := SURFACES.any(func(height: float) -> bool: return absf(low - height) <= 0.05)
		if ROOTED.has(_kind(prop.name)):
			near = low <= 0.05
		if not near:
			floating.append("%s %.2f" % [prop.name, low])
	_check(not props.is_empty() and floating.is_empty(), ("H2: every prop on the ground (%d props;"
		+ " off it: %s)") % [props.size(), floating.slice(0, 8)])
	var blocked: Array[String] = []
	var shots: Array = epilogue.get("_shots")
	for shot: Array in shots:
		for step in range(5):
			var k := step / 4.0
			var eye: Vector3 = (shot[2] as Vector3).lerp(shot[3], k)
			var target: Vector3 = (shot[4] as Vector3).lerp(shot[5], k)
			if eye.distance_to(target) > NEAR:
				target = eye + (target - eye).normalized() * NEAR
			for prop in props:
				if _crosses(prop, eye, target):
					var note := "%.0f s: %s" % [shot[0], prop.name]
					if not blocked.has(note):
						blocked.append(note)
	_check(not props.is_empty() and blocked.is_empty(), ("H3: no prop between a shot's camera and"
		+ " what it looks at (%d shots; blocked: %s)") % [shots.size(), blocked.slice(0, 8)])
	var triangles := 0
	for mesh: MeshInstance3D in world.find_children("*", "MeshInstance3D", true, false):
		if mesh.is_visible_in_tree() and mesh.mesh != null:
			triangles += _triangles(mesh.mesh)
	for many: MultiMeshInstance3D in world.find_children("*", "MultiMeshInstance3D", true, false):
		if many.is_visible_in_tree() and many.multimesh != null and many.multimesh.mesh != null:
			triangles += _triangles(many.multimesh.mesh) * many.multimesh.instance_count
	_check(triangles <= TRIANGLES, "H4: the home's triangles %d (budget %d)" % [triangles,
		TRIANGLES])
	_finish()


static func _kind(name: String) -> String:
	var kind := ""
	for letter in name:
		if letter >= "0" and letter <= "9":
			break
		kind += letter
	return kind


static func _lowest(prop: Node3D) -> float:
	var low := INF
	var parts: Array = prop.find_children("*", "VisualInstance3D", true, false)
	if prop is VisualInstance3D:
		parts.append(prop)
	for part: VisualInstance3D in parts:
		if part is MeshInstance3D and (part as MeshInstance3D).mesh == null:
			continue
		var box := part.global_transform * part.get_aabb()
		low = minf(low, box.position.y)
	return low


static func _crosses(prop: Node3D, from: Vector3, to: Vector3) -> bool:
	var parts: Array = prop.find_children("*", "MeshInstance3D", true, false)
	if prop is MeshInstance3D:
		parts.append(prop)
	for part: MeshInstance3D in parts:
		if part.mesh == null or not part.is_visible_in_tree():
			continue
		var inverse := part.global_transform.affine_inverse()
		if part.get_aabb().intersects_segment(inverse * from, inverse * to) != null:
			return true
	return false


static func _triangles(mesh: Mesh) -> int:
	var count := 0
	for surface in range(mesh.get_surface_count()):
		var arrays := mesh.surface_get_arrays(surface)
		var indices: Variant = arrays[Mesh.ARRAY_INDEX]
		if indices != null and (indices as PackedInt32Array).size() > 0:
			count += (indices as PackedInt32Array).size() / 3
		else:
			count += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return count


func _timeout() -> void:
	_check(false, "The home's checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("EPILOGUE HOME RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
