extends GutTest
## The whelp that misses gets stuck, the ram cannot stop, and the warden's anchor pulls whoever it catches.

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(kind: StringName, place: Vector2) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = prey
	enemy.position = Ground.to_world(place)
	add_child_autofree(enemy)
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy


func _knight(place: Vector2) -> Player:
	var player: Player = load("res://game/player/player.tscn").instantiate()
	player.position = Ground.to_world(place)
	add_child_autofree(player)
	player.set_active(false)
	prey = player
	return player


## A wall or a gap one metre behind the place, seen from the north.
func _parapet(pieces: String, z: float) -> void:
	var parapet := Parapet.new()
	parapet.pieces = pieces
	parapet.position = Vector3(0.0, 0.0, z)
	parapet.rotation.y = PI
	add_child_autofree(parapet)


func _until(condition: Callable, seconds: float) -> bool:
	return await wait_until(condition, seconds)


func test_a_whelp_sits_like_a_statue_until_somebody_comes_near() -> void:
	prey.position = Vector3(StoneWhelp.WAKES_WITHIN + 3.0, 0.0, 0.0)
	var whelp := _enter(EnemyCatalog.STONE_WHELP, Vector2.ZERO)
	await wait_seconds(0.4)
	assert_almost_eq(whelp.global_position.x, 0.0, 0.01)
	prey.position.x = StoneWhelp.WAKES_WITHIN - 0.5
	assert_true(await _until(func() -> bool: return whelp.global_position.x > 0.3, 1.0))


func test_a_blow_wakes_a_whelp_and_so_does_time() -> void:
	prey.position = Vector3(20.0, 0.0, 0.0)
	var struck := _enter(EnemyCatalog.STONE_WHELP, Vector2(0.0, 3.0))
	var patient := _enter(EnemyCatalog.STONE_WHELP, Vector2(0.0, -3.0))
	struck.knock_back(Vector2.LEFT)
	assert_true(await _until(func() -> bool: return struck.global_position.x > 0.3, 1.0))
	patient._perching_seconds = 0.1
	assert_true(await _until(func() -> bool: return patient.global_position.x > 0.3, 1.0))


func test_a_whelp_that_misses_is_stuck_with_its_head() -> void:
	prey.position = Vector3(2.5, 0.0, 0.0)
	var whelp: StoneWhelp = _enter(EnemyCatalog.STONE_WHELP, Vector2.ZERO)
	watch_signals(whelp)
	assert_true(await _until(func() -> bool: return whelp.is_about_to_strike(9.0), 2.0))
	prey.position = Vector3(0.0, 0.0, 6.0)
	assert_true(await _until(func() -> bool: return whelp.is_stuck, 1.5))
	var place := whelp.global_position
	await wait_seconds(StoneWhelp.STUCK_SECONDS - 0.4)
	assert_true(whelp.is_stuck)
	assert_signal_emit_count(whelp, "head_stuck", 1)
	assert_almost_eq(whelp.global_position, place, Vector3.ONE * 0.05)
	assert_true(await _until(func() -> bool: return not whelp.is_stuck, 1.0))


func test_a_whelp_that_bites_is_not_stuck() -> void:
	prey.position = Vector3(2.5, 0.0, 0.0)
	var whelp: StoneWhelp = _enter(EnemyCatalog.STONE_WHELP, Vector2.ZERO)
	watch_signals(whelp)
	assert_true(await wait_for_signal(whelp.struck_prey, 3.0))
	await wait_seconds(0.4)
	assert_signal_not_emitted(whelp, "head_stuck")
	assert_false(whelp.is_stuck)


func test_the_ram_strikes_whoever_stays_in_its_way_once() -> void:
	prey.position = Vector3(0.0, 0.0, 5.0)
	var ram := _enter(EnemyCatalog.RAM_BEARER, Vector2.ZERO)
	watch_signals(ram)
	assert_true(await wait_for_signal(ram.attack_started, 1.0))
	assert_signal_not_emitted(ram, "struck_prey")
	assert_true(await wait_for_signal(ram.struck_prey, 2.0))
	await wait_seconds(0.4)
	assert_signal_emit_count(ram, "struck_prey", 1)


func test_the_ram_cannot_stop_before_a_gap() -> void:
	_parapet("~~~", 5.0)
	prey.position = Vector3(0.0, 0.0, 4.0)
	var ram: RamBearer = _enter(EnemyCatalog.RAM_BEARER, Vector2.ZERO)
	watch_signals(ram)
	await _until(func() -> bool: return ram.is_running, 2.0)
	prey.position = Vector3(6.0, 0.0, 2.0)
	assert_true(await wait_for_signal(ram.went_over, 2.5))
	assert_true(ram.has_run_over)
	assert_almost_eq(ram.edge, Vector2.DOWN, Vector2.ONE * 0.01)
	assert_signal_not_emitted(ram, "struck_prey")


func test_a_wall_stops_the_ram_and_leaves_it_dazed() -> void:
	_parapet("===", 5.0)
	prey.position = Vector3(0.0, 0.0, 4.0)
	var ram: RamBearer = _enter(EnemyCatalog.RAM_BEARER, Vector2.ZERO)
	watch_signals(ram)
	await _until(func() -> bool: return ram.is_running, 2.0)
	prey.position = Vector3(6.0, 0.0, 2.0)
	assert_true(await wait_for_signal(ram.crashed, 2.5))
	assert_signal_not_emitted(ram, "went_over")
	var place := ram.global_position
	await wait_seconds(RamBearer.DAZED_SECONDS - 0.4)
	assert_almost_eq(ram.global_position, place, Vector3.ONE * 0.05)


func test_a_ram_thrown_in_its_run_does_not_go_on_running() -> void:
	prey.position = Vector3(0.0, 0.0, 7.0)
	var ram: RamBearer = _enter(EnemyCatalog.RAM_BEARER, Vector2.ZERO)
	watch_signals(ram)
	await _until(func() -> bool: return ram.is_running, 2.0)
	assert_signal_emitted(ram, "run_started")
	assert_signal_not_emitted(ram, "run_ended")
	ram.throw_back(Vector2.UP)
	assert_signal_emit_count(ram, "run_ended", 1)
	assert_false(ram.is_running)
	assert_true(ram.is_thrown)


func test_the_anchor_pulls_the_knight_in_and_a_blow_follows() -> void:
	var player := _knight(Vector2(5.0, 0.0))
	var warden: ChainWarden = _enter(EnemyCatalog.CHAIN_WARDEN, Vector2.ZERO)
	watch_signals(warden)
	assert_true(await wait_for_signal(warden.prey_caught, 3.0))
	assert_signal_emitted(warden, "anchor_thrown")
	assert_signal_not_emitted(warden, "fists_raised")
	assert_signal_not_emitted(warden, "struck_prey", "the anchor itself costs nothing")
	assert_true(await _until(func() -> bool: return player.global_position.x < 2.2, 1.5))
	assert_true(await wait_for_signal(warden.struck_prey, 1.5))
	assert_signal_emitted(warden, "fists_raised")


func test_a_balustrade_does_not_hold_the_knight_against_a_pull() -> void:
	_parapet("====", 1.0)
	var player := _knight(Vector2(2.0, 0.0))
	await wait_physics_frames(2)
	for i in 60:
		player.drag_along(Vector2(-0.06, 0.06))
	assert_lt(player.global_position.x, -1.0, "it slides along the stone")
	assert_lt(player.global_position.z, 1.0)


func test_a_dash_slips_out_of_the_chain() -> void:
	var player := _knight(Vector2(6.0, 0.0))
	var warden: ChainWarden = _enter(EnemyCatalog.CHAIN_WARDEN, Vector2.ZERO)
	watch_signals(warden)
	await wait_for_signal(warden.prey_caught, 3.0)
	player._dash.try_start()
	assert_true(await _until(func() -> bool: return warden.is_disarmed, 0.5))
	assert_signal_not_emitted(warden, "struck_prey")


func test_a_column_stops_the_anchor() -> void:
	_knight(Vector2(5.0, 0.0))
	var warden: ChainWarden = _enter(EnemyCatalog.CHAIN_WARDEN, Vector2.ZERO)
	watch_signals(warden)
	await wait_for_signal(warden.attack_started, 2.0)
	var column: Node3D = load("res://game/rooms/broken_column.tscn").instantiate()
	column.position = Vector3(2.5, 0.0, 0.0)
	add_child_autofree(column)
	assert_true(await _until(func() -> bool: return warden.is_disarmed, 2.0))
	assert_signal_not_emitted(warden, "prey_caught")


func test_the_warden_stands_firm_until_the_anchor_is_out_of_his_hands() -> void:
	prey.position = Vector3(5.0, 0.0, 0.0)
	var warden: ChainWarden = _enter(EnemyCatalog.CHAIN_WARDEN, Vector2.ZERO)
	warden.throw_back(Vector2.LEFT)
	assert_false(warden.is_thrown)
	await wait_for_signal(warden.attack_started, 2.0)
	prey.position = Vector3(5.0, 0.0, 4.0)
	assert_true(await _until(func() -> bool: return warden.is_disarmed, 3.0))
	warden.throw_back(Vector2.LEFT)
	assert_true(warden.is_thrown)


func test_the_chain_leaves_with_the_warden() -> void:
	prey.position = Vector3(5.0, 0.0, 0.0)
	var warden: ChainWarden = _enter(EnemyCatalog.CHAIN_WARDEN, Vector2.ZERO)
	await _until(func() -> bool: return warden.is_disarmed, 3.0)
	assert_eq(get_tree().root.find_children("*", "AnchorChain", true, false).size(), 1)
	var body := warden.give_up_body()
	warden.queue_free()
	await wait_process_frames(2)
	assert_eq(get_tree().root.find_children("*", "AnchorChain", true, false).size(), 0)
	body.free()
