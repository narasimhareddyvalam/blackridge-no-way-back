extends RefCounted
## Exercise 4: the guard's behaviour tree, and the order of its branches. The root is a Selector:
## each tick it tries its branches from the first, and the first that does not fail is what the
## guard does. So the order of the branches is their priority.
##
##   Selector "Guard", with two branches (in some order):
##     Sequence "Notice": "Can see the player?" → "Face the player"
##     Sequence "Patrol": "Walk to the point" → "Wait at the point" → "Next point"

const BT = preload("res://bt/bt_node.gd")
const Selector = preload("res://bt/selector.gd")
const Sequence = preload("res://bt/sequence.gd")
const Condition = preload("res://bt/condition.gd")
const Action = preload("res://bt/action.gd")
const Wait = preload("res://bt/wait.gd")
const WalkToPoint = preload("res://actors/walk_to_point.gd")


static func build(guard: Node3D) -> Selector:
	# EXERCISE 4: the branches are checked in this order, first to last. Which should come first?
	return Selector.new("Guard", [patrol(guard), notice()])


static func notice() -> Sequence:
	return Sequence.new("Notice", [
		Condition.new("Can see the player?", func(_actor: Object, now: Dictionary) -> bool:
			return bool(now["seen"])),
		Action.new("Face the player", func(actor: Object, now: Dictionary) -> int:
			actor.call("face_player", float(now["delta"]))
			return BT.SUCCESS),
	])


static func patrol(guard: Node3D) -> Sequence:
	return Sequence.new("Patrol", [
		WalkToPoint.new(),
		Wait.new("Wait at the point", float(guard.get("wait_seconds"))),
		Action.new("Next point", func(actor: Object, _now: Dictionary) -> int:
			actor.call("next_point")
			return BT.SUCCESS),
	])
