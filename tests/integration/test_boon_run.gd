extends GutTest
## Boons inside the scene: the candle maker gives them, and the fight shows what they do.

var store: FakeProgressStore
var run: Run


func before_each() -> void:
	store = FakeProgressStore.new()
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	run.fortune = ScriptedRandom.new([99])
	add_child_autofree(run)


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _clear_room() -> void:
	run._session._survive_room()
	run._open_doors_if_cleared()


func _maker() -> CandleMaker:
	return run.find_children("*", "CandleMaker", true, false)[0]


func _is_choosing() -> bool:
	return run._boon_screen.visible


func _own(ids: Array[StringName]) -> void:
	for id in ids:
		run._session.boons.add(BoonCatalog.find(id))


## A scribe stands this far from the knight.
func _enter(offset: Vector2, kind := EnemyCatalog.SCRIBE) -> Enemy:
	run._spawner.spawn([kind])
	var enemy: Enemy = run._enemies.values().back()
	enemy.global_position = run._player.global_position + Ground.to_world(offset)
	enemy.set_physics_process(false)
	return enemy


func _effects(type: Variant) -> int:
	return run.get_children().filter(func(child: Node) -> bool: return is_instance_of(child, type)).size()


func test_only_open_boons_are_given() -> void:
	assert_eq(run._session._open_boons.size(), 6)


func test_the_choice_opens_when_the_candle_maker_has_told_his_story() -> void:
	_clear_room()
	assert_false(_is_choosing())
	_maker().told.emit()
	assert_true(_is_choosing())
	assert_false(run._player.is_physics_processing(), "the knight stands still meanwhile")
	run._boon_screen.chosen.emit(0)
	assert_eq(run._session.boons.boons.size(), 1)
	assert_true(run._player.is_physics_processing())
	assert_eq(run._session.state, RunSession.State.DOOR_OPEN, "the room is not left yet")
	_maker().told.emit()
	assert_eq(run._session.boons.boons.size(), 1)


func test_whoever_walks_past_him_chooses_at_the_door() -> void:
	_clear_room()
	run._on_room_left(false)
	assert_true(_is_choosing())
	assert_eq(run._session.room_number, 1)
	run._boon_screen.hide()
	run._boon_screen.chosen.emit(1)
	assert_eq(run._session.boons.boons.size(), 1)
	assert_true(await wait_until(func() -> bool: return run._session.room_number == 2, 3.0))


func test_he_falls_silent_while_the_gifts_are_chosen() -> void:
	_clear_room()
	_maker()._begin()
	watch_signals(_maker())
	run._offer_boon(func() -> void: pass)
	assert_null(_maker()._conversation)
	assert_signal_not_emitted(_maker(), "told")


func test_a_talk_that_ends_at_the_door_opens_no_second_choice() -> void:
	_clear_room()
	run._on_room_left(false)
	_maker().told.emit()
	run._boon_screen.hide()
	run._boon_screen.chosen.emit(0)
	assert_false(run._player.is_physics_processing(), "he is on his way out")
	assert_true(await wait_until(func() -> bool: return run._session.room_number == 2, 3.0))


func test_the_path_of_a_dash_strikes_with_a_boon_and_without_the_trail() -> void:
	_own([&"dash_fire"])
	var enemy := _enter(Vector2(0.5, 0.0))
	var here := Ground.to_plane(run._player.global_position)
	run._on_player_dashed(here, here + Vector2(0.5, 0.0))
	assert_eq(run._session.fight._enemies[enemy.get_instance_id()].health, 40 - Boon.PATH_DAMAGE)
	assert_not_null(run._session.fight._enemies[enemy.get_instance_id()].burn)
	run._on_player_dashed(here, here + Vector2(0.5, 0.0))
	assert_eq(run._session.fight._enemies[enemy.get_instance_id()].health, 40 - Boon.PATH_DAMAGE, "once a dash")


func test_sparks_are_seen() -> void:
	_own([&"special_spark"])
	_enter(Vector2(1.5, 0.0))
	_enter(Vector2(3.0, 0.0))
	var swing := Swing.special(
		BurstBeam.new(7.0, 1), Ground.to_plane(run._player.global_position), Vector2.RIGHT)
	run._show_strike(run._session.strike(swing, run._targets()), 0)
	assert_gt(_effects(SparkLeap), 0)


func test_the_bodies_show_that_they_are_slowed() -> void:
	_own([BoonCatalog.STILL_SNOW])
	var enemy := _enter(Vector2(2.0, 0.0))
	run._reward_dodge()
	assert_gt(enemy._slow_seconds, 0.0)


func test_a_dash_given_back_is_ready_at_once() -> void:
	run._player._dash.try_start()
	run._player._dash.tick(0.3)
	assert_lt(run._player.dash_ratio, 1.0)
	run._session.dash_returned.emit()
	assert_eq(run._player.dash_ratio, 1.0)


func test_a_survivor_shows_the_element_it_took() -> void:
	_own([&"finisher_fire"])
	_enter(Vector2(1.5, 0.0))
	var here := Ground.to_plane(run._player.global_position)
	var beam := ArcBeam.new(3.0, 120.0, 1, true)
	run._release(Swing.single(beam, here, Vector2.RIGHT), 0)
	assert_eq(_effects(ElementTouch), 1)
	assert_eq(_effects(ElementSwing), 1, "every beam of the blow burns")


func test_an_ordinary_blow_shows_no_element() -> void:
	_own([&"finisher_fire"])
	_enter(Vector2(1.5, 0.0))
	var here := Ground.to_plane(run._player.global_position)
	run._release(Swing.single(ArcBeam.new(3.0, 120.0, 1, false), here, Vector2.RIGHT), 0)
	assert_eq(_effects(BoonEffect), 0)


func test_thrown_light_carries_its_element_along() -> void:
	_own([&"throw_ice"])
	run._on_throw_requested()
	assert_eq(run._crescents[0].find_children("*", "ElementFlight", true, false).size(), 1)


func test_the_path_of_a_dash_shows_its_element() -> void:
	_own([&"dash_ice"])
	var here := Ground.to_plane(run._player.global_position)
	run._on_player_dashed(here, here + Vector2(0.5, 0.0))
	assert_eq(_effects(ElementPath), 1)
	assert_eq(_effects(TrailEffect), 0, "there is no light trail")


func test_rare_boons_are_seen_at_work() -> void:
	_own([BoonCatalog.STILL_SNOW, BoonCatalog.EMBER_HEART])
	_enter(Vector2(2.0, 0.0))
	run._reward_dodge()
	assert_eq(_effects(StillSnowEffect), 1)
	run._session.dash_returned.emit()
	assert_eq(_effects(ShadowStepEffect), 1)
	run._session.power_worked.emit(BoonCatalog.CROWN_LIGHT)
	assert_eq(_effects(LightCrown), 1)
	var report := StrikeReport.new()
	report.blasts.append(StrikeReport.Blast.of_ember_heart(Vector2.ZERO))
	run._show_strike(report, 0)
	assert_eq(_effects(EmberHeartEffect), 1)
	assert_eq(_effects(BlastEffect), 0)


func test_the_gift_runs_from_the_candle_into_the_blade() -> void:
	_clear_room()
	_maker().told.emit()
	run._boon_screen.hide()
	run._boon_screen.chosen.emit(0)
	assert_eq(_effects(BlessingEffect), 1)


func test_the_knight_rises_with_a_sound_of_his_own() -> void:
	watch_signals(run._sounds._board)
	run._session.player_returned.emit()
	assert_signal_emitted_with_parameters(run._sounds._board, "played", [RunSounds.RETURN])


func test_the_knight_rises_in_golden_light() -> void:
	run._session.player_returned.emit()
	assert_eq(_effects(BlessingEffect), 1)
	assert_eq(_effects(BlastEffect), 1)
	assert_almost_eq(Engine.time_scale, 0.0, 0.1, "time stops for a moment")


func test_the_knight_wears_the_chosen_look() -> void:
	run.queue_free()
	store.progress = Progress.new(0, {}, [], {}, &"look_ink")
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	add_child_autofree(run)
	var skin := KnightLook.skin_of(run._player)
	assert_eq((skin.get_active_material(0) as ShaderMaterial).shader, KnightLook.SHADER)


func test_the_pause_shows_the_boons_of_this_run() -> void:
	_own([&"dash_fire", &"throw_ice"])
	run._pause()
	get_tree().paused = false
	assert_eq(run._pause_screen._gifts.get_child_count(), 3, "a title and two boons")


func test_a_look_chosen_beside_the_swords_is_worn_and_kept() -> void:
	store.progress.beat_level(ChapterCatalog.first(), 5)
	run._sword_screen.look_chosen.emit(&"look_ember")
	assert_eq(store.progress.look, &"look_ember")
	assert_gt(store.saves, 0)
	var skin := KnightLook.skin_of(run._player)
	assert_eq((skin.get_active_material(0) as ShaderMaterial).shader, KnightLook.SHADER)
