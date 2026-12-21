extends Node3D
## A semi-submersible drilling rig moored in the harbour (C87; the author, 2026-12-19: "download
## already existing old abondanded places or oil rig places etc for those locations"): Benkos's
## "Oil Rig - Low Poly" (Sketchfab, CC BY 4.0; `tools/art/convert_lively_places.py`), 108 m from
## its columns' feet to its derrick's top, as Shell's semi-submersible Polar Pioneer, which was
## moored in Port Angeles harbour in April 2015 (Peninsula Daily News: "the 355-foot-tall oil
## platform"). Its origin is the waterline: it floats DRAFT deep (the model has no pontoons, so its
## columns' feet stay under the water; Claude Code's choice).
## A structure this tall near an airport is an obstruction (14 CFR 77.17) and is lit as one (FAA AC
## 70/7460-1M): a red L-864 beacon at its top, flashing 30 times a minute (the L-864's 20 to 40),
## each flash a third of its cycle (Claude Code's choice), and steady red L-810 lights partway up
## the derrick. Moored, it shows an all-round white anchor light at each end, the fore one higher
## (COLREGS Rule 30), and its deck is lit by working lights. Every light is its lens lit by
## emission, none casting light (the world's light budget, `test_place_machines` K4); a Timer
## flashes the beacon, so nothing runs each frame.

const MODEL = preload("art/moored_rig/moored_rig.glb")
const DRAFT := 15.0
const HEIGHT := 108.0
## In the model's frame (its long side along z, the derrick over its -x, -z quarter), as measured
## from the model in Blender: the derrick's crown, the deck's edge.
const CROWN := Vector3(-12.65, 108.0, -10.85)
const DERRICK_SIDES: Array[Vector3] = [Vector3(-15.3, 84.0, -8.2), Vector3(-10.0, 84.0, -13.5)]
const DECK := 47.3
const DECK_HALF := Vector2(24.0, 30.0)
const ANCHORS: Array[Vector3] = [Vector3(0.0, 53.0, -33.0), Vector3(0.0, 48.0, 30.5)]
const FLASH_EVERY := 2.0
const FLASH_LIT := FLASH_EVERY / 3.0
const RED := Color(1.0, 0.08, 0.05)
const WHITE := Color(1.0, 0.97, 0.9)
const SODIUM := Color(1.0, 0.72, 0.38)
const BEACON_GLOW := 10.0
const STEADY_GLOW := 6.0
const ANCHOR_GLOW := 8.0
const DECK_GLOW := 4.0

var model: Node3D
var top_light: MeshInstance3D
var steady_lights: Array[MeshInstance3D] = []
var anchor_lights: Array[MeshInstance3D] = []
var deck_lights: Array[MeshInstance3D] = []
var _flash: Timer
var _lit := false


func build() -> void:
	model = MODEL.instantiate() as Node3D
	model.name = "Model"
	add_child(model)
	model.position = Vector3.DOWN * DRAFT
	top_light = _lamp("ObstructionBeacon", CROWN + Vector3.UP * 0.4, 0.45, RED, BEACON_GLOW)
	for side in DERRICK_SIDES:
		steady_lights.append(_lamp("ObstructionSteady", side, 0.3, RED, STEADY_GLOW))
	for end in ANCHORS:
		anchor_lights.append(_lamp("AnchorLight", end, 0.35, WHITE, ANCHOR_GLOW))
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0),
			Vector2(1.0, 1.0), Vector2(-1.0, 0.0), Vector2(1.0, 0.0)]:
		deck_lights.append(_lamp("DeckLight", Vector3(corner.x * DECK_HALF.x, DECK, corner.y
			* DECK_HALF.y), 0.3, SODIUM, DECK_GLOW))
	_flash = Timer.new()
	_flash.name = "BeaconFlash"
	_flash.one_shot = true
	add_child(_flash)
	_flash.timeout.connect(_toggle)
	_toggle()


## A lamp's lens on the rig, at `at` in the model's frame, glowing `colour`.
func _lamp(label: String, at: Vector3, radius: float, colour: Color, glow: float) -> MeshInstance3D:
	var lens := StandardMaterial3D.new()
	lens.albedo_color = colour.darkened(0.5)
	lens.emission_enabled = true
	lens.emission = colour
	lens.emission_energy_multiplier = glow
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 12
	sphere.rings = 6
	var lamp := MeshInstance3D.new()
	lamp.name = label
	lamp.mesh = sphere
	lamp.material_override = lens
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(lamp)
	lamp.position = at
	return lamp


func _toggle() -> void:
	_lit = not _lit
	(top_light.material_override as StandardMaterial3D).emission_energy_multiplier = \
		BEACON_GLOW if _lit else 0.0
	_flash.start(FLASH_LIT if _lit else FLASH_EVERY - FLASH_LIT)
