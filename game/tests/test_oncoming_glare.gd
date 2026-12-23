extends SceneTree
## The oncoming van's headlamps (the author, 2026-12-20: "the on coming van light dont look
## realistic and just looks like globes, chanfge them to how our van lights look but from the
## other end, it should blind us completely but not too much."). The van is built as Mission 1
## builds it and placed by hand on a straight, flat road in the open, in the main world's fog,
## 2.8 m to the left of the player's van, the camera at our van's driving eye looking ahead (a
## labelled placement):
## G1 no lamp is a globe: no sphere and no billboard in the van; the lenses are our van's lit lens
##    (`headlamp_lens.gdshader`), both units lit on high beams; the glare comes from the lamp units
##    on the lens; at 300 m each lamp is a point of light that falls off, not a disc.
## G2 the two lights point along the van's forward with our van's beam patterns, colour, spread
##    and energy, on high and low beams.
## G3 the glare rises as the van nears with its beams toward the eye, near full when close, never
##    over 0.9 of white; nothing when it faces away, once it has passed, or behind a wall; close,
##    it washes most of the view but leaves the view's edges and the van's outline readable; it is
##    drawn over the world and under the HUD, centred on the lamp units.
## G4 the light budget: the van holds its two headlamps and no other light; the glare is drawn,
##    not lit.

const OncomingVan = preload("res://features/vehicles/oncoming_van/oncoming_van.gd")
const VanPresentation = preload("res://features/vehicles/freight_van/van_presentation.gd")
const ONCOMING_PATH := "res://features/vehicles/oncoming_van/oncoming_van.gd"
const HUD_PATH := "res://features/ui/driving_hud/driving_hud.gd"
const LENS_SHADER := "res://features/vehicles/freight_van/headlamp_lens.gdshader"
## Our van's headlamp colour and spread (`van_presentation.gd`, `_exterior`).
const OUR_COLOUR := Color("fff0db")
const OUR_SPREAD := 35.0
## Our van's driving eye (`van_presentation.gd`, `EYE`), its van at the origin facing -z.
const EYE := Vector3(-0.45, 1.88, -0.72)
## The main world's fog (`industrial_loop.gd`, `_environment`).
const FOG_DENSITY := 0.0045
const LANES := 2.8
const APPROACH: Array[float] = [300.0, 200.0, 120.0, 80.0, 50.0, 30.0, 20.0, 12.0]
const CAP := 0.9
const NEAR_FULL := 0.75
const WASHED := 0.1
const MOST := 0.5
const EDGES := 0.35
const OUTLINE := 0.7
const GRID := Vector2i(32, 20)
## The van's roof at its front corners, in its own space (its body is 2 m wide and 2.09 m tall).
const ROOF_CORNERS: Array[Vector3] = [Vector3(-0.95, 2.05, -2.45), Vector3(0.95, 2.05, -2.45)]

var _checks: int = 0
var _failures: int = 0
var _world: Node3D
var _camera: Camera3D
var _player: CharacterBody3D
var _van: Node3D


class StraightRoad extends RefCounted:
	var points := PackedVector3Array()
	var half_widths := PackedFloat32Array()


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	create_timer(120.0, true, false, true).timeout.connect(_timeout)
	_world = Node3D.new()
	_world.name = "Open"
	root.add_child(_world)
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.fog_enabled = true
	sky.environment.fog_density = FOG_DENSITY
	_world.add_child(sky)
	_player = CharacterBody3D.new()
	_player.name = "PlayersVan"
	_world.add_child(_player)
	_camera = Camera3D.new()
	_camera.position = EYE
	_world.add_child(_camera)
	_camera.make_current()
	_van = OncomingVan.new() as Node3D
	_van.name = "OncomingVan"
	_world.add_child(_van)
	_van.call("configure", _straight_road(), _player, 100, 0)
	_van.set_physics_process(false)
	await _settle()
	_check_no_globes()
	await _check_point()
	_check_beams()
	await _check_dazzle()
	await _check_gone()
	_check_budget()
	_finish()


func _check_no_globes() -> void:
	var spheres := 0
	var billboards := 0
	for shown: GeometryInstance3D in _van.find_children("*", "GeometryInstance3D", true, false):
		var mesh: Mesh = (shown as MeshInstance3D).mesh if shown is MeshInstance3D else null
		spheres += 1 if mesh is SphereMesh else 0
		var looks: Array[Material] = [shown.material_override]
		if mesh != null:
			for surface in range(mesh.get_surface_count()):
				looks.append(mesh.surface_get_material(surface))
				if shown is MeshInstance3D:
					looks.append((shown as MeshInstance3D).get_surface_override_material(surface))
		for look in looks:
			var plain := look as BaseMaterial3D
			billboards += 1 if plain != null \
				and plain.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED else 0
	_check(spheres == 0 and billboards == 0,
		"G1: no lamp is a globe: no sphere and no billboard anywhere in the van (%d spheres, "
		% spheres + "%d billboards)" % billboards)
	var lens := _van.get_node_or_null("Iveco/Headlights") as MeshInstance3D
	var lit := lens != null and lens.material_override is ShaderMaterial \
		and (lens.material_override as ShaderMaterial).shader != null \
		and (lens.material_override as ShaderMaterial).shader.resource_path == LENS_SHADER
	var units := Vector2(-1.0, -1.0)
	if lit:
		var glass := lens.material_override as ShaderMaterial
		units = Vector2(float(glass.get_shader_parameter("low_lit")),
			float(glass.get_shader_parameter("high_lit")))
	_check(lit and units == Vector2.ONE,
		"G1: its lenses are our van's lit lens, glowing by emission, projector and reflector both "
		+ "lit on its high beams (%s)" % units)
	var constants := _constants(ONCOMING_PATH)
	var on_lens := lens != null
	var placed := 0
	for label in ["PROJECTOR", "REFLECTOR"]:
		var unit: Variant = constants.get(label)
		if not unit is Vector3 or lens == null:
			on_lens = false
			continue
		var box := (_van.global_transform.affine_inverse() * lens.global_transform) \
			* lens.mesh.get_aabb()
		for side in [-1.0, 1.0]:
			var at := Vector3(side * (unit as Vector3).x, (unit as Vector3).y,
				(unit as Vector3).z)
			on_lens = on_lens and box.grow(0.01).has_point(at)
			placed += 1
	_check(on_lens and placed == 4,
		"G1: the glare comes from the lamp units themselves, the projector and the reflector bowl "
		+ "on each lens (%d of 4 on the lens)" % placed)


func _check_point() -> void:
	_place_van(300.0, true)
	await _settle()
	var lamps := _lamps_on_screen()
	var middle := (lamps[0] + lamps[1]) * 0.5
	var degree := _pixels_per_degree()
	var centre := _overlay_at(middle)
	var half := _overlay_at(middle + Vector2.UP * degree * 0.5)
	var wide := _overlay_at(middle + Vector2.UP * degree * 1.5)
	_check(centre >= 0.2 and half <= centre * 0.8 and wide <= centre * 0.6,
		"G1: at 300 m its lamps are one bright point that falls off, not a disc (%.2f at the "
		% centre + "lamps, %.2f half a degree out, %.2f a degree and a half out)" % [half, wide])


func _check_beams() -> void:
	var lamps: Array = _van.get("lamps")
	var proper := lamps.size() == 2
	var notes: Array[String] = []
	for high in [true, false]:
		_van.call("_set_high", high)
		for lamp: SpotLight3D in lamps:
			var along := (-lamp.global_basis.z).dot(-_van.global_basis.z)
			var pattern: Texture2D = VanPresentation.HIGH_BEAM if high \
				else VanPresentation.LOW_BEAM
			var energy := VanPresentation.HIGH_BEAM_ENERGY if high \
				else VanPresentation.LOW_BEAM_ENERGY
			proper = proper and along > cos(deg_to_rad(2.0)) and lamp.light_projector == pattern \
				and lamp.light_color == OUR_COLOUR \
				and is_equal_approx(lamp.spot_angle, OUR_SPREAD) \
				and is_equal_approx(lamp.light_energy, energy)
			notes.append("%.4f" % along)
	_van.call("_set_high", true)
	_check(proper, "G2: its two lights point along its forward (%s) with our van's beam " % [
		", ".join(notes)] + "patterns, colour, spread and energy, on high and low beams")


func _check_dazzle() -> void:
	var readings: Array[float] = []
	for ahead in APPROACH:
		_place_van(ahead, true)
		await _settle()
		readings.append(_glare())
		if is_equal_approx(ahead, 30.0):
			_check_wash()
	var notes: Array[String] = []
	for index in range(APPROACH.size()):
		notes.append("%.0f m %.2f" % [APPROACH[index], readings[index]])
	_check(readings[0] > 0.0 and readings[1] > readings[0] and readings[2] > readings[1]
		and readings[3] > readings[2],
		"G3: as it nears with its high beams toward the eye, the glare rises (%s)"
		% ", ".join(notes.slice(0, 4)))
	var near := readings.slice(4)
	_check(near.min() >= NEAR_FULL and readings.max() <= CAP + 0.0001,
		"G3: close, it dazzles almost fully (%.2f or more) but never past %.1f of white (%s)" % [
		NEAR_FULL, CAP, ", ".join(notes.slice(4))])


func _check_wash() -> void:
	var size := root.get_visible_rect().size
	var washed := 0
	var brightest := 0.0
	for row in range(GRID.y):
		for column in range(GRID.x):
			var level := _overlay_at(Vector2((column + 0.5) * size.x / GRID.x,
				(row + 0.5) * size.y / GRID.y))
			washed += 1 if level >= WASHED else 0
			brightest = maxf(brightest, level)
	var lamps := _lamps_on_screen()
	for at in lamps:
		brightest = maxf(brightest, _overlay_at(at))
	var share := float(washed) / (GRID.x * GRID.y)
	var corners := Vector2(_overlay_at(Vector2(2.0, size.y - 2.0)),
		_overlay_at(Vector2(size.x - 2.0, size.y - 2.0)))
	var outline := Vector2.ZERO
	for index in range(ROOF_CORNERS.size()):
		outline[index] = _overlay_at(_camera.unproject_position(
			_van.to_global(ROOF_CORNERS[index])))
	_check(share >= MOST and maxf(corners.x, corners.y) <= EDGES
		and maxf(outline.x, outline.y) <= OUTLINE and brightest <= CAP + 0.0001,
		"G3: at 30 m it washes most of the view (%.0f%% of it at %.1f of white or more) but " % [
		100.0 * share, WASHED] + "leaves the view's edges (bottom corners %.2f, %.2f) and the " % [
		corners.x, corners.y] + "van's outline (its roof's corners %.2f, %.2f) readable, " % [
		outline.x, outline.y] + "nothing over %.1f (brightest %.2f)" % [CAP, brightest])
	var layer := _van.get_node_or_null("Glare") as CanvasLayer
	var hud_layer := int(_constants(HUD_PATH).get("PLAY_LAYER", 1))
	var centred := layer != null
	for index in range(2):
		var point: TextureRect = null
		if layer != null:
			point = layer.get_node_or_null("Point%d" % index) as TextureRect
		centred = centred and point != null and point.visible \
			and (point.position + point.size * 0.5).distance_to(lamps[index]) <= 1.0
	_check(centred and layer.layer < hud_layer,
		"G3: the glare is drawn over the world and under the HUD (layer %s, the HUD's %d), "
		% [str(layer.layer) if layer != null else "none", hud_layer]
		+ "centred on each lamp unit")


func _check_gone() -> void:
	_place_van(30.0, false)
	await _settle()
	var away := Vector2(_glare(), _drawn())
	_place_van(-12.0, true)
	await _settle()
	var passed := Vector2(_glare(), _drawn())
	_place_van(30.0, true)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(12.0, 6.0, 0.4)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(-1.0, 2.0, -12.0)
	_world.add_child(wall)
	await _settle()
	var hidden := Vector2(_glare(), _drawn())
	wall.queue_free()
	await _settle()
	var back := _glare()
	_check(away == Vector2.ZERO and passed == Vector2.ZERO and hidden == Vector2.ZERO
		and back > 0.0,
		"G3: no glare and nothing drawn when it faces away (%.2f, %d drawn), once it has passed "
		% [away.x, int(away.y)] + "(%.2f, %d) or behind a wall (%.2f, %d); back as the wall goes "
		% [passed.x, int(passed.y), hidden.x, int(hidden.y)] + "(%.2f)" % back)


func _check_budget() -> void:
	var lights := _van.find_children("*", "Light3D", true, false)
	var spots := 0
	var shadowed := 0
	for light: Light3D in lights:
		spots += 1 if light is SpotLight3D else 0
		shadowed += 1 if light.shadow_enabled else 0
	var drawn := _van.get_node_or_null("Glare") != null \
		and _van.get_node("Glare").find_children("*", "Light3D", true, false).is_empty()
	_check(lights.size() == 2 and spots == 2 and shadowed == 0 and drawn,
		"G4: the light budget holds: the van holds its two headlamps and no other light (%d " % [
		lights.size()] + "lights, %d casting shadows), its glare drawn, not lit" % shadowed)


func _place_van(ahead: float, toward: bool) -> void:
	var facing := Basis(Vector3.UP, PI) if toward else Basis()
	_van.global_transform = Transform3D(facing, Vector3(-LANES, 0.0, -ahead))


func _straight_road() -> StraightRoad:
	var road := StraightRoad.new()
	for index in range(200):
		road.points.append(Vector3(-LANES, 0.0, -2.0 * index))
		road.half_widths.append(2.25)
	return road


func _glare() -> float:
	var level: Variant = _van.get("glare")
	return float(level) if level is float else -1.0


func _drawn() -> int:
	var count := 0
	var layer := _van.get_node_or_null("Glare")
	if layer == null:
		return -1
	for sprite: Node in layer.get_children():
		count += 1 if sprite is CanvasItem and (sprite as CanvasItem).visible else 0
	return count


func _overlay_at(at: Vector2) -> float:
	var total := 0.0
	var layer := _van.get_node_or_null("Glare")
	if layer == null:
		return 0.0
	for sprite: Node in layer.get_children():
		var shown := sprite as TextureRect
		if shown == null or not shown.visible or not shown.texture is GradientTexture2D:
			continue
		var falloff := shown.texture as GradientTexture2D
		if falloff.fill != GradientTexture2D.FILL_RADIAL \
				or falloff.fill_from != Vector2(0.5, 0.5) \
				or falloff.fill_from.distance_to(falloff.fill_to) != 0.5:
			continue
		var radius := shown.size.x * 0.5
		var spread := at.distance_to(shown.position + shown.size * 0.5) / maxf(radius, 0.001)
		if spread < 1.0:
			total += shown.modulate.a * falloff.gradient.sample(spread).a
	return total


func _lamps_on_screen() -> Array[Vector2]:
	var unit: Variant = _constants(ONCOMING_PATH).get("REFLECTOR")
	var at: Vector3 = unit if unit is Vector3 else (OncomingVan.LAMPS[1] as Vector3)
	var result: Array[Vector2] = []
	for side in [-1.0, 1.0]:
		result.append(_camera.unproject_position(_van.to_global(Vector3(side * at.x, at.y,
			at.z))))
	return result


func _constants(path: String) -> Dictionary:
	var script := load(path) as GDScript
	return script.get_script_constant_map() if script != null else {}


func _pixels_per_degree() -> float:
	return root.get_visible_rect().size.y * 0.5 / tan(deg_to_rad(_camera.fov) * 0.5) \
		* deg_to_rad(1.0)


func _settle() -> void:
	for frame in range(3):
		await physics_frame
		await process_frame


func _finish() -> void:
	print("ONCOMING GLARE RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks,
		_failures])
	_world.queue_free()
	quit(0 if _failures == 0 else 1)


func _timeout() -> void:
	_check(false, "Oncoming-glare test finished within 120 s of game time")
	quit(1)
