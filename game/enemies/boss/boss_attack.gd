@abstract
class_name BossAttack
extends Node3D
## One thing the golem can do. The golem decides when, the attack knows how.

@export var first_stage := 1
@export var cooldown_seconds := 3.0

var _seconds := 0.0
var _cooldown_left := 0.0

@onready var _golem: EmberGolem = get_parent()


func cool_down(delta: float) -> void:
	_cooldown_left -= delta


func is_ready() -> bool:
	return _golem.stage >= first_stage and _cooldown_left <= 0.0 and _is_in_place()


func start() -> void:
	_seconds = 0.0
	_cooldown_left = cooldown_seconds
	_begin()


## Returns whether it is over.
func advance(delta: float) -> bool:
	_seconds += delta
	return _proceed(delta)


## Stops at once, without striking.
func cancel() -> void:
	pass


## Whether its blow lands within this time, if the prey stays where it is.
func strikes_within(_time: float) -> bool:
	return false


## Whether the prey stands where this attack makes sense.
func _is_in_place() -> bool:
	return true


@abstract func _begin() -> void


@abstract func _proceed(delta: float) -> bool
