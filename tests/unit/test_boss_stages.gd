extends GutTest

var stages: BossStages


func before_each() -> void:
	stages = BossStages.new()
	stages.tick(BossStages.CHANGE_SECONDS)


func test_grows_more_dangerous_as_it_weakens(
	params: Array = use_parameters([[1.0, 1], [0.61, 1], [0.6, 2], [0.26, 2], [0.25, 3], [0.0, 3]])
) -> void:
	stages.weakened_to(params[0])
	assert_eq(stages.current, params[1])


func test_cannot_be_harmed_while_it_enters_and_while_it_changes() -> void:
	assert_true(BossStages.new().is_changing)
	assert_false(stages.is_changing)
	stages.weakened_to(0.7)
	assert_false(stages.is_changing, "still the first stage")
	stages.weakened_to(0.5)
	assert_true(stages.is_changing)
	stages.tick(0.9)
	assert_true(stages.is_changing)
	stages.tick(0.1)
	assert_false(stages.is_changing)
