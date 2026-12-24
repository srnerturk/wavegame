extends GutTest

var hearts: Hearts


func before_each() -> void:
	hearts = Hearts.new(5)


func test_a_hit_takes_one_heart() -> void:
	assert_eq(hearts.current, 5)
	assert_eq(hearts.take_hit(), Hearts.Outcome.HURT)
	assert_eq(hearts.current, 4)


func test_losing_the_last_heart_is_death() -> void:
	for i in 4:
		hearts.take_hit()
	assert_eq(hearts.take_hit(), Hearts.Outcome.DIED)
	assert_eq(hearts.current, 0)


func test_healing_stops_at_the_maximum() -> void:
	hearts.take_hit()
	hearts.heal(3)
	assert_eq(hearts.current, 5)
	assert_true(hearts.is_full)


func test_a_shield_blocks_one_hit() -> void:
	hearts.raise_shield()
	assert_eq(hearts.take_hit(), Hearts.Outcome.BLOCKED)
	assert_eq(hearts.current, 5)
	assert_eq(hearts.take_hit(), Hearts.Outcome.HURT)


func test_shields_do_not_stack() -> void:
	hearts.raise_shield()
	hearts.raise_shield()
	hearts.take_hit()
	assert_eq(hearts.take_hit(), Hearts.Outcome.HURT)
