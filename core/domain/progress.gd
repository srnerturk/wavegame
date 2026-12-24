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

var _best_score: int
var _tallies: Dictionary[StringName, int]
var _seen_scenes: Array[StringName]


func _init(
	p_best_score := 0, p_tallies: Dictionary[StringName, int] = {}, p_seen_scenes: Array[StringName] = []
) -> void:
	_best_score = p_best_score
	_tallies = p_tallies
	_seen_scenes = p_seen_scenes


## Everything open, for trying things out.
static func complete() -> Progress:
	var progress := Progress.new()
	for goal in GoalCatalog.all():
		progress.advance(goal, goal.target)
	for scene in Story.SCENES:
		progress.remember_seen(scene)
	return progress


func tally_of(goal: Goal) -> int:
	return _tallies.get(goal.id, 0)


func is_reached(goal: Goal) -> bool:
	return tally_of(goal) >= goal.target


func is_unlocked(content_id: StringName) -> bool:
	var goal := GoalCatalog.opening(content_id)
	return goal == null or is_reached(goal)


func is_open(chapter: Chapter) -> bool:
	return chapter.opened_by.is_empty() or is_reached(GoalCatalog.find(chapter.opened_by))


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
