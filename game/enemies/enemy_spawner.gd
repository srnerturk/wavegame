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
	EnemyCatalog.FROSTLING: preload("res://game/enemies/frostling.tscn"),
	EnemyCatalog.EMBERLING: preload("res://game/enemies/emberling.tscn"),
	EnemyCatalog.FROZEN_SOLDIER: preload("res://game/enemies/frozen_soldier.tscn"),
	EnemyCatalog.SNOW_WOLF: preload("res://game/enemies/snow_wolf.tscn"),
	EnemyCatalog.RAMPART_ARCHER: preload("res://game/enemies/rampart_archer.tscn"),
	EnemyCatalog.BELL_RINGER: preload("res://game/enemies/bell_ringer.tscn"),
	EnemyCatalog.EMBER_GOLEM: preload("res://game/enemies/boss/ember_golem.tscn"),
	EnemyCatalog.DAWNLESS_COMMANDER: preload("res://game/enemies/boss/dawnless_commander.tscn"),
}
const ATTEMPTS := 16
## Enemies appear this far inside the walls.
const WALL_DISTANCE := 0.8
## Wide enough that nobody in a pack touches another. Bodies on one spot are thrown out of the room.
const PACK_RADIUS := 0.65
## The boss rises in front of the closed door.
const BOSS_PLACE := Vector2(0.0, -3.0)

@export var prey: Node3D
@export var safe_distance := 6.0

## Enemies walk this many times as fast as usual.
var pace := 1.0

var _half_extents := Room.USUAL_SIZE / 2.0 - Vector2.ONE * WALL_DISTANCE
var _relief := Relief.new()
var _pack_place := Vector2.ZERO
var _pack_members_left := 0


func move_into(room: Room) -> void:
	_half_extents = room.size / 2.0 - Vector2.ONE * WALL_DISTANCE
	_relief = room.relief


func spawn(kinds: Array[StringName]) -> void:
	for id in kinds:
		var kind := EnemyCatalog.find(id)
		var enemy: Enemy = SCENES[kind.body].instantiate()
		enemy.prey = prey
		enemy.speed *= pace
		enemy.relief = _relief
		enemy.position = Ground.to_world(_pick_place(kind))
		add_child(enemy)
		if not kind.is_boss:
			enemy.vary()
		if kind.is_elite:
			enemy.make_elite()
		spawned.emit(enemy, id)


func freeze_all() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


## Members of a pack come out side by side.
func _pick_place(kind: EnemyKind) -> Vector2:
	if kind.is_boss:
		return BOSS_PLACE
	if kind.holds_high_ground and not _relief.terraces().is_empty():
		return _pick_far_point(_random_terrace_point)
	if kind.pack_size == 1:
		return _pick_far_point(_random_edge_point)
	if _pack_members_left == 0:
		_pack_members_left = kind.pack_size
		var room_for_all := _half_extents - Vector2.ONE * PACK_RADIUS
		_pack_place = _pick_far_point(_random_edge_point).clamp(-room_for_all, room_for_all)
	_pack_members_left -= 1
	return _pack_place + Vector2.from_angle(TAU * _pack_members_left / kind.pack_size) * PACK_RADIUS


## Settles for the farthest one when no place is far enough.
func _pick_far_point(pick: Callable) -> Vector2:
	var prey_position := Ground.to_plane(prey.global_position)
	var farthest: Vector2 = pick.call()
	for attempt in ATTEMPTS:
		if farthest.distance_to(prey_position) >= safe_distance:
			break
		var point: Vector2 = pick.call()
		if point.distance_to(prey_position) > farthest.distance_to(prey_position):
			farthest = point
	return farthest


func _random_terrace_point() -> Vector2:
	var terraces := _relief.terraces()
	var area := terraces[randi() % terraces.size()].grow(-WALL_DISTANCE)
	return area.position + area.size * Vector2(randf(), randf())


func _random_edge_point() -> Vector2:
	var side := 1.0 if randf() < 0.5 else -1.0
	var along := randf_range(-1.0, 1.0)
	return _half_extents * (Vector2(side, along) if randf() < 0.5 else Vector2(along, side))
