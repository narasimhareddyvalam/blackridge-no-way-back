extends AnimatableBody3D
## The oncoming van (Mission 1's descent, and the dark van at the crossing): an Iveco like the
## player's, driving its own way along the road with its high beams on.
##
## Its headlamps are the player's van's seen from the other end (the author, 2026-12-20: "change
## them to how our van lights look but from the other end, it should blind us completely but not
## too much"): the same lit lens (`VanPresentation.lit_lens`), its projector and reflector bowl
## glowing by emission, and the same beams (pattern, colour, spread, aim and energy). No sprite
## stands in for a lamp; the light comes from the lamp units on the lens.
##
## The dazzle is drawn over the view, from the light that reaches the camera:
## - Each lamp's intensity toward the camera is its own beam's pattern there times the beam's
##   peak: the measured US low beam, 22,740 cd at its brightest (UMTRI-2004-23, Schoettle, Sivak,
##   Flannagan and Kosmatka, 2004), and the measured US high beam with the low beam lit, 40,135 cd
##   (UMTRI-2001-19, Schoettle, Sivak and Flannagan, 2001; `docs/PHASE_BRIEF.md`, 2026-11-14),
##   the tables our van's beams are drawn from: 22,740 cd for the low beam's energy of 650.
## - The illuminance at the eye, E, is that intensity over the distance squared, through the
##   world's own fog (exp(-density * distance)); nothing comes from a lamp out of the camera's
##   sight or behind it.
## - How dazzling (`glare`): GLARE_CAP * E / (E + GLARE_HALF). Schmidt-Clausen and Bindels's
##   discomfort glare (Lighting Research and Technology 6(2), 1974, as FHWA-HRT-04-138 gives it:
##   W = 5.0 - 2 log10(E / (0.003 (1 + sqrt(La / 0.04)) t^0.46)), E in lx, La in cd/m2, t in
##   minutes of arc), a degree from the lamp for an eye adapted to ADAPTED, is 3 on de Boer's
##   scale, "disturbing", at GLARE_HALF (0.51 lx), and 1, "unbearable", at VEIL_HALF (5.1 lx).
##   High beams give about 15 lx at the oncoming driver's eye 25 to 40 m off.
## - The veil, washing the view, grows with the dazzle and is half its share of it where the
##   glare turns unbearable; it spreads as Stiles and Holladay's veiling luminance,
##   Lv = 10 E / t^2 cd/m2 (t in degrees, 1 to 30; CIE 146:2002): its share of what the eye sees,
##   Lv / (Lv + La), is 1 / (1 + (t / w)^2), half at w = sqrt(10 E / La) degrees, so it widens as
##   the van nears.
## - Each lamp is also a point of light, so a far lamp too small for its lens to draw still shows.
## Claude Code's choices, which the sources do not give: ADAPTED, 0.1 cd/m2, the descent being
## unlit, below CIE 115:2010's darkest lit road (M6, 0.3 cd/m2); the cap (0.9 of white), the
## veil's share of it and its widest, so the view's edges and the van's outline stay readable; the
## point's spread and the light at which it is half lit; the glare drawn under the HUD.

signal passed

const Build = preload("res://shared/components/mesh_builder.gd")
const EXTERIOR_ART = preload("res://features/vehicles/freight_van/art/iveco/iveco_exterior.glb")
const PLATE = preload("art/number_plate.png")
const LOW_BEAM = preload("res://features/vehicles/freight_van/art/low_beam_pattern.png")
const HIGH_BEAM = preload("res://features/vehicles/freight_van/art/high_beam_pattern.png")
const VanPresentation = preload("res://features/vehicles/freight_van/van_presentation.gd")
const RoadSound = preload("res://shared/components/road_sound.gd")
const IVECO_PLACE := Vector3(0.0, 0.01, 0.5)
const PAINTED: Array[String] = ["Back_door", "Body_exterior_1", "Lateral_door", "Front_door"]
const PAINT := Color("4a545e")
const TYRES: Array[String] = ["WheelFrontLeft", "WheelRearLeft", "WheelFrontRight",
	"WheelRearRight"]
const TYRE_RADIUS := 0.359
const PLATES: Array[Transform3D] = [
	Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.428, -2.5235)),
	Transform3D(Basis(), Vector3(-0.3, 0.631, 2.837))]
const PLATE_SIZE := Vector2(0.415, 0.089)
const SPACING := 2.0
const CRUISE := 11.1
const MEET_RANGE := Vector2(0.6, 1.6)
const BEND_GRIP := 2.5
const LOOK_AHEAD := 15.0
const ACCELERATION := 2.0
const BRAKING := 6.0
const EASE := 3.0
const KEEP_RIGHT := 0.85
const CLEARANCE := 2.15
const LENGTH := 5.53
const BUMPERS := 5.04
const STOP_GAP := 2.5
const LAMPS: Array[Vector3] = [Vector3(-0.64, 1.0, -2.31), Vector3(0.64, 1.0, -2.31)]
const LOW_RANGE := 120.0
const HIGH_RANGE := 220.0
const HIGH_POWER := 3.2
## The lamp units on the lens, in the van's space, each mirrored for the left lamp: the low beam's
## projector and the high beam's reflector bowl, at `headlamp_lens.gdshader`'s centres on the lens
## surface of `iveco_exterior.glb`'s `Headlights` mesh (read through GLTFDocument).
const PROJECTOR := Vector3(0.708, 1.016, -2.134)
const REFLECTOR := Vector3(0.792, 1.087, -2.048)
const LIGHT := Color("fff0db")
const CANDELA_PER_ENERGY := 22740.0 / 650.0
const ADAPTED := 0.1
const GLARE_CAP := 0.9
const GLARE_HALF := 0.51
const VEIL_HALF := 5.1
const VEIL_SHARE := 0.6
const VEIL_WIDEST := 36.0
## The point: its spread to half strength (degrees) and the light at the eye (lx) at which it is
## half lit.
const POINT_SPREAD := 0.5
const POINT_SEEN := 0.05
## The glare's fall-off texture: its half-strength radius as a share of its own radius, its
## steps and its size.
const FALLOFF_WIDTH := 0.2
const FALLOFF_STEPS := 24
const FALLOFF_SIZE := 256
## Over the 3D view and under every screen (the HUD plays at 1).
const GLARE_LAYER := -1

var road: RefCounted
var opponent: Node3D
var lamps: Array[SpotLight3D] = []
var _lens: ShaderMaterial
var high_beams: bool = false
var speed: float = CRUISE
var distance: float = 0.0
var end_distance: float = 0.0
## How dazzling its lamps are at the camera, from 0 to GLARE_CAP.
var glare: float = 0.0
var _glare_layer := CanvasLayer.new()
var _points: Array[TextureRect] = []
var _veils: Array[TextureRect] = []
var _patterns := {}
var _sight := PhysicsRayQueryParameters3D.new()
var _wheels: Array[Node3D] = []
var _passed: bool = false
var _meet_at: float = -INF
var _meet_in: float = 0.0


func configure(ghat_road: RefCounted, player: Node3D, start_index: int, end_index: int) -> void:
	road = ghat_road
	opponent = player
	distance = start_index * SPACING
	end_distance = end_index * SPACING
	collision_layer = 3
	collision_mask = 0
	sync_to_physics = false
	_build()
	global_transform = _pose()


func beam_power() -> float:
	return HIGH_POWER if high_beams else 1.0


func meet(at_distance: float, in_seconds: float) -> void:
	_meet_at = at_distance
	_meet_in = in_seconds


func _build() -> void:
	var road := RoadSound.new()
	road.name = "RoadSound"
	add_child(road)
	road.position = Vector3(0.0, 0.8, -1.5)
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 2.091, 5.533)
	collision.shape = box
	collision.position = Vector3(0.0, 1.0455, 0.2455)
	add_child(collision)
	var van := EXTERIOR_ART.instantiate() as Node3D
	van.name = "Iveco"
	van.position = IVECO_PLACE
	add_child(van)
	_paint(van)
	_lens = VanPresentation.lit_lens(van.get_node("Headlights") as MeshInstance3D)
	(van.get_node("TailLamps") as MeshInstance3D).material_override = Build.luminous(
		Color("68251e"))
	for label in TYRES:
		_wheels.append(van.get_node(label) as Node3D)
	var plate := StandardMaterial3D.new()
	plate.albedo_texture = PLATE
	plate.roughness = 0.45
	var plate_mesh := QuadMesh.new()
	plate_mesh.size = PLATE_SIZE
	for at in PLATES:
		var shown := Build.instance(self, at.origin, plate_mesh, plate)
		shown.basis = at.basis
		shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for at in LAMPS:
		var lamp := SpotLight3D.new()
		lamp.position = at
		lamp.light_color = LIGHT
		lamp.spot_angle = 35.0
		lamp.spot_angle_attenuation = 0.2
		lamp.spot_attenuation = 1.0
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 5
		add_child(lamp)
		lamps.append(lamp)
	_build_glare()
	_set_high(true)


## The glare's layer and, for each lamp, its point and its veil: one fall-off texture, added to the
## view; the sight line to each lamp unit tested against the world, past both vans.
func _build_glare() -> void:
	_glare_layer.name = "Glare"
	_glare_layer.layer = GLARE_LAYER
	add_child(_glare_layer)
	var falloff := _falloff()
	var adding := CanvasItemMaterial.new()
	adding.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for index in range(LAMPS.size()):
		_points.append(_glare_sprite("Point%d" % index, falloff, adding))
		_veils.append(_glare_sprite("Veil%d" % index, falloff, adding))
	_sight.collision_mask = 1
	_sight.exclude = [get_rid()]
	if opponent is CollisionObject3D:
		_sight.exclude = [get_rid(), (opponent as CollisionObject3D).get_rid()]


func _glare_sprite(label: String, falloff: Texture2D, adding: Material) -> TextureRect:
	var sprite := TextureRect.new()
	sprite.name = label
	sprite.texture = falloff
	sprite.material = adding
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_SCALE
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite.visible = false
	_glare_layer.add_child(sprite)
	return sprite


## The veil's share of what the eye sees, 1 / (1 + (t / w)^2), out to the texture's rim, where it
## is brought to nothing; w is FALLOFF_WIDTH of the rim's radius.
func _falloff() -> GradientTexture2D:
	var rim := 1.0 / (1.0 + pow(1.0 / FALLOFF_WIDTH, 2.0))
	var offsets := PackedFloat32Array()
	var colours := PackedColorArray()
	for step in range(FALLOFF_STEPS + 1):
		var out := pow(float(step) / FALLOFF_STEPS, 2.0)
		var share := 1.0 / (1.0 + pow(out / FALLOFF_WIDTH, 2.0))
		offsets.append(out)
		colours.append(Color(1.0, 1.0, 1.0, (share - rim) / (1.0 - rim)))
	var gradient := Gradient.new()
	gradient.offsets = offsets
	gradient.colors = colours
	var falloff := GradientTexture2D.new()
	falloff.gradient = gradient
	falloff.width = FALLOFF_SIZE
	falloff.height = FALLOFF_SIZE
	falloff.fill = GradientTexture2D.FILL_RADIAL
	falloff.fill_from = Vector2(0.5, 0.5)
	falloff.fill_to = Vector2(0.5, 0.0)
	return falloff


func _paint(van: Node3D) -> void:
	var painted := {}
	for mesh: MeshInstance3D in van.find_children("*", "MeshInstance3D", true, false):
		for surface in range(mesh.mesh.get_surface_count()):
			var material := mesh.get_active_material(surface) as BaseMaterial3D
			if material == null or not material.resource_name in PAINTED:
				continue
			if not painted.has(material):
				var dark := material.duplicate() as BaseMaterial3D
				dark.albedo_color = PAINT
				painted[material] = dark
			mesh.set_surface_override_material(surface, painted[material])


func _physics_process(delta: float) -> void:
	var target := minf(CRUISE, _bend_speed())
	if _meet_in > 0.0 and distance > _meet_at:
		target = minf(clampf((distance - _meet_at) / _meet_in, CRUISE * MEET_RANGE.x,
			CRUISE * MEET_RANGE.y), _bend_speed())
	var room := _room_ahead()
	target = minf(target, sqrt(2.0 * EASE * maxf(room - STOP_GAP, 0.0)))
	speed = move_toward(speed, target, (ACCELERATION if target > speed else BRAKING) * delta)
	distance -= speed * delta
	global_transform = _pose()
	for wheel in _wheels:
		wheel.rotation.x -= speed * delta / TYRE_RADIUS
	if not _passed and to_local(opponent.global_position).z > LENGTH:
		_passed = true
		passed.emit()
	if distance <= end_distance:
		queue_free()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var seen: Array[float] = []
	var total := 0.0
	for index in range(lamps.size()):
		seen.append(_light_at(camera, index) if camera != null else 0.0)
		total += seen[index]
	glare = GLARE_CAP * total / (total + GLARE_HALF)
	for index in range(lamps.size()):
		var shown := seen[index] > 0.0
		_points[index].visible = shown
		_veils[index].visible = shown
		if shown:
			_draw_glare(camera, index, seen[index], total)


## The light from one lamp at the camera (lx): its beam toward the camera, over the distance
## squared, through the fog; nothing if the lamp is behind the camera or out of its sight.
func _light_at(camera: Camera3D, index: int) -> float:
	var unit := _unit(index)
	if camera.is_position_behind(unit):
		return 0.0
	var eye := camera.global_position
	var lamp := lamps[index]
	var candela := _beam_toward(lamp, lamp.global_transform.affine_inverse() * eye) \
		* lamp.light_energy * CANDELA_PER_ENERGY
	if candela <= 0.0:
		return 0.0
	_sight.from = eye
	_sight.to = unit
	if not get_world_3d().direct_space_state.intersect_ray(_sight).is_empty():
		return 0.0
	var reach := maxf(unit.distance_to(eye), 1.0)
	return candela / (reach * reach) * _clear_air(reach)


## The lamp's own beam pattern toward `local` (in the lamp's space), as its projector spreads it
## over the cone (0 outside it, 1 at its brightest).
func _beam_toward(lamp: SpotLight3D, local: Vector3) -> float:
	var ahead := -local.z
	if ahead <= 0.0 or lamp.light_projector == null:
		return 0.0
	var pattern := _pattern(lamp.light_projector)
	var spread := ahead * tan(deg_to_rad(lamp.spot_angle))
	var across := Vector2(0.5 + 0.5 * local.x / spread, 0.5 - 0.5 * local.y / spread)
	if across.x < 0.0 or across.x >= 1.0 or across.y < 0.0 or across.y >= 1.0:
		return 0.0
	return pattern.get_pixel(int(across.x * pattern.get_width()),
		int(across.y * pattern.get_height())).srgb_to_linear().r


func _pattern(projector: Texture2D) -> Image:
	if not _patterns.has(projector):
		var image := projector.get_image()
		if image.is_compressed():
			image.decompress()
		_patterns[projector] = image
	return _patterns[projector]


func _clear_air(reach: float) -> float:
	var air: Environment = get_world_3d().environment
	if air == null or not air.fog_enabled:
		return 1.0
	return exp(-air.fog_density * reach)


## Where a lamp's light comes from: the reflector bowl on high beams, the projector on low.
func _unit(index: int) -> Vector3:
	var unit := REFLECTOR if high_beams else PROJECTOR
	return to_global(Vector3(signf(LAMPS[index].x) * unit.x, unit.y, unit.z))


## One lamp's glare on the view: its point, POINT_SPREAD to half strength, and its share of the
## veil, as wide as Stiles and Holladay's veil makes it, up to VEIL_WIDEST.
func _draw_glare(camera: Camera3D, index: int, lux: float, total: float) -> void:
	var at := camera.unproject_position(_unit(index))
	var degree := get_viewport().get_visible_rect().size.y * 0.5 \
		/ tan(deg_to_rad(camera.fov) * 0.5) * deg_to_rad(1.0)
	var veil := minf(sqrt(10.0 * total / ADAPTED), VEIL_WIDEST)
	_spread(_points[index], at, POINT_SPREAD * degree,
		GLARE_CAP * (1.0 - VEIL_SHARE) / lamps.size() * lux / (lux + POINT_SEEN))
	_spread(_veils[index], at, veil * degree,
		VEIL_SHARE * glare * total / (total + VEIL_HALF) * lux / total)


func _spread(sprite: TextureRect, at: Vector2, half: float, level: float) -> void:
	var reach := half / FALLOFF_WIDTH
	sprite.size = Vector2.ONE * reach * 2.0
	sprite.position = at - Vector2.ONE * reach
	sprite.modulate = Color(LIGHT, level)


func _pose() -> Transform3D:
	var centre := _point_at(distance)
	var ahead := _point_at(distance - 3.0) - _point_at(distance + 3.0)
	var heading := ahead.normalized()
	var right := heading.cross(Vector3.UP).normalized()
	var at := centre + right * (_half_width_at(distance) - KEEP_RIGHT)
	return Transform3D(Basis.looking_at(heading, Vector3.UP), at)


func _point_at(along: float) -> Vector3:
	var points: PackedVector3Array = road.points
	var index := clampi(int(along / SPACING), 0, points.size() - 2)
	return points[index].lerp(points[index + 1], clampf(along / SPACING - index, 0.0, 1.0))


func _half_width_at(along: float) -> float:
	var widths: PackedFloat32Array = road.half_widths
	var index := clampi(int(along / SPACING), 0, widths.size() - 2)
	return lerpf(widths[index], widths[index + 1], clampf(along / SPACING - index, 0.0, 1.0))


func _bend_speed() -> float:
	var here := _point_at(distance + 2.0) - _point_at(distance - 2.0)
	var later := _point_at(distance - LOOK_AHEAD + 2.0) - _point_at(distance - LOOK_AHEAD - 2.0)
	var turn := absf(Vector2(here.x, here.z).angle_to(Vector2(later.x, later.z)))
	if turn < 0.01:
		return CRUISE * MEET_RANGE.y
	return sqrt(BEND_GRIP * LOOK_AHEAD / turn)


func _room_ahead() -> float:
	var local := to_local(opponent.global_position)
	if local.z > 0.0 or absf(local.x) > CLEARANCE:
		return INF
	return -local.z - BUMPERS


func _set_high(value: bool) -> void:
	high_beams = value
	for lamp in lamps:
		lamp.light_projector = HIGH_BEAM if value else LOW_BEAM
		lamp.spot_range = HIGH_RANGE if value else LOW_RANGE
		lamp.rotation_degrees.x = VanPresentation.HIGH_BEAM_TILT if value \
			else VanPresentation.LOW_BEAM_TILT
		lamp.light_energy = VanPresentation.HIGH_BEAM_ENERGY if value \
			else VanPresentation.LOW_BEAM_ENERGY
	if _lens != null:
		VanPresentation.light_lens(_lens, true, value)
