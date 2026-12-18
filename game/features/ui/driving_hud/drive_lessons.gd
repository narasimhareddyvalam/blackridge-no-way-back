extends RefCounted

## The instructions the help box gives, each once in a new game when it first matters (C83, the
## author: "dont add w to drive s to brake and a d to steer on everyscreen ... clean meaning like
## gta 6 instructions"): a short sentence, its keys in brackets (drawn as key caps). Walking,
## driving and looking are left to the player and the pause menu's Controls.
const TEXT := {
	"view": "Press [B] to switch between the view behind the van and the driver's seat.",
	"pause": "Press [ESC] at any time for the pause menu and every control.",
	"high_beams": "Press [L] for the high beams; [L] again turns the lights off, then low again.",
	"wipers": "The rain is heavy at speed: press [V] to change the wipers.",
	"crouch": "Hold [C] to crouch and keep out of their sight.",
	"aim": "Hold [RIGHT MOUSE] to aim, [LEFT MOUSE] to fire. [R] reloads.",
}
const LONGEST := {"view": 8.0, "pause": 7.0, "high_beams": 8.0, "wipers": 7.0, "crouch": 8.0,
	"aim": 9.0}

var _done := {}
var _current: String = ""
var _left: float = 0.0


func reset() -> void:
	_done.clear()
	_current = ""
	_left = 0.0


func done(lesson: String) -> bool:
	return _done.has(lesson)


func showing() -> String:
	return _current


func learn(lesson: String) -> void:
	_done[lesson] = true
	if _current == lesson:
		_current = ""


func offer(lesson: String) -> void:
	if _current == "" and not _done.has(lesson):
		_current = lesson
		_left = LONGEST[lesson]


func again(lesson: String) -> void:
	_done.erase(lesson)


func tick(delta: float) -> String:
	if _current == "":
		return ""
	_left -= delta
	if _left <= 0.0:
		learn(_current)
		return ""
	return TEXT[_current]
