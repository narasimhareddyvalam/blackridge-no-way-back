extends SceneTree
## Lists every spoken line, as the game holds it (C94, the author's words of 2026-12-20: "add
## ethan and maya voice from eleven labs"; "where ever there are dialogues use a voice"). Written
## for the game by Claude Code.
##
## Each script under res://app and res://features is loaded and its constants are searched, nested
## arrays included, for a speaker's name followed by the words: ["MAYA", words] as the calls and the
## handovers hold them, [seconds, "ETHAN", words, ...] as the timed scenes do. Reading the constants
## (not the source text) gives the words exactly as the subtitle shows them, a line split over two
## source lines included. A timed line also records the seconds until the next line of its scene.
##
## Run from the repository root:
##     HOME=.scratch-home Godot --headless --path game --script "$PWD/tools/voices/list_lines.gd" \
##         -- <out.json>

const SPEAKERS: Array[String] = ["ETHAN", "MAYA", "ADRIAN", "LILY", "DOCK HAND", "FATHER",
	"RADIO", "MAN"]
const ROOTS: Array[String] = ["res://app", "res://features"]
## The voices' own folder holds the speakers' names as data, not lines.
const SKIP := "res://features/audio/voices"


func _initialize() -> void:
	var out_path := ""
	for arg in OS.get_cmdline_user_args():
		out_path = arg
	var found: Array = []
	for root in ROOTS:
		for path in _scripts(root):
			var script := load(path) as Script
			if script == null:
				continue
			var constants: Dictionary = script.get_script_constant_map()
			for key in constants:
				_search(constants[key], "%s:%s" % [path, key], found)
	var text := JSON.stringify(found, "\t")
	if out_path.is_empty():
		print(text)
	else:
		var file := FileAccess.open(out_path, FileAccess.WRITE)
		file.store_string(text)
		file.close()
	print("VOICE LINES: %d" % found.size())
	quit()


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


func _search(value: Variant, source: String, found: Array) -> void:
	if not value is Array:
		return
	var items: Array = value
	var alone := _line_at(items)
	if alone >= 0:
		found.append({"speaker": String(items[alone]), "words": String(items[alone + 1]),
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
		if at == 1 and (line[0] is float or line[0] is int):
			entry["at"] = float(line[0])
			if i + 1 < timed.size() and _line_at(timed[i + 1]) == 1:
				entry["slot"] = float(timed[i + 1][0]) - float(line[0])
			if line.size() > 3 and (line[3] is float or line[3] is int):
				entry["shown"] = float(line[3])
		found.append(entry)
	for item in items:
		if item is Array and _line_at(item) < 0:
			_search(item, source, found)


## Where the speaker's name stands in a line ([speaker, words] or [seconds, speaker, words, ...]),
## or -1 when the array is not a spoken line.
func _line_at(items: Array) -> int:
	for at in [0, 1]:
		if items.size() > at + 1 and items[at] is String and SPEAKERS.has(items[at]) \
				and items[at + 1] is String and not String(items[at + 1]).is_empty():
			return at
	return -1
