class_name ShardRise
extends Node3D
## A piece of the sun rises from what is left of a boss and flies into the sword.

## It hovers now and waits until it is sent into the sword.
signal risen
signal over
signal heard(sound: StringName)

const CHIMES := &"sun_shard"
const AWAKENING := &"sword_awakening"
const RISE_SECONDS := 1.3
const FLIGHT_SECONDS := 0.9
const REST_SECONDS := 0.6
const SECONDS := RISE_SECONDS + FLIGHT_SECONDS + REST_SECONDS
const HEIGHT := 2.4
const SPINS_PER_SECOND := 0.6
const LIGHT_ENERGY := 5.0
const FLASH_RADIUS := 2.6
const DUST_INTERVAL := 0.18

var _goal: Vector3
var _seconds_until_dust := 0.0
var _tween: Tween

## The camera follows it.
@onready var focus: Node3D = $Shard

@onready var _shard: MeshInstance3D = $Shard
@onready var _light: OmniLight3D = $Shard/Light


## The goal is a place in the world, like the scene's own position.
static func create(goal: Vector3) -> ShardRise:
	var effect: ShardRise = load("res://game/cinematics/shard_rise.tscn").instantiate()
	effect._goal = goal
	return effect


func _ready() -> void:
	heard.emit(CHIMES)
	_shard.scale = Vector3.ONE * 0.01
	_tween = create_tween()
	_tween.tween_property(_shard, "position:y", HEIGHT, RISE_SECONDS).set_trans(Tween.TRANS_SINE)
	_tween.parallel().tween_property(_shard, "scale", Vector3.ONE, RISE_SECONDS * 0.6)
	_tween.parallel().tween_property(_light, "light_energy", LIGHT_ENERGY, RISE_SECONDS)
	_tween.tween_callback(risen.emit)


## From where it hovers into the sword.
func fly() -> void:
	_tween = create_tween()
	_tween.tween_property(
		_shard, "global_position", _goal, FLIGHT_SECONDS
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_enter_sword)
	_tween.tween_property(_light, "light_energy", 0.0, REST_SECONDS)
	_tween.tween_callback(over.emit)


## Whatever it is doing is done at once.
func advance() -> void:
	_tween.custom_step(SECONDS)


func _process(delta: float) -> void:
	_shard.rotate_y(TAU * SPINS_PER_SECOND * delta)
	_seconds_until_dust -= delta
	if _seconds_until_dust <= 0.0 and _shard.mesh:
		_seconds_until_dust = DUST_INTERVAL
		_add_at_shard(LightDust.create_around(0.35, SpecialEffect.GOLD))


func leave() -> void:
	queue_free()


func _enter_sword() -> void:
	heard.emit(AWAKENING)
	_shard.mesh = null
	_add_at_shard(BlastEffect.create(FLASH_RADIUS, SpecialEffect.GOLD))
	_add_at_shard(LightDust.create_around(FLASH_RADIUS, SpecialEffect.GOLD))


func _add_at_shard(effect: Node3D) -> void:
	effect.position = _shard.position
	add_child(effect)
