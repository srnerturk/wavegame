extends GutTest
## The special is a rare moment: it takes the enemies of more than one room.

var charge: SpecialCharge


func before_each() -> void:
	charge = SpecialCharge.new()


func test_it_fills_with_what_was_slain_of_a_room() -> void:
	charge.add_rooms(SpecialCharge.ROOMS_NEEDED / 2.0)
	assert_almost_eq(charge.ratio, 0.5, 0.001)
	assert_false(charge.try_spend())
	charge.add_rooms(SpecialCharge.ROOMS_NEEDED / 2.0)
	assert_true(charge.is_ready)


func test_many_small_steps_fill_it_too() -> void:
	for i in 160:
		charge.add_rooms(SpecialCharge.ROOMS_NEEDED / 160.0)
	assert_true(charge.is_ready)


func test_it_never_holds_more_than_one() -> void:
	charge.add_rooms(10.0)
	assert_eq(charge.ratio, 1.0)
	assert_true(charge.try_spend())
	assert_eq(charge.ratio, 0.0)


func test_a_perfect_dodge_adds_a_little() -> void:
	charge.add_dodge()
	assert_almost_eq(charge.ratio, 0.05, 0.001)
