extends RefCounted
## Mission 3's story scenes (step 4, docs/PHASE_BRIEF.md, 2026-11-21, #359-#360; GAME_STORY's Acts
## III-IV), in the cutscenes' neo-noir look (#357): the confrontation at the depot, the recording,
## and the reconciliation at the viewpoint. Each is its shots (worked out from where Maya and Ethan
## stand) and its lines, [seconds from the start, speaker, words, seconds shown]. Every word is a
## draft by Claude Code at the author's word (#359), for the author's review; N03 (how the recording
## is made and believed) is answered as a draft: Maya recorded Adrian's call herself, and the
## records match the nights Ethan drove.

const CONFRONTATION_LINES: Array = [
	[2.0, "ETHAN", "Whose phone was that, Maya? Your number's in it.", 3.6],
	[6.0, "MAYA", "The jobs. The routes. They came through me.", 3.0],
	[9.5, "ETHAN", "They tried to kill me tonight.", 2.5],
	[12.5, "MAYA", "I know. I'm married, Ethan. To Adrian Vale.", 3.4],
	[16.4, "ETHAN", "Vale. Vale Freight.", 2.0],
	[18.8, "MAYA", "We have a daughter. Lily. She's five.", 3.0],
	[22.2, "ETHAN", "She's five? You've had a daughter for five years?", 3.0],
	[25.6, "MAYA", "He has her. If I don't do what he says...", 3.2],
	[29.2, "ETHAN", "So you chose. Her over me.", 2.6],
	[32.2, "MAYA", "That's not what this is. Please. Listen to it. Then decide.", 3.6],
	[36.4, "ETHAN", "I raised you, Maya.", 2.4],
	[39.2, "ETHAN", "Don't call me.", 2.0],
]
const RECONCILIATION_LINES: Array = [
	[2.0, "MAYA", "I'm not asking you to forgive me.", 2.8],
	[5.2, "MAYA", "I thought about saying yes. I need you to know that.", 3.4],
	[9.0, "ETHAN", "I heard.", 1.6],
	[11.0, "ETHAN", "I heard you say no, too.", 2.4],
	[13.8, "ETHAN", "Then why 'He trusts me'? That was your number.", 3.0],
	[17.2, "MAYA", "He stood over me while I typed it. If I didn't, Lily would pay. So I "
		+ "sent you in. And I cut the lights.", 5.0],
	[22.6, "ETHAN", "I forgive you. But I can't just trust you like I did.", 3.6],
	[26.6, "MAYA", "I know.", 1.6],
	[28.6, "MAYA", "He knows I turned. He's taking Lily tonight. A private plane, from the "
		+ "airfield.", 4.0],
	[33.2, "ETHAN", "Then we bring her home.", 2.4],
	[36.0, "MAYA", "Bring her home. And come home yourself.", 3.0],
]
## At the service gate (step 7): Adrian comes through it behind Ethan, Lily already with Maya; at
## RAISE_AT Ethan raises the rifle on him, and the scene hands over to the standoff, played (spec
## §6.4, task 12). Every word a draft (#359); nothing in them says how Adrian learned of the hit
## (N02 stays open).
const GATE_LINES: Array = [
	[1.0, "MAYA", "Ethan.", 1.4],
	[2.9, "ADRIAN", "Maya.", 1.4],
	[7.0, "ADRIAN", "Eleven years I built that company. You gave it away in a week.", 3.6],
	[11.0, "ADRIAN", "And you brought him into it.", 2.0],
	[13.6, "ETHAN", "Get back to the car. Don't let her look.", 3.0],
	[17.0, "MAYA", "Lily. Look at me. Only at me.", 2.8],
	[20.2, "ETHAN", "It's over, Adrian. Let them go home.", 2.8],
	[23.4, "ETHAN", "Keep your hands where I can see them.", 2.4],
]
const ADRIAN_TALKS: Array = [[2.9, 4.3], [7.0, 13.0]]
const FAMILY_LEAVES_AT := 17.0
const FAMILY_RETREAT := Vector3(0.0, 0.0, 6.0)
const RAISE_AT := 23.4
## The standoff's words, by its own clock from when play comes back (he draws at the mission's
## STANDOFF_DRAW_AFTER): his last words, the tell, then Ethan's shout as he draws.
const STANDOFF_LINES: Array = [
	[2.8, "ADRIAN", "She's my daughter.", 1.0],
	[4.0, "ETHAN", "Don't!", 0.6],
]
const STANDOFF_TALKS: Array = [[2.8, 3.8]]
## Adrian down (`adrian_falls`): Maya's one word over the far shot.
const FALL_LINES: Array = [
	[2.4, "MAYA", "Ethan...", 1.6],
]
## After it (step 8; GAME_STORY's "Resolution"): Maya and Lily together, Ethan and Maya speak
## openly about the past, his sacrifices a bond and a burden, and he means to tell the police all of
## it, the collision included, as police lights come up the freight track. Then two cards: N05's
## draft (he told them everything that night; the outcome left off-screen) and the time cut, a
## beat of black between them. Every
## word a draft (#359).
const REUNION_LINES: Array = [
	[1.5, "LILY", "Mommy, can we go home now?", 2.4],
	[4.4, "MAYA", "Soon, baby. Soon.", 2.0],
	[7.4, "MAYA", "You gave up so much for me, Ethan. All those years.", 3.2],
	[11.0, "MAYA", "I never knew how to carry that. So I hid from it.", 3.2],
	[14.6, "ETHAN", "It was never yours to carry.", 2.4],
	[17.6, "ETHAN", "When they get here, I'm telling them everything. The hill road too.", 3.6],
	[21.8, "MAYA", "Then I'll be right there with you.", 2.6],
]
const LATER := ["SIX MONTHS LATER", "BLACKRIDGE"]
## The recording and the records on Maya's phone (step 4; N03's draft).
## Maya's second phone (C74): her voice memo of the ultimatum (C69's lines kept), played as she
## recorded it, line by line (C78: the first time Adrian is heard); then the warnings she sent from
## it in Mission 2, the wharf's lighting log from the night at berth 2, and Lily's video; then
## Ethan's one word. Its records are drafts for the author (C03).
const MEMO_PLAYING := "MAYA'S PHONE  ·  VOICE MEMO  ·  21 NOV 23:14  ·  1:52\n\nPLAYING"
const MEMO_LINES: Array = [
	["ADRIAN", "Bring him to berth 2. One more run. Lily comes home after."],
	["MAYA", "You said she'd come home last time."],
	["ADRIAN", "This time it's him or her. Choose."],
	["", "A long silence."],
	["MAYA", "No."],
	["ADRIAN", "You'd pick your brother over your own daughter?"],
	["MAYA", "I won't buy her life with his. And I won't leave her with you."],
]
const MEMO_REACTION: Array = [["ETHAN", "...Maya."]]
const PHONE_REST := "MAYA'S PHONE\n\n" \
	+ "SENT FROM THIS PHONE, 20 NOV\n" \
	+ "23:47  They saw you. Get out. Your keys are on the board in the office.\n" \
	+ "23:58  Gate's opening. Go.\n\n" \
	+ "VALE WHARF  ·  LIGHTING LOG, 22 NOV\n" \
	+ "01:44  BERTH 2 FLOODS  ·  OFF  ·  user M.VALE\n\n" \
	+ "VIDEO  ·  0:03  ·  Lily, waving: \"Hi, Uncle Ethan.\"\n\n" \
	+ "The nights are the nights you drove."
const MAYA_TEXT := "The viewpoint on the hill road. Please. I'll be there."
const KEY := Color(1.0, 0.78, 0.55)
const RIM := Color(0.55, 0.7, 1.0)


static func _look(eye: Vector3, at: Vector3) -> Transform3D:
	var direction := at - eye
	var up := Vector3.FORWARD if absf(direction.normalized().dot(Vector3.UP)) > 0.999 \
		else Vector3.UP
	return Transform3D(Basis.looking_at(direction, up), eye)


## The confrontation (about 44 s and a card), Maya standing at `maya_at` facing `ethan_at`.
static func confrontation(maya_at: Vector3, ethan_at: Vector3, van_at: Vector3) -> Array:
	var face_m := maya_at + Vector3.UP * 1.6
	var face_e := ethan_at + Vector3.UP * 1.65
	var across := (ethan_at - maya_at).normalized()
	var side := across.cross(Vector3.UP)
	return [
		{"name": "confrontation_wide", "seconds": 6.0, "fov": Vector2(38.0, 34.0),
			"exposure": 1.4, "gamma": 0.75, "from": _look(van_at + side * 9.0 + Vector3(0.0, 3.0,
			0.0) - across * 4.0, maya_at.lerp(van_at, 0.5) + Vector3.UP),
			"to": _look(van_at + side * 7.5 + Vector3(0.0, 2.4, 0.0) - across * 3.0,
			maya_at.lerp(van_at, 0.5) + Vector3.UP)},
		{"name": "confrontation_ethan", "seconds": 7.0, "fov": Vector2(30.0, 28.0),
			"exposure": 1.3, "gamma": 0.8, "lights": [{"at": face_e - across * 0.9 + side * 0.6,
			"colour": KEY, "energy": 1.0, "range": 3.0}],
			"from": _look(face_m - across * 0.6 + side * 0.45, face_e),
			"to": _look(face_m - across * 0.5 + side * 0.4, face_e)},
		{"name": "confrontation_maya", "seconds": 10.0, "fov": Vector2(28.0, 26.0),
			"exposure": 1.3, "gamma": 0.8, "lights": [{"at": face_m + across * 0.9 - side * 0.6,
			"colour": KEY, "energy": 1.0, "range": 3.0}, {"at": face_m - across * 0.7
			+ Vector3.UP * 0.4, "colour": RIM, "energy": 2.0, "range": 3.0}],
			"from": _look(face_e + across * 0.6 - side * 0.45, face_m),
			"to": _look(face_e + across * 0.5 - side * 0.4, face_m)},
		{"name": "confrontation_two", "seconds": 12.0, "fov": Vector2(34.0, 32.0),
			"exposure": 1.35, "gamma": 0.78,
			"from": _look(maya_at.lerp(ethan_at, 0.5) + side * 4.5 + Vector3.UP * 1.5,
			maya_at.lerp(ethan_at, 0.5) + Vector3.UP * 1.4),
			"to": _look(maya_at.lerp(ethan_at, 0.5) + side * 4.0 + Vector3.UP * 1.45,
			maya_at.lerp(ethan_at, 0.5) + Vector3.UP * 1.4)},
		{"name": "confrontation_leave", "seconds": 7.0, "fov": Vector2(40.0, 36.0),
			"exposure": 1.4, "gamma": 0.75, "from": _look(maya_at - across * 3.0 + Vector3.UP * 1.7,
			ethan_at + Vector3.UP * 1.2), "to": _look(maya_at - across * 3.5 + Vector3.UP * 1.9,
			van_at + Vector3.UP * 1.2)},
		{"name": "confrontation_days", "seconds": 4.0, "black": true,
			"card": ["TWO DAYS LATER", "BLACKRIDGE"], "from": _look(van_at + Vector3.UP * 4.0,
			van_at), "to": _look(van_at + Vector3.UP * 4.0, van_at)},
		{"name": "confrontation_title", "seconds": 5.0, "black": true, "hold": 3.0,
			"full_card": ["LAST RUN", "MISSION FOUR"], "from": _look(van_at + Vector3.UP * 4.0,
			van_at), "to": _look(van_at + Vector3.UP * 4.0, van_at)},
	]


## The reconciliation at the viewpoint (about 34 s), the valley's lights below.
static func reconciliation(maya_at: Vector3, ethan_at: Vector3, valley: Vector3) -> Array:
	var face_m := maya_at + Vector3.UP * 1.6
	var face_e := ethan_at + Vector3.UP * 1.65
	var across := (ethan_at - maya_at).normalized()
	var side := across.cross(Vector3.UP)
	return [
		{"name": "reconciliation_wide", "seconds": 6.0, "fov": Vector2(44.0, 40.0),
			"exposure": 1.5, "gamma": 0.72, "from": _look(maya_at.lerp(ethan_at, 0.5) - side * 9.0
			+ Vector3.UP * 2.5, valley), "to": _look(maya_at.lerp(ethan_at, 0.5) - side * 8.0
			+ Vector3.UP * 2.2, maya_at.lerp(ethan_at, 0.5) + Vector3.UP)},
		{"name": "reconciliation_maya", "seconds": 12.0, "fov": Vector2(28.0, 26.0),
			"exposure": 1.3, "gamma": 0.8, "lights": [{"at": face_m + across * 0.9 - side * 0.6,
			"colour": KEY, "energy": 0.9, "range": 3.0}],
			"from": _look(face_e + across * 0.6 - side * 0.4, face_m),
			"to": _look(face_e + across * 0.5 - side * 0.35, face_m)},
		{"name": "reconciliation_ethan", "seconds": 11.0, "fov": Vector2(28.0, 26.0),
			"exposure": 1.3, "gamma": 0.8, "lights": [{"at": face_e - across * 0.9 + side * 0.6,
			"colour": KEY, "energy": 0.9, "range": 3.0}],
			"from": _look(face_m - across * 0.6 + side * 0.4, face_e),
			"to": _look(face_m - across * 0.5 + side * 0.35, face_e)},
		{"name": "reconciliation_two", "seconds": 13.0, "fov": Vector2(36.0, 34.0),
			"exposure": 1.4, "gamma": 0.76, "from": _look(maya_at.lerp(ethan_at, 0.5) + side * 5.0
			+ Vector3.UP * 1.5, maya_at.lerp(ethan_at, 0.5) + Vector3.UP * 1.4),
			"to": _look(maya_at.lerp(ethan_at, 0.5) + side * 6.5 + Vector3.UP * 2.2, valley)},
	]


## The confrontation at the service gate (29.5 s): Adrian walks from `adrian_from` to
## `adrian_at`, Ethan at `ethan_at` between him and Maya at `maya_at` with Lily.
static func gate_confrontation(maya_at: Vector3, ethan_at: Vector3, adrian_at: Vector3,
		adrian_from: Vector3) -> Array:
	var toward := Vector3(adrian_at.x - ethan_at.x, 0.0, adrian_at.z - ethan_at.z).normalized()
	var side := toward.cross(Vector3.UP)
	var face_e := ethan_at + Vector3.UP * 1.65
	var face_a := adrian_at + Vector3.UP * 1.68
	var middle := ethan_at.lerp(adrian_at, 0.5)
	return [
		{"name": "gate_wide", "seconds": 6.0, "fov": Vector2(40.0, 36.0), "exposure": 1.45,
			"gamma": 0.74, "from": _look(maya_at - toward * 2.5 + side * 1.4 + Vector3.UP * 1.7,
			ethan_at.lerp(adrian_from, 0.6) + Vector3.UP * 1.3), "to": _look(maya_at
			- toward * 2.0 + side * 1.2 + Vector3.UP * 1.65, ethan_at.lerp(adrian_at, 0.7)
			+ Vector3.UP * 1.3)},
		{"name": "gate_adrian", "seconds": 7.0, "fov": Vector2(30.0, 27.0), "exposure": 1.3,
			"gamma": 0.8, "lights": [{"at": face_a - toward * 0.9 - side * 0.7, "colour": KEY,
			"energy": 1.0, "range": 3.0}, {"at": face_a + toward * 0.8 + Vector3.UP * 0.4,
			"colour": RIM, "energy": 2.0, "range": 3.0}],
			"from": _look(face_e - toward * 0.7 + side * 0.45, face_a),
			"to": _look(face_e - toward * 0.6 + side * 0.4, face_a)},
		{"name": "gate_ethan", "seconds": 6.0, "fov": Vector2(30.0, 27.0), "exposure": 1.3,
			"gamma": 0.8, "lights": [{"at": face_e + toward * 0.9 + side * 0.6, "colour": KEY,
			"energy": 1.0, "range": 3.0}],
			"from": _look(face_a + toward * 0.7 - side * 0.45, face_e),
			"to": _look(face_a + toward * 0.6 - side * 0.4, face_e)},
		{"name": "gate_maya_lily", "seconds": 8.0, "fov": Vector2(40.0, 38.0), "exposure": 1.35,
			"gamma": 0.78, "lights": [{"at": maya_at + FAMILY_RETREAT * 0.5
			+ Vector3.UP * 1.6 + toward * 1.2 - side * 0.6, "colour": KEY, "energy": 1.0,
			"range": 8.0}, {"at": maya_at + FAMILY_RETREAT * 0.5 + Vector3.UP * 1.8
			- toward * 0.8, "colour": RIM, "energy": 1.5, "range": 8.0}],
			"from": _look(maya_at + toward * 3.8 - side * 1.6 + Vector3.UP * 1.35, maya_at
			+ Vector3.UP * 1.15 - side * 0.3), "to": _look(maya_at + FAMILY_RETREAT
			+ toward * 3.5 - side * 1.5 + Vector3.UP * 1.3,
			maya_at + FAMILY_RETREAT + Vector3.UP * 1.15 - side * 0.3)},
		{"name": "gate_cover", "seconds": 2.5, "fov": Vector2(44.0, 44.0), "exposure": 1.4,
			"gamma": 0.76, "from": _look(middle - side * 2.5 - toward * 5.0 + Vector3.UP * 1.6,
			middle + Vector3.UP * 1.3), "to": "player"},
	]


## Adrian down (spec §6.4: "Adrian falls, seen from far off. Rain."): a beat of black under which
## he falls, then 5 s held wide and high from outside the gate, the rain between.
static func adrian_falls(adrian_at: Vector3, ethan_at: Vector3) -> Array:
	var toward := Vector3(adrian_at.x - ethan_at.x, 0.0, adrian_at.z - ethan_at.z).normalized()
	var side := toward.cross(Vector3.UP)
	var middle := ethan_at.lerp(adrian_at, 0.5)
	var far := middle - toward * 18.0 - side * 1.5 + Vector3.UP * 5.0
	return [
		{"name": "fall_black", "seconds": 0.6, "black": true, "from": _look(far, middle),
			"to": _look(far, middle)},
		{"name": "fall_far", "seconds": 5.0, "fov": Vector2(34.0, 30.0), "exposure": 1.4,
			"gamma": 0.76, "from": _look(far, adrian_at + Vector3.UP * 0.3),
			"to": _look(far + toward * 1.0 - Vector3.UP * 0.4, adrian_at + Vector3.UP * 0.2)},
	]


## The reunion at the service gate (about 27 s and two cards): Maya and Lily at `maya_at`, Ethan
## coming from `ethan_at`, police lights coming from `police_from`.
static func reunion(maya_at: Vector3, ethan_at: Vector3, police_from: Vector3) -> Array:
	var across := Vector3(ethan_at.x - maya_at.x, 0.0, ethan_at.z - maya_at.z).normalized()
	var side := across.cross(Vector3.UP)
	var close := maya_at + across * 1.2
	var face_m := maya_at + Vector3.UP * 1.6
	var face_e := close + Vector3.UP * 1.65
	return [
		{"name": "reunion_wide", "seconds": 8.0, "fov": Vector2(38.0, 34.0), "exposure": 1.45,
			"gamma": 0.74, "from": _look(maya_at + side * 6.5 + across * 2.0 + Vector3.UP * 1.8,
			maya_at.lerp(ethan_at, 0.4) + Vector3.UP * 1.1), "to": _look(maya_at + side * 5.5
			+ across * 1.6 + Vector3.UP * 1.7, maya_at.lerp(close, 0.5) + Vector3.UP * 1.1)},
		{"name": "reunion_maya", "seconds": 8.0, "fov": Vector2(28.0, 26.0), "exposure": 1.3,
			"gamma": 0.8, "lights": [{"at": face_m + across * 0.9 - side * 0.6, "colour": KEY,
			"energy": 0.9, "range": 3.0}],
			"from": _look(face_e + across * 0.5 - side * 0.4, face_m),
			"to": _look(face_e + across * 0.4 - side * 0.35, face_m)},
		{"name": "reunion_ethan", "seconds": 7.0, "fov": Vector2(28.0, 26.0), "exposure": 1.3,
			"gamma": 0.8, "lights": [{"at": face_e - across * 0.9 + side * 0.6, "colour": KEY,
			"energy": 0.9, "range": 3.0}],
			"from": _look(face_m - across * 0.5 + side * 0.4, face_e),
			"to": _look(face_m - across * 0.4 + side * 0.35, face_e)},
		{"name": "reunion_lights", "seconds": 4.5, "fov": Vector2(40.0, 38.0), "exposure": 1.45,
			"gamma": 0.74, "from": _look(maya_at - across * 3.0 + side * 2.0 + Vector3.UP * 1.6,
			police_from.lerp(maya_at, 0.5) + Vector3.UP * 1.0), "to": _look(maya_at - across * 2.8
			+ side * 1.9 + Vector3.UP * 1.6, police_from.lerp(maya_at, 0.6) + Vector3.UP * 1.0)},
		{"name": "reunion_beat", "seconds": 1.0, "black": true, "from": _look(maya_at
			+ Vector3.UP * 4.0, maya_at), "to": _look(maya_at + Vector3.UP * 4.0, maya_at)},
		{"name": "reunion_later", "seconds": 4.5, "black": true, "card": LATER,
			"from": _look(maya_at + Vector3.UP * 4.0, maya_at), "to": _look(maya_at + Vector3.UP
			* 4.0, maya_at)},
	]
