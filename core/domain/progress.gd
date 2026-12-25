class_name Progress
extends RefCounted
## What the player has achieved over all runs.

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

## The highest level open in each chapter, by its id. Chapters without a beaten level are missing.
var open_levels: Dictionary[StringName, int]:
	get:
		return _open_levels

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


func _init(
	p_best_score := 0, p_tallies: Dictionary[StringName, int] = {}, p_seen_scenes: Array[StringName] = [],
	p_open_levels: Dictionary[StringName, int] = {}
) -> void:
	_best_score = p_best_score
	_tallies = p_tallies
	_seen_scenes = p_seen_scenes
	_open_levels = p_open_levels


## Everything open, for trying things out.
static func complete() -> Progress:
	var progress := Progress.new()
	for goal in GoalCatalog.all():
		progress.advance(goal, goal.target)
	progress.remember_seen(Story.PROLOGUE)
	progress.remember_seen(Story.SPELL_KEY_SHOWN)
	for scene in Story.SCENES:
		progress.remember_seen(scene)
	for chapter in ChapterCatalog.all():
		progress.beat_level(chapter, Difficulty.HIGHEST - 1)
	return progress


func tally_of(goal: Goal) -> int:
	return _tallies.get(goal.id, 0)


func is_reached(goal: Goal) -> bool:
	return tally_of(goal) >= goal.target


func is_unlocked(content_id: StringName) -> bool:
	var goal := GoalCatalog.opening(content_id)
	return goal == null or is_reached(goal)


func is_open(chapter: Chapter) -> bool:
	if not chapter.opened_after.is_empty():
		return open_level(ChapterCatalog.find(chapter.opened_after)) > 1
	return chapter.opened_by.is_empty() or is_reached(GoalCatalog.find(chapter.opened_by))


## Whoever slew the boss before there were levels has beaten the first one.
func open_level(chapter: Chapter) -> int:
	var has_won := not chapter.victory_goal.is_empty() and is_reached(GoalCatalog.find(chapter.victory_goal))
	return maxi(2 if has_won else 1, _open_levels.get(chapter.id, 1))


## Returns whether this opened another one.
func beat_level(chapter: Chapter, level: int) -> bool:
	var next := mini(level + 1, Difficulty.HIGHEST)
	if next <= open_level(chapter):
		return false
	_open_levels[chapter.id] = next
	return true


func unlocked_items() -> Array[Item]:
	return ItemCatalog.all().filter(func(item: Item) -> bool: return is_unlocked(item.id))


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


## The goals still open, the ones closest to their target first.
func nearest_goals(count: int) -> Array[Goal]:
	var goals := GoalCatalog.all()
	var open: Array[Goal] = goals.filter(func(goal: Goal) -> bool: return not is_reached(goal))
	open.sort_custom(func(a: Goal, b: Goal) -> bool:
		var gap := _ratio(a) - _ratio(b)
		return goals.find(a) < goals.find(b) if is_zero_approx(gap) else gap > 0.0)
	return open.slice(0, count)


func _ratio(goal: Goal) -> float:
	return float(tally_of(goal)) / goal.target
