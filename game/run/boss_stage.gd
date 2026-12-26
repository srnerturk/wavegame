class_name BossStage
extends Node3D
## Everything around the boss that is not a rule: its entrance, the weight of its blows, its end.

signal burst(kind: StringName)
signal crown_fell
## Tells where it fell.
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
## As long as it takes to sit down.
const GIVING_UP_SECONDS := 2.2
const RUBBLE := 26
const RUBBLE_COLOR := Color(0.3, 0.31, 0.38)

@export var camera_shake: CameraShake
@export var time: TimeControl
@export var hud: RunHud

var _kind: StringName


func enter(boss: Boss, kind: StringName) -> void:
	_kind = kind
	hud.announce_boss("ENEMY_" + kind.to_upper())
	camera_shake.shake(ROAR_SHAKE)
	boss.roared.connect(camera_shake.shake.bind(ROAR_SHAKE))
	boss.ground_shaken.connect(show_impact)
	boss.wall_struck.connect(_show_crash)


## The king falls out of the world, if the way out is known. Whoever gives up sits down, and all the others burst
## where they stand.
func fall(boss: Boss, way_out := Vector2.ZERO) -> void:
	time.freeze(FALL_FREEZE)
	time.slow(FALL_SLOW_SECONDS, FALL_TIME_SCALE)
	camera_shake.shake(FALL_SHAKE)
	if boss.gives_up:
		boss.fall()
		create_tween().tween_callback(over.emit.bind(boss.global_position)).set_delay(GIVING_UP_SECONDS)
		return
	if boss is CrownedKing:
		var end := KingFall.create(boss as CrownedKing, way_out)
		end.burst.connect(_on_burst)
		end.crown_fell.connect(crown_fell.emit)
		end.over.connect(func() -> void: over.emit(end.crown_place()))
		add_child(end)
		return
	var effect := BossFall.create(boss)
	effect.burst.connect(_on_burst)
	effect.over.connect(over.emit.bind(boss.global_position))
	add_child(effect)


func _on_burst() -> void:
	burst.emit(_kind)
	time.freeze(BURST_FREEZE)
	camera_shake.shake(BURST_SHAKE)


## A heavy blow on the ground, a boss or not.
func show_impact(place: Vector3, radius: float) -> void:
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
