extends GutTest
## On ice nobody stops or turns at once.

const STEP := 1.0 / 60.0


func test_whoever_lets_go_glides_on_and_comes_to_rest() -> void:
	var speed := Vector2(6, 0)
	var way := 0.0
	var seconds := 0.0
	while speed != Vector2.ZERO:
		speed = Slide.towards(speed, Vector2.ZERO, STEP)
		way += speed.length() * STEP
		seconds += STEP
	assert_between(way, 1.0, 3.0)
	assert_between(seconds, 0.3, 1.2)


func test_it_takes_a_while_to_turn_around() -> void:
	var speed := Slide.towards(Vector2(6, 0), Vector2(-6, 0), STEP)
	assert_gt(speed.x, 5.0)


func test_nobody_gets_faster_than_they_want() -> void:
	var speed := Vector2.ZERO
	for i in 200:
		speed = Slide.towards(speed, Vector2(0, 4), STEP)
	assert_eq(speed, Vector2(0, 4))
