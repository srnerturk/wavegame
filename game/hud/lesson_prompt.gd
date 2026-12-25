class_name LessonPrompt
extends HBoxContainer
## One sentence and the key it needs, on a forged board that hangs from the top of the screen.
## Up there it covers neither the knight, who stays in the middle, nor the seals below.

const LIGHT := preload("res://game/hud/running_light.gdshader")
const TEXT_WIDTH := 540.0
const TEXT_SIZE := 32
const REST := -24.0
const AWAY := -280.0
const SLIDE_SECONDS := 0.35
const SHINE_SECONDS := 0.75
const FLARE := Color(1.6, 1.45, 1.15)
## The light runs a little beyond the sentence, up to the frame.
const LIGHT_REACH := Vector2(34.0, 12.0)

var board := PanelContainer.new()
var keys := KeyPicture.new()
var text := Label.new()
var gems: GemRow
var light := ColorRect.new()

## Lower while something else hangs from the top of the screen.
var hangs_from := 0.0:
	set(value):
		if value == hangs_from:
			return
		hangs_from = value
		if visible and not _is_leaving:
			_come_down()

var _content: Content
var _waiting: Content
var _is_leaving := false
var _tween: Tween
var _words := VBoxContainer.new()


## What a board says.
class Content:
	var actions: Array[StringName]
	var text_key: String
	var done: int
	var times: int
	## How long it is shown. Zero means until somebody takes it away.
	var seconds: float

	func _init(
		p_actions: Array[StringName], p_text_key: String, p_done := 0, p_times := 1, p_seconds := 0.0
	) -> void:
		actions = p_actions
		text_key = p_text_key
		done = p_done
		times = p_times
		seconds = p_seconds


func _ready() -> void:
	hide()
	mouse_filter = MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_CENTER
	set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	position.y = AWAY
	_build()
	Pointer.device_changed.connect(_show_keys)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _content:
		_measure_text()


## The same sentence again only brings its gems up to date.
func present(content: Content) -> void:
	if _is_leaving:
		_waiting = content
		return
	var is_new := not visible or _content.text_key != content.text_key
	_content = content
	_show_gems()
	if not is_new:
		return
	text.text = content.text_key
	_measure_text()
	_show_keys()
	show()
	_come_down()


## The light runs over the board before it leaves.
func celebrate() -> void:
	if not visible or _is_leaving:
		_waiting = null
		return
	_is_leaving = true
	gems.amount = _content.times
	light.show()
	_start_tween()
	_tween.tween_method(_move_light, 0.0, 1.0, SHINE_SECONDS)
	_tween.parallel().tween_property(board, "modulate", Color.WHITE, SHINE_SECONDS).from(FLARE)
	_rise()


func dismiss() -> void:
	_waiting = null
	if not visible or _is_leaving:
		return
	_is_leaving = true
	_start_tween()
	_rise()


func _build() -> void:
	board.theme_type_variation = &"Signboard"
	board.mouse_filter = MOUSE_FILTER_IGNORE
	board.size_flags_vertical = SIZE_SHRINK_BEGIN
	add_child(board)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	board.add_child(row)
	row.add_child(keys)
	_words.alignment = BoxContainer.ALIGNMENT_CENTER
	_words.add_theme_constant_override("separation", 8)
	row.add_child(_words)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", TEXT_SIZE)
	_words.add_child(text)
	_renew_gems(1)
	_build_light()


func _build_light() -> void:
	var frame := Control.new()
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	board.add_child(frame)
	frame.add_child(light)
	light.mouse_filter = MOUSE_FILTER_IGNORE
	light.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	light.offset_left = -LIGHT_REACH.x
	light.offset_top = -LIGHT_REACH.y
	light.offset_right = LIGHT_REACH.x
	light.offset_bottom = LIGHT_REACH.y
	var stroke := ShaderMaterial.new()
	stroke.shader = LIGHT
	light.material = stroke
	light.hide()


func _show_keys() -> void:
	if _content:
		keys.show_keys(_content.actions, Pointer.is_pad_used)


func _show_gems() -> void:
	if gems.available != _content.times:
		_renew_gems(_content.times)
	gems.amount = _content.done
	gems.visible = _content.times > 1


func _renew_gems(count: int) -> void:
	if gems:
		_words.remove_child(gems)
		gems.queue_free()
	gems = GemRow.create(count)
	gems.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_words.add_child(gems)


## The board is only as wide as the longest line.
func _measure_text() -> void:
	var font := text.get_theme_font("font")
	var widest := font.get_multiline_string_size(
		tr(text.text), HORIZONTAL_ALIGNMENT_LEFT, TEXT_WIDTH, TEXT_SIZE).x
	text.custom_minimum_size.x = ceilf(widest) + 2.0


func _come_down() -> void:
	_start_tween()
	_tween.tween_property(self, "position:y", hangs_from + REST, SLIDE_SECONDS).set_trans(
		Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _content.seconds > 0.0:
		_tween.tween_callback(dismiss).set_delay(_content.seconds)


func _rise() -> void:
	_tween.tween_property(self, "position:y", AWAY, SLIDE_SECONDS).set_trans(
		Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_go)


func _go() -> void:
	_is_leaving = false
	hide()
	light.hide()
	if _waiting:
		var content := _waiting
		_waiting = null
		present(content)


func _move_light(progress: float) -> void:
	(light.material as ShaderMaterial).set_shader_parameter("progress", progress)


func _start_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale(true)
