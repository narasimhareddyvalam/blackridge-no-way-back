extends Node
## The game's voices (C94; the author, 2026-12-20: "add ethan and maya voice from eleven labs";
## "where ever there are dialogues use a voice"). Each line the subtitles show is spoken in its
## speaker's voice, generated with ElevenLabs by tools/make_voices_elevenlabs.py and listed in
## voice_table.gd. Written for the game by Claude Code.
##
## One player for each speaker, so a new line cuts only that speaker's last one and two people can
## overlap the way people do. A line plays to its end when its subtitle clears early, since speech
## is not cut off mid-word; the voices pause with the game. A line with no voice (a stage direction)
## plays nothing.

const VoiceTable = preload("voice_table.gd")
const SPEAKERS: Array[String] = ["ETHAN", "MAYA", "ADRIAN", "LILY", "DOCK HAND", "FATHER",
	"RADIO", "MAN"]
const BUS := &"Master"

var _players: Dictionary = {}
var _lines: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	for speaker in SPEAKERS:
		var player := AudioStreamPlayer.new()
		player.name = speaker.capitalize().replace(" ", "") + "Voice"
		player.bus = BUS
		add_child(player)
		_players[speaker] = player


## The voice's file and length for a line, or an empty array when it has none.
static func entry(speaker: String, words: String) -> Array:
	var found: Variant = VoiceTable.LINES.get(speaker + "|" + words)
	return found if found is Array else []


## The seconds a line's voice lasts (0 when it has none).
static func seconds(speaker: String, words: String) -> float:
	var found := entry(speaker, words)
	return float(found[1]) if found.size() > 1 else 0.0


## Speaks a line in its speaker's voice; false when the line has no voice.
func say(speaker: String, words: String) -> bool:
	var found := entry(speaker, words)
	if found.is_empty() or not _players.has(speaker):
		return false
	var stream := load(String(found[0])) as AudioStream
	if stream == null:
		return false
	var player: AudioStreamPlayer = _players[speaker]
	player.stream = stream
	player.play()
	_lines[speaker] = words
	return true


## Stops every voice (a scene skipped or left).
func hush() -> void:
	for player: AudioStreamPlayer in _players.values():
		player.stop()
	_lines.clear()


## The words a speaker's voice is saying now ("" when silent).
func speaking(speaker: String) -> String:
	var player: AudioStreamPlayer = _players.get(speaker)
	if player == null or not player.playing:
		return ""
	return String(_lines.get(speaker, ""))


## The speaker's player (for the checks).
func player_for(speaker: String) -> AudioStreamPlayer:
	return _players.get(speaker)
