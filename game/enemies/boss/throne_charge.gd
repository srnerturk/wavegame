class_name ThroneCharge
extends BossAttack
## The throne runs straight ahead. A wall only stops it, but at a broken edge its front paws lose the floor.

enum Phase { WINDING_UP, RUNNING, SPENT }

const BLOW := &"throne_charge"
const WINDUP_SECONDS := 0.9
## It still turns after its prey for this long, and then no more.
const AIMING_SECONDS := 0.6
const SPEED := 11.0
const WIDTH := 1.9
const REACH := 1.3
const LONGEST_RUN := 22.0
const HANGING_SECONDS := 3.5
## How far its body leans out there. Its rules stay on the floor.
const HANGING_OUT := 0.55
const SPENT_SECONDS := 1.0
const WINDUP := &"windup"
const CHARGE := &"charge"
const CLOSEST_START := 3.0

var _phase := Phase.WINDING_UP
var _has_struck := false


func cancel() -> void:
	_boss.calm_down()
	_king().rest_in(CharacterModel.IDLE)


func strikes_within(time: float) -> bool:
	if _phase != Phase.RUNNING or _has_struck:
		return false
	var offset := _offset_along_run()
	return absf(offset.y) <= WIDTH / 2.0 and offset.x > 0.0 and offset.x <= REACH + SPEED * time


func _is_in_place() -> bool:
	return _boss.offset_to_prey().length() >= CLOSEST_START


func _begin() -> void:
	_phase = Phase.WINDING_UP
	_has_struck = false
	_boss.perform(WINDUP)
	_boss.blow_prepared.emit(BLOW)


func _proceed(delta: float) -> bool:
	match _phase:
		Phase.WINDING_UP:
			_boss.threaten(_seconds / WINDUP_SECONDS)
			if _seconds <= AIMING_SECONDS:
				_boss.facing = _boss.offset_to_prey().normalized()
			if _seconds >= WINDUP_SECONDS:
				_enter(Phase.RUNNING)
				_king().rest_in(CHARGE)
				_boss.blow_fell.emit(BLOW)
		Phase.RUNNING:
			_run(delta)
		Phase.SPENT:
			return _seconds >= SPENT_SECONDS
	return false


func _run(delta: float) -> void:
	var own_mask := _boss.collision_mask
	# Neither guards nor the knight hold it up.
	_boss.collision_mask = Room.WALL_LAYER | Room.BROKEN_LAYER
	var collision := _boss.move_and_collide(Ground.to_world(_boss.facing * SPEED * delta))
	_boss.collision_mask = own_mask
	var offset := _offset_along_run()
	if not _has_struck and absf(offset.y) <= WIDTH / 2.0 and absf(offset.x) <= REACH:
		_has_struck = true
		_boss.struck_prey.emit()
	if collision == null:
		if _seconds >= LONGEST_RUN / SPEED:
			_stop()
	elif (collision.get_collider() as CollisionObject3D).collision_layer == Room.BROKEN_LAYER:
		_king().hang_over(HANGING_SECONDS, HANGING_OUT)
	else:
		_boss.wall_struck.emit(_boss.global_position + Ground.to_world(_boss.facing * _boss.body_radius))
		_stop()


func _stop() -> void:
	cancel()
	_enter(Phase.SPENT)


func _enter(phase: Phase) -> void:
	_phase = phase
	_seconds = 0.0


## The prey as the run sees it: x is ahead, y to the side.
func _offset_along_run() -> Vector2:
	return _boss.offset_to_prey().rotated(-_boss.facing.angle())


func _king() -> CrownedKing:
	return _boss as CrownedKing
