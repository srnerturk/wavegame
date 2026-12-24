class_name ScreenRipple
extends CanvasLayer
## Makes the picture shiver once, from where a mighty blow has landed. The HUD lies above it.

const SHADER := preload("res://game/feedback/specials/ripple.gdshader")
const SECONDS := 0.5
const STRENGTH := 0.022
## As a share of the screen's height.
const WIDEST := 1.1

var _place: Vector3


static func create(place: Vector3) -> ScreenRipple:
	var ripple := ScreenRipple.new()
	ripple._place = place
	ripple.layer = 0
	return ripple


func _ready() -> void:
	var viewport := get_viewport()
	var picture := viewport.get_visible_rect().size
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("centre", viewport.get_camera_3d().unproject_position(_place) / picture)
	material.set_shader_parameter("aspect", picture.x / picture.y)
	var cover := ColorRect.new()
	cover.material = material
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tween := create_tween().set_parallel().set_ignore_time_scale(true)
	SpecialEffect.tween_parameter(tween, material, &"radius", 0.0, WIDEST, SECONDS).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_QUAD
	)
	SpecialEffect.tween_parameter(tween, material, &"strength", STRENGTH * Preferences.flash_share, 0.0, SECONDS)
	tween.chain().tween_callback(queue_free)
