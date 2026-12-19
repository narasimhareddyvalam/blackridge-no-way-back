extends Node3D
## The depot made livelier (C87; the author, 2026-12-19: "make the place more lively, even when
## maya confronts ethan ... make the locations more lively, add lot of props"), where Maya waits by
## her car as Last Run begins: the yard's east end, beside the building, built by
## `industrial_loop.gd`. A 500-gallon propane tank standing 10 ft from the building's east end, as
## NFPA 58 (Table 6.4.1.1) spaces an aboveground tank of 125 to 500 gallons from a building; oil
## drums against the building's front east of door 03, one on its side; a car trailer parked along
## the yard's east edge. Each solid, on the yard, clear of Maya, her car, the van's bay and the
## docks. The spots are Claude Code's; the models are the airfield's
## (`tools/art/convert_lively_places.py`).

const Prop = preload("res://shared/components/prop_placer.gd")
const ART := "res://features/environments/harbour_flats/art/%s/%s.glb"
## The yard's ground (`industrial_loop.gd`'s YARD_HEIGHT), the building's east end and front.
const YARD := 0.02
const BUILDING_EAST := -4.5
const FRONT := 112.5
## NFPA 58's 10 ft, and the propane tank's half width (0.83 m across).
const TANK_FROM_BUILDING := 10.0 * 0.3048
const TANK_HALF := 0.42
## Each prop: its name, its model, where it stands (x, z), its turn and its roll (degrees).
const ITEMS: Array = [
	["PropaneTank", "propane_tank", Vector2(BUILDING_EAST + TANK_FROM_BUILDING + TANK_HALF + 0.05,
		FRONT + 1.6), 0.0, 0.0],
	["OilDrum1", "red_oil_drum", Vector2(-9.2, FRONT - 0.6), 0.0, 0.0],
	["OilDrum2", "blue_oil_drum", Vector2(-8.5, FRONT - 0.55), 30.0, 0.0],
	["OilDrum3", "red_oil_drum", Vector2(-7.8, FRONT - 0.6), 60.0, 0.0],
	["OilDrum4", "blue_oil_drum", Vector2(-8.6, FRONT - 1.4), 100.0, 90.0],
	["CarTrailer", "car_trailer", Vector2(0.2, 106.5), 0.0, 0.0],
]

var props := {}


func build() -> void:
	for item: Array in ITEMS:
		var at := item[2] as Vector2
		props[String(item[0])] = Prop.place(self, ART % [item[1], item[1]], String(item[0]),
			Vector3(at.x, YARD, at.y), float(item[3]), float(item[4]))
