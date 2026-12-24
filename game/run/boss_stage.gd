class_name BossStage
extends Node3D
## Everything around the boss that is not a rule: its entrance, the weight of its blows, its end.

## Tells where it fell.
signal burst
signal over(place: Vector3)

const ROAR_SHAKE := 0.25
const FIST_SHAKE := 0.4
const WALL_SHAKE := 0.6
const FALL_SHAKE := 0.3
const BURST_SHAKE := 0.8
const FALL_FREEZE := 0.15
const BURST_FREEZE := 0.12
const FALL_SLOW_SECONDS := 0.9
const FALL_TIME_SCALE := 0.4
const RUBBLE := 26
const RUBBLE_COLOR := Color(0.3, 0.31, 0.38)

@export var camera_shake: CameraShake
@export var time: TimeControl
@export var hud: RunHud


func enter(golem: EmberGolem) -> void:
	hud.announce_boss("ENEMY_EMBER_GOLEM")
	camera_shake.shake(ROAR_SHAKE)
	golem.roared.connect(camera_shake.shake.bind(ROAR_SHAKE))
	golem.ground_shaken.connect(_show_impact)
	golem.wall_struck.connect(_show_crash)


func fall(golem: EmberGolem) -> void:
	time.freeze(FALL_FREEZE)
	time.slow(FALL_SLOW_SECONDS, FALL_TIME_SCALE)
	camera_shake.shake(FALL_SHAKE)
	var effect := GolemFall.create(golem)
	effect.burst.connect(_on_burst)
	effect.over.connect(over.emit.bind(golem.global_position))
	add_child(effect)


func _on_burst() -> void:
	burst.emit()
	time.freeze(BURST_FREEZE)
	camera_shake.shake(BURST_SHAKE)


func _show_impact(place: Vector3, radius: float) -> void:
	camera_shake.shake(FIST_SHAKE)
	_add(BlastEffect.create(radius, BlastEffect.DANGER_COLOR), place + Vector3.UP * 0.1)
	_add(ShatterEffect.create(Vector2.ZERO, RUBBLE_COLOR, RUBBLE), place)


func _show_crash(place: Vector3) -> void:
	camera_shake.shake(WALL_SHAKE)
	_add(BlastEffect.create(2.0, Color.WHITE), place + Vector3.UP * 0.1)
	for height: float in [0.6, 1.8]:
		_add(ShatterEffect.create(Vector2.ZERO, RUBBLE_COLOR, RUBBLE), place + Vector3.UP * height)


func _add(effect: Node3D, place: Vector3) -> void:
	effect.position = place
	add_child(effect)
