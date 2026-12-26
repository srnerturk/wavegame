class_name RunEndScreen
extends CanvasLayer
## Sums up a finished run and offers the next one.

signal retried
signal sword_change_requested
signal menu_requested
## A lasting candle was lit: the progress has to be saved.
signal candle_lit

const PICTURE_SIZE := 84.0
## Beside each other, more of them get smaller.
const FEW := 12
const SMALL_PICTURE_SIZE := 54.0
const MEDAL_SIZE := 72.0
const NAME_SIZE := 28
const GOALS_SHOWN := 3
const DEFEAT_LINES: Array[String] = [
	"STORY_DEFEAT_1", "STORY_DEFEAT_2", "STORY_DEFEAT_3", "STORY_DEFEAT_4", "STORY_DEFEAT_5",
]

## Tells when each prize appears.
var parade := RewardParade.new()

@onready var _title: Label = %Title
@onready var _line: Label = %Line
@onready var _score: Label = %Score
@onready var _room: Label = %Room
@onready var _opened: Label = %Opened
@onready var _items: HFlowContainer = %Items
@onready var _unlocked_title: Label = %UnlockedTitle
@onready var _unlocked: HBoxContainer = %Unlocked
@onready var _ahead: HBoxContainer = %Ahead
@onready var _goals_title: Label = %GoalsTitle
@onready var _goals: VBoxContainer = %Goals
@onready var _next_reward: RewardPlate = %NextReward
@onready var _wax_note: WaxNote = %WaxNote
@onready var _candles: Button = %Candles
@onready var _candle_screen: CandleScreen = $CandleScreen
@onready var _choices: HBoxContainer = %Choices
@onready var _retry: Button = %Retry
@onready var _change_sword: Button = %ChangeSword


func _ready() -> void:
	hide()
	_retry.pressed.connect(retried.emit)
	_change_sword.pressed.connect(sword_change_requested.emit)
	(%Menu as Button).pressed.connect(menu_requested.emit)
	_candle_screen.lit.connect(candle_lit.emit)
	for choice: Button in _choices.get_children():
		choice.pressed.connect(ScreenBoard.play.bind(RunSounds.CONFIRM))
	add_child(parade)
	add_child(LatePress.new())


func show_result(run: RunSession, tracker: ProgressTracker) -> void:
	_title.text = "RUN_WON" if run.did_win else "RUN_LOST"
	_line.text = DEFEAT_LINES.pick_random()
	if run.did_win:
		_line.text = tr("SUN_PIECES") % [tracker.progress.sun_pieces, Story.SUN_PIECES]
		if ChapterCatalog.is_last(run.chapter):
			_title.text = "GAME_WON"
			_line.text = tr("GAME_WON_LINE" if tracker.is_first_victory else "GAME_WON_AGAIN") + "\n" + _line.text
	_write_score(run.total_score, tracker)
	_room.text = "%s     %s" % [tr("LEVEL_NUMBER") % run.difficulty.level, _describe_end(run)]
	_opened.text = _describe_opened(run, tracker)
	_opened.visible = not _opened.text.is_empty()
	_show_wax(tracker)
	_show_powers(run)
	_show_unlocked(_opened_by(tracker))
	_show_goals(tracker.progress, run.chapter.id)
	_show_next_reward(tracker.progress, run.chapter)
	_goals_title.visible = _goals.get_child_count() > 0 or _next_reward.visible
	_ahead.visible = _goals_title.visible
	MenuScreen.tie_side_by_side(_choices.get_children())
	show()
	_retry.grab_focus()
	_celebrate(run, tracker)


## Whoever has won nothing can go on at once.
func _celebrate(run: RunSession, tracker: ProgressTracker) -> void:
	var prizes: Array[RewardParade.Prize] = []
	if _opened.visible:
		prizes.append(RewardParade.Prize.new(_opened))
	var opened := _opened_by(tracker)
	for i in opened.size():
		var place: Control = _unlocked.get_child(i)
		prizes.append(RewardParade.Prize.new(place, place.get_child(0), opened[i] == LevelRewards.PISTOL))
	if not prizes.is_empty():
		# As wide as in the end, so that nothing beside it moves while it counts.
		_score.custom_minimum_size.x = _score.get_minimum_size().x
		parade.play(run.total_score, _write_score.bind(tracker), prizes, [_items, _goals_title, _ahead, _choices])


func _write_score(score: int, tracker: ProgressTracker) -> void:
	_score.text = "%s     %s" % [tr("RUN_SCORE") % CountLabel.written(score), _describe_best(tracker)]


func _describe_end(run: RunSession) -> String:
	var boss := run.chapter.boss.to_upper()
	if run.did_win:
		return tr("RUN_SLAIN_" + boss)
	return tr("RUN_REACHED_" + boss) if run.is_boss_fight else tr("RUN_ROOM") % run.room_number


## The level and the chapter that this run has opened.
func _describe_opened(run: RunSession, tracker: ProgressTracker) -> String:
	var opened := PackedStringArray()
	if tracker.opened_level > 0:
		opened.append(tr("LEVEL_OPENED") % tracker.opened_level)
	for chapter in ChapterCatalog.all():
		var is_next := tracker.is_first_victory and chapter.opened_after == run.chapter.id
		if is_next or GoalCatalog.find(chapter.opened_by) in tracker.reached:
			opened.append(tr("CHAPTER_OPENED") % tr(ItemCard.chapter_key(chapter)))
	return "     ".join(opened)


## The prologue brings none, and there is nobody to visit yet.
func _show_wax(tracker: ProgressTracker) -> void:
	var progress := tracker.progress
	_candles.visible = progress.wax > 0 or not progress.strengths.steps.is_empty()
	_wax_note.visible = _candles.visible
	_wax_note.show_wax(tracker.earned_wax, progress)
	_candles.pressed.connect(_candle_screen.open_for.bind(progress))
	_candle_screen.closed.connect(_wax_note.show_wax.bind(tracker.earned_wax, progress))


func _show_powers(run: RunSession) -> void:
	var ids: Array = run.inventory.items.map(func(item: Item) -> StringName: return item.id)
	ids.append_array(run.boons.boons.map(func(boon: Boon) -> StringName: return boon.id))
	_items.visible = not ids.is_empty()
	for id: StringName in ids:
		_items.add_child(ItemCard.create_picture(id, PICTURE_SIZE if ids.size() <= FEW else SMALL_PICTURE_SIZE))


func _describe_best(tracker: ProgressTracker) -> String:
	return tr("RUN_NEW_BEST") if tracker.is_best_score else tr("RUN_BEST") % CountLabel.written(tracker.progress.best_score)


## What this run has won for good, the pistol last of all. A level and a goal may open the same.
func _opened_by(tracker: ProgressTracker) -> Array[StringName]:
	var opened: Array[StringName] = []
	if not tracker.level_reward.is_empty():
		opened.append(tracker.level_reward)
	for goal in tracker.reached:
		if goal.unlocks not in opened:
			opened.append(goal.unlocks)
	if tracker.opened_pistol:
		opened.append(LevelRewards.PISTOL)
	return opened


func _show_unlocked(opened: Array[StringName]) -> void:
	_unlocked_title.visible = not opened.is_empty()
	_unlocked.visible = not opened.is_empty()
	for id in opened:
		var column := VBoxContainer.new()
		var medal := Medal.of(id, MEDAL_SIZE)
		medal.show_owned()
		column.add_child(medal)
		var label := Label.new()
		label.text = Keepsake.name_key(id)
		label.theme_type_variation = &"CardName"
		label.add_theme_font_size_override("font_size", NAME_SIZE)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(label)
		_unlocked.add_child(column)


func _show_goals(progress: Progress, chapter: StringName) -> void:
	for goal in progress.nearest_goals(GOALS_SHOWN, chapter):
		_goals.add_child(GoalRow.create(goal, progress.tally_of(goal)))


## Nothing once every level of the chapter is won. The prologue has none.
func _show_next_reward(progress: Progress, chapter: Chapter) -> void:
	var level := progress.beaten_level(chapter) + 1
	var reward := LevelRewards.of(chapter.id, level)
	_next_reward.visible = not reward.is_empty()
	if _next_reward.visible:
		_next_reward.show_reward(reward, tr("RUN_NEXT_REWARD") % level, false)
