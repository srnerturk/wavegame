class_name FloatingScore
extends Label3D
## Points rising from a slain enemy, larger at higher multipliers.

const SECONDS := 0.7
const RISE := 1.6
const BASE_FONT_SIZE := 72
const FONT_SIZE_PER_LEVEL := 8


static func create(points: int, multiplier: int, color: Color) -> FloatingScore:
	var label := FloatingScore.new()
	label.text = "+%d" % points if multiplier == 1 else "+%d x%d" % [points, multiplier]
	label.font_size = BASE_FONT_SIZE + FONT_SIZE_PER_LEVEL * (multiplier - 1)
	label.modulate = color
	return label


func _ready() -> void:
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	no_depth_test = true
	pixel_size = 0.008
	outline_size = 20
	outline_modulate = Color(0.05, 0.05, 0.15)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y + RISE, SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, SECONDS / 2.0).set_delay(SECONDS / 2.0)
	tween.tween_property(self, "outline_modulate:a", 0.0, SECONDS / 2.0).set_delay(SECONDS / 2.0)
	tween.chain().tween_callback(queue_free)
