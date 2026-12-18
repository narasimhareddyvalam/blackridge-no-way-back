extends SceneTree
## Rework Plan H, step 3 (C83, the author: "make sure everything is clickable and playable,
## professor is going to use ai agents to test our game"): every menu worked with the mouse alone,
## real clicks at each button's middle, as a player or an agent clicks:
## M1 on the title, SETTINGS opens the settings; the CONTROLS tab shows the controls; a click along
##    the Master slider sets the volume there; BACK goes back to the title.
## M2 CREDITS opens the credits; the wheel scrolls them; BACK goes back.
## M3 NEW GAME starts the game (the title gone, play running).
## M4 paused (Esc), SETTINGS opens the settings and BACK returns to the pause menu; RESUME goes back
##    to play.
## M5 paused, QUIT TO MAIN MENU asks first; its confirm button goes to the title.

const PROGRESS := "user://progress.cfg"
const SETTINGS := "user://settings.cfg"

var _checks: int = 0
var _failures: int = 0
var _app: Node3D
var _hud: CanvasLayer
var _menu: Control


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(140.0, true, false, true).timeout.connect(_timeout)
	var home := OS.get_environment("HOME")
	if not (home.ends_with("/.scratch-home") and OS.get_user_data_dir().begins_with(home + "/")):
		_check(false, "The mouse checks run only in scripts/run-test.sh's scratch home")
		_finish()
		return
	_clear_user()
	change_scene_to_packed(load("res://app/first_drive.tscn") as PackedScene)
	for frame in range(4):
		await process_frame
	_app = current_scene
	_hud = _app.get_node("DrivingHud")
	_menu = _hud.get("menu")
	await _check_settings()
	await _check_credits()
	await _check_new_game()
	await _check_pause_settings()
	await _check_main_menu()
	_clear_user()
	_finish()


func _screen() -> String:
	return String(_menu.call("screen"))


## A control on one of the menu's screens (its own children; the title also has a button named
## Credits).
func _node(screen: String, name: String) -> Control:
	var holder := _menu.get_node_or_null(screen)
	return holder.find_child(name, true, false) as Control if holder != null else null


func _click(control: Control, along := 0.5) -> void:
	if control == null:
		return
	var rect := control.get_global_rect()
	var at := root.get_final_transform() * Vector2(rect.position.x + rect.size.x * along,
		rect.get_center().y)
	var motion := InputEventMouseMotion.new()
	motion.position = at
	motion.global_position = at
	Input.parse_input_event(motion)
	await process_frame
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		Input.parse_input_event(event)
		await process_frame
	for frame in range(3):
		await process_frame


func _wheel(control: Control, notches: int) -> void:
	var at := root.get_final_transform() * control.get_global_rect().get_center()
	for notch in range(notches):
		for pressed in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_WHEEL_DOWN
			event.pressed = pressed
			event.position = at
			event.global_position = at
			Input.parse_input_event(event)
			await process_frame
	await process_frame


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await process_frame


func _check_settings() -> void:
	var on_title := _screen() == "title"
	await _click(_node("Title", "TitleSettings"))
	var opened := _screen() == "settings"
	await _click(_node("Settings", "ControlsTab"))
	var controls := _node("Settings", "ControlsList")
	var listed := controls != null and controls.is_visible_in_tree()
	await _click(_node("Settings", "AudioTab"))
	var master := _node("Settings", "Master") as HSlider
	var before := master.value if master != null else -1.0
	await _click(master, 0.8)
	var set_to := master.value if master != null else -1.0
	await _click(_node("Settings", "BackButton"))
	var back := _screen() == "title"
	_check(on_title and opened and listed and absf(set_to - 80.0) < 6.0 and back, ("M1: SETTINGS "
		+ "clicked opened the settings %s; CONTROLS showed the list %s; a click 80%% along the "
		+ "Master slider set it %.0f (from %.0f); BACK went back to the title %s") % [opened, listed,
		set_to, before, back])


func _check_credits() -> void:
	await _click(_node("Title", "Credits"))
	var opened := _screen() == "credits"
	var text := _node("Credits", "CreditsText") as RichTextLabel
	var top := text.get_v_scroll_bar().value if text != null else 0.0
	if text != null:
		await _wheel(text, 4)
	var scrolled := text != null and text.get_v_scroll_bar().value > top
	await _click(_node("Credits", "BackButton"))
	var back := _screen() == "title"
	_check(opened and scrolled and back, ("M2: CREDITS clicked opened them %s; the wheel scrolled "
		+ "them %s; BACK went back %s") % [opened, scrolled, back])


func _check_new_game() -> void:
	await _click(_node("Title", "NewGame"))
	for frame in range(90):
		await process_frame
	var playing := not paused and not bool(_hud.get("menu_visible"))
	_check(playing, ("M3: NEW GAME clicked started the game (paused %s, the menu up %s)")
		% [paused, _hud.get("menu_visible")])


func _check_pause_settings() -> void:
	await _key(KEY_ESCAPE)
	var paused_now := paused and _screen() == "pause"
	await _click(_node("Pause", "PauseSettings"))
	var opened := _screen() == "settings"
	await _click(_node("Settings", "BackButton"))
	var back := _screen() == "pause"
	await _click(_node("Pause", "Resume"))
	var resumed := not paused and not bool(_hud.get("menu_visible"))
	_check(paused_now and opened and back and resumed, ("M4: paused %s; SETTINGS clicked opened "
		+ "them %s; BACK went back to the pause menu %s; RESUME clicked went back to play %s")
		% [paused_now, opened, back, resumed])


func _check_main_menu() -> void:
	await _key(KEY_ESCAPE)
	await _click(_node("Pause", "MainMenu"))
	var asked := _screen() == "confirm"
	await _click(_node("Confirm", "ConfirmYes"))
	for frame in range(120):
		await process_frame
	var titled := _screen() == "title" and bool(_hud.get("menu_visible"))
	_check(asked and titled, ("M5: QUIT TO MAIN MENU clicked asked first %s; its confirm button "
		+ "clicked went to the title %s") % [asked, titled])


func _clear_user() -> void:
	for path in [PROGRESS, SETTINGS]:
		for suffix in ["", ".tmp", ".corrupt"]:
			if FileAccess.file_exists(path + suffix):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))


func _timeout() -> void:
	_check(false, "The mouse checks finish within 140 s")
	_finish()


func _finish() -> void:
	print("MOUSE MENUS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	quit(1 if _failures > 0 else 0)
