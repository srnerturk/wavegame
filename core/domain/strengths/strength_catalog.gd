class_name StrengthCatalog
## Every lasting candle of the candle maker.

const HEART := &"candle_heart"
const BLADE := &"candle_blade"
const BREATH := &"candle_breath"
const PURSE := &"candle_purse"
const SUN := &"candle_sun"
const WIND := &"candle_wind"

static var _strengths: Array[Strength] = [
	Strength.new(HEART, [30, 70]),
	Strength.new(BLADE, [15, 25, 40, 60]),
	Strength.new(BREATH, [80]),
	Strength.new(PURSE, [10, 20, 30]),
	Strength.new(SUN, [20, 40]),
	Strength.new(WIND, [15, 30, 45]),
]


static func all() -> Array[Strength]:
	return _strengths


static func find(id: StringName) -> Strength:
	return _strengths[_strengths.find_custom(func(strength: Strength) -> bool: return strength.id == id)]
