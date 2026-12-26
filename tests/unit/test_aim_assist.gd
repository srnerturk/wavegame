extends GutTest
## A blow bends a little towards the enemy that was meant, and never does the aiming itself.

const REACH := 4.0


func _bend(targets: Array[Vector2]) -> Vector2:
	return AimAssist.bend(Vector2.RIGHT, targets, REACH)


func _at(degrees: float, distance := 3.0) -> Vector2:
	return Vector2.from_angle(deg_to_rad(degrees)) * distance


func test_a_near_miss_becomes_a_hit() -> void:
	assert_almost_eq(_bend([_at(15.0)]), _at(15.0).normalized(), Vector2.ONE * 0.001)


func test_the_enemy_closest_to_the_aim_is_meant_and_not_the_nearest_one() -> void:
	assert_almost_eq(_bend([_at(-18.0, 1.0), _at(6.0, 3.5)]), _at(6.0).normalized(), Vector2.ONE * 0.001)


func test_whoever_aims_elsewhere_strikes_elsewhere() -> void:
	assert_eq(_bend([_at(rad_to_deg(AimAssist.MOST_BEND) + 1.0)]), Vector2.RIGHT)


func test_nobody_out_of_reach_draws_the_blow() -> void:
	assert_eq(_bend([_at(10.0, REACH + 0.1)]), Vector2.RIGHT)


func test_an_enemy_on_the_same_spot_has_no_direction() -> void:
	assert_eq(_bend([Vector2.ZERO]), Vector2.RIGHT)


func test_without_enemies_nothing_bends() -> void:
	assert_eq(_bend([]), Vector2.RIGHT)


func test_a_leap_is_as_long_as_the_way_to_the_nearest_enemy_that_was_meant() -> void:
	assert_almost_eq(AimAssist.distance(Vector2.RIGHT, [_at(10.0, 3.0), _at(0.0, 5.0), _at(90.0, 1.0)], 6.0), 3.0, 0.001)


func test_a_leap_at_nobody_goes_as_far_as_it_can() -> void:
	assert_eq(AimAssist.distance(Vector2.RIGHT, [_at(90.0, 1.0), _at(0.0, 9.0)], 6.0), 6.0)


func test_a_weapon_can_help_more_than_others() -> void:
	var enemies: Array[Vector2] = [_at(35.0)]
	assert_eq(AimAssist.bend(Vector2.RIGHT, enemies, REACH), Vector2.RIGHT)
	assert_almost_eq(
		AimAssist.bend(Vector2.RIGHT, enemies, REACH, deg_to_rad(38.0)), _at(35.0).normalized(), Vector2.ONE * 0.001)
