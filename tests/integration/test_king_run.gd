extends GutTest
## A run up to the king: his three stages, wired into the rules, the room and the end of the game.

var run: Run
var king: CrownedKing


func before_each() -> void:
	Run._sword = Run.SWORDS[0]
	Run._chapter = ChapterCatalog.BROKEN_PALACE
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	run._player.is_protected = true
	BossTrial.begin(run)
	run._session.inventory._items.clear()
	await wait_until(func() -> bool: return run._boss != null, 6.0)
	king = run._boss as CrownedKing


func after_each() -> void:
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _boss() -> ArenaSession.Combatant:
	return run._session.fight.boss


func _weaken_to(share: float) -> void:
	_boss().stages.tick(BossStages.CHANGE_SECONDS)
	var damage := _boss().health - roundi(_boss().most_health * share)
	run._show_hits(
		run._session._settle(run._session.fight.damage_enemies([king.get_instance_id()], damage)), 0)


func test_he_waits_on_the_throne_terrace() -> void:
	assert_not_null(king)
	assert_eq(run._session.layout, &"throne_terrace")
	assert_false(run._room.broken_edges.is_empty())


func test_hanging_over_the_edge_he_feels_more() -> void:
	king.left_open.emit(3.0)
	assert_almost_eq(_boss().open_seconds, 3.0, 0.1)


func test_the_body_learns_of_its_shield_and_loses_it() -> void:
	_weaken_to(0.6)
	assert_false(king.is_riding)
	assert_eq(king.light_shield, _boss().light_shield)
	_boss().light_shield.shatter()
	_weaken_to(0.25)
	assert_eq(king.stage, 3)
	assert_null(king.light_shield)


func test_a_guard_struck_towards_him_breaks_his_shield() -> void:
	_weaken_to(0.6)
	_boss().stages.tick(BossStages.CHANGE_SECONDS)
	king.set_physics_process(false)
	king.global_position = Vector3(3.0, 0.0, 0.0)
	run._player.global_position = Vector3(-1.5, 0.0, 0.0)
	run._spawner.spawn_at(EnemyCatalog.HOLLOW_ARMOUR, Vector3.ZERO)
	run._release(Swing.single(BurstBeam.new(0.6, 100), Vector2.ZERO, Vector2.RIGHT), 0)
	assert_false(_boss().light_shield.is_up)


func test_his_slams_break_the_terrace_piece_by_piece() -> void:
	var ledges := run._room.loose_ledges().size()
	assert_gt(ledges, 1)
	king.terrace_struck.emit()
	assert_eq(run._room.loose_ledges().size(), ledges - 1)
	king.terrace_struck.emit()
	assert_eq(run._room.loose_ledges().size(), ledges - 1, "one after the other")
	await wait_seconds(LooseLedge.WARNING_SECONDS + 0.3)
	king.terrace_struck.emit()
	assert_eq(run._room.loose_ledges().size(), ledges - 2)


func test_the_light_he_pulls_out_comes_home() -> void:
	king.light_flowed_back.emit()
	assert_true(run._session.is_special_ready)
	assert_true(run._player.is_overflowing)


func test_the_last_blow_throws_him_out_and_ends_the_run() -> void:
	_weaken_to(0.0)
	assert_true(run._session.did_win)
	assert_eq(run.find_children("*", "KingFall", true, false).size(), 1)
	assert_true(await wait_until(func() -> bool:
		return not run.find_children("*", "FallEffect", true, false).is_empty(), 4.0))
