extends Node
## Mission 1's hit as the bus shelter's camera recorded it (the author: "a cctv camera shot ... kind
## of giving a hint to user someone recorded it"; docs/superpowers/specs/2026-12-17-hit-replay-
## design.md). Through the encounter, each physics frame after everything else has moved, it keeps
## the van's place and clock and the man's bones in the world. Played back from LEAD before the
## impact to the van's stop at the camera's own frame rate (FPS), its frames counted from the
## impact so the impact's own frame is one shown. The van and the man each show the tape
## themselves (show_replay, show_pose) and come back as they were (stop).

const FPS := 15.0
const LEAD := 2.5
const KEEP := 10.0
const DAY := "THU"
const PHYSICS_FPS := 60.0

var _van: CharacterBody3D
var _man: Node3D
var _recording := false
var _showing := false
var _vans: Array[Transform3D] = []
var _clocks: PackedFloat64Array = PackedFloat64Array()
var _poses: Array = []
var _impact := -1
var _start := 0


func _ready() -> void:
	process_physics_priority = 100


## Records `van` and `man` from now on, the old tape gone.
func record(van: CharacterBody3D, man: Node3D) -> void:
	clear()
	_van = van
	_man = man
	_man.call("read_pose", true)
	_recording = true


## The impact: the frame recorded this physics frame.
func mark_impact() -> void:
	if _recording:
		_impact = _vans.size()


func stop_recording() -> void:
	if not _recording:
		return
	_recording = false
	if is_instance_valid(_man):
		_man.call("read_pose", false)
	_start = maxi(0, _impact - int(LEAD * PHYSICS_FPS))


func has_tape() -> bool:
	return not _recording and _impact >= 0 and _impact < _vans.size() \
		and is_instance_valid(_van) and is_instance_valid(_man)


## Seconds from the replay's start to the van's stop.
func span() -> float:
	return (_vans.size() - 1 - _start) / PHYSICS_FPS


## Seconds from the replay's start to the impact.
func impact_at() -> float:
	return (_impact - _start) / PHYSICS_FPS


## The van and the man shown as they were `t` seconds into the replay, on the camera's frames.
func show_at(t: float) -> void:
	if not has_tape():
		return
	var frame := _frame_at(t)
	_showing = true
	_van.call("show_replay", _vans[frame])
	_man.call("show_pose", _poses[frame])


## The van and the man back as they are; nothing if nothing is shown.
func stop() -> void:
	if not _showing:
		return
	_showing = false
	if is_instance_valid(_van):
		_van.call("end_replay")
	if is_instance_valid(_man):
		_man.call("end_pose")


func showing() -> bool:
	return _showing


func clear() -> void:
	stop()
	if _recording and is_instance_valid(_man):
		_man.call("read_pose", false)
	_recording = false
	_vans.clear()
	_clocks.clear()
	_poses.clear()
	_impact = -1
	_start = 0


## The camera's time on its frame `t` seconds in: the day and the van's clock, to the second.
func stamp_at(t: float) -> String:
	if not has_tape():
		return ""
	var clock := _clocks[_frame_at(t)]
	return "%s  %02d:%02d:%02d" % [DAY, int(clock / 3600.0) % 24, int(clock / 60.0) % 60,
		int(clock) % 60]


func _physics_process(_delta: float) -> void:
	if not _recording or not is_instance_valid(_van) or not is_instance_valid(_man):
		return
	_vans.append(_van.global_transform)
	_clocks.append(float(_van.get("clock")))
	_poses.append(_man.call("pose_now"))
	if _impact < 0 and _vans.size() > int(KEEP * PHYSICS_FPS):
		_vans.pop_front()
		_clocks.remove_at(0)
		_poses.pop_front()


func _frame_at(t: float) -> int:
	var steps := floorf((t - impact_at()) * FPS + 0.0001)
	var frame := _impact + int(roundf(steps * PHYSICS_FPS / FPS))
	return clampi(frame, _start, _vans.size() - 1)
