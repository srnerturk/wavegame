class_name InkAttack
extends BossAttack
## Ink falls from above: once on the prey, and around it.

const CAST := &"cast"
const SECONDS := 1.0
const NEAREST := 2.0
const FARTHEST := 4.0

## By stage.
@export var drops: Array[int] = [3, 4, 5]


func _begin() -> void:
	_boss.perform(CAST)
	var center := _boss.prey.global_position
	_boss.threat_released.emit(InkDrop.create(center, _boss.prey))
	var others := drops[_boss.stage - 1] - 1
	var turn := randf() * TAU
	for i in others:
		var way := Vector2.from_angle(turn + TAU * i / others) * randf_range(NEAREST, FARTHEST)
		_boss.threat_released.emit(InkDrop.create(center + Ground.to_world(way), _boss.prey))


func _proceed(_delta: float) -> bool:
	return _seconds >= SECONDS
