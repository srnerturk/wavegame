class_name DrainAttack
extends BossAttack
## He pulls the light out of the knight, and the knight with it. Whoever keeps away gets the light back, and it
## burns the king.

const SECONDS := 2.6
const PULL_SPEED := 3.6
const SEIZES_WITHIN := 2.6
const SECONDS_BETWEEN_LIGHTS := 0.22
const OPEN_SECONDS := 3.0
const DRAIN := &"drain"

var _next_light := 0.0


func cancel() -> void:
	_boss.calm_down()
	(_boss as CrownedKing).rest_in(CharacterModel.IDLE)


func strikes_within(time: float) -> bool:
	return _seconds + time >= SECONDS and _reaches_prey()


func _begin() -> void:
	_next_light = 0.0
	(_boss as CrownedKing).rest_in(DRAIN)
	_boss.attack_started.emit()
	_boss.blow_prepared.emit(DRAIN)


func _proceed(delta: float) -> bool:
	var king := _boss as CrownedKing
	var offset := _boss.offset_to_prey()
	_boss.facing = offset.normalized()
	_boss.threaten(_seconds / SECONDS)
	if _boss.prey is Player:
		(_boss.prey as Player).drag_along(-offset.normalized() * PULL_SPEED * delta)
	if _seconds >= _next_light:
		_next_light += SECONDS_BETWEEN_LIGHTS
		king.light_pulled.emit()
	if _seconds < SECONDS:
		return false
	cancel()
	if _reaches_prey():
		_boss.struck_prey.emit()
		king.light_flowed_back.emit()
		return true
	king.light_flowed_back.emit()
	king.leave_open(OPEN_SECONDS)
	return true


func _reaches_prey() -> bool:
	return _boss.offset_to_prey().length() <= SEIZES_WITHIN
