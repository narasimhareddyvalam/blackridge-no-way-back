extends SceneTree
## The second batch of sounds (C85, docs/superpowers/specs/2026-12-18-more-sounds-design.md; the
## author: "add another 50-60 more sound effects. make sure they are nice and professional"),
## generated with ElevenLabs by tools/make_sounds_elevenlabs.py (--new).
## M1 every sound of the batch loads.
## M2 the harbour's: the water lapping at three points along the quay wall near the sea, a fender
##    creaking now and then, the crane's machinery humming at its house, each high mast's ballast
##    buzzing at its foot, a container set down in the distance now and then, the fence rattling.
## M3 the airfield's: the windsock's fabric at the sock, the beacon's motor at the beacon, the wind
##    across the field, the fence rattling by the gate.
## M4 the valley's: the storm's thunder from two sides across the map now and then, a dog behind
##    the town, the forest along the ghat road and an owl, a storm drain, gutters spilling at the
##    compound's warehouses, the gas station's transformer.
## M5 the interiors' and gates': the office's fixtures buzzing, its fire door's bar and its coffee
##    machine when they happen; the yard's and compound's gates and keypad on their own sounds;
##    Maya's code at the airfield's service gate four beeps, the gate's motor while it moves.
## M6 the fight's: the M16's shot, the casings landing after it, the round's impact, the empty
##    click; the reload's magazine out, magazine in and charging handle at their frames; a man's
##    body striking the ground as he falls.
## M7 the menus': the pause menu's whoosh, a tick as the focus moves, a chime on a press, a click
##    going back.
## M8 the play screen's cues: a new objective's chime (not for the same one again), a text's tone,
##    a checkpoint saved; every failure handler cues the caught sting before its fade, and the
##    drive's completion the mission-complete sting (read from the app's source).
## M9 the van's: the gear, the cabin light, the engine switched off and the rear doors each their
##    own sound; a moving vehicle heard on the wet road, silent while it stands, and the oncoming
##    van and the black SUVs carrying it.
## M10 the cutscenes': the wrap slit and the crate levered open as the window's scene opens; the
##    tarp laid at the crossing (read from its source).
## M11 the ending's afternoon: birds, a mower, children, chimes, a screen door, a dog, on the Master
##    bus in the ending's own world, and gone at the black.
## Every world sound is on the Ambience bus (the ending's on Master), positional, its stream the
## batch's own file.

const AUDIO := "res://features/audio/"
const BATCH: Array[String] = [
	"combat/rifle_shot", "combat/rifle_shot_2", "combat/rifle_empty", "combat/rifle_mag_out",
	"combat/rifle_mag_in", "combat/rifle_charge", "combat/casing_drop",
	"combat/impact_concrete", "combat/impact_metal", "combat/takedown_struggle",
	"combat/body_fall", "ui/menu_move", "ui/menu_select", "ui/menu_back", "ui/pause_open",
	"ui/objective_chime", "ui/checkpoint_saved", "ui/mission_complete", "ui/caught_sting",
	"ui/text_message", "foley/gear_shift", "foley/cabin_light_click", "foley/rear_door_open",
	"foley/rear_door_close", "foley/engine_off", "life/vehicle_wet_road", "life/water_lapping",
	"life/fender_creak", "life/crane_hum", "life/sodium_buzz", "life/container_clank",
	"life/fence_rattle", "life/windsock_flutter", "life/beacon_motor", "life/airfield_wind",
	"life/thunder_distant", "life/thunder_distant_2", "life/dog_bark_distant",
	"life/gutter_drip", "life/drain_gurgle", "life/forest_night", "life/owl_hoot",
	"life/power_hum", "life/fluorescent_buzz", "life/coffee_machine", "scenes/fire_door_bar",
	"scenes/keypad_beep", "scenes/gate_motor", "scenes/crate_pry", "scenes/wrap_cut",
	"scenes/tarp_rustle", "life/birds_afternoon", "life/mower_distant", "life/kids_distant",
	"life/wind_chimes", "life/screen_door", "life/dog_bark_suburb"]
const QUAY_X := 1000.0
const SEA_LEVEL := -2.6
const CRANE_AT := Vector3(982.0, 0.0, 262.0)
const MASTS: Array[Vector3] = [Vector3(868.0, 0.0, 230.0), Vector3(930.0, 0.0, 230.0),
	Vector3(985.0, 0.0, 180.0), Vector3(985.0, 0.0, 290.0)]
const BEACON_AT := Vector3(960.0, 9.8, -122.0)

var _checks: int = 0
var _failures: int = 0
var _app: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(240.0, true, false, true).timeout.connect(_timeout)
	var loaded := 0
	var missing: Array[String] = []
	for name in BATCH:
		var stream := load(AUDIO + name + ".wav") as AudioStream
		if stream != null and stream.get_length() > 0.05:
			loaded += 1
		else:
			missing.append(name)
	_check(loaded == BATCH.size(), "M1: %d of %d sounds of the batch load (missing %s)" % [loaded,
		BATCH.size(), missing])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = OS.get_temp_dir().path_join(
		"blackridge-more-sounds-%d-%d.cfg" % [OS.get_process_id(), Time.get_ticks_usec()])
	root.add_child(_app)
	await process_frame
	(_app.get_node("DrivingHud") as CanvasLayer).resume_requested.emit()
	await _wait(0.5)
	var flats := _app.get_node("IndustrialLoop").get("harbour_flats") as Node3D
	var wharf := flats.get("waterfront") as Node3D if flats != null else null
	var field := flats.get("airfield") as Node3D if flats != null else null
	_check_harbour(wharf)
	_check_airfield(field)
	var loop := _app.get_node("IndustrialLoop") as Node3D
	_check_valley(loop)
	await _check_rooms(loop, field)
	await _check_fight(loop)
	await _check_menus()
	_check_cues()
	await _check_van()
	await _check_scenes()
	await _check_ending()
	_finish()


## The players under `root` whose names match `pattern`, on `bus`, playing one of `files`.
func _found(root: Node, pattern: String, files: Array, bus := &"Ambience") \
		-> Array[AudioStreamPlayer3D]:
	var found: Array[AudioStreamPlayer3D] = []
	if root == null:
		return found
	for node in root.find_children(pattern, "AudioStreamPlayer3D", true, false):
		var sound := node as AudioStreamPlayer3D
		if sound.stream != null and sound.bus == bus:
			for file: String in files:
				if sound.stream.resource_path == AUDIO + file + ".wav":
					found.append(sound)
	return found


func _count(owner: Object, name: String) -> int:
	var counts: Variant = owner.get("played") if owner != null else null
	return int((counts as Dictionary).get(name, 0)) if counts is Dictionary else 0


func _wait(seconds: float) -> void:
	for step in range(roundi(seconds * 60.0)):
		await physics_frame


func _check_valley(loop: Node3D) -> void:
	var thunder := _found(loop, "Thunder*", ["life/thunder_distant", "life/thunder_distant_2"])
	var far := 0
	for sound in thunder:
		if sound.max_distance >= 5000.0 and sound.get("every") != Vector2.ZERO:
			far += 1
	var dog := _found(loop, "DistantDog*", ["life/dog_bark_distant"])
	var forest := _found(loop, "ForestNight*", ["life/forest_night"])
	var owl := _found(loop, "Owl*", ["life/owl_hoot"])
	var drain := _found(loop, "DrainGurgle*", ["life/drain_gurgle"])
	var gutters := _found(loop, "GutterDrip*", ["life/gutter_drip"])
	var hum := _found(loop, "UtilityHum*", ["life/power_hum"])
	_check(far == 2 and dog.size() == 1 and forest.size() == 4 and owl.size() == 1
		and drain.size() == 1 and gutters.size() >= 2 and hum.size() == 1, ("M4: the valley: "
		+ "thunder from afar %d of 2, a dog %d, the forest %d of 4, an owl %d, a drain %d, gutters "
		+ "%d, the transformer %d") % [far, dog.size(), forest.size(), owl.size(), drain.size(),
		gutters.size(), hum.size()])


func _check_rooms(loop: Node3D, field: Node3D) -> void:
	var compound := loop.get("compound") as Node3D
	var office := compound.get("office_block") as Node3D if compound != null else null
	var buzz := _found(office, "FixtureBuzz*", ["life/fluorescent_buzz"])
	if office != null:
		office.call("open_fire_door")
		office.call("brew_coffee")
	var yard := loop.get("container_yard") as Node3D
	var yard_motor := yard.find_child("GateMotor", true, false) as AudioStreamPlayer3D \
		if yard != null else null
	var yard_beep := yard.find_child("KeypadBeep", true, false) as AudioStreamPlayer3D \
		if yard != null else null
	var gate_motor := compound.find_child("GateMotor", true, false) as AudioStreamPlayer3D \
		if compound != null else null
	var own := yard_motor != null and yard_motor.stream.resource_path == AUDIO \
		+ "scenes/gate_motor.wav" and yard_beep != null and yard_beep.stream.resource_path \
		== AUDIO + "scenes/keypad_beep.wav" and gate_motor != null \
		and gate_motor.stream.resource_path == AUDIO + "scenes/gate_motor.wav"
	if field != null:
		field.call("open_service")
	await _wait(1.2)
	_check(buzz.size() >= 3 and _count(office, "fire_door_bar") == 1
		and _count(office, "coffee_machine") == 1 and own and _count(field, "keypad_beep") == 4
		and _count(field, "gate_motor") >= 1, ("M5: the office's fixtures %d, its fire door %d, "
		+ "its coffee %d; the yard's and compound's gates and keypad on their own sounds (%s); "
		+ "Maya's code %d beeps of 4, the service gate's motor %d") % [buzz.size(),
		_count(office, "fire_door_bar"), _count(office, "coffee_machine"), own,
		_count(field, "keypad_beep"), _count(field, "gate_motor")])


func _check_fight(loop: Node3D) -> void:
	var gun := (load("res://features/weapons/pistol/handgun.gd") as GDScript).new() as Node3D
	_app.add_child(gun)
	await process_frame
	gun.set("armed", true)
	gun.set("magazine", 2)
	var hit: Dictionary = gun.call("pull", Vector3(-40.0, 6.0, 128.0), Vector3(-40.0, -6.0, 128.0),
		[] as Array[RID])
	await _wait(0.5)
	gun.set("magazine", 0)
	gun.call("pull", Vector3(-40.0, 6.0, 128.0), Vector3(-40.0, -6.0, 128.0), [] as Array[RID])
	var impacts := _count(gun, "impact_concrete") + _count(gun, "impact_metal")
	var driver := _app.get("driver") as Node
	var carry := driver.get("_rifle") as Node if driver != null else null
	var at := {}
	if carry != null and carry.get("rifle") != null:
		carry.set("_reload_cue", 0)
		for frame in range(100):
			carry.call("_reload_sounds", float(frame))
			for name in ["rifle_mag_out", "rifle_mag_in", "rifle_charge"]:
				if not at.has(name) and _count(carry, name) > 0:
					at[name] = frame
	var guard := (load("res://features/characters/syndicate_man/armed_guard.gd") as GDScript) \
		.new() as Node3D
	_app.add_child(guard)
	guard.set("target", driver)
	guard.set("target_active", func() -> bool: return false)
	var points: Array[Vector3] = [Vector3(-36.0, 0.0, 128.0), Vector3(-36.0, 0.0, 132.0)]
	guard.call("setup", Transform3D(Basis.IDENTITY, Vector3(-36.0, 0.0, 128.0)), points)
	await physics_frame
	guard.call("taken_down")
	await _wait(1.0)
	_check(_count(gun, "rifle_shot") == 1 and _count(gun, "casing_drop") == 1
		and (hit.is_empty() or impacts == 1) and _count(gun, "rifle_empty") == 1
		and at.get("rifle_mag_out", -1) == 14 and at.get("rifle_mag_in", -1) == 47
		and at.get("rifle_charge", -1) == 65 and _count(guard, "body_fall") == 1, ("M6: the M16's "
		+ "shot %d, casings %d, the impact %d (hit %s), the empty click %d; the reload's sounds at "
		+ "frames %s (out 14, in 47, the handle 65); the fallen man's thud %d") % [
		_count(gun, "rifle_shot"), _count(gun, "casing_drop"), impacts, not hit.is_empty(),
		_count(gun, "rifle_empty"), at, _count(guard, "body_fall")])
	gun.queue_free()
	guard.queue_free()


func _check_menus() -> void:
	var hud := _app.get_node("DrivingHud")
	var menu := hud.get("menu") as Control
	menu.call("show_pause", "LAST RUN", "TEST", "", "", "")
	await _wait(0.2)
	var buttons := menu.find_children("*", "Button", true, false).filter(
		func(node: Node) -> bool: return (node as Control).is_visible_in_tree())
	if buttons.size() >= 2:
		(buttons[1] as Control).grab_focus()
	await process_frame
	var settings: Button = null
	for node in buttons:
		if String((node as Button).text).to_upper().contains("SETTINGS"):
			settings = node
	if settings != null:
		settings.pressed.emit()
	await _wait(0.2)
	menu.call("back")
	await process_frame
	_check(_count(menu, "pause_open") == 1 and _count(menu, "menu_move") >= 1
		and _count(menu, "menu_select") >= 1 and _count(menu, "menu_back") == 1, ("M7: the "
		+ "pause menu's whoosh %d, focus ticks %d, presses %d, back %d") % [
		_count(menu, "pause_open"), _count(menu, "menu_move"), _count(menu, "menu_select"),
		_count(menu, "menu_back")])
	menu.call("close")


func _check_cues() -> void:
	var hud := _app.get_node("DrivingHud")
	var before := _count(hud, "objective_chime")
	hud.call("set_objective", "A NEW OBJECTIVE FOR THE TEST", "")
	hud.call("set_objective", "A NEW OBJECTIVE FOR THE TEST", "")
	var chimes := _count(hud, "objective_chime") - before
	hud.call("show_text_message", "MAYA", "Test.")
	var route := _app.get("route") as Object
	if route != null:
		route.emit_signal("checkpoint_saved")
	var source := FileAccess.get_file_as_string("res://app/first_drive.gd")
	var failures := 0
	for handler in ["_caught_escaping() -> void:", "_down_in_chase() -> void:",
			"_intercept_failed(words: String) -> void:", "_lost_in_hangar(heard: bool) -> void:",
			"_lost_standoff() -> void:", "_caught_in_ambush() -> void:"]:
		if source.contains("func %s\n\thud.cue(\"caught_sting\")" % handler):
			failures += 1
	var complete := source.contains(
		"func _drive_completed() -> void:\n\thud.cue(\"mission_complete\")")
	_check(chimes == 1 and _count(hud, "text_message") >= 1 and _count(hud, "checkpoint_saved")
		>= 1 and failures == 6 and complete, ("M8: a new objective chimes %d time(s) when set "
		+ "twice, a text's tone %d, a checkpoint %d; failure handlers cueing the sting %d of 6, "
		+ "the drive's completion its sting (%s)") % [chimes, _count(hud, "text_message"),
		_count(hud, "checkpoint_saved"), failures, complete])


func _check_van() -> void:
	var van := _app.get_node("FreightVan")
	var audio := _app.get("_audio") as Object
	van.emit_signal("gear_changed")
	van.emit_signal("cabin_light_switched")
	van.emit_signal("rear_door_sounded", "release")
	van.emit_signal("rear_door_sounded", "latch")
	var running := bool(van.get("engine_on"))
	var offs := _count(audio, "engine_off")
	van.set("engine_on", true)
	van.call("switch_off")
	var stopped := _count(audio, "engine_off") - offs
	van.set("engine_on", running)
	var holder := Node3D.new()
	_app.add_child(holder)
	var road := (load("res://shared/components/road_sound.gd") as GDScript).new() \
		as AudioStreamPlayer3D
	holder.add_child(road)
	for step in range(20):
		holder.position += Vector3(0.2, 0.0, 0.0)
		await physics_frame
	var moving := road.playing
	for step in range(5):
		await physics_frame
	var standing := not road.playing
	var suv := (load("res://features/vehicles/scripted_suv/scripted_suv.gd") as GDScript).new() \
		as Node3D
	_app.add_child(suv)
	await process_frame
	var carried := suv.find_child("RoadSound", true, false) != null
	var oncoming := FileAccess.get_file_as_string(
		"res://features/vehicles/oncoming_van/oncoming_van.gd").contains("RoadSound.new()")
	_check(_count(audio, "gear_shift") == 1 and _count(audio, "cabin_light_click") == 1
		and _count(audio, "rear_door_open") == 1 and _count(audio, "rear_door_close") == 1
		and stopped == 1 and moving and standing and carried and oncoming,
		("M9: the gear %d, the cabin light %d, the rear doors %d and %d, the engine off %d; a "
		+ "vehicle heard moving (%s) and silent standing (%s); the SUVs carry it (%s), the "
		+ "oncoming van too (%s)") % [_count(audio, "gear_shift"),
		_count(audio, "cabin_light_click"), _count(audio, "rear_door_open"),
		_count(audio, "rear_door_close"), stopped, moving, standing, carried,
		oncoming])
	holder.queue_free()
	suv.queue_free()


func _check_scenes() -> void:
	var window := (load("res://features/missions/the_wrong_cargo/window_scene.gd") as GDScript) \
		.new() as Node3D
	_app.add_child(window)
	window.call("follow")
	await _wait(1.5)
	var cleanup := FileAccess.get_file_as_string(
		"res://features/missions/night_freight/crossing_cleanup.gd")
	var tarp := cleanup.contains("_cover()\n\t\tvar rustle := AudioStreamPlayer3D.new()")
	_check(_count(window, "wrap_cut") == 1 and _count(window, "crate_pry") == 1 and tarp,
		("M10: the window's scene: the wrap %d, the crate %d; the crossing's tarp laid with its "
		+ "sound (%s)") % [_count(window, "wrap_cut"), _count(window, "crate_pry"), tarp])
	window.queue_free()


func _check_ending() -> void:
	var epilogue := (load("res://features/missions/last_run/epilogue.gd") as GDScript).new() \
		as Node
	root.add_child(epilogue)
	epilogue.call("play", Vector2i(640, 360))
	epilogue.set_process(false)
	await process_frame
	var world := epilogue.get("world") as Node
	var afternoon := _found(world, "*", ["life/birds_afternoon", "life/mower_distant",
		"life/kids_distant", "life/wind_chimes", "life/screen_door", "life/dog_bark_suburb"],
		&"Master")
	epilogue.set("_clock", float(epilogue.get("BLACK_AT")))
	epilogue.call("_process", 0.02)
	await process_frame
	await process_frame
	var left := _found(world, "*", ["life/birds_afternoon", "life/mower_distant",
		"life/kids_distant", "life/wind_chimes", "life/screen_door", "life/dog_bark_suburb"],
		&"Master")
	_check(afternoon.size() == 6 and left.is_empty(), ("M11: the ending's afternoon sounds %d of "
		+ "6 on the Master bus in its own world, %d left at the black") % [afternoon.size(),
		left.size()])
	epilogue.call("_end")


## The world sounds named `label` under `parent` (Godot numbers repeated names: Name, Name2...).
func _placed(parent: Node, label: String, file: String) -> Array[AudioStreamPlayer3D]:
	var found: Array[AudioStreamPlayer3D] = []
	if parent == null:
		return found
	for child in parent.get_children():
		var sound := child as AudioStreamPlayer3D
		if sound != null and String(sound.name).begins_with(label) and sound.stream != null \
				and sound.stream.resource_path == AUDIO + "life/" + file + ".wav" \
				and sound.bus == &"Ambience":
			found.append(sound)
	return found


func _check_harbour(wharf: Node3D) -> void:
	var water := _placed(wharf, "WaterLapping", "water_lapping")
	var at_quay := 0
	for sound in water:
		var at := sound.global_position
		if absf(at.x - QUAY_X) < 2.0 and at.y < 0.0 and at.y > SEA_LEVEL - 0.5:
			at_quay += 1
	var fender := _placed(wharf, "FenderCreak", "fender_creak")
	var crane := _placed(wharf, "CraneHum", "crane_hum")
	var buzz := _placed(wharf, "MastBuzz", "sodium_buzz")
	var at_masts := 0
	for mast in MASTS:
		for sound in buzz:
			if Vector2(sound.global_position.x, sound.global_position.z).distance_to(Vector2(
					mast.x, mast.z)) < 1.0 and sound.max_distance <= 12.0:
				at_masts += 1
				break
	var clank := _placed(wharf, "ContainerClank", "container_clank")
	var rattle := _placed(wharf, "FenceRattle", "fence_rattle")
	var now_and_then: bool = not fender.is_empty() and fender[0].get("every") != Vector2.ZERO \
		and not clank.is_empty() and clank[0].get("every") != Vector2.ZERO \
		and not rattle.is_empty() and rattle[0].get("every") != Vector2.ZERO
	_check(at_quay == 3 and fender.size() == 1 and crane.size() == 1 and crane[0]
		.global_position.distance_to(CRANE_AT) < 10.0 and at_masts == MASTS.size()
		and clank.size() == 1 and rattle.size() == 1 and now_and_then, ("M2: the harbour: water "
		+ "at the quay %d of 3, a fender %d, the crane's hum %d, the masts' ballasts %d of %d, a "
		+ "container clank %d, the fence %d, the one-shots repeating (%s)") % [at_quay,
		fender.size(), crane.size(), at_masts, MASTS.size(), clank.size(), rattle.size(),
		now_and_then])


func _check_airfield(field: Node3D) -> void:
	var sock := field.get("windsock") as Node3D if field != null else null
	var flutter := _placed(field, "WindsockFlutter", "windsock_flutter")
	var motor := _placed(field, "BeaconMotor", "beacon_motor")
	var wind := _placed(field, "FieldWind", "airfield_wind")
	var rattle := _placed(field, "FenceRattle", "fence_rattle")
	var by_sock := sock != null and flutter.size() == 1 and flutter[0].global_position \
		.distance_to(sock.global_position) < 6.0
	var by_beacon := motor.size() == 1 and motor[0].global_position.distance_to(BEACON_AT) < 1.0
	_check(by_sock and by_beacon and wind.size() == 1 and wind[0].max_distance >= 200.0
		and rattle.size() == 1, ("M3: the airfield: the windsock's flutter at the sock (%s), the "
		+ "beacon's motor at the beacon (%s), the field's wind %d, the fence %d") % [by_sock,
		by_beacon, wind.size(), rattle.size()])


func _timeout() -> void:
	print("FAIL: test timed out")
	_failures += 1
	_finish()


func _finish() -> void:
	print("MORE SOUNDS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
