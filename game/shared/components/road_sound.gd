extends AudioStreamPlayer3D
## A vehicle heard on the wet road (C85, `life/vehicle_wet_road.wav`, generated with ElevenLabs): its
## engine and tyre spray from where it is, louder and a little higher as it goes faster, silent
## while it stands. It measures how far its vehicle moved each physics tick, so it serves however
## the vehicle is moved (driving itself, placed by a pursuer, or moved by a cutscene). The oncoming
## van and the black SUVs carry one.

const SOUND = preload("res://features/audio/life/vehicle_wet_road.wav")
## Below STILL metres a second it is silent; at FULL and above it is at its loudest.
const STILL := 0.5
const FULL := 14.0
const QUIET_DB := -18.0
const LOUD_DB := -4.0

## How fast its vehicle went over the last tick, metres a second (the tests read it).
var heard_speed := 0.0
var _last := Vector3.INF


func _ready() -> void:
	stream = SOUND
	bus = &"Ambience"
	unit_size = 6.0
	max_distance = 140.0
	volume_db = QUIET_DB


func _physics_process(delta: float) -> void:
	var at := global_position
	heard_speed = 0.0 if _last == Vector3.INF or delta <= 0.0 else at.distance_to(_last) / delta
	_last = at
	if heard_speed < STILL:
		if playing:
			stop()
		return
	var share := clampf(heard_speed / FULL, 0.0, 1.0)
	volume_db = lerpf(QUIET_DB, LOUD_DB, share)
	pitch_scale = lerpf(0.85, 1.15, share)
	if not playing:
		play()
