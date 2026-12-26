extends GutTest
## The player reads their state at a glance.

var hud: RunHud
var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	hud = load("res://game/hud/run_hud.tscn").instantiate()
	add_child_autofree(hud)
	_show()


func _show() -> void:
	hud.show_run(run, Color.CYAN)


func _hearts(picture: Texture2D) -> int:
	return hud.get_node("Hearts").get_children().filter(
		func(heart: TextureRect) -> bool: return heart.texture == picture).size()


func _slay(count: int) -> void:
	for id in count:
		run.add_enemy(id, EnemyCatalog.SWARMLING)
		run.hazard_struck([id])


func test_every_heart_is_a_ruby() -> void:
	assert_eq(_hearts(HeartsHud.RUBY), Difficulty.USUAL_HEARTS)


func test_a_lost_heart_leaves_its_cracked_setting() -> void:
	run.player_was_hit()
	_show()
	assert_eq(_hearts(HeartsHud.RUBY), Difficulty.USUAL_HEARTS - 1)
	assert_eq(_hearts(HeartsHud.LOST), 1)


func test_an_item_can_take_a_heart_away_for_good() -> void:
	run.hearts.lower_maximum()
	_show()
	assert_eq(_hearts(HeartsHud.RUBY) + _hearts(HeartsHud.LOST), Difficulty.USUAL_HEARTS - 1)


func test_the_seal_lights_up_as_enemies_fall() -> void:
	var seal: SpecialSeal = hud.get_node("Special")
	assert_eq(seal.value, 0.0)
	_slay(5)
	_show()
	assert_almost_eq(seal.value, run.special_ratio, 0.01)
	assert_gt(seal.value, 0.0)


func test_the_special_seal_shines_only_when_it_is_ready() -> void:
	var halo: Control = hud.get_node("Special/Halo")
	assert_false(halo.visible)
	run._charge.add_rooms(SpecialCharge.ROOMS_NEEDED)
	_show()
	assert_true(halo.visible)


func test_the_boss_shows_its_name_and_its_health_instead_of_the_room() -> void:
	var bar: BossBar = hud.get_node("Boss")
	assert_false(bar.visible)
	run.skip_to_boss()
	run.add_enemy(1, EnemyCatalog.EMBER_GOLEM)
	run.tick(BossStages.CHANGE_SECONDS)
	run.hazard_struck([1])
	_show()
	assert_true(bar.visible)
	assert_almost_eq(bar.health.value, 895.0 / 900.0, 0.001)
	assert_eq(_windows(RouteRow.WON), 8)
	assert_eq(_boss_window(), RouteRow.BOSS_HERE)


func test_the_boss_bar_is_marked_where_the_stages_begin() -> void:
	var bar: BossBar = hud.get_node("Boss")
	run.skip_to_boss()
	run.add_enemy(1, EnemyCatalog.EMBER_GOLEM)
	_show()
	await wait_process_frames(2)
	var marks := bar.health.get_children()
	assert_eq(marks.size(), 2)
	for i in 2:
		var mark: Control = marks[i]
		assert_almost_eq(
			(mark.position.x + mark.size.x / 2.0) / bar.health.size.x, BossStages.THRESHOLDS[i], 0.01)


func _windows(picture: Texture2D) -> int:
	return hud.get_node("%Route").get_children().filter(
		func(window: TextureRect) -> bool: return window.texture == picture).size()


func _boss_window() -> Texture2D:
	return (hud.get_node("%Route").get_child(-1) as TextureRect).texture


func _finish_room() -> void:
	_slay(200)
	while run.state == RunSession.State.FIGHTING:
		run.tick(30.0)
		_slay(100)
	run.enter_door()


func test_a_window_lights_up_for_every_room_that_is_won() -> void:
	assert_eq(_windows(RouteRow.WON), 0)
	assert_eq(_windows(RouteRow.HERE), 1)
	assert_eq(_windows(RouteRow.AHEAD), 7)
	assert_eq(_boss_window(), RouteRow.BOSS_AHEAD)
	_finish_room()
	_show()
	assert_eq(_windows(RouteRow.WON), 1)
	assert_eq(_windows(RouteRow.HERE), 1)


func test_the_combo_is_shown_only_when_there_is_one() -> void:
	var rose: ComboRose = hud.get_node("Combo")
	assert_false(rose.visible)
	_slay(30)
	_show()
	assert_gt(run.fight.multiplier, 1)
	assert_true(rose.visible)
	assert_eq((rose.get_node("%Number") as Label).text, "×%d" % run.fight.multiplier)


func test_the_petals_go_out_as_the_combo_runs_out() -> void:
	var rose: ComboRose = hud.get_node("Combo")
	rose.show_combo(3, 1.0, Color.CYAN)
	assert_eq(rose.lit_petals, ComboRose.PETALS)
	rose.show_combo(3, 0.5, Color.CYAN)
	assert_eq(rose.lit_petals, ComboRose.PETALS / 2)
	rose.show_combo(3, 0.01, Color.CYAN)
	assert_eq(rose.lit_petals, 1, "the last one stays until the end")


func test_a_new_colour_of_the_combo_opens_a_ring_of_light() -> void:
	var rose: ComboRose = hud.get_node("Combo")
	var glow: CanvasItem = rose.get_node("Burst")
	rose.show_combo(2, 1.0, Color.CYAN)
	await wait_seconds(ComboRose.BURST_SECONDS + 0.1)
	rose.show_combo(3, 1.0, Color.CYAN)
	assert_false(glow.visible, "the same colour")
	rose.show_combo(4, 1.0, Color.VIOLET)
	assert_true(glow.visible)
	await wait_seconds(ComboRose.BURST_SECONDS + 0.1)
	assert_false(glow.visible)


func test_a_higher_combo_leaps_further() -> void:
	assert_gt(ComboRose.pop_scale(9), ComboRose.pop_scale(2))


func test_what_the_boss_loses_stays_pale_for_a_moment() -> void:
	var bar: BossBar = hud.get_node("Boss")
	run.skip_to_boss()
	run.add_enemy(1, EnemyCatalog.EMBER_GOLEM)
	run.tick(BossStages.CHANGE_SECONDS)
	_show()
	run.fight.damage_enemies([1], 200)
	_show()
	var trail: ProgressBar = bar.get_node("Trail")
	assert_gt(trail.value, bar.health.value)
	await wait_seconds(BossBar.TRAIL_DELAY + BossBar.TRAIL_SECONDS + 0.1)
	assert_almost_eq(trail.value, bar.health.value, 0.001)


func test_large_numbers_are_easy_to_read() -> void:
	var language := TranslationServer.get_locale()
	var label := CountLabel.new()
	add_child_autofree(label)
	TranslationServer.set_locale("tr")
	label.show_count(1234567)
	assert_eq(label.text, "1.234.567")
	TranslationServer.set_locale("en")
	await wait_process_frames(1)
	assert_eq(label.text, "1,234,567")
	label.show_count(40)
	assert_eq(label.text, "40")
	TranslationServer.set_locale(language)


func test_the_dash_shows_when_it_is_back() -> void:
	var seal: CooldownSeal = hud.get_node("Dash")
	hud.show_dash(0.0)
	assert_eq(seal.value, 0.0)
	assert_eq(seal.scale, Vector2.ONE)
	hud.show_dash(1.0)
	assert_eq(seal.value, 1.0)
	assert_gt(seal.scale.x, 1.0, "it gives a start")


func test_what_a_goal_opens_is_shown_for_a_moment() -> void:
	hud.show_unlocked(GoalCatalog.find(GoalCatalog.SLAYER))
	hud.show_unlocked(GoalCatalog.find(GoalCatalog.COMBO))
	var notices := hud.get_node("Unlocks").get_children()
	assert_eq(notices.size(), 2)
	var pictures := hud.get_node("Unlocks").find_children("*", "TextureRect", true, false)
	assert_eq((pictures[0] as TextureRect).texture, load("res://content/icons/hammer.png"))
	await wait_seconds(UnlockNotice.SECONDS + 0.5)
	assert_eq(hud.get_node("Unlocks").get_child_count(), 0)


func test_a_cursed_room_is_called_so_the_whole_time() -> void:
	var label: Label = hud.get_node("Curse")
	assert_false(label.visible)
	run._is_room_cursed = true
	_show()
	assert_true(label.visible)


func test_what_a_chest_held_is_shown(item: Item = use_parameters([ItemCatalog.find(ItemCatalog.ECHO), null])) -> void:
	hud.show_found(item)
	var picture: TextureRect = hud.get_node("Unlocks").find_children("*", "TextureRect", true, false)[0]
	assert_eq(picture.texture, ItemCard.picture_of(item.id if item else &"points"))


func test_the_level_is_always_in_sight() -> void:
	assert_eq((hud.get_node("%Level") as Label).text, tr("LEVEL_NUMBER") % 1)
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(),
		ChapterCatalog.first(), Difficulty.at(3))
	_show()
	assert_eq((hud.get_node("%Level") as Label).text, tr("LEVEL_NUMBER") % 3)


func test_the_level_does_not_cover_the_way() -> void:
	await wait_process_frames(2)
	var level: Label = hud.get_node("%Level")
	assert_false(level.get_global_rect().intersects((hud.get_node("%Route") as Control).get_global_rect()))


func _lesson(deed: Lesson.Deed, id: StringName, times := 1) -> Lesson:
	return Lesson.new(id, deed, times, 1)


func _shown(node: String) -> bool:
	return (hud.get_node(node) as CanvasItem).is_visible_in_tree()


func test_every_lesson_shows_the_key_of_its_deed(
	params: Array = use_parameters([
		[Lesson.Deed.MEET, &"walk", ["W", "A", "S", "D"]],
		[Lesson.Deed.DASH, &"dash", ["KEY_SPACE"]],
		[Lesson.Deed.FINISHER, &"strike", ["mouse_left"]],
		[Lesson.Deed.SLAY, &"dodge", ["KEY_SPACE"]],
		[Lesson.Deed.SECOND_MOVE, &"throw", ["mouse_right"]],
		[Lesson.Deed.SPECIAL, &"special", ["R"]],
	])
) -> void:
	Pointer._input(InputEventMouseMotion.new())
	var lesson := _lesson(params[0], params[1], 3)
	hud.show_lesson(lesson, 1)
	var prompt: LessonPrompt = hud.get_node("Lesson")
	assert_true(prompt.visible)
	assert_eq(prompt.keys.names, params[2])
	assert_eq(prompt.text.text, lesson.text_key)
	assert_eq([prompt.gems.amount, prompt.gems.available], [1, 3])


func test_a_lesson_that_is_passed_or_hidden_leaves() -> void:
	var prompt: LessonPrompt = hud.get_node("Lesson")
	hud.show_lesson(_lesson(Lesson.Deed.DASH, &"dash", 2), 1)
	hud.pass_lesson()
	assert_true(prompt.light.visible)
	hud.show_lesson(_lesson(Lesson.Deed.FINISHER, &"strike"), 0)
	hud.hide_lesson()
	await wait_seconds(LessonPrompt.SHINE_SECONDS + LessonPrompt.SLIDE_SECONDS + 0.2)
	assert_false(prompt.visible)


func test_a_new_player_sees_only_what_is_already_taught() -> void:
	hud.is_teaching = true
	_show()
	for node: String in ["ScoreRow", "Purse", "%Level", "%Route", "Throw", "Special"]:
		assert_false(_shown(node), node)
	for node: String in ["Hearts", "Dash"]:
		assert_true(_shown(node), node)
	hud.show_lesson(_lesson(Lesson.Deed.SECOND_MOVE, &"throw"), 0)
	_show()
	assert_true(_shown("Throw"))
	assert_false(_shown("Special"))
	hud.show_lesson(_lesson(Lesson.Deed.SPECIAL, &"special"), 0)
	hud.hide_lesson()
	_show()
	assert_true(_shown("Throw"), "what is known stays")
	assert_true(_shown("Special"))


func test_every_seal_is_there_against_the_boss() -> void:
	hud.is_teaching = true
	run.skip_to_boss()
	_show()
	assert_true(_shown("Throw"))
	assert_true(_shown("Special"))


func test_everything_is_there_when_nobody_is_taught() -> void:
	hud.is_teaching = true
	_show()
	hud.is_teaching = false
	_show()
	for node: String in ["ScoreRow", "Purse", "%Level", "%Route", "Throw", "Special"]:
		assert_true(_shown(node), node)


func test_a_lesson_hangs_below_the_life_of_the_boss() -> void:
	run.skip_to_boss()
	run.add_enemy(1, EnemyCatalog.EMBER_GOLEM)
	_show()
	hud.show_lesson(_lesson(Lesson.Deed.DASH, &"dash"), 0)
	await wait_seconds(LessonPrompt.SLIDE_SECONDS + 0.1)
	var prompt: LessonPrompt = hud.get_node("Lesson")
	var bar: Control = hud.get_node("Boss")
	# The first links of its chains are above it.
	assert_gte(prompt.position.y - LessonPrompt.REST, bar.get_global_rect().end.y - 10.0)


func _own(ids: Array[StringName]) -> void:
	for id in ids:
		run.inventory.add(ItemCatalog.find(id))


func _powers() -> Array[Node]:
	return hud.get_node("Powers").get_children()


func test_owned_powers_stand_at_the_edge_in_the_order_they_came() -> void:
	assert_eq(_powers().size(), 0)
	_own([ItemCatalog.ECHO, ItemCatalog.WIND_BOOTS])
	_show()
	_show()
	assert_eq(_powers().size(), 2)
	assert_eq((_powers()[0].get_node("Icon") as TextureRect).texture, ItemCard.picture_of(ItemCatalog.ECHO))


func test_a_power_flares_up_when_it_works_and_calms_down() -> void:
	_own([ItemCatalog.ECHO, ItemCatalog.WIND_BOOTS])
	_show()
	hud.show_power_at_work(ItemCatalog.ECHO)
	var glow: CanvasItem = _powers()[0].get_node("Glow")
	assert_gt(glow.modulate.a, 0.5)
	assert_eq((_powers()[1].get_node("Glow") as CanvasItem).modulate.a, 0.0, "the other one rests")
	await wait_seconds(PowerSeal.FLARE_SECONDS + 0.1)
	assert_almost_eq(glow.modulate.a, 0.0, 0.01)


func test_even_all_powers_leave_the_middle_free() -> void:
	for item in ItemCatalog.all():
		run.inventory.add(item)
	for boon in BoonCatalog.rare():
		run.boons.add(boon)
	_show()
	await wait_process_frames(2)
	for power: Control in _powers():
		var place := power.get_global_rect()
		assert_lt(place.end.x, 480.0)
		assert_lt(place.end.y, 700.0)
		assert_false(place.intersects((hud.get_node("Curse") as Control).get_global_rect()))


func test_boons_stand_beside_the_items() -> void:
	_own([ItemCatalog.ECHO])
	run.boons.add(BoonCatalog.find(&"dash_fire"))
	_show()
	_show()
	assert_eq(_powers().size(), 2)
	var glow: CanvasItem = _powers()[1].get_node("Glow")
	assert_almost_eq(glow.modulate.a, PowerSeal.BOON_GLOW, 0.01, "a gift never stops glowing")
	hud.show_power_at_work(&"dash_fire")
	assert_almost_eq(glow.modulate.a, 1.0, 0.01)


func test_only_a_weapon_that_reloads_shows_its_shots() -> void:
	var shots: ShotRing = hud.get_node("Shots")
	assert_false(shots.visible)
	hud.show_shots(6, 6, false)
	assert_true(shots.visible)
	assert_eq(shots.lights.size(), 6)


func test_a_light_goes_out_with_every_shot() -> void:
	var shots: ShotRing = hud.get_node("Shots")
	hud.show_shots(6, 6, false)
	hud.show_shots(6, 4, false)
	await wait_seconds(ShotRing.SPEND_SECONDS + 0.1)
	var lit := shots.lights.map(func(light: TextureRect) -> bool: return light.modulate.is_equal_approx(ShotRing.LIT))
	assert_eq(lit, [true, true, true, true, false, false])


func test_reloading_is_said_and_ends_with_every_light() -> void:
	var shots: ShotRing = hud.get_node("Shots")
	hud.show_shots(6, 0, false)
	hud.show_shots(6, 0, true)
	assert_true(shots._reloading.visible)
	hud.show_shots(6, 6, false)
	assert_false(shots._reloading.visible)
	await wait_seconds(ShotRing.SPEND_SECONDS + 0.1)
	for light in shots.lights:
		assert_almost_eq(light.modulate.r, ShotRing.LIT.r, 0.02)


func test_the_shots_cover_no_seal() -> void:
	hud.show_shots(6, 6, true)
	await wait_process_frames(2)
	for light in (hud.get_node("Shots") as ShotRing).lights:
		var middle := light.global_position + light.size.rotated(light.rotation) / 2.0
		for seal: String in ["Dash", "Special"]:
			var rect := (hud.get_node(seal) as Control).get_global_rect()
			assert_gt(middle.distance_to(rect.get_center()), rect.size.x / 2.0 + 15.0, seal)


func test_dash_and_second_move_stand_the_same_way_beside_the_special() -> void:
	await wait_process_frames(2)
	var middle := (hud.get_node("Special") as Control).get_global_rect().get_center()
	var dash := (hud.get_node("Dash") as Control).get_global_rect().get_center()
	var second := (hud.get_node("Throw") as Control).get_global_rect().get_center()
	assert_almost_eq(middle.x - dash.x, second.x - middle.x, 1.0)
	assert_gt(second.x, middle.x)
	assert_almost_eq(dash.y, second.y, 1.0)
	assert_eq((hud.get_node("Shots") as Control).get_global_rect().get_center(), second, "its lights go with it")


func test_whoever_rises_again_learns_which_candle_did_it() -> void:
	var notice: Label = hud.get_node("Notice")
	hud.show_return()
	assert_eq(notice.text, "CANDLE_BREATH_WORKED")
	assert_ne(tr(notice.text), notice.text)
	await wait_seconds(RunHud.NOTICE_SECONDS)
	assert_gt(notice.modulate.a, 0.3, "there is time to read it")


func test_the_keys_under_the_seals_follow_the_device() -> void:
	var names := func() -> Array:
		return ["Dash", "Special", "Throw"].map(
			func(seal: String) -> String: return (hud.get_node(seal + "/Key") as KeyPicture).names[0])
	Pointer._input(InputEventMouseMotion.new())
	assert_eq(names.call(), ["KEY_SPACE", "R", "mouse_right"])
	Pointer._input(InputEventJoypadButton.new())
	assert_eq(names.call(), ["A", "RB", "Y"])
	await wait_process_frames(2)
	for seal: String in ["Dash", "Special", "Throw"]:
		var key: SealKey = hud.get_node(seal + "/Key")
		assert_lt(key.keys[0].size.y, 40.0, "small enough for its place")
		assert_lte(key.get_global_rect().end.y, get_viewport().get_visible_rect().end.y, seal)
	Pointer._input(InputEventMouseMotion.new())
	assert_eq(names.call(), ["KEY_SPACE", "R", "mouse_right"])
