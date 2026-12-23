extends SceneTree
## Missions 3 and 4 filmed as played, for Assignment 10's walkthrough film (youtube/
## claude-liam-blackridge-walkthrough/SCRIPT.md, beats 3.1 to 4.4). Each take starts from the
## game's own checkpoint save, Continue on the title, and plays through the real controls only:
## keys and mouse buttons as Input actions and events (W, S, A, D, Shift, E, T, L, Q, R, the
## arrow keys and Enter; aim with the right mouse, fire with the left; the view turned as a mouse
## turns it), through film_kit.gd's primitives or this file's copies of them (each copy says what
## it changes). Nobody is moved or set by hand and no man is held: the men's behaviour trees decide,
## and the player reads the screen (states, places, the prompts) to choose its keys. If Ethan goes
## down or is caught, the game begins again from its checkpoint and the take plays on.
## Every input is printed as an INPUT line with the physics frame (the held keys sampled every half
## second), every event as a FILM line, and film_labels.gd prints a STATE line whenever what the
## screen shows changes. A take ends with `RESULT ok` (quit 0) or `RESULT FAILED: <why>` (quit 1).
##   -- t8a  Dead Freight from its start (stage 0, the opening): NEXT NIGHT; the gas station (fill
##           up, pay inside, the payphone); Maya's call (T); over the hill to the waterfront, berth
##           2; the ambush; out and away from the van in the dark; a takedown from behind; the
##           wharf fight with the rifle; the leader's phone; out through the gate (stage 1 saved).
##   -- t8b  From stage 1 (the coastal road, facing away): turned round, and over the hill to the
##           depot; the confrontation (MISSION FOUR); the voice memo and Maya's text; back over the
##           hill to the viewpoint; the reconciliation (stage 2 saved).
##   -- t8   t8a and t8b in one session, no reload between them.
##   -- t9   From stage 2 (the viewpoint): Maya's call (T); the race through the back lots ahead of
##           the freight; backed into the roadworks' chute, lights off; the convoy; the high beams;
##           the fight; the cars' boots; to the airfield's service gate and Maya's code (stage 3).
##   -- t10  From stage 3 (the service gate): on foot into the hangar past Adrian's men; Lily; out
##           in the van to the gate; the standoff; the fall; the call; the gun down;
##           the reunion, six months later, the drive with Lily, the watcher, black, the title; the
##           title screen, Down to Quit and Enter: the game closes itself.
## Run windowed with Movie Maker from an isolated copy of game/ (as film_ai_guards.gd), or headless
## for the dry run, always with an empty HOME:
##   HOME=<empty> Godot --headless --path game --fixed-fps 30 \
##     --script ../tools/captures/film_a10_last_run.gd -- <t8a|t8b|t8|t9|t10>

const Kit = preload("film_kit.gd")
const Labels = preload("film_labels.gd")
const SAVE_HEAD := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\n"
const SAVES := {
	"t8a": SAVE_HEAD + "stage=0\nopening=true\n",
	"t8": SAVE_HEAD + "stage=0\nopening=true\n",
	"t8b": SAVE_HEAD + "stage=1\n",
	"t9": SAVE_HEAD + "stage=2\n",
	"t10": SAVE_HEAD + "stage=3\n",
}
## The longest each take may run, in game seconds, before it is called failed.
const LIMITS := {"t8a": 1500.0, "t8b": 1500.0, "t8": 2600.0, "t9": 1500.0, "t10": 1500.0}
const TAKE_DOWN := "E  Take him down"
## At the roadblock, how long after the men climb out the high beams come on: their dazzle lasts
## 10 s (roadblock.gd's LOOK_AWAY), so it covers the second car's men coming up past the lead
## car (one who chases through it, unseen, would shoot out from inside it); the van's own rule
## allows 8 s (STAY_IN_VAN).
const BEAMS_AFTER := 5.0
## The road's lane, right of its middle (m): 0.7, so the 2.0 m van's right side keeps 0.55 m off
## the hill road's 4.5 m edge.
const LANE := 0.7

## The gas station (last_run.gd's PUMP_AT, COUNTER_AT, PAYPHONE_AT; town_station.gd's islands,
## sidewalk and its furniture, and the store's DOOR_AT): where he stands for each, and the ways
## round the van and the islands between them; into the store through its door (it swings open as
## he comes) to the counter inside, and back out along the store's front to the payphone.
const PUMP_SPOT := Vector3(18.8, 0.0, 180.4)
const ROUND_THE_NOSE := Vector3(18.9, 0.0, 182.8)
const TO_THE_STORE: Array[Vector3] = [Vector3(21.2, 0.0, 180.6), Vector3(21.2, 0.0, 186.4),
	Vector3(7.6, 0.0, 186.9), Vector3(7.5, 0.0, 188.4), Vector3(7.5, 0.0, 190.0),
	Vector3(9.6, 0.0, 191.3)]
## The store's door is 1 m wide (town_station.gd's DOOR_SPAN): the ways in and out pass each point
## within 0.3 m, so he walks the door's middle line, not a corner cut into its east jamb (the take
## of 2026-12-21, 00:02, stuck at x 7.8 on the jamb).
const DOORWAY_REACH := 0.3
const TO_THE_PHONE: Array[Vector3] = [Vector3(7.5, 0.0, 190.2), Vector3(7.5, 0.0, 188.0),
	Vector3(7.3, 0.0, 187.4), Vector3(5.0, 0.0, 187.3), Vector3(3.0, 0.0, 187.3),
	Vector3(0.6, 0.0, 187.25), Vector3(-1.0, 0.0, 187.5)]
## Back to the driver's door from the north island's open side, between its pumps.
const BACK_TO_THE_VAN: Array[Vector3] = [Vector3(2.0, 0.0, 186.9), Vector3(21.2, 0.0, 186.6),
	Vector3(21.2, 0.0, 180.6), Vector3(20.8, 0.0, 177.6), Vector3(15.6, 0.0, 177.7)]
## Out of the station by its east driveway onto the valley road, westbound.
const OUT_OF_THE_STATION: Array[Vector3] = [Vector3(23.0, 0.0, 181.3), Vector3(26.0, 0.0, 177.0),
	Vector3(25.2, 0.0, 173.5), Vector3(22.8, 0.0, 170.0), Vector3(18.0, 0.0, 168.4),
	Vector3(12.0, 0.0, 168.3)]
## The east road from the loop's end, south down the coastal road, the access road east through
## the waterfront's gate, and between the stacks to berth 2.
const TO_THE_WATERFRONT: Array[Vector3] = [Vector3(660.0, 0.0, 153.3), Vector3(712.0, 0.0, 153.3),
	Vector3(721.5, 0.0, 156.0), Vector3(724.4, 0.0, 166.0), Vector3(724.4, 0.0, 191.0),
	Vector3(730.5, 0.0, 201.3), Vector3(800.0, 0.0, 201.4), Vector3(846.0, 0.0, 201.2),
	Vector3(880.0, 0.0, 213.0), Vector3(940.0, 0.0, 221.0), Vector3(972.0, 0.0, 221.5),
	Vector3(986.5, 0.0, 224.5)]
const INTO_THE_BERTH: Array[Vector3] = [Vector3(991.0, 0.0, 228.0), Vector3(992.0, 0.0, 231.6)]
## From berth 2 out between the boxing SUVs, west between the stacks and out through the gate.
const OUT_OF_THE_WHARF: Array[Vector3] = [Vector3(989.0, 0.0, 237.0), Vector3(983.0, 0.0, 237.5),
	Vector3(970.0, 0.0, 231.0), Vector3(950.0, 0.0, 223.0), Vector3(905.0, 0.0, 217.0),
	Vector3(866.0, 0.0, 206.0), Vector3(848.0, 0.0, 201.0), Vector3(828.0, 0.0, 200.6)]
## From the waterfront's gate west and north to the east road, and west on it to the loop's end.
const WHARF_TO_THE_LOOP: Array[Vector3] = [Vector3(790.0, 0.0, 198.6), Vector3(736.0, 0.0, 198.6),
	Vector3(729.0, 0.0, 192.0), Vector3(727.7, 0.0, 165.0), Vector3(725.0, 0.0, 154.0),
	Vector3(716.0, 0.0, 150.2), Vector3(640.0, 0.0, 150.1), Vector3(617.0, 0.0, 150.2)]
## From the coastal road (Last Run's stage 1, turned round) south to the junction and west.
const COAST_TO_THE_LOOP: Array[Vector3] = [Vector3(724.4, 0.0, 95.0), Vector3(724.4, 0.0, 140.0),
	Vector3(722.5, 0.0, 149.0), Vector3(714.0, 0.0, 150.2), Vector3(640.0, 0.0, 150.1),
	Vector3(617.0, 0.0, 150.2)]
## Into the freight depot's yard from the valley road, to Maya by her car.
const INTO_THE_DEPOT: Array[Vector3] = [Vector3(-12.0, 0.0, 76.0), Vector3(-20.0, 0.0, 92.0)]
## Out of the truck lot's bay (reversed out first), west along the forecourt south of the price
## sign's pylon (town_station.gd's PRICE_SIGN, x 29, z 175.5) and out by the east driveway onto the
## valley road, westbound.
const OFF_THE_LOT: Array[Vector3] = [Vector3(38.0, 0.0, 179.3), Vector3(31.0, 0.0, 179.3),
	Vector3(26.2, 0.0, 177.8), Vector3(25.2, 0.0, 173.5), Vector3(22.8, 0.0, 170.0),
	Vector3(18.0, 0.0, 168.4), Vector3(12.0, 0.0, 168.3)]
## The race (Last Run's stage 2): the east road at speed, straight over the junction into the back
## lots, north up the lane over the back crossing, west on the freight track to the coastal road,
## round to face south short of the roadworks.
const RACE_EAST: Array[Vector3] = [Vector3(660.0, 0.0, 153.2), Vector3(700.0, 0.0, 153.2),
	Vector3(740.0, 0.0, 153.0), Vector3(772.0, 0.0, 152.8)]
const RACE_CORNER: Array[Vector3] = [Vector3(781.5, 0.0, 151.0), Vector3(785.2, 0.0, 145.0)]
const RACE_NORTH: Array[Vector3] = [Vector3(785.0, 0.0, 120.0), Vector3(784.9, 0.0, 40.0),
	Vector3(784.8, 0.0, -14.0)]
const TO_THE_COAST: Array[Vector3] = [Vector3(784.6, 0.0, -30.0), Vector3(780.0, 0.0, -39.0),
	Vector3(760.0, 0.0, -41.0), Vector3(741.0, 0.0, -41.2)]
const FACING_SOUTH: Array[Vector3] = [Vector3(731.0, 0.0, -39.0), Vector3(725.5, 0.0, -33.0),
	Vector3(724.4, 0.0, -28.0)]
## The roadworks' chute (roadworks.gd's CHUTE, last_run.gd's ROADBLOCK_POSE): its line and where
## the van stops in it.
const CHUTE_X := 724.4
const CHUTE_STOP_Z := -85.0
## From the chute (backed out north of it) round east of the works and the convoy (first along
## the van's own turning circle, slowly, from facing south to east and south again), east on the
## freight track and north to the airfield's service gate.
const ROUND_THE_WORKS_END: Array[Vector3] = [Vector3(727.0, 0.0, -114.0),
	Vector3(733.5, 0.0, -112.6), Vector3(739.5, 0.0, -106.5), Vector3(740.0, 0.0, -96.0)]
const AROUND_THE_WORKS: Array[Vector3] = [Vector3(740.0, 0.0, -62.0), Vector3(745.0, 0.0, -44.0),
	Vector3(760.0, 0.0, -41.5), Vector3(975.0, 0.0, -41.5), Vector3(988.5, 0.0, -48.0),
	Vector3(989.8, 0.0, -62.0)]
const TO_THE_SERVICE_GATE: Array[Vector3] = [Vector3(990.0, 0.0, -73.5)]
## The airfield (airfield.gd): inside the service gate; along the hangar's east side; in through
## its doors; the office's door; Lily.
const HANGAR_WAY: Array[Vector3] = [Vector3(990.0, 0.0, -76.0), Vector3(989.5, 0.0, -86.0),
	Vector3(988.5, 0.0, -100.0), Vector3(987.5, 0.0, -118.0),
	Vector3(984.0, 0.0, -128.5), Vector3(972.0, 0.0, -128.5), Vector3(966.0, 0.0, -121.0),
	Vector3(969.5, 0.0, -110.0), Vector3(973.8, 0.0, -104.3)]
## Out with Lily: round on the apron and south past the hangar's east side to the service gate.
const LILY_TO_THE_GATE: Array[Vector3] = [Vector3(966.0, 0.0, -149.0), Vector3(980.0, 0.0, -150.0),
	Vector3(991.0, 0.0, -140.0), Vector3(992.0, 0.0, -120.0), Vector3(990.5, 0.0, -100.0)]
const AT_THE_GATE: Array[Vector3] = [Vector3(990.0, 0.0, -86.5)]

var kit: Kit
var app: Node3D
var run: Node
var take := ""
var _ok := true
var _why := ""
var _aiming := false
var _next_shot := 0.0
var _reload_wait := 0.0
var _walking := false
var _sprinting := false
var _sampled := ""
var _sample_clock := 0.0
var _last_objective := "?"
var _last_hint := ""
var _quitting := false
var _last_line := ""
var _last_health := 100.0
var _last_notice := ""
var _reported := false


func _initialize() -> void:
	call_deferred("_run")


func _log(text: String) -> void:
	print("FILM %6d  %s" % [Engine.get_physics_frames(), text])


func _input(what: String) -> void:
	print("INPUT %6d  %s" % [Engine.get_physics_frames(), what])


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	take = args[0] if not args.is_empty() else "t8a"
	if not SAVES.has(take):
		_log("RESULT FAILED: no take %s (t8a, t8b, t8, t9, t10)" % take)
		print("RESULT FAILED: no take %s" % take)
		quit(1)
		return
	create_timer(float(LIMITS[take]), true, false, true).timeout.connect(func() -> void:
		_finish(false, "the take ran out of time (%.0f s)" % float(LIMITS[take])))
	await _start(String(SAVES[take]))
	if _ok:
		match take:
			"t8a":
				await _dead_freight()
			"t8b":
				await _to_the_viewpoint(true)
			"t8":
				await _dead_freight()
				if _ok:
					await _to_the_viewpoint(false)
			"t9":
				await _the_convoy()
			"t10":
				await _the_hangar()
	_finish(_ok, _why)


func _finish(ok: bool, why: String) -> void:
	if _reported:
		return
	_reported = true
	_release_all()
	if ok:
		_log("RESULT ok (%.1f s of game time)" % (Engine.get_physics_frames() / 60.0))
		print("RESULT ok")
		quit(0)
	else:
		_log("RESULT FAILED: %s" % why)
		print("RESULT FAILED: %s" % why)
		quit(1)


func _fail(why: String) -> void:
	if _ok:
		_ok = false
		_why = why
		_log("FAILED: %s" % why)


## The game from the checkpoint written as `save`: the title, Enter (Continue).
func _start(save: String) -> void:
	var progress := OS.get_user_data_dir().path_join("film_a10_last_run.cfg")
	var file := FileAccess.open(progress, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	app.get_node("DrivingTrial").checkpoint_path = progress
	root.add_child(app)
	root.add_child(Labels.new(app))
	await process_frame
	await process_frame
	var corner := root.get_visible_rect().size - Vector2.ONE
	Input.warp_mouse(corner)
	_input("the mouse moved to the window's bottom-right corner (%d, %d), off the menus" % [
		int(corner.x), int(corner.y)])
	kit = Kit.new(self, app)
	run = app.get("run") as Node
	physics_frame.connect(_watch)
	(kit.van as Node).connect("gear_changed", func() -> void:
		_input("Q (the lever: %s)" % kit.van.call("gear_letter")))
	(kit.van as Node).connect("collided", func(strength: float) -> void:
		_log("the van knocks into something (%.1f m/s) at %s, yaw %.0f deg" % [strength, _at(),
			rad_to_deg(kit.van.global_rotation.y)]))
	await kit.seconds(1.5)
	_input("Enter (Continue from the checkpoint)")
	await kit.key(KEY_ENTER)
	if not await kit.until(func() -> bool: return bool(kit.van.get("occupied")), 20.0):
		_fail("not in the van after Continue")
		return
	_log("continued: %s, stage %d, story \"%s\", %s" % [run.call("mission_name"),
		int(run.get("stage")), run.get("story"), _at()])


## Every physics frame: the objective and the prompt as they change, and the held keys sampled
## every half second (the analog wheel and pedals rounded), so the input log holds every key held.
func _watch() -> void:
	if kit == null:
		return
	var title := kit.objective()
	if title != _last_objective:
		_last_objective = title
		_log("objective: %s" % title)
	var hint := _hint()
	if hint != _last_hint:
		_last_hint = hint
		if not hint.is_empty():
			_log("prompt: %s" % hint)
	var line := String(kit.hud.call("subtitle"))
	if line != _last_line:
		_last_line = line
		if not line.is_empty():
			_log("subtitle: %s" % line)
	var fight := run.call("fight") as Node
	var health := float(fight.get("health")) if fight != null else 100.0
	if not is_equal_approx(health, _last_health):
		if health < _last_health:
			_log("Ethan is hit: health %.0f; %s" % [health, _shooters(fight)])
		_last_health = health
	var notice := kit.hud.get("_notice") as Label
	var said := notice.text if notice != null and notice.is_visible_in_tree() else ""
	if said != _last_notice:
		_last_notice = said
		if not said.is_empty():
			_log("notice: %s" % said)
	_sample_clock += 1.0 / Engine.physics_ticks_per_second
	if _sample_clock < 0.5:
		return
	_sample_clock = 0.0
	var held: Array[String] = []
	for pair in [["accelerate", "W"], ["brake", "S"], ["steer_left", "A"], ["steer_right", "D"],
			["sprint", "Shift"], ["crouch", "C"], ["aim", "right mouse"],
			["handbrake", "Space"]]:
		var strength := Input.get_action_strength(String(pair[0]))
		if strength > 0.01:
			held.append("%s %.2f" % [pair[1], snappedf(strength, 0.05)] if strength < 0.99
				else String(pair[1]))
	var now := ", ".join(held) if not held.is_empty() else "nothing"
	if now != _sampled:
		_sampled = now
		_input("held: %s" % now)


## The men shooting at Ethan: where each stands, and whether he has him in sight and a clear line.
func _shooters(fight: Node) -> String:
	var words: Array[String] = []
	for man: Node3D in fight.get("guards"):
		if String(man.get("state")) != "attack":
			continue
		words.append("%s at %s (%.1f m) sight %s line %s" % [man.name,
			man.global_position.snapped(Vector3.ONE * 0.1), kit.driver.global_position.distance_to(
			man.global_position), _in_sight(man, 40.0), _clear_shot(man, man.global_position
			+ Vector3.UP * 1.3)])
	return "Ethan at %s; %s" % [kit.driver.global_position.snapped(Vector3.ONE * 0.1),
		", ".join(words) if not words.is_empty() else "no one attacking"]


func _hint() -> String:
	var hud := kit.hud
	return (hud.get("_hint") as Label).text if hud != null else ""


func _at() -> String:
	return "van %s, Ethan %s" % [kit.van.global_position.snapped(Vector3.ONE * 0.1),
		kit.driver.global_position.snapped(Vector3.ONE * 0.1)]


func _release_all() -> void:
	if kit == null:
		return
	kit.release()
	for action in ["aim", "crouch", "handbrake"]:
		Input.action_release(action)


func _press(action: String, what: String) -> void:
	_input(what)
	await kit.press(action)


func _hold(action: String, on: bool) -> void:
	if on and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not on and Input.is_action_pressed(action):
		Input.action_release(action)


## Waits until a cutscene plays (up to `before` seconds), then until it ends; true if one played.
func _through_cutscene(what: String, before: float, longest: float = 240.0) -> bool:
	if not await kit.until(func() -> bool: return kit.cutscene_playing(), before):
		_log("no cutscene for %s" % what)
		return false
	_log("cutscene: %s" % what)
	await kit.until(func() -> bool: return not kit.cutscene_playing(), longest)
	_log("cutscene over: %s" % what)
	return true


func _wait_objective(title: String, limit: float) -> bool:
	var reached := await kit.until(func() -> bool: return kit.objective() == title, limit)
	if not reached:
		_fail("no \"%s\" within %.0f s (it reads \"%s\")" % [title, limit, kit.objective()])
	return reached


## E when the prompt offers `prompt` (waiting up to `limit` seconds for it).
func _press_when_offered(prompt: String, limit: float = 4.0) -> bool:
	if not await kit.until(func() -> bool: return _hint().begins_with(prompt), limit):
		_log("no prompt \"%s\" (it reads \"%s\"), at %s" % [prompt, _hint(), _at()])
		return false
	await _press("interact", "E (%s)" % prompt.substr(3))
	return true


# --- On foot -------------------------------------------------------------------------------------

## W (and Shift to run) toward each point, his view turned toward it as a mouse turns it
## (film_kit's walk_keys, every stuck moment logged: a side-step one way, then the other, then the
## point given up); `fight` may take over each frame (true while it does). A point is passed
## within `reach` metres (the last within 0.5); through a doorway a tighter reach keeps him on the
## line through its middle, where cutting a corner would put his shoulder on the jamb.
func _walk(points: Array[Vector3], what: String, run_too := false, fight := Callable(),
		limit: float = 120.0, reach: float = 1.2) -> bool:
	_input("W held%s (his view turned toward each point): %s" % [", Shift held" if run_too
		else "", what])
	var way := points.duplicate()
	var index := 0
	var waited := 0.0
	var mark := kit.driver.global_position
	var since := 0.0
	var stuck := 0
	while index < way.size() and waited < limit:
		await physics_frame
		var step := 1.0 / Engine.physics_ticks_per_second
		waited += step
		if not bool(kit.driver.get("active")) or bool(kit.driver.get("held")):
			_stop_walking()
			continue
		if fight.is_valid() and bool(fight.call()):
			_stop_walking()
			mark = kit.driver.global_position
			since = 0.0
			continue
		var target: Vector3 = way[index]
		var to := Vector3(target.x - kit.driver.global_position.x, 0.0,
			target.z - kit.driver.global_position.z)
		if to.length() < (minf(0.5, reach) if index == way.size() - 1 else reach):
			index += 1
			stuck = 0
			continue
		_step_toward(target, run_too, 0.12)
		since += step
		if since >= 2.0:
			if kit.driver.global_position.distance_to(mark) < 0.3:
				stuck += 1
				if stuck >= 3:
					_log("walking: gave up on (%.1f, %.1f), stuck at %s" % [target.x, target.z,
						_at()])
					index += 1
					stuck = 0
				else:
					var side := Vector3.UP.cross(to.normalized()) * (1.0 if stuck == 1 else -1.0)
					way.insert(index, kit.driver.global_position + side * 1.5
						- to.normalized() * 0.5)
					_log("walking: stuck at %s on the way to (%.1f, %.1f); a side-step" % [_at(),
						target.x, target.z])
			mark = kit.driver.global_position
			since = 0.0
	_stop_walking()
	await kit.frames(6)
	if index < way.size():
		_log("did not reach the end of: %s (at %s)" % [what, _at()])
	return index >= way.size()


func _stop_walking() -> void:
	if _walking:
		_walking = false
		Input.action_release("accelerate")
	if _sprinting:
		_sprinting = false
		Input.action_release("sprint")


func _step_toward(point: Vector3, sprint: bool, rate: float = 0.25) -> void:
	var to := Vector3(point.x - kit.driver.global_position.x, 0.0,
		point.z - kit.driver.global_position.z)
	if to.length() < 0.05:
		_stop_walking()
		return
	kit.turn_view(to.normalized(), rate)
	if not _walking:
		_walking = true
		Input.action_press("accelerate")
	if sprint != _sprinting:
		_sprinting = sprint
		if sprint:
			Input.action_press("sprint")
		else:
			Input.action_release("sprint")


func _gun() -> Node:
	return (run.get("encounter") as Node).get("handgun") as Node


## Whether `man` is standing and his head in Ethan's sight within `reach` (nothing solid between).
func _in_sight(man: Node3D, reach: float) -> bool:
	if not man.is_visible_in_tree() or String(man.get("state")) == "down":
		return false
	if kit.driver.global_position.distance_to(man.global_position) > reach:
		return false
	var space := kit.driver.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(kit.driver.global_position + Vector3.UP * 1.5,
		man.global_position + Vector3.UP * 1.62, 1 | 2, [kit.driver.get_rid()])
	return space.intersect_ray(query).is_empty()


## One frame of the fight (film_kit's fight_men, every press logged): right mouse held while a
## man in `men` within `reach` has a clear line from the camera, the crosshair put on him at
## `height` as the mouse puts it (the chest, 1.3 m: two hits put a man down; the head, 1.62 m:
## one), the left mouse every `between` seconds once the rifle is up; R when the magazine is empty,
## or spent below 25 with nobody to shoot. True while there is a man to shoot.
func _fight(men: Array, reach: float = 32.0, between: float = 0.5,
		height: float = 1.3) -> bool:
	if not bool(kit.driver.get("active")) or bool(kit.driver.get("held")) \
			or kit.cutscene_playing():
		return false
	var gun := _gun()
	var seen: Array[Node3D] = []
	for man: Node3D in men:
		if man.is_visible_in_tree() and String(man.get("state")) != "down" \
				and kit.driver.global_position.distance_to(man.global_position) <= reach:
			seen.append(man)
	seen.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return kit.driver.global_position.distance_to(a.global_position) \
			< kit.driver.global_position.distance_to(b.global_position))
	var magazine := int(gun.get("magazine"))
	var reserve := int(gun.get("reserve"))
	var reloading := bool(gun.get("reloading"))
	_reload_wait -= 1.0 / Engine.physics_ticks_per_second
	var can_reload := reserve > 0 and not reloading and _reload_wait <= 0.0 \
		and bool(kit.driver.call("can_reload"))
	var pivot := kit.driver.get("_pivot") as Node3D
	var view := pivot.rotation
	var best: Node3D = null
	var point := Vector3.ZERO
	for man: Node3D in seen:
		for lift: float in [height, 1.0, 1.45]:
			point = man.global_position + Vector3.UP * lift
			kit.driver.call("aim_toward", point)
			if _clear_shot(man, point):
				best = man
				break
		if best != null:
			break
	if best == null:
		pivot.rotation = view
		if _aiming:
			_aiming = false
			Input.action_release("aim")
			_input("right mouse released")
		if magazine <= 24 and can_reload:
			_reload_wait = 1.0
			_input("R (reload, %d left)" % magazine)
			_tap("reload")
		return false
	if not _aiming:
		_aiming = true
		Input.action_press("aim")
		_input("right mouse held (aim)")
	if magazine == 0:
		if can_reload:
			_reload_wait = 1.0
			_input("R (reload, empty)")
			_tap("reload")
		return true
	_next_shot -= 1.0 / Engine.physics_ticks_per_second
	if _next_shot <= 0.0 and not reloading and bool(kit.driver.call("can_fire")):
		_next_shot = between
		_input("left mouse (fire at %s, %.1f m)" % [best.name,
			kit.driver.global_position.distance_to(best.global_position)])
		_tap("fire")
	return true


## Whether a round along the crosshair would reach `man`: the game fires from the camera through
## the screen's middle (hangar_encounter.gd's _fire), so the van or a barrier between the camera
## and him takes it.
func _clear_shot(man: Node3D, point: Vector3) -> bool:
	var camera := kit.driver.call("get_camera") as Camera3D
	var from := camera.global_position
	var query := PhysicsRayQueryParameters3D.create(from, point + (point - from).normalized() * 1.5,
		1 | 2 | 16, [kit.driver.get_rid()])
	var hit := kit.driver.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider := hit["collider"] as Object
	return collider != null and collider.has_meta("guard") and collider.get_meta("guard") == man


## An action pressed and let go at once (as film_kit's fight_men fires).
func _tap(action: String) -> void:
	for pressed in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)


func _stop_aiming() -> void:
	if _aiming:
		_aiming = false
		Input.action_release("aim")
		_input("right mouse released")


## Whether `man` is on his round and unaware of Ethan.
func _unaware(man: Node3D) -> bool:
	return String(man.get("state")) == "patrol" and not bool(man.get("hostile"))


## How far round from `man`'s facing Ethan stands (0 dead ahead, PI right behind him).
func _off_his_face(man: Node3D) -> float:
	var to := kit.driver.global_position - man.global_position
	to.y = 0.0
	var facing: Vector3 = man.call("facing")
	facing.y = 0.0
	if to.length() < 0.01 or facing.length() < 0.01:
		return 0.0
	return facing.normalized().angle_to(to.normalized())


## Up behind `man` with the keys (to a point 0.8 m behind his back; running while far, walking when
## near), and E the moment the prompt offers the takedown. False if he turns on Ethan or `limit`
## passes; `fight` (the others) may take over each frame.
func _take_down(man: Node3D, limit: float = 45.0, fight := Callable()) -> bool:
	_log("after %s from behind (%.1f m off, %.0f deg off his face)" % [man.name,
		kit.driver.global_position.distance_to(man.global_position), rad_to_deg(_off_his_face(man))])
	_input("W held, Shift held while far (his view on the man's back): up behind %s" % man.name)
	var waited := 0.0
	var pressed_ago := 1.0
	while waited < limit:
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if String(man.get("state")) == "down":
			_stop_walking()
			_log("%s taken down" % man.name)
			return true
		if not bool(kit.driver.get("active")) or bool(kit.driver.get("held")) \
				or kit.cutscene_playing():
			_stop_walking()
			continue
		if fight.is_valid() and bool(fight.call()):
			_stop_walking()
			continue
		_stop_aiming()
		if not _unaware(man):
			_stop_walking()
			_log("%s is on to him (%s)" % [man.name, man.get("state")])
			return false
		var close := kit.driver.global_position.distance_to(man.global_position)
		if close > 1.8 and _off_his_face(man) < deg_to_rad(95.0):
			_stop_walking()
			_log("%s turned his way (%.1f m): holding back" % [man.name, close])
			return false
		pressed_ago += 1.0 / Engine.physics_ticks_per_second
		if _hint().begins_with(TAKE_DOWN) and pressed_ago > 0.3:
			pressed_ago = 0.0
			_input("E (take %s down from behind)" % man.name)
			_tap("interact")
		var back := man.global_position + man.global_basis.z * 0.8
		var gap := Vector2(back.x - kit.driver.global_position.x,
			back.z - kit.driver.global_position.z).length()
		if gap < 0.3:
			_stop_walking()
			kit.turn_view((man.global_position - kit.driver.global_position).normalized(), 0.2)
			continue
		_step_toward(back, gap > 3.5)
	_stop_walking()
	return false


# --- The van -------------------------------------------------------------------------------------

func _van_busy() -> bool:
	return bool(kit.van.get("held")) or bool(kit.van.get("scripted")) \
		or bool(kit.van.get("holding_line")) or kit.cutscene_playing()


func _speed() -> float:
	return float(kit.van.get("speed"))


## One physics frame of driving toward `aim` at about `speed` m/s (negative: backwards, the lever
## in R): film_kit's steer_for, with the wheel turned the right way when backing (the kit's turns
## it the wrong way round: backing with the wheel right swings this van's tail right, toward a
## point behind and to its right).
func _steer(aim: Vector3, speed: float) -> void:
	var local := kit.van.global_basis.inverse() * (aim - kit.van.global_position)
	var ahead := -local.z if speed >= 0.0 else local.z
	var angle := atan2(-local.x, maxf(ahead, 0.5))
	var wheel := clampf(angle * 2.4, -1.0, 1.0)
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	if wheel > 0.02:
		Input.action_press("steer_left", wheel)
	elif wheel < -0.02:
		Input.action_press("steer_right", -wheel)
	var gap := absf(speed) - absf(_speed())
	Input.action_release("accelerate")
	Input.action_release("brake")
	if gap > 0.3:
		Input.action_press("accelerate", clampf(gap * 0.35, 0.25, 1.0))
	elif gap < -0.8:
		Input.action_press("brake", clampf(-gap * 0.25, 0.2, 1.0))


func _gear(gear: int) -> void:
	if int(kit.van.get("gear")) == gear:
		return
	if absf(_speed()) > 0.3:
		await kit.stop()
	await kit.gear_to(gear)


## Drives through `points` (W, S, A and D as analog actions, steering for each point), at `speed`
## metres a second (negative: backwards, the lever in R); stops at the last if `stop_at_end`. A
## point passed close by counts as reached; stuck against something it backs off and goes on.
func _drive(points: Array[Vector3], speed: float, what: String, stop_at_end := true,
		limit: float = 240.0, reach_last: float = 2.0) -> bool:
	_input("W, S, A, D (analog, steering for each point in turn) at up to %.0f m/s%s: %s" % [
		absf(speed), " backwards" if speed < 0.0 else "", what])
	await _gear(-1 if speed < 0.0 else 1)
	var index := 0
	var waited := 0.0
	var mark := kit.van.global_position
	var since := 0.0
	var backward := speed < 0.0
	while index < points.size() and waited < limit and bool(kit.van.get("occupied")):
		await physics_frame
		var step := 1.0 / Engine.physics_ticks_per_second
		waited += step
		if _van_busy():
			kit.release()
			mark = kit.van.global_position
			since = 0.0
			continue
		var target := points[index]
		var local := kit.van.global_basis.inverse() * (target - kit.van.global_position)
		var flat := Vector2(local.x, local.z).length()
		var last := index == points.size() - 1
		var behind := local.z > 0.0 if not backward else local.z < 0.0
		if flat < (reach_last if last else 4.0) or (not last and behind and flat < 9.0):
			index += 1
			continue
		var pace := speed
		if last and stop_at_end:
			pace = clampf(flat * 0.6, 1.2, absf(speed)) * signf(speed)
		_steer(target, pace)
		since += step
		if since >= 1.6:
			if kit.van.global_position.distance_to(mark) < 0.35 and \
					(Input.is_action_pressed("accelerate")):
				await _unstick(target, backward)
			mark = kit.van.global_position
			since = 0.0
	if stop_at_end:
		await kit.stop()
	else:
		kit.release()
	if index < points.size():
		_log("did not finish driving: %s (point %d of %d, %s)" % [what, index, points.size(),
			_at()])
	return index >= points.size()


## Stuck against something: a car's length the other way, the wheel turned away, then on again.
func _unstick(aim: Vector3, backward: bool) -> void:
	var local := kit.van.global_basis.inverse() * (aim - kit.van.global_position)
	_log("stuck at %s: backing off" % _at())
	kit.release()
	await kit.stop(3.0)
	await _gear(1 if backward else -1)
	var away := "steer_right" if local.x < 0.0 else "steer_left"
	_input("%s held, W held 1.4 s (backing off)" % ("D" if away == "steer_right" else "A"))
	Input.action_press(away, 1.0)
	Input.action_press("accelerate", 0.6)
	await kit.seconds(1.4)
	kit.release()
	await kit.stop(3.0)
	await _gear(-1 if backward else 1)


## Part of a turn in three: the lever in `gear` (1 forward, -1 back), the wheel full one way
## (`left`), throttle `pedal`, until the van's heading comes within 10 degrees of `heading`
## (radians, the yaw it faces) or `longest` seconds pass.
func _swing(gear: int, left: bool, heading: float, longest: float, what: String,
		pedal: float = 0.45) -> void:
	await _gear(gear)
	_input("%s held, W %.2f (%s)" % ["A" if left else "D", pedal, what])
	var waited := 0.0
	while waited < longest:
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if _van_busy():
			kit.release()
			continue
		var yaw := kit.van.global_rotation.y
		if absf(angle_difference(yaw, heading)) < deg_to_rad(10.0):
			break
		Input.action_press("steer_left" if left else "steer_right", 1.0)
		Input.action_release("steer_right" if left else "steer_left")
		if absf(_speed()) < 3.0:
			Input.action_press("accelerate", pedal)
			Input.action_release("brake")
		else:
			Input.action_release("accelerate")
			Input.action_press("brake", 0.4)
		if absf(_speed()) < 0.05 and waited > 2.0:
			var near := kit.van.global_position
			await kit.seconds(0.6)
			if kit.van.global_position.distance_to(near) < 0.05:
				_log("the swing is blocked at %s" % _at())
				break
	kit.release()
	await kit.stop(3.0)


## The lights to `want` ("off", "low" or "high") by L, one notch a press.
func _lights(want: String) -> void:
	for press in range(4):
		var now := "off" if not bool(kit.van.get("headlights_on")) else ("high" if bool(
			kit.van.get("high_beams")) else "low")
		if now == want:
			return
		await _press("headlights", "L (the lights, now %s)" % now)
		await kit.frames(3)


## In the van (E near it): the game walks him round to the driver's door and in.
func _get_in(what: String) -> bool:
	if bool(kit.van.get("occupied")):
		return true
	_input("E (get in the van: %s)" % what)
	await kit.get_in()
	if not bool(kit.van.get("occupied")):
		_log("not in the van (%s)" % _at())
		return false
	await kit.seconds(0.6)
	return true


func _get_out(what: String) -> bool:
	_input("E (out of the van: %s)" % what)
	await kit.get_out()
	return bool(kit.driver.get("active")) and not bool(kit.van.get("occupied"))


## The loop road, forward (rising samples) to `to` or backward: film_kit's road driver (its
## steer_for, look-ahead and bend slowing) with a narrower LANE, as the Mission 1 take found (the
## kit's 1.5 m puts the 2.0 m van's right side past the hill road's 4.5 m edge, and on the hairpins
## its corner into the roadside's collision), and a shorter look ahead on a sharp bend, so it does
## not cut the inside of a hairpin.
func _loop(to: int, backward: bool, cruise: float, what: String) -> bool:
	_input("W, S, A, D (analog, the road's lane %.1f m right of its middle, a few metres ahead) "
		% LANE + "at up to %.0f m/s, the loop road %s to sample %d: %s" % [cruise, "backward"
		if backward else "forward", to, what])
	await _gear(1)
	var road := kit.road
	var index := kit.nearest_anywhere(kit.van.global_position)
	if not backward and index >= to and index >= road.size() - Kit.SEAM:
		index = kit.nearest(kit.van.global_position, 0, Kit.SEAM)
	var waited := 0.0
	var mark := kit.van.global_position
	var since := 0.0
	while waited < 900.0 and bool(kit.van.get("occupied")):
		await physics_frame
		var step := 1.0 / Engine.physics_ticks_per_second
		waited += step
		if _van_busy() or bool(kit.van.get("locked")):
			kit.release()
			mark = kit.van.global_position
			since = 0.0
			continue
		index = kit.nearest(kit.van.global_position, index, 12)
		if (index <= to) if backward else (index >= to):
			kit.release()
			_log("the loop road: at sample %d (%s)" % [index, _at()])
			return true
		var speed := absf(_speed())
		var look := clampi(int(3 + speed * 0.55), 3, 10)
		var bend := _bend(maxi(index - 18, 0) if backward else index, 18)
		var near_bend := _bend(maxi(index - 6, 0) if backward else index, 6)
		if near_bend > 0.6:
			look = mini(look, 4)
		var wanted := clampf(cruise / (1.0 + bend * 2.6), 4.5, cruise)
		if near_bend > 0.5:
			wanted = minf(wanted, 7.0)
		var share := clampf(1.0 - bend * 0.9, 0.15, 1.0)
		var aim := _lane_point(maxi(index - look, 1) - 1, -share) if backward \
			else _lane_point(mini(index + look, road.size() - 2), share)
		since += step
		if since >= 1.5:
			if kit.van.global_position.distance_to(mark) < 0.4:
				await _unstick(aim, false)
			mark = kit.van.global_position
			since = 0.0
		kit.steer_for(aim, wanted)
	kit.release()
	_log("the loop road stopped short: %s (%s)" % [what, _at()])
	return false


## The road's lane at sample `index`: LANE right of its middle (share 1, forward), or left (-1, the
## lane of the way backward).
func _lane_point(index: int, share: float = 1.0) -> Vector3:
	var road := kit.road
	var ahead := road[index + 1] - road[index]
	var right := Vector3(-ahead.z, 0.0, ahead.x).normalized()
	return road[index] + right * LANE * share


## How much the road turns over the next `span` samples (radians), as film_kit reads it.
func _bend(index: int, span: int) -> float:
	var road := kit.road
	var a := mini(index, road.size() - 3)
	var b := mini(index + span, road.size() - 2)
	var first := road[a + 1] - road[a]
	var last := road[b + 1] - road[b]
	return absf(Vector2(first.x, first.z).angle_to(Vector2(last.x, last.z)))


## Round the loop's join from its west side onto the east road (film_missions.gd's _round_east).
func _round_east() -> bool:
	var round: Array[Vector3] = []
	for index in range(1502, 1480, -3):
		round.append(_lane_point(index, -1.0))
	if not await _drive(round, 12.0, "round the loop's join", false):
		return false
	return await _drive([_lane_point(1477, -1.0), Vector3(608.6, 0.0, 148.6),
		Vector3(611.0, 0.0, 152.4), Vector3(617.0, 0.0, 153.4)] as Array[Vector3], 5.0,
		"onto the east road", false)


## From the east road at the loop's end, round the join forward and over the hill to sample `to`.
func _over_the_hill_west(to: int) -> bool:
	if not await _drive([Vector3(614.5, 0.0, 150.2), _lane_point(1474), _lane_point(1476),
			_lane_point(1479)] as Array[Vector3], 4.5, "onto the loop at its east end", false):
		return false
	var round: Array[Vector3] = []
	for index in range(1482, 1502, 3):
		round.append(_lane_point(index))
	round.append(_lane_point(1))
	if not await _drive(round, 12.0, "round the loop's join", false):
		return false
	return await _loop(to, false, 14.0, "over the hill, west")


# --- Dead Freight -------------------------------------------------------------------------------

func _dead_freight() -> void:
	if not await _through_cutscene("Dead Freight's opening (NEXT NIGHT)", 10.0, 90.0):
		_fail("no opening")
		return
	if not await _wait_objective("FILL UP", 15.0):
		return
	await kit.seconds(1.0)
	await _station()
	if not _ok:
		return
	await _to_the_waterfront()
	if not _ok:
		return
	await _the_ambush()
	if not _ok:
		return
	await _out_of_the_wharf()


func _station() -> void:
	if not await _get_out("at the pump"):
		_fail("could not get out at the pump")
		return
	var to_pump: Array[Vector3] = [PUMP_SPOT]
	if kit.driver.global_position.z > kit.van.global_position.z:
		to_pump.push_front(ROUND_THE_NOSE)
	await _walk(to_pump, "round the van's nose to the pump")
	if not await _press_when_offered("E  Fill up"):
		_fail("no fill-up prompt at the pump")
		return
	if not await _wait_objective("PAY INSIDE", 5.0):
		return
	await kit.seconds(1.5)
	await _walk(TO_THE_STORE, "round the islands, in through the store's door to the counter",
		false, Callable(), 120.0, DOORWAY_REACH)
	if not await _press_when_offered("E  Pay inside"):
		_fail("no pay prompt at the store's counter")
		return
	if not await _wait_objective("CALL THE NUMBER ON THE POSTER", 5.0):
		return
	_log("the text, and the shelter camera's video playing on his phone (14 s, then put away)")
	await kit.seconds(15.0)
	await _walk(TO_THE_PHONE, "out of the store and along its front to the payphone", false,
		Callable(), 120.0, DOORWAY_REACH)
	if not await _press_when_offered("E  Call the number on the poster"):
		_fail("no payphone prompt")
		return
	_log("the father on the line, then the cutscene of why (waterfront_reason.gd, 18 s)")
	if not await _wait_objective("DRIVE TO THE WATERFRONT", 70.0):
		return
	_log("Maya calling: the phone rings in his pocket (T answers only at the wheel)")
	await _walk(BACK_TO_THE_VAN, "running back round the islands to the van's door", true)
	if not await _get_in("Maya calling"):
		_fail("could not get back in the van")
		return
	if await kit.until(func() -> bool: return _hint().begins_with("T  Answer"), 12.0):
		await _press("answer_call", "T (answer Maya)")
	else:
		_log("no call to answer (%s)" % _hint())


func _to_the_waterfront() -> void:
	if not await _drive(OUT_OF_THE_STATION, 5.0, "out of the station's east driveway", false):
		_fail("could not get out of the station")
		return
	if not await _loop(2, true, 14.0, "west along the valley road and over the hill"):
		_fail("the hill road")
		return
	if not await _round_east():
		_fail("round the join")
		return
	if not await _drive(TO_THE_WATERFRONT, 11.0, "the east road, the coastal road, the waterfront",
			false, 300.0):
		_fail("the way to the berth")
		return
	await _drive(INTO_THE_BERTH, 3.0, "into berth 2", true, 40.0, 0.8)
	var ambush := run.get("ambush") as Node
	for attempt in range(3):
		if await kit.until(func() -> bool: return String(ambush.get("phase")) != "waiting", 2.5):
			return
		var berth: Vector3 = (app.get_node("IndustrialLoop").get("harbour_flats").get(
			"waterfront") as Node3D).get("berth")
		_log("not yet in the berth (%.1f m off): closer" % Vector2(kit.van.global_position.x
			- berth.x, kit.van.global_position.z - berth.z).length())
		await _drive([berth] as Array[Vector3], 2.0, "closer into berth 2", true, 20.0, 0.6)
	_fail("the trap never sprang (%s)" % _at())


func _the_ambush() -> void:
	var ambush := run.get("ambush") as Node
	await _through_cutscene("the trap at berth 2", 5.0, 60.0)
	if not await kit.until(func() -> bool: return String(ambush.get("phase")) == "cover", 10.0):
		_fail("no cover phase (%s)" % ambush.get("phase"))
		return
	var fight := ambush.get("fight") as Node
	var men: Array = fight.get("guards")
	var leader := ambush.get("leader") as Node3D
	var tries := 0
	while _ok and tries < 4:
		tries += 1
		if await _wharf_try(ambush, fight, men, leader):
			return
		if String(ambush.get("phase")) in ["phone", "out", "away"]:
			return
		_log("caught at the wharf (%d): back in the van at the berth" % int(ambush.get(
			"caught_count")))
		await kit.until(func() -> bool: return String(ambush.get("phase")) == "cover" \
			and bool(kit.van.get("occupied")), 15.0)
		await kit.seconds(1.0)
	_fail("the wharf fight never won (%d tries)" % tries)


## One go at the wharf from the van at the berth: out, into the dark, a takedown, the fight, the
## leader's phone. True once the phone is read.
func _wharf_try(ambush: Node, fight: Node, men: Array, leader: Node3D) -> bool:
	var caught := int(ambush.get("caught_count"))
	var lost := func() -> bool: return int(ambush.get("caught_count")) > caught
	if not await _get_out("out of the boxed-in van"):
		return false
	var cover: Vector3 = ambush.get("COVER_AT")
	var way: Array[Vector3] = [Vector3(995.0, 0.0, 237.0), Vector3(995.4, 0.0, 252.0),
		Vector3(994.8, 0.0, 268.6), cover + Vector3(1.0, 0.0, 0.1)]
	var step := 0
	_log("out at %s; the men: %s" % [_at(), _men_line(men)])
	_input("W held (no Shift; his view ahead): south along the van and round the crane's base "
		+ "to its far side, never closer than 4 m behind a man walking ahead")
	var waited := 0.0
	while String(ambush.get("phase")) == "cover" and waited < 60.0 and not lost.call():
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if not bool(kit.driver.get("active")) or bool(kit.driver.get("held")) \
				or kit.cutscene_playing():
			_stop_walking()
			continue
		if step >= way.size():
			_stop_walking()
			continue
		var goal := way[step]
		var to_goal := Vector2(goal.x - kit.driver.global_position.x,
			goal.z - kit.driver.global_position.z)
		if to_goal.length() < 1.0:
			step += 1
			continue
		var blocked := false
		for man: Node3D in men:
			if not man.is_visible_in_tree() or not _unaware(man):
				continue
			var to_him := Vector2(man.global_position.x - kit.driver.global_position.x,
				man.global_position.z - kit.driver.global_position.z)
			if to_him.length() < 4.5 and to_him.dot(to_goal.normalized()) > 0.0:
				blocked = true
		if blocked:
			_stop_walking()
			continue
		_step_toward(goal, false)
	_stop_walking()
	if lost.call():
		return false
	_log("dark: %s; at %s; the men: %s" % [kit.objective(), _at(), _men_line(men)])
	if String(ambush.get("phase")) in ["cover", "takedown"]:
		var downed := false
		for attempt in range(6):
			if lost.call() or String(ambush.get("phase")) not in ["cover", "takedown"]:
				break
			var mark := _takedown_mark(men)
			if mark == null:
				await _watch_for(1.0)
				continue
			downed = await _take_down(mark, 40.0)
			if downed:
				break
			if mark.get("state") != "patrol":
				break
		if lost.call():
			return false
		if not downed and String(ambush.get("phase")) in ["cover", "takedown"]:
			_log("no takedown; the men: %s" % _men_line(men))
	if lost.call():
		return false
	if not await kit.until(func() -> bool: return String(ambush.get("phase")) != "takedown" \
			and String(ambush.get("phase")) != "cover", 30.0):
		return false
	_log("armed: %s, %d rounds; %s" % [kit.objective(), int(_gun().get("magazine")),
		_men_line(men)])
	waited = 0.0
	while String(ambush.get("phase")) == "fight" and waited < 120.0 and not lost.call():
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if bool(_fight(_targets(men, leader))):
			_stop_walking()
			continue
		if String(leader.get("state")) != "down" and bool(kit.driver.get("active")) \
				and not bool(kit.driver.get("held")):
			var gap := kit.driver.global_position.distance_to(leader.global_position)
			if gap > 6.0:
				_step_toward(leader.global_position, false)
			else:
				_stop_walking()
	_stop_walking()
	_stop_aiming()
	if lost.call():
		return false
	if String(ambush.get("phase")) != "phone":
		_log("the fight did not end (%s)" % ambush.get("phase"))
		return false
	_log("the leader is down: %s" % _men_line(men))
	var fighting := func() -> bool: return _fight(men)
	var body := leader.global_position
	await _walk([body + (kit.driver.global_position - body).normalized() * 0.9] as Array[Vector3],
		"to the leader where he fell", false, fighting, 40.0)
	_stop_aiming()
	if not await _press_when_offered("E  Check his phone", 3.0):
		await _walk([body + Vector3(0.6, 0.0, 0.0)] as Array[Vector3], "closer to the leader")
		if not await _press_when_offered("E  Check his phone", 3.0):
			_fail("no prompt to check the leader's phone (%s)" % _at())
			return false
	_log("the phone that isn't his")
	await kit.seconds(5.0)
	if bool(kit.hud.call("document_visible")):
		await _press("interact", "E (put the phone away)")
	return true


## Whom he shoots at the wharf: a man already after him (alert, chasing or shooting), their leader
## within 25 m (the phone), or any man within 12 m; so each man's own decisions show first.
func _targets(men: Array, leader: Node3D) -> Array:
	return men.filter(func(man: Node3D) -> bool:
		var gap := kit.driver.global_position.distance_to(man.global_position)
		return String(man.get("state")) in ["alert", "chase", "attack"] \
			or (man == leader and gap < 25.0) or gap < 12.0)


## The man to take down: the nearest on his round with his back to Ethan, within 18 m.
func _takedown_mark(men: Array) -> Node3D:
	var best: Node3D = null
	var best_score := INF
	for man: Node3D in men:
		if not man.is_visible_in_tree() or not _unaware(man):
			continue
		var gap := kit.driver.global_position.distance_to(man.global_position)
		if gap > 18.0:
			continue
		var off := _off_his_face(man)
		if off < deg_to_rad(110.0):
			continue
		if gap < best_score:
			best = man
			best_score = gap
	return best


## Stands still for `seconds` (no man yet with his back turned and near enough).
func _watch_for(seconds: float) -> void:
	_stop_walking()
	var waited := 0.0
	while waited < seconds:
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second


func _men_line(men: Array) -> String:
	var words: Array[String] = []
	for man: Node3D in men:
		words.append("%s %s %.0fm" % [man.name, man.get("state"),
			kit.driver.global_position.distance_to(man.global_position)])
	return ", ".join(words)


## GET OUT: back in the van, out between the SUVs and through the gate (stage 1 saved).
func _out_of_the_wharf() -> void:
	var ambush := run.get("ambush") as Node
	var men: Array = (ambush.get("fight") as Node).get("guards") if ambush != null else []
	if not await _wait_objective("GET OUT", 10.0):
		return
	var fighting := func() -> bool: return _fight(men)
	var door := kit.van.to_global(Vector3(-2.2, 0.0, -0.5))
	await _walk([door] as Array[Vector3], "back to the van", false, fighting, 60.0)
	_stop_aiming()
	if not await _get_in("out of here"):
		_fail("could not get in the van at the berth")
		return
	await kit.seconds(0.5)
	if not await _drive(OUT_OF_THE_WHARF, 8.0, "out between the SUVs and through the gate", false,
			120.0):
		_fail("could not drive out of the wharf (%s)" % _at())
		return
	if not await kit.until(func() -> bool: return int(run.get("stage")) == 1, 10.0):
		_fail("not away from the wharf (stage %d)" % int(run.get("stage")))
		return
	_log("away: %s, checkpoint at stage 1" % kit.objective())
	if take == "t8a":
		await _drive([Vector3(790.0, 0.0, 198.6)] as Array[Vector3], 8.0, "on along the access road",
			true, 30.0)
		await kit.seconds(3.0)


# --- Mission Four begins ------------------------------------------------------------------------

## To the depot (from the stage 1 save on the coastal road, or on from the wharf's gate), the
## confrontation, the memo, the viewpoint and the reconciliation.
func _to_the_viewpoint(from_save: bool) -> void:
	if from_save:
		await kit.seconds(1.5)
		await _turn_round_on_the_coast()
		if not _ok:
			return
		if not await _drive(COAST_TO_THE_LOOP, 12.0, "south to the junction and west on the east road",
				false, 120.0):
			_fail("the coastal road to the east road")
			return
	else:
		if not await _drive(WHARF_TO_THE_LOOP, 12.0, "west to the coastal road, north, west on the "
				+ "east road", false, 160.0):
			_fail("from the wharf to the east road")
			return
	var depot_road := kit.nearest_anywhere(run.get("depot_meeting") as Vector3)
	if not await _over_the_hill_west(depot_road - 6):
		_fail("over the hill to the depot")
		return
	await _drive(INTO_THE_DEPOT, 5.0, "into the depot's yard, to Maya", true, 60.0, 1.5)
	if not await _through_cutscene("the confrontation (TWO DAYS LATER, MISSION FOUR)", 6.0, 120.0):
		await _drive([(run.get("depot_meeting") as Vector3) + Vector3(-4.0, 0.0, -3.0)]
			as Array[Vector3], 3.0, "closer to Maya", true, 30.0, 1.0)
		if not await _through_cutscene("the confrontation", 6.0, 120.0):
			_fail("no confrontation at the depot (%s)" % _at())
			return
	if not await _wait_objective("FIND WHAT'S BUZZING", 20.0):
		return
	await kit.until(func() -> bool: return bool(kit.van.get("occupied")), 10.0)
	await kit.seconds(2.0)
	if not await _press_when_offered("E  Find what's buzzing", 6.0):
		_fail("no prompt to find what's buzzing")
		return
	_log("the voice memo")
	if not await _wait_objective("MEET MAYA AT THE VIEWPOINT", 60.0):
		return
	_log("her text and the rest of her phone; reading")
	await kit.seconds(6.0)
	await _off_the_lot()
	if not _ok:
		return
	var view: Vector3 = run.get("viewpoint_meeting")
	if not await _loop(kit.nearest_anywhere(view) + 3, true, 13.0, "back over the hill to the "
			+ "viewpoint"):
		_fail("the hill road to the viewpoint")
		return
	await kit.stop()
	if not await _through_cutscene("the reconciliation", 5.0, 120.0):
		await _drive([_lane_point(kit.nearest_anywhere(view), -1.0)] as Array[Vector3], 3.0,
			"closer to Maya at the viewpoint", true, 30.0, 1.5)
		if not await _through_cutscene("the reconciliation", 6.0, 120.0):
			_fail("no reconciliation at the viewpoint (%s)" % _at())
			return
	if not await kit.until(func() -> bool: return int(run.get("stage")) == 2, 20.0):
		_fail("no stage 2 checkpoint after the reconciliation")
		return
	_log("checkpoint at stage 2: %s" % kit.objective())
	await kit.seconds(3.0)


## Last Run's stage 1 resumes on the coastal road facing north, away from the junction: a turn in
## three, forward with the wheel right round to face east, back with it left round to face south.
func _turn_round_on_the_coast() -> void:
	_log("turning round on the coastal road at %s" % _at())
	await _swing(1, false, -PI / 2.0, 12.0, "forward, the wheel right round, to face east")
	await _swing(-1, true, PI, 12.0, "back, the wheel left round, to face south")
	await _gear(1)
	var yaw := kit.van.global_rotation.y
	if absf(angle_difference(yaw, PI)) > deg_to_rad(25.0):
		_log("not round yet (yaw %.0f deg): again" % rad_to_deg(yaw))
		await _swing(1, false, PI, 10.0, "forward, the wheel right round, to face south")
	_log("turned at %s, yaw %.0f deg" % [_at(), rad_to_deg(kit.van.global_rotation.y)])


## Out of the truck lot's bay: back out with the wheel left round, the nose swinging west, then on
## along the forecourt and out by the east driveway.
func _off_the_lot() -> void:
	_log("backing out of the bay at %s" % _at())
	var at := kit.van.global_position
	await _drive([Vector3(at.x, 0.0, 173.2)] as Array[Vector3], -3.0, "straight back out of the bay",
		true, 30.0, 0.8)
	await _swing(1, false, PI / 2.0, 10.0, "forward, the wheel right round, to face west")
	await _gear(1)
	if not await _drive(OFF_THE_LOT, 5.0, "along the forecourt and out of the east driveway", false,
			90.0):
		_fail("could not get off the lot (%s)" % _at())


# --- The convoy ---------------------------------------------------------------------------------

func _the_convoy() -> void:
	if not await kit.until(func() -> bool: return _hint().begins_with("T  Answer"), 15.0):
		_fail("Maya's call never rang")
		return
	await _press("answer_call", "T (answer Maya)")
	if not await _wait_objective("CUT THEM OFF", 60.0):
		return
	await kit.seconds(1.0)
	await _swing(-1, false, deg_to_rad(140.0), 5.0, "back off the viewpoint's rail, the wheel right "
		+ "round, the nose swinging downhill")
	await _gear(1)
	await _drive([_lane_point(397, -1.0), _lane_point(390, -1.0)] as Array[Vector3], 4.0,
		"out of the lay-by onto the road, downhill", false, 30.0)
	if not await _loop(2, true, 14.0, "down the switchbacks to the loop's join"):
		_fail("down the hill")
		return
	if not await _round_east():
		_fail("round the join")
		return
	var tries := 0
	while _ok and tries < 4:
		tries += 1
		if await _race():
			break
		_log("the race lost (%d): %s" % [tries, kit.objective()])
		await kit.until(func() -> bool: return String(run.get("story")) == "to_lots", 15.0)
		await kit.seconds(1.0)
	if not _ok:
		return
	if String(run.get("story")) not in ["wait", "blind", "fight", "search"]:
		_fail("never blocked the road (%s)" % run.get("story"))
		return
	await _roadblock()
	if not _ok:
		return
	await _the_service_gate()


## One go at the race from the east road: through the back lots at speed, over the back crossing
## before the freight, round and backed into the chute with the lights off. True once WAIT.
func _race() -> bool:
	if not await _drive(RACE_EAST, 19.0, "flat out east, straight over the junction", false, 60.0):
		return false
	_log("race: story %s, %s" % [run.get("story"), _at()])
	if not await _drive(RACE_CORNER, 9.0, "the corner into the back lots' lane", false, 20.0):
		return false
	if not await _drive(RACE_NORTH, 19.0, "flat out north up the lane to the back crossing", false,
			40.0) or _race_reset():
		return false
	_log("over the line: story %s, %s" % [run.get("story"), _at()])
	if String(run.get("story")) != "block":
		await kit.until(func() -> bool: return String(run.get("story")) != "race", 3.0)
		if String(run.get("story")) != "block":
			return false
	if not await _drive(TO_THE_COAST, 8.0, "west along the freight track", false, 40.0) \
			or _race_reset():
		return false
	await _lights("off")
	if not await _drive(FACING_SOUTH, 4.0, "round to face south, short of the works", true, 40.0) \
			or _race_reset():
		return false
	if String(run.get("story")) != "block":
		return false
	await _back_into_the_chute()
	return await kit.until(func() -> bool: return String(run.get("story")) == "wait", 4.0)


## Whether the game has put the race back to its start (lost: seen, through, or the train).
func _race_reset() -> bool:
	return String(run.get("story")) in ["lost", "to_lots"]


## Backwards (the lever in R) up the coastal road into the chute, along its middle, to
## CHUTE_STOP_Z.
func _back_into_the_chute() -> void:
	await _gear(-1)
	_input("S, A, D (analog, the lever in R), backing north along the chute's middle")
	var waited := 0.0
	var told := 0.0
	var mark := kit.van.global_position
	var since := 0.0
	while waited < 60.0:
		await physics_frame
		var step := 1.0 / Engine.physics_ticks_per_second
		waited += step
		told += step
		if told >= 2.0:
			told = 0.0
			_log("backing: %s, yaw %.0f deg, %.1f m/s" % [_at(), rad_to_deg(
				kit.van.global_rotation.y), _speed()])
		if String(run.get("story")) not in ["block", "wait"]:
			_log("backing cut short: the race is lost (%s)" % run.get("story"))
			break
		if _van_busy():
			kit.release()
			mark = kit.van.global_position
			since = 0.0
			continue
		var at := kit.van.global_position
		if at.z <= CHUTE_STOP_Z + 0.6:
			break
		var aim := Vector3(CHUTE_X, 0.0, at.z - 8.0)
		var pace := -clampf((at.z - CHUTE_STOP_Z) * 0.4, 1.0, 4.0)
		_steer(aim, pace)
		since += step
		if since >= 1.5:
			if at.distance_to(mark) < 0.3:
				_log("backing is stuck at %s: forward a little and again" % _at())
				await _drive([kit.van.to_global(Vector3(0.0, 0.0, -3.0))] as Array[Vector3], 2.0,
					"forward a little to straighten", true, 8.0, 0.8)
				await _gear(-1)
			mark = kit.van.global_position
			since = 0.0
	await kit.stop()
	_log("in the chute at %s, yaw %.0f deg; lights %s" % [_at(), rad_to_deg(
		kit.van.global_rotation.y), "on" if bool(kit.van.get("headlights_on")) else "off"])


func _roadblock() -> void:
	var roadblock := run.get("roadblock") as Node
	var fight := roadblock.get("fight") as Node
	var men: Array = fight.get("guards")
	var tries := 0
	while _ok and tries < 4:
		tries += 1
		if not await kit.until(func() -> bool: return String(run.get("story")) == "blind" \
				or String(run.get("story")) == "fight", 150.0):
			_fail("the convoy's men never came out (%s)" % run.get("story"))
			return
		_log("they climb out: %s" % _men_line(men))
		await kit.seconds(BEAMS_AFTER)
		await _lights("high")
		await kit.until(func() -> bool: return kit.cutscene_playing(), 0.4)
		await kit.until(func() -> bool: return not kit.cutscene_playing(), 6.0)
		if not await _get_out("into the glare, the rifle"):
			_fail("could not get out at the roadblock")
			return
		var fighting := func() -> bool: return _fight(men, 32.0, 0.3, 1.62)
		await _walk([Vector3(726.1, 0.0, -80.6)] as Array[Vector3], "running forward past the van's "
			+ "nose, beside the barrier", true, fighting, 8.0)
		var caught := int(roadblock.get("caught_count"))
		var cover := kit.van.to_global(Vector3(-1.9, 0.0, 0.8))
		var health := float(fight.get("health"))
		var back_for := 0.0
		var waited := 0.0
		while waited < 90.0 and String(roadblock.get("phase")) != "search" \
				and int(roadblock.get("caught_count")) == caught:
			await physics_frame
			var step := 1.0 / Engine.physics_ticks_per_second
			waited += step
			back_for -= step
			var now := float(fight.get("health"))
			var hit := now < health
			health = now
			if _fight(men, 32.0, 0.3, 1.62):
				_stop_walking()
				continue
			if hit:
				back_for = 3.0
				_log("hit by a man he has no line on: back beside the van, out of his sight")
			if not bool(kit.driver.get("active")) or bool(kit.driver.get("held")):
				_stop_walking()
				continue
			if back_for > 0.0:
				if Vector2(cover.x - kit.driver.global_position.x,
						cover.z - kit.driver.global_position.z).length() > 0.5:
					_step_toward(cover, true)
				else:
					_stop_walking()
				continue
			var nearest := _nearest_up(men)
			if nearest != null and kit.driver.global_position.distance_to(
					nearest.global_position) > 4.0:
				_step_toward(nearest.global_position, false)
			else:
				_stop_walking()
		_stop_walking()
		_stop_aiming()
		if String(roadblock.get("phase")) == "search":
			break
		_log("caught at the roadworks (%d): again" % int(roadblock.get("caught_count")))
		await kit.until(func() -> bool: return String(run.get("story")) == "wait", 15.0)
	if String(roadblock.get("phase")) != "search":
		_fail("the roadblock's fight never won")
		return
	if not await _wait_objective("SEARCH THE CARS", 10.0):
		return
	await kit.seconds(1.0)
	var cars: Array = (run.get("convoy") as Node).get("suvs")
	for index in range(cars.size()):
		var car := cars[index] as Node3D
		var boot := car.global_transform * Vector3(0.0, 0.0, 3.4)
		var side := Vector3(1.7, 0.0, 0.4)
		await _walk([car.global_position + Vector3(1.9, 0.0, 0.0), boot + side] as Array[Vector3],
			"to the %s car's boot" % ["lead", "second"][index], false, Callable(), 40.0)
		if not await _press_when_offered("E  Search the car", 3.0):
			await _walk([boot + Vector3(0.6, 0.0, 0.6)] as Array[Vector3], "closer to the boot")
			if not await _press_when_offered("E  Search the car", 3.0):
				_fail("no prompt at the %s car's boot (%s)" % [["lead", "second"][index], _at()])
				return
		await kit.seconds(4.5)
		if bool(kit.hud.call("document_visible")):
			await _press("interact", "E (close the boot's page)")
		await kit.seconds(0.5)
	if not await _wait_objective("THE SERVICE GATE", 15.0):
		return
	await kit.until(func() -> bool: return not kit.cutscene_playing(), 10.0)
	await kit.seconds(1.5)


func _nearest_up(men: Array) -> Node3D:
	var best: Node3D = null
	var best_gap := INF
	for man: Node3D in men:
		if not man.is_visible_in_tree() or String(man.get("state")) == "down":
			continue
		var gap := kit.driver.global_position.distance_to(man.global_position)
		if gap < best_gap:
			best = man
			best_gap = gap
	return best


func _the_service_gate() -> void:
	var nose := kit.van.to_global(Vector3(-1.8, 0.0, -3.0))
	await _walk([Vector3(729.3, 0.0, kit.driver.global_position.z), Vector3(729.3, 0.0, -62.0),
		Vector3(726.3, 0.0, -66.5), Vector3(726.2, 0.0, nose.z)] as Array[Vector3],
		"round the second car, into the gap beside the lead car, up to the van's nose")
	if not await _get_in("to the service gate"):
		_fail("could not get back in the van at the roadworks")
		return
	if not await _drive([Vector3(CHUTE_X, 0.0, -119.0)] as Array[Vector3], -3.5,
			"backing out of the chute, north", true, 40.0):
		_fail("could not back out of the chute (%s)" % _at())
		return
	if not await _drive(ROUND_THE_WORKS_END, 4.0, "round the works' north end, east of them",
			false, 40.0):
		_fail("round the works' north end (%s)" % _at())
		return
	if not await _drive(AROUND_THE_WORKS, 10.0, "south past the works and the convoy, east on the "
			+ "freight track", false, 150.0):
		_fail("the way to the service gate (%s)" % _at())
		return
	await _drive(TO_THE_SERVICE_GATE, 4.0, "up to the service gate", true, 30.0, 1.0)
	if not await _press_when_offered("E  Key in Maya's code", 4.0):
		_fail("no keypad prompt at the service gate (%s)" % _at())
		return
	if not await kit.until(func() -> bool: return int(run.get("stage")) == 3, 6.0):
		_fail("no stage 3 checkpoint at the service gate")
		return
	_log("checkpoint at stage 3: %s" % kit.objective())
	await kit.seconds(3.0)


# --- The hangar and the end ---------------------------------------------------------------------

func _the_hangar() -> void:
	await kit.seconds(1.0)
	var encounter := run.get("encounter") as Node
	var men: Array = encounter.get("guards")
	var tries := 0
	while _ok and tries < 5:
		tries += 1
		if await _hangar_try(encounter, men):
			break
		_log("down or heard (%d retries): back at the gate" % int(encounter.get("retries")))
		await kit.until(func() -> bool: return bool(kit.driver.get("active")), 15.0)
		await kit.seconds(1.5)
	if int(run.get("stage")) != 4:
		_fail("never reached the office (story %s)" % run.get("story"))
		return
	await _lily()
	if not _ok:
		return
	await _the_end()


## One go at the hangar on foot from the service gate: up the hangar's east side and round to its
## doors, holding back while an unaware man ahead faces his way, taking a man down from behind when
## his back is turned and near, shooting any man who is on to him; in, to the office's door. True
## at stage 4.
func _hangar_try(encounter: Node, men: Array) -> bool:
	var retries := int(encounter.get("retries"))
	var lost := func() -> bool: return int(encounter.get("retries")) > retries
	if bool(kit.van.get("occupied")):
		if not await _get_out("on foot: they'd hear the van"):
			return false
	var on_us := func() -> bool:
		var after: Array = men.filter(func(man: Node3D) -> bool:
			return String(man.get("state")) in ["alert", "chase", "attack"])
		return _fight(after)
	_log("at the gate: %s" % _men_line(men))
	_input("W held (his view ahead), Shift held for a takedown's run-up: in through the gate, up the "
		+ "hangar's east side, round to its doors and in; still while a man ahead faces his way")
	var step := 0
	var waited := 0.0
	while waited < 240.0 and not lost.call() and int(run.get("stage")) == 3:
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if not bool(kit.driver.get("active")) or bool(kit.driver.get("held")) \
				or kit.cutscene_playing():
			_stop_walking()
			continue
		if bool(on_us.call()):
			_stop_walking()
			continue
		_stop_aiming()
		var mark := _takedown_mark(men)
		if mark != null and kit.driver.global_position.distance_to(mark.global_position) < 12.0:
			await _take_down(mark, 30.0, on_us)
			continue
		if step >= HANGAR_WAY.size():
			_stop_walking()
			continue
		var goal := HANGAR_WAY[step]
		var last := step == HANGAR_WAY.size() - 1
		if Vector2(goal.x - kit.driver.global_position.x,
				goal.z - kit.driver.global_position.z).length() < (0.4 if last else 1.0):
			step += 1
			continue
		if _faced(men, 26.0):
			_stop_walking()
			continue
		_step_toward(goal, false)
	_stop_walking()
	_stop_aiming()
	return int(run.get("stage")) == 4


## Whether an unaware man within `reach` faces Ethan (he would walk into his sight).
func _faced(men: Array, reach: float) -> bool:
	for man: Node3D in men:
		if not man.is_visible_in_tree() or not _unaware(man):
			continue
		if kit.driver.global_position.distance_to(man.global_position) < reach \
				and _off_his_face(man) < deg_to_rad(70.0):
			return true
	return false


func _lily() -> void:
	if not await _wait_objective("FIND LILY", 10.0):
		return
	var lily := run.get("lily") as Node3D
	var at := lily.global_position
	await _walk([Vector3(973.8, 0.0, -103.0), at + Vector3(0.6, 0.0, -0.9)] as Array[Vector3],
		"into the office, to Lily")
	if not await _press_when_offered("E  Kneel by her", 3.0):
		await _walk([at + Vector3(0.3, 0.0, -0.6)] as Array[Vector3], "closer to Lily")
		if not await _press_when_offered("E  Kneel by her", 3.0):
			_fail("no prompt to kneel by Lily (%s)" % _at())
			return
	await _through_cutscene("the office: the minder, the line", 5.0, 90.0)
	if not await _wait_objective("GET LILY OUT", 20.0):
		return
	await kit.until(func() -> bool: return bool(kit.van.get("occupied")), 10.0)
	await kit.seconds(2.0)
	if not await _drive(LILY_TO_THE_GATE, 7.0, "round on the apron and south to the service gate",
			false, 120.0):
		_fail("the way back to the gate with Lily (%s)" % _at())
		return
	await _drive(AT_THE_GATE, 3.0, "up to Maya at the gate", true, 30.0, 1.5)
	if not await _through_cutscene("the gate: Adrian", 6.0, 120.0):
		await _drive([Vector3(990.0, 0.0, -84.0)] as Array[Vector3], 2.0, "closer to the gate",
			true, 20.0, 1.0)
		if not await _through_cutscene("the gate: Adrian", 6.0, 120.0):
			_fail("no gate scene (%s)" % _at())
			return


func _the_end() -> void:
	if not await _wait_objective("HOLD YOUR FIRE", 20.0):
		return
	var adrian := run.get("adrian") as Node3D
	var encounter := run.get("encounter") as Node
	var tries := 0
	while _ok and tries < 4 and String(run.get("story")) == "standoff":
		tries += 1
		_log("the standoff: his rifle on Adrian")
		await kit.until(func() -> bool: return bool(adrian.get("drawn")) \
			or String(run.get("story")) != "standoff", 30.0)
		if bool(adrian.get("drawn")):
			await kit.until(func() -> bool: return not bool(encounter.get("fire_locked")), 1.0)
			kit.driver.call("aim_toward", adrian.global_position + Vector3.UP * 1.3)
			_input("left mouse (fire: he draws)")
			await kit.press("fire")
		await kit.until(func() -> bool: return String(run.get("story")) != "standoff", 6.0)
		if String(run.get("story")) == "standoff":
			_log("he fired first: again")
	await _through_cutscene("the fall", 6.0, 60.0)
	if not await _wait_objective("CALL HIM", 30.0):
		return
	await kit.seconds(1.5)
	await _press("answer_call", "T (call him: the number from the poster)")
	if not await _wait_objective("PUT THE GUN DOWN", 40.0):
		return
	await kit.seconds(1.5)
	await _press("interact", "E (put the gun down)")
	await _through_cutscene("the reunion: six months later", 8.0, 120.0)
	var epilogue: Node = null
	var looked := 0.0
	while epilogue == null and looked < 20.0:
		await physics_frame
		looked += 1.0 / Engine.physics_ticks_per_second
		epilogue = run.get("epilogue") as Node
	if epilogue == null:
		_fail("no epilogue")
		return
	_log("the epilogue")
	var driving := false
	var black := false
	var said: Array[String] = []
	var waited := 0.0
	while not bool(app.get("_on_title")) and waited < 600.0:
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
		if not is_instance_valid(epilogue):
			continue
		var road: Variant = epilogue.get("road_drive")
		var now := road != null and is_instance_valid(road) and not bool((road as Node).get("done"))
		if now != driving:
			driving = now
			if driving:
				_input("W held (the drive Lily was promised)")
				Input.action_press("accelerate")
			else:
				_input("W released")
				Input.action_release("accelerate")
		if not black and bool(epilogue.call("is_black")):
			black = true
			_log("the ending: absolute black")
		for text: String in epilogue.call("texts_now"):
			if not said.has(text):
				said.append(text)
				_log("the ending's words: %s" % text.replace("\n", " / "))
	Input.action_release("accelerate")
	if not bool(app.get("_on_title")):
		_fail("the title screen never came back after the ending")
		return
	_log("the title screen, after the ending")
	await kit.seconds(4.0)
	await _quit_by_keyboard()


## The title's menu by keyboard alone: Down until Quit has the focus, Enter (the game's own quit).
func _quit_by_keyboard() -> void:
	for step in range(8):
		var focus := root.gui_get_focus_owner()
		if focus != null and String(focus.name) == "Quit":
			break
		_input("Down arrow (the title's menu: %s)" % (String(focus.name) if focus != null
			else "no focus"))
		await kit.key(KEY_DOWN)
		await kit.frames(2)
		await kit.seconds(0.4)
	var focused := root.gui_get_focus_owner()
	if focused == null or String(focused.name) != "Quit":
		_fail("Quit never had the focus (%s)" % (String(focused.name) if focused != null
			else "none"))
		return
	await kit.seconds(1.0)
	_quitting = true
	_input("Enter (Quit)")
	await kit.key(KEY_ENTER)
	await kit.seconds(3.0)
	_quitting = false
	_fail("Enter on Quit did not close the game")


func _finalize() -> void:
	if _quitting and not _reported:
		_reported = true
		_log("the app quits (its own Quit, chosen by keyboard on the title)")
		_log("RESULT ok (%.1f s of game time)" % (Engine.get_physics_frames() / 60.0))
		print("RESULT ok")
