class_name ChargeAttack
extends BossAttack
## A run straight to the wall. The golem cannot stop, and the wall leaves it dazed.

const BLOW := &"charge"
const WIDTH := 2.0
const WINDUP_SECONDS := 1.0
const SPEED := 14.0
const STUNNED_SECONDS := 1.5
const SHORTEST_RUN := 4.0
const LONGEST_RUN := 24.0

enum Phase { WINDING_UP, RUNNING, STUNNED }

var _phase := Phase.WINDING_UP
var _direction := Vector2.RIGHT
var _way_left := 0.0
var _own_mask := 0

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	_own_mask = _boss.collision_mask
	_warning.top_level = true
	_warning.shape = FloorSeal.Shape.LANE
	_warning.hide()


func cancel() -> void:
	_warning.hide()
	_boss.collision_mask = _own_mask


func strikes_within(time: float) -> bool:
	if _phase != Phase.RUNNING:
		return false
	var offset := _offset_along_run()
	return (
		absf(offset.y) <= WIDTH / 2.0
		and offset.x > 0.0 and offset.x <= _boss.body_radius + SPEED * time
	)


func _is_in_place() -> bool:
	return _boss.distance_to_wall(_boss.facing, LONGEST_RUN) >= SHORTEST_RUN


func _begin() -> void:
	_phase = Phase.WINDING_UP
	_direction = _boss.facing
	var distance := _boss.distance_to_wall(_direction, LONGEST_RUN)
	_way_left = distance - _boss.body_radius
	_warning.size = Vector2(distance, WIDTH)
	_warning.global_position = _boss.global_position + Ground.to_world(
		_direction * distance / 2.0, DangerMark.HEIGHT
	)
	_warning.global_rotation.y = -_direction.angle()
	_warning.show()
	_boss.perform(&"charge")
	_boss.blow_prepared.emit(BLOW)


func _proceed(delta: float) -> bool:
	match _phase:
		Phase.WINDING_UP:
			_warning.progress = _seconds / WINDUP_SECONDS
			if _seconds >= WINDUP_SECONDS:
				_enter(Phase.RUNNING)
				_boss.blow_fell.emit(BLOW)
				# Nothing but the wall stops it, not even its own guards.
				_boss.collision_mask = Boss.WALL_LAYER
		Phase.RUNNING:
			_run(delta)
		Phase.STUNNED:
			return _seconds >= STUNNED_SECONDS
	return false


func _enter(phase: Phase) -> void:
	_phase = phase
	_seconds = 0.0


func _run(delta: float) -> void:
	_boss.velocity = Ground.to_world(_direction * SPEED)
	_boss.move_and_slide()
	_way_left -= SPEED * delta
	var offset := _offset_along_run()
	if absf(offset.y) <= WIDTH / 2.0 and absf(offset.x) <= _boss.body_radius:
		_boss.struck_prey.emit()
	if _way_left <= 0.0:
		_crash()


## The prey as the run sees it: x is ahead, y to the side.
func _offset_along_run() -> Vector2:
	return _boss.offset_to_prey().rotated(-_direction.angle())


func _crash() -> void:
	cancel()
	_enter(Phase.STUNNED)
	_boss.perform(&"stunned")
	_boss.wall_struck.emit(
		_boss.global_position + Ground.to_world(_direction * _boss.body_radius)
	)
