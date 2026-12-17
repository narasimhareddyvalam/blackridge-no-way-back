extends AudioStreamPlayer3D
## A place's sound (rework Plan E part 3; spec §9.4's "Life in it"): one of the places' loops or
## one-shots (`game/features/audio/life/`) on the Ambience bus, silent past `max_distance`. A loop
## plays from the start; a one-shot plays every `every` seconds (a range, drawn by its own seeded
## draw), the first `first` seconds in, and says so (`sounded`). Paused with the game, as play is.

signal sounded

const AUDIO := "res://features/audio/life/"

var every := Vector2.ZERO
var _draw := RandomNumberGenerator.new()
var _wait := -1.0


## A place's sound named `label` under `parent`, at `at` in the world: its file in the places'
## audio, its level, unit size and reach; for a one-shot, how often it repeats (`repeat`), when it
## first plays and its draw's seed.
static func place(parent: Node, label: String, file: String, volume: float, at: Vector3,
		unit: float, reach: float, repeat := Vector2.ZERO, first := 0.0,
		draw_seed := 0) -> AudioStreamPlayer3D:
	var sound := (load("res://features/audio/life/place_sound.gd") as GDScript).new() \
		as AudioStreamPlayer3D
	sound.name = label
	sound.stream = load(AUDIO + file + ".wav") as AudioStream
	sound.volume_db = volume
	sound.bus = &"Ambience"
	sound.unit_size = unit
	sound.max_distance = reach
	sound.set("every", repeat)
	sound.call("_arm", first, draw_seed)
	parent.add_child(sound)
	sound.global_position = at
	return sound


func _arm(first: float, draw_seed: int) -> void:
	_draw.seed = draw_seed
	_wait = first if every != Vector2.ZERO else -1.0


func _ready() -> void:
	set_process(_wait >= 0.0)
	if every == Vector2.ZERO:
		play()


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		play()
		sounded.emit()
		_wait = _draw.randf_range(every.x, every.y)
