class_name HowToPlayScreen
extends MenuScreen
## Four short pages: the keys, how to stay alive, how to grow stronger, and what the candle maker does.

const PAGES: Array[String] = ["HOW_TO_KEYS", "HOW_TO_SURVIVE", "HOW_TO_GROW", "MENU_CANDLES"]
const ACTIONS: Array[String] = ["MOVE", "AIM", "SLASH", "THROW", "DASH", "SPECIAL", "PAUSE"]
## For each page with tips: the text and its picture. The seal is not a picture but the real one.
const TIPS: Dictionary[int, Dictionary] = {
	1: {
		"TIP_DANGER": "",
		"TIP_DASH": "res://content/icons/wind_boots.png",
		"TIP_DASH_BLOW": "res://content/icons/light_trail.png",
		"TIP_THROW": "res://content/icons/crescent.png",
		"TIP_TRAPS": "res://content/icons/trap_master.png",
	},
	2: {
		"TIP_COMBO": "res://content/icons/chain_spark.png",
		"TIP_SPECIAL": "res://content/interface/sun_seal_lit.png",
		"TIP_SHOP": "res://content/icons/points.png",
		"TIP_GOALS": "res://content/icons/spear.png",
		"TIP_LEVELS": "res://content/icons/fading_cathedral.png",
	},
	3: {
		"TIP_GIFTS": "res://content/icons/finisher_fire.png",
		"TIP_PAIR": "res://content/icons/still_snow.png",
		"TIP_WAX": "res://content/interface/wax.png",
		"TIP_CANDLES": "res://content/icons/candle_heart.png",
	},
}
const TIP_WIDTH := 1100.0
const KEY_COLUMN_WIDTH := 400.0
const FONT_SIZE := 28

var page := 0

@onready var _title: Label = %Title
@onready var _pages: Control = %Pages
@onready var _number: Label = %Number
@onready var _previous: Button = %Previous
@onready var _next: Button = %Next
@onready var _back: Button = %Back


func _ready() -> void:
	super()
	_pages.add_child(_create_keys())
	for number: int in TIPS:
		_pages.add_child(_create_tips(TIPS[number]))
	_previous.pressed.connect(func() -> void: turn_to(page - 1))
	_next.pressed.connect(func() -> void: turn_to(page + 1))
	_back.pressed.connect(close)
	tie_together([_back])


func open() -> void:
	turn_to(0)
	super()


func turn_to(number: int) -> void:
	page = clampi(number, 0, PAGES.size() - 1)
	_title.text = PAGES[page]
	_number.text = "%d / %d" % [page + 1, PAGES.size()]
	for i in _pages.get_child_count():
		(_pages.get_child(i) as Control).visible = i == page
	_previous.disabled = page == 0
	_next.disabled = page == PAGES.size() - 1


## Before the focus can move: left and right turn the pages.
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if MenuScreen.is_step(event, "ui_left"):
		_leaf(-1)
	elif MenuScreen.is_step(event, "ui_right"):
		_leaf(1)
	else:
		return
	get_viewport().set_input_as_handled()


func _leaf(by: int) -> void:
	var before := page
	turn_to(page + by)
	if page != before:
		ScreenBoard.play(RunSounds.MOVE)


func _first_choice() -> Control:
	return _back


func _create_keys() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 14)
	for heading: String in ["", "HOW_TO_MOUSE", "HOW_TO_PAD"]:
		grid.add_child(_cell(heading, true))
	for action in ACTIONS:
		grid.add_child(_cell("KEYS_" + action, true))
		grid.add_child(_cell("KEYS_%s_MOUSE" % action, false))
		grid.add_child(_cell("KEYS_%s_PAD" % action, false))
	return grid


func _cell(text: String, is_heading: bool) -> Label:
	var label := _label(text)
	label.custom_minimum_size.x = KEY_COLUMN_WIDTH
	if is_heading:
		label.theme_type_variation = &"CardName"
	return label


func _create_tips(tips: Dictionary) -> VBoxContainer:
	var list := VBoxContainer.new()
	list.alignment = BoxContainer.ALIGNMENT_CENTER
	list.add_theme_constant_override("separation", 8)
	for tip: String in tips:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 32)
		row.add_child(_picture(tips[tip]) if tips[tip] else SealPreview.new())
		var text := _label(tip)
		text.custom_minimum_size.x = TIP_WIDTH
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(text)
		list.add_child(row)
	return list


func _picture(path: String) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = load(path)
	picture.custom_minimum_size = SealPreview.PICTURE_SIZE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return picture


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	return label
