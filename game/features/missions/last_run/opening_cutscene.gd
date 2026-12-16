extends RefCounted
## Mission 3's opening (C71: Dead Freight, its own mission out of Last Run's code), in the
## cutscenes' look (#357): THE NEXT NIGHT on black; the van in the rain under the lamps, the camera
## drifting in high; and DEAD FREIGHT filling the screen on black (the mission's name, never the
## game's title, C04), the camera then sweeping down to the player's own view, Ethan hidden while it
## comes to the cab (C75). Each place is worked out from the van. Its words are drafts (C03).

const CARD := ["THE NEXT NIGHT", "BLACKRIDGE"]
const TITLE := ["DEAD FREIGHT", "MISSION THREE"]


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	var up := Vector3.UP if absf((at - eye).normalized().y) < 0.98 else Vector3.FORWARD
	return Transform3D(Basis.looking_at(at - eye, up), eye)


static func shots(van: Node3D) -> Array:
	var body := van.to_global(Vector3(0.0, 1.2, 0.0))
	var high := van.to_global(Vector3(10.0, 8.5, -13.0))
	var near := van.to_global(Vector3(6.5, 3.2, -8.5))
	return [
		{"name": "next_night", "seconds": 4.0, "black": true, "card": CARD,
			"from": _look(high, body), "to": _look(high, body)},
		{"name": "rain", "seconds": 5.0, "fov": Vector2(42.0, 36.0), "exposure": 1.25,
			"gamma": 0.8, "from": _look(high, body), "to": _look(near, body)},
		{"name": "title", "seconds": 8.0, "fov": Vector2(40.0, 40.0), "full_card": TITLE,
			"hold": 3.6, "exposure": 1.2, "gamma": 0.8, "hide_driver": true,
			"from": _look(near, body), "to": "player"},
	]
