extends GutTest
## A mirage splits into three. Only one of them is real, and it matters which one is struck.

const RADIUS := 0.4

var fight: ArenaSession
var inventory: Inventory


func before_each() -> void:
	inventory = Inventory.new()
	fight = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())


func _enter(id: int, kind: StringName, place := Vector2(1.0, 0.0)) -> ArenaSession.Target:
	fight.add_enemy(id, EnemyCatalog.find(kind))
	return ArenaSession.Target.new(id, place, RADIUS)


func _strike(targets: Array[ArenaSession.Target], damage := 1) -> StrikeReport:
	return fight.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, damage, false), Vector2.ZERO, Vector2.RIGHT), targets)


func _run_with_mirage() -> RunSession:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run._waves = WaveDirector.new([[EnemyCatalog.MIRAGE]])
	return run


func test_a_touch_does_not_wound_an_image() -> void:
	var report := _strike([_enter(1, EnemyCatalog.MIRAGE_IMAGE)])
	assert_false(report.hits[0].died)
	assert_true(report.hits[0].was_image)


func test_an_image_is_worth_nothing() -> void:
	var report := _strike([_enter(1, EnemyCatalog.MIRAGE_IMAGE)])
	assert_eq(report.points_awarded, 0)
	assert_eq(report.gold, 0)
	assert_eq(report.kill_count, 0)


func test_an_image_leaves_the_combo_as_it_was() -> void:
	for id in 3:
		_strike([_enter(id, EnemyCatalog.RUNNER)], 100)
	var before := fight._combo.time_left_ratio
	var multiplier := fight.multiplier
	fight.tick(0.5, true)
	var after := fight._combo.time_left_ratio
	_strike([_enter(9, EnemyCatalog.MIRAGE_IMAGE)])
	assert_lt(after, before)
	assert_eq(fight.combo_time_left_ratio, after, "neither renewed nor broken")
	assert_eq(fight.multiplier, multiplier)


func test_an_image_does_not_explode() -> void:
	inventory.add(ItemCatalog.find(ItemCatalog.EMBER_SEED))
	assert_eq(_strike([_enter(1, EnemyCatalog.MIRAGE_IMAGE)]).blasts, [] as Array[StrikeReport.Blast])


## Ice and fire need something to take hold of.
func test_no_spell_takes_hold_of_an_image() -> void:
	var image := _enter(1, EnemyCatalog.MIRAGE_IMAGE)
	var real := _enter(2, EnemyCatalog.MIRAGE)
	assert_eq(
		fight.cast(Spell.find(Spell.ICE_WAVE), Vector2.ZERO, Vector2.RIGHT, [image, real]),
		[2] as Array[int])
	assert_eq(fight.ignite([1]), [] as Array[int])


func test_the_images_vanish_with_the_real_one() -> void:
	var run := _run_with_mirage()
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	run.add_enemy(2, EnemyCatalog.MIRAGE_IMAGE)
	run.add_enemy(3, EnemyCatalog.MIRAGE_IMAGE)
	var blow := Swing.single(ArcBeam.new(4.0, 120.0, 100, false), Vector2.ZERO, Vector2.RIGHT)
	var far := Vector2(-9.0, 0.0)
	var report := run.strike(blow, [
		ArenaSession.Target.new(1, Vector2(1.0, 0.0), RADIUS),
		ArenaSession.Target.new(2, far, RADIUS), ArenaSession.Target.new(3, far, RADIUS)])
	assert_eq(report.vanished, [2, 3] as Array[int])
	assert_eq(run.fight.count_alive(), {} as Dictionary[StringName, int])


func _split_mirage(run: RunSession) -> void:
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	run.add_enemy(2, EnemyCatalog.MIRAGE_IMAGE)
	run.add_enemy(3, EnemyCatalog.MIRAGE_IMAGE)


func test_it_comes_alone_and_then_splits() -> void:
	var run := _run_with_mirage()
	assert_eq(run.tick(1.0), [EnemyCatalog.MIRAGE] as Array[StringName])
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	assert_eq(run.split(1), [EnemyCatalog.MIRAGE_IMAGE, EnemyCatalog.MIRAGE_IMAGE] as Array[StringName])


func test_striking_the_real_one_breaks_its_images_and_exposes_it() -> void:
	var run := _run_with_mirage()
	_split_mirage(run)
	var report := run.hazard_struck([1])
	assert_eq(report.vanished, [2, 3] as Array[int])
	assert_eq(report.exposed, [1] as Array[int])
	assert_eq(report.awakened, [] as Array[int])


func _slash(run: RunSession, id: int, damage := 1) -> StrikeReport:
	return run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, damage, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(id, Vector2(1.0, 0.0), RADIUS)])


func test_striking_an_image_makes_all_of_them_real() -> void:
	var run := _run_with_mirage()
	_split_mirage(run)
	var report := _slash(run, 2)
	assert_eq(report.awakened, [2, 3] as Array[int])
	assert_eq(report.vanished, [] as Array[int])
	assert_eq(report.exposed, [] as Array[int])
	assert_false(run.fight.kind_of(2).is_image)
	assert_false(_slash(run, 2).hits[0].was_image, "from now on it feels a blow")


## The one who cast them does not take them along any more.
func test_the_door_waits_for_everyone_who_became_real() -> void:
	var run := _run_with_mirage()
	run.tick(1.0)
	_split_mirage(run)
	_slash(run, 2)
	for id: int in [1, 2, 3]:
		assert_eq(run.state, RunSession.State.FIGHTING)
		_slash(run, id, 100)
	assert_eq(run.state, RunSession.State.DOOR_OPEN)


## Sparks and traps choose nobody, so they cannot choose wrongly.
func test_only_the_sword_wakes_an_image() -> void:
	var run := _run_with_mirage()
	_split_mirage(run)
	assert_eq(run.hazard_struck([2]).awakened, [] as Array[int])


func test_an_elite_splits_into_four_that_look_alike() -> void:
	var run := _run_with_mirage()
	run.add_enemy(1, EnemyCatalog.ELITE_MIRAGE)
	var images := run.split(1)
	assert_eq(images.size(), 3)
	for id in images:
		assert_true(EnemyCatalog.find(id).is_image)
		assert_true(EnemyCatalog.find(id).is_elite)


func test_each_caster_answers_for_its_own_images() -> void:
	var run := _run_with_mirage()
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	run.add_enemy(2, EnemyCatalog.MIRAGE_IMAGE)
	run.add_enemy(3, EnemyCatalog.ELITE_MIRAGE)
	run.add_enemy(4, EnemyCatalog.ELITE_MIRAGE_IMAGE)
	var report := _slash(run, 1)
	assert_eq(report.exposed, [1] as Array[int])
	assert_eq(report.vanished, [2] as Array[int])


## A wide blow that finds the truth among the lies was right.
func test_who_strikes_both_was_right() -> void:
	var run := _run_with_mirage()
	_split_mirage(run)
	var report := run.hazard_struck([2, 1])
	assert_eq(report.exposed, [1] as Array[int])
	assert_eq(report.awakened, [] as Array[int])


func test_without_images_there_is_nothing_to_expose() -> void:
	var run := _run_with_mirage()
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	assert_eq(run.hazard_struck([1]).exposed, [] as Array[int])


## Nobody aimed at it again: fire goes on by itself.
func test_burning_exposes_nobody() -> void:
	var run := _run_with_mirage()
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	run.fight.ignite([1])
	run.add_enemy(2, EnemyCatalog.MIRAGE_IMAGE)
	var report := run.burn(1.0, [ArenaSession.Target.new(1, Vector2(1.0, 0.0), RADIUS)])
	assert_eq(report.hits.size(), 1)
	assert_eq(report.exposed, [] as Array[int])
	assert_eq(report.vanished, [] as Array[int])


## Images are no work that has to be done: the door opens when the real one falls.
func test_images_do_not_keep_the_door_shut() -> void:
	var run := _run_with_mirage()
	run.tick(1.0)
	_split_mirage(run)
	run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, 100, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(1, Vector2(1.0, 0.0), RADIUS)])
	assert_eq(run.state, RunSession.State.DOOR_OPEN)


func test_dispelling_an_image_is_no_progress() -> void:
	var run := _run_with_mirage()
	run.tick(1.0)
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	run.add_enemy(2, EnemyCatalog.MIRAGE_IMAGE)
	watch_signals(run)
	run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, 1, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(2, Vector2(1.0, 0.0), RADIUS)])
	assert_eq(run.room_progress, 0.0)
	assert_eq(run.special_ratio, 0.0)
	assert_signal_not_emitted(run, "enemies_slain")


func test_only_one_real_mirage_lives_at_a_time() -> void:
	assert_eq(EnemyCatalog.find(EnemyCatalog.MIRAGE).max_alive, 1)
	assert_eq(EnemyCatalog.find(EnemyCatalog.MIRAGE_IMAGE).body, EnemyCatalog.MIRAGE)
