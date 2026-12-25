class_name ProgressTracker
extends RefCounted
## Counts what happens in one run towards the goals, and keeps it.

signal goal_reached(goal: Goal)

var progress: Progress:
	get:
		return _progress

## The goals reached in this run.
var reached: Array[Goal]:
	get:
		return _reached

## Whether the run that ended is the best one so far.
var is_best_score: bool:
	get:
		return _is_best_score

## The level that this run has opened, or 0.
var opened_level: int:
	get:
		return _opened_level

## Whether the run that ended is the first one that won its chapter.
var is_first_victory: bool:
	get:
		return _is_first_victory

var _run: RunSession
var _progress: Progress
var _store: ProgressStore
var _reached: Array[Goal] = []
var _is_best_score := false
var _ice_kills := 0
var _criticals := 0
var _opened_level := 0
var _is_first_victory := false


func _init(run: RunSession, p_progress: Progress, store: ProgressStore) -> void:
	_run = run
	_progress = p_progress
	_store = store
	run.enemies_slain.connect(_on_enemies_slain)
	run.room_survived.connect(_on_room_survived)
	run.critical_landed.connect(_on_critical_landed)
	run.boss_met.connect(_reach.bind(run.chapter.meeting_goal))
	run.ended.connect(_on_run_ended)


func run_began() -> void:
	_reach(_run.chapter.entry_goal)


func _on_enemies_slain(count: int, cause: RunSession.Cause) -> void:
	_advance(GoalCatalog.SLAYER, count)
	_advance(GoalCatalog.COMBO, _run.fight.multiplier)
	_advance(GoalCatalog.HIGH_SCORE, _run.total_score)
	if _run.inventory.has(ItemCatalog.ICE_CORE):
		_ice_kills += count
		_advance(GoalCatalog.ICE_KILLS, _ice_kills)
	match cause:
		RunSession.Cause.SPECIAL:
			_advance(GoalCatalog.SPECIAL_KILLS, count)
		RunSession.Cause.TRAP:
			_advance(GoalCatalog.TRAPPER, count)


func _on_critical_landed() -> void:
	_criticals += 1
	_advance(GoalCatalog.CRITICALS, 1)
	_advance(GoalCatalog.BRIGHT_RUN, _criticals)


func _on_room_survived() -> void:
	if _run.hearts.current == 1:
		_advance(GoalCatalog.LAST_HEART, 1)
	_store.save_progress(_progress)


func _on_run_ended() -> void:
	if _run.did_win:
		_is_first_victory = _progress.open_level(_run.chapter) == 1
		# Before the goal, which counts as a victory on the first level.
		if _progress.beat_level(_run.chapter, _run.difficulty.level):
			_opened_level = _progress.open_level(_run.chapter)
		_reach(_run.chapter.victory_goal)
	_is_best_score = _progress.offer_score(_run.total_score)
	_store.save_progress(_progress)


## For what is done at once. Not every chapter has a goal for it.
func _reach(goal_id: StringName) -> void:
	if not goal_id.is_empty():
		_advance(goal_id, 1)


## A goal is kept the moment it is reached, so that nothing can take it away.
func _advance(goal_id: StringName, amount: int) -> void:
	var goal := GoalCatalog.find(goal_id)
	if _progress.advance(goal, amount):
		_reached.append(goal)
		_store.save_progress(_progress)
		goal_reached.emit(goal)
