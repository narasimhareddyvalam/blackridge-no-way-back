extends SceneTree

const Driver = preload("res://features/characters/driver/driver.gd")
const Gun = preload("res://features/weapons/pistol/handgun.gd")

var _driver: CharacterBody3D
var _gun: Node3D
var _rifle: Node
var _checks := 0
var _failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(description: String, passed: bool) -> void:
	_checks += 1
	if not passed:
		_failures += 1
	print(("PASS: " if passed else "FAIL: ") + description)


func _run() -> void:
	create_timer(60.0, true, false, true).timeout.connect(func() -> void: quit(2))
	_floor(Vector3(200.0, 0.2, 200.0), Vector3(0.0, -0.1, 0.0))
	_driver = Driver.new()
	root.add_child(_driver)
	_driver.call("set_active", true)
	_gun = Gun.new()
	root.add_child(_gun)
	_gun.set("armed", true)
	_rifle = _driver.get("_rifle")
	await _wait(0.2)
	Input.action_press("accelerate")
	_driver.call("set_aiming", true, _gun)
	await _wait(5.0)
	_check("Walking while drawing reaches aim and permits firing",
		String(_rifle.get("state")) == "aim" and bool(_driver.call("can_fire")))
	_driver.call("set_aiming", false, _gun)
	await _wait(2.0)
	_check("Releasing aim while walking finishes lowering to ready",
		String(_rifle.get("state")) == "ready")
	Input.action_release("accelerate")
	_driver.call("set_aiming", true, _gun)
	await _wait(3.0)
	var muzzle: Vector3 = _driver.call("muzzle")
	var exclude: Array[RID] = [_driver.get_rid()]
	_gun.call("pull", muzzle, muzzle + Vector3.FORWARD * 10.0, exclude)
	var sound := _gun.get("_sound") as AudioStreamPlayer3D
	var flash := _gun.get("_flash") as OmniLight3D
	_check("Shot audio originates at the visible rifle muzzle",
		sound.global_position.distance_to(muzzle) < 0.001)
	_check("Muzzle light is visible at the rifle muzzle",
		flash.is_visible_in_tree() and flash.global_position.distance_to(muzzle) < 0.001
		and flash.light_energy > 0.0)
	Input.action_press("accelerate")
	_driver.call("set_aiming", false, _gun)
	await _wait(3.0)
	_check("Walking during recoil then releasing aim returns to ready",
		String(_rifle.get("state")) == "ready")
	Input.action_release("accelerate")
	await _wait(2.0)
	_driver.call("set_aiming", true, _gun)
	await _wait(0.1)
	_gun.set("magazine", 12)
	_gun.call("reload")
	await _wait(0.1)
	_check("Reload during raising starts the reload pose immediately",
		String(_rifle.get("state")) == "reload")
	await _wait(4.0)
	_check("Reload completes with a full magazine and aim restored",
		int(_gun.get("magazine")) == 30 and not bool(_gun.get("reloading"))
		and String(_rifle.get("state")) == "aim")
	_gun.set("armed", false)
	_driver.call("set_aiming", false)
	_driver.global_position = Vector3.ZERO
	_driver.velocity = Vector3.ZERO
	(_driver.get("_pivot") as Node3D).rotation = Vector3.ZERO
	_floor(Vector3(10.0, 3.0, 0.4), Vector3(0.0, 1.5, -2.0))
	await _wait(0.2)
	Input.action_press("accelerate")
	await _wait(2.0)
	var before := _driver.global_position
	await _wait(0.5)
	var player := _driver.get("_player") as AnimationPlayer
	_check("A wall stops Ethan's feet as well as his body",
		_driver.global_position.distance_to(before) < 0.01
		and player.current_animation == "Idle")
	Input.action_release("accelerate")
	Input.action_press("steer_right")
	await _wait(0.5)
	_check("Moving clear of the wall resumes walking", player.current_animation == "Walk")
	Input.action_release("steer_right")
	_gun.set("armed", true)
	_gun.call("refill")
	muzzle = _driver.call("muzzle")
	_gun.call("pull", muzzle, muzzle + Vector3.FORWARD * 10.0, exclude)
	_gun.call("refill")
	_check("Retry clears the previous shot's muzzle flash", is_zero_approx(flash.light_energy))
	print("ANIMATION REALISM RESULT: %d/%d passed; %d failed" % [
		_checks - _failures, _checks, _failures])
	quit(1 if _failures > 0 else 0)


func _floor(size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	root.add_child(body)
	body.position = at


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
