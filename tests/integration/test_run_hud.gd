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
