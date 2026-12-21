extends RefCounted
## Dresses a house built by `tools/art/build_family_house.py` (`art/house/built_house.glb`) in the
## game's own shaders (C82; written for this game by Claude Code): its siding, trim, door and
## shutters painted wood (`painted_wood.gdshader`), its roofs three-tab shingles
## (`asphalt_shingles.gdshader`), its window glass a room behind the street's reflection, dressed
## with curtains, blinds and screens (`window_interior.gdshader`; the door's lite the room alone).
## Each house wears its own paint; its materials are found by the names the script gives them.

const WINDOW = preload("window_interior.gdshader")
const WOOD = preload("painted_wood.gdshader")
const SHINGLES = preload("asphalt_shingles.gdshader")


## `paint` on `house`: its "siding", "trim", "roof", "door" and "shutters" colours. Its other
## materials (porch deck, foundation, gutters, brick, brass, the lantern) stay as built.
static func dress(house: Node3D, paint: Dictionary) -> void:
	var trim: Color = paint["trim"]
	var looks := {
		"Siding": _wood(paint["siding"], 0.06, 0.05, 0.35, 1.0, 0.62),
		"Trim": _wood(trim, 0.0, 0.02, 0.2, 0.0, 0.5),
		"Sash": _wood(trim.lightened(0.04), 0.0, 0.0, 0.1, 0.0, 0.45),
		"FrontDoor": _wood(paint["door"], 0.0, 0.03, 0.0, 0.0, 0.32),
		"Shutter": _wood(paint["shutters"], 0.0, 0.02, 0.1, 0.0, 0.5),
		"Shingles": _shingles(paint["roof"]),
		"WindowGlass": _window(1.0),
		"DoorGlass": _window(0.0),
	}
	for mesh: MeshInstance3D in house.find_children("*", "MeshInstance3D", true, false):
		for index in range(mesh.mesh.get_surface_count()):
			var own := mesh.mesh.surface_get_material(index)
			if own != null and looks.has(own.resource_name):
				mesh.set_surface_override_material(index, looks[own.resource_name])


static func _wood(colour: Color, variation: float, grain: float, grime: float, laps: float,
		roughness: float) -> ShaderMaterial:
	var look := ShaderMaterial.new()
	look.shader = WOOD
	look.set_shader_parameter("paint", colour)
	look.set_shader_parameter("variation", variation)
	look.set_shader_parameter("grain", grain)
	look.set_shader_parameter("grime", grime)
	look.set_shader_parameter("laps", laps)
	look.set_shader_parameter("roughness_paint", roughness)
	return look


static func _shingles(colour: Color) -> ShaderMaterial:
	var look := ShaderMaterial.new()
	look.shader = SHINGLES
	look.set_shader_parameter("base_colour", colour)
	return look


static func _window(furnish: float) -> ShaderMaterial:
	var look := ShaderMaterial.new()
	look.shader = WINDOW
	look.set_shader_parameter("furnish", furnish)
	return look
