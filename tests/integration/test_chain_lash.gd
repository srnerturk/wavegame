extends GutTest
## The chain in the knight's hand reaches as far as the beam, then comes home.

const REACH := 6.5

var lash: ChainLash


func before_each() -> void:
	lash = ChainLash.new()
	add_child_autofree(lash)
	lash.global_position = Vector3(0.0, 1.0, 0.0)
	await wait_seconds(0.3)


func test_a_strike_reaches_as_far_as_the_beam() -> void:
	lash.strike(Vector2.RIGHT, REACH, 1.0)
	var farthest := 0.0
	for i in 12:
		await wait_process_frames(1)
		farthest = maxf(farthest, lash.tip().x)
	assert_gt(farthest, REACH * 0.75)


func test_comes_home_after_a_strike() -> void:
	lash.strike(Vector2.RIGHT, REACH, 1.0)
	await wait_seconds(1.5)
	assert_lt(lash.tip().distance_to(lash.global_position), ChainLash.LENGTH * 1.1)


func test_lies_on_the_ground_it_is_over() -> void:
	lash.relief = Relief.new([Relief.Rise.new(Rect2(-20, -20, 40, 40), 0.5)] as Array[Relief.Rise])
	await wait_seconds(1.0)
	assert_gte(lash.tip().y, 0.5)


## A new room puts the knight somewhere else; the chain must not cross the whole floor to follow.
func test_goes_along_when_its_bearer_is_put_elsewhere() -> void:
	lash.global_position = Vector3(30.0, 1.0, 0.0)
	await wait_process_frames(2)
	assert_lt(lash.tip().distance_to(lash.global_position), ChainLash.LENGTH * 1.1)
