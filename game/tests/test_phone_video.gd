extends SceneTree
## The phone's video and the poster's photo (the author, watching Mission 3 in the walkthrough
## film, of the dispatcher's video: "play the real video on phone here?? why are you just showing
## text notes.????"; of the MISSING poster: "add a character photo as well to this."). Paying at
## the gas station sends the dispatcher's threat and his video (C79: the hit, recorded by the bus
## shelter's camera): the video plays on Ethan's phone, held in frame beside the text, rendered
## live from the shelter camera's own view of the crossing, about 14 s, in place of the text note.
## Mission 2's MISSING poster shows the struck man's portrait, rendered from his own model, beside
## its unchanged words. Neither changes the game's state: they only display.
## The video arrives as paying sends it (the mission's text_received and paper_shown, labelled), so
## the check does not hang on the station's walk-in store; test_gas_station plays the walk itself.

const START_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=0\n"
const LastRun = preload("res://features/missions/last_run/last_run.gd")
const WrongCargo = preload("res://features/missions/the_wrong_cargo/the_wrong_cargo.gd")
const PEDESTRIAN := "res://features/characters/pedestrian/pedestrian.glb"
const SHELTER_FOV := 62.0
const LENGTH := Vector2(13.5, 14.5)

var _checks: int = 0
var _failures: int = 0
var _scratch: String
var _app: Node3D
var _van: CharacterBody3D
var _driver: CharacterBody3D
var _hud: CanvasLayer
var _run: Node


func _initialize() -> void:
	call_deferred("_run_checks")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run_checks() -> void:
	create_timer(400.0, true, false, true).timeout.connect(_timeout)
	_scratch = OS.get_temp_dir().path_join("blackridge-phone-video-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	await _start()
	var found: Variant = _hud.get("phone_video")
	var phone: Control = found if found is Control else null
	await _check_video(phone)
	await _check_poster()
	_finish()


func _check_video(phone: Control) -> void:
	var before := _state()
	var saved := FileAccess.get_file_as_string(_scratch)
	var lights := _app.find_children("*", "Light3D", true, false).size()
	_run.emit_signal("text_received", LastRun.DISPATCHER, LastRun.DISPATCH_TEXT)
	_run.emit_signal("paper_shown", LastRun.VIDEO)
	await _ticks(10)
	var started := Time.get_ticks_msec()
	var ready := phone != null and phone.has_method("playing") and phone.has_method("seconds")
	var screen: Variant = phone.get("screen") if ready else null
	var shown_screen := false
	if ready and screen is SubViewport:
		for rect: Node in phone.find_children("*", "TextureRect", true, false):
			if (rect as TextureRect).texture == (screen as SubViewport).get_texture():
				shown_screen = (rect as TextureRect).is_visible_in_tree()
	var length := float(phone.call("seconds")) if ready else 0.0
	_check(ready and phone.is_visible_in_tree() and bool(phone.call("playing")) and shown_screen
		and length >= LENGTH.x and length <= LENGTH.y,
		"P1: the video arrives on a phone held in frame (%s), its screen a SubViewport " % (ready
		and phone.is_visible_in_tree()) + "shown on it (%s), playing (%s) for about 14 s " % [
		shown_screen, ready and bool(phone.call("playing"))] + "(%.1f s)" % length)
	var page := String(_hud.call("document_text"))
	var text := String(_hud.call("text_message"))
	var card := _hud.get("_text_card") as Control
	var beside := ready and card != null and card.is_visible_in_tree() \
		and not card.get_global_rect().intersects(phone.get_global_rect())
	_check(not bool(_hud.call("document_visible")) and page.contains("BR 048")
		and text.contains("berth 2") and beside,
		"P1b: in place of the text note (its page shown: %s; the clip's words kept " % bool(
		_hud.call("document_visible")) + "for it: %s), the TEXT kept beside the phone " % (
		page.contains("BR 048")) + "(\"%s\", clear of it: %s)" % [text.left(40), beside])
	if not ready or not screen is SubViewport:
		_check(false, "P2, P3, P5: the phone's video can be checked (no phone or screen)")
		return
	var camera := (screen as SubViewport).get_camera_3d()
	var crossing := _app.get_node("IndustrialLoop").get("crossing") as Node3D
	var view: Transform3D = crossing.call("camera_view")
	var at_lens := camera != null and camera.global_position.distance_to(view.origin) < 0.02 \
		and (-camera.global_basis.z).dot(-view.basis.z) > 0.999
	var stamp := String(phone.call("stamp")) if phone.has_method("stamp") else ""
	var rec := false
	for label: Node in phone.find_children("*", "Label", true, false):
		var shown := (label as Label).is_visible_in_tree()
		rec = rec or ((label as Label).text.contains("REC") and shown)
	_check(at_lens and absf(camera.fov - SHELTER_FOV) < 0.5 and stamp.begins_with("THU  23:52")
		and rec, "P2: its camera is the shelter camera's own view (%s, fov %.1f), the CCTV " % [
		at_lens, camera.fov if camera != null else -1.0] + "time \"%s\" and REC shown " % stamp
		+ "(%s)" % rec)
	var impact := float(phone.call("impact_at")) if phone.has_method("impact_at") else 99.0
	var replaying := false
	while bool(phone.call("playing")) and float(phone.call("time")) < impact:
		replaying = replaying or bool(_van.get("replaying"))
		await physics_frame
	var frame := Rect2(Vector2.ZERO, Vector2((screen as SubViewport).size))
	var marks := {"van": phone.call("van_nose") if phone.has_method("van_nose") else Vector3.INF,
		"man": phone.call("man_point") if phone.has_method("man_point") else Vector3.INF,
		"crossing": crossing.get("centre")}
	var inside := []
	for mark: String in marks:
		var point: Vector3 = marks[mark]
		if point != Vector3.INF and not camera.is_position_behind(point) \
				and frame.has_point(camera.unproject_position(point)):
			inside.append(mark)
	var van_at := marks["van"] as Vector3
	var man_at := marks["man"] as Vector3
	_check(inside.size() == 3 and van_at.distance_to(man_at) < 2.0,
		"P3: at the hit (%.1f s in) the van, the man and the crossing are in the frame (%s), " % [
		impact, inside] + "the van's nose at the man (%.2f m)" % van_at.distance_to(man_at))
	var zoomed := float(phone.call("zoomed_at")) if phone.has_method("zoomed_at") else 99.0
	while bool(phone.call("playing")) and float(phone.call("time")) < zoomed:
		replaying = replaying or bool(_van.get("replaying"))
		await physics_frame
	var plate: Vector3 = phone.call("plate_point") if phone.has_method("plate_point") \
		else Vector3.INF
	var across := 0.0
	if plate != Vector3.INF and not camera.is_position_behind(plate):
		var side := camera.global_basis.x * 0.26
		across = camera.unproject_position(plate + side).distance_to(camera.unproject_position(
			plate - side))
	_check(across >= 100.0 and frame.has_point(camera.unproject_position(plate)),
		"P3b: then the video holds the frame and zooms in on the van's plate, BR 048, until " +
		"it is %.0f px across a %d px frame" % [across, int(frame.size.x)])
	while bool(phone.call("playing")) and Time.get_ticks_msec() - started < 30000:
		replaying = replaying or bool(_van.get("replaying"))
		await physics_frame
	var ran := float(phone.call("time"))
	await _ticks(90)
	var after := _state()
	var left := _app.find_children("*", "Light3D", true, false).size()
	_check(not phone.is_visible_in_tree() and ran >= LENGTH.x and not bool(phone.call("staged"))
		and left == lights, "P1c: it plays its %.1f s and puts the phone away (%s), its van and " %
		[ran, not phone.is_visible_in_tree()] + "man gone from the crossing (%s), the " % (
		not bool(phone.call("staged"))) + "world's lights as before (%d, %d)" % [lights, left])
	_check(after == before and not replaying and FileAccess.get_file_as_string(_scratch) == saved,
		"P5: the phone only displays: the mission, the van and Ethan as they were (%s), the " % (
		after == before) + "real van never replayed (%s), the save untouched" % (not replaying))


func _check_poster() -> void:
	_hud.call("show_document", WrongCargo.POSTER)
	await _ticks(5)
	var found: Variant = _hud.get("poster_photo")
	var photo: TextureRect = found if found is TextureRect else null
	var page := _hud.get("_document") as Control
	var sheet := _hud.get("_sheet") as Control
	var texture: Variant = photo.texture if photo != null else null
	var portrait: SubViewport = null
	if texture is ViewportTexture:
		for viewport: Node in photo.find_children("*", "SubViewport", true, false):
			if (viewport as SubViewport).get_texture() == texture:
				portrait = viewport as SubViewport
	var his := false
	var framed := false
	if portrait != null:
		for model: Node in portrait.find_children("*", "Node3D", true, false):
			his = his or model.scene_file_path == PEDESTRIAN
		var camera := portrait.get_camera_3d()
		var head: Variant = photo.call("head_point") if photo.has_method("head_point") else null
		if camera != null and head is Vector3:
			var at := camera.unproject_position(head)
			var size := Vector2(portrait.size)
			framed = not camera.is_position_behind(head) and absf(at.x - size.x / 2.0) \
				< size.x * 0.1 and at.y > size.y * 0.2 and at.y < size.y * 0.6
	var beside := photo != null and sheet != null and page != null \
		and page.is_ancestor_of(photo) \
		and photo.get_global_rect().end.x <= sheet.get_global_rect().position.x + 1.0
	var words := String(_hud.call("document_text"))
	_check(photo != null and photo.is_visible_in_tree() and portrait != null and his and framed
		and beside and words == WrongCargo.POSTER,
		"P4: the MISSING poster shows a photo (%s) rendered from the man's own model (%s), " % [
		photo != null and photo.is_visible_in_tree(), his] + "head and shoulders (%s), " % framed
		+ "on the poster beside its words (%s), the words unchanged (%s)" % [beside,
		words == WrongCargo.POSTER])
	_hud.call("show_document", LastRun.PHONE)
	await _ticks(5)
	var other := photo != null and not photo.is_visible_in_tree() \
		and String(_hud.call("document_text")) == LastRun.PHONE
	_hud.call("hide_document")
	_check(other, "P4b: another page shows no photo, its words as they were (%s)" % other)


func _state() -> Array:
	return [_run.get("stage"), _run.get("station_step"), _run.get("story"), _run.get("active"),
		_van.global_transform.origin.snapped(Vector3.ONE * 0.01), _driver.global_position.snapped(
		Vector3.ONE * 0.05), bool(_van.get("occupied"))]


func _start() -> void:
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(START_SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate()
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	await _ticks(20)
	_van = _app.get_node("FreightVan")
	_driver = _app.get("driver")
	_hud = _app.get("hud")
	_run = _app.get("run")


func _ticks(count: int) -> void:
	for tick in range(count):
		await physics_frame


func _timeout() -> void:
	_check(false, "The phone video's checks finish within 400 s")
	_finish()


func _finish() -> void:
	print("PHONE VIDEO RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	for suffix in ["", ".tmp", ".corrupt"]:
		if FileAccess.file_exists(_scratch + suffix):
			DirAccess.remove_absolute(_scratch + suffix)
	quit(1 if _failures > 0 else 0)
