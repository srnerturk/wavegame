extends GutTest

const State := RunSession.State
const ROOMS := 8

var run: RunSession
var _next_id := 0


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())


## Plays the current room: every enemy that comes out is slain at once.
func _clear_room() -> void:
	while run.state == State.FIGHTING:
		for id in run.tick(0.15):
			_slay(id)


func _slay(kind: StringName = EnemyCatalog.RUNNER) -> void:
	run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, 100, false), Vector2.ZERO, Vector2.RIGHT), [_enter(kind)]
	)


func _enter(kind: StringName) -> ArenaSession.Target:
	_next_id += 1
	run.add_enemy(_next_id, kind)
	return ArenaSession.Target.new(_next_id, Vector2(1, 0), 0.4, Vector2.RIGHT)


func _go_to_hard_choice() -> void:
	_go_to_first_shop()
	run.leave_shop()
	_clear_room()


func _go_to_first_shop() -> void:
	for i in 3:
		_clear_room()
		_go_on()


func _go_on() -> void:
	run.enter_door()
	if run.state == State.LEARNING:
		run.choose_spell(0)


func _go_to_spells() -> void:
	for i in 2:
		_clear_room()
		run.enter_door()


func test_starts_fighting_in_the_first_room() -> void:
	assert_eq(run.state, State.FIGHTING)
	assert_eq(run.room_number, 1)
	assert_eq(run.hearts.current, 5)


func test_clearing_the_room_opens_the_door() -> void:
	_clear_room()
	assert_eq(run.state, State.DOOR_OPEN)
	run.enter_door()
	assert_eq(run.state, State.FIGHTING)
	assert_eq(run.room_number, 2)


func test_a_closed_door_leads_nowhere() -> void:
	run.enter_door()
	assert_eq(run.room_number, 1)


func test_a_shop_follows_the_third_room() -> void:
	_go_to_first_shop()
	assert_eq(run.state, State.SHOPPING)
	assert_eq(run.shop.offers.size(), 4)
	run.leave_shop()
	assert_eq(run.state, State.FIGHTING)
	assert_eq(run.room_number, 4)


func test_the_second_shop_is_pricier() -> void:
	_go_to_first_shop()
	run.leave_shop()
	for i in 4:
		_clear_room()
		run.enter_door()
	assert_eq(run.state, State.SHOPPING)
	var offer := run.shop.offers[0]
	assert_eq(offer.price, roundi(offer.item.price * 1.5))


func test_a_kill_brings_points_and_gold() -> void:
	_slay()
	assert_eq(run.total_score, 30)
	assert_eq(run.wallet.balance, 27)


func test_the_combo_multiplies_gold_far_less_than_points() -> void:
	for i in 45:
		_slay()
	assert_eq(run.fight.multiplier, 10)
	var score := run.total_score
	var gold := run.wallet.balance
	_slay()
	assert_eq(run.total_score - score, 300)
	assert_eq(run.wallet.balance - gold, 51)


func test_greedy_light_brings_more_gold_too() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.GREEDY_LIGHT))
	_slay()
	assert_eq(run.wallet.balance, 34)


func test_shopping_does_not_lower_the_score() -> void:
	_go_to_first_shop()
	var score := run.total_score
	assert_true(run.shop.buy(run.shop.offers[0]))
	assert_eq(run.total_score, score)
	assert_lt(run.wallet.balance, score)


func test_losing_every_heart_ends_the_run_in_defeat() -> void:
	for i in 5:
		run.player_was_hit()
	assert_eq(run.state, State.ENDED)
	assert_false(run.did_win)
	assert_eq(run.tick(1.0).size(), 0)


func test_the_last_door_leads_to_the_boss() -> void:
	for i in ROOMS:
		assert_false(run.is_boss_fight)
		_clear_room()
		_go_on()
		if run.state == State.SHOPPING:
			run.leave_shop()
	assert_eq(run.state, State.FIGHTING)
	assert_true(run.is_boss_fight)
	assert_false(run.did_win)


func test_a_wound_breaks_the_combo() -> void:
	for i in 5:
		_slay()
	assert_eq(run.fight.multiplier, 2)
	assert_eq(run.player_was_hit(), Hearts.Outcome.HURT)
	assert_eq(run.fight.multiplier, 1)


func test_ward_seal_blocks_the_first_hit_of_every_room() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.WARD_SEAL))
	_clear_room()
	run.enter_door()
	var multiplier := run.fight.multiplier
	assert_eq(run.player_was_hit(), Hearts.Outcome.BLOCKED)
	assert_eq(run.fight.multiplier, multiplier)
	assert_eq(run.player_was_hit(), Hearts.Outcome.HURT)
	_clear_room()
	_go_on()
	assert_eq(run.player_was_hit(), Hearts.Outcome.BLOCKED)


func test_the_combo_waits_while_no_one_is_fighting() -> void:
	_clear_room()
	var multiplier := run.fight.multiplier
	run.tick(60.0)
	assert_eq(run.fight.multiplier, multiplier)


func test_only_the_door_after_the_fourth_room_offers_a_choice() -> void:
	_clear_room()
	assert_false(run.offers_hard_door)
	run.enter_door()
	_clear_room()
	_go_on()
	_clear_room()
	run.enter_door()
	run.leave_shop()
	assert_false(run.offers_hard_door, "still fighting")
	_clear_room()
	assert_true(run.offers_hard_door)


func test_the_hard_room_has_half_again_as_many_enemies_and_a_reward() -> void:
	_go_to_hard_choice()
	run.enter_door(true)
	assert_eq(run.room_budget, 63)
	_clear_room()
	run.enter_door()
	assert_eq(run.state, State.REWARD)
	assert_eq(run.room_number, 5)
	run.enter_door()
	assert_eq(run.state, State.REWARD, "a choice is required")
	run.choose_reward(0)
	assert_eq(run.inventory.items.size(), 1)
	assert_eq(run.state, State.FIGHTING)
	assert_eq(run.room_number, 6)


func test_the_normal_door_has_no_reward() -> void:
	_go_to_hard_choice()
	run.enter_door(false)
	assert_eq(run.room_budget, 42)
	_clear_room()
	run.enter_door()
	assert_eq(run.state, State.FIGHTING)


func test_the_last_shop_has_a_hard_way_out_that_pays_before_the_boss() -> void:
	_go_to_hard_choice()
	assert_true(run.offers_hard_door)
	_go_on()
	for i in 3:
		_clear_room()
		run.enter_door()
	assert_eq(run.state, State.SHOPPING)
	assert_true(run.offers_hard_door)
	run.leave_shop(true)
	assert_eq(run.room_number, 8)
	assert_eq(run.room_budget, 87)
	_clear_room()
	run.enter_door()
	assert_eq(run.state, State.REWARD)
	run.choose_reward(0)
	assert_true(run.is_boss_fight)


func test_the_first_shop_has_no_hard_way_out() -> void:
	_go_to_first_shop()
	assert_false(run.offers_hard_door)
	run.leave_shop(true)
	assert_eq(run.room_budget, 36)


func test_shops_and_rewards_only_offer_what_is_unlocked() -> void:
	var known: Array[Item] = [ItemCatalog.find(&"wind_boots"), ItemCatalog.find(&"ward_seal")]
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), known)
	_go_to_first_shop()
	assert_eq(run.shop.offers.map(func(offer: Shop.Offer) -> StringName: return offer.item.id),
		[&"wind_boots", &"ward_seal"])
	assert_false(run.shop.can_reroll())
	run.leave_shop()
	_clear_room()
	run.enter_door(true)
	_clear_room()
	run.enter_door()
	assert_eq(run.reward.options.size(), 3)
	assert_eq(run.reward.options[2], null, "points fill the gap")


func test_a_hard_door_that_is_not_there_changes_nothing() -> void:
	_clear_room()
	run.enter_door(true)
	assert_eq(run.room_budget, 28)


func test_hazards_wound_a_runner_but_a_bomber_slays_it() -> void:
	var wounded := _enter(EnemyCatalog.RUNNER).id
	assert_false(run.hazard_struck([wounded]).hits[0].died)
	assert_true(run.hazard_struck([wounded]).hits[0].died)
	assert_true(run.bomber_struck([_enter(EnemyCatalog.RUNNER).id]).hits[0].died)


func test_kills_without_the_sword_pay_and_clear_the_room() -> void:
	while run.state == State.FIGHTING:
		for id in run.tick(0.15):
			run.bomber_struck([_enter(id).id])
	assert_eq(run.state, State.DOOR_OPEN)
	assert_gt(run.wallet.balance, 0)
	assert_gt(run.total_score, 0)


func test_an_enemy_that_destroys_itself_pays_nothing_but_counts_as_gone() -> void:
	while run.state == State.FIGHTING:
		for id in run.tick(0.15):
			run.enemy_expired(_enter(id).id)
	assert_eq(run.state, State.DOOR_OPEN)
	assert_eq(run.total_score, 0)


## Slays as much as the enemies of so many rooms.
func _slay_rooms(rooms: float) -> void:
	for i in ceili(rooms * run.room_budget / EnemyCatalog.find(EnemyCatalog.RUNNER).cost):
		_slay()


func _charge_fully() -> void:
	_slay_rooms(SpecialCharge.ROOMS_NEEDED)


func _use_special(target_count: int) -> StrikeReport:
	var targets: Array[ArenaSession.Target] = []
	for i in target_count:
		targets.append(_enter(EnemyCatalog.RUNNER))
	return run.strike(run.try_special(Vector2.ZERO, Vector2.RIGHT), targets)


func test_the_special_needs_more_than_one_room() -> void:
	_slay_rooms(1.0)
	assert_false(run.is_special_ready)
	assert_null(run.try_special(Vector2.ZERO, Vector2.RIGHT))
	_slay_rooms(SpecialCharge.ROOMS_NEEDED - 1.0)
	assert_true(run.is_special_ready)
	assert_eq(run.special_ratio, 1.0)


func test_a_crowd_of_small_ones_fills_the_special_no_faster() -> void:
	_slay(EnemyCatalog.SWARMLING)
	var small := run.special_ratio
	_slay(EnemyCatalog.RUNNER)
	assert_almost_eq(
		small / (run.special_ratio - small),
		EnemyCatalog.find(EnemyCatalog.SWARMLING).cost / EnemyCatalog.find(EnemyCatalog.RUNNER).cost, 0.001)


func test_a_perfect_dodge_feeds_the_special() -> void:
	run.dodge_perfectly()
	assert_gt(run.special_ratio, 0.0)


func test_using_the_special_empties_it_and_its_kills_do_not_refill_it() -> void:
	_charge_fully()
	_slay()
	var score := run.total_score
	assert_eq(_use_special(3).kill_count, 3)
	assert_eq(run.special_ratio, 0.0)
	assert_gt(run.total_score, score)


func test_the_special_uses_the_swords_own_beam_untouched_by_items() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.FORKED_LIGHT))
	_charge_fully()
	var swing := run.try_special(Vector2.ZERO, Vector2.RIGHT)
	assert_eq(swing.beams.size(), 1)
	assert_eq(swing.main.beam.reach, 7.0)
	assert_eq(swing.main.beam.damage, 40)


func test_echo_repeats_only_real_finishers() -> void:
	var plain := Swing.single(ArcBeam.new(4.0, 120.0, 10, false), Vector2.ZERO, Vector2.RIGHT)
	var finisher := Swing.single(ArcBeam.new(4.0, 180.0, 15, true), Vector2.ZERO, Vector2.RIGHT)
	assert_null(run.echo_of(finisher), "not owned")
	run.inventory.add(ItemCatalog.find(ItemCatalog.ECHO))
	assert_null(run.echo_of(plain))
	var echo := run.echo_of(finisher)
	assert_not_null(echo)
	assert_null(run.echo_of(echo))


func test_last_breath_doubles_the_beam_at_one_heart() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.LAST_BREATH))
	var swing := Swing.single(ArcBeam.new(4.0, 120.0, 10), Vector2.ZERO, Vector2.RIGHT)
	assert_eq(run.strike(swing, [_enter(EnemyCatalog.EMBER_MAGE)]).hits[0].damage, 10)
	for i in 4:
		run.player_was_hit()
	assert_eq(run.strike(swing, [_enter(EnemyCatalog.EMBER_MAGE)]).hits[0].damage, 20)


func test_greedy_light_costs_a_heart() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.GREEDY_LIGHT))
	assert_eq(run.hearts.maximum, 4)
	assert_eq(run.hearts.current, 4)


func test_trap_master_strengthens_traps_but_not_bombers() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.TRAP_MASTER))
	assert_eq(run.hazard_struck([_enter(EnemyCatalog.EMBER_MAGE).id]).hits[0].damage, 15)
	assert_eq(run.bomber_struck([_enter(EnemyCatalog.EMBER_MAGE).id]).hits[0].damage, 10)


func test_light_trail_hurts_only_for_its_owner() -> void:
	var id := _enter(EnemyCatalog.EMBER_MAGE).id
	assert_eq(run.trail_struck([id]).hits.size(), 0)
	run.inventory.add(ItemCatalog.find(ItemCatalog.LIGHT_TRAIL))
	assert_eq(run.trail_struck([id]).hits[0].damage, 8)


func test_wind_boots_shorten_the_dash_cooldown() -> void:
	assert_eq(run.dash_cooldown_seconds, 1.5)
	run.inventory.add(ItemCatalog.find(ItemCatalog.WIND_BOOTS))
	assert_eq(run.dash_cooldown_seconds, 1.0)


func test_a_free_spell_follows_the_second_room() -> void:
	_go_to_spells()
	assert_eq(run.state, State.LEARNING)
	assert_null(run.spells.spell)
	assert_eq(run.spell_options.size(), 2)
	run.choose_spell(1)
	assert_eq(run.spells.spell, run.spell_options[1])
	assert_eq(run.state, State.FIGHTING)
	assert_eq(run.room_number, 3)


func test_nothing_is_cast_without_a_spell() -> void:
	assert_null(run.try_cast(Vector2.ZERO, Vector2.RIGHT, [_enter(EnemyCatalog.RUNNER)]))


func test_a_cast_tells_whom_it_reached() -> void:
	run.spells.learn(Spell.find(Spell.ICE_WAVE))
	var target := _enter(EnemyCatalog.RUNNER)
	var cast := run.try_cast(Vector2.ZERO, Vector2.RIGHT, [target])
	assert_eq(cast.enemy_ids, [target.id] as Array[int])
	assert_eq(cast.spell.id, Spell.ICE_WAVE)
	assert_eq(cast.area.origin, Vector2.ZERO)
	assert_null(run.try_cast(Vector2.ZERO, Vector2.RIGHT, [target]), "it needs time to return")
	run.tick(Spell.COOLDOWN_SECONDS)
	assert_true(run.spells.is_ready)


func test_nothing_is_cast_once_the_room_is_clear() -> void:
	run.spells.learn(Spell.find(Spell.ICE_WAVE))
	_clear_room()
	assert_null(run.try_cast(Vector2.ZERO, Vector2.RIGHT, []))
	assert_true(run.spells.is_ready)


func test_deaths_by_fire_pay_and_charge_the_special() -> void:
	run.spells.learn(Spell.find(Spell.FLAME_WAVE))
	var target := _enter(EnemyCatalog.RUNNER)
	run.try_cast(Vector2.ZERO, Vector2.RIGHT, [target])
	for i in 300:
		run.burn(1.0 / 60.0, [target])
	assert_eq(run.wallet.balance, 27)
	assert_gt(run.special_ratio, 0.0)


func test_a_room_is_won_step_by_step() -> void:
	assert_eq(run.room_progress, 0.0)
	run.tick(0.15)
	run.add_enemy(700, EnemyCatalog.SWARMLING)
	run.hazard_struck([700])
	assert_between(run.room_progress, 0.01, 0.99)


func test_a_room_with_an_open_door_is_won() -> void:
	_clear_room()
	assert_eq(run.room_progress, 1.0)


func test_against_a_boss_its_health_tells_how_far_the_fight_is() -> void:
	run.skip_to_boss()
	assert_eq(run.room_progress, 0.0, "it has not come yet")
	run.tick(0.15)
	run.add_enemy(1, EnemyCatalog.EMBER_GOLEM)
	run.tick(BossStages.CHANGE_SECONDS)
	run.bomber_struck([1])
	assert_almost_eq(run.room_progress, 1.0 - run.fight.boss.health_ratio, 0.0001)
	assert_gt(run.room_progress, 0.0)


func test_a_run_with_its_own_dice_tells_of_critical_blows() -> void:
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), ChapterCatalog.first(),
		Difficulty.at(1), ScriptedRandom.new([0]))
	watch_signals(run)
	var target := _enter(EnemyCatalog.RUNNER)
	run.strike(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), [target])
	assert_signal_emit_count(run, "critical_landed", 1)


func test_a_dash_opens_the_blind_spot() -> void:
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), ChapterCatalog.first(),
		Difficulty.at(1), ScriptedRandom.new([99]))
	run.inventory.add(ItemCatalog.find(ItemCatalog.BLIND_SPOT))
	run.dash_began()
	assert_true(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT).is_critical)
