extends SceneTree
## Assignment 9's pins (CHANGE-BRIEF.md §5): what the guards do today, recorded before the
## behaviour tree replaces their decisions, so the change shows exactly which numbers moved. It
## changes no game code and calls no decision function: the game runs through its real loop at a
## pinned rate, Ethan acts by key presses (getting out, talking to Maya, aiming, firing) and is
## placed where a pin is about what a guard sees, as test_escape.gd and test_hangar.gd place him.
##
## P1 (Mission 2's round): with Ethan outside the compound, unseen, two patrol guards walk their
## rounds from the escape's start: their positions every second for 60 s, and the standing guard's
## facing. P2 (Mission 3's patrol): with Ethan in the van, Adrian's three men walk their rounds:
## positions every half second for 30 s. P3 (seen): Ethan stands 9 m in front of the apron man:
## the tick he turns alert, the tick he attacks, his first shot, and how many he fires in 5 s.
## P4 (heard): Ethan fires one round 30 m behind the east man, out of his sight: his state and
## position every half second for 15 s (he runs toward the shot, sees Ethan and attacks).
##
## AI_PIN_RECORD=1 prints today's values instead of checking them (how the constants below were
## taken, 2026-12-11, at 08efd03).

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
const OUTSIDE := Vector3(98.4, 0.02, 163.0)
const NEAR_M := 0.05
const TICKS := 1

const P1_ROUND := [
	Vector2(234.600, 133.400), Vector2(233.400, 134.600), Vector2(235.949, 133.675),
	Vector2(234.753, 134.854), Vector2(237.320, 133.954), Vector2(236.129, 135.112),
	Vector2(238.692, 134.233), Vector2(237.505, 135.370), Vector2(240.063, 134.512),
	Vector2(238.881, 135.628), Vector2(241.434, 134.792), Vector2(240.257, 135.886),
	Vector2(242.806, 135.071), Vector2(241.633, 136.144), Vector2(244.177, 135.351),
	Vector2(242.872, 136.376), Vector2(245.275, 135.574), Vector2(242.872, 136.376),
	Vector2(244.865, 136.254), Vector2(241.519, 136.341), Vector2(244.141, 137.452),
	Vector2(240.119, 136.306), Vector2(243.418, 138.650), Vector2(238.719, 136.270),
	Vector2(242.695, 139.849), Vector2(237.319, 136.235), Vector2(242.068, 140.887),
	Vector2(235.919, 136.199), Vector2(240.761, 140.892), Vector2(234.519, 136.164),
	Vector2(239.362, 140.896), Vector2(233.119, 136.129), Vector2(237.962, 140.901),
	Vector2(231.720, 136.094), Vector2(236.562, 140.905), Vector2(230.320, 136.058),
	Vector2(235.162, 140.910), Vector2(228.920, 136.023), Vector2(233.762, 140.915),
	Vector2(227.545, 136.039), Vector2(232.362, 140.919), Vector2(226.148, 136.124),
	Vector2(230.963, 140.924), Vector2(224.750, 136.209), Vector2(229.563, 140.928),
	Vector2(223.353, 136.294), Vector2(228.163, 140.933), Vector2(221.956, 136.379),
	Vector2(226.763, 140.938), Vector2(220.559, 136.464), Vector2(225.363, 140.942),
	Vector2(219.162, 136.550), Vector2(223.963, 140.947), Vector2(217.765, 136.635),
	Vector2(222.564, 140.951), Vector2(216.368, 136.721), Vector2(221.164, 140.956),
	Vector2(214.971, 136.806), Vector2(219.764, 140.960), Vector2(213.574, 136.892),
	Vector2(218.364, 140.965), Vector2(212.177, 136.978), Vector2(216.964, 140.970),
	Vector2(210.779, 137.063), Vector2(215.564, 140.974), Vector2(209.382, 137.149),
	Vector2(214.164, 140.979), Vector2(207.985, 137.234), Vector2(212.765, 140.983),
	Vector2(206.588, 137.320), Vector2(211.365, 140.988), Vector2(205.191, 137.406),
	Vector2(209.965, 140.993), Vector2(203.794, 137.491), Vector2(208.565, 140.998),
	Vector2(202.397, 137.577), Vector2(208.145, 140.999), Vector2(201.000, 137.662),
	Vector2(208.145, 140.999), Vector2(199.603, 137.748), Vector2(208.145, 140.999),
	Vector2(198.206, 137.833), Vector2(209.078, 140.999), Vector2(196.809, 137.919),
	Vector2(210.478, 140.999), Vector2(195.411, 138.005), Vector2(211.878, 140.999),
	Vector2(194.014, 138.090), Vector2(213.278, 140.999), Vector2(192.617, 138.176),
	Vector2(214.678, 140.999), Vector2(191.220, 138.261), Vector2(216.078, 140.999),
	Vector2(189.823, 138.347), Vector2(217.477, 140.999), Vector2(188.426, 138.433),
	Vector2(218.877, 140.999), Vector2(187.029, 138.518), Vector2(220.277, 140.999),
	Vector2(185.632, 138.604), Vector2(221.677, 140.999), Vector2(184.235, 138.689),
	Vector2(223.077, 140.999), Vector2(182.838, 138.775), Vector2(224.477, 140.999),
	Vector2(181.440, 138.860), Vector2(225.876, 140.999), Vector2(180.043, 138.946),
	Vector2(227.276, 140.999), Vector2(178.646, 139.032), Vector2(228.676, 140.999),
	Vector2(177.249, 139.117), Vector2(230.076, 140.999), Vector2(175.852, 139.203),
	Vector2(231.476, 140.999), Vector2(174.455, 139.288), Vector2(232.876, 140.999),
	Vector2(173.058, 139.374), Vector2(234.276, 140.999), Vector2(171.661, 139.460),
	Vector2(235.675, 140.999), Vector2(170.285, 139.491)
]
const P1_STANDING := [
	0.0000, 0.5480, 0.7853, 0.5626, 0.0103, -0.5480, -0.7853, -0.5626, -0.0103, 0.5480, 0.7853,
	0.5626, 0.0103, -0.5480, -0.7853, -0.5626, -0.0103, 0.5480, 0.7853, 0.5626, 0.0103, -0.5480,
	-0.7853, -0.5626, -0.0103, 0.5480, 0.7853, 0.5626, 0.0103, -0.5480, -0.7853, -0.5626, -0.0103,
	0.5480, 0.7853, 0.5626, 0.0103, -0.5480, -0.7853, -0.5626, -0.0103, 0.5480, 0.7853, 0.5626,
	0.0103, -0.5480, -0.7853, -0.5626, -0.0103, 0.5480, 0.7853, 0.5626, 0.0103, -0.5480, -0.7853,
	-0.5626, -0.0103, 0.5480, 0.7853, 0.5626, 0.0103
]
const P2_PATROL := [
	Vector2(968.000, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.000),
	Vector2(968.000, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.000),
	Vector2(968.000, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.000),
	Vector2(968.000, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.000),
	Vector2(968.000, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.000),
	Vector2(968.000, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.000),
	Vector2(967.324, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -117.677),
	Vector2(966.624, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -118.377),
	Vector2(965.925, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -118.703),
	Vector2(965.225, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -118.703),
	Vector2(964.526, -129.000), Vector2(925.000, -138.000), Vector2(981.000, -118.703),
	Vector2(963.827, -129.000), Vector2(925.630, -138.000), Vector2(981.000, -118.703),
	Vector2(963.127, -129.000), Vector2(926.329, -138.000), Vector2(981.000, -118.703),
	Vector2(962.428, -129.000), Vector2(927.028, -138.000), Vector2(981.000, -118.377),
	Vector2(961.728, -129.000), Vector2(927.728, -138.000), Vector2(981.000, -117.677),
	Vector2(961.029, -129.000), Vector2(928.427, -138.000), Vector2(981.000, -116.977),
	Vector2(960.329, -129.000), Vector2(929.127, -138.000), Vector2(981.000, -116.277),
	Vector2(959.630, -129.000), Vector2(929.826, -138.000), Vector2(981.000, -115.577),
	Vector2(958.930, -129.000), Vector2(930.526, -138.000), Vector2(981.000, -114.877),
	Vector2(958.231, -129.000), Vector2(931.225, -138.000), Vector2(981.000, -114.177),
	Vector2(957.531, -129.000), Vector2(931.925, -138.000), Vector2(981.000, -113.477),
	Vector2(956.832, -129.000), Vector2(932.624, -138.000), Vector2(981.000, -112.777),
	Vector2(956.132, -129.000), Vector2(933.324, -138.000), Vector2(981.000, -112.077),
	Vector2(955.433, -129.000), Vector2(934.023, -138.000), Vector2(981.000, -111.377),
	Vector2(954.734, -129.000), Vector2(934.723, -138.000), Vector2(981.000, -110.677),
	Vector2(954.034, -129.000), Vector2(935.422, -138.000), Vector2(981.000, -109.977),
	Vector2(953.335, -129.000), Vector2(936.121, -138.000), Vector2(981.000, -109.278),
	Vector2(952.635, -129.000), Vector2(936.821, -138.000), Vector2(981.000, -108.578),
	Vector2(952.285, -129.000), Vector2(937.520, -138.000), Vector2(981.000, -107.878),
	Vector2(952.285, -129.000), Vector2(938.220, -138.000), Vector2(981.000, -107.178),
	Vector2(952.285, -129.000), Vector2(938.919, -138.000), Vector2(981.000, -106.478),
	Vector2(952.285, -129.000), Vector2(939.619, -138.000), Vector2(981.000, -105.778),
	Vector2(952.285, -129.000), Vector2(940.318, -138.000), Vector2(981.000, -105.078),
	Vector2(952.589, -129.000), Vector2(941.018, -138.000), Vector2(981.000, -104.378),
	Vector2(953.288, -129.000), Vector2(941.717, -138.000), Vector2(981.000, -103.678),
	Vector2(953.987, -129.000), Vector2(942.417, -138.000), Vector2(981.000, -102.978),
	Vector2(954.687, -129.000), Vector2(943.116, -138.000), Vector2(981.000, -102.278),
	Vector2(955.386, -129.000), Vector2(943.816, -138.000), Vector2(981.000, -102.278),
	Vector2(956.086, -129.000), Vector2(944.515, -138.000), Vector2(981.000, -102.278),
	Vector2(956.785, -129.000), Vector2(945.214, -138.000), Vector2(981.000, -102.278),
	Vector2(957.485, -129.000), Vector2(945.914, -138.000), Vector2(981.000, -102.278),
	Vector2(958.184, -129.000), Vector2(946.613, -138.000), Vector2(981.000, -102.278),
	Vector2(958.884, -129.000), Vector2(947.313, -138.000), Vector2(981.000, -102.932),
	Vector2(959.583, -129.000), Vector2(948.012, -138.000), Vector2(981.000, -103.632),
	Vector2(960.283, -129.000), Vector2(948.712, -138.000), Vector2(981.000, -104.331),
	Vector2(960.982, -129.000), Vector2(949.411, -138.000), Vector2(981.000, -105.031),
	Vector2(961.682, -129.000), Vector2(950.111, -138.000), Vector2(981.000, -105.731),
	Vector2(962.381, -129.000), Vector2(950.810, -138.000), Vector2(981.000, -106.431),
	Vector2(963.080, -129.000), Vector2(951.510, -138.000), Vector2(981.000, -107.131),
	Vector2(963.780, -129.000), Vector2(952.209, -138.000), Vector2(981.000, -107.831),
	Vector2(964.479, -129.000), Vector2(952.909, -138.000), Vector2(981.000, -108.531),
	Vector2(965.179, -129.000), Vector2(953.608, -138.000), Vector2(981.000, -109.231),
	Vector2(965.878, -129.000), Vector2(954.307, -138.000), Vector2(981.000, -109.931),
	Vector2(966.578, -129.000), Vector2(955.007, -138.000), Vector2(981.000, -110.631),
	Vector2(967.277, -129.000), Vector2(955.706, -138.000), Vector2(981.000, -111.331),
	Vector2(967.977, -129.000), Vector2(956.406, -138.000), Vector2(981.000, -112.031),
	Vector2(968.676, -129.000), Vector2(957.105, -138.000), Vector2(981.000, -112.730),
	Vector2(969.376, -129.000), Vector2(957.805, -138.000), Vector2(981.000, -113.430),
	Vector2(970.075, -129.000), Vector2(958.504, -138.000), Vector2(981.000, -114.130),
	Vector2(970.775, -129.000), Vector2(959.204, -138.000), Vector2(981.000, -114.830),
	Vector2(971.474, -129.000), Vector2(959.903, -138.000), Vector2(981.000, -115.530)
]
const P3_ALERT := 1
const P3_ATTACK := 32
const P3_FIRST_SHOT := 74
const P3_SHOTS_5S := 4
const P4_STATES := [
	"chase", "chase", "chase", "chase", "chase", "chase", "chase", "chase", "attack", "attack",
	"attack", "attack", "attack", "attack", "attack", "attack", "attack", "attack", "attack",
	"attack", "attack", "attack", "attack", "attack", "attack", "attack", "attack", "attack",
	"attack", "attack", "attack"
]
const P4_PATH := [
	Vector2(981.000, -118.703), Vector2(980.954, -116.904), Vector2(980.908, -115.104),
	Vector2(980.863, -113.305), Vector2(980.833, -111.505), Vector2(980.845, -109.705),
	Vector2(980.858, -107.905), Vector2(980.871, -106.105), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965), Vector2(980.879, -104.965), Vector2(980.879, -104.965),
	Vector2(980.879, -104.965)
]

var _record := OS.get_environment("AI_PIN_RECORD") == "1"
var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	await _escape_pins()
	await _close_app()
	await _hangar_pins()
	_finish()


func _escape_pins() -> void:
	await _open_app(ESCAPE_SAVE)
	var escape := (_app.get("cargo") as Node).get("escape") as Node
	await _frames(30)
	await _press("interact")
	await _seconds(2.5)
	_place(OUTSIDE)
	escape.call("reset")
	var guards: Array = escape.get("guards")
	var round: Array = []
	var standing: Array = []
	for second in range(61):
		_place(OUTSIDE)
		for index in range(2):
			var at := (guards[index] as Node3D).global_position
			round.append(Vector2(at.x, at.z))
		standing.append((guards[2] as Node3D).rotation.y)
		await _frames(60)
	if _record:
		_print_vectors("P1_ROUND", round)
		_print_floats("P1_STANDING", standing)
		return
	_check(_near_all(round, P1_ROUND, NEAR_M), "P1: Mission 2's two patrol guards walk the same "
		+ "round as before, every second for 60 s (%s)" % _first_gap(round, P1_ROUND))
	_check(_near_all(standing, P1_STANDING, 0.01), "P1: the gate guard looks side to side as "
		+ "before (%s)" % _first_gap(standing, P1_STANDING))


func _hangar_pins() -> void:
	await _open_app(HANGAR_SAVE)
	var run := _app.get("run") as Node
	var encounter := run.get("encounter") as Node
	var guards: Array = encounter.get("guards")
	encounter.call("reset")
	var patrol: Array = []
	for half in range(61):
		for guard: Node3D in guards:
			patrol.append(Vector2(guard.global_position.x, guard.global_position.z))
		await _frames(30)
	await _arm(run, encounter)
	encounter.call("reset")
	await _frames(5)
	var seer := guards[1] as Node3D
	var ahead := -Vector3(seer.global_basis.z.x, 0.0, seer.global_basis.z.z).normalized()
	_place_ethan(seer.global_position + ahead * 9.0, seer.global_position)
	var alert := -1
	var attack := -1
	var first_shot := -1
	for tick in range(300):
		var state := String(seer.get("state"))
		if alert < 0 and state == "alert":
			alert = tick
		if attack < 0 and state == "attack":
			attack = tick
		if first_shot < 0 and int(seer.get("shots_fired")) > 0:
			first_shot = tick
		await physics_frame
	var shots := int(seer.get("shots_fired"))
	encounter.call("reset")
	await _frames(5)
	var hearer := guards[2] as Node3D
	var behind := Vector3(hearer.global_basis.z.x, 0.0, hearer.global_basis.z.z).normalized()
	_place_ethan(hearer.global_position + behind * 30.0, hearer.global_position + behind * 40.0)
	await _frames(5)
	Input.action_press("aim")
	await _ready_to_fire()
	_driver.call("aim_toward", _driver.global_position + Vector3(0.0, 30.0, -10.0))
	await _press("fire")
	Input.action_release("aim")
	var states: Array = []
	var path: Array = []
	for half in range(31):
		states.append(String(hearer.get("state")))
		path.append(Vector2(hearer.global_position.x, hearer.global_position.z))
		await _frames(30)
	if _record:
		_print_vectors("P2_PATROL", patrol)
		print("const P3_ALERT := %d\nconst P3_ATTACK := %d\nconst P3_FIRST_SHOT := %d"
			% [alert, attack, first_shot])
		print("const P3_SHOTS_5S := %d" % shots)
		print("const P4_STATES := %s" % JSON.stringify(states))
		_print_vectors("P4_PATH", path)
		return
	_check(_near_all(patrol, P2_PATROL, NEAR_M), "P2: Mission 3's three men walk the same rounds "
		+ "as before, every half second for 30 s (%s)" % _first_gap(patrol, P2_PATROL))
	_check(absi(alert - P3_ALERT) <= TICKS and absi(attack - P3_ATTACK) <= TICKS
		and absi(first_shot - P3_FIRST_SHOT) <= TICKS, ("P3: seen 9 m ahead, he turns alert at "
		+ "tick %d (%d), attacks at %d (%d), first shot at %d (%d)") % [alert, P3_ALERT, attack,
		P3_ATTACK, first_shot, P3_FIRST_SHOT])
	_check(shots == P3_SHOTS_5S, "P3: %d shots in 5 s (%d)" % [shots, P3_SHOTS_5S])
	_check(states == P4_STATES, "P4: after a shot he cannot see, his states every half second as "
		+ "before (%s, was %s)" % [states, P4_STATES])
	_check(_near_all(path, P4_PATH, NEAR_M), "P4: ... and his path as before (%s)"
		% _first_gap(path, P4_PATH))


## On foot by Maya, E: she hands him the rifle, as test_hangar.gd's H3 does it.
func _arm(run: Node, encounter: Node) -> void:
	await _press("interact")
	var waited := 0.0
	while (not bool(_driver.get("active")) or bool(_app.get("_boarding"))) and waited < 10.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(0.5)
	var maya := run.get("maya") as Node3D
	_place_ethan(maya.global_position + maya.global_basis.z * 1.4, maya.global_position)
	await _frames(20)
	await _press("interact")
	var gun := encounter.get("handgun") as Node
	waited = 0.0
	while not bool(gun.get("armed")) and waited < 30.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _frames(10)


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-ai-pins-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	if save == ESCAPE_SAVE:
		_start_escape_as_before()
	await _frames(20)
	_driver = _app.get("driver") as CharacterBody3D


func _close_app() -> void:
	_app.queue_free()
	await process_frame
	await process_frame
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)


func _place(at: Vector3) -> void:
	_driver.global_position = at
	_driver.velocity = Vector3.ZERO


func _place_ethan(at: Vector3, look: Vector3) -> void:
	var space := _driver.get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0,
		at + Vector3.DOWN * 5.0, 1))
	_driver.global_position = (hit["position"] as Vector3) if not hit.is_empty() else at
	_driver.velocity = Vector3.ZERO
	var facing := Vector3(look.x - at.x, 0.0, look.z - at.z).normalized()
	_driver.call("face", facing)
	_driver.call("look_toward", facing)


func _ready_to_fire() -> void:
	var waited := 0.0
	while not bool(_driver.call("can_fire")) and waited < 8.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _frames(5)


func _near_all(got: Array, want: Array, tolerance: float) -> bool:
	if got.size() != want.size():
		return false
	for index in range(got.size()):
		if _gap(got[index], want[index]) > tolerance:
			return false
	return true


func _first_gap(got: Array, want: Array) -> String:
	if got.size() != want.size():
		return "%d values, %d pinned" % [got.size(), want.size()]
	for index in range(got.size()):
		if _gap(got[index], want[index]) > NEAR_M:
			return "first differs at sample %d: %s, pinned %s" % [index, got[index], want[index]]
	return "all within tolerance"


func _gap(a: Variant, b: Variant) -> float:
	if a is Vector2:
		return (a as Vector2).distance_to(b as Vector2)
	return absf(float(a) - float(b))


func _print_vectors(label: String, values: Array) -> void:
	var parts := PackedStringArray()
	for value: Vector2 in values:
		parts.append("Vector2(%.3f, %.3f)" % [value.x, value.y])
	print("const %s := [%s]" % [label, ", ".join(parts)])


func _print_floats(label: String, values: Array) -> void:
	var parts := PackedStringArray()
	for value: float in values:
		parts.append("%.4f" % value)
	print("const %s := [%s]" % [label, ", ".join(parts)])


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _seconds(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	if _record:
		print("AI PINS RECORDED")
	else:
		print("AI PINS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
			_failures])
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(1 if _failures > 0 else 0)


## The escape as Assignment 9 met it (C73 moved its start after the keys and the warning): the
## mission brought there at once, Ethan still in the van at door 3, the van a trap again and the
## escape's own warning to come, so the guards' rules are tested as they were.
func _start_escape_as_before() -> void:
	var cargo := _app.get("cargo") as Node
	cargo.set("keys_handed_in", true)
	cargo.call("_begin_escape")
	var escape := cargo.get("escape") as Node
	escape.set("in_van_catch", true)
	escape.set("warned", false)
