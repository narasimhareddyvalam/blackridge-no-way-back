extends TextureRect
## The struck man's photo on the MISSING poster (the author: "add a character photo as well to
## this."): a passport-style head-and-shoulders portrait rendered from his own model
## (`pedestrian.glb`, standing in his Idle clip), once, in a SubViewport and world of its own, set
## on the poster beside its words, which stay exactly as written. The layout follows the
## missing-person poster's convention (the National Center for Missing & Exploited Children's
## posters set the photograph at the left with the description beside it); the framing follows the
## U.S. passport photo rules (travel.state.gov: a 2 x 2 in square, the head 1 to 1 3/8 in from chin
## to crown, facing the camera, on a plain white or off-white background). Shown only for the
## poster's words. Claude Code's choices: the light, the slight print-like grade, the size on the
## page.

const Pedestrian = preload("res://features/characters/pedestrian/pedestrian.gd")
## The poster's first line, which names it.
const POSTER := "MISSING\n"
const PIXELS := Vector2i(240, 240)
const ON_PAGE := Vector2(176.0, 176.0)
## The head's share of the frame's height (1.2 in of 2 in), the room above the crown, and the
## chin a little under the head's bone.
const HEAD_SHARE := 0.6
const ABOVE := 0.1
const CHIN_UNDER := 0.03
const DISTANCE := 1.6
const IDLE_AT := 0.5
const BACKDROP := Color("ebe8e0")
const BORDER := Color(0.16, 0.16, 0.16, 0.7)

var _portrait: SubViewport
var _camera: Camera3D
var _man: Node3D
var _skeleton: Skeleton3D
var _taken := false
var _head := Vector3.ZERO


func _ready() -> void:
	name = "PosterPhoto"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = ON_PAGE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_portrait = SubViewport.new()
	_portrait.name = "Portrait"
	_portrait.size = PIXELS
	_portrait.own_world_3d = true
	_portrait.transparent_bg = false
	_portrait.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_portrait)
	texture = _portrait.get_texture()
	visible = false


## Shown, his portrait taken the first time, when `words` are the poster's; hidden otherwise.
func show_for(words: String) -> void:
	visible = words.begins_with(POSTER)
	if visible and not _taken:
		_take()


## The middle of his head, where the portrait frames it, in its own world.
func head_point() -> Vector3:
	return _head


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BORDER, false, 1.0)


## The portrait: his model standing as in his Idle clip, facing the lens, lit from the front and a
## little above against a plain backdrop, rendered once.
func _take() -> void:
	_taken = true
	_man = Pedestrian.MODEL.instantiate() as Node3D
	_man.name = "Man"
	_portrait.add_child(_man)
	var players := _man.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		var player := players[0] as AnimationPlayer
		player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if player.has_animation("Idle"):
			player.play("Idle")
			player.seek(IDLE_AT, true)
	var found := _man.find_children("*", "Skeleton3D", true, false)
	_skeleton = found[0] as Skeleton3D if not found.is_empty() else null
	var head := _bone("Head", Vector3(0.0, 1.54, 0.0))
	var crown := _bone("HeadTop_End", head + Vector3(0.0, 0.18, 0.0))
	var chin := head.y - CHIN_UNDER
	var tall := (crown.y - chin) / HEAD_SHARE
	var middle := crown.y + ABOVE * tall - tall * 0.5
	_head = Vector3(head.x, (crown.y + chin) * 0.5, head.z)
	_camera = Camera3D.new()
	_camera.name = "Lens"
	_portrait.add_child(_camera)
	_camera.position = Vector3(head.x, middle, head.z + DISTANCE)
	_camera.fov = rad_to_deg(2.0 * atan(tall * 0.5 / DISTANCE))
	_camera.environment = _backdrop()
	_camera.current = true
	_light(Vector3(-24.0, 18.0, 0.0), 1.1, true)
	_light(Vector3(-8.0, -40.0, 0.0), 0.35, false)
	_portrait.render_target_update_mode = SubViewport.UPDATE_ONCE


## The bone `label`'s place in the portrait's world, or `otherwise`.
func _bone(label: String, otherwise: Vector3) -> Vector3:
	if _skeleton == null:
		return otherwise
	var bone := _skeleton.find_bone(Pedestrian.PREFIX + label)
	if bone < 0:
		return otherwise
	_skeleton.force_update_all_bone_transforms()
	return (_skeleton.global_transform * _skeleton.get_bone_global_pose(bone)).origin


func _light(turn: Vector3, energy: float, key: bool) -> void:
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = turn
	lamp.light_energy = energy
	lamp.shadow_enabled = key
	_portrait.add_child(lamp)


func _backdrop() -> Environment:
	var look := Environment.new()
	look.background_mode = Environment.BG_COLOR
	look.background_color = BACKDROP
	look.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	look.ambient_light_color = Color.WHITE
	look.ambient_light_energy = 0.45
	look.adjustment_enabled = true
	look.adjustment_saturation = 0.85
	look.adjustment_contrast = 1.05
	return look
