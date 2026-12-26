extends GutTest
## Every run leaves some wax, and wax lights candles that make every later run a little easier.

const HEART := StrengthCatalog.HEART
const BLADE := StrengthCatalog.BLADE

var progress: Progress


func before_each() -> void:
	progress = Progress.new()


func _strengths(steps: Dictionary[StringName, int]) -> Strengths:
	return Strengths.new(steps)


func test_nothing_burns_at_the_start() -> void:
	assert_eq(progress.wax, 0)
	for strength in StrengthCatalog.all():
		assert_eq(progress.strengths.step_of(strength.id), 0)
	assert_eq(progress.strengths.extra_hearts, 0)
	assert_eq(progress.strengths.beam_power, 1.0)
	assert_false(progress.strengths.returns_once)
	assert_eq(progress.strengths.gold, 0)
	assert_eq(progress.strengths.special_share, 0.0)
	assert_eq(progress.strengths.cooldown_factor, 1.0)


func test_a_candle_costs_its_wax() -> void:
	var price := StrengthCatalog.find(HEART).prices[0]
	progress.earn_wax(price - 1)
	assert_false(progress.light(HEART))
	assert_eq(progress.wax, price - 1)
	progress.earn_wax(1)
	assert_true(progress.light(HEART))
	assert_eq(progress.wax, 0)
	assert_eq(progress.strengths.extra_hearts, 1)


func test_every_step_costs_more_until_there_is_none_left() -> void:
	for strength in StrengthCatalog.all():
		progress.earn_wax(1000)
		var before := 0
		for price in strength.prices:
			assert_gt(price, before, strength.id)
			before = price
			assert_eq(progress.strengths.next_price_of(strength.id), price)
			assert_true(progress.light(strength.id))
		assert_eq(progress.strengths.next_price_of(strength.id), 0)
		assert_false(progress.light(strength.id), "%s is complete" % strength.id)


func test_what_the_candles_give() -> void:
	var all := _strengths({
		HEART: 2, BLADE: 4, StrengthCatalog.BREATH: 1, StrengthCatalog.PURSE: 3,
		StrengthCatalog.SUN: 2, StrengthCatalog.WIND: 3})
	assert_eq(all.extra_hearts, 2)
	assert_almost_eq(all.beam_power, 1.2, 0.001)
	assert_true(all.returns_once)
	assert_eq(all.gold, 900)
	assert_almost_eq(all.special_share, 0.5, 0.001)
	assert_almost_eq(all.cooldown_factor, 0.79, 0.001)


func test_a_lost_run_leaves_wax_and_a_higher_level_leaves_more() -> void:
	var store := FakeProgressStore.new()
	for level: int in [1, 3]:
		var run := RunSession.new(
			TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(),
			ChapterCatalog.first(), Difficulty.at(level))
		var tracker := ProgressTracker.new(run, store.load_progress(), store)
		run.room_survived.emit()
		run.room_survived.emit()
		while run.state != RunSession.State.ENDED:
			run.player_was_hit()
		assert_eq(tracker.earned_wax, 2 * level)
	assert_eq(store.progress.wax, 8)


func test_a_slain_boss_leaves_much_more() -> void:
	assert_eq(Wax.of_run(8, true, 2), 26)


func test_complete_progress_has_every_candle() -> void:
	for strength in StrengthCatalog.all():
		assert_eq(Progress.complete().strengths.next_price_of(strength.id), 0)
