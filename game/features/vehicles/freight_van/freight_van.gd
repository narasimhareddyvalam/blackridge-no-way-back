extends CharacterBody3D

signal switch_operated
signal indicator_clicked(high: bool)
signal wiper_swept
signal collided(strength: float)
signal window_operated
signal engine_started
## The gear lever moved, the cabin light switched, the engine switched off (C85: each heard).
signal gear_changed
signal cabin_light_switched
signal engine_stopped
## A rear door's sound as Ethan works it (part B): "release" as its handle frees the latch,
## "stay" as the stay on the side catches it, "unhook" as he tugs it off, "latch" as it shuts.
signal rear_door_sounded(kind: String)

const TURN_FLOOR_CLEARANCE: float = 0.1
## The way ahead of a moment (rework Plan E): the van's body swept from WAY_FLOOR_CLEARANCE up, so
## kerbs and the road's own rise pass under it, and CLEAR_MARGIN beyond the distance it holds.
const WAY_FLOOR_CLEARANCE: float = 0.5
const CLEAR_MARGIN: float = 2.0
const SLOPE_GRAVITY: float = 9.8
## The van's health (the author, 2026-12-19: "add vehicle health as well with health icon"; Claude
## Code's design, approved: "go ahead with that design"): full at MAX_HEALTH; a crash takes
## DAMAGE_PER for each m/s of its impact above DAMAGE_FROM (a parking bump nothing, a 50 km/h wall
## about half); at 0 the van limps at LIMP_SPEED until `recover` mends it (the pause menu's Recover
## van, a retry, a loaded checkpoint). LIMP_SPEED stays above Mission 1's MIN_STEP_SPEED, so even a
## wrecked van brings the man out at the crossing (the fresh review; the author: "Limp at 20 km/h";
## its reverse, 18 km/h, is slower already). Claude Code's figures.
const MAX_HEALTH: float = 100.0
const DAMAGE_FROM: float = 2.0
const DAMAGE_PER: float = 4.0
const LIMP_SPEED: float = 20.0 / 3.6
## Below this speed (m/s) the van counts as stopped, and the lever may go from N into the gear
## against the way it rolled.
const LEVER_STOP: float = 0.4
const WIPER_PARK: float = -1.55
const WIPER_SWEEP: float = 1.72
const WIPER_CYCLES: Array[float] = [0.0, 0.75, 1.1]
const IGNITION_SECONDS: float = 1.4
const LOCKED_GRIP: float = 1.5
const CLOCK_START: float = 23.0 * 3600.0 + 42.0 * 60.0
const VanHold = preload("res://features/vehicles/freight_van/van_hold.gd")
const RearDoorHands = preload("res://features/vehicles/freight_van/rear_door_hands.gd")
const SEAL_POINT := Vector3(0.0, 1.05, 2.88)
## Where a sheet held out of the driver's window leaves it: the window's outer face at its sill, by
## the driver's eye (the glass at x -0.90, its sill 1.34 m up, #355).
const WINDOW_HOLD := Vector3(-0.95, 1.4, -0.78)

@export var maximum_speed: float = 19.0
@export var reverse_speed: float = 5.0
@export var acceleration: float = 3.2
@export var brake_deceleration: float = 9.0
@export var wheelbase: float = 3.3
@export var maximum_steering: float = 0.52

var occupied: bool = true
## The view at the wheel (C75): "third", the camera behind the van, or "first", the cockpit.
var view: String = "third"
var engine_on: bool = true
var held: bool = false
## While a moment plays at the wheel (spec §7.4, rework Plan E part 1): the van holds its line, its
## speed kept (no drag, no slope's pull) and its wheels straight, no input taken.
var holding_line: bool = false
## Shown where the shelter camera's tape had it (Mission 1's replay, show_replay): its driving
## paused.
var replaying: bool = false
var health: float = MAX_HEALTH
var _live: Array = []
var clock: float = CLOCK_START
var scripted: bool = false
var locked: bool = false
var foot_on_brake: bool = false
var lock_curvature: float = 0.0
var scripted_throttle: float = 0.0
var throttle: float = 0.0
var scripted_brake: float = 0.0
var scripted_steer: float = 0.0
var driver_door: float = 0.0
var rear_doors_open: bool = false:
	set(value):
		rear_doors_open = value
		if value and get_node_or_null("Hold") == null:
			var hold := VanHold.new()
			hold.name = "Hold"
			add_child(hold)
var chocked: bool = false
var load_kg: float = 0.0
var load_z: float = 0.0
var sealed: bool = false
var seal_number: String = ""
var speed: float = 0.0
var actual_speed: float = 0.0
var steering: float = 0.0
## The gear lever's place: 1 drive (D), 0 neutral (N), -1 reverse (R) (the author, 2026-12-19:
## "A real neutral on Q").
var gear: int = 1
var headlights_on: bool = true
var high_beams: bool = false
var wiper_setting: int = 1
var cabin_light: bool = false
var wiper_angle: float = WIPER_PARK
var left_window: float = 0.0
var right_window: float = 0.0
var left_window_target: float = 0.0
var right_window_target: float = 0.0
var indicator: int = 0
var hazards_on: bool = false
var indicator_lit: bool = false
var braking: bool = false
## Whether the player holds the handbrake up just now (its ratchet, `driving_audio.gd`).
var handbrake_pulled: bool = false
var horn_on: bool = false
var input_enabled: bool = false

var _blink_time: float = 0.0
var _wiper_time: float = 0.0
var _ignition: float = -1.0
var _wiper_half: int = 0
var _turn_started: bool = false
var _collision_cooldown: float = 0.0
## Where the lever goes on from N when stopped: -1 into R after it came from D, 1 into D after R.
var _lever_heading: int = -1
var _visual: Node3D
var _door_hands: RearDoorHands
var _turn_query := PhysicsShapeQueryParameters3D.new()
var _turn_shape_pose: Transform3D
var _way_query := PhysicsShapeQueryParameters3D.new()
var _way_shape_pose: Transform3D


## The point at the driver's window a sheet is held out from, in the world (#355).
func window_hold() -> Vector3:
	return to_global(WINDOW_HOLD)


func _ready() -> void:
	_visual = $VanPresentation
	_visual.configure(self)
	_door_hands = RearDoorHands.new()
	_door_hands.name = "RearDoorHands"
	_door_hands.van = self
	add_child(_door_hands)
	floor_snap_length = 0.4
	var collision: CollisionShape3D = $CollisionShape3D
	var physical_shape := collision.shape as BoxShape3D
	var clearance_shape := BoxShape3D.new()
	clearance_shape.size = physical_shape.size - Vector3.UP * TURN_FLOOR_CLEARANCE
	_turn_shape_pose = collision.transform
	_turn_shape_pose.origin.y += TURN_FLOOR_CLEARANCE * 0.5
	_turn_query.shape = clearance_shape
	_turn_query.exclude = [get_rid()]
	_turn_query.collision_mask = collision_mask
	_turn_query.margin = 0.005
	var way_shape := BoxShape3D.new()
	way_shape.size = physical_shape.size - Vector3.UP * WAY_FLOOR_CLEARANCE
	_way_shape_pose = collision.transform
	_way_shape_pose.origin.y += WAY_FLOOR_CLEARANCE * 0.5
	_way_query.shape = way_shape
	_way_query.exclude = [get_rid()]
	_way_query.collision_mask = collision_mask
	_way_query.margin = 0.005


func _physics_process(delta: float) -> void:
	clock += delta
	if replaying:
		_visual.update_vehicle(delta)
		return
	_collision_cooldown = maxf(0.0, _collision_cooldown - delta)
	var active := occupied and input_enabled and not held and not scripted and not holding_line
	throttle = Input.get_action_strength("accelerate") if active and engine_on else 0.0
	var brake := Input.get_action_strength("brake") if active else 0.0
	var handbrake := Input.is_action_pressed("handbrake") if active \
		else not scripted and not holding_line
	handbrake_pulled = active and handbrake
	var requested_steer := Input.get_axis("steer_right", "steer_left") if active else 0.0
	if scripted:
		throttle = scripted_throttle
		brake = scripted_brake
		requested_steer = scripted_steer
	if foot_on_brake and active and (throttle > 0.0 or brake > 0.0 or handbrake
			or requested_steer != 0.0):
		foot_on_brake = false
	braking = brake > 0.0 or handbrake or foot_on_brake
	horn_on = active and Input.is_action_pressed("horn")
	if holding_line:
		steering = 0.0
	elif not locked:
		steering = move_toward(steering, requested_steer, delta * 2.0)
	var speed_limit := reverse_speed if gear < 0 else maximum_speed
	if health <= 0.0:
		speed_limit = minf(speed_limit, LIMP_SPEED)
	var pull := 0.0 if holding_line else slope_pull() * delta
	if braking:
		speed = move_toward(speed + pull, 0.0,
			(LOCKED_GRIP if locked else brake_deceleration) * delta)
	else:
		var drive_force := throttle * acceleration * gear
		var drag := 0.0 if holding_line else 0.28 + absf(speed) * 0.035 + speed * speed * 0.001
		speed = move_toward(speed, 0.0, drag * delta)
		speed = clampf(speed + drive_force * delta + pull, -reverse_speed, speed_limit)
	if chocked and speed > 0.0:
		speed = 0.0
	var yaw := speed * lock_curvature * delta if locked \
		else speed / wheelbase * tan(steering * _steering_limit()) * delta
	if not _rotation_blocked(yaw):
		rotate_y(yaw)
	velocity.x = -global_basis.z.x * speed
	velocity.z = -global_basis.z.z * speed
	velocity.y = -0.5 if is_on_floor() else velocity.y - 18.0 * delta
	var before := velocity
	move_and_slide()
	actual_speed = get_real_velocity().dot(-global_basis.z)
	for index in range(get_slide_collision_count()):
		var collision := get_slide_collision(index)
		if absf(collision.get_normal().y) < 0.6:
			var impact := absf(before.dot(collision.get_normal()))
			if impact > 1.0 and _collision_cooldown <= 0.0:
				collided.emit(impact)
				_collision_cooldown = 0.6
				if not scripted and impact > DAMAGE_FROM:
					health = maxf(0.0, health - (impact - DAMAGE_FROM) * DAMAGE_PER)
			speed *= clampf(1.0 - impact / maxf(absf(speed), 0.1), 0.0, 0.9)
	_update_accessories(delta)
	_visual.update_vehicle(delta)


func clock_text() -> String:
	return "%02d:%02d" % [int(clock / 3600.0) % 24, int(clock / 60.0) % 60]


func reset_clock() -> void:
	clock = CLOCK_START


func door_handle() -> Vector3:
	return _visual.door_handle()


func door_opening_toward(point: Vector3) -> float:
	return _visual.door_opening_toward(point)


## Whether the rear doors have room to swing round to the sides.
func rear_swing_clear() -> bool:
	return _visual.rear_swing_clear()


func steering_for(curvature: float) -> float:
	return clampf(atan(curvature * wheelbase) / _steering_limit(), -1.0, 1.0)


func _steering_limit() -> float:
	return maximum_steering / (1.0 + absf(speed) * 0.045)


func slope_pull() -> float:
	if not is_on_floor():
		return 0.0
	return SLOPE_GRAVITY * get_floor_normal().dot(-global_basis.z)


## Whether the van can hold its line for `seconds` at its speed and meet nothing (rework Plan E's
## moments): its body swept straight along its way, over the ground's slope.
func clear_ahead(seconds: float) -> bool:
	var way := -global_basis.z * (-1.0 if speed < 0.0 else 1.0)
	if is_on_floor():
		way = way.slide(get_floor_normal())
	_way_query.transform = global_transform * _way_shape_pose
	_way_query.motion = way.normalized() * (absf(speed) * seconds + CLEAR_MARGIN)
	var free := get_world_3d().direct_space_state.cast_motion(_way_query)
	return free.size() < 2 or free[0] >= 1.0


func _rotation_blocked(yaw: float) -> bool:
	if is_zero_approx(yaw):
		return false
	var next_pose := global_transform.rotated_local(Vector3.UP, yaw)
	_turn_query.transform = next_pose * _turn_shape_pose
	return not get_world_3d().direct_space_state.intersect_shape(_turn_query, 1).is_empty()


func _unhandled_input(event: InputEvent) -> void:
	if not occupied or not input_enabled or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("change_gear"):
		_move_lever()
	elif event.is_action_pressed("headlights"):
		_cycle_headlights()
		switch_operated.emit()
	elif event.is_action_pressed("wipers"):
		wiper_setting = (wiper_setting + 1) % 3
		switch_operated.emit()
	elif event.is_action_pressed("cabin_light"):
		cabin_light = not cabin_light
		cabin_light_switched.emit()
	elif event.is_action_pressed("indicator_left"):
		_set_indicator(-1)
	elif event.is_action_pressed("indicator_right"):
		_set_indicator(1)
	elif event.is_action_pressed("hazards"):
		hazards_on = not hazards_on
		_restart_blink()
	elif event.is_action_pressed("window_left"):
		left_window_target = 1.0 - left_window_target
		window_operated.emit()
	elif event.is_action_pressed("window_right"):
		right_window_target = 1.0 - right_window_target
		window_operated.emit()


## Q moves the lever one notch along R N D, as on a real automatic: from D or R into N at any
## speed, where the engine drives nothing and the van rolls free; from N into the gear the way the
## van rolls (D forward, R backward), and with it stopped on to the next notch, R after D and D
## after R: a gear against the way the van rolls needs a stop. Each notch is heard.
func _move_lever() -> void:
	if gear != 0:
		_lever_heading = -gear
		gear = 0
	elif speed > LEVER_STOP:
		gear = 1
	elif speed < -LEVER_STOP:
		gear = -1
	else:
		gear = _lever_heading
	gear_changed.emit()


## The lever's letter on the van's displays: "D", "N" or "R".
func gear_letter() -> String:
	return "R" if gear < 0 else ("N" if gear == 0 else "D")


func _cycle_headlights() -> void:
	if not headlights_on:
		headlights_on = true
	elif not high_beams:
		high_beams = true
	else:
		headlights_on = false
		high_beams = false


func _set_indicator(direction: int) -> void:
	indicator = 0 if indicator == direction else direction
	hazards_on = false
	_turn_started = false
	_restart_blink()


func _restart_blink() -> void:
	_blink_time = 0.0
	indicator_lit = indicator != 0 or hazards_on
	if indicator_lit:
		indicator_clicked.emit(true)


func switch_off() -> void:
	if engine_on:
		engine_stopped.emit()
	engine_on = false
	_ignition = -1.0
	headlights_on = false
	high_beams = false
	wiper_setting = 0
	cabin_light = false


func start_engine() -> void:
	if engine_on:
		return
	engine_on = true
	_ignition = 0.0
	engine_started.emit()


func ignition_sweep() -> float:
	if _ignition < 0.0:
		return 0.0
	return sin(PI * clampf(_ignition / IGNITION_SECONDS, 0.0, 1.0))


func _update_ignition(delta: float) -> void:
	if _ignition < 0.0:
		return
	_ignition += delta
	if _ignition >= IGNITION_SECONDS:
		_ignition = -1.0
		headlights_on = true
		wiper_setting = 1


func _update_accessories(delta: float) -> void:
	_update_ignition(delta)
	left_window = move_toward(left_window, left_window_target, delta / 2.0)
	right_window = move_toward(right_window, right_window_target, delta / 2.0)
	if indicator != 0 or hazards_on:
		_blink_time += delta
		if _blink_time >= 0.45:
			_blink_time -= 0.45
			indicator_lit = not indicator_lit
			indicator_clicked.emit(indicator_lit)
	else:
		indicator_lit = false
	if indicator != 0 and not hazards_on:
		if steering * -indicator > 0.4 and absf(speed) > 1.0:
			_turn_started = true
		if _turn_started and absf(steering) < 0.12:
			indicator = 0
			_turn_started = false
	if wiper_setting > 0:
		_wiper_time += delta * WIPER_CYCLES[wiper_setting]
		var half_cycle := int(_wiper_time * 2.0)
		if half_cycle != _wiper_half:
			_wiper_half = half_cycle
			wiper_swept.emit()
		wiper_angle = WIPER_PARK + WIPER_SWEEP * (1.0 - cos(_wiper_time * TAU)) * 0.5
	else:
		wiper_angle = move_toward(wiper_angle, WIPER_PARK, delta * 2.4)


func wiper_cycles() -> float:
	return _wiper_time


func recover(at: Transform3D) -> void:
	replaying = false
	health = MAX_HEALTH
	_door_hands.cancel()
	global_transform = at
	velocity = Vector3.ZERO
	speed = 0.0
	actual_speed = 0.0
	steering = 0.0
	locked = false
	lock_curvature = 0.0
	foot_on_brake = false
	gear = 1
	_lever_heading = -1
	indicator = 0
	hazards_on = false
	rear_doors_open = false
	chocked = false
	_turn_started = false
	reset_physics_interpolation()
	if _visual != null and _visual.chase_camera != null:
		_visual.chase_camera.call("snap")


## The hasp across the rear doors, where a bolt seal goes through them (step 2e-3), in the world.
func seal_point() -> Vector3:
	return to_global(SEAL_POINT)


## A bolt seal numbered `number` through the rear doors' hasp: they stay shut until it is cut.
func put_seal(number: String) -> void:
	sealed = true
	seal_number = number


## The seal cut off the hasp at the consignee's door (its number kept, as logged).
func cut_seal() -> void:
	sealed = false


## Ethan (`driver`) opens the rear doors by hand (part B, `rear_door_hands.gd`); false if a job on
## them is already under way.
func open_rear_doors(driver: Node3D) -> bool:
	return not rear_doors_open and _door_hands.start(driver, true, _rear_door_nodes(),
		_rear_door_extents())


## Ethan (`driver`) closes the rear doors by hand, the left first.
func close_rear_doors(driver: Node3D) -> bool:
	return rear_doors_open and _door_hands.start(driver, false, _rear_door_nodes(),
		_rear_door_extents())


## Whether Ethan is at the rear doors by hand just now.
func rear_doors_busy() -> bool:
	return _door_hands.busy()


## Which door his hand holds, with which hand and where, while it does (`rear_door_hands.gd`).
func rear_door_hold() -> Dictionary:
	return _door_hands.hold()


## The rear doors' angles from shut, left and right, while his hands work them; else empty.
func rear_door_angles() -> Array[float]:
	return _door_hands.angles()


func _rear_door_nodes() -> Array[Node3D]:
	var doors: Array[Node3D] = []
	for index in range(2):
		doors.append(_visual.call("rear_door", index))
	return doors


func _rear_door_extents() -> Array[AABB]:
	var extents: Array[AABB] = []
	for index in range(2):
		extents.append(_visual.call("rear_door_extent", index))
	return extents


## Empty, unsealed and shut at the back, as a mission starts again from the beginning.
func unload() -> void:
	_door_hands.cancel()
	load_kg = 0.0
	load_z = 0.0
	sealed = false
	seal_number = ""
	rear_doors_open = false


## Where a bridge plate laid into the hold rests on its rear sill, in the world, on the body as
## it stands, settled under its load (#287).
func sill() -> Vector3:
	return _visual.to_global(VanHold.SILL)


## A point of the hold (`local`, in the van's frame) where the body puts it, settled under its
## load and following the ground.
func floor_point(local: Vector3) -> Vector3:
	return _visual.to_global(local)


## The van's body as drawn, which its hold and a load in it ride with.
func body() -> Node3D:
	return _visual


## A load of `kg` set down `at_z` along the van (its frame), so its weight sits where it stands.
func add_load(kg: float, at_z: float) -> void:
	if kg <= 0.0:
		return
	load_z = (load_z * load_kg + at_z * kg) / (load_kg + kg)
	load_kg += kg


func remove_load(kg: float, at_z: float) -> void:
	var left := maxf(0.0, load_kg - kg)
	load_z = (load_z * load_kg - at_z * kg) / left if left > 0.0 else 0.0
	load_kg = left


## Shown at `pose`, where the shelter camera's tape had it (Mission 1's replay), its wheels turning
## at `wheels`, its steering and its stop lamps as they were then: its own driving paused, where it
## really stands and how kept for end_replay().
func show_replay(pose: Transform3D, wheels: float, steer: float, stopping: bool) -> void:
	if not replaying:
		replaying = true
		_live = [global_transform, actual_speed, steering, braking]
	global_transform = pose
	actual_speed = wheels
	steering = steer
	braking = stopping


func end_replay() -> void:
	if replaying:
		replaying = false
		global_transform = _live[0]
		actual_speed = _live[1]
		steering = _live[2]
		braking = _live[3]


## The camera of the view at the wheel (C75): behind the van in third person, the cockpit's in first.
func get_camera() -> Camera3D:
	return _visual.chase_camera if view == "third" else _visual.driving_camera


func get_cockpit_camera() -> Camera3D:
	return _visual.driving_camera


func get_window_openness() -> float:
	return maxf(left_window, right_window)
