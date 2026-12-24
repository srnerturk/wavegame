extends GutTest

const FACING := Vector2.LEFT


func test_blocks_only_what_comes_from_the_front(
	params: Array = use_parameters([[0, true], [59, true], [-59, true], [61, false], [180, false]])
) -> void:
	var from_attacker := FACING.rotated(deg_to_rad(params[0]))
	assert_eq(Shield.new().blocks(from_attacker, FACING), params[1])


func test_a_broken_shield_blocks_nothing() -> void:
	var shield := Shield.new()
	shield.shatter()
	assert_false(shield.blocks(FACING, FACING))
