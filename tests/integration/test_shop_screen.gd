extends GutTest
## The shop tells what was bought.

var run: RunSession
var screen: ShopScreen


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new([3, 5, 8, 1]))
	screen = load("res://game/shop/shop_screen.tscn").instantiate()
	add_child_autofree(screen)
	watch_signals(screen)


func _open(points: int) -> void:
	run.wallet.earn(points)
	screen.open(
		Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([2, 7]), 1.5), run.wallet)


func _press(card_index: int) -> void:
	(screen.get_node("%Cards").get_child(card_index) as ItemCard).pressed.emit()


func test_an_item_changes_hands() -> void:
	_open(100000)
	_press(0)
	assert_signal_emit_count(screen, "item_bought", 1)
	assert_signal_not_emitted(screen, "heart_bought")


func test_a_heart_is_told_apart() -> void:
	run.hearts.take_hit()
	_open(100000)
	_press(-1)
	assert_signal_emit_count(screen, "heart_bought", 1)
	assert_signal_not_emitted(screen, "item_bought")


func test_nothing_is_bought_without_points() -> void:
	_open(0)
	_press(0)
	_press(-1)
	assert_signal_not_emitted(screen, "item_bought")
	assert_signal_not_emitted(screen, "heart_bought")
