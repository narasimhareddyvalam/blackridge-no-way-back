extends SceneTree
## Rework Plan H, the play screen polished (C83, the author: "clean meaning like gta 6
## instructions. make them polish, visually appealing. clear for gamer"; "the subtitles of call
## should replace this when someone is talking - go to depot large text"), on the HUD itself:
## P1 while someone talks, the subtitle takes the objective's place: the objective hides while a
##    subtitle shows and comes back when it clears.
## P2 instructions are sentences in a help box at the top left, each key in it a key cap: a dark
##    rounded panel in the screen's upper left whose keys ("[ESC]") are caps reading ESC and the
##    rest plain words; nothing written in the lower right corner; with no help it fades away.
## P3 armed, the rifle's card at the upper right (his gun is an M16 since C68): a rifle's long
##    shape, at least 2.5 times as wide as it is tall, beside its rounds ("9 / 24"); his health a bar
##    along the foot of the map.
## P4 the van's dial (C90) shows its heart beside the van's per cent, never over it (the author,
##    2026-12-19, of the dial in the game: "the heart isnt in place correctly"): at 100%, 64% and
##    5% the heart ends before the number begins, close by, the two on one line and centred together
##    under the gear.

const DrivingHud = preload("res://features/ui/driving_hud/driving_hud.gd")
const HELP := "Press [ESC] for the pause menu and every control."

var _checks: int = 0
var _failures: int = 0
var _hud: CanvasLayer


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	_hud = DrivingHud.new()
	root.add_child(_hud)
	await _frames(3)
	_hud.call("set_menu", false)
	await _frames(2)
	await _check_subtitle()
	await _check_help()
	await _check_weapon()
	await _check_dial_heart()
	print("HUD POLISH RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)


func _frames(count: int) -> void:
	for frame in range(count):
		await process_frame


func _screen() -> Vector2:
	return root.get_visible_rect().size


func _check_subtitle() -> void:
	_hud.call("set_objective", "RETURN TO THE DEPOT", "Freight depot, bay 2.")
	await _frames(2)
	var heading := _hud.get("_heading") as Control
	var before := heading.is_visible_in_tree()
	_hud.call("show_subtitle", "MAYA", "You don't have to look after me anymore, Ethan.")
	await _frames(2)
	var lines := _hud.get("_subtitles") as Control
	var replaced := lines.is_visible_in_tree() and not heading.is_visible_in_tree()
	_hud.call("clear_subtitle")
	await _frames(2)
	var back := heading.is_visible_in_tree()
	_check(before and replaced and back, ("P1: the objective shown %s; while she talks her "
		+ "subtitle takes its place %s; when she stops it is back %s") % [before, replaced, back])


func _check_help() -> void:
	if not _hud.has_method("set_help"):
		_check(false, "P2: the HUD has no help box (set_help)")
		return
	_hud.call("set_hint", "")
	_hud.call("set_help", HELP)
	await _frames(30)
	var box := _hud.find_child("HelpBox", true, false) as Control
	var shown := box != null and box.is_visible_in_tree() and box.modulate.a > 0.9
	var rect := box.get_global_rect() if box != null else Rect2()
	var corner := rect.position.x < _screen().x * 0.3 and rect.position.y < _screen().y * 0.3 \
		and rect.size.x > 100.0
	var rounded := false
	if box is PanelContainer:
		var panel := (box as PanelContainer).get_theme_stylebox("panel") as StyleBoxFlat
		rounded = panel != null and panel.corner_radius_top_left >= 6 and panel.bg_color.a > 0.4
	var caps: Array[String] = []
	var words: Array[String] = []
	if box != null:
		for label: Label in box.find_children("*", "Label", true, false):
			if label.get_parent() is PanelContainer and label.get_parent() != box:
				caps.append(label.text)
			else:
				words.append(label.text)
	var said := String(_hud.call("help_text"))
	var corner_hint := _hud.get("_hint") as Label
	var lower_right_empty := not corner_hint.is_visible_in_tree() or corner_hint.text == ""
	_hud.call("set_help", "")
	await _frames(90)
	var gone := box == null or not box.is_visible_in_tree() or box.modulate.a < 0.05
	_check(shown and corner and rounded and caps == ["ESC"] and said == HELP.replace("[", "")
		.replace("]", "") and lower_right_empty and gone, ("P2: the help box shows %s at the "
		+ "upper left %s (%s), dark and rounded %s; its key caps %s, its words %s; it says \"%s\"; "
		+ "the lower right empty %s; with no help it fades %s") % [shown, corner, rect, rounded,
		caps, words, said, lower_right_empty, gone])


func _check_weapon() -> void:
	_hud.call("show_combat", 9, 24, 72.0, false, false)
	await _frames(3)
	var card := _hud.find_child("WeaponCard", true, false) as Control
	var shown := card != null and card.is_visible_in_tree()
	var rect := card.get_global_rect() if card != null else Rect2()
	var corner := rect.end.x > _screen().x * 0.7 and rect.position.y < _screen().y * 0.3
	var shape := card.find_child("RifleShape", true, false) as Control if card != null else null
	var drawn := shape != null and shape.is_visible_in_tree() and shape.size.x > 30.0 \
		and shape.size.x >= 2.5 * shape.size.y
	var rounds := String(_hud.call("ammo_text"))
	var map: Control = _hud.get("mission_map")
	var map_rect: Rect2 = map.call("map_rect")
	var health := _hud.find_child("HealthBar", true, false) as Control
	var under := health != null and health.is_visible_in_tree() \
		and health.get_global_rect().position.y >= map_rect.end.y - 1.0 \
		and absf(health.get_global_rect().position.x - map_rect.position.x) < 2.0 \
		and absf(health.get_global_rect().size.x - map_rect.size.x) < 2.0
	_hud.call("hide_combat")
	await _frames(2)
	var hidden := card == null or not card.is_visible_in_tree()
	_check(shown and corner and drawn and rounds == "9 / 24" and under and hidden, ("P3: armed, "
		+ "the rifle's card %s at the upper right %s (%s), its long shape drawn %s beside \"%s\"; health "
		+ "along the map's foot %s; put away, the card goes %s") % [shown, corner, rect, drawn,
		rounds, under, hidden])


func _check_dial_heart() -> void:
	var notes: Array[String] = []
	var seen: Array[String] = []
	for health: float in [100.0, 64.0, 5.0]:
		_hud.call("set_drive_readout", true, 38.0, 1, health, "low")
		await _frames(2)
		var gauge := _hud.find_child("VanGauge", true, false) as Control
		var heart := _hud.find_child("GaugeHeart", true, false) as Control
		var value := _hud.find_child("GaugeValue", true, false) as Label
		if gauge == null or heart == null or value == null or not value.is_visible_in_tree():
			notes.append("%d%%: the dial %s, its heart %s, its per cent %s" % [health, gauge != null,
				heart != null, value != null])
			continue
		var h := heart.get_global_rect()
		var v := value.get_global_rect()
		var wanted := "%d%%" % roundi(health)
		var middle := gauge.get_global_rect().get_center().x
		var together := (h.position.x + v.end.x) / 2.0
		seen.append("%s: heart %.1f-%.1f, number %.1f-%.1f, middle %.1f of %.1f" % [value.text,
			h.position.x, h.end.x, v.position.x, v.end.x, together, middle])
		if value.text != wanted:
			notes.append("it reads \"%s\" for %s" % [value.text, wanted])
		if h.end.x > v.position.x or v.position.x - h.end.x > 10.0:
			notes.append("%s: the heart ends at %.1f, the number begins at %.1f" % [wanted, h.end.x,
				v.position.x])
		if absf(h.get_center().y - v.get_center().y) > 3.0:
			notes.append("%s: the heart's middle %.1f, the number's %.1f" % [wanted, h.get_center().y,
				v.get_center().y])
		if absf(together - middle) > 3.0:
			notes.append("%s: the pair's middle %.1f, the dial's %.1f" % [wanted, together, middle])
	_hud.call("set_drive_readout", false, 0.0, 1, 100.0, "low")
	_check(notes.is_empty(), "P4: the dial's heart beside its per cent: %s" % ("; ".join(notes)
		if not notes.is_empty() else "; ".join(seen)))

