class_name Lunge
extends RefCounted
## The step that a blow takes towards what it strikes. For that moment the knight runs more slowly.

const SECONDS := 0.12
const SLOWED_SECONDS := 0.18
const SLOWED_SHARE := 0.5
## So close to an enemy it needs no step.
const ARM_LENGTH := 1.1
## Whoever stands further aside is not in the way.
const SHOULDER_WIDTH := 0.8

## The share of its speed the knight keeps for running.
var run_share: float:
	get:
		return _slowed_share if _seconds < SLOWED_SECONDS else 1.0

var _direction := Vector2.ZERO
var _distance := 0.0
var _seconds := INF
var _slowed_share := SLOWED_SHARE


## Enemies are seen from the knight. Who runs the other way is not dragged along.
func start(
	direction: Vector2, distance: float, movement: Vector2, enemies: Array[Vector2],
	slowed_share := SLOWED_SHARE
) -> void:
	_slowed_share = slowed_share
	_direction = direction
	_distance = 0.0 if movement.dot(direction) < 0.0 else distance
	_seconds = 0.0
	for enemy in enemies:
		var along := enemy.dot(direction)
		if along > 0.0 and absf(enemy.cross(direction)) < SHOULDER_WIDTH:
			_distance = clampf(along - ARM_LENGTH, 0.0, _distance)


func stop() -> void:
	_seconds = INF


## Its velocity during this time.
func advance(delta: float) -> Vector2:
	if _seconds == INF:
		return Vector2.ZERO
	var from := _way_after(_seconds)
	_seconds += delta
	return _direction * (_way_after(_seconds) - from) / delta


## Fast at first, then it settles.
func _way_after(seconds: float) -> float:
	var left := 1.0 - minf(1.0, seconds / SECONDS)
	return _distance * (1.0 - left * left)
