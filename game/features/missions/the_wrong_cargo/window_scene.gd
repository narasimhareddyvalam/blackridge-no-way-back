extends Node3D
## M2 the window (spec §6.2's cutscene, 8 s: "through the glass, his pallet is opened: rifles in the
## timber. A man looks up and sees him."; §7.3: "Past the coffee cup, through the glass: below, men
## cut the wrap off the pallet; planks lift; rifles in foam. Long lens: a rifle lifted into the
## light. Reverse, from the floor up: a man looks up at Ethan's silhouette in the window. He points;
## others turn."; rework Plan D part 2, task 1). Staged at the end of his wait in the drivers' room:
##   his pallet, unloaded at door 3's bay under its light: the stretch wrap cut and hanging, two
##     cartons set down beside it, and in the timber case the cartons hid, three rifles in foam, its
##     lid's planks leaning on the pallet (the opened pallet stays after the scene: `keep_pallet`);
##   two of Vale's men at it, where the crew's two stand (the syndicate man's model and Idle; its
##     own nodes, so it is their one writer), facing it; in the reverse shot the first turns to the
##     window and brings his pistol up at it (his own AimArms), the second turning after him;
##   his coffee cup on the window's sill.
## Its clock runs with the shots: the rifle lifted out of the foam into the light in the long lens,
## and back on the cut; the men's turns in the reverse. The layout is Claude Code's draft for the
## author's look.

const Build = preload("res://shared/components/mesh_builder.gd")
const Staging = preload("res://features/environments/industrial_loop/dock_staging.gd")
const AimArms = preload("res://features/weapons/pistol/aim_arms.gd")
## What the men have just done to his pallet, heard through the glass as the scene opens (C85):
## the stretch wrap slit, then the case's lid levered off. Times from the scene's start.
const CUES: Array = [[0.3, "wrap_cut", preload("res://features/audio/scenes/wrap_cut.wav")],
	[1.2, "crate_pry", preload("res://features/audio/scenes/crate_pry.wav")]]
const THROUGH_GLASS_DB := -10.0
const MAN = preload("res://features/characters/syndicate_man/syndicate_man.glb")
const RIFLE = preload("res://features/weapons/rifle/m16.glb")
const ART := "res://features/environments/industrial_loop/art/depot/"
const FLOOR := 1.22
## His pallet at the bay; where Ethan stands at the window (its height under the room's ceiling,
## for the app's ground ray); the window's middle and the cup's place on its sill.
const PALLET := Vector3(248.15, FLOOR, 125.3)
const AT_WINDOW := Vector3(237.6, 0.8, 129.6)
const WINDOW := Vector3(238.3, 2.8, 129.4)
const CUP := Vector3(238.215, 2.22, 128.95)
## The shots, each [name, seconds] (spec §7.3, about 8 s).
const SHOTS: Array = [["through_glass", 3.0], ["long_lens", 2.0], ["reverse", 3.0]]
## The crew's two at the pallet; the rifle lifted in the long lens (from, to, metres); when each
## man turns to the window in the reverse, and how long the turn takes.
const MEN: Array[Vector3] = [Vector3(247.0, FLOOR, 126.5), Vector3(249.3, FLOOR, 126.6)]
const LIFT_FROM := 3.0
const LIFT_TO := 4.8
const LIFT := 0.7
const TURNS: Array[float] = [5.3, 5.9]
const TURN_TIME := 0.6
const SHOULDERS := 1.42
## The timber case inside the pallet's load: its size, its planks and its foam.
const CASE := Vector3(0.95, 0.12, 0.46)
const PLANK := 0.022
const FOAM := 0.06

var men: Array[Node3D] = []
var opened: Node3D
var rifle: Node3D
var _players: Array[AnimationPlayer] = []
var _aims: Array[Node3D] = []
var _rifle_rest := Transform3D.IDENTITY
var _faced: Array[float] = []
var _clock := -1.0
## How many times each of the scene's sounds has played, by name (the tests read it).
var played := {}
var _cue := 0
var _scene_sound: AudioStreamPlayer3D


## The scene staged: his pallet opened at the bay, the two men at it, the cup on the sill.
func stage() -> void:
	opened = _opened_pallet()
	add_child(opened)
	for index in range(MEN.size()):
		var man := MAN.instantiate() as Node3D
		man.name = "WindowMan%d" % (index + 1)
		add_child(man)
		man.global_position = MEN[index]
		var look := PALLET - MEN[index]
		man.rotation.y = atan2(look.x, look.z)
		_faced.append(man.rotation.y)
		var player := man.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.play("Idle")
		player.seek(index * 0.7, true)
		_players.append(player)
		var aim := AimArms.new()
		aim.name = "Aim"
		man.add_child(aim)
		aim.call("setup", man.find_children("*", "Skeleton3D", true, false)[0], SHOULDERS)
		_aims.append(aim)
		men.append(man)
	var white := Build.material(Color(0.93, 0.92, 0.9), 0.5)
	Build.cylinder(self, CUP + Vector3.UP * 0.05, 0.04, 0.1, white, 0.045).name = "CoffeeCup"
	Build.cylinder(self, CUP + Vector3.UP * 0.099, 0.039, 0.002, Build.material(Color(0.2, 0.12,
		0.06), 0.3)).name = "Coffee"


## The scene's shots, worked out from the pallet, the window and the men.
func shots() -> Array:
	var load := PALLET + Vector3.UP * 0.4
	var resting := opened.to_global(_rifle_rest.origin)
	var lifted := resting + Vector3.UP * LIFT
	return [
		{"name": "through_glass", "seconds": float(SHOTS[0][1]), "fov": Vector2(34.0, 31.0),
			"exposure": 1.25, "gamma": 0.82,
			"from": _look(Vector3(237.7, 2.36, 129.0), load + Vector3.UP * 0.05),
			"to": _look(Vector3(237.75, 2.35, 128.98), load - Vector3.UP * 0.05)},
		{"name": "long_lens", "seconds": float(SHOTS[1][1]), "fov": Vector2(4.5, 4.2),
			"exposure": 1.25, "gamma": 0.82,
			"from": _look(Vector3(237.95, 2.55, 128.4), resting + Vector3.UP * 0.1),
			"to": _look(Vector3(237.95, 2.55, 128.4), lifted)},
		{"name": "reverse", "seconds": float(SHOTS[2][1]), "fov": Vector2(46.0, 43.0),
			"exposure": 1.3, "gamma": 0.8,
			"from": _look(Vector3(251.0, 1.8, 124.0), WINDOW),
			"to": _look(Vector3(250.8, 1.78, 124.1), WINDOW + Vector3.DOWN * 0.05)},
	]


## Starts the scene's clock, with the shots.
func follow() -> void:
	_clock = 0.0
	_cue = 0
	if _scene_sound == null:
		_scene_sound = AudioStreamPlayer3D.new()
		_scene_sound.name = "SceneSound"
		_scene_sound.volume_db = THROUGH_GLASS_DB
		_scene_sound.unit_size = 4.0
		add_child(_scene_sound)
		_scene_sound.global_position = PALLET + Vector3.UP * 0.8


## The opened pallet, out of the staging, for the mission to keep where it stands, its rifle back
## at rest in the foam (a skip may come in the middle of its lift).
func keep_pallet() -> Node3D:
	_clock = -1.0
	if rifle != null:
		rifle.transform = _rifle_rest
	var pallet := opened
	if pallet != null and pallet.get_parent() == self:
		var place := pallet.global_transform
		remove_child(pallet)
		opened = null
		pallet.transform = place
	return pallet


func _process(delta: float) -> void:
	if _clock < 0.0:
		return
	_clock += delta
	while _cue < CUES.size() and _clock >= float(CUES[_cue][0]):
		_scene_sound.stream = CUES[_cue][2]
		_scene_sound.play()
		played[CUES[_cue][1]] = int(played.get(CUES[_cue][1], 0)) + 1
		_cue += 1
	var lift := clampf((_clock - LIFT_FROM) / (LIFT_TO - LIFT_FROM), 0.0, 1.0)
	if _clock >= LIFT_TO + 0.2:
		lift = 0.0
	if rifle != null:
		rifle.transform = _rifle_rest.translated(Vector3.UP * LIFT * smoothstep(0.0, 1.0, lift))
	for index in range(men.size()):
		var turn := clampf((_clock - TURNS[index]) / TURN_TIME, 0.0, 1.0)
		var look := WINDOW - men[index].global_position
		var wanted := atan2(look.x, look.z)
		men[index].rotation.y = lerp_angle(_faced[index], wanted, smoothstep(0.0, 1.0, turn))
		if index == 0 and turn > 0.0:
			_aims[index].set("wanted", 1.0)
			_aims[index].set("pitch", atan2(look.y - SHOULDERS, Vector2(look.x, look.z).length()))


## His pallet as the men have left it: on its pallet the cartons that hid the case, the wrap cut
## and hanging, the case open with three rifles in its foam and its lid's planks leaning on the
## pallet; two cartons set down beside it; solid, as a load is.
func _opened_pallet() -> Node3D:
	var holder := Node3D.new()
	holder.name = "OpenedPallet"
	holder.position = PALLET
	holder.add_child((load(ART + "pallet.glb") as PackedScene).instantiate())
	var source := (load(ART + "carton.glb") as PackedScene).instantiate() as Node3D
	var carton := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var top := Staging.PALLET.y
	for at: Vector3 in [Vector3(-0.27, 0.0, -0.42), Vector3(0.27, 0.0, -0.42),
			Vector3(-0.27, 0.0, 0.42), Vector3(0.27, 0.0, 0.42)]:
		_carton(holder, carton, at + Vector3.UP * top)
	for at: Vector3 in [Vector3(0.9, 0.0, -0.2), Vector3(0.95, 0.0, 0.25)]:
		_carton(holder, carton, at)
	source.free()
	var wood := Build.material(Color(0.62, 0.48, 0.32), 0.85)
	var floor_of_case := top + PLANK
	Build.box(holder, Vector3(0.0, top + PLANK / 2.0, 0.0), Vector3(CASE.x, PLANK, CASE.z),
		wood).name = "CaseBottom"
	for side: float in [-1.0, 1.0]:
		Build.box(holder, Vector3(0.0, top + CASE.y / 2.0, side * (CASE.z - PLANK) / 2.0),
			Vector3(CASE.x, CASE.y, PLANK), wood).name = "CaseSide"
		Build.box(holder, Vector3(side * (CASE.x - PLANK) / 2.0, top + CASE.y / 2.0, 0.0),
			Vector3(PLANK, CASE.y, CASE.z - PLANK * 2.0), wood).name = "CaseEnd"
	var foam := Build.material(Color(0.24, 0.25, 0.27), 0.95)
	Build.box(holder, Vector3(0.0, floor_of_case + FOAM / 2.0, 0.0), Vector3(CASE.x - PLANK * 2.0,
		FOAM, CASE.z - PLANK * 2.0), foam).name = "Foam"
	for index in range(3):
		var gun := RIFLE.instantiate() as Node3D
		gun.name = "Rifle%d" % (index + 1)
		holder.add_child(gun)
		var lying := _lay_flat(gun)
		lying.origin = Vector3(0.0, floor_of_case + FOAM + 0.01, (index - 1) * 0.13)
		gun.transform = lying
		if index == 1:
			rifle = gun
			_rifle_rest = lying
	for index in range(3):
		var plank := Build.box(holder, Vector3(0.0, 0.0, 0.0), Vector3(CASE.x, PLANK, 0.14), wood)
		plank.name = "LidPlank"
		plank.basis = Basis(Vector3.RIGHT, deg_to_rad(72.0))
		plank.position = Vector3((index - 1) * 0.05, 0.26, -0.72 - index * 0.03)
	var film := Staging._film()
	var wrap := Build.box(holder, Vector3(-0.56, 0.32, 0.1), Vector3(0.02, 0.5, 0.9), film)
	wrap.name = "CutWrap"
	wrap.rotation.z = deg_to_rad(12.0)
	var body := StaticBody3D.new()
	body.name = "OpenedPalletBody"
	holder.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.1, top + Staging.CARTON.y, Staging.PALLET.z)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3.UP * shape.size.y / 2.0
	body.add_child(collision)
	return holder


## A carton as the shed's loads place theirs: its model's own transform, turned a quarter, its
## bottom at `at`.
func _carton(holder: Node3D, carton: MeshInstance3D, at: Vector3) -> void:
	var box := MeshInstance3D.new()
	box.name = "Carton"
	box.mesh = carton.mesh
	box.material_override = carton.material_override
	holder.add_child(box)
	box.transform = Transform3D(Basis(Vector3.UP, PI / 2.0), at) * carton.transform


## A rifle laid flat with its length along x, from its model's own extent.
func _lay_flat(gun: Node3D) -> Transform3D:
	var extent := AABB()
	for found in gun.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		var place := mesh.transform
		var up := mesh.get_parent() as Node3D
		while up != null and up != gun:
			place = up.transform * place
			up = up.get_parent() as Node3D
		var box := place * mesh.get_aabb()
		extent = box if not extent.has_volume() else extent.merge(box)
	var turn := Basis.IDENTITY
	if extent.size.z > extent.size.x and extent.size.z > extent.size.y:
		turn = Basis(Vector3.UP, PI / 2.0)
	elif extent.size.y > extent.size.x:
		turn = Basis(Vector3.FORWARD, PI / 2.0)
	return Transform3D(turn, Vector3.ZERO)


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)
