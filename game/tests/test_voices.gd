extends SceneTree
## The game's voices (C94; the author, 2026-12-20: "add ethan and maya voice from eleven labs";
## "where ever there are dialogues use a voice"). Every spoken line has its voice, generated with
## ElevenLabs by tools/make_voices_elevenlabs.py, and the subtitle that shows a line plays it.
##   V1 every spoken line in the game's scripts (read from the scripts' constants, as
##      tools/voices/list_lines.gd reads them) has a voice in voice_table.gd;
##   V2 each voice file loads, at least 0.3 s long and as long as the table says (within 0.05 s);
##   V3 the HUD's subtitle plays the line in its speaker's voice; the other speaker's next line
##      does not stop it; a line by anyone else (the man at the crossing) plays nothing;
##   V4 the voices pause with the game (their process mode: headless audio does not advance);
##   V5 a phone call gives each line at least its voice's length before the next;
##   V6 a timed scene's voiced line ends before its scene's next line starts (within 0.25 s);
##   V7 a caller's lines in a phone call (Maya's, the father's) are heard through the phone.

const DrivingHud = preload("res://features/ui/driving_hud/driving_hud.gd")
const VoicePlayer = preload("res://features/audio/voices/voice_player.gd")
const VoiceTable = preload("res://features/audio/voices/voice_table.gd")
const PhoneCall = preload("res://features/missions/night_freight/phone_call.gd")
const SPEAKERS: Array[String] = ["ETHAN", "MAYA", "ADRIAN", "LILY", "DOCK HAND", "FATHER",
	"RADIO", "MAN"]
const ROOTS: Array[String] = ["res://app", "res://features"]
## The voices' own folder holds the speakers' names as data, not lines.
const SKIP := "res://features/audio/voices"
const PHONE_SETS: Array[String] = ["MAYA_CALL", "MAYA_CHECK_IN", "MAYA_ROUTE", "MAYA_PLEASE",
	"CALL_LINES", "FATHER_ON_THE_LINE"]
const OVERLAP := 0.25

var _checks: int = 0
var _failures: int = 0
var _lines: Array = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	_collect()
	_check_coverage()
	_check_files()
	await _check_hud()
	_check_calls()
	_check_timed()
	_check_phone_marks()
	print("VOICES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)


func _check_coverage() -> void:
	var missing: Array[String] = []
	for line: Dictionary in _lines:
		if VoicePlayer.entry(line.speaker, line.words).is_empty():
			missing.append("%s: %s" % [line.speaker, line.words])
	_check(_lines.size() >= 60 and missing.is_empty(),
		"V1 all %d spoken lines have a voice (missing %d: %s)" % [_lines.size(),
		missing.size(), ", ".join(missing.slice(0, 3))])


func _check_files() -> void:
	var bad: Array[String] = []
	for key: String in VoiceTable.LINES:
		var found: Array = VoiceTable.LINES[key]
		var stream := load(String(found[0])) as AudioStream
		var length := stream.get_length() if stream != null else 0.0
		if stream == null or length < 0.3 or absf(length - float(found[1])) > 0.05:
			bad.append("%s (%.2f s against %.2f)" % [key, length, float(found[1])])
	_check(not VoiceTable.LINES.is_empty() and bad.is_empty(),
		"V2 each of %d voice files loads, 0.3 s or longer, its length as listed (bad: %s)" % [
		VoiceTable.LINES.size(), ", ".join(bad.slice(0, 3))])


func _check_hud() -> void:
	var hud := DrivingHud.new()
	root.add_child(hud)
	await _frames(3)
	var voices := hud.get_node_or_null("Voices")
	var maya := _first_line("MAYA")
	var ethan := _first_line("ETHAN")
	if voices == null or maya.is_empty() or ethan.is_empty():
		_check(false, "V3 the HUD has its voices (Voices node %s)" % [voices != null])
		_check(false, "V4 the voices pause with the game")
		hud.queue_free()
		return
	hud.call("show_subtitle", "MAYA", maya)
	await _frames(2)
	var maya_player: AudioStreamPlayer = voices.call("player_for", "MAYA")
	var maya_says := String(voices.call("speaking", "MAYA"))
	hud.call("show_subtitle", "ETHAN", ethan)
	await _frames(2)
	var ethan_says := String(voices.call("speaking", "ETHAN"))
	var maya_still := String(voices.call("speaking", "MAYA"))
	var ethan_player: AudioStreamPlayer = voices.call("player_for", "ETHAN")
	var before := ethan_player.get_playback_position()
	hud.call("show_subtitle", "", "The number from the poster. It rings once.")
	await _frames(2)
	var still := String(voices.call("speaking", "ETHAN"))
	_check(maya_says == maya and maya_player.stream != null and ethan_says == ethan
		and maya_still == maya and still == ethan,
		"V3 the subtitle plays each line in its speaker's voice (Maya \"%s\", then Ethan \"%s\""
		% [maya_says.left(24), ethan_says.left(24)]
		+ " with Maya still speaking: %s); a stage direction plays nothing (Ethan still: %s)" % [
		maya_still == maya, still == ethan])
	paused = true
	await _frames(3)
	var held := ethan_player.get_playback_position()
	await _frames(6)
	var after := ethan_player.get_playback_position()
	var pausable := not voices.can_process()
	paused = false
	_check(pausable and absf(after - held) < 0.001,
		"V4 the voices pause with the game (processing while paused: %s; position %.3f, then %.3f;"
		% [not pausable, held, after] + " %.3f before the pause)" % before)
	voices.call("hush")
	hud.queue_free()
	await _frames(2)


func _check_calls() -> void:
	var call := PhoneCall.new()
	var short: Array[String] = []
	var counted := 0
	if not call.has_method("line_time"):
		call.free()
		_check(false, "V5 the calls give each line its voice's length (no line_time)")
		return
	for line: Dictionary in _lines:
		if not _is_phone(line):
			continue
		counted += 1
		var voice := VoicePlayer.seconds(line.speaker, line.words)
		if float(call.call("line_time", line.speaker, line.words)) < voice:
			short.append(String(line.words).left(30))
	call.free()
	_check(counted >= 20 and short.is_empty(),
		"V5 the calls give each of %d lines its voice's length before the next (short: %s)" % [
		counted, ", ".join(short.slice(0, 3))])


func _check_timed() -> void:
	var long: Array[String] = []
	var counted := 0
	for line: Dictionary in _lines:
		if not line.has("slot"):
			continue
		counted += 1
		var voice := VoicePlayer.seconds(line.speaker, line.words)
		if voice > float(line.slot) + OVERLAP:
			long.append("%s (%.1f s in %.1f)" % [String(line.words).left(24), voice, line.slot])
	_check(counted >= 20 and long.is_empty(),
		"V6 each of %d timed lines ends before its scene's next line (too long: %s)" % [counted,
		", ".join(long.slice(0, 3))])


## A line said both on a call and face to face keeps one voice, the face-to-face one.
func _check_phone_marks() -> void:
	var wrong: Array[String] = []
	var counted := 0
	var on_call: Dictionary = {}
	for line: Dictionary in _lines:
		var key := "%s|%s" % [line.speaker, line.words]
		var phone: bool = line.speaker != "ETHAN" and _is_phone(line)
		on_call[key] = phone and bool(on_call.get(key, true))
	for key: String in on_call:
		var found: Variant = VoiceTable.LINES.get(key)
		if not found is Array or found.size() < 3:
			wrong.append(key.left(24))
			continue
		counted += 1 if on_call[key] else 0
		if bool(found[2]) != bool(on_call[key]):
			wrong.append(key.left(24))
	_check(counted >= 10 and wrong.is_empty(),
		"V7 the callers' %d phone lines, and only those, are heard through the phone (wrong: %s)" % [
		counted, ", ".join(wrong.slice(0, 3))])


func _is_phone(line: Dictionary) -> bool:
	return PHONE_SETS.has(String(line.source).get_slice(":", 2))


func _first_line(speaker: String) -> String:
	for line: Dictionary in _lines:
		if line.speaker == speaker and not VoicePlayer.entry(speaker, line.words).is_empty():
			return line.words
	return ""


func _frames(count: int) -> void:
	for frame in range(count):
		await process_frame


## Every line Ethan and Maya speak, read from the scripts' constants (tools/voices/list_lines.gd).
func _collect() -> void:
	for root_path in ROOTS:
		for path in _scripts(root_path):
			var script := load(path) as Script
			if script == null:
				continue
			var constants: Dictionary = script.get_script_constant_map()
			for key in constants:
				_search(constants[key], "%s:%s" % [path, key])


func _scripts(dir_path: String) -> Array[String]:
	var paths: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return paths
	for sub in dir.get_directories():
		if dir_path.path_join(sub) != SKIP:
			paths.append_array(_scripts(dir_path.path_join(sub)))
	for file in dir.get_files():
		if file.ends_with(".gd"):
			paths.append(dir_path.path_join(file))
	return paths


func _search(value: Variant, source: String) -> void:
	if not value is Array:
		return
	var items: Array = value
	var alone := _line_at(items)
	if alone >= 0:
		_lines.append({"speaker": String(items[alone]), "words": String(items[alone + 1]),
			"source": source})
		return
	var timed: Array = []
	for item in items:
		if item is Array and _line_at(item) >= 0:
			timed.append(item)
	for i in timed.size():
		var line: Array = timed[i]
		var at := _line_at(line)
		var entry := {"speaker": String(line[at]), "words": String(line[at + 1]),
			"source": source}
		if at == 1 and (line[0] is float or line[0] is int) and i + 1 < timed.size() \
				and _line_at(timed[i + 1]) == 1:
			entry["slot"] = float(timed[i + 1][0]) - float(line[0])
		_lines.append(entry)
	for item in items:
		if item is Array and _line_at(item) < 0:
			_search(item, source)


func _line_at(items: Array) -> int:
	for at in [0, 1]:
		if items.size() > at + 1 and items[at] is String and SPEAKERS.has(items[at]) \
				and items[at + 1] is String and not String(items[at + 1]).is_empty():
			return at
	return -1
