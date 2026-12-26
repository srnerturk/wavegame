class_name Backdrop
extends ColorRect
## Darkens the game behind a screen. The screen fades in with it, and is gone at once when it closes:
## only a shade stays behind and fades, so nobody has to wait for it.

const SECONDS := 0.2

var _was_open := false
var _fading: Tween

@onready var _screen: CanvasLayer = get_parent()


func _ready() -> void:
	_screen.visibility_changed.connect(_on_visibility_changed)


func _on_visibility_changed() -> void:
	if _screen.visible:
		_was_open = true
		_fade_in()
	elif _was_open and is_inside_tree():
		_leave_shade()


func _fade_in() -> void:
	if _fading:
		_fading.kill()
	modulate.a = 0.0
	_fading = _create_steady_tween(self).set_parallel()
	_fading.tween_property(self, "modulate:a", 1.0, SECONDS)
	for content in _screen.get_children():
		if content is CanvasItem and content != self:
			content.modulate.a = 0.0
			_fading.tween_property(content, "modulate:a", 1.0, SECONDS)


func _leave_shade() -> void:
	var layer := CanvasLayer.new()
	layer.layer = _screen.layer
	var shade := ColorRect.new()
	shade.color = color
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	_screen.add_sibling(layer)
	var fading := _create_steady_tween(shade)
	fading.tween_property(shade, "color:a", 0.0, SECONDS)
	fading.tween_callback(layer.queue_free)


## Runs while the game is paused or slowed down.
func _create_steady_tween(node: Node) -> Tween:
	return node.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
