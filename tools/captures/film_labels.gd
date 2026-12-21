extends Node
## The walkthrough film's corner labels, read from the game as it plays (Assignment 10; the author:
## "if theres a cut scene top right corner it should say cut scene. if its animation it should say
## animation"). Each physics frame it reads what the screen shows (the title, a cutscene and its
## shot, the ending, a document, guards about with the meters up, Ethan in an authored clip, the van
## and its gear) and prints a STATE line with the frame whenever that changes; the edit turns the
## lines into the labels CUTSCENE, ANIMATION, GAMEPLAY and AI. It reads only and sets nothing.
## A player adds it to the tree once the app is in: `root.add_child(Labels.new(app))`.

## Ethan's loops, which are play, not an authored clip.
const LOOPS: Array[String] = ["", "Idle", "Walk", "Run", "WalkBack", "RifleCarry", "Aim"]

var app: Node3D
var _last := ""


func _init(game: Node3D) -> void:
	app = game
	name = "FilmLabels"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _physics_process(_delta: float) -> void:
	var state := describe()
	if state != _last:
		_last = state
		print("STATE %6d  %s" % [Engine.get_physics_frames(), state])


## What the screen shows now, as space-separated words ("foot" when nothing else applies).
func describe() -> String:
	var parts: Array[String] = []
	if bool(app.get("_on_title")):
		parts.append("title")
	var cutscene := app.get("cutscene") as Node
	if cutscene != null and bool(cutscene.get("playing")):
		parts.append("cutscene:%s" % _shot_name(cutscene))
	if bool(app.get("_ending")):
		parts.append("ending")
	var hud := app.get("hud") as CanvasLayer
	if hud != null and bool(hud.call("document_visible")):
		parts.append("document")
	if hud != null and (hud.call("meters") as Vector3).x >= 0.0:
		parts.append("guards")
	var driver := app.get("driver") as Node
	var player := driver.get("_player") as AnimationPlayer if driver != null else null
	if driver != null and bool(driver.get("_scripted")) and player != null \
			and not String(player.current_animation) in LOOPS:
		parts.append("clip:%s" % player.current_animation)
	var van := app.get_node_or_null("FreightVan")
	if van != null and bool(van.get("occupied")):
		parts.append("van:%s" % van.call("gear_letter"))
	return " ".join(parts) if not parts.is_empty() else "foot"


func _shot_name(cutscene: Node) -> String:
	var shot := int(cutscene.get("shot"))
	var shots: Array = cutscene.get("_shots")
	if shot >= 0 and shot < shots.size():
		return String((shots[shot] as Dictionary).get("name", "?"))
	return "?"
