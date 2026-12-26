class_name WaxNote
extends PanelContainer
## What a run has brought for the candle maker, and how far it is to the next candle.

const WAX := preload("res://content/interface/wax.png")
const HALO := preload("res://game/hud/halo.tres")
const WIDTH := 560.0
const PICTURE_SIDE := 84.0
const HALO_SIDE := 210.0
const COUNT_SIZE := 40
const HINT_SIZE := 22
const GOLD := Color(1.0, 0.82, 0.45)
const QUIET := Color(0.86, 0.83, 0.78)
const GLOW := Color(1.0, 0.72, 0.34, 0.75)
const FAINT := Color(1.0, 0.72, 0.34, 0.25)
const BREATH_SECONDS := 0.9

var _halo := TextureRect.new()
var _count := Label.new()
var _hint := Label.new()
var _breathing: Tween


func _init() -> void:
	theme_type_variation = &"Plate"
	custom_minimum_size.x = WIDTH
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	add_child(row)
	row.add_child(_create_picture())
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override("separation", -10)
	row.add_child(lines)
	_count.theme_type_variation = &"CardName"
	_count.add_theme_font_size_override("font_size", COUNT_SIZE)
	_count.add_theme_color_override("font_color", GOLD)
	_hint.add_theme_font_size_override("font_size", HINT_SIZE)
	lines.add_child(_count)
	lines.add_child(_hint)


## A run that brought nothing shows what is there already.
func show_wax(earned: int, progress: Progress) -> void:
	var missing := CandleScreen.missing_wax(progress)
	_count.text = tr("WAX_GAINED") % earned if earned > 0 else tr("WAX_TOTAL") % progress.wax
	_hint.text = tr("WAX_MISSING") % missing
	if missing <= 0:
		_hint.text = "WAX_READY" if missing == 0 else "WAX_ALL_LIT"
	_hint.add_theme_color_override("font_color", GOLD if missing == 0 else QUIET)
	_breathe(missing == 0)


func _breathe(is_ready: bool) -> void:
	if _breathing:
		_breathing.kill()
	_halo.modulate = GLOW if is_ready else FAINT
	if not is_ready or not is_inside_tree():
		return
	_breathing = create_tween().set_loops().set_ignore_time_scale(true).set_trans(Tween.TRANS_SINE)
	_breathing.tween_property(_halo, "modulate", FAINT, BREATH_SECONDS)
	_breathing.tween_property(_halo, "modulate", GLOW, BREATH_SECONDS)


func _create_picture() -> Control:
	var place := Control.new()
	place.custom_minimum_size = Vector2.ONE * PICTURE_SIDE
	place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := TextureRect.new()
	picture.texture = WAX
	_halo.texture = HALO
	for layer: TextureRect in [_halo, picture]:
		var side := HALO_SIDE if layer == _halo else PICTURE_SIDE
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.size = Vector2.ONE * side
		layer.position = Vector2.ONE * (PICTURE_SIDE - side) / 2.0
		place.add_child(layer)
	return place
