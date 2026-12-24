extends GutTest
## Every screen fits on a full HD picture, whatever it has to show.

const SCREEN := Vector2(1920, 1080)

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new([3, 5, 8, 1]))


func _add(path: String) -> CanvasLayer:
	var screen: CanvasLayer = load(path).instantiate()
	add_child_autofree(screen)
	return screen


## On a picture of exactly this size, whatever the size of the test's own window.
func _add_to_picture(path: String) -> CanvasLayer:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	var screen: CanvasLayer = load(path).instantiate()
	picture.add_child(screen)
	return screen


func _assert_fits(screen: CanvasLayer) -> void:
	await wait_process_frames(3)
	var needed := (screen.get_node("Center") as Control).get_combined_minimum_size()
	assert_lte(needed.x, SCREEN.x - 80.0)
	assert_lte(needed.y, SCREEN.y - 20.0)


func test_the_shop_fits() -> void:
	var screen: ShopScreen = _add("res://game/shop/shop_screen.tscn")
	screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([2, 7]), 1.5), run.wallet)
	await _assert_fits(screen)


func _assert_centred(screen: CanvasLayer) -> void:
	var column: Control = screen.get_node("Center/Column")
	var middle := column.get_global_rect().get_center()
	assert_almost_eq(middle, screen.get_viewport().get_visible_rect().get_center(), Vector2.ONE * 2.0)
	var cards: Control = screen.get_node("%Cards")
	assert_almost_eq(cards.get_global_rect().get_center().x, middle.x, 2.0)
	var first: Control = cards.get_child(0)
	var last: Control = cards.get_child(-1)
	assert_almost_eq(
		(first.get_global_rect().position.x + last.get_global_rect().end.x) / 2.0, middle.x, 2.0)


func test_the_shop_stays_in_the_middle_on_every_visit() -> void:
	var screen: ShopScreen = _add_to_picture("res://game/shop/shop_screen.tscn")
	for visit in 3:
		screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([visit, 7]), 1.5), run.wallet)
		await wait_process_frames(3)
		_assert_centred(screen)
		screen.hide()
		await wait_process_frames(3)


func test_the_reward_stays_in_the_middle_on_every_visit() -> void:
	var screen: RewardScreen = _add_to_picture("res://game/shop/reward_screen.tscn")
	for visit in 3:
		screen.open(Reward.new(run.wallet, run.inventory, ScriptedRandom.new([visit, 6])))
		await wait_process_frames(3)
		_assert_centred(screen)
		screen._on_card_pressed(0)
		await wait_process_frames(3)


func test_the_reward_fits() -> void:
	var screen: RewardScreen = _add("res://game/shop/reward_screen.tscn")
	screen.open(Reward.new(run.wallet, run.inventory, ScriptedRandom.new([4, 6])))
	await _assert_fits(screen)


func test_the_swords_fit() -> void:
	var screen: SwordSelectScreen = _add("res://game/swords/sword_select_screen.tscn")
	screen.open(Run.SWORDS)
	await _assert_fits(screen)


func test_the_end_shows_a_picture_of_every_item() -> void:
	for item in ItemCatalog.all():
		run.inventory.add(item)
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run)
	await _assert_fits(screen)
	var pictures := (screen.get_node("%Items") as Control).get_children().map(
		func(picture: TextureRect) -> Texture2D: return picture.texture)
	assert_eq(pictures.size(), ItemCatalog.all().size())
	assert_does_not_have(pictures, null)


func test_a_run_without_items_leaves_no_gap() -> void:
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run)
	assert_false((screen.get_node("%Items") as Control).visible)
