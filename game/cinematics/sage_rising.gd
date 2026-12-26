class_name SageRising
extends BossEntrance
## The gate falls shut and the candles go out one by one. Ink runs through the water, and three sages rise
## from it. Two of them are gone again before the fight begins.

const GATE := &"gate_slam"
const CANDLES := &"candles_out"
const RISING := &"light_swallowed"
const CANDLE_INTERVAL := 0.35
const INK_SECONDS := 3.0
const SECONDS_UNTIL_RISE := CANDLE_INTERVAL * 7 + INK_SECONDS
## Between him and each of his images.
const IMAGE_DISTANCE := 2.6
const GROW_SECONDS := 0.4
const SHARDS := 24

@onready var _images: Array[CharacterModel] = [$FalseLeft, $FalseRight]


func _ready() -> void:
	var ahead := (Ground.to_plane(_room.entrance()) - EnemySpawner.BOSS_PLACE).normalized()
	for i in _images.size():
		var side := ahead.orthogonal() * IMAGE_DISTANCE * (1.0 if i == 0 else -1.0)
		_images[i].position = Ground.to_world(EnemySpawner.BOSS_PLACE + side)
		_images[i].rotation.y = -ahead.angle()
		_images[i].hide()
	super()


func leave() -> void:
	super()
	for image in _images:
		image.hide()
		_splash(image.position)


func _lead_up(tween: Tween) -> void:
	heard.emit(GATE)
	tween.tween_interval(CANDLE_INTERVAL)
	tween.tween_callback(heard.emit.bind(CANDLES))
	for stand in _room.candelabra():
		tween.tween_callback(stand.snuff)
		tween.tween_interval(CANDLE_INTERVAL)
	_cross_floor(tween, RISING, INK_SECONDS)


func _rise() -> void:
	for stand in _room.candelabra():
		stand.kindle()
	var growing := create_tween().set_parallel()
	for image in _images:
		image.show()
		image.scale = Vector3.ONE * 0.01
		growing.tween_property(image, "scale", Vector3.ONE, GROW_SECONDS)
		_splash(image.position)
	super()


func _splash(place: Vector3) -> void:
	var drops := ShatterEffect.create(Vector2.ZERO, InkDrop.INK, SHARDS)
	drops.position = place + Vector3.UP
	add_child(drops)
