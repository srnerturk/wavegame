extends GutTest
## A bookcase beside a lane: it warns, falls across the lane, and is raised again.

const Phase := HazardCycle.Phase
const PLAYER_SCENE := "res://game/player/player.tscn"
const SCENE := "res://game/hazards/falling_shelf.tscn"

var shelf: FallingShelf


func _add_shelf(warning_seconds := 0.5) -> void:
	shelf = load(SCENE).instantiate()
	shelf.closed_seconds = 5.0
	shelf.head_start_seconds = 4.9
	shelf.warning_seconds = warning_seconds
	watch_signals(shelf)
	add_child_autofree(shelf)


func _add_enemy(place: Vector3) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = shelf
	enemy.position = place
	add_child_autofree(enemy)
	enemy.set_physics_process(false)
	return enemy


func _add_player(place: Vector3) -> void:
	var player: Player = load(PLAYER_SCENE).instantiate()
	add_child_autofree(player)
	player.global_position = place
	player.set_physics_process(false)


func _case() -> Node3D:
	return shelf.get_node("Case")


func _until(phase: HazardCycle.Phase) -> void:
	assert_true(await wait_until(func() -> bool: return shelf.phase == phase, 3.0))


func test_the_lane_is_shown_for_a_whole_second() -> void:
	shelf = autofree(load(SCENE).instantiate())
	assert_eq(shelf.warning_seconds, 1.0)
	assert_eq(shelf.open_seconds, 0.15)


func test_it_warns_before_it_strikes() -> void:
	_add_shelf()
	_add_player(Vector3(0.8, 0.0, 0.0))
	var mark: DangerMark = shelf.get_node("Warning")
	assert_false(mark.visible)
	await _until(Phase.WARNING)
	assert_true(mark.visible)
	assert_signal_not_emitted(shelf, "player_struck")
	await _until(Phase.OPEN)
	await wait_physics_frames(3)
	assert_signal_emitted(shelf, "player_struck")


func test_the_mark_covers_the_ground_that_hurts() -> void:
	_add_shelf()
	var mark: DangerMark = shelf.get_node("Warning")
	var zone: CollisionShape3D = shelf.get_node("Zone")
	var hurts: Vector3 = (zone.shape as BoxShape3D).size
	assert_eq(mark.shape, FloorSeal.Shape.LANE)
	assert_eq(mark.size, Vector2(hurts.x, hurts.z))
	assert_almost_eq(Ground.to_plane(mark.position), Ground.to_plane(zone.position), Vector2.ONE * 0.01)


func test_it_strikes_enemies_in_the_lane_and_spares_those_beside_it() -> void:
	_add_shelf()
	var inside := _add_enemy(Vector3(0.8, 0.0, 1.5))
	_add_enemy(Vector3(2.3, 0.0, 0.0))
	_add_enemy(Vector3(-1.2, 0.0, 0.0))
	_add_enemy(Vector3(0.8, 0.0, 3.2))
	await _until(Phase.OPEN)
	await wait_until(func() -> bool: return shelf.phase == Phase.CLOSED, 1.0)
	assert_signal_emit_count(shelf, "enemies_struck", 1)
	assert_signal_emitted_with_parameters(shelf, "enemies_struck", [[inside.get_instance_id()] as Array[int]])


func test_the_case_stands_falls_into_the_lane_and_stands_again() -> void:
	_add_shelf()
	assert_almost_eq(_case().rotation.z, 0.0, 0.01)
	await _until(Phase.OPEN)
	await wait_physics_frames(1)
	assert_almost_eq(_case().rotation.z, FallingShelf.FALLEN, 0.01)
	var corner: Vector3 = _case().transform * Vector3(0.0, 1.6, 0.0)
	assert_almost_eq(corner, Vector3(1.6, 0.0, 0.0), Vector3.ONE * 0.02, "its top lies at the far edge of the lane")
	assert_true(await wait_until(
		func() -> bool: return absf(_case().rotation.z) < 0.01, FallingShelf.LIE_SECONDS + FallingShelf.RISE_SECONDS + 0.5))


## Otherwise it would begin to fall again before it stands.
func test_it_stands_again_before_the_next_warning() -> void:
	shelf = autofree(load(SCENE).instantiate())
	assert_gt(shelf.closed_seconds, FallingShelf.LIE_SECONDS + FallingShelf.RISE_SECONDS)


func test_only_the_standing_case_blocks_the_way() -> void:
	_add_shelf()
	var solid: CollisionShape3D = shelf.get_node("Foot/Shape")
	var size: Vector3 = (solid.shape as BoxShape3D).size
	assert_lte(solid.position.x + size.x / 2.0, 0.001, "the lane begins in front of it")
	var place := solid.global_transform.origin
	await _until(Phase.OPEN)
	await wait_physics_frames(1)
	assert_eq(solid.global_transform.origin, place)


func test_it_calms_down_while_it_falls() -> void:
	_add_shelf()
	_add_player(Vector3(0.8, 0.0, 0.0))
	await _until(Phase.WARNING)
	await wait_seconds(0.3)
	shelf.shut_down()
	assert_false(shelf.get_node("Warning").visible)
	await wait_seconds(FallingShelf.LIE_SECONDS + FallingShelf.RISE_SECONDS + 0.2)
	assert_almost_eq(_case().rotation.z, 0.0, 0.01)
	assert_signal_not_emitted(shelf, "player_struck")
	assert_signal_emit_count(shelf, "calmed", 1)


func test_pages_fly_when_it_lands() -> void:
	_add_shelf()
	await _until(Phase.OPEN)
	await wait_physics_frames(1)
	assert_gt(shelf.find_children("*", "ShatterEffect", true, false).size(), 1)


func test_the_case_is_as_big_as_the_ground_it_takes() -> void:
	_add_shelf()
	var size: Vector3 = (shelf.get_node("Foot/Shape").shape as BoxShape3D).size
	var seen := AABB()
	for mesh: MeshInstance3D in _case().find_children("*", "MeshInstance3D", true, false):
		seen = seen.merge(shelf.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb())
	assert_almost_eq(seen.size, size, Vector3(0.12, 0.2, 0.12))
