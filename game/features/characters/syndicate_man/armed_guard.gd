extends Node3D
## One of Adrian's men at the airfield (Mission 3's step 6, docs/PHASE_BRIEF.md, 2026-11-22,
## #359-#360; GAME_DESIGN §8's one guard archetype, "patrol/alert/chase/attack"). The model is
## bumstrum's "guard" (CC BY 4.0, `syndicate_man.glb`) with Ethan's own Mixamo walk, run and idle,
## and Mixamo's fall when he is put down.
##
## What he does is decided by a behaviour tree (Assignment 9, CHANGE-BRIEF.md §1, rules R11-R15),
## fed by his suspicion meter (R2, R3). Every physics tick he perceives (`sees`), fills in his
## board, updates the meter, then ticks the tree; the first branch that does not fail is what he
## does, and names his `state`:
##   attack: Ethan in sight and in range, and he is sure (the meter at ATTACK_AT, or a shot heard,
##     or a hit): he stands, both hands on his pistol, and fires every FIRE_EVERY seconds, hitting
##     more often the nearer Ethan is and the stiller he stands; out of sight for LOST_AFTER, or
##     too far, he stops;
##   alert: a glimpse, not sure yet: he stops and turns to Ethan;
##   chase: he knows where Ethan was (seen or heard): he runs there, searches SEARCH seconds, and
##     gives up;
##   patrol: he waits WAIT seconds at each point of his `route` and walks to the next.
## He sees SIGHT metres ahead, HALF_ANGLE either side, where nothing solid stands between
## (`sees`); he hears a shot within HEARING. A round to the body takes BODY of his health, to the
## head all of it (`shot`); at nothing he falls and lies there (`down`), the tree no longer runs,
## and no round stops at him again. The node faces its -Z. The tree only decides what he does:
## the mission (`hangar_encounter.gd`) decides what his shots do to Ethan.
## Unaware, he can be taken down from behind (spec §9.2; `can_be_taken_down`, `taken_down`): he
## falls as when shot and lies there, knocked out, not killed.
## Indoors the mission may give him a `walker` (rework Plan C part 2): he then goes where it says,
## round what stands in his way and on the floor, and a point he can get no nearer to counts as
## reached; what he decides is the tree's, as ever.

signal fired_at(hit: bool, from: Vector3)

const MODEL = preload("syndicate_man.glb")
const AimArms = preload("res://features/weapons/pistol/aim_arms.gd")
const BT = preload("res://shared/ai/behaviour_tree/bt_node.gd")
const Selector = preload("res://shared/ai/behaviour_tree/selector.gd")
const Sequence = preload("res://shared/ai/behaviour_tree/sequence.gd")
const Condition = preload("res://shared/ai/behaviour_tree/condition.gd")
const Action = preload("res://shared/ai/behaviour_tree/action.gd")
const Wait = preload("res://shared/ai/behaviour_tree/wait.gd")
const Meter = preload("res://shared/ai/suspicion_meter.gd")
const SHOT = preload("res://features/audio/last_run/pistol_shot.wav")
## His body striking the ground as the Fall clip lays him down (C85), FALL_THUD seconds in.
const FALL = preload("res://features/audio/combat/body_fall.wav")
const FALL_THUD := 0.7
## The layer a round stops at him on (`handgun.gd`'s STOPS).
const TARGETS := 16
const SOLID := 1 | 2
## Where he looks for a man's chest, above his feet, when the man doesn't say (Ethan does, lower
## crouched: `chest_height`).
const CHEST := 1.2
const EYE := 1.62
const SHOULDERS := 1.42
const HEAD_FROM := 1.5
const HEALTH := 100.0
const BODY := 50.0
const SIGHT := 25.0
const HALF_ANGLE := deg_to_rad(60.0)
## A pistol shot carries over the whole airfield, as it does outdoors.
const HEARING := 150.0
const WALK_SPEED := 1.4
const RUN_SPEED := 3.6
const WALK_CLIP := 1.738
const RUN_CLIP := 4.943
const FIRE_RANGE := 18.0
const FIRE_EVERY := 1.1
const FIRST_SHOT := 0.7
const LOST_AFTER := 1.2
const SEARCH := 5.0
const TURN_RATE := deg_to_rad(240.0)
const BLEND := 0.2
const WAIT := 2.5
## How sure he must be before he shoots (0.5 s of sight at 10 m, as the stand-in's notice was).
const ATTACK_AT := 0.5
## The tree's top branches, in priority order, by the `state` each names.
const BRANCHES := ["attack", "alert", "chase", "patrol"]
## A takedown (spec §9.2): Ethan within TAKEDOWN_REACH, more than TAKEDOWN_BEHIND off the way he
## faces, and the man less sure than TAKEDOWN_UNSURE.
const TAKEDOWN_REACH := 1.3
const TAKEDOWN_BEHIND := deg_to_rad(120.0)
const TAKEDOWN_UNSURE := 0.3
## With a `walker`, how long he may get no nearer before the point counts as reached.
const STALLED_AFTER := 0.6

var model_path := MODEL.resource_path
var start := Transform3D.IDENTITY
var route: Array[Vector3] = []
var state := "patrol"
var health := HEALTH
## Who he looks for: Ethan on foot (`target_active` says whether he is out where he can be seen).
var target: Node3D
var target_active: Callable
var last_known := Vector3.INF
var shots_fired := 0
## His behaviour tree, the meter that feeds it, and his board for this tick (CHANGE-BRIEF.md §1).
var tree: Selector
var meter := Meter.new()
var board := {}
## Sure there is a shooter (a shot heard, a hit, or the meter at ATTACK_AT): he shoots on sight.
var hostile := false
var knocked_out := false
## How far he sees: SIGHT, less in the dark (the mission's to set: Dead Freight's wharf, its
## floodlights out).
var sight_reach := SIGHT
## Where he steps next from where he stands toward a point, `step` metres along the floor, round
## what stands in his way: func(from: Vector3, toward: Vector3, step: float) -> Vector3. Empty:
## straight there, on the level.
var walker: Callable
var _stalled := 0.0
var _leg := 0
var _step := 1
var _timer := 0.0
var _unseen := 0.0
var _yaw := 0.0
var _model: Node3D
var _player: AnimationPlayer
var _body: AnimatableBody3D
var _aim: Node3D
var _sound: AudioStreamPlayer3D
## How many times each of his sounds has played, by name (the tests read it).
var played := {}
var _fall_sound: AudioStreamPlayer3D
var _thud_in := 0.0
var _flash: OmniLight3D
var _flash_left := 0.0
var _rng := RandomNumberGenerator.new()
var _patrol_wait: Wait
var _searched := 0.0
## Whether he has brought his pistol up yet in this attack (the first tick of it he only aims).
var _drawn := false


func _ready() -> void:
	_model = MODEL.instantiate() as Node3D
	_model.name = "Model"
	_model.rotation.y = PI
	add_child(_model)
	_player = _model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var skeleton := _model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	_aim = AimArms.new()
	_aim.name = "Aim"
	_model.add_child(_aim)
	_aim.call("setup", skeleton, SHOULDERS)
	_body = AnimatableBody3D.new()
	_body.name = "Hit"
	_body.sync_to_physics = false
	_body.collision_layer = TARGETS
	_body.collision_mask = 0
	_body.set_meta("guard", self)
	add_child(_body)
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.28
	capsule.height = 1.8
	var shape := CollisionShape3D.new()
	shape.shape = capsule
	shape.position = Vector3(0.0, 0.9, 0.0)
	_body.add_child(shape)
	_sound = AudioStreamPlayer3D.new()
	_sound.stream = SHOT
	_sound.unit_size = 30.0
	add_child(_sound)
	_fall_sound = AudioStreamPlayer3D.new()
	_fall_sound.stream = FALL
	_fall_sound.unit_size = 6.0
	_fall_sound.volume_db = -2.0
	add_child(_fall_sound)
	_flash = OmniLight3D.new()
	_flash.light_color = Color(1.0, 0.78, 0.45)
	_flash.light_energy = 0.0
	_flash.omni_range = 4.0
	add_child(_flash)
	_build_tree()


## The tree, top branch first: the first that does not fail is what he does this tick.
func _build_tree() -> void:
	_patrol_wait = Wait.new("Wait at the point", WAIT)
	tree = Selector.new("Adrian's man", [
		Sequence.new("Attack", [
			Condition.new("Sure, in sight and in range?", _can_attack),
			Action.new("Shoot", _shoot, func() -> void: _drawn = false),
		]),
		Sequence.new("Alert", [
			Condition.new("A glimpse, not sure yet?", _glimpsed),
			Action.new("Stop and face him", _face),
		]),
		Sequence.new("Chase", [
			Condition.new("Knows where he was?", _knows_where),
			Action.new("Run there and search", _hunt, func() -> void: _searched = 0.0),
			Action.new("Give up", _give_up),
		]),
		Sequence.new("Patrol", [
			Action.new("Stand still", _stand),
			_patrol_wait,
			Action.new("Walk to the point", _walk),
			Action.new("Next point", _next_point),
		]),
	])


## Where he starts and the points he walks between.
func setup(at: Transform3D, points: Array[Vector3]) -> void:
	start = at
	route = points.duplicate()
	reset()


## Back at his post, whole, on his round.
func reset() -> void:
	global_transform = start
	_yaw = start.basis.get_euler().y
	health = HEALTH
	state = "patrol"
	last_known = Vector3.INF
	hostile = false
	_leg = 0
	_step = 1
	_timer = FIRST_SHOT
	_drawn = false
	_unseen = 0.0
	_searched = 0.0
	_stalled = 0.0
	shots_fired = 0
	knocked_out = false
	sight_reach = SIGHT
	_rng.seed = hash(String(name))
	meter.reset()
	board = {"tick": 0, "delta": 0.0, "seen": false}
	tree.reset()
	_aim.set("wanted", 0.0)
	_aim.set("influence", 0.0)
	(_body.get_child(0) as CollisionShape3D).set_deferred("disabled", false)
	_play("Idle")


func facing() -> Vector3:
	return -global_basis.z


## Whether he sees `point`: near enough, inside his cone, nothing solid between.
func sees(point: Vector3) -> bool:
	if state == "down":
		return false
	var eye := global_position + Vector3.UP * EYE
	var to := point - eye
	var flat := Vector3(to.x, 0.0, to.z)
	if flat.length() > sight_reach or flat.length() < 0.01:
		return false
	if facing().angle_to(flat.normalized()) > HALF_ANGLE:
		return false
	var query := PhysicsRayQueryParameters3D.create(eye, point, SOLID)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Whether Ethan at `from` can take him down: unaware (not hostile, his meter under
## TAKEDOWN_UNSURE), Ethan within reach and behind him.
func can_be_taken_down(from: Vector3) -> bool:
	if state == "down" or hostile or meter.value >= TAKEDOWN_UNSURE:
		return false
	var to := Vector3(from.x - global_position.x, 0.0, from.z - global_position.z)
	var ahead := Vector3(facing().x, 0.0, facing().z)
	if to.length() > TAKEDOWN_REACH or to.length() < 0.01 or ahead.length() < 0.01:
		return false
	return ahead.normalized().angle_to(to.normalized()) > TAKEDOWN_BEHIND


## Taken down from behind: he falls and lies there, knocked out, not killed; his tree stops.
func taken_down() -> void:
	if state == "down":
		return
	knocked_out = true
	_fall()


## A round from `from` stopped at him at `point`: the head or the body.
func shot(point: Vector3, from: Vector3) -> void:
	if state == "down":
		return
	health -= HEALTH if point.y > global_position.y + HEAD_FROM else BODY
	if health <= 0.0:
		_fall()
		return
	last_known = target.global_position if target != null else from
	hostile = true
	state = "attack" if _can_shoot() else "chase"
	_timer = FIRST_SHOT
	_drawn = true


## A shot heard from `at`.
func heard(at: Vector3) -> void:
	if state in ["down", "attack"]:
		return
	if Vector2(at.x - global_position.x, at.z - global_position.z).length() > HEARING:
		return
	last_known = at
	hostile = true
	state = "chase"
	_searched = 0.0


func _fall() -> void:
	health = 0.0
	state = "down"
	_aim.set("wanted", 0.0)
	_aim.set("influence", 0.0)
	(_body.get_child(0) as CollisionShape3D).set_deferred("disabled", true)
	_player.speed_scale = 1.0
	_player.play("Fall", BLEND)
	_thud_in = FALL_THUD


func _physics_process(delta: float) -> void:
	if _thud_in > 0.0:
		_thud_in -= delta
		if _thud_in <= 0.0:
			_fall_sound.global_position = global_position + Vector3.UP * 0.3
			_fall_sound.play()
			played["body_fall"] = int(played.get("body_fall", 0)) + 1
	if _flash_left > 0.0:
		_flash_left -= delta
		if _flash_left <= 0.0:
			_flash.light_energy = 0.0
	if state == "down":
		return
	var seen := _sees_target()
	if seen:
		last_known = target.global_position
		_unseen = 0.0
	else:
		_unseen += delta
	var distance := _flat_to(target.global_position) if target != null else INF
	meter.update(seen, distance, _target_speed(), delta)
	if seen and meter.value >= ATTACK_AT:
		hostile = true
	board["tick"] = int(board.get("tick", 0)) + 1
	board["delta"] = delta
	board["seen"] = seen
	board["distance"] = distance
	tree.tick(self, board)
	state = BRANCHES[tree.winner] if tree.winner >= 0 else "patrol"
	_aim.set("wanted", 1.0 if state == "attack" else 0.0)
	if state == "attack" and target != null:
		var to := target.global_position + Vector3.UP * _chest_of(target) - (global_position
			+ Vector3.UP * SHOULDERS)
		_aim.set("pitch", atan2(to.y, Vector2(to.x, to.z).length()))


func _sees_target() -> bool:
	if target == null or (target_active.is_valid() and not bool(target_active.call())):
		return false
	return sees(target.global_position + Vector3.UP * _chest_of(target))


func _chest_of(who: Node3D) -> float:
	return float(who.call("chest_height")) if who.has_method("chest_height") else CHEST


func _can_shoot() -> bool:
	return target != null and _flat_to(target.global_position) <= FIRE_RANGE \
		and _sees_target()


func _target_speed() -> float:
	if target is CharacterBody3D:
		var moving := (target as CharacterBody3D).velocity
		return Vector2(moving.x, moving.z).length()
	return 0.0


## Attack's condition: already shooting, he keeps on while Ethan is near enough and not lost for
## LOST_AFTER; otherwise he starts only when sure, Ethan in sight and within FIRE_RANGE.
func _can_attack(_actor: Object, now: Dictionary) -> bool:
	if target == null:
		return false
	var distance := float(now["distance"])
	if state == "attack":
		return (bool(now["seen"]) or _unseen <= LOST_AFTER) and distance <= FIRE_RANGE + 3.0
	return hostile and bool(now["seen"]) and distance <= FIRE_RANGE


func _shoot(_actor: Object, now: Dictionary) -> int:
	var delta := float(now["delta"])
	_play("Idle")
	_turn_toward(target.global_position, delta)
	if not _drawn:
		_drawn = true
		_timer = FIRST_SHOT
		return BT.RUNNING
	_timer -= delta
	if _timer <= 0.0 and bool(now["seen"]):
		_timer = FIRE_EVERY
		_fire()
	return BT.RUNNING


func _glimpsed(_actor: Object, now: Dictionary) -> bool:
	return bool(now["seen"]) and not hostile


func _face(_actor: Object, now: Dictionary) -> int:
	_play("Idle")
	_turn_toward(last_known, float(now["delta"]))
	return BT.SUCCESS


func _knows_where(_actor: Object, _now: Dictionary) -> bool:
	return last_known != Vector3.INF


## Runs to where Ethan was seen or heard, then turns slowly on the spot for SEARCH seconds.
func _hunt(_actor: Object, now: Dictionary) -> int:
	var delta := float(now["delta"])
	if _flat_to(last_known) > 1.0 and _stalled < STALLED_AFTER:
		_move_toward(last_known, RUN_SPEED, delta)
		_play("Run", RUN_SPEED / RUN_CLIP)
		_searched = 0.0
		return BT.RUNNING
	if _stalled >= STALLED_AFTER:
		last_known = global_position
	_play("Idle")
	_stalled = 0.0
	_searched += delta
	_yaw += delta * 0.8
	rotation.y = _yaw
	return BT.SUCCESS if _searched > SEARCH else BT.RUNNING


## Back to his round from its first point, at once: he has stood long enough searching.
func _give_up(_actor: Object, _now: Dictionary) -> int:
	last_known = Vector3.INF
	hostile = false
	meter.reset()
	_leg = 0
	_step = 1
	_patrol_wait.finish()
	return BT.SUCCESS


func _stand(_actor: Object, _now: Dictionary) -> int:
	_play("Idle")
	return BT.SUCCESS


func _walk(_actor: Object, now: Dictionary) -> int:
	if route.is_empty():
		_play("Idle")
		return BT.RUNNING
	var point := route[_leg]
	if _flat_to(point) < 0.3 or _stalled >= STALLED_AFTER:
		_stalled = 0.0
		return BT.SUCCESS
	_move_toward(point, WALK_SPEED, float(now["delta"]))
	_play("Walk", WALK_SPEED / WALK_CLIP)
	return BT.RUNNING


func _next_point(_actor: Object, _now: Dictionary) -> int:
	if _leg + _step < 0 or _leg + _step >= route.size():
		_step = -_step
	_leg += _step
	return BT.SUCCESS


## One round at Ethan: the nearer and stiller he is, the likelier it hits.
func _fire() -> void:
	shots_fired += 1
	var muzzle: Vector3 = _aim.call("muzzle")
	_flash.global_position = muzzle
	_flash.light_energy = 3.0
	_flash_left = 0.05
	_sound.global_position = muzzle
	_sound.play()
	var distance := _flat_to(target.global_position)
	var chance := clampf(0.6 - distance * 0.025, 0.15, 0.55)
	var moving := target is CharacterBody3D and Vector2((target as CharacterBody3D).velocity.x,
		(target as CharacterBody3D).velocity.z).length() > 2.5
	if moving:
		chance -= 0.15
	fired_at.emit(_rng.randf() < chance, muzzle)


func _move_toward(point: Vector3, speed: float, delta: float) -> void:
	if walker.is_valid():
		var next: Vector3 = walker.call(global_position, point, speed * delta)
		var gone := _flat_to(next)
		_stalled = _stalled + delta if gone < speed * delta * 0.1 else 0.0
		_turn_toward(next if gone > 0.001 else point, delta)
		global_position = next
		return
	_turn_toward(point, delta)
	var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	global_position += to.normalized() * minf(speed * delta, to.length())


func _turn_toward(point: Vector3, delta: float) -> void:
	var to := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if to.length() < 0.01:
		return
	var wanted := atan2(-to.x, -to.z)
	_yaw += clampf(angle_difference(_yaw, wanted), -TURN_RATE * delta, TURN_RATE * delta)
	rotation.y = _yaw


func _flat_to(point: Vector3) -> float:
	return Vector2(point.x - global_position.x, point.z - global_position.z).length()


func _play(clip: String, rate: float = 1.0) -> void:
	if _player.current_animation != clip:
		_player.play(clip, BLEND)
	_player.speed_scale = rate
