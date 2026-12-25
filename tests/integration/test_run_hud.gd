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
