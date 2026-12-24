extends GutTest
## The whip's lash is a real chain: it hangs, drags behind the hand, lies on the floor and flies when it is thrown.

const FRAME := 1.0 / 60.0
const HAND := Vector3(0.0, 1.0, 0.0)

var chain: ChainPhysics


func before_each() -> void:
	chain = ChainPhysics.new(20, 2.0)
	chain.lay(HAND, Vector3.RIGHT)


func _swing(seconds: float, hand := HAND) -> void:
	for i in roundi(seconds / FRAME):
		chain.swing(FRAME, hand, Vector3.RIGHT)


func test_falls_and_comes_to_rest_on_the_floor() -> void:
	_swing(3.0)
	var tip := chain.points[-1]
	assert_almost_eq(tip.y, ChainPhysics.THICKNESS, 0.03)
	var before := tip
	_swing(0.5)
	assert_lt(chain.points[-1].distance_to(before), 0.05, "it lies still")


func test_never_sinks_into_higher_ground() -> void:
	chain.floor_height = 0.6
	_swing(2.0)
	for point in chain.points:
		assert_gte(point.y, 0.6)


func test_stays_as_long_as_it_is() -> void:
	for i in 60:
		chain.swing(FRAME, HAND + Vector3(sin(i * 0.4), 0.0, cos(i * 0.4)), Vector3.RIGHT)
		assert_lt(_length(), 2.0 * 1.08)


func test_its_end_comes_after_the_hand() -> void:
	_swing(2.0)
	var tip := chain.points[-1]
	chain.swing(FRAME, HAND + Vector3.BACK * 0.5, Vector3.RIGHT)
	assert_almost_eq(chain.points[0], HAND + Vector3.BACK * 0.5, Vector3.ONE * 0.01)
	assert_lt(chain.points[-1].distance_to(tip), 0.2)


func test_a_throw_carries_its_end_to_where_it_strikes() -> void:
	_swing(2.0)
	chain.length = 6.5
	chain.throw(Vector3.LEFT, 6.5, 0.0)
	var farthest := 0.0
	for i in 8:
		chain.swing(FRAME, HAND, Vector3.LEFT)
		farthest = maxf(farthest, HAND.x - chain.points[-1].x)
	assert_gt(farthest, 5.0)


## Links are iron and not rubber: drawn in tight, they do not shoot past the hand.
func test_comes_home_without_flying_past_the_hand() -> void:
	chain.length = 6.5
	chain.lay(HAND, Vector3.LEFT)
	var farthest_past := 0.0
	for i in 40:
		chain.length = maxf(2.0, 6.5 - i * 0.25)
		chain.swing(FRAME, HAND, Vector3.LEFT)
		for point in chain.points:
			farthest_past = maxf(farthest_past, point.x)
	assert_lt(farthest_past, 0.5)


func test_runs_the_same_at_any_frame_rate() -> void:
	var slow := ChainPhysics.new(20, 2.0)
	slow.lay(HAND, Vector3.RIGHT)
	for i in 20:
		slow.swing(1.0 / 30.0, HAND, Vector3.RIGHT)
	_swing(20.0 / 30.0)
	assert_lt(slow.points[-1].distance_to(chain.points[-1]), 0.05)


func test_time_standing_still_holds_it_in_the_air() -> void:
	_swing(0.1)
	var tip := chain.points[-1]
	chain.swing(0.0, HAND, Vector3.RIGHT)
	assert_eq(chain.points[-1], tip)


func _length() -> float:
	var sum := 0.0
	for i in range(1, chain.points.size()):
		sum += chain.points[i].distance_to(chain.points[i - 1])
	return sum
