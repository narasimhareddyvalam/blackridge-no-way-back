extends SceneTree
## Rework Plan B, Part 2, task 1 (C71; docs/superpowers/plans/2026-12-16-rework-b2-missions-three-four.md):
## two missions out of Last Run's code, each with its title. Mission 3's start plays Dead Freight's
## opening (its title on black) and the heading reads DEAD FREIGHT; once the confrontation at the
## depot has played the heading reads LAST RUN; and the confrontation's cards name Last Run after
## TWO DAYS LATER.

const StoryScenes = preload("res://features/missions/last_run/story_scenes.gd")
const OPENING := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\nopening=true\n"
const LATER := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=1\n"

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(200.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-four-missions-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start(OPENING)
	var director := _app.get("cutscene") as Node
	var waited := 0
	while not bool(director.get("playing")) and waited < 120:
		await physics_frame
		waited += 1
	var texts := " | ".join(director.call("all_texts")) if bool(director.get("playing")) else ""
	waited = 0
	while bool(director.get("playing")) and waited < 1800:
		await physics_frame
		waited += 1
	await _ticks(10)
	var saved := ConfigFile.new()
	saved.load(_scratch)
	_check(texts.contains("DEAD FREIGHT") and texts.contains("MISSION THREE")
		and _eyebrow() == "DEAD FREIGHT" and not bool(saved.get_value("run", "opening", false)),
		"M1: Mission 3's start plays Dead Freight's opening (%s), the heading reads %s, and the " % [
		texts, _eyebrow()] + "save no longer asks for it")
	await _start(LATER)
	(_app.get("run") as Node).set("story", "recording")
	await _ticks(10)
	_check(_eyebrow() == "LAST RUN", "M2: past the confrontation, the heading reads LAST RUN (%s)"
		% _eyebrow())
	var cards: Array[String] = []
	for shot: Dictionary in StoryScenes.confrontation(Vector3.ZERO, Vector3(2.0, 0.0, 0.0),
			Vector3(0.0, 0.0, 6.0)):
		for key in ["card", "full_card"]:
			if shot.has(key):
				cards.append(" ".join(shot[key]))
	var days := cards.find("TWO DAYS LATER BLACKRIDGE")
	var titled := -1
	for index in range(cards.size()):
		if cards[index].begins_with("LAST RUN"):
			titled = index
	_check(days >= 0 and titled > days, "M3: the confrontation's cards name Last Run after TWO DAYS "
		+ "LATER (%s)" % [cards])
	_finish()


func _eyebrow() -> String:
	return ((_app.get("hud") as CanvasLayer).get("_eyebrow") as Label).text


func _start(save: String) -> void:
	if _app != null:
		_app.queue_free()
		await process_frame
		await process_frame
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(5)


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The four missions' checks finish within 200 s")
	_finish()


func _finish() -> void:
	print("FOUR MISSIONS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
