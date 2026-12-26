extends GutTest
## How the bots choose. Not a part of the game's own tests:
##   tools/career.sh test

const Profile := preload("res://tools/player_profile.gd")
const Choices := preload("res://tools/player_choices.gd")
const Eyes := preload("res://tools/player_eyes.gd")


class FakeBoon:
	var element: int
	var is_rare: bool

	func _init(p_element: int, p_is_rare := false) -> void:
		element = p_element
		is_rare = p_is_rare


func _player(id: StringName, chance := 1) -> Choices:
	return Choices.new(Profile.of(id), chance)


func test_the_expert_takes_what_fits_to_what_it_owns() -> void:
	var items: Array = [ItemCatalog.find(&"glare"), ItemCatalog.find(&"brittle_ice"), ItemCatalog.find(&"trap_master")]
	assert_eq(_player(&"expert").best_item(items, [&"sharp_light", &"rising_light"]), 0)
	assert_eq(_player(&"expert").best_item(items, [&"ice_core"]), 1)


func test_nothing_is_better_than_a_bad_item() -> void:
	assert_eq(_player(&"expert").best_item([ItemCatalog.find(&"trap_master")], [], Choices.LEAST_WORTH), -1)


func test_gold_instead_of_an_item_can_be_taken() -> void:
	assert_eq(_player(&"expert").best_item([null, null], []), 1)


func test_an_unknown_item_is_as_good_as_any() -> void:
	assert_eq(_player(&"expert").worth_of(&"not_there_yet", []), Choices.USUAL)


func test_the_same_seed_chooses_the_same() -> void:
	var picks := range(3).map(func(_i: int) -> float: return _player(&"beginner", 7).worth_of(&"echo", []))
	assert_eq(picks[0], picks[1])
	assert_eq(picks[1], picks[2])


func test_nobody_opens_a_chest_with_few_hearts() -> void:
	for id in Profile.NAMES:
		for chance in 20:
			assert_false(_player(id, chance).opens_chest(2), id)


func test_the_expert_pairs_elements() -> void:
	var boons: Array = [FakeBoon.new(0), FakeBoon.new(1), FakeBoon.new(2)]
	for chance in 10:
		assert_eq(_player(&"expert", chance).best_boon(boons, [FakeBoon.new(1)]), 1)


func test_a_new_weapon_is_tried_at_once() -> void:
	assert_eq(_player(&"average").next_sword([&"dawn", &"spear"], [&"dawn"], &"dawn", 0), &"spear")


func test_another_weapon_after_three_defeats() -> void:
	assert_eq(_player(&"average").next_sword([&"dawn", &"spear"], [&"dawn", &"spear"], &"dawn", 3), &"spear")


func test_a_new_chapter_comes_before_a_higher_level() -> void:
	assert_eq(_player(&"average").next_place([[0, 2], [1, 1]], {}), [1, 1])
	assert_eq(_player(&"average").next_place([[1, 2], [0, 2]], {}), [0, 2])


func test_who_loses_too_often_goes_elsewhere() -> void:
	assert_eq(_player(&"average").next_place([[0, 2], [1, 1]], {[1, 1]: Choices.DEFEATS_UNTIL_ELSEWHERE}), [0, 2])


func test_every_place_beaten_leaves_nothing() -> void:
	assert_eq(_player(&"average").next_place([], {}), [])


func test_the_expert_saves_wax_and_the_others_do_not() -> void:
	var prices: Dictionary[StringName, int] = {&"candle_heart": 30, &"candle_blade": 15, &"candle_purse": 10}
	assert_eq(_player(&"expert").next_candle(prices, {}, 20), &"")
	assert_eq(_player(&"average").next_candle(prices, {}, 20), &"candle_blade")
	assert_ne(_player(&"beginner").next_candle(prices, {}, 20), &"")


func test_the_next_step_follows_those_that_burn() -> void:
	var prices: Dictionary[StringName, int] = {&"candle_heart": 70, &"candle_blade": 15}
	assert_eq(_player(&"expert").next_candle(prices, {&"candle_heart": 1}, 20), &"candle_blade")


func test_nothing_is_lit_when_all_burn() -> void:
	assert_eq(_player(&"beginner").next_candle({&"candle_heart": 0}, {&"candle_heart": 2}, 500), &"")


func test_a_lane_covers_what_lies_ahead_of_it() -> void:
	var lane := Eyes.Danger.lane(1, Vector2.ZERO, Vector2.RIGHT, 5.0, 0.5, 0.4)
	assert_true(lane.covers.call(Vector2(4.0, 0.3)))
	assert_false(lane.covers.call(Vector2(4.0, 0.8)))
	assert_false(lane.covers.call(Vector2(-1.0, 0.0)))


func test_a_circle_covers_its_radius() -> void:
	var circle := Eyes.Danger.circle(1, Vector2.ONE, 2.0, 0.4)
	assert_true(circle.covers.call(Vector2(2.5, 1.0)))
	assert_false(circle.covers.call(Vector2(3.5, 1.0)))
