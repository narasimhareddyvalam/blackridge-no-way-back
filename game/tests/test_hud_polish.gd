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
##    shape, at least 2.5 times as wide as it is tall, beside its rounds ("9 / 24") and its name,
##    M16, never PISTOL; his health a bar along the foot of the map; the controls card's aim and
##    reload lines name the M16 too (the author, 2026-12-19: "yes change it to M16").
## P4 the van's dial (C90) shows its heart beside the van's per cent, never over it (the author,
##    2026-12-19, of the dial in the game: "the heart isnt in place correctly"): at 100%, 64% and
##    5% the heart ends before the number begins, close by, the two on one line and centred together
##    under the gear.
## P5 on foot the three meters are an icon strip in the top-right corner (the author, 2026-12-19, of
##    the designs for his health on foot, H2: "i love these but place them to right top corner not
##    on top of the map"): rows led by the heart, the eye and the bolt in place of the words, each
##    ten segments lit to its value (rounded up) with its per cent beside them, no words; health's
##    segments green, amber at half or less, red at a quarter or less; the strip clear of the map,
##    below the rifle's card while that shows and back at the top when it goes; a chase's health
##    alone shows the heart's row alone.
## P6 a text message that arrives while the strip shows stands below it, clear of the strip and of
##    the rifle's card (Mission 4's text from Maya after the decoy can come with Ethan armed on foot,
##    the strip then under the card); with the strip gone the message stands where it did.

const DrivingHud = preload("res://features/ui/driving_hud/driving_hud.gd")
const VanGauge = preload("res://features/ui/driving_hud/van_gauge.gd")
const HELP := "Press [ESC] for the pause menu and every control."
## The meters' rows on foot: each row's name, its icon and the value P5 gives it.
const ROWS := [["HealthRow", "heart", 64.0], ["StealthRow", "eye", 35.0],
	["StrengthRow", "bolt", 80.0]]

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
	await _check_vitals()
	await _check_text_under_strip()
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
	var words: Array[String] = []
	if card != null:
		for label: Label in card.find_children("*", "Label", true, false):
			words.append(label.text)
	var menu := load("res://features/ui/menus/front_menu.gd") as Script
	var told: Array[String] = []
	for row: Array in menu.get_script_constant_map().get("CONTROLS", []):
		if String(row[1]).begins_with("Aim") or String(row[1]).begins_with("Reload"):
			told.append(String(row[1]))
	var named := "M16" in words and not "PISTOL" in words \
		and told == ["Aim, with the M16", "Reload, with the M16"]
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
	_check(shown and corner and drawn and rounds == "9 / 24" and named and under and hidden,
		("P3: armed, the rifle's card %s at the upper right %s (%s), its long shape drawn %s beside "
		+ "\"%s\" and its words %s; the controls card's %s; health along the map's foot %s; put "
		+ "away, the card goes %s") % [shown, corner, rect, drawn, rounds, words, told, under,
		hidden])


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


func _check_vitals() -> void:
	var notes: Array[String] = []
	_hud.call("show_meters", 64.0, 35.0, 80.0)
	await _frames(3)
	var strip := _hud.find_child("Meters", true, false) as Control
	if strip == null or not strip.is_visible_in_tree():
		_check(false, "P5: no meters shown on foot")
		return
	var rect := strip.get_global_rect()
	if rect.end.x < _screen().x * 0.85 or rect.position.y > _screen().y * 0.2:
		notes.append("the strip at %s, not the top-right corner" % rect)
	var map: Control = _hud.get("mission_map")
	if rect.intersects(map.call("map_rect") as Rect2):
		notes.append("the strip %s over the map" % rect)
	for found: Label in strip.find_children("*", "Label", true, false):
		var words := RegEx.create_from_string("[A-Za-z]")
		if found.is_visible_in_tree() and words.search(found.text) != null:
			notes.append("a word in the strip (\"%s\")" % found.text)
	for row: Array in ROWS:
		notes.append_array(_row_notes(strip, row[0], row[1], row[2]))
	for share: Array in [[40.0, VanGauge.AMBER], [20.0, VanGauge.RED], [64.0, VanGauge.GREEN]]:
		_hud.call("show_meters", share[0], 35.0, 80.0)
		await _frames(1)
		var segments := strip.find_child("HealthRow", true, false)
		segments = segments.get_node_or_null("Segments") if segments != null else null
		var colour: Variant = segments.get("colour") if segments != null else null
		if not (colour is Color and (colour as Color).is_equal_approx(share[1])):
			notes.append("health at %d drawn %s, wanted %s" % [share[0], colour, share[1]])
	var top := rect.position.y
	_hud.call("show_combat", 9, 24, 72.0, false, false)
	_hud.call("show_meters", 64.0, 35.0, 80.0)
	await _frames(3)
	var card := _hud.find_child("WeaponCard", true, false) as Control
	var under := strip.get_global_rect()
	if card == null or under.position.y < card.get_global_rect().end.y:
		notes.append("with the rifle's card %s the strip at %s" % [card.get_global_rect()
			if card != null else Rect2(), under])
	_hud.call("hide_combat")
	_hud.call("show_meters", 64.0, 35.0, 80.0)
	await _frames(3)
	if absf(strip.get_global_rect().position.y - top) > 1.0:
		notes.append("the card gone, the strip at %.1f, not back at %.1f" % [
			strip.get_global_rect().position.y, top])
	_hud.call("show_meters", 80.0, -1.0, -1.0)
	await _frames(2)
	var alone: Array[bool] = []
	for row: Array in ROWS:
		var found := strip.find_child(row[0], true, false) as CanvasItem
		alone.append(found != null and found.is_visible_in_tree())
	if not (alone[0] and not alone[1] and not alone[2]):
		notes.append("in a chase the rows shown %s, wanted the heart's alone" % [alone])
	_hud.call("hide_meters")
	_check(notes.is_empty(), "P5: on foot the meters are an icon strip at the top right: %s" % (
		"; ".join(notes) if not notes.is_empty() else ("at %s, clear of the map; the heart, the "
		+ "eye and the bolt lit 7, 4 and 8 of 10 beside 64%%, 35%% and 80%%; health green, amber, "
		+ "red; below the rifle's card while it shows; a chase's health alone") % rect))


## What is wrong with one of the strip's rows: its icon's kind, its segments lit and its per cent.
func _row_notes(strip: Control, row_name: String, kind: String, value: float) -> Array[String]:
	var notes: Array[String] = []
	var row := strip.find_child(row_name, true, false) as Control
	if row == null or not row.is_visible_in_tree():
		notes.append("no %s shown" % row_name)
		return notes
	var icon := row.get_node_or_null("Icon")
	var segments := row.get_node_or_null("Segments")
	var number := row.get_node_or_null("Value") as Label
	if icon == null or str(icon.get("kind")) != kind:
		notes.append("%s's icon %s, wanted the %s" % [row_name, icon.get("kind") if icon != null
			else "missing", kind])
	var lit: Variant = segments.call("lit") if segments != null and segments.has_method("lit") \
		else null
	if not (lit is int and int(lit) == ceili(value / 10.0)):
		notes.append("%s lit %s of 10 for %d, wanted %d" % [row_name, lit, value,
			ceili(value / 10.0)])
	if number == null or number.text != "%d%%" % roundi(value):
		notes.append("%s reads %s, wanted %d%%" % [row_name, number.text if number != null
			else "nothing", roundi(value)])
	return notes


func _check_text_under_strip() -> void:
	var card := _hud.find_child("TextMessage", true, false) as Control
	_hud.call("show_text_message", "MAYA", "Hangar three. The side door is open.")
	await _frames(3)
	var alone := card.get_global_rect()
	_hud.call("show_combat", 9, 24, 72.0, false, false)
	_hud.call("show_meters", 64.0, 35.0, 80.0)
	await _frames(3)
	var strip := (_hud.find_child("Meters", true, false) as Control).get_global_rect()
	var weapon := (_hud.find_child("WeaponCard", true, false) as Control).get_global_rect()
	var text := card.get_global_rect()
	var clear := card.is_visible_in_tree() and not text.intersects(strip) \
		and not text.intersects(weapon)
	_hud.call("hide_meters")
	_hud.call("hide_combat")
	await _frames(3)
	var back := card.get_global_rect()
	var returned := absf(back.position.y - alone.position.y) < 1.0
	_hud.call("clear_text_message")
	_check(clear and returned, ("P6: a text with the rifle's card %s and the strip %s stands at %s, "
		+ "clear %s; the strip gone, back at %.1f from %.1f %s") % [weapon, strip, text, clear,
		back.position.y, alone.position.y, returned])
