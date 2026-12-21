extends SceneTree
## Plan A's final review, finding 5 (C75): with Ethan seated at the wheel, drawn for every camera
## but the cockpit's, a cutscene shot from the driver's own eye, or one that ends on the player's
## camera in the cab, hides him while it plays: the ambush's first and last shots, from the cab's
## eye, and Mission 2's opening's last, which eases into the player's camera.

const Ambush = preload("res://features/missions/last_run/ambush.gd")
const CargoOpening = preload("res://features/missions/the_wrong_cargo/opening_cutscene.gd")

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	var app := (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(app)
	await process_frame
	var van := app.get_node("FreightVan") as CharacterBody3D
	var ambush := Ambush.new()
	ambush.set("vehicle", van)
	root.add_child(ambush)
	var shots: Array = ambush.call("_shots")
	var first: Dictionary = shots[0]
	var last: Dictionary = shots[shots.size() - 1]
	_check(bool(first.get("hide_driver", false)) and bool(last.get("hide_driver", false)),
		"Finding 5: the ambush's shots from the cab's eye (%s, %s) hide the seated Ethan" % [
		first["name"], last["name"]])
	var opening: Array = CargoOpening.shots(van)
	var titled: Dictionary = opening[opening.size() - 1]
	_check(String(titled.get("to", "")) == "player" and bool(titled.get("hide_driver", false)),
		"Finding 5: Mission 2's opening's last shot, easing into the player's camera, hides him")
	print("EYE SHOTS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)
