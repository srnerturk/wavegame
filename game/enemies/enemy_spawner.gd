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
	EnemyCatalog.MIRAGE: preload("res://game/enemies/mirage.tscn"),
	EnemyCatalog.PAGE_CREATURE: preload("res://game/enemies/page_creature.tscn"),
	EnemyCatalog.SCRIBE: preload("res://game/enemies/scribe.tscn"),
	EnemyCatalog.BLIND_LIBRARIAN: preload("res://game/enemies/blind_librarian.tscn"),
	EnemyCatalog.MIMIC: preload("res://game/enemies/mimic.tscn"),
	EnemyCatalog.SNUFFER: preload("res://game/enemies/snuffer.tscn"),
	EnemyCatalog.HOLLOW_ARMOUR: preload("res://game/enemies/hollow_armour.tscn"),
	EnemyCatalog.STONE_WHELP: preload("res://game/enemies/stone_whelp.tscn"),
	EnemyCatalog.RAM_BEARER: preload("res://game/enemies/ram_bearer.tscn"),
	EnemyCatalog.CHAIN_WARDEN: preload("res://game/enemies/chain_warden.tscn"),
	EnemyCatalog.SAGE_IMAGE: preload("res://game/enemies/boss/sage_image.tscn"),
	EnemyCatalog.SHADOW_SAGE: preload("res://game/enemies/boss/shadow_sage.tscn"),
	EnemyCatalog.GRAVEDIGGER: preload("res://game/enemies/boss/gravedigger.tscn"),
	EnemyCatalog.EMBER_GOLEM: preload("res://game/enemies/boss/ember_golem.tscn"),
	EnemyCatalog.DAWNLESS_COMMANDER: preload("res://game/enemies/boss/dawnless_commander.tscn"),
	EnemyCatalog.CROWNED_KING: preload("res://game/enemies/boss/crowned_king.tscn"),
}
const ATTEMPTS := 16
## Enemies appear this far inside the walls.
const WALL_DISTANCE := 0.8
## Wide enough that nobody in a pack touches another. Bodies on one spot are thrown out of the room.
const PACK_RADIUS := 0.65
## Whoever would appear nearer to another one than this stands beside it.
const NEAREST := 0.3
## Nobody gets so far beyond the walls alive. Whoever is there was thrown out by the physics.
const LOST_BEYOND := 5.0
## After so many rounds the first one has long walked away from its entry.
const ENTRY_ROUNDS := 5
## In a lesson nobody of the crowd comes out nearer to the knight.
const ENTRY_CLEARANCE := 3.0
## The boss rises in front of the closed door.
const BOSS_PLACE := Vector2(0.0, -3.0)

@export var prey: Node3D
@export var safe_distance := 6.0

## Enemies walk this many times as fast as usual.
var pace := 1.0

## The places where lessons let enemies out, one after another. Empty everywhere else.
var entries: Array[Vector3] = []:
	set(value):
		entries = value
		_came_out = 0

var _came_out := 0
var _half_extents := Room.USUAL_SIZE / 2.0 - Vector2.ONE * WALL_DISTANCE
var _relief := Relief.new()
## Where a chest would stand.
var _lurking_place := Vector2.ZERO
var _pack_place := Vector2.ZERO
var _pack_members_left := 0


func _physics_process(_delta: float) -> void:
	var world := _half_extents + Vector2.ONE * LOST_BEYOND
	for child in get_children():
		# What is left of the dead lies here too, and stays where it fell.
		var enemy := child as Enemy
		if enemy == null:
			continue
		var place := Ground.to_plane(enemy.global_position)
		if absf(place.x) > world.x or absf(place.y) > world.y:
			enemy.global_position = _relief.on_ground(place.clamp(-_half_extents, _half_extents))


func move_into(room: Room) -> void:
	_half_extents = room.size / 2.0 - Vector2.ONE * WALL_DISTANCE
	_relief = room.relief
	_lurking_place = Ground.to_plane(room.chest_place())
	entries = []


func spawn(kinds: Array[StringName]) -> void:
	for id in kinds:
		spawn_at(id, Ground.to_world(_beside_others(_pick_place(EnemyCatalog.find(id)))))


func spawn_at(id: StringName, place: Vector3) -> void:
	var kind := EnemyCatalog.find(id)
	var enemy: Enemy = SCENES[kind.body].instantiate()
	enemy.prey = prey
	enemy.speed *= pace
	enemy.relief = _relief
	enemy.position = place
	add_child(enemy)
	# Nobody could hide among images, or among chests, of another size.
	if not (kind.is_boss or kind.is_image or kind.images > 0 or kind.lurks):
		enemy.vary()
	if kind.is_elite:
		enemy.make_elite()
	if kind.is_image:
		enemy.become_image()
	spawned.emit(enemy, id)


func freeze_all() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


## Members of a pack come out side by side.
func _pick_place(kind: EnemyKind) -> Vector2:
	if kind.is_boss:
		return BOSS_PLACE
	if not entries.is_empty():
		return _pick_next_entry(kind)
	if kind.lurks:
		return _lurking_place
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


## Steps towards the middle of the room, away from the walls, until nobody stands there.
func _beside_others(place: Vector2) -> Vector2:
	var step := place.direction_to(Vector2.ZERO) * NEAREST
	while step != Vector2.ZERO and _is_taken(place):
		place += step
	return place


func _is_taken(place: Vector2) -> bool:
	return get_children().any(func(child: Node) -> bool:
		return child is Enemy and Ground.to_plane((child as Enemy).position).distance_to(place) < NEAREST * 0.99)


## The crowd skips the entries close to the knight. The others have places of their own.
func _pick_next_entry(kind: EnemyKind) -> Vector2:
	var prey_position := Ground.to_plane(prey.global_position)
	var farthest := _take_entry()
	if not kind.is_horde:
		return farthest
	for attempt in entries.size() - 1:
		if farthest.distance_to(prey_position) >= ENTRY_CLEARANCE:
			break
		var place := _take_entry()
		if place.distance_to(prey_position) > farthest.distance_to(prey_position):
			farthest = place
	return farthest


## Whoever comes out where another one has just been stands beside it.
func _take_entry() -> Vector2:
	var place := Ground.to_plane(entries[_came_out % entries.size()])
	var round_number := _came_out / entries.size()
	_came_out += 1
	if round_number == 0:
		return place
	return place + Vector2.from_angle(TAU * round_number / ENTRY_ROUNDS) * PACK_RADIUS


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
