extends CanvasLayer

signal resume_requested
signal restart_requested
signal recovery_requested
signal pause_requested

const SaveFile = preload("res://shared/save/save_file.gd")
const SETTINGS_VERSION := 1
const VanGuide = preload("van_guide.gd")
const FrontMenu = preload("res://features/ui/menus/front_menu.gd")
const PhoneVideo = preload("res://features/ui/phone_video/phone_video.gd")
const PosterPhoto = preload("res://features/ui/poster_photo/poster_photo.gd")
const MissionMap = preload("mission_map.gd")
const ObjectiveMarker = preload("objective_marker.gd")
const SeenMarks = preload("seen_marks.gd")
const HealthIcon = preload("health_icon.gd")
const VanGauge = preload("van_gauge.gd")
const MeterIcon = preload("meter_icon.gd")
const MeterSegments = preload("meter_segments.gd")
const VoicePlayer = preload("res://features/audio/voices/voice_player.gd")
## The HUD's lettering, Barlow Condensed SemiBold (SIL Open Font License 1.1, `fonts/OFL.txt`).
const LETTERING = preload("fonts/barlow_condensed_semibold.ttf")
## The objective beside the mission map (#356): its left edge clear of the map, its foot level
## with the map's.
const OBJECTIVE_LEFT := 392.0
const OBJECTIVE_FOOT := 30.0
const SUBTITLE_FOOT := 82.0
## The three meters on foot in danger (spec §9.3), an icon strip at the top right (the author's H2,
## 2026-12-19: "place them to right top corner not on top of the map"): each row's name, icon and
## colour (health's follows its value, as on the van's dial), and the gap under the rifle's card
## while that shows.
const METER_ROWS: Array[String] = ["HealthRow", "StealthRow", "StrengthRow"]
const METER_ICONS: Array[String] = ["heart", "eye", "bolt"]
const METER_COLOURS: Array[Color] = [Color("62c16f"), MeterIcon.EYE, MeterIcon.BOLT]
const METERS_UNDER_CARD := 10.0
const SUBTITLE_HEIGHT := 68.0
const SUBTITLE_GAP := 12.0
## The subtitles' own canvas layer: over the cutscene film's (4), so a line spoken in a cutscene
## reads over its letterbox bar, and over the black of a fade; hidden while the menu shows.
const SUBTITLE_LAYER := 5
const HINT_MARGIN := 28.0
## A soft dark fade behind the map and the objective, round from the screen's bottom-left corner,
## so they read over a bright dashboard.
const BACKING := Vector2(900.0, 240.0)
const PROMPT_FOOT := 178.0
const TEXT_WIDTH := 380.0
## The text card's top, or lower while the meters' strip shows, so it stands below the strip.
const TEXT_TOP := 150.0
const TEXT_SECONDS := 10.0
## The help box (C83, after GTA's instructions): a short sentence at the upper left, its keys drawn
## as key caps ("[ESC]"), fading in and out over HELP_FADE seconds; at most HELP_WIDTH wide.
## The HUD's layer: at play, and with its menu up, over everything (the ending's own world too).
const PLAY_LAYER := 1
const MENU_LAYER := 30
const HELP_AT := Vector2(28.0, 26.0)
const HELP_WIDTH := 430.0
const HELP_FADE := 0.25
const HELP_WORDS := 19
const HELP_KEYS := 16
## The rifle's card at the upper right (C83; his gun is an M16 since C68), and his health along
## the map's foot, GTA's green.
const CARD_TOP := 26.0
const HEALTH_GAP := 6.0
const HEALTH_HIGH := 6.0
const HEALTH_GREEN := Color("62c16f")

## The cues' sounds (C85) and their levels, set under the rain and the engine.
const CUES := "res://features/audio/ui/"
const CUE_DB := {"objective_chime": -12.0, "text_message": -10.0, "checkpoint_saved": -14.0,
	"mission_complete": -8.0, "caught_sting": -6.0}
var menu_visible: bool = true
var settings_path: String = ""
var van_guide := VanGuide.new()
var mission_map := MissionMap.new()
var objective_marker := ObjectiveMarker.new()
## The dispatcher's video on Ethan's phone in place of its note, and the MISSING poster's photo.
var phone_video := PhoneVideo.new()
var poster_photo := PosterPhoto.new()
## Over each guard who sees Ethan, how near he is to being caught (#358).
var seen_marks := SeenMarks.new()
## Where the objective sends the player (#358), or Vector3.INF; `set_target` gives it.
var target := Vector3.INF
## A key that does something here, at the bottom centre (#358): its keycap and what it does.
var prompt: PanelContainer
var _prompt_key: Label
var _prompt_label: Label
var _text_card: PanelContainer
var _text_sender: Label
var _text_words: Label
var _text_timer := 0.0
var _backing: TextureRect
var menu: Control
var _heading: VBoxContainer
var _eyebrow: Label
var _objective: Label
## How many times each cue has played, by name (the tests read it).
var played := {}
var _cue: AudioStreamPlayer
var _detail: Label
var _hint: Label
var _notice: Label
var _cinematic: bool = false
var _notice_timer: float = 0.0
var _fade: ColorRect
var _subtitles: PanelContainer
var _subtitle_holder: CenterContainer
var _subtitle_layer: CanvasLayer
## Armed on foot (Mission 3's step 6): rounds in the magazine and spare, health, the crosshair,
## and a brief red wash over the screen when he is hit.
var _combat: PanelContainer
var _rifle: Control
var _help_box: PanelContainer
var _help_flow: HFlowContainer
var _help_text := ""
## The van's speed and gear, in third person at the wheel (design §9.1).
var _readout: PanelContainer
var _readout_text := ""
var _gauge: Control
var _ammo: Label
var _health_bar: ColorRect
var _health_fill: ColorRect
var _crosshair: Control
var _hit_edge: ColorRect
var _last_health := 100.0
var _meters: PanelContainer
var _meter_rows: Array[Control] = []
var _meter_segments: Array[Control] = []
var _meter_numbers: Array[Label] = []
var _meter_values := Vector3(100.0, 100.0, 100.0)
var _speaker: Label
var _words: Label
var _document: PanelContainer
var _sheet: RichTextLabel
var _typewriter := SystemFont.new()
var _handwriting := SystemFont.new()
var _warnings: Dictionary = {}
var _sliders: Dictionary = {}
var _defaults: Dictionary = {}
var _settings: SaveFile
var _settings_changed: bool = false
var _voices: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_voices = VoicePlayer.new()
	_voices.name = "Voices"
	add_child(_voices)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_backing = TextureRect.new()
	_backing.name = "ObjectiveBacking"
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.set_color(0, Color(0.0, 0.0, 0.0, 0.62))
	fade.gradient.set_color(1, Color(0.0, 0.0, 0.0, 0.0))
	fade.gradient.set_offset(1, 0.72)
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(0.0, 1.0)
	fade.fill_to = Vector2(0.75, 0.0)
	fade.width = 128
	fade.height = 64
	_backing.texture = fade
	_backing.stretch_mode = TextureRect.STRETCH_SCALE
	_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backing.anchor_top = 1.0
	_backing.anchor_bottom = 1.0
	_backing.offset_left = 0.0
	_backing.offset_right = BACKING.x
	_backing.offset_top = -BACKING.y
	_backing.offset_bottom = 0.0
	root.add_child(_backing)
	mission_map.name = "MissionMap"
	mission_map.set_font(LETTERING)
	root.add_child(mission_map)
	_heading = VBoxContainer.new()
	_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_heading.add_theme_constant_override("separation", 0)
	_heading.anchor_top = 1.0
	_heading.anchor_bottom = 1.0
	_heading.offset_left = OBJECTIVE_LEFT
	_heading.offset_bottom = -OBJECTIVE_FOOT
	_heading.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(_heading)
	_eyebrow = _lettered(_label("NIGHT FREIGHT", 17, Color("d9b97a")))
	_heading.add_child(_eyebrow)
	var title_row := HBoxContainer.new()
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_theme_constant_override("separation", 14)
	_heading.add_child(title_row)
	_objective = _lettered(_label("RETURN TO THE DEPOT", 32))
	title_row.add_child(_objective)
	_detail = _lettered(_label("", 19, Color("b9c2c4")))
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.custom_minimum_size.x = 520.0
	_detail.visible = false
	_detail.name = "ObjectiveLine"
	_heading.add_child(_detail)
	_hint = _lettered(_label("", 17, Color("cfd4d0")))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.anchor_left = 1.0
	_hint.anchor_right = 1.0
	_hint.anchor_top = 1.0
	_hint.anchor_bottom = 1.0
	_hint.offset_right = -HINT_MARGIN
	_hint.offset_bottom = -HINT_MARGIN
	_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(_hint)
	_notice = _lettered(_label("", 22, Color("e3c799")))
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.anchor_left = 0.5
	_notice.anchor_right = 0.5
	_notice.offset_top = 70.0
	_notice.grow_horizontal = Control.GROW_DIRECTION_BOTH
	root.add_child(_notice)
	objective_marker.name = "ObjectiveMarker"
	root.add_child(objective_marker)
	seen_marks.name = "SeenMarks"
	root.add_child(seen_marks)
	_build_prompt(root)
	_build_text_card(root)
	van_guide.name = "VanGuide"
	root.add_child(van_guide)
	_build_subtitles(root)
	_build_combat(root)
	_build_meters(root)
	_build_readout(root)
	_build_help(root)
	_build_document(root)
	menu = FrontMenu.new()
	menu.name = "FrontMenu"
	root.add_child(menu)
	menu.settings_left.connect(save_settings)
	menu.quit_chosen.connect(_quit)
	for bus in ["Master", "Vehicle", "Ambience", "Music"]:
		_audio_slider(bus)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(_fade)


## The key prompt (#358): a keycap and its action at the bottom centre over a soft dark pill,
## as a game shows what a key does where the player stands; the other controls stay at the right.
func _build_prompt(root: Control) -> void:
	prompt = PanelContainer.new()
	prompt.name = "KeyPrompt"
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill := StyleBoxFlat.new()
	pill.bg_color = Color(0.03, 0.035, 0.04, 0.62)
	pill.set_corner_radius_all(22)
	pill.content_margin_left = 10.0
	pill.content_margin_right = 22.0
	pill.content_margin_top = 8.0
	pill.content_margin_bottom = 8.0
	prompt.add_theme_stylebox_override("panel", pill)
	prompt.anchor_left = 0.5
	prompt.anchor_right = 0.5
	prompt.anchor_top = 1.0
	prompt.anchor_bottom = 1.0
	prompt.offset_bottom = -PROMPT_FOOT
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(prompt)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	prompt.add_child(row)
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var keycap := StyleBoxFlat.new()
	keycap.bg_color = Color(0.91, 0.91, 0.89)
	keycap.set_corner_radius_all(6)
	keycap.border_width_bottom = 3
	keycap.border_color = Color(0.55, 0.56, 0.55)
	keycap.content_margin_left = 11.0
	keycap.content_margin_right = 11.0
	keycap.content_margin_top = 1.0
	keycap.content_margin_bottom = 1.0
	cap.add_theme_stylebox_override("panel", keycap)
	row.add_child(cap)
	_prompt_key = _lettered(_label("E", 22, Color(0.06, 0.07, 0.08)))
	_prompt_key.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_prompt_key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_child(_prompt_key)
	_prompt_label = _lettered(_label("", 22, Color("e8e9e4")))
	_prompt_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_prompt_label)
	prompt.visible = false


## A text on Ethan's phone (#358): a dark card at the right, the sender over the words, shown
## for TEXT_SECONDS, as a game shows a message arriving.
func _build_text_card(root: Control) -> void:
	_text_card = PanelContainer.new()
	_text_card.name = "TextMessage"
	_text_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card := StyleBoxFlat.new()
	card.bg_color = Color(0.03, 0.035, 0.04, 0.78)
	card.set_corner_radius_all(10)
	card.border_width_left = 4
	card.border_color = ObjectiveMarker.AMBER
	card.content_margin_left = 18.0
	card.content_margin_right = 18.0
	card.content_margin_top = 12.0
	card.content_margin_bottom = 14.0
	_text_card.add_theme_stylebox_override("panel", card)
	_text_card.anchor_left = 1.0
	_text_card.anchor_right = 1.0
	_text_card.offset_left = -TEXT_WIDTH - HINT_MARGIN
	_text_card.offset_right = -HINT_MARGIN
	_text_card.offset_top = TEXT_TOP
	root.add_child(_text_card)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 4)
	_text_card.add_child(column)
	_text_sender = _lettered(_label("", 16, Color("d9b97a")))
	column.add_child(_text_sender)
	_text_words = _lettered(_label("", 20, Color("e8e9e4")))
	_text_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_words.custom_minimum_size.x = TEXT_WIDTH - 36.0
	column.add_child(_text_words)
	_text_card.visible = false


func show_text_message(sender: String, words: String) -> void:
	cue("text_message")
	_text_sender.text = "TEXT  ·  " + sender
	_text_words.text = words
	_text_timer = TEXT_SECONDS
	_refresh_overlays()


func clear_text_message() -> void:
	_text_words.text = ""
	_text_timer = 0.0
	phone_video.stop()
	_refresh_overlays()


## The last text's words while it shows, else "".
func text_message() -> String:
	return _text_words.text if _text_timer > 0.0 else ""


func _lettered(label: Label) -> Label:
	label.add_theme_font_override("font", LETTERING)
	return label


func _label(words: String, size: int, color: Color = Color("e2e5df")) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func _build_subtitles(_root: Control) -> void:
	_subtitle_layer = CanvasLayer.new()
	_subtitle_layer.name = "Subtitles"
	_subtitle_layer.layer = SUBTITLE_LAYER
	add_child(_subtitle_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_layer.add_child(root)
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	holder.offset_top = -SUBTITLE_FOOT - SUBTITLE_HEIGHT
	holder.offset_bottom = -SUBTITLE_FOOT
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(holder)
	_subtitle_holder = holder
	_subtitles = PanelContainer.new()
	_subtitles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.0, 0.0, 0.0, 0.55)
	panel.set_corner_radius_all(4)
	panel.content_margin_left = 16
	panel.content_margin_right = 16
	panel.content_margin_top = 7
	panel.content_margin_bottom = 7
	_subtitles.add_theme_stylebox_override("panel", panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_subtitles.add_child(row)
	_speaker = _label("", 20, Color("e3c799"))
	row.add_child(_speaker)
	_words = _label("", 20)
	row.add_child(_words)
	_subtitles.visible = false
	holder.add_child(_subtitles)


func _build_document(root: Control) -> void:
	_typewriter.font_names = PackedStringArray(["Courier New", "Courier", "Menlo", "monospace"])
	_handwriting.font_names = PackedStringArray(["Bradley Hand", "Noteworthy", "Snell Roundhand",
		"cursive"])
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(holder)
	_document = PanelContainer.new()
	_document.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("e9e4d6")
	paper.border_color = Color("c9c2ae")
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(2)
	paper.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	paper.shadow_size = 10
	paper.content_margin_left = 30
	paper.content_margin_right = 30
	paper.content_margin_top = 24
	paper.content_margin_bottom = 26
	_document.add_theme_stylebox_override("panel", paper)
	holder.add_child(_document)
	_sheet = RichTextLabel.new()
	_sheet.fit_content = true
	_sheet.scroll_active = false
	_sheet.autowrap_mode = TextServer.AUTOWRAP_OFF
	_sheet.custom_minimum_size = Vector2(470, 0)
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var page := HBoxContainer.new()
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_theme_constant_override("separation", 24)
	_document.add_child(page)
	page.add_child(poster_photo)
	page.add_child(_sheet)
	_document.visible = false
	root.add_child(phone_video)


func _audio_slider(bus: String) -> void:
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	_defaults[bus] = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus)))
	slider.value = _defaults[bus] * 100
	slider.value_changed.connect(_volume_changed.bind(bus))
	_sliders[bus] = slider
	menu.add_volume(bus, slider)


func _volume_changed(percent: float, bus: String) -> void:
	_set_volume(bus, percent / 100.0)
	_settings_changed = true


func _set_volume(bus: String, volume: float) -> void:
	(_sliders[bus] as HSlider).set_value_no_signal(volume * 100)
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(index, volume <= 0)


func load_settings() -> SaveFile.Read:
	_settings = SaveFile.new(settings_path, SETTINGS_VERSION)
	var config := _settings.read(_valid_settings)
	for bus: String in _sliders:
		var volume: float = _defaults[bus]
		if config != null and config.has_section_key("audio", bus):
			volume = float(config.get_value("audio", bus))
		_set_volume(bus, volume)
	_settings_changed = false
	var words := ""
	if _settings.status == SaveFile.Read.CORRUPT:
		words = "Settings could not be read, so the default volumes are in use."
	elif _settings.status == SaveFile.Read.NEWER:
		words = "These settings are from a newer version of the game. The default volumes are " \
			+ "in use, and volume changes will not be saved this session."
	warn("settings", words)
	return _settings.status


func save_settings() -> Error:
	if not _settings_changed or _settings == null:
		return OK
	var config := ConfigFile.new()
	for bus: String in _sliders:
		config.set_value("audio", bus, (_sliders[bus] as HSlider).value / 100.0)
	var result := _settings.write(config)
	if result == OK:
		_settings_changed = false
	elif result != ERR_UNAVAILABLE:
		notify("Settings could not be saved. These volumes last until you quit.")
	return result


func _valid_settings(config: ConfigFile) -> bool:
	for bus: String in _sliders:
		if config.has_section_key("audio", bus):
			var volume: Variant = config.get_value("audio", bus)
			if not (volume is float or volume is int) or not (volume >= 0.0 and volume <= 1.0):
				return false
	return true


func warn(source: String, words: String) -> void:
	if words.is_empty():
		_warnings.erase(source)
	else:
		_warnings[source] = words
	menu.set_warning(warning())


func warning() -> String:
	return "\n".join(_warnings.values())


func _quit() -> void:
	save_settings()
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_settings()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if not menu.back():
			pause_requested.emit()


func _process(delta: float) -> void:
	if _text_timer > 0.0 and not menu_visible:
		_text_timer -= delta
		if _text_timer <= 0.0:
			_refresh_overlays()
	if _notice_timer > 0 and not menu_visible:
		_notice_timer -= delta
		if _notice_timer <= 0:
			_notice.text = ""
	if _subtitles.visible:
		_place_subtitles()
	var helping := 1.0 if _help_text != "" and not _cinematic and not menu_visible else 0.0
	_help_box.modulate.a = move_toward(_help_box.modulate.a, helping, delta / HELP_FADE)
	_help_box.visible = _help_box.modulate.a > 0.01
	if _hit_edge.color.a > 0.0:
		_hit_edge.color.a = maxf(0.0, _hit_edge.color.a - delta * 0.9)


func show_title(place: String, saved: String) -> void:
	layer = MENU_LAYER
	menu_visible = true
	menu.show_title(place, saved)
	_refresh_overlays()


func set_mission(mission: String) -> void:
	_eyebrow.text = mission.to_upper()


func show_pause(mission: String, next: String, last: String) -> void:
	layer = MENU_LAYER
	menu_visible = true
	menu.show_pause(mission, _objective.text, _detail.text, next, last)
	_refresh_overlays()


func set_menu(value: bool) -> void:
	if value:
		show_pause("", "", "")
		return
	layer = PLAY_LAYER
	menu_visible = false
	menu.close()
	save_settings()
	_refresh_overlays()


func _refresh_overlays() -> void:
	var shown := not _cinematic and not menu_visible
	_heading.visible = shown and not (_subtitles != null and _subtitles.visible)
	var keyed := _keyed(_hint.text)
	_hint.visible = shown and keyed.is_empty()
	prompt.visible = shown and not keyed.is_empty()
	objective_marker.visible = shown
	seen_marks.visible = shown
	_text_card.visible = shown and _text_timer > 0.0
	phone_video.shown = shown
	_notice.visible = shown
	mission_map.visible = shown
	_backing.visible = shown
	if not shown:
		_meters.visible = false
	van_guide.visible = not _cinematic
	if _subtitle_layer != null:
		_subtitle_layer.visible = not menu_visible


func set_objective(title: String, detail: String) -> void:
	if title != "" and title != _objective.text:
		cue("objective_chime")
	_objective.text = title
	_detail.text = detail
	_detail.visible = not detail.is_empty()


func set_hint(words: String) -> void:
	_hint.text = words
	var keyed := _keyed(words)
	if not keyed.is_empty():
		_prompt_key.text = keyed[0]
		_prompt_label.text = keyed[1]
		var width := prompt.get_combined_minimum_size().x
		prompt.offset_left = -width / 2.0
		prompt.offset_right = width / 2.0
	_refresh_overlays()


## One key and what it does ("E  Get in the van"), as [key, action]; [] for anything else, the
## controls taught at the right ("W / S  Accelerate / brake").
func _keyed(words: String) -> Array:
	var parts := words.split("  ", false, 1)
	if parts.size() != 2 or parts[0].length() != 1 or "\n" in words:
		return []
	return [parts[0], parts[1].strip_edges()]


## Where the objective sends the player (#358): its marker in the world, its pin on the map and
## its distance beside the objective, measured from `from` (the van, or Ethan on foot).
func set_target(point: Vector3, from: Vector3, camera: Camera3D, on_foot: bool) -> void:
	target = point
	objective_marker.point_at(point, from, camera, on_foot)
	mission_map.set_target(point)


func _build_readout(root: Control) -> void:
	_readout = PanelContainer.new()
	_readout.name = "DriveReadout"
	_readout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_readout.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_readout.anchor_left = 1.0
	_readout.anchor_right = 1.0
	_readout.anchor_top = 1.0
	_readout.anchor_bottom = 1.0
	_readout.offset_right = -HINT_MARGIN
	_readout.offset_bottom = -MissionMap.MARGIN
	_readout.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_readout.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_readout.visible = false
	root.add_child(_readout)
	_gauge = VanGauge.new()
	_gauge.name = "VanGauge"
	_gauge.font = LETTERING
	_readout.add_child(_gauge)


## The van's speed (km/h, as its gauges read), gear, health (0 to 100) and headlights ("off",
## "low", "high") on the corner's analog dial (C90, `van_gauge.gd`), when the app shows it: in third
## person at the wheel, where the dashboard is out of sight; never during a cutscene or menu.
func set_drive_readout(shown: bool, speed_kmh: float, gear: int, health: float = 100.0,
		beams: String = "low") -> void:
	var now := shown and not _cinematic and not menu_visible
	_readout.visible = now
	var letter := "R" if gear < 0 else ("N" if gear == 0 else "D")
	_gauge.show_state(speed_kmh, letter, health, beams)
	_readout_text = "%d km/h  %s" % [roundi(speed_kmh), letter] if now else ""


## What the corner reads ("" when hidden).
func drive_readout() -> String:
	return _readout_text if _readout.visible else ""


func _build_combat(root: Control) -> void:
	_hit_edge = ColorRect.new()
	_hit_edge.name = "HitEdge"
	_hit_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hit_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit_edge.color = Color(0.55, 0.0, 0.0, 0.0)
	root.add_child(_hit_edge)
	_combat = PanelContainer.new()
	_combat.name = "WeaponCard"
	_combat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card := StyleBoxFlat.new()
	card.bg_color = Color(0.02, 0.025, 0.03, 0.72)
	card.set_corner_radius_all(10)
	card.content_margin_left = 16.0
	card.content_margin_right = 20.0
	card.content_margin_top = 8.0
	card.content_margin_bottom = 8.0
	_combat.add_theme_stylebox_override("panel", card)
	_combat.anchor_left = 1.0
	_combat.anchor_right = 1.0
	_combat.offset_right = -HINT_MARGIN
	_combat.offset_top = CARD_TOP
	_combat.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(_combat)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 14)
	_combat.add_child(row)
	_rifle = RifleShape.new()
	_rifle.name = "RifleShape"
	_rifle.custom_minimum_size = Vector2(96.0, 32.0)
	_rifle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_rifle)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", -6)
	row.add_child(column)
	_ammo = _lettered(_label("", 30))
	_ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_ammo)
	var kind := _lettered(_label("M16", 13, Color("9aa0a3")))
	kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(kind)
	_combat.visible = false
	_health_bar = ColorRect.new()
	_health_bar.name = "HealthBar"
	_health_bar.color = Color(0.0, 0.0, 0.0, 0.55)
	_health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health_bar.anchor_top = 1.0
	_health_bar.anchor_bottom = 1.0
	_health_bar.offset_left = MissionMap.MARGIN
	_health_bar.offset_right = MissionMap.MARGIN + MissionMap.MAP_SIZE.x
	_health_bar.offset_top = -MissionMap.MARGIN + HEALTH_GAP
	_health_bar.offset_bottom = -MissionMap.MARGIN + HEALTH_GAP + HEALTH_HIGH
	root.add_child(_health_bar)
	_health_fill = ColorRect.new()
	_health_fill.color = HEALTH_GREEN
	_health_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health_fill.size = Vector2(MissionMap.MAP_SIZE.x, HEALTH_HIGH)
	_health_bar.add_child(_health_fill)
	var heart := HealthIcon.new()
	heart.name = "HealthIcon"
	_health_bar.add_child(heart)
	heart.position = Vector2(-heart.custom_minimum_size.x - 6.0, (HEALTH_HIGH
		- heart.custom_minimum_size.y) / 2.0)
	heart.size = heart.custom_minimum_size
	_health_bar.visible = false
	_crosshair = Control.new()
	_crosshair.name = "Crosshair"
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	root.add_child(_crosshair)
	for tick: Rect2 in [Rect2(-1.0, -9.0, 2.0, 5.0), Rect2(-1.0, 4.0, 2.0, 5.0),
			Rect2(-9.0, -1.0, 5.0, 2.0), Rect2(4.0, -1.0, 5.0, 2.0), Rect2(-1.0, -1.0, 2.0, 2.0)]:
		var shade := ColorRect.new()
		shade.color = Color(0.0, 0.0, 0.0, 0.6)
		shade.position = tick.position - Vector2.ONE
		shade.size = tick.size + Vector2.ONE * 2.0
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_crosshair.add_child(shade)
		var mark := ColorRect.new()
		mark.color = Color(0.95, 0.95, 0.92, 0.9)
		mark.position = tick.position
		mark.size = tick.size
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_crosshair.add_child(mark)
	_crosshair.visible = false


func _build_meters(root: Control) -> void:
	_meters = PanelContainer.new()
	_meters.name = "Meters"
	_meters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.008, 0.012, 0.016, 0.62)
	panel.set_corner_radius_all(10)
	panel.content_margin_left = 12.0
	panel.content_margin_right = 12.0
	panel.content_margin_top = 8.0
	panel.content_margin_bottom = 8.0
	_meters.add_theme_stylebox_override("panel", panel)
	_meters.anchor_left = 1.0
	_meters.anchor_right = 1.0
	_meters.offset_right = -HINT_MARGIN
	_meters.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(_meters)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 7)
	_meters.add_child(column)
	for index in range(METER_ROWS.size()):
		var row := HBoxContainer.new()
		row.name = METER_ROWS[index]
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 8)
		column.add_child(row)
		var icon := MeterIcon.new()
		icon.name = "Icon"
		icon.kind = METER_ICONS[index]
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
		var segments := MeterSegments.new()
		segments.name = "Segments"
		segments.colour = METER_COLOURS[index]
		segments.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(segments)
		var number := _lettered(_label("", 15))
		number.name = "Value"
		number.custom_minimum_size.x = 36.0
		row.add_child(number)
		_meter_rows.append(row)
		_meter_segments.append(segments)
		_meter_numbers.append(number)
	_place_meters()
	_meters.visible = false


## The strip at the top right, under the rifle's card while that shows; a text message below the
## strip while it shows.
func _place_meters() -> void:
	var top := CARD_TOP
	if _combat.visible:
		top += _combat.get_combined_minimum_size().y + METERS_UNDER_CARD
	_meters.offset_top = top
	_meters.offset_bottom = top
	var under := top + _meters.get_combined_minimum_size().y + METERS_UNDER_CARD
	_text_card.offset_top = maxf(TEXT_TOP, under) if _meters.visible else TEXT_TOP


## His health, stealth (how close a guard is to spotting him; full, they open fire) and strength,
## each 0..100, on foot in danger; a row given a value below 0 is left out (a chase shows health
## alone).
func show_meters(health: float, stealth: float, strength: float) -> void:
	_meter_values = Vector3(health, stealth, strength)
	for index in range(_meter_rows.size()):
		var value := _meter_values[index]
		_meter_rows[index].visible = value >= 0.0
		_meter_segments[index].set("value", value)
		_meter_numbers[index].text = "%d%%" % roundi(clampf(value, 0.0, 100.0))
	_meter_segments[0].set("colour", VanGauge.band(clampf(health / 100.0, 0.0, 1.0)))
	_meters.visible = not _cinematic and not menu_visible
	_place_meters()
	_health_bar.visible = false


func hide_meters() -> void:
	_meters.visible = false
	_place_meters()
	_health_bar.visible = _combat.visible


## The meters shown (health, stealth, strength), or (-1, -1, -1) while they are hidden.
func meters() -> Vector3:
	return _meter_values if _meters.visible else Vector3(-1.0, -1.0, -1.0)


## His rifle and health while he is armed on foot; the crosshair while he aims; a red wash
## over the screen a moment each time his health falls.
func show_combat(magazine: int, reserve: int, health: float, aiming: bool,
		reloading: bool) -> void:
	_combat.visible = not _cinematic and not menu_visible
	_place_meters()
	_health_bar.visible = _combat.visible and not _meters.visible
	_ammo.text = "RELOADING" if reloading else "%d / %d" % [magazine, reserve]
	_health_fill.size = Vector2(MissionMap.MAP_SIZE.x * clampf(health / 100.0, 0.0, 1.0),
		HEALTH_HIGH)
	_crosshair.visible = aiming
	if health < _last_health - 0.01:
		_hit_edge.color.a = 0.35
	_last_health = health


func hide_combat() -> void:
	if _combat.visible or _crosshair.visible or _health_bar.visible:
		_combat.visible = false
		_crosshair.visible = false
		_health_bar.visible = false
		_place_meters()
	_last_health = 100.0


## The rounds shown, as "magazine / spare" ("" when not armed).
func ammo_text() -> String:
	return _ammo.text if _combat.visible else ""


## Shows a line and speaks it in its speaker's voice when it has one (C94).
func show_subtitle(speaker: String, words: String) -> void:
	_voices.call("say", speaker, words)
	_speaker.text = speaker
	_words.text = words
	_subtitles.visible = true
	_refresh_overlays()
	_place_subtitles()


## Above the objective when it shows (its height follows its lines), at the foot when it does not
## (while someone talks the objective gives way to the subtitle, C83).
func _place_subtitles() -> void:
	var foot := SUBTITLE_FOOT
	if _heading.is_visible_in_tree():
		foot = maxf(foot, OBJECTIVE_FOOT + _heading.size.y + SUBTITLE_GAP)
	_subtitle_holder.offset_bottom = -foot
	_subtitle_holder.offset_top = -foot - SUBTITLE_HEIGHT


func clear_subtitle() -> void:
	_subtitles.visible = false
	_refresh_overlays()


func subtitle() -> String:
	return "%s: %s" % [_speaker.text, _words.text] if _subtitles.visible else ""


func show_document(words: String) -> void:
	_sheet.clear()
	_sheet.push_font(_typewriter, 17)
	_sheet.push_color(Color("23252b"))
	_sheet.add_text(words)
	_sheet.pop()
	_sheet.pop()
	poster_photo.show_for(words)
	_document.visible = not phone_video.play_note(words, get_parent())


func sign_document(signature: String) -> void:
	_sheet.push_font(_handwriting, 26)
	_sheet.push_color(Color("1d3a7a"))
	_sheet.add_text(" " + signature)
	_sheet.pop()
	_sheet.pop()


func hide_document() -> void:
	_document.visible = false


func document_visible() -> bool:
	return _document.visible


## The page's words while it shows, else the words of the video playing in its place, else "".
func document_text() -> String:
	return _sheet.get_parsed_text() if _document.visible else phone_video.description()


func set_cinematic(value: bool) -> void:
	_cinematic = value
	_refresh_overlays()


func fade(to: float, seconds: float) -> Tween:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", to, seconds)
	return tween


## The screen black at once, as a fade's end: for a cutscene that ends in black.
func cover() -> void:
	_fade.modulate.a = 1.0


## Whether the screen is black (a fade's end, or covered).
func covered() -> bool:
	return _fade.modulate.a > 0.99


func reveal(seconds: float) -> Tween:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 0.0, seconds).from(1.0)
	return tween


## Plays the play screen's cue `name` (C85, `game/features/audio/ui/`): a new objective's chime, a
## text's tone, a checkpoint saved, a mission complete, being caught. On the Master bus, heard while
## paused, as the screen is.
func cue(name: String) -> void:
	if _cue == null:
		_cue = AudioStreamPlayer.new()
		_cue.name = "CueSound"
		_cue.max_polyphony = 2
		add_child(_cue)
	_cue.stream = load(CUES + name + ".wav") as AudioStream
	_cue.volume_db = float(CUE_DB.get(name, -10.0))
	_cue.play()
	played[name] = int(played.get(name, 0)) + 1


func notify(words: String) -> void:
	_notice.text = words
	_notice_timer = 4.0


## The help box at the upper left (C83): built empty, filled by `set_help`.
func _build_help(root: Control) -> void:
	_help_box = PanelContainer.new()
	_help_box.name = "HelpBox"
	_help_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.02, 0.025, 0.03, 0.8)
	panel.set_corner_radius_all(10)
	panel.border_width_left = 3
	panel.border_color = Color(1.0, 0.72, 0.3, 0.95)
	panel.content_margin_left = 18.0
	panel.content_margin_right = 18.0
	panel.content_margin_top = 12.0
	panel.content_margin_bottom = 12.0
	panel.shadow_color = Color(0.0, 0.0, 0.0, 0.3)
	panel.shadow_size = 10
	_help_box.add_theme_stylebox_override("panel", panel)
	_help_box.position = HELP_AT
	_help_box.custom_minimum_size = Vector2(HELP_WIDTH, 0.0)
	root.add_child(_help_box)
	_help_flow = HFlowContainer.new()
	_help_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_flow.add_theme_constant_override("h_separation", 6)
	_help_flow.add_theme_constant_override("v_separation", 6)
	_help_box.add_child(_help_flow)
	_help_box.modulate.a = 0.0
	_help_box.visible = false


## A short instruction in the help box, its keys in brackets drawn as key caps ("Press [ESC] for
## the pause menu."); "" fades the box away.
func set_help(words: String) -> void:
	if words == _help_text:
		return
	_help_text = words
	if words == "":
		return
	for child in _help_flow.get_children():
		_help_flow.remove_child(child)
		child.queue_free()
	var keys := RegEx.new()
	keys.compile("\\[([^\\]]+)\\]")
	var at := 0
	for found in keys.search_all(words):
		_help_words(words.substr(at, found.get_start() - at))
		_help_flow.add_child(_keycap(found.get_string(1), HELP_KEYS))
		at = found.get_end()
	_help_words(words.substr(at))


## The help box's sentence as read, keys and all ("" while it shows none).
func help_text() -> String:
	return _help_text.replace("[", "").replace("]", "")


func _help_words(words: String) -> void:
	for word in words.split(" ", false):
		var label := _lettered(_label(word, HELP_WORDS, Color("e8e9e4")))
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_help_flow.add_child(label)


## A key drawn as a key cap, as the prompt's.
func _keycap(key: String, font_size: int) -> PanelContainer:
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var keycap := StyleBoxFlat.new()
	keycap.bg_color = Color(0.91, 0.91, 0.89)
	keycap.set_corner_radius_all(5)
	keycap.border_width_bottom = 3
	keycap.border_color = Color(0.55, 0.56, 0.55)
	keycap.content_margin_left = 8.0
	keycap.content_margin_right = 8.0
	keycap.content_margin_top = 0.0
	keycap.content_margin_bottom = 0.0
	cap.add_theme_stylebox_override("panel", keycap)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var letter := _lettered(_label(key, font_size, Color(0.06, 0.07, 0.08)))
	letter.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.add_child(letter)
	return cap


## The rifle's shape on its card (C83): an M16 in profile, muzzle to the right, drawn to its
## 96 by 32 box (his gun since C68).
class RifleShape extends Control:
	const STOCK := [Vector2(0, 9), Vector2(27, 8), Vector2(27, 16), Vector2(5, 19), Vector2(0, 21)]
	const RECEIVER := [Vector2(27, 7), Vector2(50, 7), Vector2(50, 17), Vector2(27, 17)]
	const HANDLE := [Vector2(31, 3), Vector2(47, 3), Vector2(47, 7), Vector2(44, 7), Vector2(44, 5),
		Vector2(34, 5), Vector2(34, 7), Vector2(31, 7)]
	const GRIP := [Vector2(29, 17), Vector2(34, 17), Vector2(32, 28), Vector2(26, 28)]
	const MAGAZINE := [Vector2(38, 17), Vector2(45, 17), Vector2(48, 30), Vector2(41, 31)]
	const HANDGUARD := [Vector2(50, 8), Vector2(73, 9), Vector2(73, 15), Vector2(50, 16)]
	const BARREL := [Vector2(73, 11), Vector2(96, 11), Vector2(96, 13), Vector2(73, 13)]
	const SIGHT := [Vector2(83, 6), Vector2(85, 6), Vector2(86, 11), Vector2(82, 11)]

	func _draw() -> void:
		var scale := size / Vector2(96.0, 32.0)
		var steel := Color(0.9, 0.9, 0.88)
		for part: Array in [STOCK, RECEIVER, HANDLE, GRIP, MAGAZINE, HANDGUARD, BARREL, SIGHT]:
			var points := PackedVector2Array()
			for point: Vector2 in part:
				points.append(point * scale)
			draw_colored_polygon(points, steel)
		var guard := PackedVector2Array([Vector2(34, 17) * scale, Vector2(34, 21) * scale,
			Vector2(39, 21) * scale])
		draw_polyline(guard, steel, 1.5 * scale.y, true)
		var dark := Color(0.45, 0.46, 0.46)
		for rib in range(4):
			var x := 54.0 + rib * 5.0
			draw_line(Vector2(x, 9.5) * scale, Vector2(x, 14.5) * scale, dark, 1.0, true)
		draw_line(Vector2(29, 12) * scale, Vector2(49, 12) * scale, dark, 1.0, true)
