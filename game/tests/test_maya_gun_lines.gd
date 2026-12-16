extends SceneTree
## Maya's lines at the service gate (#469, #470), re-pinned for the rework (spec §6.3: Maya no longer
## gives Ethan a gun; the rifle is his own since the wharf). The author found her handing him the
## rifle not believable; the handover is gone, and G2 (where the rifle came from) and G3 (its
## count) with it. Kept, and one added:
## G1 she gives the reason she does not go in herself: Adrian's men know her face.
## G4 the lines run in order, none starting before the one before it has ended.
## G5 she hands him nothing: no rifle in her words.

const LastRun = preload("res://features/missions/last_run/last_run.gd")

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	var lines: Array = LastRun.GATE_TALK
	var text := " ".join(lines.map(func(line: Array) -> String: return String(line[2])))
	_check(text.contains("know my face"), "G1 Maya says why she does not go in herself")
	var ordered := true
	for index in range(1, lines.size()):
		var before: Array = lines[index - 1]
		if float(lines[index][0]) < float(before[0]) + float(before[3]):
			ordered = false
	_check(ordered, "G4 the %d lines run in order without overlapping" % lines.size())
	_check(not text.contains("rifle") and not text.contains("Take this"),
		"G5 she hands him nothing: no rifle in her words")
	print("MAYA GUN LINES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if condition:
		print("PASS: %s" % description)
	else:
		_failures += 1
		print("FAIL: %s" % description)
