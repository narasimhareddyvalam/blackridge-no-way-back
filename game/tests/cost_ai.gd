extends SceneTree
## The headless CPU price of Assignment 9's guards (CHANGE-BRIEF.md §4.4), by the handout's method
## and Assignment 6's script (cost_effects.gd) as its model: an empty-scene baseline, then each
## case for 60 warm-up frames and 300 timed frames at `--fixed-fps 60`, the debug view off. One
## process is one repeat; logs/ai/cost/run_cost.sh runs three fresh processes. Each case reports
## the wall time between frames (headless, nothing is drawn, so this is the CPU's share).
##
## The cases, on Mission 3's airfield (Last Run, stage 3), with Ethan out of the van and standing
## at the apron's middle. The 3 posted men do not see him there and walk their rounds; of the 24,
## the 21 posted round him face him, and those that see him attack (the costliest branch: a ray
## every tick, turning, aiming, firing). Each case prints how many men ended in each branch.
## - the 3 men (the most the design has at once), frozen (not processed), then thinking;
## - 24 men (a stress case: 21 more, posted round the apron), frozen, then thinking.
## Per man per frame = (thinking − frozen) ÷ men: everything a thinking man costs, his animation
## and aiming arms included (frozen, they do not run either). Ethan's health is topped up every
## frame, so the men's hits never end the case (a cost harness only; no test reads it).
## Cross-check: each man's own physics step (perceive, meter, tree, act; not his animation)
## timed directly, 600 steps a man, in a separate pass after the frame cases.

const HANGAR_SAVE := "[save]\nversion=2\nmission=\"last_run\"\n\n[run]\nstage=3\n"
const Guard = preload("res://features/characters/syndicate_man/armed_guard.gd")
const WARM_UP := 60
const MEASURED := 300
const STRESS := 24
const DIRECT_STEPS := 600

var _results: Dictionary = {}
var _order: Array[String] = []
var _states: Dictionary = {}
var _men: Array = []
var _scratch := ""
var _app: Node3D
var _driver: CharacterBody3D
var _encounter: Node
var _extra: Array[Node3D] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await _case("empty scene", Callable())
	await _open_app()
	var men: Array = _encounter.get("guards")
	_men = men
	await _set_thinking(men, false)
	await _case("3 men, frozen", _keep_alive)
	await _set_thinking(men, true)
	await _case("3 men, thinking", _keep_alive)
	_add_extra(STRESS - men.size())
	var all: Array = men + _extra
	_men = all
	await _set_thinking(all, false)
	await _case("%d men, frozen" % STRESS, _keep_alive)
	await _set_thinking(all, true)
	await _case("%d men, thinking" % STRESS, _keep_alive)
	await _set_thinking(all, false)
	var direct := _direct(men)
	_report(men.size(), direct)


func _case(label: String, step: Callable) -> void:
	var walls: Array[float] = []
	var last := Time.get_ticks_usec()
	for frame in range(WARM_UP + MEASURED):
		if step.is_valid():
			step.call()
		await process_frame
		var now := Time.get_ticks_usec()
		if frame >= WARM_UP:
			walls.append((now - last) / 1000.0)
		last = now
	_results[label] = _stats(walls)
	_order.append(label)
	var counts := {}
	for man: Node in _men:
		var word := String(man.get("state"))
		counts[word] = int(counts.get(word, 0)) + 1
	_states[label] = counts


func _keep_alive() -> void:
	_encounter.set("health", 1.0e9)


func _set_thinking(men: Array, on: bool) -> void:
	for man: Node3D in men:
		man.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	_encounter.call("reset")
	for man: Node3D in _extra:
		man.call("reset")
	await process_frame


## 21 more men, posted on a ring round the apron's middle, facing in, each walking a short round.
func _add_extra(count: int) -> void:
	var field := _encounter.get("airfield") as Node3D
	var apron: Rect2 = field.get("apron")
	var middle := Vector3(apron.get_center().x, 0.0, apron.get_center().y)
	var gather := maxf(8.0, minf(apron.size.x, apron.size.y) * 0.35)
	for index in range(count):
		var angle := TAU * float(index) / count
		var at := middle + Vector3(cos(angle), 0.0, sin(angle)) * gather
		var man := Guard.new()
		man.name = "CostMan%d" % (index + 1)
		_encounter.add_child(man)
		man.target = _driver
		man.target_active = func() -> bool: return bool(_driver.get("active"))
		var points: Array[Vector3] = [at, at + Vector3(0.0, 0.0, 4.0)]
		man.call("setup", Transform3D(Basis.looking_at((middle - at).normalized(), Vector3.UP),
			at), points)
		_extra.append(man)


## Each man's own physics step, timed directly (the cross-check).
func _direct(men: Array) -> Dictionary:
	_encounter.call("reset")
	var each: Array[float] = []
	var step := 1.0 / Engine.physics_ticks_per_second
	for man: Node3D in men:
		var started := Time.get_ticks_usec()
		for tick in range(DIRECT_STEPS):
			man.call("_physics_process", step)
			_keep_alive()
		each.append((Time.get_ticks_usec() - started) / 1000.0 / DIRECT_STEPS)
	return {"per_step_ms": each}


func _open_app() -> void:
	_scratch = OS.get_temp_dir().path_join("blackridge-cost-ai-%d-%d.cfg" % [
		OS.get_process_id(), Time.get_ticks_usec()])
	var file := FileAccess.open(_scratch, FileAccess.WRITE)
	file.store_string(HANGAR_SAVE)
	file.close()
	_app = (load("res://app/first_drive.tscn") as PackedScene).instantiate() as Node3D
	_app.get_node("DrivingTrial").checkpoint_path = _scratch
	root.add_child(_app)
	await process_frame
	await process_frame
	_app.call("_begin")
	for frame in range(20):
		await physics_frame
	_driver = _app.get("driver") as CharacterBody3D
	_encounter = (_app.get("run") as Node).get("encounter") as Node
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)
	await process_frame
	var release := InputEventAction.new()
	release.action = "interact"
	release.pressed = false
	Input.parse_input_event(release)
	for frame in range(150):
		await physics_frame
	var view := _app.get("ai_debug") as Node3D
	var men: Array = _encounter.get("guards")
	var field := _encounter.get("airfield") as Node3D
	var apron: Rect2 = field.get("apron")
	var middle := Vector3(apron.get_center().x, 0.0, apron.get_center().y)
	_driver.global_position = middle + Vector3.UP * 0.1
	_driver.velocity = Vector3.ZERO
	print("debug view shown: %s; men: %d; Ethan at the apron's middle %s" % [
		bool(view.get("shown")) if view != null else false, men.size(), middle])


func _stats(values: Array[float]) -> Dictionary:
	var sorted := values.duplicate()
	sorted.sort()
	var mean := 0.0
	for value in values:
		mean += value
	mean /= values.size()
	return {"mean": mean, "p95": sorted[int(sorted.size() * 0.95)], "max": sorted[-1]}


func _report(few: int, direct: Dictionary) -> void:
	print("Headless CPU price of the guards: wall time between frames, %d measured after %d"
		% [MEASURED, WARM_UP] + " to warm up, at a fixed %d fps, the debug view off"
		% Engine.physics_ticks_per_second)
	print("%-22s %9s %9s %9s   %s" % ["case", "mean ms", "p95 ms", "max ms",
		"the men's states at the end"])
	for label in _order:
		var row: Dictionary = _results[label]
		print("%-22s %9.4f %9.4f %9.4f   %s" % [label, row["mean"], row["p95"], row["max"],
			_states.get(label, {})])
	var few_cost: float = (_results["3 men, thinking"]["mean"]
		- _results["3 men, frozen"]["mean"]) / few
	var many_label := "%d men, thinking" % STRESS
	var many_cost: float = (_results[many_label]["mean"]
		- _results["%d men, frozen" % STRESS]["mean"]) / STRESS
	print("PER MAN, %d men: %.4f ms a frame ((thinking - frozen) / %d)" % [few, few_cost, few])
	print("PER MAN, %d men: %.4f ms a frame ((thinking - frozen) / %d)" % [STRESS, many_cost,
		STRESS])
	var steps: Array = direct["per_step_ms"]
	var direct_mean := 0.0
	for value: float in steps:
		direct_mean += value
	direct_mean /= steps.size()
	print("DIRECT: one man's physics step, %d steps each: %s ms; mean %.4f ms" % [DIRECT_STEPS,
		", ".join(steps.map(func(v: float) -> String: return "%.4f" % v)), direct_mean])
	print("BUDGET: 0.1000 ms per man per frame (CHANGE-BRIEF.md §4.4): %s at %d men, %s at %d"
		% ["within" if few_cost <= 0.1 else "OVER", few, "within" if many_cost <= 0.1
		else "OVER", STRESS])
	print("COST RESULT: %d cases measured" % _order.size())
	if FileAccess.file_exists(_scratch):
		DirAccess.remove_absolute(_scratch)
	quit(0)
