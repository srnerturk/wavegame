extends GutTest
## Nobody stays caught on the end of a wall, whichever way it steps around others.

const PATIENCE_TICKS := 600
const ARRIVED := 1.6
const BARRIERS := Room.WALL_LAYER | Room.EDGE_LAYER | Room.BROKEN_LAYER
const SPACING := 1.7
const BOSSES: Array[StringName] = [EnemyCatalog.EMBER_GOLEM, EnemyCatalog.GRAVEDIGGER, EnemyCatalog.DAWNLESS_COMMANDER]

## The two where somebody used to stay caught.
var layouts: Array[StringName] = [&"split_hall", &"flame_corridor"]


func after_each() -> void:
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func test_everybody_turns_only_when_it_is_past_the_corner() -> void:
	for id: StringName in EnemySpawner.SCENES:
		if id in BOSSES:
			continue
		var enemy: Node = autofree(EnemySpawner.SCENES[id].instantiate())
		var navigation: NavigationAgent3D = enemy.get_node("Navigation")
		assert_lt(navigation.path_desired_distance, Room.AGENT_RADIUS, id)


func test_everybody_gets_to_the_player_from_everywhere(layout: StringName = use_parameters(layouts)) -> void:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	await wait_physics_frames(4)
	for hazard in room.hazards:
		hazard.process_mode = Node.PROCESS_MODE_DISABLED
	var map := room.get_world_3d().navigation_map
	var walkers: Dictionary[Enemy, Vector2] = {}
	var preys: Array[Vector2] = [
		Ground.to_plane(room.entrance()), Vector2(-room.size.x * 0.25, room.size.y * 0.15)]
	var random := RandomNumberGenerator.new()
	random.seed = 1
	for goal in preys:
		var prey := Node3D.new()
		add_child_autofree(prey)
		prey.global_position = NavigationServer3D.map_get_closest_point(map, Ground.to_world(goal))
		for x in range(int(room.size.x / SPACING)):
			for y in range(int(room.size.y / SPACING)):
				var place := Vector2(x + random.randf(), y + random.randf()) * SPACING - room.size / 2.0
				var free := Ground.to_plane(NavigationServer3D.map_get_closest_point(map, Ground.to_world(place)))
				if free.distance_to(place) < 0.1:
					walkers[_send(room, place, prey, 1.0 if random.randf() < 0.5 else -1.0)] = place
		for place in _edge(room):
			walkers[_send(room, place, prey, 1.0 if random.randf() < 0.5 else -1.0)] = place
	for tick in PATIENCE_TICKS:
		await get_tree().physics_frame
		for walker: Enemy in walkers.keys():
			if Ground.to_plane(walker.global_position - walker.prey.global_position).length() < ARRIVED:
				walkers.erase(walker)
				walker.queue_free()
	var caught: Array[String] = []
	for walker in walkers:
		caught.append("%s stays at %s" % [walkers[walker], Ground.to_plane(walker.global_position)])
	assert_eq(caught, [] as Array[String], layout)


## Where enemies come out.
func _edge(room: Room) -> Array[Vector2]:
	var half := room.size / 2.0 - Vector2.ONE * EnemySpawner.WALL_DISTANCE
	var places: Array[Vector2] = []
	for i in range(-4, 5):
		for side: float in [-1.0, 1.0]:
			places.append(half * Vector2(i / 4.0, side))
			places.append(half * Vector2(side, i / 4.0))
	return places


## Each one walks alone, without the others in its way.
func _send(room: Room, place: Vector2, prey: Node3D, side: float) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[EnemyCatalog.RUNNER].instantiate()
	enemy.prey = prey
	enemy.relief = room.relief
	enemy.position = Ground.to_world(place)
	enemy._detour_side = side
	add_child_autofree(enemy)
	enemy.collision_layer = 0
	enemy.collision_mask = BARRIERS
	return enemy
