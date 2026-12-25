class_name ShadowSeries
extends BossAttack
## The three blows of the knight, struck by its own shadow. Each one shows where it lands.

const BLOW := &"shadow_blow"
const WINDUPS: Array[float] = [0.75, 0.6, 0.75]
const RECOVERY_SECONDS := 0.7
## The knight's clips strike almost at once.
const LANDS_AT := 0.05
const REACH_SHARE := 0.7
const FARTHEST_PREY := 6.5
## It steps after its prey during the first part of a windup, and then the mark lies still.
const LONGEST_STEP := 2.2

var _step := 0
var _way := Vector2.ZERO
var _has_swung := false
var _blow: PlacedBeam

@onready var _mark: BlowMark = $Mark


func cancel() -> void:
	_mark.hide()


func strikes_within(time: float) -> bool:
	return _step < SwingSeries.LENGTH and _seconds + time >= WINDUPS[_step] and _reaches_prey()


func _is_in_place() -> bool:
	var sword := (_boss as ShadowSage).sword
	return sword != null and _boss.offset_to_prey().length() <= minf(sword.reach + LONGEST_STEP, FARTHEST_PREY)


func _begin() -> void:
	_step = 0
	_aim()


func _proceed(_delta: float) -> bool:
	if _step == SwingSeries.LENGTH:
		return _seconds >= RECOVERY_SECONDS
	var windup := WINDUPS[_step]
	_mark.progress = _seconds / windup
	if not _has_swung and _seconds >= windup - LANDS_AT:
		_has_swung = true
		_boss.perform(Player.swing_clip((_boss as ShadowSage).sword.id, _step))
	_boss.velocity = Ground.to_world(_way / windup)
	_boss.move_and_slide()
	if _seconds >= windup:
		_land()
	return false


func _aim() -> void:
	var sword := (_boss as ShadowSage).sword
	var offset := _boss.offset_to_prey()
	_boss.facing = offset.normalized() if offset.length() > 0.1 else _boss.facing
	_way = _boss.facing * clampf(offset.length() - sword.reach * REACH_SHARE, 0.0, LONGEST_STEP)
	var beam := sword.to_sword().beam
	if _step == SwingSeries.LENGTH - 1:
		beam = beam.widened(SwingSeries.FINISHER_BONUS).as_finisher()
	_blow = PlacedBeam.new(beam, Ground.to_plane(_boss.global_position) + _way, _boss.facing)
	_mark.announce(_blow)
	_seconds = 0.0
	_has_swung = false


func _land() -> void:
	_mark.hide()
	_boss.blow_fell.emit(BLOW)
	(_boss as ShadowSage).blow_struck.emit(_blow)
	if _reaches_prey():
		_boss.struck_prey.emit()
	_step += 1
	_seconds = 0.0
	if _step < SwingSeries.LENGTH:
		_aim()


func _reaches_prey() -> bool:
	return _blow.covers(Ground.to_plane(_boss.prey.global_position), 0.0)
