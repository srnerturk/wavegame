class_name KingRising
extends BossEntrance
## The gate falls shut and the lights go out over an empty terrace with an old throne. A pale light is drawn out of the
## knight and over the floor. The throne drinks it, wakes, and rises on its four paws with the king on it.

const GATE := &"gate_slam"
const CANDLES := &"candles_out"
const DRAWING := &"light_swallowed"
const WAKING := &"statue_break"
const DARK_SECONDS := 0.8
const DRAWING_SECONDS := 2.4
const WAKING_SECONDS := 1.2
const SECONDS_UNTIL_RISE := DARK_SECONDS + DRAWING_SECONDS + WAKING_SECONDS
## So deep it sits in the floor that its paws are hidden and it looks like any other throne.
const ASLEEP_DEPTH := 0.36
const TREMBLES := 10
const TREMBLE := 0.04
const TREMBLE_SHARE := 0.45
const SHAKE := 0.2
const SHADOW_RADIUS := 0.95
## Until the king himself has grown to his full size.
const DOUBLE_SECONDS := WaveDirector.SECONDS_BETWEEN_SPAWNS + Enemy.EMERGE_SECONDS + 0.05
const CHIPS := 30
const CHIP_COLOR := Color(0.62, 0.57, 0.54)
const BURST_RADIUS := 3.2

@onready var _throne: CharacterModel = $Throne
@onready var _king: CharacterModel = $King


func _ready() -> void:
	_throne.position = Ground.to_world(EnemySpawner.BOSS_PLACE, -ASLEEP_DEPTH)
	_throne.rotation.y = -(Ground.to_plane(_room.entrance()) - EnemySpawner.BOSS_PLACE).angle()
	_king.hold(CrownedKing.SWORD)
	_king.rest_in(CrownedKing.SIT)
	CrownedKing.seat(_king, _throne)
	var shadow := ContactShadow.create(SHADOW_RADIUS)
	shadow.position += Ground.to_world(EnemySpawner.BOSS_PLACE)
	add_child(shadow)
	super()


func _lead_up(tween: Tween) -> void:
	heard.emit(GATE)
	tween.tween_interval(DARK_SECONDS / 2.0)
	tween.tween_callback(heard.emit.bind(CANDLES))
	for candle in _room.candles():
		tween.tween_callback(candle.go_out)
	tween.tween_interval(DARK_SECONDS / 2.0)
	_cross_floor(tween, DRAWING, DRAWING_SECONDS)
	_wake(tween)


## It shakes the dust off, and then the paws come out of the floor.
func _wake(tween: Tween) -> void:
	tween.tween_callback(_break_floor.bind(CHIPS / 2))
	tween.tween_callback(heard.emit.bind(WAKING))
	var place := _throne.position
	for i in TREMBLES:
		var side := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		tween.tween_property(
			_throne, "position", place + side * TREMBLE, WAKING_SECONDS * TREMBLE_SHARE / TREMBLES)
	tween.tween_callback(_camera_shake.shake.bind(SHAKE))
	tween.tween_callback(_break_floor.bind(CHIPS))
	tween.tween_property(
		_throne, "position", Vector3(place.x, 0.0, place.z), WAKING_SECONDS * (1.0 - TREMBLE_SHARE)
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The king himself grows inside of this one, which then makes way for him.
func _rise() -> void:
	_throne.position.y = 0.0
	create_tween().tween_callback(_make_way).set_delay(DOUBLE_SECONDS)
	super()


func _make_way() -> void:
	_throne.hide()
	var burst := BlastEffect.create(BURST_RADIUS, SpecialEffect.GOLD)
	burst.position = Ground.to_world(EnemySpawner.BOSS_PLACE, 0.1)
	add_child(burst)


func _break_floor(chips: int) -> void:
	var effect := ShatterEffect.create(Vector2.ZERO, CHIP_COLOR, chips)
	effect.position = Ground.to_world(EnemySpawner.BOSS_PLACE, 0.2)
	add_child(effect)
