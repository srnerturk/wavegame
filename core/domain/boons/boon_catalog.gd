class_name BoonCatalog
extends RefCounted
## Every boon the game knows.

## Whoever dies burning bursts.
const EMBER_HEART := &"ember_heart"
## A dash at the last moment slows everybody around.
const STILL_SNOW := &"still_snow"
## Whoever slays right after a dash can dash again at once.
const SHADOW_STEP := &"shadow_step"
## A special attack that slays many begins to fill up again by itself.
const CROWN_LIGHT := &"crown_light"

const STILL_SNOW_REACH := 5.0
const CROWN_LIGHT_KILLS := 5
const CROWN_LIGHT_SHARE := 0.25


static func all() -> Array[Boon]:
	return basic() + rare()


## One for every move and element.
static func basic() -> Array[Boon]:
	return [
		Boon.new(&"finisher_fire", Boon.Move.FINISHER, Boon.Element.FIRE),
		Boon.new(&"finisher_ice", Boon.Move.FINISHER, Boon.Element.ICE),
		Boon.new(&"finisher_spark", Boon.Move.FINISHER, Boon.Element.SPARK),
		Boon.new(&"dash_fire", Boon.Move.DASH, Boon.Element.FIRE),
		Boon.new(&"dash_ice", Boon.Move.DASH, Boon.Element.ICE),
		Boon.new(&"dash_spark", Boon.Move.DASH, Boon.Element.SPARK),
		Boon.new(&"throw_fire", Boon.Move.THROW, Boon.Element.FIRE),
		Boon.new(&"throw_ice", Boon.Move.THROW, Boon.Element.ICE),
		Boon.new(&"throw_spark", Boon.Move.THROW, Boon.Element.SPARK),
		Boon.new(&"special_fire", Boon.Move.SPECIAL, Boon.Element.FIRE),
		Boon.new(&"special_ice", Boon.Move.SPECIAL, Boon.Element.ICE),
		Boon.new(&"special_spark", Boon.Move.SPECIAL, Boon.Element.SPARK),
	]


static func rare() -> Array[Boon]:
	return [
		Boon.new(EMBER_HEART),
		Boon.new(STILL_SNOW),
		Boon.new(SHADOW_STEP),
		Boon.new(CROWN_LIGHT),
	]


static func find(id: StringName) -> Boon:
	for boon in all():
		if boon.id == id:
			return boon
	return null
