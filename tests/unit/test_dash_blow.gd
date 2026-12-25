extends GutTest
## A dash runs straight into a blow that reaches further and strikes harder.

var fight: ArenaSession


func before_each() -> void:
	fight = ArenaSession.new(TestSwords.dawn(), Inventory.new(), FakeWalls.none())


func _swing() -> Swing:
	return fight.try_swing(Vector2.ZERO, Vector2.RIGHT)


func test_it_reaches_further_and_strikes_harder() -> void:
	fight.dash_began()
	var swing := _swing()
	assert_eq(swing.kind, Swing.Kind.DASH)
	assert_almost_eq(swing.main.beam.reach, 5.0, 0.001)
	assert_eq(swing.main.beam.damage, 15)


func test_it_neither_ends_a_series_nor_breaks_shields() -> void:
	fight.dash_began()
	var swing := _swing()
	assert_false(swing.is_finisher)
	assert_false(swing.breaks_shields)


func test_a_dash_cuts_off_the_blow_before() -> void:
	_swing()
	assert_null(_swing(), "still recovering")
	fight.dash_began()
	assert_not_null(_swing())


func test_there_is_only_one_for_every_dash() -> void:
	fight.dash_began()
	_swing()
	assert_null(_swing(), "it needs its time like any other")
	fight.tick(0.4, true)
	assert_eq(_swing().kind, Swing.Kind.SLASH)


func test_the_series_begins_anew_after_it() -> void:
	_swing()
	fight.dash_began()
	_swing()
	for step in 3:
		fight.tick(0.4, true)
		assert_eq(_swing().is_finisher, step == 2)


func test_it_waits_only_a_moment_after_the_dash() -> void:
	fight.dash_began()
	fight.tick(Dash.ACTIVE_SECONDS + DashBlow.PATIENCE_SECONDS - 0.01, true)
	assert_eq(_swing().kind, Swing.Kind.DASH)
	fight.dash_began()
	fight.tick(Dash.ACTIVE_SECONDS + DashBlow.PATIENCE_SECONDS + 0.01, true)
	assert_eq(_swing().kind, Swing.Kind.SLASH)
