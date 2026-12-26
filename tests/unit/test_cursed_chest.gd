extends GutTest
## A free item now, for a harder room next.

const State := RunSession.State

var run: RunSession
var _next_id := 0


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())


func _clear_room() -> void:
	while run.state == State.FIGHTING:
		for kind in run.tick(0.15):
			_next_id += 1
			run.add_enemy(_next_id, EnemyCatalog.RUNNER)
			run.bomber_struck([_next_id])


func _clear_up_to(room: int) -> void:
	while true:
		_clear_room()
		if run.room_number == room:
			return
		run.enter_door()
		if run.state == State.SHOPPING:
			run.leave_shop()


func _budget_of(room: int) -> int:
	return ChapterCatalog.first().budgets[room - 1]


func test_a_chest_waits_after_the_fourth_and_the_sixth_room() -> void:
	for room in range(1, 9):
		_clear_up_to(room)
		assert_eq(run.offers_chest, room in [4, 6], "room %d" % room)
		if room < 8:
			run.enter_door()
			if run.state == State.SHOPPING:
				run.leave_shop()
			assert_false(run.offers_chest)


func test_it_gives_one_item_and_only_once() -> void:
	_clear_up_to(4)
	var item := run.open_chest()
	assert_true(run.inventory.has(item.id))
	assert_false(run.offers_chest)
	assert_null(run.open_chest())
	assert_eq(run.inventory.items.size(), 1)


func test_an_empty_chest_holds_gold() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), [] as Array[Item])
	_clear_up_to(4)
	var gold := run.wallet.balance
	assert_null(run.open_chest())
	assert_eq(run.wallet.balance - gold, Reward.CONSOLATION_POINTS)
	assert_false(run.offers_chest)


func test_the_next_room_has_half_again_as_many_enemies_and_only_that_one() -> void:
	_clear_up_to(4)
	run.open_chest()
	assert_false(run.is_room_cursed, "this one is over")
	run.enter_door()
	assert_true(run.is_room_cursed)
	assert_eq(run.room_budget, roundi(_budget_of(5) * 1.5))
	_clear_room()
	run.enter_door()
	assert_false(run.is_room_cursed)
	assert_eq(run.room_budget, _budget_of(6))


func test_a_cursed_hard_room_is_twice_as_full() -> void:
	_clear_up_to(4)
	run.open_chest()
	run.enter_door(true)
	assert_eq(run.room_budget, _budget_of(5) * 2)


func test_the_first_blow_in_the_cursed_room_takes_two_hearts() -> void:
	_clear_up_to(4)
	run.open_chest()
	run.enter_door()
	run.player_was_hit()
	assert_eq(run.hearts.current, 3)
	run.player_was_hit()
	assert_eq(run.hearts.current, 2)


func test_a_blow_that_is_blocked_does_not_lift_the_curse() -> void:
	_clear_up_to(4)
	run.open_chest()
	run.enter_door()
	run.hearts.raise_shield()
	assert_eq(run.player_was_hit(), Hearts.Outcome.BLOCKED)
	run.player_was_hit()
	assert_eq(run.hearts.current, 3)


func test_a_curse_nobody_felt_ends_with_the_room() -> void:
	_clear_up_to(4)
	run.open_chest()
	run.enter_door()
	_clear_room()
	run.enter_door()
	run.player_was_hit()
	assert_eq(run.hearts.current, 4)
