extends GutTest
## What the blind librarian can hear.


func _beam(finishes: bool) -> Beam:
	return ArcBeam.new(3.0, 90.0, 10, finishes)


func test_only_the_last_blow_of_a_series_is_loud() -> void:
	assert_false(Swing.single(_beam(false), Vector2.ZERO, Vector2.RIGHT).is_loud)
	assert_true(Swing.single(_beam(true), Vector2.ZERO, Vector2.RIGHT).is_loud)


func test_a_special_is_loud() -> void:
	assert_true(Swing.special(_beam(false), Vector2.ZERO, Vector2.RIGHT).is_loud)


func test_the_librarians_blow_harms_others() -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.add_enemy(1, EnemyCatalog.RUNNER)
	assert_true(run.librarian_struck([1]).hits[0].died)
