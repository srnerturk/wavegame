class_name AchievementsScreen
extends MenuScreen
## What there is to win and how: a page for every chapter, one for the general goals and one for the pistol.

const GENERAL_PICTURE := preload("res://content/interface/sun_seal_lit.png")
const CHAPTER_PLATE_WIDTH := 850.0
const GENERAL_COLUMNS := 3
const GENERAL_PLATE_WIDTH := 580.0
const STEP_GAP := 6
const STONES := 2
const LINE_SIZE := 24
const PISTOL_SIDE := 156.0
const PISTOL_HEIGHT := 224.0

## One way through the pages: what its tab shows and how the page is made.
class Page:
	extends RefCounted

	var title: String
	var picture: Texture2D
	var light: Color
	var won: int
	var total: int
	var fill: Callable

	func _init(p_title: String, p_picture: Texture2D, p_light: Color, p_won: int, p_total: int, p_fill: Callable) -> void:
		title = p_title
		picture = p_picture
		light = p_light
		won = p_won
		total = p_total
		fill = p_fill


var page := 0

var _progress: Progress
var _pages: Array[Page] = []

@onready var _tabs: HBoxContainer = %Tabs
@onready var _name: Label = %PageName
@onready var _content: VBoxContainer = %Content
@onready var _back: Button = %Back


func _ready() -> void:
	super()
	_back.pressed.connect(close)


func open_for(progress: Progress) -> void:
	_progress = progress
	_pages = _create_pages()
	_clear(_tabs)
	for i in _pages.size():
		var shown := _pages[i]
		var tab := AchievementTab.create(shown.picture, shown.light, shown.won, shown.total)
		tab.focus_entered.connect(turn_to.bind(i))
		_tabs.add_child(tab)
	_tie_tabs()
	turn_to(0)
	open()


func turn_to(number: int) -> void:
	page = number
	for i in _tabs.get_child_count():
		(_tabs.get_child(i) as AchievementTab).show_chosen(i == page)
	_back.focus_neighbor_top = _back.get_path_to(_tabs.get_child(page))
	_name.text = _pages[page].title
	_clear(_content)
	_pages[page].fill.call()


func _first_choice() -> Control:
	return _tabs.get_child(0)


func _create_pages() -> Array[Page]:
	var pages: Array[Page] = []
	for chapter in ChapterCatalog.all():
		var goals := _goals_of(chapter.id)
		pages.append(Page.new(
			ItemCard.chapter_key(chapter), ItemCard.picture_of(chapter.id), Keepsake.light_of(chapter.id),
			_progress.beaten_level(chapter) + _count_reached(goals), Difficulty.HIGHEST + goals.size(),
			_fill_chapter.bind(chapter)))
	var general := _goals_of(&"")
	pages.append(Page.new(
		"ACHIEVEMENTS_GENERAL", GENERAL_PICTURE, Keepsake.LIGHTS[&"gold"],
		_count_reached(general), general.size(), _show_goals.bind(general, GENERAL_COLUMNS, GENERAL_PLATE_WIDTH)))
	pages.append(Page.new(
		Keepsake.name_key(LevelRewards.PISTOL), Keepsake.picture_of(LevelRewards.PISTOL), Keepsake.light_of(LevelRewards.PISTOL),
		_progress.parts_found.size(), LevelRewards.PARTS.size(), _fill_pistol))
	return pages


## Without those whose reward already stands on the way through a chapter.
func _goals_of(chapter: StringName) -> Array[Goal]:
	return GoalCatalog.all().filter(func(goal: Goal) -> bool:
		return goal.chapter == chapter and LevelRewards.chapter_of(goal.unlocks).is_empty())


func _count_reached(goals: Array[Goal]) -> int:
	return goals.filter(_progress.is_reached).size()


func _fill_chapter(chapter: Chapter) -> void:
	var beaten := _progress.beaten_level(chapter)
	var steps: Array[RewardStep] = []
	for level in range(1, Difficulty.HIGHEST + 1):
		var state := RewardStep.State.LOCKED
		if level <= beaten:
			state = RewardStep.State.WON
		elif level == beaten + 1 and _progress.is_open(chapter):
			state = RewardStep.State.NEXT
		steps.append(RewardStep.create(LevelRewards.of(chapter.id, level), tr("LEVEL_NUMBER") % level, state))
	_show_way(steps, beaten)
	var goals := _goals_of(chapter.id)
	_show_goals(goals, goals.size(), CHAPTER_PLATE_WIDTH)


## Stones lie between the steps. They shine as far as the player has come.
func _show_way(steps: Array[RewardStep], won: int) -> void:
	var way := HBoxContainer.new()
	way.alignment = BoxContainer.ALIGNMENT_CENTER
	way.add_theme_constant_override("separation", STEP_GAP)
	for i in steps.size():
		if i > 0:
			var stones := GemRow.create(STONES)
			stones.amount = STONES if i < won else 0
			stones.custom_minimum_size.y = RewardStep.MEDAL_HEIGHT
			stones.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			way.add_child(stones)
		way.add_child(steps[i])
	_content.add_child(way)


func _show_goals(goals: Array[Goal], columns: int, width: float) -> void:
	var plates := GridContainer.new()
	plates.columns = columns
	plates.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plates.add_theme_constant_override("h_separation", 20)
	plates.add_theme_constant_override("v_separation", 6)
	for goal in goals:
		plates.add_child(GoalPlate.create(goal, _progress.tally_of(goal), width))
	_content.add_child(plates)


func _fill_pistol() -> void:
	var is_whole := _progress.is_unlocked(LevelRewards.PISTOL)
	var pistol := Medal.of(LevelRewards.PISTOL, PISTOL_SIDE)
	if is_whole:
		pistol.show_owned()
	else:
		pistol.show_next()
	var place := CenterContainer.new()
	place.custom_minimum_size.y = PISTOL_HEIGHT
	place.add_child(pistol)
	_content.add_child(place)
	var key := Keepsake.name_key(LevelRewards.PISTOL)
	_content.add_child(_line(key + "_STYLE"))
	_content.add_child(_line(key + ("_READY" if is_whole else "_WAY")))
	var parts := HBoxContainer.new()
	parts.alignment = BoxContainer.ALIGNMENT_CENTER
	parts.add_theme_constant_override("separation", 60)
	for part in LevelRewards.PARTS:
		var chapter := ChapterCatalog.find(LevelRewards.chapter_of(part))
		var way := tr("WAY_LEVEL") % [tr(ItemCard.chapter_key(chapter)), LevelRewards.level_of(part)]
		var is_found := _progress.is_unlocked(part)
		parts.add_child(RewardStep.create(
			part, way, RewardStep.State.WON if is_found else RewardStep.State.LOCKED, false))
	_content.add_child(parts)


func _line(key: String) -> Label:
	var label := Label.new()
	label.text = key
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", LINE_SIZE)
	return label


## Left and right go round among the pages, down leads to the way back.
func _tie_tabs() -> void:
	var tabs := _tabs.get_children()
	for i in tabs.size():
		var tab: Control = tabs[i]
		var before := tab.get_path_to(tabs[i - 1])
		var after := tab.get_path_to(tabs[(i + 1) % tabs.size()])
		tab.focus_neighbor_left = before
		tab.focus_previous = before
		tab.focus_neighbor_right = after
		tab.focus_next = after
		tab.focus_neighbor_top = ^"."
		tab.focus_neighbor_bottom = tab.get_path_to(_back)
	for side: String in ["left", "right", "bottom"]:
		_back.set("focus_neighbor_" + side, ^".")
	_back.focus_next = _back.get_path_to(tabs[0])
	_back.focus_previous = _back.get_path_to(tabs[-1])


func _clear(box: Container) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
