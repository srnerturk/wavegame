class_name ShotRing
extends Control
## The shots left in a weapon that has to be reloaded, as small lights over the seal of its second move.

const PETAL := preload("res://content/interface/petal.png")
const PETAL_SIZE := Vector2(20, 30)
const RADIUS := 110.0
## The ring opens this far to each side of its top, clear of the seals beside it.
const HALF_ARC := deg_to_rad(44.0)
const LIT := Color(1.0, 0.86, 0.5)
const SPENT := Color(0.2, 0.19, 0.27, 0.9)
const SPEND_SECONDS := 0.18
const FLARE := Color(2.0, 1.8, 1.4)
const WORD_SIZE := 21
const WORD_BOX := Vector2(260, 32)
## Once around the lights while the weapon is being reloaded.
const CHASE_SECONDS := 0.7

var lights: Array[TextureRect] = []

var _left := -1
var _reloading := Label.new()
var _chase: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reloading.text = "HUD_RELOADING"
	_reloading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reloading.add_theme_font_size_override("font_size", WORD_SIZE)
	_reloading.add_theme_color_override("font_color", LIT)
	_reloading.size = WORD_BOX
	_reloading.position = size / 2.0 + Vector2(-WORD_BOX.x / 2.0, -RADIUS - PETAL_SIZE.y / 2.0 - WORD_BOX.y - 6.0)
	_reloading.hide()
	add_child(_reloading)


func show_shots(total: int, left: int, is_reloading: bool) -> void:
	if lights.size() != total:
		_create_lights(total)
	if is_reloading != _reloading.visible:
		_reloading.visible = is_reloading
		_run_light(is_reloading)
	if is_reloading or left == _left:
		return
	for i in total:
		var is_lit := i < left
		if is_lit and i >= _left:
			lights[i].modulate = FLARE
		_fade(lights[i], LIT if is_lit else SPENT)
	_left = left


## From left to right along the arc.
func _create_lights(total: int) -> void:
	for light in lights:
		light.queue_free()
	lights.clear()
	_left = -1
	for i in total:
		var turn := lerpf(-HALF_ARC, HALF_ARC, i / maxf(1.0, total - 1.0))
		var light := TextureRect.new()
		light.texture = PETAL
		light.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		light.mouse_filter = Control.MOUSE_FILTER_IGNORE
		light.size = PETAL_SIZE
		light.pivot_offset = PETAL_SIZE / 2.0
		light.position = size / 2.0 + Vector2.UP.rotated(turn) * RADIUS - PETAL_SIZE / 2.0
		light.rotation = turn
		light.modulate = SPENT
		add_child(light)
		lights.append(light)


## A gleam runs over the empty lights until they are full again.
func _run_light(is_running: bool) -> void:
	if _chase:
		_chase.kill()
	_left = -1
	if not is_running:
		return
	_chase = create_tween().set_loops()
	for light in lights:
		light.modulate = SPENT
		_chase.tween_property(light, "modulate", LIT, CHASE_SECONDS / lights.size() / 2.0)
		_chase.parallel().tween_property(light, "modulate", SPENT, CHASE_SECONDS / 2.0).set_delay(CHASE_SECONDS / lights.size() / 2.0)


func _fade(light: TextureRect, to: Color) -> void:
	light.create_tween().tween_property(light, "modulate", to, SPEND_SECONDS)
