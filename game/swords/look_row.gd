class_name LookRow
extends HBoxContainer
## The armours the player owns, as small medals. Hidden while there is only the usual one.

signal chosen(look: StringName)

const MEDAL_SIDE := 64.0
const CHOICE_SIZE := Vector2(88, 88)
const NAME_WIDTH := 300.0
const NAME_SIZE := 32
const FOCUS_SCALE := 1.18
const FOCUS_SECONDS := 0.12

var choices: Array[Button]:
	get:
		return _looks.keys()
## The one the knight wears.
var worn_choice: Button

var _looks: Dictionary[Button, StringName] = {}
var _name := Label.new()
var _worn: StringName


func _ready() -> void:
	_name.custom_minimum_size.x = NAME_WIDTH
	_name.theme_type_variation = &"CardName"
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_name.add_theme_font_size_override("font_size", NAME_SIZE)
	add_child(_name)


func show_looks(looks: Array[StringName], worn: StringName) -> void:
	for choice in choices:
		remove_child(choice)
		choice.queue_free()
	_looks.clear()
	visible = looks.size() > 1
	if not visible:
		return
	for look in looks:
		var choice := _create_choice(look)
		_looks[choice] = look
		add_child(choice)
	_wear(worn)


func _create_choice(look: StringName) -> Button:
	var choice := Button.new()
	choice.theme_type_variation = &"Card"
	choice.custom_minimum_size = CHOICE_SIZE
	choice.pivot_offset = CHOICE_SIZE / 2.0
	var medal := Medal.of(look, MEDAL_SIDE)
	choice.add_child(medal)
	medal.position = (CHOICE_SIZE - medal.custom_minimum_size) / 2.0
	choice.focus_entered.connect(_grow.bind(choice, FOCUS_SCALE))
	choice.focus_entered.connect(_tell.bind(look))
	choice.focus_exited.connect(_grow.bind(choice, 1.0))
	choice.focus_exited.connect(func() -> void: _tell(_worn))
	choice.mouse_entered.connect(choice.grab_focus)
	choice.pressed.connect(_choose.bind(look))
	return choice


func _choose(look: StringName) -> void:
	_wear(look)
	ScreenBoard.play(RunSounds.CONFIRM)
	chosen.emit(look)


## The worn one stands in a crowned ring.
func _wear(look: StringName) -> void:
	if look not in _looks.values():
		look = _looks.values()[0]
	_worn = look
	for choice in choices:
		var medal: Medal = choice.get_child(0)
		if _looks[choice] == look:
			worn_choice = choice
			medal.show_owned()
		else:
			medal.show_next()
	_tell(look)


func _tell(look: StringName) -> void:
	_name.text = Keepsake.name_key(look)


func _grow(choice: Button, to: float) -> void:
	if choice.is_inside_tree():
		choice.create_tween().set_ignore_time_scale(true).tween_property(choice, "scale", Vector2.ONE * to, FOCUS_SECONDS)
