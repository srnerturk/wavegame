class_name Keepsake
extends RefCounted
## The words and the colour of whatever the player can win: an item, a weapon, a light boon, a part of the pistol
## or a look of the knight.

const ELEMENT_HUES: Dictionary[Boon.Element, StringName] = {
	Boon.Element.FIRE: &"gold",
	Boon.Element.ICE: &"ice",
	Boon.Element.SPARK: &"violet",
}
## Of a rare boon and of a look. Whatever is not here shines gold.
const HUES: Dictionary[StringName, StringName] = {
	BoonCatalog.STILL_SNOW: &"ice",
	BoonCatalog.SHADOW_STEP: &"violet",
	&"look_ember": &"ember",
	&"look_frost": &"ice",
	&"look_ink": &"ice",
	&"look_marble": &"violet",
}
## The light that goes with a hue.
const LIGHTS: Dictionary[StringName, Color] = {
	&"ice": Color(0.55, 0.85, 1.0),
	&"ember": Color(1.0, 0.82, 0.45),
	&"rose": Color(1.0, 0.6, 0.75),
	&"violet": Color(0.78, 0.6, 1.0),
	&"gold": Color(1.0, 0.86, 0.5),
}
## Progress knows the armour that needs no winning by an empty name.
const USUAL_LOOK := &""
const USUAL_PICTURE := &"look_usual"


static func name_key(id: StringName) -> String:
	if id == USUAL_LOOK:
		return "LOOK_USUAL"
	return _prefix(id) + String(id).to_upper()


static func picture_of(id: StringName) -> Texture2D:
	return ItemCard.picture_of(USUAL_PICTURE if id == USUAL_LOOK else id)


static func effect_key(id: StringName) -> String:
	if BoonCatalog.find(id) or ItemCatalog.find(id):
		return name_key(id) + "_EFFECT"
	match LevelRewards.kind_of(id):
		LevelRewards.Kind.PART:
			return "PART_EFFECT"
		LevelRewards.Kind.LOOK:
			return "LOOK_EFFECT"
	return name_key(id) + "_STYLE"


static func hue_of(id: StringName) -> StringName:
	var boon := BoonCatalog.find(id)
	if boon and not boon.is_rare:
		return ELEMENT_HUES[boon.element]
	return HUES.get(id, ItemCard.HUES.get(id, &"gold"))


static func light_of(id: StringName) -> Color:
	return LIGHTS[hue_of(id)]


## The names of looks already begin with their kind.
static func _prefix(id: StringName) -> String:
	if BoonCatalog.find(id):
		return "BOON_"
	match LevelRewards.kind_of(id):
		LevelRewards.Kind.ITEM:
			return "ITEM_"
		LevelRewards.Kind.PART:
			return "PART_"
		LevelRewards.Kind.LOOK:
			return ""
	return "SWORD_"
