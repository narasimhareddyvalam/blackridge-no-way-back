extends Node3D
## Mowed grass on the home's lawns (C81, the author: "the house looks like a modelhouse and not
## realistic"): clumps of short blades, waving in the roadside grass's own wind
## (`verge_grass.gdshader`, here dry), scattered over the lawns given and kept off the holes (the
## drive, the paths, the beds, the house), DENSITY clumps a square metre in TILE squares, each tile
## drawn only within REACH of the camera, without shadows.

const GRASS = preload("res://features/environments/industrial_loop/verge_grass.gdshader")
const TILE := 8.0
const DENSITY := 7.0
const REACH := 46.0
const VARIANTS := 4
const BLADES := 22
const HEIGHT := Vector2(0.06, 0.12)
const CLUMP_RADIUS := 0.08
const BLADE_WIDTH := Vector2(0.004, 0.0075)
## A summer lawn's greens, with a little straw in them.
const GREENS: Array[Color] = [Color("4f6b2a"), Color("5c7a31"), Color("6b8538"), Color("7d8a45"),
	Color("8f8a55")]
const GREEN_WEIGHTS: Array[float] = [0.28, 0.3, 0.22, 0.12, 0.08]

var clump_count := 0


## Grass over `lawns`, none inside `holes`, the same each time for `seed_value`.
func build(lawns: Array[Rect2], holes: Array[Rect2], seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var material := ShaderMaterial.new()
	material.shader = GRASS
	material.set_shader_parameter("wet_roughness", 0.85)
	material.set_shader_parameter("wind_strength", 0.06)
	material.set_shader_parameter("backlight_colour", Color(0.16, 0.2, 0.06))
	var meshes: Array[ArrayMesh] = []
	for variant in range(VARIANTS):
		meshes.append(_clump(seed_value + variant * 31, material))
	var tiles := {}
	for lawn in lawns:
		var count := int(lawn.get_area() * DENSITY)
		for index in range(count):
			var x := rng.randf_range(lawn.position.x, lawn.end.x)
			var z := rng.randf_range(lawn.position.y, lawn.end.y)
			var variant := rng.randi() % VARIANTS
			var turn := rng.randf() * TAU
			var high := rng.randf_range(HEIGHT.x, HEIGHT.y)
			if holes.any(func(hole: Rect2) -> bool: return hole.has_point(Vector2(x, z))):
				continue
			var tile := Vector2i(floori(x / TILE), floori(z / TILE))
			var key := "%d:%d:%d" % [tile.x, tile.y, variant]
			if not tiles.has(key):
				tiles[key] = []
			var centre := (Vector2(tile) + Vector2(0.5, 0.5)) * TILE
			(tiles[key] as Array).append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(1.0,
				high, 1.0)), Vector3(x - centre.x, 0.0, z - centre.y)))
	for key: String in tiles:
		var parts := key.split(":")
		var centre := (Vector2(int(parts[0]), int(parts[1])) + Vector2(0.5, 0.5)) * TILE
		var transforms: Array = tiles[key]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = meshes[int(parts[2])]
		many.instance_count = transforms.size()
		for index in range(transforms.size()):
			many.set_instance_transform(index, transforms[index])
		var patch := MultiMeshInstance3D.new()
		patch.multimesh = many
		patch.position = Vector3(centre.x, 0.0, centre.y)
		patch.visibility_range_end = REACH
		patch.visibility_range_end_margin = 4.0
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(patch)
		clump_count += transforms.size()


## One clump of short blades, a unit high (each placed scaled to its height), standing nearly
## straight with a little lean, darker at the root.
func _clump(seed_value: int, material: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_material(material)
	for blade in range(BLADES):
		var angle := rng.randf() * TAU
		var base := Vector3(cos(angle), 0.0, sin(angle)) * sqrt(rng.randf()) * CLUMP_RADIUS
		var lean := Vector3(cos(angle), 0.0, sin(angle)) * rng.randf_range(0.05, 0.3)
		var across := Vector3(-sin(angle), 0.0, cos(angle))
		var height := rng.randf_range(0.6, 1.0)
		var width := rng.randf_range(BLADE_WIDTH.x, BLADE_WIDTH.y)
		var colour := _colour(rng)
		var tip := base + lean * height + Vector3.UP * height
		var middle := base + lean * height * 0.35 + Vector3.UP * height * 0.55
		var normal := (tip - base).cross(across).normalized()
		var corners := [[base - across * width, 0.0], [base + across * width, 0.0],
			[middle - across * width * 0.7, 0.55], [middle + across * width * 0.7, 0.55],
			[tip, 1.0]]
		for corner: int in [0, 1, 2, 2, 1, 3, 2, 3, 4]:
			var item: Array = corners[corner]
			var shade := lerpf(0.45, 1.0, float(item[1]))
			tool.set_color(Color(colour.r * shade, colour.g * shade, colour.b * shade))
			tool.set_normal(normal)
			tool.set_uv(Vector2(0.5, float(item[1])))
			tool.add_vertex(item[0])
	return tool.commit()


func _colour(rng: RandomNumberGenerator) -> Color:
	var pick := rng.randf()
	for index in range(GREENS.size()):
		pick -= GREEN_WEIGHTS[index]
		if pick <= 0.0:
			return GREENS[index].srgb_to_linear()
	return GREENS[GREENS.size() - 1].srgb_to_linear()
