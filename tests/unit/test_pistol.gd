extends GutTest
## The antique pistol: six shots, the last one the hardest, and then it has to be loaded.

const SHOT_SECONDS := 1.0 / 3.2
const RELOAD_SECONDS := 1.0
const NOBODY: Array[ArenaSession.Target] = []

var run: RunSession


func before_each() -> void:
	_begin(FakeWalls.none())


func _begin(walls: WallProbe, steps: Dictionary[StringName, int] = {}) -> void:
	run = RunSession.new(
		TestSwords.pistol(), walls, ScriptedRandom.new(), ItemCatalog.all(), ChapterCatalog.first(),
		Difficulty.at(1), null, BoonCatalog.all(), Strengths.new(steps))


func _shoot() -> Swing:
	var swing := run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT)
	run.tick(SHOT_SECONDS)
	return swing


func _empty_it() -> void:
	for i in 6:
		_shoot()


func _own(id: StringName) -> void:
	run.inventory.add(ItemCatalog.find(id))


## One after the other on the line of fire, a metre apart.
func _row(count: int, first := 2.0) -> Array[ArenaSession.Target]:
	var targets: Array[ArenaSession.Target] = []
	for i in count:
		run.add_enemy(i, EnemyCatalog.EMBER_MAGE)
		targets.append(ArenaSession.Target.new(i, Vector2(first + i, 0.0), 0.4, Vector2.LEFT))
	return targets


func _struck_by(swing: Swing, targets: Array[ArenaSession.Target]) -> Array:
	return run.strike(run.fight.let_fly(swing, targets), targets).hits.map(
		func(hit: StrikeReport.Hit) -> int: return hit.enemy_id)


func test_only_the_sixth_shot_is_the_finisher() -> void:
	var damage: Array[int] = []
	for i in 6:
		var swing := _shoot()
		damage.append(swing.main.beam.damage)
		assert_eq(swing.is_finisher, i == 5, "shot %d" % (i + 1))
		assert_eq(run.shots_left, 5 - i)
	assert_eq(damage, [14, 14, 14, 14, 14, 21] as Array[int])


func test_a_pause_does_not_change_what_is_in_the_drum() -> void:
	for i in 5:
		_shoot()
	run.tick(10.0)
	assert_eq(run.shots_left, 1)
	assert_true(_shoot().is_finisher)


func test_an_empty_drum_takes_its_time() -> void:
	watch_signals(run)
	_empty_it()
	assert_true(run.is_reloading)
	assert_signal_emitted_with_parameters(run, "reload_started", [RELOAD_SECONDS])
	run.tick(RELOAD_SECONDS - 0.1)
	assert_null(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT))
	assert_signal_not_emitted(run, "reloaded")
	run.tick(0.1)
	assert_false(run.is_reloading)
	assert_eq(run.shots_left, 6)
	assert_signal_emit_count(run, "reload_started", 1)
	assert_signal_emit_count(run, "reloaded", 1)
	assert_not_null(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT))


func test_a_sword_never_has_to_be_loaded() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	assert_eq(run.shots, 0)
	assert_false(run.is_reloading)


func test_a_dash_costs_a_shot_and_does_not_hurry_the_loading() -> void:
	run.dash_began()
	var swing := _shoot()
	assert_eq(swing.kind, Swing.Kind.DASH)
	assert_eq(run.shots_left, 5)
	run.dash_began()
	_empty_it()
	run.dash_began()
	assert_null(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT))
	run.tick(RELOAD_SECONDS)
	assert_eq(run.shots_left, 6)


func test_a_bullet_ends_at_the_fifth_it_strikes() -> void:
	var targets := _row(6, 1.0)
	var swing := run.fight.let_fly(_shoot(), targets)
	assert_almost_eq(swing.main.beam.reach, 4.6, 0.02)
	assert_eq(_struck_by(swing, targets), [0, 1, 2, 3, 4])


func test_a_bullet_ends_at_a_wall() -> void:
	_begin(FakeWalls.at(Vector2(3.5, 0.0), Vector2.LEFT))
	assert_eq(_struck_by(_shoot(), _row(3)), [0, 1])


func test_a_blade_passes_through_everybody() -> void:
	run = RunSession.new(TestSwords.spear(), FakeWalls.none(), ScriptedRandom.new())
	assert_eq(_struck_by(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), _row(5)).size(), 5)


func test_a_mirrored_bullet_comes_back_only_when_it_has_reached_the_wall() -> void:
	_begin(FakeWalls.at(Vector2(5.5, 0.0), Vector2.LEFT))
	_own(ItemCatalog.MIRROR_SHARD)
	assert_eq(run.fight.let_fly(_shoot(), NOBODY).beams.size(), 2)
	assert_eq(run.fight.let_fly(_shoot(), _row(5, 1.0)).beams.size(), 1)


func test_every_split_off_bullet_ends_by_itself() -> void:
	_own(ItemCatalog.FORKED_LIGHT)
	var swing := run.fight.let_fly(_shoot(), _row(5, 1.0))
	assert_almost_eq(swing.beams[0].beam.reach, 4.6, 0.02)
	assert_eq(swing.beams[1].beam.reach, 6.0)
	assert_eq(swing.beams.size(), 3)


func test_the_rest_of_the_drum_is_scattered_at_once() -> void:
	for i in 2:
		_shoot()
	var swing := run.try_second_move(Vector2.ZERO, Vector2.RIGHT).swing
	assert_eq(swing.beams.size(), 4)
	assert_eq(swing.kind, Swing.Kind.SCATTERED)
	assert_almost_eq(rad_to_deg(swing.beams[0].direction.angle()), -27.0, 0.01)
	assert_almost_eq(rad_to_deg(swing.beams[3].direction.angle()), 27.0, 0.01)
	assert_eq(run.shots_left, 0)
	assert_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT), "nothing is left")
	run.tick(SHOT_SECONDS)
	assert_true(run.is_reloading)


func test_scattering_makes_room_around_the_knight() -> void:
	var targets := _row(1)
	var swing := run.try_second_move(Vector2.ZERO, Vector2.RIGHT).swing
	assert_true(run.strike(run.fight.let_fly(swing, targets), targets).throws_back)


func test_a_boon_on_the_throw_sits_on_scattered_shots() -> void:
	run.boons.add(BoonCatalog.find(&"throw_fire"))
	assert_eq(run.boons.behind(run.try_second_move(Vector2.ZERO, Vector2.RIGHT).swing).id, &"throw_fire")


func test_the_very_last_bullet_flies_straight() -> void:
	for i in 5:
		_shoot()
	var swing := run.try_second_move(Vector2.ZERO, Vector2.RIGHT).swing
	assert_eq(swing.beams.size(), 1)
	assert_eq(swing.main.direction, Vector2.RIGHT)


func test_the_seal_of_the_second_move_tells_how_far_it_is_loaded() -> void:
	assert_eq(run.second_move_ratio, 1.0)
	for i in 5:
		_shoot()
		assert_eq(run.second_move_ratio, 1.0)
	_shoot()
	run.tick(RELOAD_SECONDS / 2.0)
	assert_almost_eq(run.second_move_ratio, 0.5, 0.01)


func test_the_quill_and_the_wind_candle_load_faster() -> void:
	_begin(FakeWalls.none(), {StrengthCatalog.WIND: 3})
	_own(ItemCatalog.SCRIBE_QUILL)
	watch_signals(run)
	_empty_it()
	var seconds: float = get_signal_parameters(run, "reload_started")[0]
	assert_almost_eq(seconds, RELOAD_SECONDS * 0.65 * 0.79, 0.001)
	run.tick(seconds)
	assert_eq(run.shots_left, 6)


func test_the_twin_shadow_loads_every_third_time_at_once() -> void:
	_own(ItemCatalog.TWIN_SHADOW)
	for i in 2:
		run.try_second_move(Vector2.ZERO, Vector2.RIGHT)
		assert_eq(run.shots_left, 0)
		run.tick(SHOT_SECONDS + RELOAD_SECONDS)
	run.try_second_move(Vector2.ZERO, Vector2.RIGHT)
	assert_eq(run.shots_left, 6)


func test_an_echo_repeats_the_sixth_shot() -> void:
	_own(ItemCatalog.ECHO)
	for i in 5:
		assert_null(run.echo_of(_shoot()))
	assert_not_null(run.echo_of(_shoot()))


func test_a_scribe_copies_a_bullet_as_it_was_shot() -> void:
	run.add_enemy(9, EnemyCatalog.SCRIBE)
	_shoot()
	var copy := run.fight.blows_written_by(9)[0] as LineBeam
	assert_eq(copy.reach, 6.0)
	assert_eq(copy.width, 1.1)


func test_bullets_wear_down_the_shield_of_light() -> void:
	run.add_enemy(1, EnemyCatalog.CROWNED_KING)
	var king := run.fight.boss
	run.tick(BossStages.CHANGE_SECONDS)
	king.light_shield = LightShield.new()
	var target: Array[ArenaSession.Target] = [ArenaSession.Target.new(1, Vector2(4.0, 0.0), 0.8)]
	run.strike(run.fight.let_fly(_shoot(), target), target)
	assert_almost_eq(king.light_shield.share, 11.0 / 12.0, 0.001)


func test_every_room_begins_with_a_full_drum() -> void:
	var id := 100
	while run.state == RunSession.State.FIGHTING:
		for kind in run.tick(0.15):
			id += 1
			run.add_enemy(id, kind)
			for i in 2:
				run.fell(id)
	_shoot()
	assert_eq(run.shots_left, 5)
	run.enter_door()
	assert_eq(run.shots_left, 6)


func test_a_perfect_dodge_loads_it_at_once() -> void:
	_empty_it()
	run.tick(0.1)
	assert_true(run.is_reloading)
	watch_signals(run)
	run.dodge_perfectly()
	assert_false(run.is_reloading)
	assert_eq(run.shots_left, 6)
	assert_signal_emit_count(run, "reloaded", 1)
	run.tick(RELOAD_SECONDS)
	assert_signal_emit_count(run, "reloaded", 1, "it is told once")


func test_a_perfect_dodge_fills_up_a_drum_in_use_without_a_word() -> void:
	_shoot()
	watch_signals(run)
	run.dodge_perfectly()
	assert_eq(run.shots_left, 6)
	assert_signal_not_emitted(run, "reloaded")


## Scattering always takes the sixth shot along, which breaks a shield by itself.
func test_scattering_breaks_a_shield_like_the_sixth_shot() -> void:
	run.add_enemy(1, EnemyCatalog.SHIELDBEARER)
	var targets: Array[ArenaSession.Target] = [ArenaSession.Target.new(1, Vector2(3.0, 0.0), 0.4, Vector2.LEFT)]
	var swing := run.try_second_move(Vector2.ZERO, Vector2.RIGHT).swing
	assert_true(run.strike(run.fight.let_fly(swing, targets), targets).hits[0].broke_shield)
