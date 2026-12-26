extends GutTest
## What the lasting candles do from the first moment of a run.


func _begin(steps: Dictionary[StringName, int], chapter := ChapterCatalog.FADING_CATHEDRAL) -> RunSession:
	return RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(),
		ChapterCatalog.find(chapter), Difficulty.at(1), null, BoonCatalog.all(), Strengths.new(steps))


func _strike(run: RunSession) -> int:
	run.add_enemy(1, EnemyCatalog.SHIELDBEARER)
	return run.strike(
		Swing.special(ArcBeam.new(4.0, 120.0, 20, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(1, Vector2(1, 0), 0.4)]).hits[0].damage


func test_hearts_gold_and_special() -> void:
	var usual := _begin({})
	var strong := _begin({
		StrengthCatalog.HEART: 2, StrengthCatalog.PURSE: 1, StrengthCatalog.SUN: 1})
	assert_eq(strong.hearts.maximum, usual.hearts.maximum + 2)
	assert_eq(strong.hearts.current, strong.hearts.maximum)
	assert_eq(strong.wallet.balance, 300)
	assert_almost_eq(strong.special_ratio, 0.25, 0.001)


func test_the_beams_strike_harder() -> void:
	assert_eq(_strike(_begin({})), 20)
	assert_eq(_strike(_begin({StrengthCatalog.BLADE: 4})), 24)


func test_the_knight_returns_once() -> void:
	var run := _begin({StrengthCatalog.BREATH: 1})
	watch_signals(run)
	var most := run.hearts.maximum
	for i in most:
		run.player_was_hit()
	assert_eq(run.state, RunSession.State.FIGHTING)
	assert_eq(run.hearts.current, 2)
	assert_signal_emit_count(run, "player_returned", 1)
	for i in 2:
		run.player_was_hit()
	assert_eq(run.state, RunSession.State.ENDED)


func test_dash_and_second_move_return_sooner() -> void:
	var run := _begin({StrengthCatalog.WIND: 3})
	assert_almost_eq(run.dash_cooldown_seconds, Dash.DEFAULT_COOLDOWN_SECONDS * 0.79, 0.001)
	run.try_second_move(Vector2.ZERO, Vector2.RIGHT)
	run.tick(run.second_move.cooldown_seconds * 0.8)
	assert_not_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT))


func test_the_prologue_knows_no_candles() -> void:
	var run := _begin({StrengthCatalog.HEART: 2, StrengthCatalog.PURSE: 3}, ChapterCatalog.CRYPT)
	assert_eq(run.hearts.maximum, _begin({}, ChapterCatalog.CRYPT).hearts.maximum)
	assert_eq(run.wallet.balance, 0)
