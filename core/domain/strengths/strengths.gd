class_name Strengths
extends RefCounted
## The lasting candles that burn, and what they give in every run.

const POWER_PER_STEP := 0.05
const GOLD_PER_STEP := 300
const SPECIAL_PER_STEP := 0.25
const COOLDOWN_PER_STEP := 0.07
## With so many the knight rises again.
const HEARTS_ON_RETURN := 2

## How many steps of each are lit. Those that never burned are missing.
var steps: Dictionary[StringName, int]:
	get:
		return _steps

var extra_hearts: int:
	get:
		return step_of(StrengthCatalog.HEART)

## Multiplies the damage of beams.
var beam_power: float:
	get:
		return 1.0 + POWER_PER_STEP * step_of(StrengthCatalog.BLADE)

## Whether the first death of a run is not the last one.
var returns_once: bool:
	get:
		return step_of(StrengthCatalog.BREATH) > 0

## What the purse holds when a run begins.
var gold: int:
	get:
		return GOLD_PER_STEP * step_of(StrengthCatalog.PURSE)

## How full the special is when a run begins.
var special_share: float:
	get:
		return SPECIAL_PER_STEP * step_of(StrengthCatalog.SUN)

## How long dash and second move take to return, compared to the usual time.
var cooldown_factor: float:
	get:
		return 1.0 - COOLDOWN_PER_STEP * step_of(StrengthCatalog.WIND)

var _steps: Dictionary[StringName, int]


func _init(p_steps: Dictionary[StringName, int] = {}) -> void:
	_steps = p_steps


func step_of(id: StringName) -> int:
	return _steps.get(id, 0)


## 0 when every step is lit.
func next_price_of(id: StringName) -> int:
	var prices := StrengthCatalog.find(id).prices
	return prices[step_of(id)] if step_of(id) < prices.size() else 0


func light(id: StringName) -> void:
	_steps[id] = step_of(id) + 1
