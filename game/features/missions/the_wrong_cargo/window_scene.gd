extends Node3D
## M2 the window (spec §6.2's cutscene: "through the glass, his pallet is opened: rifles in the
## timber. A man looks up and sees him."; §7.3: "Past the coffee cup, through the glass: below, men
## cut the wrap off the pallet; planks lift; rifles in foam. Long lens: a rifle lifted into the
## light. Reverse, from the floor up: a man looks up at Ethan's silhouette in the window. He points;
## others turn."; rework Plan D part 2, task 1; the story told shot by shot, the author, 2026-12-20:
## "the cut scenes needs to build up the story, they cant be random"). Staged at the end of his wait
## in the drivers' room:
##   his pallet, unloaded at door 3's bay under its light: the stretch wrap cut and hanging, two
##     cartons set down beside it, and in the timber case the cartons hid, three rifles in foam, its
##     lid's planks leaning on the pallet (the opened pallet stays after the scene: `keep_pallet`);
##   two of Vale's men at it (the syndicate man's model and Idle; its own nodes, so it is their one
##     writer), facing it. Each stands on the floor: the model's soles are measured and the man
##     lowered and sized to 1.8 m so they rest at floor height, never above the cartons. In the long
##     lens the second holds a rifle taken from the case in both hands (his own AimArms, the pistol
##     hidden) and lifts it into the light; in the reverse the first turns to the window and brings
##     his pistol up at it from a lowered arm (his own AimArms), the second turning after him;
##   his coffee cup on the window's sill.
## The shots, in the order the story is told (each a motive for the next):
##   ethan_window: Ethan at the window with his coffee, the bay's sounds reaching him;
##   through_glass: past the cup, small in the foreground, the men round his pallet;
##   case_opened: closer, the wrap cut and the case opened on its rifles;
##   long_lens: a rifle lifted into the light;
##   ethan_reacts: close on Ethan at the window, taking it in;
##   reverse: low, from behind the men, the window and Ethan's silhouette in it: the first man turns
##     to it, brings his pistol up, the second turns after him;
##   steps_back: the camera drawing back from the lit window, the cut as he steps out of it.
## Every shot has one grade, GRADE, so a cut never jumps in colour. Its clock runs with the shots.
## The layout is Claude Code's draft for the author's look.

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
## The shots, each [name, seconds] (about 17 s: the story told in order, a cut under each dip).
const SHOTS: Array = [["ethan_window", 2.2], ["through_glass", 2.8], ["case_opened", 2.4],
	["long_lens", 2.6], ["ethan_reacts", 1.8], ["reverse", 4.0], ["steps_back", 1.4]]
## The one grade of every shot (the film look's exposure and gamma, as the office scene's indoor
## shots have them).
const EXPOSURE := 1.2
const GAMMA := 0.84
## The two men at his pallet: the first at its east end, the second by its near side where the
## rifle lies; the height each is made to stand.
const MEN: Array[Vector3] = [Vector3(249.5, FLOOR, 126.2), Vector3(248.15, FLOOR, 126.05)]
const HEIGHT := 1.8
const SHOULDERS := 1.42
## The second man takes a rifle in both hands as the long lens opens and lifts it (seconds before
## the shot, how long his arms take, how far up he lifts it in radians); the first turns to the
## window, brings his pistol up, and the second turns after him (seconds after the reverse opens).
const TAKE_BEFORE := 0.4
const TAKE_TIME := 0.5
const LIFT_AFTER := 0.5
const LIFT_PITCH := 0.5
const TURNS: Array[float] = [0.5, 2.3]
const TURN_TIME := 0.6
const RAISE_AFTER := 1.3
const RAISE_TIME := 0.9
## The rifle's pistol grip in its own model (muzzle -z), and the palm's place it is held at.
const RIFLE_GRIP := Vector3(0.0, -0.105, 0.088)
const PALM := Vector3(0.0, -0.05, -0.07)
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
var _rifle_hold := Transform3D.IDENTITY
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
		var man := Node3D.new()
		man.name = "WindowMan%d" % (index + 1)
		add_child(man)
		man.global_position = MEN[index]
		var look := PALLET - MEN[index]
		man.rotation.y = atan2(look.x, look.z)
		_faced.append(man.rotation.y)
		var model := MAN.instantiate() as Node3D
		man.add_child(model)
		_stand_on_floor(model)
		var player := model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		player.play("Idle")
		player.seek(index * 0.7, true)
		_players.append(player)
		var aim := AimArms.new()
		aim.name = "Aim"
		man.add_child(aim)
		aim.call("setup", model.find_children("*", "Skeleton3D", true, false)[0], SHOULDERS)
		_aims.append(aim)
		men.append(man)
	_hold_rifle_in_hands(_aims[1])
	var white := Build.material(Color(0.93, 0.92, 0.9), 0.5)
	Build.cylinder(self, CUP + Vector3.UP * 0.05, 0.04, 0.1, white, 0.045).name = "CoffeeCup"
	Build.cylinder(self, CUP + Vector3.UP * 0.099, 0.039, 0.002, Build.material(Color(0.2, 0.12,
		0.06), 0.3)).name = "Coffee"


## The scene's shots, worked out from the pallet, the window and the men.
func shots() -> Array:
	var case_at := PALLET + Vector3.UP * 0.4
	var held := men[1].global_position + Vector3(0.0, 1.35, 0.0)
	var cup_side := Vector3(236.0, 2.7, 129.4)
	var cup_side_late := Vector3(236.5, 2.7, 129.35)
	var behind := Vector3(236.2, 2.85, 129.2)
	return [
		_shot(0, Vector2(40.0, 36.0), _look(Vector3(234.9, 2.75, 130.3), Vector3(237.6, 2.8, 129.6)),
			_look(Vector3(235.5, 2.75, 130.2), Vector3(237.6, 2.8, 129.6))),
		_shot(1, Vector2(27.0, 24.0), _look(cup_side, case_at), _look(cup_side_late, case_at)),
		_shot(2, Vector2(12.0, 10.0), _look(cup_side_late, PALLET + Vector3(0.0, 0.5, -0.1)),
			_look(cup_side_late, PALLET + Vector3(0.0, 0.45, -0.1))),
		_shot(3, Vector2(6.0, 5.0), _look(behind, held), _look(behind, held + Vector3.UP * 0.2)),
		_shot(4, Vector2(30.0, 27.0), _look(Vector3(237.2, 2.95, 130.95), Vector3(237.6, 2.85, 129.6)),
			_look(Vector3(237.3, 2.95, 130.7), Vector3(237.6, 2.85, 129.6))),
		_shot(5, Vector2(36.0, 32.0), _look(Vector3(253.2, 1.62, 128.4), Vector3(244.5, 2.3, 126.8)),
			_look(Vector3(252.4, 1.62, 128.0), Vector3(243.8, 2.4, 127.0))),
		_shot(6, Vector2(46.0, 52.0), _look(Vector3(235.6, 2.8, 130.0), WINDOW),
			_look(Vector3(233.8, 2.8, 130.3), WINDOW)),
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


## When shot `name` opens, in seconds from the scene's start.
static func shot_start(shot_name: String) -> float:
	var at := 0.0
	for each: Array in SHOTS:
		if each[0] == shot_name:
			return at
		at += float(each[1])
	return at


func _process(delta: float) -> void:
	if _clock < 0.0:
		return
	_clock += delta
	while _cue < CUES.size() and _clock >= float(CUES[_cue][0]):
		_scene_sound.stream = CUES[_cue][2]
		_scene_sound.play()
		played[CUES[_cue][1]] = int(played.get(CUES[_cue][1], 0)) + 1
		_cue += 1
	if men.size() < 2:
		return
	_take_the_rifle()
	var window_at := shot_start("reverse")
	for index in range(men.size()):
		var turn := clampf((_clock - window_at - TURNS[index]) / TURN_TIME, 0.0, 1.0)
		var look := WINDOW - men[index].global_position
		var wanted := atan2(look.x, look.z)
		men[index].rotation.y = lerp_angle(_faced[index], wanted, smoothstep(0.0, 1.0, turn))
	var raise := clampf((_clock - window_at - RAISE_AFTER) / RAISE_TIME, 0.0, 1.0)
	var to_window := WINDOW - men[0].global_position
	_aims[0].set("wanted", smoothstep(0.0, 1.0, raise))
	_aims[0].set("pitch", atan2(to_window.y - SHOULDERS, Vector2(to_window.x, to_window.z).length()))


## The second man's arms up to the rifle taken from the case as the long lens opens, the rifle
## coming out of the foam to his hands with them, lifted into the light, and held as he turns.
func _take_the_rifle() -> void:
	var aim := _aims[1]
	var take := clampf((_clock - shot_start("long_lens") + TAKE_BEFORE) / TAKE_TIME, 0.0, 1.0)
	var hands := smoothstep(0.0, 1.0, take)
	var lift := clampf((_clock - shot_start("long_lens") - LIFT_AFTER) / (float(SHOTS[3][1])
		- LIFT_AFTER - 0.5), 0.0, 1.0)
	var window_at := shot_start("reverse")
	var turned := clampf((_clock - window_at - TURNS[1]) / TURN_TIME, 0.0, 1.0)
	var to_window := WINDOW - men[1].global_position
	var aimed := atan2(to_window.y - SHOULDERS, Vector2(to_window.x, to_window.z).length())
	aim.set("wanted", hands)
	aim.set("pitch", lerpf(LIFT_PITCH * smoothstep(0.0, 1.0, lift), aimed, turned))
	if _clock >= window_at + float(SHOTS[5][1]) + 0.2 or rifle == null:
		return
	var held: Transform3D = (aim.get("grip") as Node3D).global_transform * _rifle_hold
	rifle.transform = _rifle_rest.interpolate_with(
		opened.global_transform.affine_inverse() * held, hands)


## The rifle's place in the second man's hands, in his grip's space: its pistol grip in his palm,
## its muzzle ahead and its top up.
func _hold_rifle_in_hands(aim: Node3D) -> void:
	var pistol := aim.get("pistol") as Node3D
	if pistol != null:
		pistol.visible = false
		aim.set("pistol", null)
	var turn := Basis(Vector3.UP, PI)
	_rifle_hold = Transform3D(turn, PALM - turn * RIFLE_GRIP)


## One shot of the scene, number `index` in SHOTS, at the single grade.
func _shot(index: int, fov: Vector2, from: Transform3D, to: Transform3D) -> Dictionary:
	return {"name": String(SHOTS[index][0]), "seconds": float(SHOTS[index][1]), "fov": fov,
		"exposure": EXPOSURE, "gamma": GAMMA, "from": from, "to": to}


## `model` lowered and sized as the guard is meant to stand: 1.8 m tall, the soles of its boots at
## its holder's floor, measured from the meshes it carries.
func _stand_on_floor(model: Node3D) -> void:
	var extent := _extent(model)
	if extent.size.y < 0.1:
		return
	var factor := HEIGHT / extent.size.y
	model.scale = Vector3.ONE * factor
	model.position.y = -extent.position.y * factor


## The box round every mesh under `root`, in `root`'s own space.
func _extent(root: Node3D) -> AABB:
	var extent := AABB()
	for found in root.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		var place := mesh.transform
		var up := mesh.get_parent() as Node3D
		while up != null and up != root:
			place = up.transform * place
			up = up.get_parent() as Node3D
		var box := place * mesh.get_aabb()
		extent = box if not extent.has_volume() else extent.merge(box)
	return extent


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
	var extent := _extent(gun)
	var turn := Basis.IDENTITY
	if extent.size.z > extent.size.x and extent.size.z > extent.size.y:
		turn = Basis(Vector3.UP, PI / 2.0)
	elif extent.size.y > extent.size.x:
		turn = Basis(Vector3.FORWARD, PI / 2.0)
	return Transform3D(turn, Vector3.ZERO)


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(at - eye, Vector3.UP), eye)
