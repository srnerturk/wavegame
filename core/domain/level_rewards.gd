class_name LevelRewards
## What beating a level of a chapter for the first time opens for good.

enum Kind { ITEM, WEAPON, BOON, PART, LOOK }

## Opens once all of its parts are found.
const PISTOL := &"antique_pistol"
const PARTS: Array[StringName] = [&"pistol_barrel", &"pistol_lock", &"pistol_grip", &"pistol_powder"]
const RARE_BOONS: Array[StringName] = [&"ember_heart", &"still_snow", &"shadow_step", &"crown_light"]

## From the first level on.
const _BY_CHAPTER: Dictionary[StringName, Array] = {
	ChapterCatalog.FADING_CATHEDRAL: [
		ItemCatalog.ECHO, RARE_BOONS[0], PARTS[0], ItemCatalog.GOLEM_HEART, &"look_ember"],
	ChapterCatalog.FROZEN_RAMPARTS: [
		GoalCatalog.WHIP, RARE_BOONS[1], PARTS[1], ItemCatalog.WOLF_FANG, &"look_frost"],
	ChapterCatalog.SUNKEN_LIBRARY: [
		ItemCatalog.SCRIBE_QUILL, RARE_BOONS[2], PARTS[2], ItemCatalog.TWIN_SHADOW, &"look_ink"],
	ChapterCatalog.BROKEN_PALACE: [
		ItemCatalog.CRACKED_CROWN, RARE_BOONS[3], PARTS[3], ItemCatalog.KINGS_SEAL, &"look_marble"],
}


## Empty for what is not a level of a chapter.
static func of(chapter: StringName, level: int) -> StringName:
	var rewards: Array = _BY_CHAPTER.get(chapter, [])
	return rewards[level - 1] if level in range(1, rewards.size() + 1) else &""


## The chapter that brings this reward. Empty for what no level opens.
static func chapter_of(reward: StringName) -> StringName:
	for chapter in _BY_CHAPTER:
		if reward in _BY_CHAPTER[chapter]:
			return chapter
	return &""


static func level_of(reward: StringName) -> int:
	return _BY_CHAPTER[chapter_of(reward)].find(reward) + 1


static func kind_of(reward: StringName) -> Kind:
	if reward in PARTS:
		return Kind.PART
	if reward in RARE_BOONS:
		return Kind.BOON
	if reward.begins_with("look_"):
		return Kind.LOOK
	return Kind.ITEM if ItemCatalog.find(reward) else Kind.WEAPON
