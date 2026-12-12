extends SceneTree
## Assignment 9's structure checks (CHANGE-BRIEF.md §7.2, F4 to F6, and CLAUDE.md's "One
## authority"): read from the source, not from a running game, so they say what the code may do,
## never that it does it (the behaviour tests do that).
## T1 (F4): no guard, tree node, meter or debug-view script emits a mission's signal or changes
##   Ethan's health: the only signal any of them emits is the armed man's `fired_at` (his report
##   of a shot, which hangar_encounter.gd turns into damage), and none names the escape or the
##   encounter. The escape's catch is emitted in escape.gd.
## T2 (F4): no guard, tree node, meter or debug-view script moves Ethan, sets his velocity or
##   calls one of his methods.
## T3 (R17): the debug view writes nothing to a guard: no `set(`, `call(` or assignment through a
##   guard, and it never calls `sees` (a ray) or draws from a random generator. (It calls the
##   app's `guards_source` to get the list.)
## T4 (F5): no Godot 3 name in any of these scripts.
## T5 (F6): no global random call (`randi`, `randf`, `randomize`) in a guard or tree script;
##   the men draw from their own seeded generator.
## T6: the tree nodes know nothing of the game: no node paths, no scene tree, no guard names.

const TREE := ["res://shared/ai/behaviour_tree/bt_node.gd",
	"res://shared/ai/behaviour_tree/selector.gd", "res://shared/ai/behaviour_tree/sequence.gd",
	"res://shared/ai/behaviour_tree/condition.gd", "res://shared/ai/behaviour_tree/action.gd",
	"res://shared/ai/behaviour_tree/wait.gd", "res://shared/ai/suspicion_meter.gd"]
const GUARDS := ["res://features/characters/patrol_guard/patrol_guard.gd",
	"res://features/characters/syndicate_man/armed_guard.gd"]
const VIEW := "res://features/ui/ai_debug/ai_debug_view.gd"
const GODOT_3 := ["deg2rad", "rad2deg", "PoolVector", "PoolString", "PoolInt", "PoolReal",
	"yield(", "rand_range", "stepify", "instance()", "KinematicBody", "Spatial", "playback_speed",
	".translation", "export var", "onready var", "connect(\"", "is_network_master"]

var _checks := 0
var _failures := 0


func _initialize() -> void:
	var sources := {}
	for path: String in TREE + GUARDS + [VIEW]:
		sources[path] = _code(path)
	var everything: Array = TREE + GUARDS + [VIEW]
	var emits: Array = []
	var emit_pattern := RegEx.create_from_string("(\\w+)\\.emit\\(")
	for path: String in everything:
		for found in emit_pattern.search_all(sources[path]):
			if found.get_string(1) != "fired_at":
				emits.append("%s in %s" % [found.get_string(1), path.get_file()])
		for word in ["escape", "encounter", "hurt(", "caught"]:
			if (sources[path] as String).contains(word):
				emits.append("%s in %s" % [word, path.get_file()])
	var escape_catches := _code("res://features/missions/the_wrong_cargo/escape.gd").contains(
		"caught.emit")
	_check(emits.is_empty() and escape_catches, ("T1: the AI's scripts emit no mission signal and "
		+ "change no health (%s); the escape's catch is emitted in escape.gd (%s)") % [
		"only fired_at" if emits.is_empty() else emits, escape_catches])
	var movers: Array = []
	for path: String in everything:
		for word in ["target.global_position =", "target.velocity =", "target.call(",
				"target.set(", "driver"]:
			if (sources[path] as String).contains(word):
				movers.append("%s in %s" % [word, path.get_file()])
	_check(movers.is_empty(), "T2: no guard, tree, meter or view script moves or drives Ethan "
		+ "(%s)" % ("none" if movers.is_empty() else movers))
	var view: String = sources[VIEW]
	var writes: Array = []
	for word in ["guard.set(", "guard.call(", "guard.global_position =", "guard.rotation =",
			"sees(", "randf", "randi", "_rng", "tick("]:
		if view.contains(word):
			writes.append(word)
	_check(writes.is_empty(), "T3: the debug view only reads the guards (%s)" % (
		"no write, ray or random draw" if writes.is_empty() else "found %s" % [writes]))
	var old: Array = []
	for path: String in everything:
		for name: String in GODOT_3:
			if (sources[path] as String).contains(name):
				old.append("%s in %s" % [name, path.get_file()])
	_check(old.is_empty(), "T4: no Godot 3 name in the AI's scripts (%s)" % ("none" if
		old.is_empty() else old))
	var global_random: Array = []
	var pattern := RegEx.create_from_string("(?<![\\w.])(randi|randf|randomize|randi_range|"
		+ "randf_range)\\(")
	for path: String in TREE + GUARDS:
		if pattern.search(sources[path]) != null:
			global_random.append(path.get_file())
	_check(global_random.is_empty(), "T5: no global random call in a guard or tree script (%s)"
		% ("none" if global_random.is_empty() else global_random))
	var knowing: Array = []
	for path: String in TREE:
		for word in ["get_node", "get_tree", "$", "Ethan", "guard", "escape", "hangar"]:
			if (sources[path] as String).contains(word):
				knowing.append("%s in %s" % [word, path.get_file()])
	_check(knowing.is_empty(), "T6: the tree nodes and the meter know nothing of the game (%s)"
		% ("nothing found" if knowing.is_empty() else knowing))
	print("AI STRUCTURE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)


func _code(path: String) -> String:
	var lines := FileAccess.get_file_as_string(path).split("\n")
	var kept := PackedStringArray()
	for line in lines:
		if not line.strip_edges().begins_with("#"):
			kept.append(line)
	return "\n".join(kept)


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)
