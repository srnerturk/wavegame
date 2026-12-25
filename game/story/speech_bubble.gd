class_name SpeechBubble
extends Control
## A bubble from a comic: parchment with an inked edge, whose tail points at the one who speaks.
## It follows the speaker and stays on the screen.

const WIDEST := 520.0
const NARROWEST := 150.0
const PADDING := Vector2(30.0, 20.0)
const NAME_SIZE := 30
const TEXT_SIZE := 32
const TAIL_LENGTH := 40.0
const TAIL_WIDTH := 30.0
## The tail leaves the round corners alone.
const CORNER := 24.0
const EDGE := 26.0
const INK_WIDTH := 5.0
const PAPER := Color(0.93, 0.87, 0.74)
const PAPER_SHADE := Color(0.79, 0.7, 0.54)
const INK := Color(0.1, 0.065, 0.06)
const SHADOW := Color(0.0, 0.0, 0.0, 0.35)
const SHADOW_OFFSET := Vector2(5.0, 7.0)
const POP_SECONDS := 0.16
const CORNER_STEPS := 6
const NAME_COLORS: Dictionary[StringName, Color] = {
	Talk.KNIGHT: Color(0.08, 0.28, 0.5),
	Talk.CANDLE_MAKER: Color(0.5, 0.27, 0.04),
	EnemyCatalog.GRAVEDIGGER: Color(0.3, 0.24, 0.08),
	EnemyCatalog.EMBER_GOLEM: Color(0.58, 0.16, 0.05),
	EnemyCatalog.DAWNLESS_COMMANDER: Color(0.27, 0.2, 0.5),
	EnemyCatalog.SHADOW_SAGE: Color(0.05, 0.34, 0.3),
	EnemyCatalog.CROWNED_KING: Color(0.45, 0.07, 0.16),
}

var _speaker: Speaker
var _line: Talk.Line
## Where the tail ends, seen from the bubble.
var _tip := Vector2.ZERO
var _name := Label.new()
var _text := Label.new()


static func create(line: Talk.Line, speaker: Speaker) -> SpeechBubble:
	var bubble := SpeechBubble.new()
	bubble._line = line
	bubble._speaker = speaker
	return bubble


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_name.theme_type_variation = &"Title"
	_write(_name, _line.speaker_name, NAME_SIZE, NAME_COLORS[_line.speaker])
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Otherwise it insists on the size it had before its words were broken into lines.
	_text.clip_text = true
	_write(_text, _line.text, TEXT_SIZE, INK)
	_fit()
	_follow()
	pivot_offset = _tip
	scale = Vector2.ONE * 0.6
	create_tween().tween_property(self, "scale", Vector2.ONE, POP_SECONDS).set_trans(
		Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	_follow()


func _draw() -> void:
	var outline := _outline()
	var shadow := outline.duplicate()
	for i in shadow.size():
		shadow[i] += SHADOW_OFFSET
	draw_colored_polygon(shadow, SHADOW)
	var shades := PackedColorArray()
	for point in outline:
		shades.append(PAPER.lerp(PAPER_SHADE, clampf(point.y / size.y, 0.0, 1.0) ** 2.0))
	draw_polygon(outline, shades)
	outline.append(outline[0])
	outline.append(outline[1])
	draw_polyline(outline, INK, INK_WIDTH, true)


func _write(label: Label, text: String, font_size: int, color: Color) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	label.position = PADDING
	add_child(label)


func _fit() -> void:
	var width := clampf(
		maxf(_width_of(_text), _width_of(_name)) + 2.0, NARROWEST, WIDEST - 2.0 * PADDING.x)
	_name.size = _name.get_minimum_size()
	_text.position.y = PADDING.y + _name.size.y - 4.0
	_text.size = Vector2(width, 0.0)
	var lines := _text.get_line_count()
	_text.size.y = lines * _text.get_line_height() + (lines - 1) * _text.get_theme_constant("line_spacing")
	size = _text.position + _text.size + PADDING


func _width_of(label: Label) -> float:
	var font := label.get_theme_font("font")
	return font.get_string_size(
		tr(label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x


func _follow() -> void:
	if not _speaker.is_here():
		return
	var mouth := _speaker.mouth_on(get_viewport())
	var screen := get_viewport_rect().size
	var wanted := mouth - Vector2(size.x * _speaker.lean(), size.y + TAIL_LENGTH)
	position = wanted.clamp(Vector2.ONE * EDGE, screen - size - Vector2(EDGE, EDGE + TAIL_LENGTH))
	var tip := mouth - position
	tip.x = clampf(tip.x, CORNER, size.x - CORNER)
	tip.y = size.y + TAIL_LENGTH
	if not tip.is_equal_approx(_tip):
		_tip = tip
		queue_redraw()


## Clockwise from the top left corner, with the tail in the lower edge.
func _outline() -> PackedVector2Array:
	var points := PackedVector2Array()
	var centers := [
		Vector2(CORNER, CORNER), Vector2(size.x - CORNER, CORNER),
		size - Vector2.ONE * CORNER, Vector2(CORNER, size.y - CORNER),
	]
	for corner in centers.size():
		if corner == 3:
			var root := clampf(
				_tip.x, CORNER + TAIL_WIDTH / 2.0 + 1.0, size.x - CORNER - TAIL_WIDTH / 2.0 - 1.0)
			points.append(Vector2(root + TAIL_WIDTH / 2.0, size.y))
			points.append(_tip)
			points.append(Vector2(root - TAIL_WIDTH / 2.0, size.y))
		for step in CORNER_STEPS + 1:
			var angle := PI + PI / 2.0 * (corner + float(step) / CORNER_STEPS)
			points.append(centers[corner] + Vector2.from_angle(angle) * CORNER)
	return points
