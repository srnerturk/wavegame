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
	assert_eq(_hearts(HeartsHud.RUBY), RunSession.HEARTS)


func test_a_lost_heart_leaves_its_cracked_setting() -> void:
	run.player_was_hit()
	_show()
	assert_eq(_hearts(HeartsHud.RUBY), RunSession.HEARTS - 1)
	assert_eq(_hearts(HeartsHud.LOST), 1)


func test_an_item_can_take_a_heart_away_for_good() -> void:
	run.hearts.lower_maximum()
	_show()
	assert_eq(_hearts(HeartsHud.RUBY) + _hearts(HeartsHud.LOST), RunSession.HEARTS - 1)


func test_the_seal_lights_up_as_enemies_fall() -> void:
	var seal: SpecialSeal = hud.get_node("Special")
	assert_eq(seal.value, 0.0)
	_slay(5)
	_show()
	assert_almost_eq(seal.value, run.special_ratio, 0.01)
	assert_gt(seal.value, 0.0)


func test_the_key_is_shown_only_when_the_special_is_ready() -> void:
	var hint: Label = hud.get_node("SpecialHint")
	assert_false(hint.visible)
	_slay(SpecialCharge.KILLS_NEEDED)
	_show()
	assert_true(hint.visible)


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
	assert_eq((hud.get_node("Room") as Label).text, "")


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


func test_controls_are_explained_only_in_the_first_room() -> void:
	var help: Label = hud.get_node("Help")
	assert_true(help.visible)
	_slay(200)
	while run.state == RunSession.State.FIGHTING:
		run.tick(30.0)
		_slay(100)
	run.enter_door()
	_show()
	assert_eq(run.room_number, 2)
	assert_false(help.visible)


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
	var label: Label = hud.get_node("Room")
	var plain := label.text
	run._is_room_cursed = true
	_show()
	assert_ne(label.text, plain)
	assert_string_contains(label.text, tr("CURSED"))


func test_what_a_chest_held_is_shown(item: Item = use_parameters([ItemCatalog.find(ItemCatalog.ECHO), null])) -> void:
	hud.show_found(item)
	var picture: TextureRect = hud.get_node("Unlocks").find_children("*", "TextureRect", true, false)[0]
	assert_eq(picture.texture, ItemCard.picture_of(item.id if item else &"points"))
