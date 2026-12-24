class_name CommanderRising
extends BossEntrance
## The gate falls shut, frost creeps to a kneeling statue, and the Commander breaks out of it.

const LINE := preload("res://content/story/commander_line.tres")
const GATE := &"rampart_gate"
const FROST := &"frost_spread"
const CRACKING := &"commander_rise"
const GATE_SECONDS := 1.5
const FROST_SECONDS := 3.0
const CRACKING_SECONDS := 1.0
const SECONDS_UNTIL_RISE := GATE_SECONDS + FROST_SECONDS + CRACKING_SECONDS
const STATUE_RADIUS := 0.6
const TREMBLES := 20
const TREMBLE := 0.05
const SHARDS := 40
const BURST_RADIUS := 3.5

@onready var _statue: CharacterModel = $Statue


func _ready() -> void:
	_statue.position = Ground.to_world(EnemySpawner.BOSS_PLACE)
	_statue.rotation.y = -(Ground.to_plane(_room.entrance()) - EnemySpawner.BOSS_PLACE).angle()
	_statue.play(DawnlessCommander.KNEEL)
	BodyTint.lay_over(_statue, Enemy.FROZEN_TINT)
	_statue.add_child(FrostShell.create(STATUE_RADIUS))
	super()


func _lead_up(tween: Tween) -> void:
	heard.emit(GATE)
	tween.tween_interval(DawnlessCommander.KNEEL_SECONDS)
	tween.tween_callback(_statue.hold_still.bind(true))
	for candle in _room.candles():
		tween.tween_callback(candle.go_out)
	tween.tween_interval(GATE_SECONDS - DawnlessCommander.KNEEL_SECONDS)
	_cross_floor(tween, FROST, LINE, FROST_SECONDS)
	tween.tween_callback(heard.emit.bind(CRACKING))
	var place := _statue.position
	for i in TREMBLES:
		var strength := TREMBLE * (i + 1) / TREMBLES
		var side := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		tween.tween_property(
			_statue, "position", place + side * strength, CRACKING_SECONDS / TREMBLES)


## The ice that flies apart hides that the statue makes way for the Commander himself.
func _rise() -> void:
	_statue.hide()
	var shards := ShatterEffect.create(Vector2.ZERO, SpellEffect.ICE, SHARDS)
	var burst := BlastEffect.create(BURST_RADIUS, SpellEffect.ICE)
	for effect: Node3D in [shards, burst]:
		effect.position = Ground.to_world(EnemySpawner.BOSS_PLACE, 1.0)
		add_child(effect)
	super()
