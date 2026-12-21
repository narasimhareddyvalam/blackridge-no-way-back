extends SceneTree
## Rework Plan E, Part 4, task 1 (spec §9.4's people at work; §10: new people from the Rocketbox
## library, no guards from it): the key workers' models, converted from the library's avatars.
## Q1 each model loads with its clips (as Godot imports them, "-loop" making a looping clip): the
##    clerk, the man fuelling and the pilot Idle; the mechanic CrouchIn; the loading driver Check;
##    the watchman SitIdle.
## Q2 each standing model with its feet at the origin (its lowest bone within 3 cm of y 0, as the
##    converter leaves every standing character); the seated watchman as the converter leaves the
##    seated (his lowest bone within 3 cm of the seated forklift driver's).
## Q3 no face twice: no new model's colour maps look like any other character's in the game
##    (decoded and compared as pictures, whatever their import format).
## Q4 the new models' colour maps are compressed for the GPU as the named characters' are.
## Q1 also: the pilot has SitIdle, for the PC-12's seat.

## The background people the game places (the clerk, never placed, was removed at the author's
## word, 2026-12-18).
const ROLES := {"customer": "Idle", "mechanic": "CrouchIn", "loader": "Check",
	"watchman": "SitIdle", "pilot": "SitIdle"}
const CHARACTERS := "res://features/characters/"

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
	var clipped: Array[String] = []
	var standing: Array[String] = []
	var faces := {}
	var packed := true
	var seated := (load(CHARACTERS + "forklift_driver/forklift_driver.glb") as PackedScene) \
		.instantiate() as Node3D
	root.add_child(seated)
	await process_frame
	var seated_at := _skinned_feet(seated)
	seated.free()
	for role: String in ROLES:
		var path := CHARACTERS + role + "/" + role + ".glb"
		if not ResourceLoader.exists(path):
			continue
		var model := (load(path) as PackedScene).instantiate() as Node3D
		root.add_child(model)
		await process_frame
		var players := model.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty() and (players[0] as AnimationPlayer).has_animation(ROLES[role]):
			clipped.append(role)
		var floor_at := seated_at if role == "watchman" else 0.0
		if absf(_skinned_feet(model) - floor_at) <= 0.03:
			standing.append(role)
		faces[role] = _colours(model)
		for paint in _maps(model):
			packed = packed and (paint as Texture2D).get_image() != null \
				and (paint as Texture2D).get_image().is_compressed()
		model.queue_free()
	_check(clipped.size() == ROLES.size(), "Q1: models with their clips: %s of %s" % [clipped,
		ROLES.keys()])
	_check(standing.size() == ROLES.size(), "Q2: models standing at the origin: %s" % [standing])
	var others := {}
	var dir := DirAccess.open(CHARACTERS)
	for folder in dir.get_directories():
		if ROLES.has(folder):
			continue
		var path := CHARACTERS + folder + "/" + folder + ".glb"
		if ResourceLoader.exists(path):
			var model := (load(path) as PackedScene).instantiate() as Node3D
			others[folder] = _colours(model)
			model.free()
	var shared: Array[String] = []
	var everyone := faces.duplicate()
	everyone.merge(others)
	for role: String in faces:
		for other: String in everyone:
			if other == role:
				continue
			for mine: Image in faces[role]:
				for theirs: Image in everyone[other]:
					if _difference(mine, theirs) < 0.02:
						shared.append("%s/%s" % [role, other])
	_check(faces.size() == ROLES.size() and shared.is_empty(), ("Q3: no face twice (shared colour "
		+ "maps: %s)") % [shared])
	_check(packed, "Q4: the new models' colour maps compressed for the GPU (%s)" % packed)
	_finish()


## The height of the model's lowest bone as it stands at load (a skinned mesh's bounds don't
## follow its bones).
func _skinned_feet(model: Node3D) -> float:
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return INF
	var skeleton := skeletons[0] as Skeleton3D
	var lowest := INF
	for bone in range(skeleton.get_bone_count()):
		lowest = minf(lowest, (skeleton.global_transform * skeleton.get_bone_global_pose(bone))
			.origin.y)
	return lowest


## The model's colour maps.
func _maps(model: Node3D) -> Array:
	var found: Array = []
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in range(mesh.mesh.get_surface_count()):
			var paint := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
			if paint != null and paint.albedo_texture != null:
				found.append(paint.albedo_texture)
	return found


## Each colour map decoded to a small RGB picture (16 x 16), its import format set aside.
func _colours(model: Node3D) -> Array:
	var found: Array = []
	for paint in _maps(model):
		var image := (paint as Texture2D).get_image()
		if image == null:
			continue
		image = image.duplicate() as Image
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGB8)
		image.resize(16, 16, Image.INTERPOLATE_BILINEAR)
		found.append(image)
	return found


## The mean difference of two small pictures' colours, 0 (alike) to 1.
func _difference(first: Image, second: Image) -> float:
	var total := 0.0
	for y in range(16):
		for x in range(16):
			var a := first.get_pixel(x, y)
			var b := second.get_pixel(x, y)
			total += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
	return total / 256.0


func _finish() -> void:
	print("WORKER MODELS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
