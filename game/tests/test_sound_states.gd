extends SceneTree
## Rework Plan G, task 3 (C80, the author: "i dont want to just hear rain in the game. the rain
## sound should be different when on foot, and when in the van. i need minute details like that
## alot"): the sound's wiring, in the game as a player plays it.
## S1 on foot in the rain the rain is open (its bus's low-pass wide open) and the cab's drumming far
##    below it; the van's roof drums beside him (a 3D sound on the van).
## S2 walking, his footsteps sound once a step, one foot then the other, on what he walks on: wet
##    ground out in the rain; under a roof, dry concrete; on the van, metal; a ground's own
##    `surface` where it has one.
## S3 getting in: the driver's door's latch as it opens and its clunk as it shuts (3D sounds at the
##    door); in the cab with the door shut, the roof's drumming is up and the outside rain low and
##    muffled (its low-pass far down); the starter turns as the engine starts.
## S4 in the cab: the handbrake's ratchet as it is pulled; the door opened lets the outside rain in
##    (the low-pass rises with it) and shut again closes it out.
## S5 out of the van with its engine running, the engine is heard from the van itself (a 3D sound at
##    its engine, the cab's own engine sound silent), falling off with distance: 30 m off it is at
##    least 15 dB below what it is 3 m off; the door shuts behind him with its clunk.
## S6 crouched, his steps still sound, softer (the final review: crouch-walking was silent).
## S7 back at the title the rain is the open rain again, even from inside the van.
## (S2 also wants his steps even, as a walk's are, and the feet taking turns through the stride,
## its first step out of a stand and its last into one aside: the final review heard them limp.)

const NEAR_DOOR := Vector3(-3.4, 0.0, 0.6)
const WALK_FACING := Vector3(1.0, 0.0, -0.37)
## Across the van's front, where the way round it to the driver's door runs (`test_on_foot.gd`).
const FRONT_FROM := Vector3(1.9, 0.0, -3.3)
const FRONT_TO := Vector3(-3.5, 0.0, -3.3)
const OPEN_CUTOFF := 15000.0
const SHUT_CUTOFF := 1200.0

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _audio: Node
var _scratch: String


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(150.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-sound-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_audio = _app.get("_audio")
	await process_frame
	(_app.get_node("DrivingHud") as CanvasLayer).resume_requested.emit()
	await _seconds(0.5)
	await _tap("interact")
	await _seconds(1.0)
	await _tap("interact")
	await _seconds(1.6)
	await _tap("interact")
	await _seconds(0.4)
	if _van.occupied:
		_check(false, "S1: the game starts with Ethan on foot: he is in the van")
		_finish()
		return
	_check_on_foot()
	await _check_steps()
	await _check_boarding()
	await _check_in_cab()
	await _check_engine_outside()
	_finish()


func _cutoff() -> float:
	return float(_audio.call("rain_cutoff")) if _audio.has_method("rain_cutoff") else -1.0


func _db(key: String) -> float:
	var player: Node = _audio.get(key)
	return float(player.get("volume_db")) if player != null else -80.0


func _played(name: String) -> int:
	var counts: Variant = _audio.get("played")
	return int((counts as Dictionary).get(name, 0)) if counts is Dictionary else 0


func _check_on_foot() -> void:
	var roof: AudioStreamPlayer3D = _audio.get("_roof_rain")
	var drums := roof != null and roof.playing and roof.get_parent() == _van \
		and roof.volume_db > -30.0
	_check(_cutoff() >= OPEN_CUTOFF and _db("_rain") > _db("_cabin_rain") + 12.0 and drums,
		("S1: on foot the rain is open (low-pass %.0f Hz), %.1f dB against the cab's %.1f; the "
		+ "van's roof drums beside him %s") % [_cutoff(), _db("_rain"), _db("_cabin_rain"),
		drums])


func _check_steps() -> void:
	var feet: Node = _driver.get_node_or_null("Footsteps")
	if feet == null:
		_check(false, "S2: Ethan has his footsteps: none")
		return
	_driver.global_position = _van.to_global(FRONT_FROM)
	var target := _van.to_global(FRONT_TO)
	var along := _flat(target - _driver.global_position).normalized()
	_driver.call("face", along)
	_driver.call("look_toward", along)
	await _seconds(0.5)
	var before := int(feet.get("steps"))
	Input.action_press("accelerate")
	for frame in range(180):
		_driver.call("look_toward", along)
		await physics_frame
	Input.action_release("accelerate")
	await _seconds(0.6)
	var steps := int(feet.get("steps")) - before
	var sides: Array = (feet.get("feet") as Array).slice(before)
	var times: Array = (feet.get("times") as Array).slice(before)
	var surfaces: Array = (feet.get("surfaces") as Array).slice(before)
	var alternate := true
	var hurried := 99.0
	var gaps: Array[float] = []
	for index in range(1, sides.size()):
		if index > 1 and index < sides.size() - 1:
			alternate = alternate and int(sides[index]) != int(sides[index - 1])
		hurried = minf(hurried, float(times[index]) - float(times[index - 1]))
		gaps.append(float(times[index]) - float(times[index - 1]))
	var steady := gaps.slice(1, gaps.size() - 1)
	steady.sort()
	var even: bool = not steady.is_empty() and float(steady[0]) > float(steady[-1]) * 0.7
	var wet := surfaces.all(func(surface: String) -> bool: return surface == "wet")
	var under_roof := String(feet.call("surface_under", Vector3.ZERO, null, 1.0))
	var on_van := String(feet.call("surface_under", _van.global_position, _van, 0.0))
	var marked := StaticBody3D.new()
	marked.set_meta("surface", "gravel")
	var own := String(feet.call("surface_under", Vector3.ZERO, marked, 0.0))
	marked.free()
	_check(steps >= 5 and steps <= 9 and alternate and hurried > 0.25 and even and wet
		and under_roof == "concrete" and on_van == "metal" and own == "gravel", ("S2: walking 3 s "
		+ "he stepped %d times, feet taking turns %s, never two within %.2f s, evenly %s (%s); out "
		+ "in the rain on %s; under a roof %s, on the van %s, on marked ground %s") % [steps,
		alternate, hurried, even, steady, surfaces, under_roof, on_van, own])
	var before_low := int(feet.get("steps"))
	Input.action_press("crouch")
	await _seconds(0.6)
	_driver.call("look_toward", along)
	Input.action_press("accelerate")
	for frame in range(150):
		_driver.call("look_toward", -along)
		await physics_frame
	Input.action_release("accelerate")
	var low_steps := int(feet.get("steps")) - before_low
	var last_side := int((feet.get("feet") as Array).back()) if low_steps > 0 else 0
	var player := feet.get_node_or_null("Step%d" % last_side) as AudioStreamPlayer3D
	var softer := player != null and player.volume_db < float(feet.get("LOUDNESS")) - 2.0
	Input.action_release("crouch")
	await _seconds(0.8)
	_check(low_steps >= 2 and softer, ("S6: crouched, 2.5 s of walking gave %d steps, the last %.1f dB "
		+ "(softer %s)") % [low_steps, player.volume_db if player != null else 0.0, softer])


func _check_boarding() -> void:
	_driver.global_position = _van.to_global(NEAR_DOOR)
	var along := _van.global_basis * WALK_FACING
	_driver.call("face", along)
	_driver.call("look_toward", along)
	await _seconds(0.4)
	var opened := _played("cab_door_open")
	var shut := _played("cab_door_shut")
	var started := _played("ignition")
	var engine_was := bool(_van.engine_on)
	await _tap("interact")
	var waited := 0.0
	while not _van.occupied and waited < 9.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(2.5)
	var door: AudioStreamPlayer3D = _audio.get("_cab_door")
	var at_door := door != null and door.get_parent() == _van
	var cut := _cutoff()
	_check(_van.occupied and _played("cab_door_open") > opened and _played("cab_door_shut") > shut
		and at_door and cut <= SHUT_CUTOFF and _db("_cabin_rain") > _db("_rain") + 10.0
		and (engine_was or _played("ignition") > started), ("S3: in the van %s; the door's latch "
		+ "opened %d, its clunk shut %d (at the door %s); door shut, the outside rain muffled to "
		+ "%.0f Hz and %.1f dB under the roof's drumming at %.1f; the starter turned %d (the "
		+ "engine already running %s)") % [_van.occupied, _played("cab_door_open") - opened,
		_played("cab_door_shut") - shut, at_door, cut, _db("_cabin_rain") - _db("_rain"),
		_db("_cabin_rain"), _played("ignition") - started, engine_was])


func _check_in_cab() -> void:
	var pulls := _played("handbrake")
	var opens := _played("cab_door_open")
	Input.action_press("handbrake")
	await _seconds(0.3)
	Input.action_release("handbrake")
	await _seconds(0.3)
	var shut_cut := _cutoff()
	_van.driver_door = 0.8
	await _seconds(0.6)
	var open_cut := _cutoff()
	var opened := _played("cab_door_open") - opens
	_van.driver_door = 0.0
	await _seconds(0.6)
	var closed_cut := _cutoff()
	_check(_played("handbrake") > pulls and open_cut > shut_cut * 4.0 and closed_cut <= SHUT_CUTOFF
		and opened > 0, ("S4: the handbrake's ratchet %d; the door opened the rain from %.0f Hz "
		+ "to %.0f Hz, shut it back to %.0f Hz") % [_played("handbrake") - pulls, shut_cut,
		open_cut, closed_cut])


func _check_engine_outside() -> void:
	if not _van.engine_on:
		_van.call("start_engine")
	var clunks := _played("cab_door_shut")
	await _tap("interact")
	var waited := 0.0
	while (_van.occupied or bool(_app.get("_boarding"))) and waited < 9.0:
		await physics_frame
		waited += 1.0 / 60.0
	await _seconds(1.0)
	var outside: AudioStreamPlayer3D = _audio.get("_engine_outside")
	var on_van := outside != null and outside.get_parent() == _van and outside.playing
	var near := _heard(outside, 3.0)
	var far := _heard(outside, 30.0)
	var shut_behind := _played("cab_door_shut") - clunks
	_check(not _van.occupied and _van.engine_on and on_van and _db("_engine") <= -60.0
		and outside.volume_db > -30.0 and near - far >= 15.0 and shut_behind == 1, ("S5: out of "
		+ "the van, its engine running %s, heard from the van %s (the cab's own %.0f dB); 3 m off "
		+ "%.1f dB, 30 m off %.1f dB; the door's clunk behind him %d") % [_van.engine_on, on_van,
		_db("_engine"), near, far, shut_behind])
	await _check_title_rain()


func _check_title_rain() -> void:
	_van.driver_door = 0.0
	_van.occupied = true
	await _seconds(0.5)
	var inside := _cutoff()
	_audio.call("title_ambience", true)
	await _seconds(0.5)
	var at_title := _cutoff()
	_audio.call("title_ambience", false)
	_check(inside <= SHUT_CUTOFF and at_title >= OPEN_CUTOFF, ("S7: in the cab the rain muffled "
		+ "to %.0f Hz; at the title it is open again, %.0f Hz") % [inside, at_title])


## What a 3D sound's own level and fall-off give at `distance` (Godot's inverse distance model).
func _heard(player: AudioStreamPlayer3D, distance: float) -> float:
	if player == null:
		return -80.0
	var falloff := 20.0 * log(player.unit_size / maxf(distance, player.unit_size)) / log(10.0)
	if player.attenuation_model == AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE:
		falloff *= 2.0
	return player.volume_db + falloff


func _flat(value: Vector3) -> Vector3:
	return Vector3(value.x, 0.0, value.z)


## A key pressed as the player presses it, through the input events.
func _tap(action: String) -> void:
	for pressed in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await physics_frame


func _seconds(duration: float) -> void:
	for frame in range(int(duration * 60.0)):
		await process_frame


func _timeout() -> void:
	_check(false, "The sound's checks finish within 150 s")
	_finish()


func _finish() -> void:
	for action in ["accelerate", "handbrake", "crouch"]:
		Input.action_release(action)
	DirAccess.remove_absolute(_scratch)
	print("SOUND STATES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
