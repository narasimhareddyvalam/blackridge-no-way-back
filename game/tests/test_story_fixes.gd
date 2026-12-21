extends SceneTree
## The author's story fixes after a first-time reader's report (C78, 2026-12-16;
## logs/a10/playthrough/first_time_reader.md), checked in the scripts the scenes play:
## F1 at the viewpoint Ethan throws "He trusts me" at Maya, and she answers that she sent it so
##    Adrian wouldn't hurt Lily, and cut the floodlights; the lines still run in order, inside the
##    scene's shots.
## F2 her voice memo is dated 21 NOV, after the rifles night (20 NOV).
## F3 the leader's phone's M texts share no minute with the hit (23:52) or "Gate's opening" (23:58).
## F4 "sister" is said in Mission 1's call.
## F5 the reunion has no card HE TOLD THEM EVERYTHING.

const Scenes = preload("res://features/missions/last_run/story_scenes.gd")
const LastRun = preload("res://features/missions/last_run/last_run.gd")
const NightFreight = preload("res://features/missions/night_freight/first_drive.gd")

var _checks := 0
var _failures := 0


func _initialize() -> void:
	var lines: Array = Scenes.RECONCILIATION_LINES
	var challenge := -1
	var answer := -1
	for index in range(lines.size()):
		var words := String(lines[index][2])
		if String(lines[index][1]) == "ETHAN" and words.contains("He trusts me"):
			challenge = index
		if challenge >= 0 and index > challenge and String(lines[index][1]) == "MAYA" \
				and words.contains("Lily") and words.contains("lights") and answer < 0:
			answer = index
	var ordered := true
	for index in range(1, lines.size()):
		var before: Array = lines[index - 1]
		ordered = ordered and float(lines[index][0]) >= float(before[0]) + float(before[3])
	var length := 0.0
	for shot: Dictionary in Scenes.reconciliation(Vector3.ZERO, Vector3(3.0, 0.0, 0.0),
			Vector3(0.0, 0.0, -50.0)):
		length += float(shot["seconds"])
	var last: Array = lines[lines.size() - 1]
	_check(challenge >= 0 and answer == challenge + 1 and ordered
		and float(last[0]) + float(last[3]) <= length, ("F1: at the viewpoint Ethan throws \"He "
		+ "trusts me\" (line %d) and Maya answers (line %d); in order (%s), over by %.1f s of the "
		+ "scene's %.1f s") % [challenge, answer, ordered, float(last[0]) + float(last[3]), length])
	_check(Scenes.MEMO_PLAYING.contains("21 NOV") and not Scenes.MEMO_PLAYING.contains("19 NOV"),
		"F2: the voice memo is dated 21 NOV")
	var phone: String = LastRun.PHONE
	_check(not phone.contains("23:52") and not phone.contains("23:58")
		and phone.contains("He trusts me."), "F3: the M texts are off 23:52 and 23:58")
	var call: Array = NightFreight.MAYA_CALL
	var said := " ".join(call.map(func(line: Array) -> String: return String(line[1])))
	_check(said.contains("sister"), "F4: \"sister\" is said in Mission 1's call")
	var cards: Array[String] = []
	for shot: Dictionary in Scenes.reunion(Vector3.ZERO, Vector3(4.0, 0.0, 0.0),
			Vector3(0.0, 0.0, 40.0)):
		for key in ["card", "full_card"]:
			if shot.has(key):
				for text in shot[key]:
					cards.append(String(text))
	_check(not cards.any(func(text: String) -> bool: return text.contains("EVERYTHING")),
		"F5: no card HE TOLD THEM EVERYTHING (cards %s)" % [cards])
	print("STORY FIXES RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)
