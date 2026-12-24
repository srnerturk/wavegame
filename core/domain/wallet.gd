class_name Wallet
extends RefCounted
## Points that can still be spent. Spending never touches the run's score.

var balance: int:
	get:
		return _balance

var _balance := 0


func earn(points: int) -> void:
	_balance += points


func try_spend(price: int) -> bool:
	if price > _balance:
		return false
	_balance -= price
	return true
