class_name CriticalLight
extends RefCounted
## The chance that a swing bursts into light, and what it does then. Only the player's own swings can.

const USUAL_PERCENT := 5
const SHARP_PERCENT := 10
## What the highest combo adds. A lower one adds its share.
const RISING_PERCENT := 20
const MOST_PERCENT := 35
const POWER := 2.0
const BLAST_RADIUS := 1.6
const BLAST_DAMAGE := 8
## Of the area, not of the radius: that would be far more.
const GLARE_FACTOR := 1.5
const BLIND_SPOT_SECONDS := 2.0

var blast_radius: float:
	get:
		return BLAST_RADIUS * (sqrt(GLARE_FACTOR) if _inventory.has(ItemCatalog.GLARE) else 1.0)

var _inventory: Inventory
var _dice: RandomSource
## While this lasts, the next swing is critical for sure.
var _sure_seconds := 0.0


func _init(inventory: Inventory, dice: RandomSource) -> void:
	_inventory = inventory
	_dice = dice


func percent(multiplier: int) -> int:
	var chance := USUAL_PERCENT
	if _inventory.has(ItemCatalog.SHARP_LIGHT):
		chance += SHARP_PERCENT
	if _inventory.has(ItemCatalog.RISING_LIGHT):
		chance += roundi(remap(multiplier, 1.0, Combo.MAX_MULTIPLIER, 0.0, RISING_PERCENT))
	return mini(chance, MOST_PERCENT)


## Rolls the dice for one swing.
func strikes(multiplier: int) -> bool:
	if _sure_seconds > 0.0:
		_sure_seconds = 0.0
		return true
	return _dice.pick_index(100) < percent(multiplier)


func dash_began() -> void:
	if _inventory.has(ItemCatalog.BLIND_SPOT):
		_sure_seconds = BLIND_SPOT_SECONDS


func tick(delta: float) -> void:
	_sure_seconds = maxf(0.0, _sure_seconds - delta)
