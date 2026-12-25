class_name RunEndScreen
extends CanvasLayer
## Sums up a finished run and offers the next one.

signal retried
signal sword_change_requested
signal menu_requested

const PICTURE_SIZE := 84.0
const NAME_SIZE := 26
const GOALS_SHOWN := 3
const DEFEAT_LINES: Array[String] = [
	"STORY_DEFEAT_1", "STORY_DEFEAT_2", "STORY_DEFEAT_3", "STORY_DEFEAT_4", "STORY_DEFEAT_5",
]

@onready var _title: Label = %Title
@onready var _line: Label = %Line
@onready var _score: Label = %Score
@onready var _room: Label = %Room
@onready var _opened: Label = %Opened
@onready var _items: HFlowContainer = %Items
@onready var _unlocked_title: Label = %UnlockedTitle
@onready var _unlocked: HBoxContainer = %Unlocked
@onready var _goals_title: Label = %GoalsTitle
@onready var _goals: VBoxContainer = %Goals
@onready var _retry: Button = %Retry
@onready var _change_sword: Button = %ChangeSword


func _ready() -> void:
	hide()
	_retry.pressed.connect(retried.emit)
	_change_sword.pressed.connect(sword_change_requested.emit)
	(%Menu as Button).pressed.connect(menu_requested.emit)


func show_result(run: RunSession, tracker: ProgressTracker) -> void:
	_title.text = "RUN_WON" if run.did_win else "RUN_LOST"
	_line.text = DEFEAT_LINES.pick_random()
	if run.did_win:
		_line.text = tr("SUN_PIECES") % [tracker.progress.sun_pieces, Story.SUN_PIECES]
		if ChapterCatalog.is_last(run.chapter):
			_title.text = "GAME_WON"
			_line.text = tr("GAME_WON_LINE" if tracker.is_first_victory else "GAME_WON_AGAIN") + "\n" + _line.text
	_score.text = "%s     %s" % [tr("RUN_SCORE") % run.total_score, _describe_best(tracker)]
	_room.text = "%s     %s" % [tr("LEVEL_NUMBER") % run.difficulty.level, _describe_end(run)]
	_opened.text = _describe_opened(run, tracker)
	_opened.visible = not _opened.text.is_empty()
	_show_items(run.inventory.items)
	_show_unlocked(tracker.reached)
	_show_goals(tracker.progress)
	show()
	_retry.grab_focus()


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


func _show_items(items: Array[Item]) -> void:
	_items.visible = not items.is_empty()
	for item in items:
		_items.add_child(ItemCard.create_picture(item.id, PICTURE_SIZE))


func _describe_best(tracker: ProgressTracker) -> String:
	return tr("RUN_NEW_BEST") if tracker.is_best_score else tr("RUN_BEST") % tracker.progress.best_score


func _show_unlocked(goals: Array[Goal]) -> void:
	_unlocked_title.visible = not goals.is_empty()
	_unlocked.visible = not goals.is_empty()
	for goal in goals:
		var column := VBoxContainer.new()
		var picture := ItemCard.create_picture(goal.unlocks, PICTURE_SIZE)
		picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		column.add_child(picture)
		var label := Label.new()
		label.text = ItemCard.key_of(goal.unlocks)
		label.add_theme_font_size_override("font_size", NAME_SIZE)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(label)
		_unlocked.add_child(column)


func _show_goals(progress: Progress) -> void:
	var goals := progress.nearest_goals(GOALS_SHOWN)
	_goals_title.visible = not goals.is_empty()
	for goal in goals:
		_goals.add_child(GoalRow.create(goal, progress.tally_of(goal)))
