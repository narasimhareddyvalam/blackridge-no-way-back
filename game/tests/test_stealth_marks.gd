extends SceneTree
## The player's stealth marks (the author, 2026-12-20, on the F3 debug view in the walkthrough
## film: "we shouldnt show all details to the gamer, we should just show him stealth icons ...
## just add a icon on top of guards with circle meter, if the meter fills fully it means they saw
## ethan"). Over each guard whose meter is above nothing the HUD draws an eye in a ring that
## fills clockwise with it; the F3 debug view stays the developer's (R16, test_ai_debug). The
## marks read what the app gives them and write nothing. Guards are held and Ethan placed and
## turned (labelled placements, as test_escape and test_takedown do); how the guards see and
## decide is Assignment 9's tests'. Every reading is taken at the start of a physics tick, after
## the HUD has drawn and before the guards tick again.
## On Mission 2's escape (stage 3), the patrol guards (full at the catch, `sight` 1.0):
## S1 a guard whose meter is above 0 has an icon just over his head's projected screen point;
## S2 the ring's fill is his meter, 0 to 1: pale white under half, amber past it;
## S3 at 1.0 (he has seen Ethan: caught) the icon is full and red;
## S4 at 0 it fades out over about a second, then is hidden; hidden during a cutscene;
## S5 it never changes his state or meter: nothing changes from where the HUD reads him to his
##   next tick, and the marks' script writes nothing;
## S6 nothing is drawn for a guard behind the camera, though he sees Ethan.
## On Last Run's stage 3, Adrian's men at the airfield (full when a man is sure enough to fire,
## his meter at ATTACK_AT):
## S7 an armed man's ring fills with his meter over ATTACK_AT, amber past half, full and red
##   when he is sure;
## S8 taken down from behind by E, his icon is gone at once, not faded.
## What a headless run cannot show, how the icon looks over a guard, is the author's check.

const ESCAPE_SAVE := "[save]\nversion=2\nmission=\"the_wrong_cargo\"\n\n[cargo]\nstage=3\n"
const RUN_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
const MARKS_SCRIPT := "res://features/ui/driving_hud/seen_marks.gd"
## Where test_escape's E14 holds a guard (facing +X) and places Ethan in his cone in the open,
## 11.9 m off, and behind the parked forklift, hidden from him.
const HELD_AT := Vector3(218.0, 0.02, 124.0)
const OPEN := Vector3(229.0, 0.02, 128.5)
const HIDDEN := Vector3(233.0, 0.02, 124.0)
## The other two guards held far off, facing away from both places.
const AWAY_ONE := Vector3(150.0, 0.02, 160.0)
const AWAY_TWO := Vector3(160.0, 0.02, 165.0)
## Just over a man's head, in metres above his feet (he stands about 1.8 m).
const OVER_LOW := 1.9
const OVER_HIGH := 2.7
const NEAR_PIXELS := 40.0

var _checks := 0
var _failures := 0
var _scratch := ""
var _app: Node3D
var _hud: CanvasLayer
var _driver: CharacterBody3D
var _van: CharacterBody3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(290.0, true, false, true).timeout.connect(_timeout)
	_check_script_writes_nothing()
	await _open_app(ESCAPE_SAVE)
	await _frames(30)
	await _press("interact")
	await _frames(150)
	var escape := (_app.get("cargo") as Node).get("escape") as Node
	if escape == null:
		_check(false, "S1: on Mission 2's stage 3 the escape begins (no escape)")
		_finish()
		return
	var guards: Array = escape.get("guards")
	await _check_rise(guards)
	await _check_fade(guards)
	await _check_cutscene(guards)
	await _check_behind(guards)
	await _check_caught(guards, escape)
	await _frames(180)
	_app.queue_free()
	await _frames(5)
	await _open_app(RUN_SAVE)
	await _frames(30)
	var men: Array = ((_app.get("run") as Node).get("encounter") as Node).get("guards")
	for man: Node in men:
		man.set_physics_process(false)
	await _check_down(men[1] as Node3D)
	await _check_armed_rise(men[2] as Node3D)
	_finish()


## S5's second half: the marks' script holds no guard and writes nothing to one.
func _check_script_writes_nothing() -> void:
	var code := _code(MARKS_SCRIPT)
	var writes: Array = []
	for word in [".set(", ".call(", "sight =", "meter", ".value =", "state =", "board", "hold(",
			".reset(", "sees(", "taken_down", "emit(", "randf", "randi"]:
		if code.contains(word):
			writes.append(word)
	_check(writes.is_empty(), "S5: the marks' script only reads what it is given (%s)" % (
		"no write, call or random draw" if writes.is_empty() else "found %s" % [writes]))


## S1, S2, S5: held in the open in his cone, the guard's meter rises; over him an icon whose ring
## is his meter, pale white under half and amber past it; from each tick where the HUD reads him
## to his next tick his meter, branch and board are unchanged.
func _check_rise(guards: Array) -> void:
	var guard := _hold_three(guards)
	await _hide_and_forget(guards)
	await _stand(OPEN, guard.global_position)
	var unchanged := 0
	var drawn_frames := 0
	var fills_match := true
	var pale_at := -1.0
	var amber_at := -1.0
	var placed := true
	var near_head := false
	var count_seen := 0
	for frame in range(48):
		await process_frame
		var before := _snapshot(guard)
		await physics_frame
		var after := _snapshot(guard)
		unchanged += 1 if before == after else 0
		var sight := float(guard.get("sight"))
		var icon := _icon_over(guard)
		if not icon.is_empty():
			drawn_frames += 1
			fills_match = fills_match and absf(float(icon["fill"]) - sight) < 0.001
			if sight > 0.2 and sight < 0.45 and _is_pale(icon["colour"] as Color):
				pale_at = sight
			if sight > 0.55 and sight < 0.95 and _is_amber(icon["colour"] as Color):
				amber_at = sight
			if frame == 20:
				near_head = _just_over_head(guard, icon)
				count_seen = _icons().size()
		elif sight > 0.0:
			placed = false
		_place(OPEN)
	_check(placed and near_head and count_seen == 1, ("S1: while his meter is above 0, one icon "
		+ "is drawn, just over his head's projected point (every tick %s; over the head %s; "
		+ "%d icon)") % [placed, near_head, count_seen])
	_check(fills_match and drawn_frames > 30 and pale_at > 0.0 and amber_at > 0.0, ("S2: the "
		+ "ring's fill is his meter at every tick it shows (%s, %d ticks); pale white at %.2f, "
		+ "amber at %.2f") % [fills_match, drawn_frames, pale_at, amber_at])
	_check(unchanged == 48 and drawn_frames > 30, ("S5: from where the HUD reads him to his next "
		+ "tick, his meter, branch and board never change (%d of 48 ticks, the icon drawn on %d)")
		% [unchanged, drawn_frames])
	await _hide_and_forget(guards)


## S4: out of sight his meter drains; at 0 the icon fades over about a second, then is hidden.
func _check_fade(guards: Array) -> void:
	var guard := _hold_three(guards)
	await _hide_and_forget(guards)
	await _stand(OPEN, guard.global_position)
	for frame in range(24):
		_place(OPEN)
		await physics_frame
	_place(HIDDEN)
	var emptied_at := -1
	var drawn_while_seen := true
	var alphas: Array[float] = []
	var gone_at := -1
	for frame in range(150):
		_place(HIDDEN)
		await physics_frame
		var sight := float(guard.get("sight"))
		var icon := _icon_over(guard)
		if sight > 0.0:
			drawn_while_seen = drawn_while_seen and not icon.is_empty() \
				and is_equal_approx(float(icon["alpha"]), 1.0)
			continue
		if emptied_at < 0:
			emptied_at = frame
		if icon.is_empty():
			if gone_at < 0:
				gone_at = frame
		else:
			alphas.append(float(icon["alpha"]))
			if gone_at >= 0:
				gone_at = 99999
	var fading := alphas.size() > 1
	for index in range(1, alphas.size()):
		fading = fading and alphas[index] < alphas[index - 1]
	var seconds := float(gone_at - emptied_at) / 60.0 if gone_at >= 0 and emptied_at >= 0 \
		else -1.0
	_check(drawn_while_seen and emptied_at > 0 and fading and seconds >= 0.5 and seconds <= 1.2,
		("S4: draining, the icon stays (%s); at 0 it fades out (%s, %d ticks) and is hidden "
		+ "%.2f s later (0.5 to 1.2 s), and stays hidden") % [drawn_while_seen, fading,
		alphas.size(), seconds])


## S4: during a cutscene (the HUD as the app sets it when one plays, `set_cinematic`) nothing is
## drawn, though a guard sees Ethan; after it, the icon is back.
func _check_cutscene(guards: Array) -> void:
	var guard := _hold_three(guards)
	await _hide_and_forget(guards)
	await _stand(OPEN, guard.global_position)
	for frame in range(15):
		_place(OPEN)
		await physics_frame
	var shown_before := not _icon_over(guard).is_empty()
	_hud.call("set_cinematic", true)
	for frame in range(4):
		_place(OPEN)
		await physics_frame
	var during := _icons().size()
	var sight_during := float(guard.get("sight"))
	_hud.call("set_cinematic", false)
	for frame in range(2):
		_place(OPEN)
		await physics_frame
	var shown_after := not _icon_over(guard).is_empty()
	_check(shown_before and during == 0 and sight_during > 0.0 and shown_after, ("S4: in a "
		+ "cutscene nothing is drawn (%d icons, his meter %.2f); before it and after it, the icon "
		+ "(%s, %s)") % [during, sight_during, shown_before, shown_after])
	await _hide_and_forget(guards)


## S6: the camera turned away, the guard behind it sees Ethan's back; nothing is drawn for him.
## Turned back to him, it is.
func _check_behind(guards: Array) -> void:
	var guard := _hold_three(guards)
	await _hide_and_forget(guards)
	await _stand(OPEN, OPEN + Vector3(10.0, 0.0, 0.0))
	_driver.call("look_toward", Vector3(1.0, 0.0, 0.0))
	var behind := true
	var drawn := 0
	for frame in range(24):
		_place(OPEN)
		_driver.call("look_toward", Vector3(1.0, 0.0, 0.0))
		await physics_frame
		var camera := _camera()
		behind = behind and camera != null and camera.is_position_behind(_over(guard, 2.2))
		drawn += _icons().size()
	var sight := float(guard.get("sight"))
	_driver.call("look_toward", Vector3(-1.0, 0.0, 0.0))
	await _frames(2)
	var turned := not _icon_over(guard).is_empty()
	_check(behind and sight > 0.2 and drawn == 0 and turned, ("S6: a guard behind the camera "
		+ "who sees him (meter %.2f; behind %s) has nothing drawn (%d icons over 24 ticks); the "
		+ "camera turned back to him, his icon is (%s)") % [sight, behind, drawn, turned])
	await _hide_and_forget(guards)


## S3: kept in sight until the escape catches him, the icon is full and red.
func _check_caught(guards: Array, escape: Node) -> void:
	var guard := _hold_three(guards)
	await _hide_and_forget(guards)
	await _stand(OPEN, guard.global_position)
	var caught_before := int(escape.get("caught_count"))
	var icon := {}
	var sight := 0.0
	for frame in range(150):
		_place(OPEN)
		await physics_frame
		if int(escape.get("caught_count")) != caught_before:
			sight = float(guard.get("sight"))
			icon = _icon_over(guard)
			break
	var full := not icon.is_empty() and float(icon["fill"]) >= 0.999 \
		and _is_red(icon["colour"] as Color) and bool(icon.get("seen", false))
	_check(full and sight >= 0.999, ("S3: caught (his meter %.2f), the icon is full and red "
		+ "(%s)") % [sight, icon])


## S7: an armed man 8 m off, facing Ethan: his ring is his meter over ATTACK_AT, amber past half,
## full and red once he is sure.
func _check_armed_rise(man: Node3D) -> void:
	var toward := man.global_position
	var at := toward - man.global_basis.z * 8.0
	await _stand(at, toward)
	man.set_physics_process(true)
	var fills_match := true
	var amber := false
	var red := {}
	var drawn := 0
	for frame in range(90):
		await physics_frame
		var share := clampf(float((man.get("meter") as Object).get("value"))
			/ float(man.get("ATTACK_AT")), 0.0, 1.0)
		var icon := _icon_over(man)
		if icon.is_empty():
			continue
		drawn += 1
		fills_match = fills_match and absf(float(icon["fill"]) - share) < 0.001
		amber = amber or (share > 0.55 and share < 0.95 and _is_amber(icon["colour"] as Color))
		if share >= 0.999:
			red = icon
			break
	man.set_physics_process(false)
	var full := not red.is_empty() and float(red["fill"]) >= 0.999 \
		and _is_red(red["colour"] as Color)
	_check(fills_match and drawn > 10 and amber and full, ("S7: an armed man's ring is his meter "
		+ "over ATTACK_AT at every tick (%s, %d ticks), amber past half (%s), full and red when "
		+ "he is sure (%s)") % [fills_match, drawn, amber, red])


## S8: glimpsed (his meter a little up, under the takedown's limit), then held still while Ethan
## steps behind him: his icon shows; E takes him down, and the icon is gone at once.
func _check_down(man: Node3D) -> void:
	var toward := man.global_position
	await _stand(toward - man.global_basis.z * 6.0, toward)
	man.set_physics_process(true)
	for frame in range(8):
		await physics_frame
	man.set_physics_process(false)
	await _stand(toward + man.global_basis.z * 1.0, toward)
	await _frames(15)
	var before := _icon_over(man)
	await _press("interact")
	var down_at := -1
	var drawn_after := 0
	for frame in range(60):
		await physics_frame
		if down_at < 0 and String(man.get("state")) == "down":
			down_at = frame
		if down_at >= 0 and frame >= down_at + 2 and not _icon_over(man).is_empty():
			drawn_after += 1
	_check(not before.is_empty() and down_at >= 0 and drawn_after == 0, ("S8: his icon showed "
		+ "before (%s); taken down (%s), it is gone at once, never fading (%d ticks drawn after)")
		% [not before.is_empty(), down_at >= 0, drawn_after])


## Guard 0 held where E14 holds him, the other two far off facing away.
func _hold_three(guards: Array) -> Node3D:
	var facing_east := Basis(Vector3.UP, -PI / 2.0)
	(guards[0] as Node3D).call("hold", Transform3D(facing_east, HELD_AT))
	(guards[1] as Node3D).call("hold", Transform3D(Basis(Vector3.UP, PI / 2.0), AWAY_ONE))
	(guards[2] as Node3D).call("hold", Transform3D(Basis(Vector3.UP, PI / 2.0), AWAY_TWO))
	return guards[0] as Node3D


## Ethan behind the forklift until no guard's meter is up and no icon shows.
func _hide_and_forget(guards: Array) -> void:
	await _stand(HIDDEN, HELD_AT)
	await _forget(guards)


func _forget(guards: Array) -> void:
	for frame in range(240):
		var quiet := guards.all(func(g: Node3D) -> bool: return float(g.get("sight")) <= 0.0)
		if quiet and _icons().is_empty():
			return
		await physics_frame


func _snapshot(guard: Node3D) -> Array:
	var board := guard.get("board") as Dictionary
	return [float(guard.get("sight")), String(guard.get("state")),
		bool(board.get("seen", false)) if board != null else false]


func _icons() -> Array:
	var marks := _hud.get("seen_marks") as Control
	if marks == null or not marks.has_method("icons"):
		return []
	return marks.call("icons")


## The icon drawn nearest above this man's head, or {} for none within NEAR_PIXELS.
func _icon_over(man: Node3D) -> Dictionary:
	var camera := _camera()
	if camera == null or camera.is_position_behind(_over(man, 2.2)):
		return {}
	var head := camera.unproject_position(_over(man, 2.2))
	var best := {}
	var best_gap := NEAR_PIXELS
	for icon: Dictionary in _icons():
		var gap := (icon.get("at", Vector2.INF) as Vector2).distance_to(head)
		if gap < best_gap:
			best_gap = gap
			best = icon
	return best


func _just_over_head(man: Node3D, icon: Dictionary) -> bool:
	var camera := _camera()
	var low := camera.unproject_position(_over(man, OVER_LOW))
	var high := camera.unproject_position(_over(man, OVER_HIGH))
	var at := icon.get("at", Vector2.INF) as Vector2
	return absf(at.x - low.x) < 4.0 and at.y <= low.y and at.y >= high.y


func _over(man: Node3D, metres: float) -> Vector3:
	return man.global_position + Vector3.UP * metres


func _camera() -> Camera3D:
	return root.get_camera_3d()


func _is_pale(colour: Color) -> bool:
	return colour.s < 0.2 and colour.v > 0.8


func _is_amber(colour: Color) -> bool:
	return colour.h > 0.07 and colour.h < 0.15 and colour.s > 0.5 and colour.v > 0.7


func _is_red(colour: Color) -> bool:
	return (colour.h < 0.03 or colour.h > 0.97) and colour.s > 0.6 and colour.v > 0.6


func _open_app(save: String) -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-stealth-marks-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(save)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_hud = _app.get("hud") as CanvasLayer
	_driver = _app.get("driver") as CharacterBody3D
	_van = _app.get_node("FreightVan") as CharacterBody3D
	_app.call("_begin")
	if save == ESCAPE_SAVE:
		_start_escape_as_before()
	await _frames(10)


## The escape as Assignment 9 met it (test_escape, test_ai_debug): the mission brought there at
## once, Ethan in the van at door 3.
func _start_escape_as_before() -> void:
	var cargo := _app.get("cargo") as Node
	cargo.set("keys_handed_in", true)
	cargo.call("_begin_escape")
	var escape := cargo.get("escape") as Node
	escape.set("in_van_catch", true)
	escape.set("warned", false)


## Ethan stood at `at` facing `toward`, his camera looking that way (a labelled placement).
func _stand(at: Vector3, toward: Vector3) -> void:
	_app.call("_stand_ethan", at, toward)
	var facing := toward - at
	facing.y = 0.0
	_driver.call("look_toward", facing.normalized())
	await _frames(3)


func _place(at: Vector3) -> void:
	_driver.global_position = at
	_driver.velocity = Vector3.ZERO


func _code(path: String) -> String:
	var kept := PackedStringArray()
	for line in FileAccess.get_file_as_string(path).split("\n"):
		if not line.strip_edges().begins_with("#"):
			kept.append(line)
	return "\n".join(kept)


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _frames(count: int) -> void:
	for frame in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The stealth marks' checks finish within 290 s")
	_finish()


func _finish() -> void:
	print("STEALTH MARKS RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
