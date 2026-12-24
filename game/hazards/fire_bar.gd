class_name FireBar
extends Hazard
## A burning bar that never stops turning.

const SECONDS_PER_TURN := 4.0
const SECONDS_BETWEEN_STRIKES := 1.0

@export var turns_clockwise := false

var _cooldown := StrikeCooldown.new(SECONDS_BETWEEN_STRIKES)

@onready var _arm: Node3D = $Arm


func _physics_process(delta: float) -> void:
	if _is_shut_down:
		return
	var turn := TAU / SECONDS_PER_TURN * delta * (-1.0 if turns_clockwise else 1.0)
	rotate_y(turn)
	_cooldown.tick(delta)
	_strike_overlapping(_cooldown.try_strike)


func _show_harmless() -> void:
	_arm.hide()
