extends GutTest
## Whoever looks at the owned powers sees which one has just done something.

const FAR := Vector2(9, 0)

var run: RunSession
var _next_id := 0


func before_each() -> void:
	_next_id = 0
	_begin(FakeWalls.none())


func _begin(walls: WallProbe, fortune: RandomSource = null) -> void:
	run = RunSession.new(
		TestSwords.dawn(), walls, ScriptedRandom.new(), ItemCatalog.all(), ChapterCatalog.first(),
		Difficulty.at(1), fortune)
	watch_signals(run)


func _own(ids: Array[StringName]) -> void:
	for id in ids:
		run.inventory.add(ItemCatalog.find(id))


func _enter(place := Vector2(1, 0), kind := EnemyCatalog.RUNNER) -> ArenaSession.Target:
	_next_id += 1
	run.add_enemy(_next_id, kind)
	return ArenaSession.Target.new(_next_id, place, 0.4, Vector2.RIGHT)


func _strike(damage: int, targets: Array[ArenaSession.Target]) -> void:
	run.strike(Swing.single(ArcBeam.new(3.0, 120.0, damage, false), Vector2.ZERO, Vector2.RIGHT), targets)


func _worked(id: StringName, times := 1) -> void:
	assert_eq(_seen().count(id), times, "%s among %s" % [id, _seen()])


func _seen() -> Array:
	var ids := []
	for i in get_signal_emit_count(run, "power_worked"):
		ids.append(get_signal_parameters(run, "power_worked", i)[0])
	return ids


func test_nothing_works_that_nobody_owns() -> void:
	_strike(100, [_enter(), _enter(Vector2(1.5, 0.4))])
	run.player_was_hit()
	assert_signal_not_emitted(run, "power_worked")


func test_the_seed_works_when_somebody_bursts() -> void:
	_own([ItemCatalog.EMBER_SEED])
	_strike(1, [_enter()])
	assert_signal_not_emitted(run, "power_worked")
	_strike(100, [_enter(), _enter(Vector2(1.2, 0.2))])
	_worked(ItemCatalog.EMBER_SEED)


func test_the_spark_works_when_it_leaps() -> void:
	_own([ItemCatalog.CHAIN_SPARK])
	_strike(1, [_enter()])
	assert_signal_not_emitted(run, "power_worked")
	_strike(1, [_enter(), _enter(Vector2(4.2, 0))])
	_worked(ItemCatalog.CHAIN_SPARK)


func test_ice_works_on_survivors_and_brittle_ice_on_the_slowed() -> void:
	_own([ItemCatalog.ICE_CORE, ItemCatalog.BRITTLE_ICE])
	var bearer := _enter(Vector2(1, 0), EnemyCatalog.SHIELDBEARER)
	_strike(2, [bearer])
	assert_eq(_seen(), [ItemCatalog.ICE_CORE])
	_strike(2, [bearer])
	_worked(ItemCatalog.BRITTLE_ICE)


func test_the_mirror_works_when_a_wall_throws_the_beam_back() -> void:
	_begin(FakeWalls.at(Vector2(2, 0), Vector2.LEFT))
	_own([ItemCatalog.MIRROR_SHARD])
	_strike(1, [_enter()])
	assert_signal_not_emitted(run, "power_worked", "this swing never met the wall")
	run.strike(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), [])
	_worked(ItemCatalog.MIRROR_SHARD)


func test_traps_and_the_trail_work_on_whom_they_reach() -> void:
	_own([ItemCatalog.TRAP_MASTER, ItemCatalog.LIGHT_TRAIL])
	run.hazard_struck([])
	run.trail_struck([])
	assert_signal_not_emitted(run, "power_worked")
	run.hazard_struck([_enter().id])
	_worked(ItemCatalog.TRAP_MASTER)
	run.trail_struck([_enter().id])
	_worked(ItemCatalog.LIGHT_TRAIL)


func test_the_echo_works_after_a_finisher() -> void:
	_own([ItemCatalog.ECHO])
	var swing := Swing.single(ArcBeam.new(3.0, 120.0, 10, false), Vector2.ZERO, Vector2.RIGHT)
	run.echo_of(swing)
	assert_signal_not_emitted(run, "power_worked")
	run.echo_of(Swing.single(ArcBeam.new(3.0, 120.0, 10, true), Vector2.ZERO, Vector2.RIGHT))
	_worked(ItemCatalog.ECHO)


func test_the_black_hole_works_with_the_special() -> void:
	_own([ItemCatalog.BLACK_HOLE])
	run.try_special(Vector2.ZERO, Vector2.RIGHT)
	assert_signal_not_emitted(run, "power_worked", "there was no light for it yet")
	run.light_flows_back()
	run.try_special(Vector2.ZERO, Vector2.RIGHT)
	_worked(ItemCatalog.BLACK_HOLE)


func test_the_seal_works_when_it_blocks() -> void:
	_own([ItemCatalog.WARD_SEAL])
	run.hearts.raise_shield()
	run.player_was_hit()
	run.player_was_hit()
	_worked(ItemCatalog.WARD_SEAL)


func test_the_last_breath_works_with_one_heart_left() -> void:
	_own([ItemCatalog.LAST_BREATH])
	_strike(1, [_enter()])
	assert_signal_not_emitted(run, "power_worked")
	for i in run.hearts.maximum - 1:
		run.player_was_hit()
	_strike(1, [_enter()])
	_worked(ItemCatalog.LAST_BREATH)


func test_what_helps_critical_blows_works_when_one_lands() -> void:
	_begin(FakeWalls.none(), ScriptedRandom.new())
	_own([ItemCatalog.SHARP_LIGHT, ItemCatalog.GLARE])
	var beam := PlacedBeam.new(ArcBeam.new(3.0, 120.0, 1, false), Vector2.ZERO, Vector2.RIGHT)
	run.strike(Swing.new([beam]), [_enter()])
	assert_signal_not_emitted(run, "power_worked")
	run.strike(Swing.new([beam], Swing.Kind.SLASH, true), [_enter()])
	_worked(ItemCatalog.SHARP_LIGHT)
	_worked(ItemCatalog.GLARE)
