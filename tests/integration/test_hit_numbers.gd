extends GutTest
## What a blow does leaps out of the enemy as a number.

var numbers: HitNumbers


func before_each() -> void:
	numbers = HitNumbers.new()
	add_child_autofree(numbers)


func _hit(damage: int, enemy_id := 1, source := StrikeReport.Source.BEAM) -> StrikeReport.Hit:
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = enemy_id
	hit.damage = damage
	hit.source = source
	hit.multiplier = 1
	return hit


func _dead(points: int) -> StrikeReport.Hit:
	var hit := _hit(3)
	hit.died = true
	hit.points_awarded = points
	return hit


func _all() -> Array[LeapingNumber]:
	var all: Array[LeapingNumber] = []
	all.assign(numbers.get_children())
	return all


func test_a_blow_shows_its_damage_and_a_death_its_points() -> void:
	numbers.show_hit(_hit(3), Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_dead(40), Vector3.ZERO, Vector2.RIGHT, 0, false)
	assert_eq(_all()[0].text, "3")
	assert_eq(_all()[1].text, "+40")


func test_a_death_is_larger_than_a_blow_and_a_critical_blow_the_largest() -> void:
	numbers.show_hit(_hit(3), Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_dead(40), Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_hit(6), Vector3.ZERO, Vector2.RIGHT, 0, true)
	assert_gt(_all()[1].font_size, _all()[0].font_size)
	assert_gt(_all()[2].font_size, _all()[1].font_size)
	assert_eq(_all()[2].color, BeamEffect.CRITICAL_CORE)


func test_it_flies_the_way_of_the_blow_falls_and_is_gone() -> void:
	numbers.show_hit(_hit(3), Vector3.ZERO, Vector2.RIGHT, 0, false)
	var number := _all()[0]
	var start := number.position
	await wait_seconds(LeapingNumber.SECONDS * 0.4)
	assert_gt(number.position.x, start.x)
	var high := number.position.y
	assert_gt(high, start.y)
	await wait_seconds(LeapingNumber.SECONDS * 0.4)
	assert_lt(number.position.y, high)
	await wait_seconds(LeapingNumber.SECONDS * 0.4)
	assert_false(is_instance_valid(number))


func _height(number: LeapingNumber) -> float:
	return number.font_size * number.pixel_size


func test_numbers_stay_smaller_than_the_bodies_they_come_from() -> void:
	numbers.show_hit(_hit(3), Vector3.ZERO, Vector2.RIGHT, 0, false)
	var richest := _dead(400)
	richest.multiplier = 10
	numbers.show_hit(richest, Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_hit(30), Vector3.ZERO, Vector2.RIGHT, 0, true)
	assert_lt(_height(_all()[0]), 0.35)
	assert_lt(_height(_all()[1]), 0.7)
	assert_lt(_height(_all()[2]), 0.8)


func test_what_counts_most_is_framed_in_gold() -> void:
	numbers.show_hit(_hit(3), Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_dead(40), Vector3.ZERO, Vector2.RIGHT, 0, false)
	assert_eq(_all()[0].get_child_count(), 0)
	var frame: Label3D = _all()[1].get_child(0)
	assert_eq(frame.text, "+40")
	assert_gt(frame.outline_size, _all()[1].outline_size)


func test_it_is_born_white_hot_and_cools_to_its_colour() -> void:
	numbers.show_hit(_dead(40), Vector3.ZERO, Vector2.RIGHT, 0, false)
	var number := _all()[0]
	assert_eq(number.modulate, Color.WHITE)
	await wait_seconds(LeapingNumber.COOLING_SECONDS + 0.05)
	assert_almost_eq(number.modulate.b, number.color.b, 0.01)


func test_a_crowd_does_not_bury_the_fight_in_numbers() -> void:
	for i in 40:
		numbers.show_hit(_hit(3, i), Vector3.ZERO, Vector2.RIGHT, 0, false)
	assert_eq(_all().size(), HitNumbers.MOST)
	numbers.show_hit(_dead(40), Vector3.ZERO, Vector2.RIGHT, 0, false)
	assert_eq(_all().back().text, "+40", "what was earned is always told")


func test_the_bites_of_a_fire_add_up_in_one_number() -> void:
	numbers.show_hit(_hit(1, 5, StrikeReport.Source.BURN), Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_hit(2, 5, StrikeReport.Source.BURN), Vector3.ZERO, Vector2.RIGHT, 0, false)
	numbers.show_hit(_hit(1, 6, StrikeReport.Source.BURN), Vector3.ZERO, Vector2.RIGHT, 0, false)
	assert_eq(_all().size(), 2)
	assert_eq(_all()[0].text, "3")


func test_a_blow_without_harm_shows_nothing() -> void:
	numbers.show_hit(_hit(0), Vector3.ZERO, Vector2.RIGHT, 0, false)
	assert_eq(_all().size(), 0)
