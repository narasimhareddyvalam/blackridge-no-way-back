extends Node

const SHELTER_DB := 14.0
const ROOT := "res://features/audio/first_drive/"
const MUSIC_DB := -13.0
const CALL_DUCK := -13.0
const DUCK_SECONDS := 0.6
const BREATH_DB := -11.0
const BREATH_IN := 1.5
const ENGINE_RUN_DOWN := 1.6
const TICKS := 12
const TICK_GAP := Vector2(0.5, 1.8)
const SKID_DB := -6.0
const SKID_FULL := 10.0
const TITLE_RAIN_DB := -7.0
## The sound's wiring through the van's body (rework Plan G, task 3; C80, the author: "the rain
## sound should be different when on foot, and when in the van"): the outside rain on its own bus,
## RAIN_BUS, its low-pass closed to SHUT_CUTOFF in the cab with the door and windows shut, open to
## OPEN_CUTOFF as they open and on foot; on foot the engine, the roof's drumming and the driver's
## door heard from the van itself (3D sounds at its engine bay, roof and door), the cab's own
## engine sound faded out; the starter's turn, the handbrake's ratchet, the door's latch and clunk.
const RAIN_BUS := "RainOutside"
const SHUT_CUTOFF := 750.0
const OPEN_CUTOFF := 20000.0
const FOLEY := "res://features/audio/foley/"
const ROOF_RAIN := "res://features/audio/life/tin_roof_rain.wav"
const ENGINE_BAY := Vector3(0.0, 0.8, -2.2)
const ROOF := Vector3(0.0, 2.6, 0.6)
const CAB_DOOR := Vector3(-0.95, 1.0, -0.9)
const INSIDE_RATE := 3.0
const OUTSIDE_ENGINE_DB := -4.0
const ROOF_RAIN_DB := -10.0
## The engine's revs, 0 at idle and 1 at the van's top speed in gear (the author, 2026-12-19: "yes
## fix the engine sound"): in D or R they follow the road speed; in N the engine turns free of the
## wheels (C92), so they follow the accelerator up to FREE_REVS and fall back to idle when it is let
## go, whatever the van's speed. They rise at REVS_UP and fall at REVS_DOWN a second, a free engine
## gaining faster than it runs down (Claude Code's values).
const FREE_REVS := 0.6
const REVS_UP := 2.5
const REVS_DOWN := 1.0
var vehicle: CharacterBody3D
var _engine: AudioStreamPlayer
var _revs := 0.0
var _rain: AudioStreamPlayer
var _cabin_rain: AudioStreamPlayer
var _tires: AudioStreamPlayer
var _skid: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _horn: AudioStreamPlayer
var _music: AudioStreamPlayer
var _click: AudioStreamPlayer
var _wiper: AudioStreamPlayer
var _window: AudioStreamPlayer
var _collision: AudioStreamPlayer
var _body_impact: AudioStreamPlayer
var _ring: AudioStreamPlayer
var _call_connect: AudioStreamPlayer
var _call_end: AudioStreamPlayer
var _breathing: AudioStreamPlayer
var _tick: AudioStreamPlayer
var _door_stay: AudioStreamPlayer
var _rear_open: AudioStreamPlayer
var _rear_close: AudioStreamPlayer
var _gear: AudioStreamPlayer
var _dome: AudioStreamPlayer
var _engine_off: AudioStreamPlayer
var _engine_level: float = 1.0
var _hush: float = 1.0
## How sheltered a place is from the rain, 0 outside to 1 under a roof (the transfer shed's,
## `shed_sounds.gd`, #302): the yard's rain falls away by SHELTER_DB at the camera under one.
var shelter := Callable()
var _breath: float = 0.0
var _ticks_left: int = 0
var _tick_wait: float = 0.0
var _rng := RandomNumberGenerator.new()
## How many times each of the wiring's sounds has played, by name (for the checks).
var played := {}
var _engine_outside: AudioStreamPlayer3D
var _roof_rain: AudioStreamPlayer3D
var _cab_door: AudioStreamPlayer3D
var _ignition: AudioStreamPlayer
var _handbrake: AudioStreamPlayer
var _door_open_sound: AudioStream
var _door_shut_sound: AudioStream
var _muffle: AudioEffectLowPassFilter
var _inside: float = 1.0
var _door_open: bool = false
var _pulled: bool = false
## On the title the rain is the open rain, whatever the van is doing.
var _title: bool = false


func configure(van: CharacterBody3D) -> void:
	vehicle = van
	_engine = _player("engine", "Vehicle", -15, true)
	_rain = _player("rain", "Ambience", -22, true)
	_cabin_rain = _player("cabin_rain", "Ambience", -5, true)
	_tires = _player("tires", "Vehicle", -60, true)
	_skid = _player("skid", "Vehicle", -60, true)
	_wind = _player("wind", "Ambience", -60, true)
	_horn = _player("horn", "Vehicle", -12, true)
	_horn.stop()
	_music = _player("music", "Music", MUSIC_DB, true)
	_click = _player("indicator_on", "Vehicle", -10)
	_wiper = _player("wiper", "Vehicle", -19)
	_window = _player("window", "Vehicle", -17)
	_collision = _player("collision", "Vehicle", -8)
	_body_impact = _player("impact_body", "Vehicle", -3)
	_ring = _player("phone_ring", "Vehicle", -14, true)
	_ring.stop()
	_call_connect = _player("call_connect", "Vehicle", -12)
	_call_end = _player("call_end", "Vehicle", -12)
	_breathing = _player("breathing", "Vehicle", BREATH_DB, true)
	_breathing.stop()
	_tick = _player("engine_tick", "Vehicle", -18)
	_door_stay = _player("door_stay", "Vehicle", -8)
	_rng.seed = 7
	_rain.bus = _rain_bus()
	_engine_outside = _on_van(_engine.stream, ENGINE_BAY, OUTSIDE_ENGINE_DB, "Vehicle", 3.0)
	_roof_rain = _on_van(_looped(load(ROOF_RAIN) as AudioStreamWAV), ROOF, ROOF_RAIN_DB,
		"Ambience", 2.5)
	_cab_door = _on_van(null, CAB_DOOR, -4.0, "Vehicle", 2.0)
	_door_open_sound = load(FOLEY + "cab_door_open.wav")
	_door_shut_sound = load(ROOT + "door_latch.wav")
	_ignition = _event(FOLEY + "ignition.wav", -6.0)
	_handbrake = _event(FOLEY + "handbrake.wav", -9.0)
	_rear_open = _event(FOLEY + "rear_door_open.wav", -8.0)
	_rear_close = _event(FOLEY + "rear_door_close.wav", -6.0)
	_gear = _event(FOLEY + "gear_shift.wav", -10.0)
	_dome = _event(FOLEY + "cabin_light_click.wav", -12.0)
	_engine_off = _event(FOLEY + "engine_off.wav", -14.0)
	vehicle.gear_changed.connect(func() -> void: _sound(_gear, "gear_shift"))
	vehicle.cabin_light_switched.connect(func() -> void: _sound(_dome, "cabin_light_click"))
	vehicle.engine_stopped.connect(func() -> void: _sound(_engine_off, "engine_off"))
	vehicle.engine_started.connect(func() -> void: _sound(_ignition, "ignition"))
	vehicle.indicator_clicked.connect(_indicator)
	vehicle.switch_operated.connect(func() -> void: _click.play())
	vehicle.wiper_swept.connect(func() -> void: _wiper.play())
	vehicle.window_operated.connect(func() -> void: _window.play())
	vehicle.collided.connect(_impact)
	vehicle.rear_door_sounded.connect(_door_sound)


## The rear doors as Ethan works them (C85): the handle's clunk and the hinge as one is let go,
## the slam as one shuts; the stay's knock as it catches one folded back, softer as he tugs one
## off it.
func _door_sound(kind: String) -> void:
	if kind == "release":
		_sound(_rear_open, "rear_door_open")
	elif kind == "latch":
		_sound(_rear_close, "rear_door_close")
	else:
		_door_stay.volume_db = -8.0 if kind == "stay" else -16.0
		_door_stay.play()


## The outside rain's bus (made once): sent to the ambience through its low-pass.
func _rain_bus() -> String:
	var index := AudioServer.get_bus_index(RAIN_BUS)
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, RAIN_BUS)
		AudioServer.set_bus_send(index, "Ambience")
		var muffle := AudioEffectLowPassFilter.new()
		muffle.cutoff_hz = OPEN_CUTOFF
		AudioServer.add_bus_effect(index, muffle)
	_muffle = AudioServer.get_bus_effect(index, 0) as AudioEffectLowPassFilter
	return RAIN_BUS


## The outside rain's low-pass just now, in hertz.
func rain_cutoff() -> float:
	return _muffle.cutoff_hz if _muffle != null else OPEN_CUTOFF


func _looped(source: AudioStreamWAV) -> AudioStreamWAV:
	var stream := source.duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	return stream


## A sound on the van at `at` (in its frame), falling off from `unit` metres; a looping `stream`
## plays from the start.
func _on_van(stream: AudioStream, at: Vector3, volume: float, bus: String,
		unit: float) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.bus = bus
	player.volume_db = volume
	player.unit_size = unit
	player.max_distance = 120.0
	vehicle.add_child(player)
	player.position = at
	if stream != null:
		player.play()
	return player


func _event(path: String, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load(path)
	player.bus = "Vehicle"
	player.volume_db = volume
	add_child(player)
	return player


func _sound(player: Node, name: String) -> void:
	player.call("play")
	played[name] = int(played.get(name, 0)) + 1


func _player(
	file: String, bus: String, volume: float, looping: bool = false
) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	var stream := load(ROOT + file + ".wav") as AudioStreamWAV
	if looping:
		stream = stream.duplicate()
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	player.stream = stream
	player.bus = bus
	player.volume_db = volume
	add_child(player)
	if looping:
		player.play()
	return player


func _process(delta: float) -> void:
	if not is_instance_valid(vehicle):
		return
	var door := clampf(vehicle.driver_door, 0.0, 1.0)
	var opening: float = maxf(vehicle.get_window_openness(), door) \
		if vehicle.occupied and not _title else 1.0
	var speed: float = absf(vehicle.speed) / vehicle.maximum_speed
	var hush := linear_to_db(maxf(_hush, 0.0001))
	_inside = move_toward(_inside, 1.0 if vehicle.occupied else 0.0, delta * INSIDE_RATE)
	var inside_db := linear_to_db(maxf(_inside, 0.0001))
	var outside_db := linear_to_db(maxf(1.0 - _inside, 0.0001))
	_engine_level = move_toward(_engine_level, 1.0 if vehicle.engine_on else 0.0,
		delta * ENGINE_RUN_DOWN)
	var revs: float = speed if int(vehicle.gear) != 0 else vehicle.throttle * FREE_REVS
	_revs = move_toward(_revs, revs, delta * (REVS_UP if revs > _revs else REVS_DOWN))
	_engine.pitch_scale = (0.78 + _revs * 1.05) * lerpf(0.6, 1.0, _engine_level)
	_engine.volume_db = -18.0 + _revs * 5.0 + opening * 3.0 \
		+ linear_to_db(maxf(_engine_level, 0.0001)) + hush + inside_db
	_engine_outside.pitch_scale = _engine.pitch_scale
	_engine_outside.volume_db = OUTSIDE_ENGINE_DB + linear_to_db(maxf(_engine_level, 0.0001)) \
		+ hush + outside_db
	_roof_rain.volume_db = ROOF_RAIN_DB + hush + outside_db
	_muffle.cutoff_hz = SHUT_CUTOFF * pow(OPEN_CUTOFF / SHUT_CUTOFF, opening)
	if door > 0.02 and not _door_open:
		_door_open = true
		_cab_door.stream = _door_open_sound
		_sound(_cab_door, "cab_door_open")
	elif door <= 0.001 and _door_open:
		_door_open = false
		_cab_door.stream = _door_shut_sound
		_sound(_cab_door, "cab_door_shut")
	var pulled: bool = vehicle.handbrake_pulled
	if pulled and not _pulled:
		_sound(_handbrake, "handbrake")
	_pulled = pulled
	var covered := 0.0
	var listener := get_viewport().get_camera_3d()
	if shelter.is_valid() and listener != null:
		covered = float(shelter.call(listener.global_position))
	_rain.volume_db = lerpf(-24.0, -7.0, opening) + hush - SHELTER_DB * covered
	_cabin_rain.volume_db = lerpf(-6.0, -28.0, opening) + hush
	_tires.volume_db = linear_to_db(maxf(0.0001, speed * 0.45)) + hush
	_skid.volume_db = (SKID_DB + linear_to_db(clampf(absf(vehicle.speed) / SKID_FULL, 0.05, 1.0))
		if skidding() else -60.0) + hush
	_wind.volume_db = linear_to_db(maxf(0.0001, speed * lerpf(0.03, 0.4, opening))) + hush
	if _breathing.playing:
		_breath = move_toward(_breath, 1.0, delta / BREATH_IN)
		_breathing.volume_db = BREATH_DB + linear_to_db(maxf(_breath * _hush, 0.0001))
	if _ticks_left > 0:
		_tick_wait -= delta
		if _tick_wait <= 0.0:
			_ticks_left -= 1
			_tick_wait = _rng.randf_range(TICK_GAP.x, TICK_GAP.y)
			_tick.pitch_scale = _rng.randf_range(0.9, 1.15)
			_tick.volume_db = _rng.randf_range(-24.0, -17.0) + hush
			_tick.play()
	if vehicle.horn_on and not _horn.playing:
		_horn.play()
	elif not vehicle.horn_on and _horn.playing:
		_horn.stop()


func skidding() -> bool:
	return vehicle.locked and vehicle.braking and absf(vehicle.speed) > 1.0


func body_impact() -> void:
	_body_impact.play()


func silence_music() -> void:
	_music.stop()


func ring() -> void:
	_ring.play()


func stop_ringing() -> void:
	_ring.stop()


func answer() -> void:
	_ring.stop()
	_call_connect.play()
	_duck(CALL_DUCK)


func hang_up() -> void:
	if _ring.playing:
		_ring.stop()
	else:
		_call_end.play()
	_duck(0.0)


func calling() -> bool:
	return _ring.playing


func music_level() -> float:
	return _music.volume_db - MUSIC_DB


func breathe() -> void:
	_breath = 0.0
	_breathing.volume_db = -80.0
	_breathing.play()


func breathing() -> bool:
	return _breathing.playing


func cool_down() -> void:
	_ticks_left = TICKS
	_tick_wait = 1.2


func fade_out(seconds: float) -> void:
	create_tween().tween_property(self, "_hush", 0.0, seconds)


func restore() -> void:
	_hush = 1.0
	_breathing.stop()
	_ticks_left = 0
	_music.volume_db = MUSIC_DB


func _duck(by: float) -> void:
	create_tween().tween_property(_music, "volume_db", MUSIC_DB + by, DUCK_SECONDS)


func play_music() -> void:
	if not _music.playing:
		_music.play()


func title_ambience(value: bool) -> void:
	_title = value
	if value and _muffle != null:
		_muffle.cutoff_hz = OPEN_CUTOFF
	var mode := Node.PROCESS_MODE_ALWAYS if value else Node.PROCESS_MODE_INHERIT
	_rain.process_mode = mode
	_music.process_mode = mode
	if value:
		_rain.volume_db = TITLE_RAIN_DB
		play_music()


func _indicator(high: bool) -> void:
	_click.stream = load(ROOT + ("indicator_on.wav" if high else "indicator_off.wav"))
	_click.play()


func _impact(strength: float) -> void:
	_collision.volume_db = clampf(-17.0 + strength, -17.0, -3.0)
	_collision.play()
