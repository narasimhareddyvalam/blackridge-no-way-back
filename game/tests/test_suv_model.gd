extends SceneTree
## The black SUVs' look (the author, 2026-12-20: "download the cars from internet, nice looking
## large suvs realistic cars"): every scripted SUV (Mission 2's chase, Mission 3's ambush, Mission
## 4's convoy and Adrian's car) wears David_Holiday's "2021 Cadillac Escalade" (Sketchfab, CC BY
## 4.0), converted by tools/art/convert_suv.py and painted black.
## V1 its body is the downloaded model, not boxes: the SUV's Model is escalade.glb, its body a
##    mesh of many surfaces, and no box or cylinder mesh stands anywhere under the SUV.
## V2 its size is GM's (2021 Escalade specifications chart): 5,382 mm long, 2,059 mm wide (the
##    body without its mirrors), 1,948 mm high, each within 5%.
## V3 its lights sit at the model's lamps: each headlight's beam inside its side's head lamp and
##    each tail light inside its side's tail lamp (within LAMP_MARGIN); lit, the four lamps glow
##    (emission); unlit, they do not.
## V4 its wheels stand on the ground: their lowest point, the model's lowest, at the SUV's origin
##    (the road) within 2 cm; their diameter a P275/50R22 tyre's (834 mm) and the wheelbase GM's
##    3,071 mm, within 5%.
## V5 its collision covers the body: the box holds the body (all but the mirrors) to within 3 cm
##    on every side, is at most 10 cm larger on any side, and is solid while the SUV is shown.
## V6 slimmed for the game: at most TRIANGLES triangles in the model, its images WebP and none
##    over 1024 px.

const SUV = preload("res://features/vehicles/scripted_suv/scripted_suv.gd")
const MODEL_PATH := "res://features/vehicles/scripted_suv/art/escalade/escalade.glb"
const LENGTH := 5.382
const WIDTH := 2.059
const HEIGHT := 1.948
const WHEELBASE := 3.071
const TYRE := 0.8338
const SIZE_TOLERANCE := 0.05
const GROUND := 0.02
const LAMP_MARGIN := 0.1
const HOLDS := 0.03
const LARGER := 0.1
const TRIANGLES := 120000
const LARGEST_IMAGE := 1024
const HEAD_LAMPS: Array[String] = ["HeadLampLeft", "HeadLampRight"]
const TAIL_LAMPS: Array[String] = ["TailLampLeft", "TailLampRight"]

var _checks: int = 0
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print(("PASS: " if condition else "FAIL: ") + description)


func _run() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	var suv := SUV.new() as Node3D
	holder.add_child(suv)
	await physics_frame
	suv.call("place", Transform3D.IDENTITY)
	await physics_frame
	var model := suv.get_node_or_null("Model") as Node3D
	_check_model(suv, model)
	_check_size(suv, model)
	_check_lights(suv, model)
	_check_wheels(suv, model)
	_check_collision(suv, model)
	_check_slim()
	print("SUV MODEL RESULT: %d/%d passed; %d failed" % [_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)


## A mesh under the model by name (null when it is not there).
func _part(model: Node3D, named: String) -> MeshInstance3D:
	if model == null:
		return null
	return model.find_child(named, true, false) as MeshInstance3D


## A mesh's box in the SUV's frame.
func _box_in(suv: Node3D, mesh: MeshInstance3D) -> AABB:
	return (suv.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()


## The box round every mesh under the model, but those named in `leave_out`, in the SUV's frame.
func _model_box(suv: Node3D, model: Node3D, leave_out: Array[String]) -> AABB:
	var box := AABB()
	var first := true
	for found in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := found as MeshInstance3D
		if String(mesh.name) in leave_out:
			continue
		var part := _box_in(suv, mesh)
		box = part if first else box.merge(part)
		first = false
	return box


func _check_model(suv: Node3D, model: Node3D) -> void:
	var path := String(suv.get("model_path"))
	var built := model != null and model.scene_file_path == MODEL_PATH
	var body := _part(model, "Body")
	var surfaces := 0
	if body != null and body.mesh != null:
		surfaces = body.mesh.get_surface_count()
	var shapes := 0
	for found in suv.find_children("*", "MeshInstance3D", true, false):
		var mesh := (found as MeshInstance3D).mesh
		if mesh is BoxMesh or mesh is CylinderMesh:
			shapes += 1
	_check(path == MODEL_PATH and built and surfaces >= 6 and shapes == 0,
		"V1 the body is the downloaded model (%s, the Model instanced from it %s, the body's "
		% [path, built] + "surfaces %d, at least 6), no box or cylinder mesh under the SUV (%d)"
		% [surfaces, shapes])


func _check_size(suv: Node3D, model: Node3D) -> void:
	var body := _part(model, "Body")
	if model == null or body == null:
		_check(false, "V2 the size: no model or no Body to measure")
		return
	var whole := _model_box(suv, model, [])
	var width := _box_in(suv, body).size.x
	var length_off := absf(whole.size.z - LENGTH) / LENGTH
	var width_off := absf(width - WIDTH) / WIDTH
	var height_off := absf(whole.size.y - HEIGHT) / HEIGHT
	_check(length_off <= SIZE_TOLERANCE and width_off <= SIZE_TOLERANCE
		and height_off <= SIZE_TOLERANCE,
		"V2 GM's size: %.3f m long (%.3f), %.3f m wide without the mirrors (%.3f), %.3f m high "
		% [whole.size.z, LENGTH, width, WIDTH, whole.size.y]
		+ "(%.3f), each within 5%% (off %.1f%%, %.1f%%, %.1f%%)"
		% [HEIGHT, length_off * 100.0, width_off * 100.0, height_off * 100.0])


## Whether each light stands inside its own side's lamp (grown by LAMP_MARGIN).
func _lights_in_lamps(suv: Node3D, model: Node3D, lights: Array[Node],
		lamps: Array[String]) -> Array:
	var notes: Array[String] = []
	var inside := lights.size() == lamps.size()
	for found in lights:
		var light := found as Node3D
		var at := suv.to_local(light.global_position)
		var lamp := _part(model, lamps[0] if at.x < 0.0 else lamps[1])
		if lamp == null:
			inside = false
			notes.append("no lamp")
			continue
		var box := _box_in(suv, lamp).grow(LAMP_MARGIN)
		inside = inside and box.has_point(at)
		notes.append("%s at %s in %s" % [lamp.name, at.snapped(Vector3.ONE * 0.01), box])
	return [inside, ", ".join(notes)]


## Whether every lamp glows (`lit`) or none does.
func _lamps_glow(model: Node3D, lit: bool) -> bool:
	for named in HEAD_LAMPS + TAIL_LAMPS:
		var lamp := _part(model, named)
		if lamp == null:
			return false
		var glass := lamp.material_override as BaseMaterial3D
		var glowing := glass != null and glass.emission_enabled \
			and glass.emission_energy_multiplier > 0.0
		if glowing != lit:
			return false
	return true


func _check_lights(suv: Node3D, model: Node3D) -> void:
	var beams := suv.find_children("*", "SpotLight3D", true, false)
	var tails := suv.find_children("*", "OmniLight3D", true, false)
	var heads := _lights_in_lamps(suv, model, beams, HEAD_LAMPS)
	var rears := _lights_in_lamps(suv, model, tails, TAIL_LAMPS)
	suv.call("set_lights", true)
	var lit := _lamps_glow(model, true)
	suv.call("set_lights", false)
	var unlit := _lamps_glow(model, false)
	_check(bool(heads[0]) and bool(rears[0]) and lit and unlit,
		"V3 the lights at the model's lamps: beams %s (%s); tails %s (%s); lit the lamps glow %s, "
		% [heads[0], heads[1], rears[0], rears[1], lit] + "unlit they do not %s" % unlit)


func _check_wheels(suv: Node3D, model: Node3D) -> void:
	var wheels := _part(model, "Wheels")
	if model == null or wheels == null:
		_check(false, "V4 the wheels: no model or no Wheels to measure")
		return
	var box := _box_in(suv, wheels)
	var whole := _model_box(suv, model, [])
	var wheelbase := box.size.z - box.size.y
	_check(absf(box.position.y) <= GROUND and absf(whole.position.y - box.position.y) <= GROUND
		and absf(box.size.y - TYRE) / TYRE <= SIZE_TOLERANCE
		and absf(wheelbase - WHEELBASE) / WHEELBASE <= SIZE_TOLERANCE,
		"V4 the wheels on the ground: lowest %.3f m (the model's %.3f), within %.2f of the road; "
		% [box.position.y, whole.position.y, GROUND] + "diameter %.3f m (%.3f) and wheelbase "
		% [box.size.y, TYRE] + "%.3f m (%.3f), within 5%%" % [wheelbase, WHEELBASE])


func _check_collision(suv: Node3D, model: Node3D) -> void:
	var collision: CollisionShape3D = null
	for found in suv.find_children("*", "CollisionShape3D", true, false):
		collision = found as CollisionShape3D
	if model == null or collision == null or not (collision.shape is BoxShape3D):
		_check(false, "V5 the collision: no model or no box to measure")
		return
	var size := (collision.shape as BoxShape3D).size
	var at := suv.to_local(collision.global_position)
	var shape := AABB(at - size / 2.0, size)
	var body := _model_box(suv, model, ["Mirrors"])
	var holds := true
	var snug := true
	for axis in range(3):
		holds = holds and shape.position[axis] <= body.position[axis] + HOLDS \
			and shape.end[axis] >= body.end[axis] - HOLDS
		snug = snug and shape.position[axis] >= body.position[axis] - LARGER \
			and shape.end[axis] <= body.end[axis] + LARGER
	_check(holds and snug and not collision.disabled,
		"V5 the collision covers the body: box %s, body %s; holds it %s, at most %.2f m larger %s, "
		% [shape, body, holds, LARGER, snug] + "solid while shown %s" % (not collision.disabled))


## The model's triangles and images, read from the file's own glTF document.
func _check_slim() -> void:
	if not FileAccess.file_exists(MODEL_PATH):
		_check(false, "V6 slimmed: %s is not there" % MODEL_PATH)
		return
	var raw := FileAccess.get_file_as_bytes(MODEL_PATH)
	var json_length := raw.decode_u32(12)
	var text := raw.slice(20, 20 + json_length).get_string_from_utf8()
	var document: Dictionary = JSON.parse_string(text)
	var binary := raw.slice(20 + json_length + 8)
	var accessors: Array = document.get("accessors", [])
	var triangles := 0
	for mesh: Dictionary in document.get("meshes", []):
		for primitive: Dictionary in mesh.get("primitives", []):
			var counted: Dictionary = accessors[int(primitive.get("indices", 0))]
			triangles += int(counted.get("count", 0)) / 3
	var views: Array = document.get("bufferViews", [])
	var all_webp := true
	var largest := 0
	var images: Array = document.get("images", [])
	for image: Dictionary in images:
		all_webp = all_webp and String(image.get("mimeType", "")) == "image/webp"
		var view: Dictionary = views[int(image.get("bufferView", 0))]
		var start := int(view.get("byteOffset", 0))
		var picture := Image.new()
		if picture.load_webp_from_buffer(binary.slice(start, start + int(view["byteLength"]))) \
				== OK:
			largest = maxi(largest, maxi(picture.get_width(), picture.get_height()))
	_check(triangles > 0 and triangles <= TRIANGLES and images.size() > 0 and all_webp
		and largest <= LARGEST_IMAGE,
		"V6 slimmed: %d triangles (at most %d), %d images, all WebP %s, the largest %d px (at most "
		% [triangles, TRIANGLES, images.size(), all_webp, largest] + "%d)" % LARGEST_IMAGE)
