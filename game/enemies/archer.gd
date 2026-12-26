class_name Archer
extends RangedEnemy
## Reddens while an ember gathers at the tip of its arrow, stops following its prey for a moment, then shoots.

const AIM_SECONDS := 1.0
## For so long the arrow already points where it will fly.
const LOCKED_SECONDS := 0.4
const RELOAD_SECONDS := 1.4
const ARROW_BONE := &"arrow"
const ARROW_SCENE := preload("res://game/enemies/arrow.tscn")

@export var arrow_speed := Arrow.SPEED

var _aim_seconds := 0.0
var _reload_seconds := 0.0
var _ember := ArrowEmber.new()


func _ready() -> void:
	super()
	_body.carry(_ember, ARROW_BONE)


func _act(delta: float) -> void:
	_reload_seconds = maxf(0.0, _reload_seconds - delta)
	if _aim_seconds > 0.0:
		_aim(delta)
	elif _take_position(delta) and _reload_seconds == 0.0:
		_aim_seconds = AIM_SECONDS
		_threaten(0.0)
		_start_attack()


func _aim(delta: float) -> void:
	_aim_seconds -= delta
	_threaten(1.0 - _aim_seconds / AIM_SECONDS)
	if _aim_seconds > LOCKED_SECONDS:
		_turn_towards(_offset_to_prey(), delta)
	if _aim_seconds <= 0.0:
		_calm_down()
		_reload_seconds = RELOAD_SECONDS
		_shoot()


func _threaten(share: float) -> void:
	super(share)
	_ember.share = clampf(share, 0.01, 1.0)


func _calm_down() -> void:
	super()
	_ember.share = 0.0


func _shoot() -> void:
	var arrow: Arrow = ARROW_SCENE.instantiate()
	arrow.prey = prey
	arrow.direction = facing
	arrow.speed = arrow_speed
	arrow.position = global_position
	threat_released.emit(arrow)
