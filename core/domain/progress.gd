class_name Progress
extends RefCounted
## What the player has achieved over all runs.

const LOOKS: Array[StringName] = [
	&"look_ember", &"look_frost", &"look_ink", &"look_marble", &"look_dawn", &"look_candle"]

var best_score: int:
	get:
		return _best_score

## How far each goal has come, by its id.
var tallies: Dictionary[StringName, int]:
	get:
		return _tallies

var seen_scenes: Array[StringName]:
	get:
		return _seen_scenes

## The level after the highest beaten one in each chapter, by its id, even after the last level.
## Chapters without a beaten level are missing.
var open_levels: Dictionary[StringName, int]:
	get:
		return _open_levels

## How the knight is dressed. Empty for his usual armour.
var look: StringName:
	get:
		return _look

## What is left to light candles with.
var wax: int:
	get:
		return _wax

## The lasting candles that burn.
var strengths: Strengths:
	get:
		return _strengths

var parts_found: Array[StringName]:
	get:
		return LevelRewards.PARTS.filter(is_unlocked)

## Every chapter that was won brought one.
var sun_pieces: int:
	get:
		return _open_levels.size()

## Whether nothing shows that this player has ever fought. The candle maker's first words are part of the
## prologue, so whoever left it after them still needs it.
var needs_prologue: bool:
	get:
		return (
			_tallies.is_empty() and _open_levels.is_empty()
			and _seen_scenes.all(func(scene: StringName) -> bool: return scene == TalkCatalog.introduction().id))

var _best_score: int
var _tallies: Dictionary[StringName, int]
var _seen_scenes: Array[StringName]
var _open_levels: Dictionary[StringName, int]
var _look: StringName
var _wax: int
var _strengths: Strengths


func _init(
	p_best_score := 0, p_tallies: Dictionary[StringName, int] = {}, p_seen_scenes: Array[StringName] = [],
	p_open_levels: Dictionary[StringName, int] = {}, p_look := &"", p_wax := 0,
	p_strengths := Strengths.new()
) -> void:
	_best_score = p_best_score
	_tallies = p_tallies
	_seen_scenes = p_seen_scenes
	_open_levels = p_open_levels
	_look = p_look
	_wax = p_wax
	_strengths = p_strengths


## Everything open, for trying things out.
static func complete() -> Progress:
	var progress := Progress.new()
	for goal in GoalCatalog.all():
		progress.advance(goal, goal.target)
	progress.remember_seen(Story.PROLOGUE)
	for scene in Story.SCENES:
		progress.remember_seen(scene)
	for chapter in ChapterCatalog.all():
		progress.beat_level(chapter, Difficulty.HIGHEST)
	for strength in StrengthCatalog.all():
		for price in strength.prices:
			progress.strengths.light(strength.id)
	return progress


func tally_of(goal: Goal) -> int:
	return _tallies.get(goal.id, 0)


func is_reached(goal: Goal) -> bool:
	return tally_of(goal) >= goal.target


func is_unlocked(content_id: StringName) -> bool:
	if content_id == LevelRewards.PISTOL:
		return LevelRewards.PARTS.all(is_unlocked)
	var chapter := LevelRewards.chapter_of(content_id)
	if not chapter.is_empty():
		return beaten_level(ChapterCatalog.find(chapter)) >= LevelRewards.level_of(content_id)
	var goal := GoalCatalog.opening(content_id)
	return goal == null or is_reached(goal)


func is_open(chapter: Chapter) -> bool:
	if not chapter.opened_after.is_empty():
		return open_level(ChapterCatalog.find(chapter.opened_after)) > 1
	return chapter.opened_by.is_empty() or is_reached(GoalCatalog.find(chapter.opened_by))


## The highest one that can be played.
func open_level(chapter: Chapter) -> int:
	return mini(beaten_level(chapter) + 1, Difficulty.HIGHEST)


## 0 before the first victory. Whoever slew the boss before there were levels has beaten the first one.
func beaten_level(chapter: Chapter) -> int:
	var has_won := not chapter.victory_goal.is_empty() and is_reached(GoalCatalog.find(chapter.victory_goal))
	return maxi(1 if has_won else 0, _open_levels.get(chapter.id, 1) - 1)


## Returns whether this opened another one.
func beat_level(chapter: Chapter, level: int) -> bool:
	if level <= beaten_level(chapter):
		return false
	_open_levels[chapter.id] = level + 1
	return level < Difficulty.HIGHEST


## The usual one first.
func open_looks() -> Array[StringName]:
	var looks: Array[StringName] = [&""]
	looks.append_array(LOOKS.filter(is_unlocked))
	return looks


## Returns whether the knight owns it.
func wear(p_look: StringName) -> bool:
	if p_look not in open_looks():
		return false
	_look = p_look
	return true


func earn_wax(amount: int) -> void:
	_wax += amount


## The next step of a lasting candle. Returns whether there was one, and enough wax for it.
func light(strength_id: StringName) -> bool:
	var price := _strengths.next_price_of(strength_id)
	if price == 0 or price > _wax:
		return false
	_wax -= price
	_strengths.light(strength_id)
	return true


func unlocked_items() -> Array[Item]:
	return ItemCatalog.all().filter(func(item: Item) -> bool: return is_unlocked(item.id))


func unlocked_boons() -> Array[Boon]:
	return BoonCatalog.all().filter(func(boon: Boon) -> bool: return is_unlocked(boon.id))


func has_seen(scene: StringName) -> bool:
	return scene in _seen_scenes


func remember_seen(scene: StringName) -> void:
	if not has_seen(scene):
		_seen_scenes.append(scene)


## Lifetime goals add the amount, the others keep the best. Returns whether this reached the goal.
func advance(goal: Goal, amount: int) -> bool:
	var was_reached := is_reached(goal)
	var tally := tally_of(goal)
	_tallies[goal.id] = tally + amount if goal.is_lifetime else maxi(tally, amount)
	return is_reached(goal) and not was_reached


## Returns whether it is a new best.
func offer_score(score: int) -> bool:
	var is_best := score > _best_score
	_best_score = maxi(_best_score, score)
	return is_best


## The goals still open, the ones closest to their target first. Those that can only be reached in another
## chapter than this one come last. What a level opens is promised by its chapter, so its goal is left out.
func nearest_goals(count: int, chapter := &"") -> Array[Goal]:
	var goals := GoalCatalog.all()
	var open: Array[Goal] = goals.filter(func(goal: Goal) -> bool:
		return not is_reached(goal) and LevelRewards.chapter_of(goal.unlocks).is_empty())
	var is_elsewhere := func(goal: Goal) -> bool:
		return not chapter.is_empty() and not goal.chapter.is_empty() and goal.chapter != chapter
	open.sort_custom(func(a: Goal, b: Goal) -> bool:
		if is_elsewhere.call(a) != is_elsewhere.call(b):
			return is_elsewhere.call(b)
		var gap := _ratio(a) - _ratio(b)
		return goals.find(a) < goals.find(b) if is_zero_approx(gap) else gap > 0.0)
	return open.slice(0, count)


func _ratio(goal: Goal) -> float:
	return float(tally_of(goal)) / goal.target
