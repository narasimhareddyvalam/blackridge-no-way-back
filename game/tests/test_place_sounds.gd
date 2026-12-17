extends SceneTree
## Rework Plan E, Part 3, task 1 (spec §9.4's "Life in it": sounds; G5): the places' sounds, each
## synthesized for its place, on the Ambience bus, playing where the place is.
## L1 the lumber yard: rain on the site office's corrugated iron roof, at its roof; looping.
## L2 the gas station: the shop's radio inside the store, and rain on the canopy, under its deck.
## L3 the depot, bay 2: a radio by the dock doors, looping; an unseen truck's reversing beeper in
##    the yard behind, in bursts (at least once in 60 s).
## L4 the wharf: the reefers' hum, by their row; looping.
## L5 the foghorn, over the water more than 300 m from the berth: at least once in 150 s, never
##    twice within 60 s.
## L6 no new player but the foghorn reaches past 45 m, so none carries to another place.

const OFFICE_ROOF := Vector3(552.0, 3.0, 117.5)
const STORE := Vector3(4.5, 1.5, 192.5)
const CANOPY := Vector3(15.0, 5.0, 181.0)
const DOCKS := Vector3(-30.0, 1.5, 112.5)
const DEPOT_PLOT := Rect2(-62.0, 72.0, 68.0, 58.0)
const REEFERS := Vector3(971.0, 1.5, 178.3)
const BERTH := Vector3(992.0, 0.0, 232.0)
const QUAY_X := 1000.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(600.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-place-sounds-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _frames(10)
	var roof := _player("OfficeRoofRain")
	_check(_loops_near(roof, OFFICE_ROOF, 4.0), "L1: rain on the lumber yard office's roof: %s"
		% _describe(roof))
	var radio := _player("StationRadio")
	var canopy := _player("CanopyRain")
	_check(_loops_near(radio, STORE, 6.0) and _loops_near(canopy, CANOPY, 6.0), ("L2: the gas "
		+ "station's radio: %s; rain on its canopy: %s") % [_describe(radio), _describe(canopy)])
	var depot := _player("DepotRadio")
	var beeper := _player("YardBeeper")
	var horn := _player("Foghorn")
	var beeps := 0
	var horns: Array[float] = []
	var was_beeping := false
	var was_sounding := false
	var time := 0.0
	while time < 150.0:
		if beeper != null and beeper.playing and not was_beeping:
			beeps += 1 if time < 60.0 else 0
		if horn != null and horn.playing and not was_sounding:
			horns.append(time)
		was_beeping = beeper != null and beeper.playing
		was_sounding = horn != null and horn.playing
		await physics_frame
		time += 1.0 / 60.0
	var in_yard := beeper != null and DEPOT_PLOT.has_point(Vector2(beeper.global_position.x,
		beeper.global_position.z)) and beeper.global_position.z > DOCKS.z + 6.0
	_check(_loops_near(depot, DOCKS, 16.0) and in_yard and beeps >= 1, ("L3: the depot's radio: "
		+ "%s; the reversing beeper behind the docks (%s), %d burst(s) in 60 s") % [
		_describe(depot), in_yard, beeps])
	var hum := _player("ReeferHum")
	_check(_loops_near(hum, REEFERS, 4.0), "L4: the reefers' hum: %s" % _describe(hum))
	var gaps_ok := true
	for index in range(1, horns.size()):
		gaps_ok = gaps_ok and horns[index] - horns[index - 1] >= 60.0
	var far := horn != null and horn.global_position.distance_to(BERTH) > 300.0 \
		and horn.global_position.x > QUAY_X
	_check(far and horns.size() >= 1 and gaps_ok, ("L5: the foghorn over the water (%s), sounded "
		+ "at %s s") % [far, horns])
	var reach := true
	var reaches: Array[String] = []
	for each: AudioStreamPlayer3D in [roof, radio, canopy, depot, beeper, hum]:
		if each == null:
			reach = false
			continue
		reaches.append("%s %.0f m" % [each.name, each.max_distance])
		reach = reach and each.max_distance > 0.0 and each.max_distance <= 45.0
	_check(reach, "L6: each new player's reach within its place: %s" % [reaches])
	_finish()


func _player(label: String) -> AudioStreamPlayer3D:
	var found := root.find_children(label, "AudioStreamPlayer3D", true, false)
	return found[0] as AudioStreamPlayer3D if not found.is_empty() else null


func _loops_near(player: AudioStreamPlayer3D, at: Vector3, within: float) -> bool:
	if player == null or not player.playing or player.bus != &"Ambience":
		return false
	var wav := player.stream as AudioStreamWAV
	return wav != null and wav.loop_mode == AudioStreamWAV.LOOP_FORWARD \
		and player.global_position.distance_to(at) < within


func _describe(player: AudioStreamPlayer3D) -> String:
	if player == null:
		return "missing"
	var wav := player.stream as AudioStreamWAV
	var at := player.global_position.snapped(Vector3.ONE * 0.1)
	return "at %s, playing %s, bus %s, loop %s" % [at, player.playing, player.bus,
		wav.loop_mode if wav != null else "none"]


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The places' sound checks finish within 600 s")
	_finish()


func _finish() -> void:
	print("PLACE SOUNDS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
