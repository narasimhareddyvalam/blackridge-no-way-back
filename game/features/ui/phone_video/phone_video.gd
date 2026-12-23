extends Control
## The dispatcher's video on Ethan's phone (the author, of the text note that stood in for it:
## "play the real video on phone here?? why are you just showing text notes.????"; C79: the hit,
## recorded by the bus shelter's camera). The phone is held in frame on its side at the lower
## right, beside the text card, and its screen plays the camera's 14 s live: a SubViewport sharing
## the world, its camera at the shelter camera's own view of the crossing (`bus_stop.gd`
## camera_view(), with Mission 1's footage field of view), drawn at the camera's 15 frames a second
## with the replay's clock (`hit_replay.gd`), grey and grainy as Mission 1's footage is
## (`film_look.gd`'s CCTV grade, here in its own camera's Environment, the world's untouched).
## Mission 1's tape is gone by Mission 3 (cleared after its replay, and never saved), so the hit is
## staged again for the camera, the same every time: a copy of the van's own model coming down the
## hill road in its lane with its high beams on, a copy of the man's own model stepping off the
## kerb onto the crossing, the van not stopping, the man thrown along its way (his own HitByVan
## clip). After the footage the sender's edit holds a frame before the hit and zooms in on the
## van's plate. Only its own copies move: the real van, the man and the mission are never touched,
## and the copies, with their lights, are gone when the phone is put away.
## Claude Code's choices, which no source gives: the van's 12.5 m/s (45 km/h) down the hill, its
## lane half way out from the centre line, the man's throw of 10 m (with his clip's own 1.6 m), the
## camera's infrared lamp, the phone's size and place, the zoom's hold.

const HitReplay = preload("res://features/missions/night_freight/hit_replay.gd")
const NightFreight = preload("res://features/missions/night_freight/first_drive.gd")
const BusStop = preload("res://features/environments/industrial_loop/bus_stop.gd")
const Pedestrian = preload("res://features/characters/pedestrian/pedestrian.gd")
const VanLook = preload("res://features/vehicles/freight_van/van_presentation.gd")
const FilmLook = preload("res://features/cinematics/film_look.gd")
const LETTERING = preload("res://features/ui/driving_hud/fonts/barlow_condensed_semibold.ttf")
## The note this plays in place of: its first line names the clip and its length.
const NOTE := "VIDEO  ·  0:14\n"
const LENGTH := 14.0
const PUT_AWAY := 0.6
## Mission 1's footage filled a 16:10 screen; the phone's screen keeps its frame.
const SCREEN := Vector2i(480, 300)
const BEZEL := 18
const MARGIN := Vector2(28.0, 64.0)
const FOOTAGE := 10.0
const IMPACT := 7.0
const PLATE_AT := 6.4
const ZOOM_SECONDS := 1.2
const ZOOM_SPAN := 1.6
const SPEED := 12.5
const BEFORE := 60
const AFTER := 25
const LANE := 0.5
const THROW := 8.4
const THROW_SECONDS := 0.9
## The HitByVan clip's moment of contact (it stands until 2.5 s and falls from 2.6 s; probed from
## the model), and the Idle clip's moment for his wait.
const HIT_FROM := 2.55
const IDLE_FROM := 0.5
## The van's model behind its body's centre (`van_presentation.gd`'s IVECO_PLACE, along it), its
## front plate's middle (`tools/art/convert_iveco.py`'s FRONT_PLATE), and its headlamps' glow.
const MODEL_BEHIND := 0.5
const PLATE := Vector3(0.0, 0.415, -3.03)
const LAMP_GLOW := 8.0
## The camera's infrared lamp, as a night camera's: it lights the crossing for the camera.
const INFRARED_ENERGY := 120.0
const INFRARED_RANGE := 45.0
const INFRARED_ANGLE := 38.0
const GRAIN := Vector2i(160, 100)
const GRAIN_FRAMES := 4
const GRAIN_SHADE := 0.16
const GRAIN_SEED := 4052
## Rain caught in the camera's lamp, a few streaks a frame, slanting with the world's wind
## (`van_presentation.gd`'s RAIN_SLANT); and the sender's box round the plate once zoomed in.
const RAIN_STREAKS := 46
const RAIN_LENGTH := Vector2(10.0, 22.0)
const RAIN_SHADE := Color(0.86, 0.86, 0.86, 0.3)
const PLATE_BOX := Vector2(186.0, 52.0)
const MARK := Color(1.0, 1.0, 1.0, 0.85)

## The crossing and the road it films: given, or read from the scene holding the HUD (its `world`).
var crossing: Node3D
var road: RefCounted
## Whether the HUD is showing (not in a cutscene or the menu); the phone shows only then.
var shown: bool = true:
	set(value):
		shown = value
		_show()
var screen: SubViewport
var camera: Camera3D
var _note := ""
var _t := -1.0
var _frame := -1
var _footage: TextureRect
var _grain: TextureRect
var _marks: Control
var _zoom := 0.0
var _grains: Array[ImageTexture] = []
var _label: Label
var _rec: Label
var _stamp: Label
var _clock: Label
var _header: Label
var _fill: ColorRect
var _stage: Node3D
var _van: Node3D
var _wheels: Array[Node3D] = []
var _wheel_rest: Array[Transform3D] = []
var _man: Node3D
var _man_player: AnimationPlayer
var _infrared: SpotLight3D
var _lane := PackedVector3Array()
var _lane_at := PackedFloat32Array()
var _kerb := Vector3.ZERO
var _across := Vector3.RIGHT
var _along := Vector3.FORWARD
var _step_out := 0.0
var _plate_view := Transform3D.IDENTITY
var _zoom_fov := 10.0


func _ready() -> void:
	name = "PhoneVideo"
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_right = -MARGIN.x
	offset_bottom = -MARGIN.y
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	var body := PanelContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var case := StyleBoxFlat.new()
	case.bg_color = Color("0e1012")
	case.border_color = Color("2c3036")
	case.set_border_width_all(2)
	case.set_corner_radius_all(26)
	case.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	case.shadow_size = 14
	case.set_content_margin_all(BEZEL)
	body.add_theme_stylebox_override("panel", case)
	add_child(body)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 6)
	body.add_child(column)
	_header = _text(15, Color("aeb4b9"))
	column.add_child(_header)
	column.add_child(_build_screen())
	column.add_child(_build_controls())
	visible = false
	set_physics_process(false)


func _build_screen() -> Control:
	var frame := Control.new()
	frame.name = "Screen"
	frame.custom_minimum_size = Vector2(SCREEN)
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen = SubViewport.new()
	screen.name = "ShelterCamera"
	screen.size = SCREEN
	screen.own_world_3d = false
	screen.transparent_bg = false
	screen.positional_shadow_atlas_size = 0
	screen.msaa_3d = Viewport.MSAA_DISABLED
	screen.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	frame.add_child(screen)
	camera = Camera3D.new()
	camera.name = "Lens"
	camera.fov = NightFreight.FOOTAGE_FOV
	camera.far = 400.0
	screen.add_child(camera)
	_footage = TextureRect.new()
	_footage.texture = screen.get_texture()
	_footage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_footage.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_footage.stretch_mode = TextureRect.STRETCH_SCALE
	_footage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(_footage)
	_grain = TextureRect.new()
	_grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grain.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_grain.stretch_mode = TextureRect.STRETCH_SCALE
	_grain.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_grain.modulate = Color(1.0, 1.0, 1.0, GRAIN_SHADE)
	_grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(_grain)
	var shade := TextureRect.new()
	var fade := GradientTexture2D.new()
	fade.gradient = Gradient.new()
	fade.gradient.set_color(0, Color(0.0, 0.0, 0.0, 0.0))
	fade.gradient.set_color(1, Color(0.0, 0.0, 0.0, float(FilmLook.CCTV_GRADE["vignette"])))
	fade.gradient.set_offset(0, 0.45)
	fade.fill = GradientTexture2D.FILL_RADIAL
	fade.fill_from = Vector2(0.5, 0.5)
	fade.fill_to = Vector2(1.0, 1.0)
	shade.texture = fade
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(shade)
	_marks = Control.new()
	_marks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	frame.add_child(_marks)
	_label = _text(14, FilmLook.CCTV_INK, true)
	_label.text = NightFreight.SHELTER_CAMERA
	_label.position = Vector2(12.0, 8.0)
	frame.add_child(_label)
	_rec = _text(14, Color(0.95, 0.12, 0.1), true)
	_rec.text = "• REC"
	_rec.anchor_left = 1.0
	_rec.anchor_right = 1.0
	_rec.offset_left = -62.0
	_rec.offset_top = 8.0
	frame.add_child(_rec)
	_stamp = _text(15, FilmLook.CCTV_INK, true)
	_stamp.anchor_top = 1.0
	_stamp.anchor_bottom = 1.0
	_stamp.offset_left = 12.0
	_stamp.offset_top = -28.0
	frame.add_child(_stamp)
	return frame


func _build_controls() -> Control:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	var track := ColorRect.new()
	track.color = Color("3a3f45")
	track.custom_minimum_size = Vector2(0.0, 4.0)
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(track)
	_fill = ColorRect.new()
	_fill.color = Color("e8e9e4")
	_fill.anchor_bottom = 1.0
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(_fill)
	_clock = _text(15, Color("cfd4d0"))
	row.add_child(_clock)
	return row


func _text(size: int, colour: Color, outlined: bool = false) -> Label:
	var label := Label.new()
	label.add_theme_font_override("font", LETTERING)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	if outlined:
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Plays the video if `words` are its note; whether they were. `holder` is the scene holding the
## HUD, read once for the world's crossing and road when they were not given.
func play_note(words: String, holder: Node = null) -> bool:
	if not words.begins_with(NOTE):
		return false
	if not is_instance_valid(crossing) or road == null:
		var world: Variant = holder.get("world") if holder != null else null
		if world is Node:
			crossing = (world as Node).get("crossing") as Node3D
			road = (world as Node).get("road") as RefCounted
	if not is_instance_valid(crossing) or road == null:
		return false
	stop()
	_note = words
	_header.text = words.get_slice("\n", 0)
	_stage_hit()
	_t = 0.0
	_frame = -1
	_advance(0.0)
	set_physics_process(true)
	_show()
	return true


## The phone put away and its copies gone; nothing if it is not out.
func stop() -> void:
	_t = -1.0
	_note = ""
	set_physics_process(false)
	if screen == null:
		return
	screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if _stage != null:
		_stage.queue_free()
	_stage = null
	_van = null
	_man = null
	_man_player = null
	_infrared = null
	_wheels.clear()
	_wheel_rest.clear()
	camera.environment = null
	_show()


func playing() -> bool:
	return _t >= 0.0 and _t < LENGTH


## Whether its van and man stand at the crossing.
func staged() -> bool:
	return _stage != null


func seconds() -> float:
	return LENGTH


func time() -> float:
	return maxf(_t, 0.0)


func impact_at() -> float:
	return IMPACT


## When the zoom on the plate has come in.
func zoomed_at() -> float:
	return FOOTAGE + ZOOM_SECONDS


## The note's words while the phone is out (the clip's words, for whoever reads the page), else "".
func description() -> String:
	return _note


func stamp() -> String:
	return _stamp.text


func van_nose() -> Vector3:
	if _van == null:
		return Vector3.INF
	return _van.global_transform * Vector3(0.0, 0.8, -HitReplay.NOSE - MODEL_BEHIND)


func man_point() -> Vector3:
	if _man == null:
		return Vector3.INF
	return _man.global_position + Vector3.UP * 0.9


func plate_point() -> Vector3:
	return _van.global_transform * PLATE if _van != null else Vector3.INF


func _physics_process(delta: float) -> void:
	_advance(delta)


func _advance(delta: float) -> void:
	_t += delta
	if _t >= LENGTH + PUT_AWAY:
		stop()
		return
	var seconds_in := minf(_t, LENGTH)
	_rec.modulate.a = 1.0 if fmod(seconds_in, FilmLook.REC_BLINK) < FilmLook.REC_BLINK * 0.6 \
		else 0.0
	_fill.anchor_right = seconds_in / LENGTH
	_clock.text = "0:%02d / 0:%02d" % [int(seconds_in), int(LENGTH)]
	var frame := floori(seconds_in * HitReplay.FPS)
	if frame == _frame:
		return
	_frame = frame
	var story := _story_at(frame / HitReplay.FPS)
	_show_story(story)
	_aim(clampf((frame / HitReplay.FPS - FOOTAGE) / ZOOM_SECONDS, 0.0, 1.0))
	var clock := HitReplay.IMPACT_CLOCK + floori(story - IMPACT)
	_stamp.text = "%s  %02d:%02d:%02d" % [HitReplay.DAY, clock / 3600 % 24, clock / 60 % 60,
		clock % 60]
	if not _grains.is_empty():
		_grain.texture = _grains[frame % _grains.size()]
	_marks.queue_redraw()
	screen.render_target_update_mode = SubViewport.UPDATE_ONCE


## The footage's own time on the video's `t`: the camera's, then the held frame's.
func _story_at(t: float) -> float:
	return t if t < FOOTAGE else PLATE_AT


func _show() -> void:
	visible = shown and _t >= 0.0


## The hit staged for the camera: the lane down the hill road through the crossing, the van and
## the man as copies of their own models, the camera at the shelter camera's view, its lamp, and
## its own grade of the world's look.
func _stage_hit() -> void:
	_build_lane()
	_stage = Node3D.new()
	_stage.name = "Footage"
	screen.add_child(_stage)
	_van = VanLook.EXTERIOR_ART.instantiate() as Node3D
	_van.name = "Van"
	_stage.add_child(_van)
	for mesh: GeometryInstance3D in _van.find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lamps := _van.get_node_or_null("Headlights") as MeshInstance3D
	if lamps != null:
		var glow := StandardMaterial3D.new()
		glow.albedo_color = Color("fff0db")
		glow.emission_enabled = true
		glow.emission = Color("fff0db")
		glow.emission_energy_multiplier = LAMP_GLOW
		lamps.material_override = glow
	for label: String in VanLook.TYRES:
		var wheel := _van.get_node_or_null(label) as Node3D
		if wheel != null:
			_wheels.append(wheel)
			_wheel_rest.append(wheel.transform)
	for side: float in [-1.0, 1.0]:
		var beam := SpotLight3D.new()
		beam.position = Vector3(side * VanLook.HEADLIGHT.x, VanLook.HEADLIGHT.y - 0.16,
			VanLook.HEADLIGHT.z - MODEL_BEHIND)
		beam.light_color = Color("fff0db")
		beam.light_projector = VanLook.HIGH_BEAM
		beam.light_energy = VanLook.HIGH_BEAM_ENERGY
		beam.spot_range = VanLook.HIGH_BEAM_RANGE
		beam.spot_angle = 35.0
		beam.spot_angle_attenuation = 0.2
		beam.spot_attenuation = 1.0
		beam.rotation_degrees.x = VanLook.HIGH_BEAM_TILT
		beam.shadow_enabled = false
		beam.light_cull_mask = 1
		_van.add_child(beam)
	_man = Pedestrian.MODEL.instantiate() as Node3D
	_man.name = "Man"
	_stage.add_child(_man)
	_man.rotation.y = atan2(_across.x, _across.z)
	var players := _man.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		_man_player = players[0] as AnimationPlayer
		_man_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var view: Transform3D = crossing.call("camera_view")
	camera.global_transform = view
	camera.fov = NightFreight.FOOTAGE_FOV
	camera.current = true
	_infrared = SpotLight3D.new()
	_infrared.name = "InfraredLamp"
	_stage.add_child(_infrared)
	_infrared.global_transform = view
	_infrared.light_energy = INFRARED_ENERGY
	_infrared.spot_range = INFRARED_RANGE
	_infrared.spot_angle = INFRARED_ANGLE
	_infrared.spot_attenuation = 1.0
	_infrared.shadow_enabled = false
	camera.environment = _grade()
	_show_story(PLATE_AT)
	var plate := plate_point()
	_plate_view = Transform3D(Basis.looking_at(plate - view.origin, Vector3.UP), view.origin)
	var aspect := float(SCREEN.x) / float(SCREEN.y)
	_zoom_fov = rad_to_deg(2.0 * atan(ZOOM_SPAN * 0.5 / aspect / maxf(view.origin.distance_to(
		plate), 1.0)))
	if _grains.is_empty():
		_make_grain()


## The lane the van keeps, down the road through the crossing: each sample half way out from the
## centre line to its right, the way it comes down (the shelter stands past the crossing that
## way, `bus_stop.gd`); and the man's kerb, on that side, and his way across.
func _build_lane() -> void:
	var points: PackedVector3Array = road.get("points")
	var widths: Variant = road.get("half_widths")
	var count := points.size()
	var middle := int(crossing.get("index"))
	_lane.clear()
	_lane_at.clear()
	var run := 0.0
	for step in range(-BEFORE, AFTER + 1):
		var at := posmod(middle + step, count)
		var ahead := points[posmod(at + 1, count)] - points[posmod(at - 1, count)]
		var right := Vector3(-ahead.z, 0.0, ahead.x).normalized()
		var point := points[at] + right * float(widths[at]) * LANE
		if not _lane.is_empty():
			run += point.distance_to(_lane[_lane.size() - 1])
		_lane.append(point)
		_lane_at.append(run)
	var centre: Vector3 = crossing.get("centre")
	var half := float(widths[middle])
	var way := points[posmod(middle + 1, count)] - points[posmod(middle - 1, count)]
	_along = Vector3(way.x, 0.0, way.z).normalized()
	var right := Vector3(-_along.z, 0.0, _along.x)
	_across = -right
	_kerb = centre + right * (half + BusStop.KERB_OUT)
	var walk := half * (1.0 - LANE) + BusStop.KERB_OUT
	_step_out = IMPACT - walk / Pedestrian.WALK_SPEED


## The van and the man as the camera saw them `story` seconds in.
func _show_story(story: float) -> void:
	var travelled := _lane_at[BEFORE] - HitReplay.NOSE + SPEED * (story - IMPACT)
	var body := _on_lane(travelled)
	_van.global_transform = body.translated_local(Vector3(0.0, 0.0, MODEL_BEHIND))
	for index in _wheels.size():
		var rest := _wheel_rest[index]
		_wheels[index].transform = Transform3D(Basis(Vector3.RIGHT, -travelled
			/ VanLook.TYRE_RADIUS) * rest.basis, rest.origin)
	var at := _kerb
	var clip := "Idle"
	var clip_at := IDLE_FROM + story
	if story >= IMPACT:
		var after := minf((story - IMPACT) / THROW_SECONDS, 1.0)
		at = _lane[BEFORE] + _along * THROW * (1.0 - (1.0 - after) * (1.0 - after))
		clip = "HitByVan"
		clip_at = HIT_FROM + story - IMPACT
	elif story >= _step_out:
		at = _kerb + _across * Pedestrian.WALK_SPEED * (story - _step_out)
		clip = "Walk"
		clip_at = story - _step_out
	_man.global_position = Vector3(at.x, _ground(at), at.z)
	if _man_player != null and _man_player.has_animation(clip):
		var length := _man_player.get_animation(clip).length
		_man_player.play(clip)
		_man_player.seek(minf(clip_at, length) if clip == "HitByVan" else fmod(clip_at, length),
			true)


## The body on the lane `travelled` metres along it, facing its way.
func _on_lane(travelled: float) -> Transform3D:
	var last := _lane.size() - 1
	var segment := 0
	while segment < last - 1 and _lane_at[segment + 1] < travelled:
		segment += 1
	var from := _lane[segment]
	var to := _lane[segment + 1]
	var span := maxf(_lane_at[segment + 1] - _lane_at[segment], 0.001)
	var share := (travelled - _lane_at[segment]) / span
	return Transform3D(Basis.looking_at(to - from, Vector3.UP), from.lerp(to, share))


## The ground under `at`: what the world's ground is there, else the lane's height.
func _ground(at: Vector3) -> float:
	var space := screen.find_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 3.0, at + Vector3.DOWN * 3.0,
		1)
	var hit := space.intersect_ray(ray) if space != null else {}
	return float((hit.get("position", at) as Vector3).y)


## The lens on the crossing, then (zoom 0 to 1) turned onto the plate and narrowed on it.
func _aim(zoom: float) -> void:
	if _stage == null:
		return
	var view: Transform3D = crossing.call("camera_view")
	_zoom = zoom
	var eased := smoothstep(0.0, 1.0, zoom)
	camera.global_transform = view.interpolate_with(_plate_view, eased)
	camera.fov = lerpf(NightFreight.FOOTAGE_FOV, _zoom_fov, eased)


## The world's look, graded as Mission 1's footage is: grey, its contrast and exposure raised.
func _grade() -> Environment:
	var world := screen.find_world_3d()
	var source: Environment = null
	if world != null:
		source = world.environment if world.environment != null else world.fallback_environment
	var look := source.duplicate() as Environment if source != null else Environment.new()
	look.adjustment_enabled = true
	look.adjustment_saturation = float(FilmLook.CCTV_GRADE["saturation"])
	look.adjustment_contrast = float(FilmLook.CCTV_GRADE["contrast"])
	look.adjustment_brightness = float(FilmLook.CCTV_GRADE["exposure"])
	return look


## The camera's noise: a few frames of it, drawn over the picture in turn.
func _make_grain() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = GRAIN_SEED
	for index in GRAIN_FRAMES:
		var bytes := PackedByteArray()
		bytes.resize(GRAIN.x * GRAIN.y)
		for pixel in bytes.size():
			bytes[pixel] = dice.randi_range(0, 255)
		var picture := Image.create_from_data(GRAIN.x, GRAIN.y, false, Image.FORMAT_L8, bytes)
		_grains.append(ImageTexture.create_from_image(picture))
	_grain.texture = _grains[0]


## The rain streaks of the camera's frame, the same each time it is shown, and the box round the
## plate once the zoom is in.
func _draw_marks() -> void:
	if _frame < 0 or _stage == null:
		return
	var dice := RandomNumberGenerator.new()
	dice.seed = GRAIN_SEED + _frame
	var area := _marks.size
	var fall := Vector2(VanLook.RAIN_SLANT, 1.0).normalized()
	for streak in RAIN_STREAKS:
		var at := Vector2(dice.randf() * area.x, dice.randf() * area.y)
		_marks.draw_line(at, at + fall * dice.randf_range(RAIN_LENGTH.x, RAIN_LENGTH.y),
			RAIN_SHADE, 1.0)
	if _zoom >= 1.0:
		_marks.draw_rect(Rect2((area - PLATE_BOX) * 0.5, PLATE_BOX), MARK, false, 2.0)
