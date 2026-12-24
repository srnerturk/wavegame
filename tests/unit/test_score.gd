extends GutTest


func test_awards_base_points_times_multiplier() -> void:
	var score := Score.new()
	assert_eq(score.add(30, 3), 90)
	assert_eq(score.total, 90)


func test_awards_accumulate() -> void:
	var score := Score.new()
	score.add(30, 1)
	score.add(60, 2)
	assert_eq(score.total, 150)
