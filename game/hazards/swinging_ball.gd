class_name SwingingBall
extends Hazard
## An iron ball on a long chain, always on the same way along its X. It hurts and throws whoever it meets.

## It is about to come past.
signal swooped

const SECONDS_PER_SWING := 3.4
const HEARD_AHEAD_SECONDS := 0.45
const SECONDS_BETWEEN_STRIKES := 0.8
## Where it hangs from, high above the picture.
const CHAIN_LENGTH := 11.0
## Almost standing at the ends of its way, it only pushes a little.
const LEAST_THROWING_SPEED := 1.5
const REST_SECONDS := 1.2

@export var reach := 5.0
@export var head_start_seconds := 0.0

var _seconds := 0.0
var _swing_share := 1.0
var _speed := 0.0
var _cooldown := StrikeCooldown.new(SECONDS_BETWEEN_STRIKES)

@onready var _ball: Node3D = $Ball
@onready var _shape: CollisionShape3D = $Shape


func _ready() -> void:
	_seconds = head_start_seconds
	_ball.add_child(ContactShadow.create((_shape.shape as SphereShape3D).radius))
	_hang_at(0.0)


func _physics_process(delta: float) -> void:
	var passes_before := _count_passes()
	_seconds += delta
	var before := _shape.position.x
	_hang_at(sin(_seconds / SECONDS_PER_SWING * TAU) * reach * _swing_share)
	_speed = (_shape.position.x - before) / delta
	if _is_shut_down:
		return
	if _count_passes() > passes_before:
		swooped.emit()
	_cooldown.tick(delta)
	_strike_overlapping(_strikes)


## Those that have been told of. It passes its lowest point twice in a swing.
func _count_passes() -> int:
	return floori((_seconds + HEARD_AHEAD_SECONDS) / (SECONDS_PER_SWING / 2.0))


func _strikes(id: int) -> bool:
	if not _cooldown.try_strike(id):
		return false
	if absf(_speed) >= LEAST_THROWING_SPEED:
		var way := Ground.to_plane(global_basis.x).normalized() * signf(_speed)
		(instance_from_id(id) as Enemy).throw_back(way)
	return true


func _hang_at(x: float) -> void:
	var angle := asin(x / CHAIN_LENGTH)
	var height := CHAIN_LENGTH * (1.0 - cos(angle))
	_shape.position.x = x
	_ball.position = Vector3(x, height, 0.0)
	_ball.rotation.z = angle


func _show_harmless() -> void:
	create_tween().tween_property(self, "_swing_share", 0.0, REST_SECONDS)
