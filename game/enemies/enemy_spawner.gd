class_name EnemySpawner
extends Node3D
## Brings enemies into the room along its walls, away from their prey.

signal spawned(enemy: Enemy, kind: StringName)

const SCENES: Dictionary[StringName, PackedScene] = {
	EnemyCatalog.RUNNER: preload("res://game/enemies/runner.tscn"),
	EnemyCatalog.SWARMLING: preload("res://game/enemies/swarmling.tscn"),
	EnemyCatalog.ARCHER: preload("res://game/enemies/archer.tscn"),
	EnemyCatalog.BOMBER: preload("res://game/enemies/bomber.tscn"),
	EnemyCatalog.SHIELDBEARER: preload("res://game/enemies/shieldbearer.tscn"),
	EnemyCatalog.EMBER_MAGE: preload("res://game/enemies/ember_mage.tscn"),
	EnemyCatalog.EMBER_GOLEM: preload("res://game/enemies/boss/ember_golem.tscn"),
}
const SAFE_DISTANCE := 6.0
const ATTEMPTS := 16
## Enemies appear along the edge of this area, just inside the walls.
const HALF_EXTENTS := Vector2(9.2, 6.2)
const PACK_SPREAD := 0.8
## The boss rises in front of the closed door.
const BOSS_PLACE := Vector2(0.0, -3.0)

@export var prey: Node3D

var _pack_place := Vector2.ZERO
var _pack_members_left := 0


func spawn(kinds: Array[StringName]) -> void:
	for kind in kinds:
		var enemy: Enemy = SCENES[kind].instantiate()
		enemy.prey = prey
		enemy.position = Ground.to_world(_pick_place(EnemyCatalog.find(kind)))
		add_child(enemy)
		spawned.emit(enemy, kind)


func freeze_all() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


## Members of a pack come out side by side.
func _pick_place(kind: EnemyKind) -> Vector2:
	if kind.is_boss:
		return BOSS_PLACE
	if kind.pack_size == 1:
		return _pick_edge_point()
	if _pack_members_left == 0:
		_pack_members_left = kind.pack_size
		_pack_place = _pick_edge_point()
	_pack_members_left -= 1
	var scatter := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * PACK_SPREAD
	return (_pack_place + scatter).clamp(-HALF_EXTENTS, HALF_EXTENTS)


func _pick_edge_point() -> Vector2:
	var prey_position := Ground.to_plane(prey.global_position)
	for attempt in ATTEMPTS:
		var point := _random_edge_point()
		if point.distance_to(prey_position) >= SAFE_DISTANCE:
			return point
	return Vector2(
		-HALF_EXTENTS.x if prey_position.x > 0.0 else HALF_EXTENTS.x,
		-HALF_EXTENTS.y if prey_position.y > 0.0 else HALF_EXTENTS.y
	)


func _random_edge_point() -> Vector2:
	var side := 1.0 if randf() < 0.5 else -1.0
	var along := randf_range(-1.0, 1.0)
	return HALF_EXTENTS * (Vector2(side, along) if randf() < 0.5 else Vector2(along, side))
