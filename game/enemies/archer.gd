class_name Archer
extends RangedEnemy
## Reddens and shows a line where it aims, stops following its prey for a moment, then shoots along it.

const AIM_SECONDS := 1.0
const LOCKED_SECONDS := 0.3
const RELOAD_SECONDS := 1.4
const ARROW_SCENE := preload("res://game/enemies/arrow.tscn")

@export var arrow_speed := Arrow.SPEED

var _aim_seconds := 0.0
var _reload_seconds := 0.0

@onready var _line: DangerMark = $Body/AimLine


func _ready() -> void:
	super()
	_line.hide()


func _act(delta: float) -> void:
	_reload_seconds = maxf(0.0, _reload_seconds - delta)
	if _aim_seconds > 0.0:
		_aim(delta)
	elif _take_position(delta) and _reload_seconds == 0.0:
		_aim_seconds = AIM_SECONDS
		_line.progress = 0.0
		_line.show()
		_start_attack()


func _aim(delta: float) -> void:
	_aim_seconds -= delta
	_line.progress = 1.0 - _aim_seconds / AIM_SECONDS
	_threaten(_line.progress)
	if _aim_seconds > LOCKED_SECONDS:
		_turn_towards(_offset_to_prey(), delta)
	if _aim_seconds <= 0.0:
		_line.hide()
		_calm_down()
		_reload_seconds = RELOAD_SECONDS
		_shoot()


func _shoot() -> void:
	var arrow: Arrow = ARROW_SCENE.instantiate()
	arrow.prey = prey
	arrow.direction = facing
	arrow.speed = arrow_speed
	arrow.position = global_position
	threat_released.emit(arrow)
