class_name CandleStand
extends Button
## One lasting candle on the shelf: how far it burns, what its next step gives and how much wax that takes.

const HALO := preload("res://game/hud/halo.tres")
const WAX := preload("res://content/interface/wax.png")
const SIZE := Vector2(412, 366)
const PICTURE_SIDE := 190.0
## Where its feet stand in the picture.
const FOOT := 163.0
const HALO_SIDE := 330.0
const PLATE_TOP := 208.0
const NAME_SIZE := 30
const EFFECT_SIZE := 19
const PRICE_SIZE := 25
const WAX_SIDE := 34.0
const COLD := Color(0.36, 0.36, 0.5)
const FLARE := Color(2.6, 2.2, 1.6)
const FLARE_SECONDS := 0.9
const FIRELIGHT := Color(1.0, 0.72, 0.34)
## The light around it grows with every step.
const FIRST_LIGHT := 0.32
const LIGHT_PER_STEP := 0.12
const CHOSEN_LIGHT := 0.2
const FLICKER := 0.82
const CHOSEN_PLATE := Color(2.1, 1.65, 1.0)
const CHOSEN_SCALE := 1.08
const SPARKS := 26

var strength: Strength

var _steps := 0
var _halo := TextureRect.new()
var _picture := TextureRect.new()
var _plate := PanelContainer.new()
var _name := _create_label(NAME_SIZE, &"CardName")
var _effect := _create_label(EFFECT_SIZE, &"")
var _price := _create_label(PRICE_SIZE, &"Number")
var _wax := TextureRect.new()
var _flames: FlameRow
var _flickering: Tween


static func create(p_strength: Strength) -> CandleStand:
	var stand := CandleStand.new()
	stand.strength = p_strength
	stand._build()
	return stand


static func name_key(id: StringName) -> String:
	return String(id).to_upper()


## What the candle gives in every run once so many of its steps burn, already translated.
static func describe(id: StringName, steps: int) -> String:
	var lit := Strengths.new({id: steps})
	var amount := 0
	match id:
		StrengthCatalog.HEART:
			amount = lit.extra_hearts
		StrengthCatalog.BLADE:
			amount = roundi((lit.beam_power - 1.0) * 100.0)
		StrengthCatalog.BREATH:
			amount = Strengths.HEARTS_ON_RETURN
		StrengthCatalog.PURSE:
			amount = lit.gold
		StrengthCatalog.SUN:
			amount = roundi(lit.special_share * 100.0)
		StrengthCatalog.WIND:
			amount = roundi((1.0 - lit.cooldown_factor) * 100.0)
	return TranslationServer.translate(name_key(id) + "_EFFECT") % amount


func show_state(strengths: Strengths, wax: int) -> void:
	_steps = strengths.step_of(strength.id)
	var price := strengths.next_price_of(strength.id)
	_flames.show_burning(_steps)
	_effect.text = describe(strength.id, _steps if price == 0 else _steps + 1)
	_wax.visible = price > 0
	_price.text = str(price) if price > 0 else "CANDLE_FULL"
	_price.add_theme_color_override("font_color", ItemCard.PRICE_COLOR if price <= wax else ItemCard.TOO_DEAR_COLOR)
	_picture.self_modulate = Color.WHITE if _steps > 0 else COLD
	_refresh_light()


## The flame leaps up and calms down.
func flare_up() -> void:
	_flames.flare_up()
	_picture.self_modulate = FLARE
	var calming := create_tween().set_ignore_time_scale(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	calming.tween_property(_picture, "self_modulate", Color.WHITE, FLARE_SECONDS)
	_halo.scale = Vector2.ONE * 1.8
	calming.parallel().tween_property(_halo, "scale", Vector2.ONE, FLARE_SECONDS)
	add_child(_create_sparks())


func _build() -> void:
	custom_minimum_size = SIZE
	for state: String in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_place(_halo, HALO, HALO_SIDE, FOOT / 2.0)
	_place(_picture, ItemCard.picture_of(strength.id), PICTURE_SIDE, PICTURE_SIDE / 2.0)
	_picture.pivot_offset = Vector2(PICTURE_SIDE / 2.0, FOOT)
	_plate.theme_type_variation = &"Plate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.position.y = PLATE_TOP
	_plate.size = Vector2(SIZE.x, SIZE.y - PLATE_TOP)
	add_child(_plate)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", 0)
	_plate.add_child(lines)
	_name.text = name_key(strength.id)
	_name.add_theme_color_override("font_color", ItemCard.PRICE_COLOR)
	_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_effect.add_theme_constant_override("line_spacing", -3)
	_effect.custom_minimum_size.y = 46.0
	_effect.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lines.add_child(_name)
	lines.add_child(_effect)
	lines.add_child(_create_price_line())
	for changed: Signal in [focus_entered, focus_exited]:
		changed.connect(_refresh_light)
	# Whatever the mouse points at is chosen, so there is never a second light.
	mouse_entered.connect(grab_focus)


func _create_price_line() -> HBoxContainer:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 8)
	_flames = FlameRow.create(strength.prices.size())
	line.add_child(_flames)
	var gap := Control.new()
	gap.custom_minimum_size.x = 14.0
	line.add_child(gap)
	_wax.texture = WAX
	_wax.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wax.custom_minimum_size = Vector2.ONE * WAX_SIDE
	_wax.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_wax)
	line.add_child(_price)
	return line


func _place(picture: TextureRect, texture: Texture2D, side: float, middle: float) -> void:
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size = Vector2.ONE * side
	picture.position = Vector2((SIZE.x - side) / 2.0, middle - side / 2.0)
	picture.pivot_offset = picture.size / 2.0
	add_child(picture)


func _refresh_light() -> void:
	var is_chosen := has_focus()
	_plate.self_modulate = CHOSEN_PLATE if is_chosen else Color.WHITE
	_picture.scale = Vector2.ONE * (CHOSEN_SCALE if is_chosen else 1.0)
	var light := FIRST_LIGHT + LIGHT_PER_STEP * (_steps - 1) if _steps > 0 else 0.0
	if is_chosen:
		light += CHOSEN_LIGHT
	if _flickering:
		_flickering.kill()
	_halo.modulate = Color(FIRELIGHT, light)
	if _steps > 0 and is_inside_tree():
		_flicker(light)


## Every candle in its own time.
func _flicker(light: float) -> void:
	_flickering = create_tween().set_loops().set_ignore_time_scale(true).set_trans(Tween.TRANS_SINE)
	for share: float in [FLICKER, 0.96, FLICKER + 0.06, 1.0]:
		_flickering.tween_property(_halo, "modulate:a", light * share, 0.22 + 0.05 * (hash(strength.id) % 5))


func _create_sparks() -> CPUParticles2D:
	var sparks := CPUParticles2D.new()
	sparks.position = Vector2(SIZE.x / 2.0, 50.0)
	sparks.amount = SPARKS
	sparks.one_shot = true
	sparks.explosiveness = 0.9
	sparks.lifetime = 1.3
	sparks.direction = Vector2.UP
	sparks.spread = 70.0
	sparks.gravity = Vector2(0, 90)
	sparks.initial_velocity_min = 60.0
	sparks.initial_velocity_max = 210.0
	sparks.scale_amount_min = 2.0
	sparks.scale_amount_max = 5.0
	var fading := Gradient.new()
	fading.set_color(0, Color(1.0, 0.92, 0.6))
	fading.set_color(1, Color(1.0, 0.55, 0.2, 0.0))
	sparks.color_ramp = fading
	sparks.finished.connect(sparks.queue_free)
	sparks.emitting = true
	return sparks


func _create_label(size_of_letters: int, variation: StringName) -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size_of_letters)
	return label
