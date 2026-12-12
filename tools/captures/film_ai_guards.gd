extends SceneTree
## The guards' behaviour tree, filmed as played for Assignment 9's film (youtube/
## claude-liam-blackridge-ai-walkthrough). Each shot starts from the game's own checkpoint and
## plays through the real controls (`film_kit.gd`: keys held and released, the view turned as a
## mouse turns it, E, the mouse buttons); nobody is moved by hand. F3 shows the guards' debug view.
## The player reads the guards' state to choose its keys, as a player watches the screen; it
## never sets anything in the game.
##   -- m2  Mission 2's escape (stage 3): out of the van, round the back of the east warehouse to
##          the trailers (the escape-route test's way), along to the cut in the fence while the
##          guard by the cut walks away; there Ethan turns to face the guard's round and waits.
##          The guard walks back toward him, sees him near the end of his sight (Notice), and
##          Ethan backs away out of his sight and through the cut. The guard walks to where he
##          saw him, looks left and right, and goes back to his round (Investigate, Patrol).
##   -- m2h Mission 2's escape (stage 3): out of the van, round to the trailers (as m2); once the
##          guard by the cut walks past east, north of him, Ethan sprints after him from behind,
##          out of his sight (running is heard only within 6 m):
##          the guard hears him, turns to look (Investigate), sees him (Notice), and Ethan is
##          caught: the escape fades and starts again, Ethan back in the van (failure, recovery).
##   -- m3  Mission 3 (stage 3, the service gate): out, to Maya, her rifle (E), then on foot toward
##          the hangar; the men notice him (Alert), are sure (Attack) and fight; shots are heard.
##          Ethan fires back only at a man already after him (chasing or attacking), so each man's
##          own decisions show first.
## Every key it presses is printed as an INPUT line with the physics frame, the input log.
## Run windowed with Movie Maker from an isolated copy of game/ (its override.cfg sets the 4K
## window), with an empty HOME:
##   HOME=<empty> Godot --path <copy of game> --fixed-fps 30 --write-movie <absolute .ogv> \
##     --script <absolute path of this file> -- <m2|m3>
## A headless dry run (no --write-movie) checks the choreography; it quits 0 only if the shot's
## events happened, else 1.

const Kit = preload("film_kit.gd")
const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
## test_escape_route.gd's way round to the trailers.
const ROUND: Array[Vector3] = [Vector3(269.5, 0.0, 135.0), Vector3(270.6, 0.0, 105.0),
	Vector3(231.0, 0.0, 104.0), Vector3(205.0, 0.0, 109.0), Vector3(172.0, 0.0, 124.5),
	Vector3(157.5, 0.0, 125.3)]
## From the trailers to where Ethan waits, on the line of the cut (x 138, z 140).
const TO_THE_POST: Array[Vector3] = [Vector3(157.0, 0.0, 138.4), Vector3(145.0, 0.0, 139.9)]
const CUT_LINE_Z := 139.9
const OUT_X := 137.0
const SIGHT := 15.0
const VIEW_ASIDE := deg_to_rad(18.0)

var kit: Kit
var app: Node3D
var _ok := true
var _last_state := "notice"
var _seen_investigate := false


func _initialize() -> void:
	call_deferred("_run")


func _log(text: String) -> void:
	print("FILM %6d  %s" % [Engine.get_physics_frames(), text])


func _input_log(what: String) -> void:
	print("INPUT %6d  %s" % [Engine.get_physics_frames(), what])


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var shot := args[0] if not args.is_empty() else "m2"
	var progress := OS.get_user_data_dir().path_join("film_ai_guards.cfg")
	var file := FileAccess.open(progress, FileAccess.WRITE)
	file.store_string(ESCAPE_SAVE if shot.begins_with("m2") else HANGAR_SAVE)
	file.close()
	app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").checkpoint_path = progress
	root.add_child(app)
	await process_frame
	await process_frame
	kit = Kit.new(self, app)
	await kit.seconds(1.5)
	_input_log("Enter (continue from the checkpoint)")
	await kit.key(KEY_ENTER)
	await kit.until(func() -> bool: return bool(kit.van.get("occupied")), 20.0)
	await kit.seconds(1.5)
	_input_log("F3 (the guards' debug view)")
	await kit.key(KEY_F3)
	var view := app.get("ai_debug") as Node
	_log("debug view shown: %s" % view.get("shown"))
	if shot == "m2":
		await _mission_two()
	elif shot == "m2h":
		await _mission_two_heard()
	else:
		await _mission_three()
	_log("RESULT %s" % ("ok" if _ok else "FAILED"))
	quit(0 if _ok else 1)


## Mission 2: noticed at the edge of a guard's sight, out of it, and the guard comes to look.
func _mission_two() -> void:
	var escape := (app.get("cargo") as Node).get("escape") as Node
	var guard := (escape.get("guards") as Array)[1] as Node3D
	_input_log("E (out of the van)")
	await kit.get_out()
	_input_log("W held, Shift held: round the back of the east warehouse")
	if not await kit.walk_keys(ROUND.duplicate(), true):
		_fail("did not reach the trailers")
		return
	_log("at the trailers; caught %d" % escape.get("caught_count"))
	var timed := await kit.until(func() -> bool: return guard.global_position.x > 185.0 and (
		guard.call("facing") as Vector3).x < -0.7, 240.0)
	_log("the guard by the cut walks back west (%s), at %s" % [timed, guard.global_position])
	_input_log("W held: along to the cut's line")
	if not await kit.walk_keys(TO_THE_POST.duplicate(), false):
		_fail("did not reach the post")
		return
	_input_log("view turned east, toward the guard's round")
	for frame in range(45):
		kit.turn_view(Vector3.RIGHT, 0.12)
		await physics_frame
	_log("waiting at %s for the guard to walk back" % kit.driver.global_position)
	var noticed := await kit.until(func() -> bool:
		kit.turn_view(_flat_to(guard), 0.2)
		return bool((guard.get("board") as Dictionary).get("seen", false)), 120.0)
	if not noticed:
		_fail("the guard never saw him")
		return
	_log("NOTICED at %.1f m; state %s" % [_distance(guard), guard.get("state")])
	await kit.until(func() -> bool:
		kit.turn_view(_flat_to(guard), 0.2)
		return float(guard.get("sight")) >= 0.35, 3.0)
	_log("meter %.2f: backing away (S), the view on the guard" % float(guard.get("sight")))
	_input_log("S held: backing away, the view on the guard; A or D to keep to the cut's line")
	var limit := 30.0
	var spent := 0.0
	while not (bool(escape.get("outside")) and kit.driver.global_position.x < OUT_X) \
			and spent < limit:
		kit.turn_view(_flat_to(guard), 0.2)
		var drift := kit.driver.global_position.z - CUT_LINE_Z
		_hold("brake", true)
		_hold("steer_right", drift < -0.08)
		_hold("steer_left", drift > 0.08)
		if int(escape.get("caught_count")) > 0:
			break
		var state := String(guard.get("state"))
		if state != _last_state:
			_log("guard: %s -> %s, %.1f m off, meter %.2f" % [_last_state, state,
				_distance(guard), float(guard.get("sight"))])
			_seen_investigate = _seen_investigate or state == "investigate"
			_last_state = state
		await physics_frame
		spent += 1.0 / Engine.physics_ticks_per_second
	for action in ["brake", "steer_right", "steer_left"]:
		_hold(action, false)
	_log("out (%s) at %s; caught %d; guard %s, meter %.2f" % [escape.get("outside"),
		kit.driver.global_position, escape.get("caught_count"), guard.get("state"),
		float(guard.get("sight"))])
	if int(escape.get("caught_count")) > 0:
		_fail("caught while backing away")
		return
	var looked := String(guard.get("state")) == "investigate" or _seen_investigate
	var last := String(guard.get("state"))
	var watched := 0.0
	while watched < 40.0:
		kit.turn_view(_flat_to(guard), 0.1)
		await physics_frame
		watched += 1.0 / Engine.physics_ticks_per_second
		var now := String(guard.get("state"))
		if now != last:
			_log("guard: %s -> %s at %s" % [last, now, guard.global_position])
			looked = looked or now == "investigate"
			last = now
		if looked and now == "patrol" and left_round_cleared(guard):
			break
	_log("guard back on his round: %s, at %s" % [guard.get("state"), guard.global_position])
	if not looked:
		_fail("the guard never investigated")
	for frame in range(90):
		kit.turn_view(_flat_to(guard), 0.1)
		await physics_frame


## Mission 2: heard running behind a guard, seen, caught, and the escape starts again.
func _mission_two_heard() -> void:
	var escape := (app.get("cargo") as Node).get("escape") as Node
	var guard := (escape.get("guards") as Array)[1] as Node3D
	_input_log("E (out of the van)")
	await kit.get_out()
	_input_log("W held, Shift held: round the back of the east warehouse")
	if not await kit.walk_keys(ROUND.duplicate(), true):
		_fail("did not reach the trailers")
		return
	var passing := await kit.until(func() -> bool: return guard.global_position.x > 157.0 and (
		guard.call("facing") as Vector3).x > 0.7, 150.0)
	_log("the guard by the cut walks past east, north of him (%s), at %s, %.1f m off" % [passing,
		guard.global_position, _distance(guard)])
	_input_log("Shift + W held: sprinting after him from behind, out of his sight (running is "
		+ "heard only within 6 m)")
	_hold("sprint", true)
	var sprinted := 0.0
	var heard := false
	while sprinted < 8.0 and not heard:
		kit.turn_view(_flat_to(guard), 0.2)
		_hold("accelerate", true)
		await physics_frame
		sprinted += 1.0 / Engine.physics_ticks_per_second
		heard = String(guard.get("state")) != "patrol"
	_hold("sprint", false)
	_hold("accelerate", false)
	_log("HEARD: %s at %.1f m; state %s, meter %.2f" % [heard, _distance(guard),
		guard.get("state"), float(guard.get("sight"))])
	var before := int(escape.get("caught_count"))
	var last := String(guard.get("state"))
	var waited := 0.0
	while int(escape.get("caught_count")) == before and waited < 10.0:
		kit.turn_view(_flat_to(guard), 0.1)
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		var now := String(guard.get("state"))
		if now != last:
			_log("guard: %s -> %s, %.1f m off, meter %.2f" % [last, now, _distance(guard),
				float(guard.get("sight"))])
			last = now
	var caught := int(escape.get("caught_count")) > before
	_log("CAUGHT: %s" % caught)
	var back := await kit.until(func() -> bool: return bool(kit.van.get("occupied")), 12.0)
	_log("the escape starts again, Ethan in the van: %s" % back)
	await kit.seconds(9.0)
	if not (heard and caught and back):
		_fail("not heard, caught and reset (%s, %s, %s)" % [heard, caught, back])


## Mission 3: the rifle from Maya, then toward the hangar; the men decide.
func _mission_three() -> void:
	var run := app.get("run") as Node
	var encounter := run.get("encounter") as Node
	_input_log("E (out of the van)")
	await kit.get_out()
	var maya := run.get("maya") as Node3D
	_input_log("W held: to Maya")
	await kit.walk_keys([maya.global_position + Vector3(1.2, 0.0, -1.2)] as Array[Vector3])
	_input_log("E (talk to Maya)")
	await kit.press("interact")
	var armed := await kit.until(func() -> bool:
		return bool((encounter.get("handgun") as Node).get("armed")), 40.0)
	_log("armed: %s" % armed)
	await kit.seconds(1.0)
	var men: Array = encounter.get("guards")
	var fight := func() -> bool:
		var after_him := men.filter(func(man: Node) -> bool:
			return String(man.get("state")) in ["attack", "chase"])
		return kit.fight_men(after_him)
	_input_log("W held toward the hangar; right mouse to aim and left mouse to fire, only at a "
		+ "man already after him")
	var states := {}
	var watch := func() -> void:
		for man: Node in men:
			var word := String(man.get("state"))
			if not states.has(word):
				states[word] = Engine.get_physics_frames()
				_log("first %s: %s" % [word, man.name])
	var fight_and_watch := func() -> bool:
		watch.call()
		return bool(fight.call())
	await kit.walk_keys([Vector3(990.0, 0.0, -88.0), Vector3(989.0, 0.0, -110.0),
		Vector3(987.0, 0.0, -131.0)] as Array[Vector3], false, fight_and_watch, 16.0)
	var held := 0.0
	while held < 8.0:
		fight_and_watch.call()
		await physics_frame
		held += 1.0 / Engine.physics_ticks_per_second
	Input.action_release("aim")
	_log("states seen: %s; health %.0f" % [states, float(encounter.get("health"))])
	if not (states.has("alert") and states.has("attack")):
		_fail("no alert and attack seen")


func left_round_cleared(guard: Node3D) -> bool:
	return guard.get("left_round") == Vector3.INF


func _hold(action: String, on: bool) -> void:
	if on and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not on and Input.is_action_pressed(action):
		Input.action_release(action)


## The view's direction to keep `guard` in frame: toward him, turned VIEW_ASIDE to one side, so
## Ethan's own back does not stand between the camera and him.
func _flat_to(guard: Node3D) -> Vector3:
	var to := guard.global_position - kit.driver.global_position
	return Vector3(to.x, 0.0, to.z).normalized().rotated(Vector3.UP, VIEW_ASIDE)


func _distance(guard: Node3D) -> float:
	var to := guard.global_position - kit.driver.global_position
	return Vector2(to.x, to.z).length()


func _fail(why: String) -> void:
	_ok = false
	_log("FAILED: %s" % why)
