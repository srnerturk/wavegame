extends GutTest
## A short celebration for what is won for good. It gets in the way of no button and is over soon.

const SIDE := 72.0
const LONGEST := 1.5

var medal: Medal


func before_each() -> void:
	medal = Medal.of(LevelRewards.PISTOL, SIDE)
	medal.show_owned()
	add_child_autofree(medal)


func after_each() -> void:
	Engine.time_scale = 1.0


func _middle(control: Control) -> Vector2:
	return control.position + control.size / 2.0


func _assert_stands_in_no_way(effect: Control) -> void:
	assert_eq(medal.get_combined_minimum_size(), Vector2.ONE * SIDE, "the screen stays as it is")
	for part: Control in [effect] + effect.find_children("*", "Control", true, false):
		assert_eq(part.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_eq(part.focus_mode, Control.FOCUS_NONE)


func test_a_reward_is_struck_by_light_and_shines_afterwards() -> void:
	var burst := RewardBurst.over(medal)
	watch_signals(burst)
	_assert_stands_in_no_way(burst)
	assert_almost_eq(_middle(burst), Vector2.ONE * SIDE / 2.0, Vector2.ONE * 0.01)
	assert_lt(medal.picture().modulate.g, 0.5, "it waits in the dark")
	await wait_seconds(RewardBurst.STRIKE_SECONDS + 0.05)
	assert_signal_emitted(burst, "struck")
	assert_gt(medal.picture().modulate.g, 0.9)
	assert_lte(RewardBurst.SECONDS, LONGEST)
	await wait_seconds(RewardBurst.SECONDS - RewardBurst.STRIKE_SECONDS + 0.1)
	assert_false(is_instance_valid(burst))
	assert_eq(medal.picture().modulate, Color.WHITE)


func test_the_parts_of_the_pistol_become_one() -> void:
	var forging := PistolForging.over(medal)
	watch_signals(forging)
	_assert_stands_in_no_way(forging)
	var parts := forging.find_children("*", "TextureRect", false, false)
	assert_eq(parts.size(), LevelRewards.PARTS.size())
	var first := _middle(parts[0]).distance_to(Vector2.ONE * SIDE / 2.0)
	assert_gt(first, SIDE, "they come from outside the medal")
	await wait_seconds(PistolForging.STRIKE_SECONDS * 0.85)
	assert_lt(_middle(parts[0]).distance_to(Vector2.ONE * SIDE / 2.0), first * 0.7)
	await wait_seconds(PistolForging.STRIKE_SECONDS * 0.15 + 0.05)
	assert_signal_emitted(forging, "struck")
	assert_false((parts[0] as TextureRect).visible)
	assert_lte(PistolForging.SECONDS, LONGEST)
	await wait_seconds(PistolForging.SECONDS - PistolForging.STRIKE_SECONDS + 0.1)
	assert_false(is_instance_valid(forging))
	assert_eq(medal.picture().modulate, Color.WHITE)


func test_a_screen_that_closes_early_leaves_the_medal_whole() -> void:
	var burst := RewardBurst.over(medal, 0.3)
	burst.free()
	assert_eq(medal.picture().modulate, Color.WHITE)


func test_it_takes_no_longer_while_time_is_slow() -> void:
	Engine.time_scale = 0.2
	var burst := RewardBurst.over(medal)
	await wait_seconds((RewardBurst.SECONDS + 0.2) * Engine.time_scale)
	assert_false(is_instance_valid(burst))
