class_name PauseScreen
extends MenuScreen
## Holds the whole game still. Whatever would end the run asks first.

signal restart_requested
signal menu_requested
signal skip_requested

## Only the prologue can be left behind. Nothing is lost with it, so it does not ask.
var offers_skip := false:
	set(value):
		offers_skip = value
		if is_node_ready():
			_show_skip()

## What a yes would do.
var _asked_for: Signal
## What is being played. There is none before a run begins.
var _chapter: Chapter
var _difficulty: Difficulty

@onready var _place: Label = %Place
@onready var _powers: PowerList = %Powers
@onready var _gifts: PowerList = %Gifts
@onready var _choices: VBoxContainer = %Choices
@onready var _question: VBoxContainer = %Question
@onready var _resume: Button = %Resume
@onready var _skip: Button = %Skip
@onready var _restart: Button = %Restart
@onready var _main_menu: Button = %MainMenu
@onready var _no: Button = %No
@onready var _yes: Button = %Yes
@onready var _settings_screen: SettingsScreen = $SettingsScreen
@onready var _how_to_screen: HowToPlayScreen = $HowToPlayScreen


func _ready() -> void:
	super()
	_resume.pressed.connect(close)
	(%Settings as Button).pressed.connect(_settings_screen.open)
	(%HowTo as Button).pressed.connect(_how_to_screen.open)
	_skip.pressed.connect(_leave_prologue)
	_restart.pressed.connect(_ask.bind(restart_requested))
	_main_menu.pressed.connect(_ask.bind(menu_requested))
	_no.pressed.connect(_take_back)
	_yes.pressed.connect(_confirm)
	_show_skip()
	tie_together([_no, _yes])


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write_place()


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false


func open() -> void:
	_show_question(false)
	get_tree().paused = true
	super()


func close() -> void:
	get_tree().paused = false
	super()


func show_place(chapter: Chapter, difficulty: Difficulty) -> void:
	_chapter = chapter
	_difficulty = difficulty
	_write_place()


## What the items of this run do on one side, the boons on the other. There is nothing to tell without any.
func show_powers(items: Array[Item], spell: Spell, boons: Array[Boon] = []) -> void:
	_powers.show_items(items, spell)
	_gifts.show_boons(boons)


func _write_place() -> void:
	_place.visible = _chapter != null
	if _chapter and offers_skip:
		_place.text = tr(ItemCard.chapter_key(_chapter))
	elif _chapter:
		_place.text = "%s     %s" % [
			tr(ItemCard.chapter_key(_chapter)), tr("LEVEL_NUMBER") % _difficulty.level]


func _show_skip() -> void:
	_skip.visible = offers_skip
	var choices: Array[Control] = [_resume, %Settings, %HowTo, _restart, _main_menu]
	if offers_skip:
		choices.insert(1, _skip)
	tie_together(choices)
	_write_place()


func _leave_prologue() -> void:
	close()
	skip_requested.emit()


func _is_way_back(event: InputEvent) -> bool:
	return super(event) or event.is_action_pressed("pause")


func _step_back() -> void:
	if _question.visible:
		_take_back()
	else:
		close()


func _first_choice() -> Control:
	return _resume


func _ask(what: Signal) -> void:
	_asked_for = what
	_show_question(true)
	_no.grab_focus()


func _take_back() -> void:
	_show_question(false)
	(_restart if _asked_for == restart_requested else _main_menu).grab_focus()


func _confirm() -> void:
	close()
	_asked_for.emit()


func _show_question(is_asking: bool) -> void:
	_question.visible = is_asking
	_choices.visible = not is_asking
