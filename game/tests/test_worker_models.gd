extends SceneTree
## Rework Plan E, Part 4, task 1 (spec §9.4's people at work; §10: new people from the Rocketbox
## library, no guards from it): the key workers' models, converted from the library's avatars.
## Q1 each model loads with its clips (as Godot imports them, "-loop" making a looping clip): the
##    clerk, the man fuelling and the pilot Idle; the mechanic CrouchIn; the loading driver Check;
##    the watchman SitIdle.
## Q2 each standing model with its feet at the origin (its lowest bone within 3 cm of y 0, as the
##    converter leaves every standing character); the seated watchman as the converter leaves the
##    seated (his lowest bone within 3 cm of the seated forklift driver's).
## Q3 no face twice: no new model's colour maps match any other character's in the game.

const ROLES := {"clerk": "Idle", "customer": "Idle", "mechanic": "CrouchIn",
	"loader": "Check", "watchman": "SitIdle", "pilot": "Idle"}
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
			if other != role and not (faces[role] as Dictionary).is_empty():
				for key in faces[role]:
					if (everyone[other] as Dictionary).has(key):
						shared.append("%s/%s" % [role, other])
	_check(faces.size() == ROLES.size() and shared.is_empty(), ("Q3: no face twice (shared colour "
		+ "maps: %s)") % [shared])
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


## Every colour map's image fingerprint on the model's meshes.
func _colours(model: Node3D) -> Dictionary:
	var found := {}
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh == null:
			continue
		for surface in range(mesh.mesh.get_surface_count()):
			var paint := mesh.mesh.surface_get_material(surface) as BaseMaterial3D
			if paint != null and paint.albedo_texture != null:
				var image := paint.albedo_texture.get_image()
				if image != null:
					found[hash(image.get_data())] = true
	return found


func _finish() -> void:
	print("WORKER MODELS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
