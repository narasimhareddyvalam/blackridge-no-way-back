extends Node3D
## The gas station store's front door (the author, 2026-12-20: "where ethan can walk into and
## pay"): an aluminium storefront door, glazed, hung on its west jamb and swinging out onto the
## sidewalk, the way out of a store. It swings open as someone comes to it (pushed, with no key of
## its own) and its closer shuts it once he has gone: from 90 degrees to 12 in at least 5 seconds,
## as the 2010 ADA Standards' section 404.2.8.1 sets a door closer; the push open takes
## OPEN_SECONDS and the closer holds it HOLD before closing (Claude Code's choices). Shut, it is
## solid; swinging or open, its leaf stands aside and stops no one. This script alone turns it,
## and only while it moves.

const OPEN_ANGLE := 95.0
const OPEN_SECONDS := 0.8
const CLOSE_SECONDS := 6.0
const HOLD := 1.0

## How far it stands open, in degrees (0 shut); the tests read it.
var opened := 0.0
var _leaf: Node3D
var _shape: CollisionShape3D
var _near := 0
var _held := 0.0


## The leaf turning on its hinge, its shut body's shape, and the sensor at the doorway that feels
## someone coming to it from either side.
func setup(leaf: Node3D, shape: CollisionShape3D, sensor: Area3D) -> void:
	_leaf = leaf
	_shape = shape
	sensor.body_entered.connect(_came)
	sensor.body_exited.connect(_went)
	set_physics_process(false)


func _came(_body: Node3D) -> void:
	_near += 1
	set_physics_process(true)


func _went(_body: Node3D) -> void:
	_near = maxi(_near - 1, 0)


func _physics_process(delta: float) -> void:
	if _near > 0:
		_held = HOLD
		opened = minf(opened + OPEN_ANGLE / OPEN_SECONDS * delta, OPEN_ANGLE)
	elif _held > 0.0:
		_held -= delta
	else:
		opened = maxf(opened - 90.0 / CLOSE_SECONDS * delta, 0.0)
	_leaf.rotation.y = deg_to_rad(opened)
	var shut := opened <= 1.0
	if _shape.disabled == shut:
		_shape.set_deferred("disabled", not shut)
	if shut and _near == 0 and _held <= 0.0:
		set_physics_process(false)
