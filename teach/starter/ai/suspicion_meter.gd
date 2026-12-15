extends RefCounted
## A guard's suspicion meter: what he perceives, turned into one number from 0 (nothing) to 1
## (sure). In sight, it rises by `rate × delta` each physics tick: 1.0 a second from NEAR out to
## the edge of his cone, rising to 2.0 a second at 0 m, and half as fast again while the player
## runs. Out of sight it drains by DRAIN a second. Using `delta` (seconds), not ticks, it fills
## in the same time at any tick rate.

const BASE_RATE := 1.0
const NEAR := 5.0
const RATE_AT_ZERO := 2.0
const RUNNING_FACTOR := 1.5
const RUNNING_SPEED := 2.5
const DRAIN := 0.5

var value := 0.0


## One tick: `seen` with nothing solid between, `distance` flat metres, `speed` his ground speed.
func update(seen: bool, distance: float, speed: float, delta: float) -> void:
	# EXERCISE 2: change `value` for this tick, as the comment at the top says: up while `seen`,
	# by `rate(distance, speed)` a second; down by DRAIN a second while not; never below 0 or
	# above 1. This stub leaves the meter where it is.
	pass


## How fast it fills, per second, at `distance` metres while he moves at `speed`.
static func rate(distance: float, speed: float) -> float:
	var near := clampf((NEAR - distance) / NEAR, 0.0, 1.0)
	var per_second := BASE_RATE + (RATE_AT_ZERO - BASE_RATE) * near
	if speed > RUNNING_SPEED:
		per_second *= RUNNING_FACTOR
	return per_second


func reset() -> void:
	value = 0.0
