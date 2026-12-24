extends GutTest


func test_spending_lowers_the_balance() -> void:
	var wallet := Wallet.new()
	wallet.earn(500)
	assert_true(wallet.try_spend(500))
	assert_eq(wallet.balance, 0)


func test_an_unaffordable_price_changes_nothing() -> void:
	var wallet := Wallet.new()
	wallet.earn(499)
	assert_false(wallet.try_spend(500))
	assert_eq(wallet.balance, 499)
