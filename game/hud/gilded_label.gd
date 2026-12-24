class_name GildedLabel
extends Label
## A title in beaten gold.

const SHADER := preload("res://game/hud/gilded_text.gdshader")


func _ready() -> void:
	var gold := ShaderMaterial.new()
	gold.shader = SHADER
	material = gold
	resized.connect(_measure)
	_measure()


func _measure() -> void:
	(material as ShaderMaterial).set_shader_parameter("height", size.y)
