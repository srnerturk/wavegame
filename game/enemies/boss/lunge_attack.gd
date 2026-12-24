class_name LungeAttack
extends BossAttack
## A thrust that carries him along a narrow lane. In the storm he turns and thrusts again.

const BLOW := &"lunge"
const LENGTH := 9.0
const WIDTH := 1.5
const WINDUP_SECONDS := 0.6
const SPEED := 26.0
const RECOVERY_SECONDS := 0.45
const NEAREST_PREY := 2.5
const FARTHEST_PREY := 11.0
## By stage.
const THRUSTS: Array[int] = [1, 1, 3]

enum Phase { WINDING_UP, THRUSTING, RECOVERING }

var _phase := Phase.WINDING_UP
var _direction := Vector2.RIGHT
var _way_left := 0.0
var _thrusts_left := 0
var _own_mask := 0

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	_own_mask = _boss.collision_mask
	_warning.top_level = true
	_warning.shape = FloorSeal.Shape.LANE
	_warning.hide()


func thrusts() -> int:
	return THRUSTS[_boss.stage - 1]


func cancel() -> void:
	_warning.hide()
	_boss.collision_mask = _own_mask


func strikes_within(time: float) -> bool:
	if _phase == Phase.RECOVERING:
		return false
	var running := time if _phase == Phase.THRUSTING else _seconds + time - WINDUP_SECONDS
	var place := _prey_along_thrust()
	return (
		running > 0.0 and absf(place.y) <= WIDTH / 2.0
		and place.x > 0.0 and place.x <= _boss.body_radius + minf(SPEED * running, _way_left)
	)


func _is_in_place() -> bool:
	var distance := _boss.offset_to_prey().length()
	return distance >= NEAREST_PREY and distance <= FARTHEST_PREY


func _begin() -> void:
	_thrusts_left = thrusts()
	_aim()


func _proceed(delta: float) -> bool:
	match _phase:
		Phase.WINDING_UP:
			_warning.progress = _seconds / WINDUP_SECONDS
			if _seconds >= WINDUP_SECONDS:
				_phase = Phase.THRUSTING
				_boss.blow_fell.emit(BLOW)
				# Not even his own soldiers stop him.
				_boss.collision_mask = Boss.WALL_LAYER
		Phase.THRUSTING:
			_thrust(delta)
		Phase.RECOVERING:
			return _seconds >= RECOVERY_SECONDS
	return false


func _aim() -> void:
	_phase = Phase.WINDING_UP
	_seconds = 0.0
	_thrusts_left -= 1
	var offset := _boss.offset_to_prey()
	_direction = offset.normalized() if offset.length() > 0.1 else _boss.facing
	_boss.facing = _direction
	var length := minf(LENGTH, _boss.distance_to_wall(_direction, LENGTH))
	_way_left = maxf(0.0, length - _boss.body_radius)
	_warning.size = Vector2(length, WIDTH)
	_warning.global_position = _boss.global_position + Ground.to_world(
		_direction * length / 2.0, DangerMark.HEIGHT)
	_warning.global_rotation.y = -_direction.angle()
	_warning.progress = 0.0
	_warning.show()
	_boss.perform(&"lunge")


func _thrust(delta: float) -> void:
	_boss.velocity = Ground.to_world(_direction * SPEED)
	_boss.move_and_slide()
	_way_left -= SPEED * delta
	var place := _prey_along_thrust()
	if absf(place.y) <= WIDTH / 2.0 and absf(place.x) <= _boss.body_radius + SPEED * delta:
		_boss.struck_prey.emit()
	if _way_left > 0.0:
		return
	cancel()
	if _thrusts_left > 0:
		_aim()
	else:
		_phase = Phase.RECOVERING
		_seconds = 0.0


## The prey as the thrust sees it: x is ahead, y to the side.
func _prey_along_thrust() -> Vector2:
	return _boss.offset_to_prey().rotated(-_direction.angle())
