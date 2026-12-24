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


func test_a_reroll_shows_new_cards_and_its_next_price() -> void:
	_open(100000)
	var before := (screen.get_node("%Cards").get_child(0) as ItemCard)._name.text
	var reroll: Button = screen.get_node("%Reroll")
	assert_string_contains(reroll.text, "500")
	reroll.pressed.emit()
	assert_ne((screen.get_node("%Cards").get_child(0) as ItemCard)._name.text, before)
	assert_eq(screen.get_node("%Cards").get_child_count(), 5)
	assert_string_contains(reroll.text, "1000")
	assert_signal_emit_count(screen, "rerolled", 1)


func test_a_reroll_needs_gold() -> void:
	_open(0)
	assert_true((screen.get_node("%Reroll") as Button).disabled)


func test_an_offer_tells_how_it_reacts_with_the_learned_spell() -> void:
	var seed_only: Array[Item] = [ItemCatalog.find(ItemCatalog.EMBER_SEED)]
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	var shop := Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new(), 1.0, seed_only)
	screen.open(shop, run.wallet, false, Spell.find(Spell.ICE_WAVE))
	var card: ItemCard = screen.get_node("%Cards").get_child(0)
	assert_eq(card.get_node("%Effect").text, "ITEM_EMBER_SEED_WITH_ICE_WAVE")
