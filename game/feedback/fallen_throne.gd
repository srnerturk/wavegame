class_name FallenThrone
extends Node3D
## The throne without its king: it collapses, lies there for a while and turns to dust.

const COLLAPSE := &"collapse"

var _throne: CharacterModel
var _color: Color
var _seconds: float


static func create(throne: CharacterModel, color: Color, seconds: float) -> FallenThrone:
	var fallen := FallenThrone.new()
	fallen._throne = throne
	fallen._color = color
	fallen._seconds = seconds
	return fallen


func _ready() -> void:
	_throne.transform = Transform3D.IDENTITY
	add_child(_throne)
	_throne.move(Vector2.ZERO)
	_throne.play_last(COLLAPSE)
	create_tween().tween_callback(_turn_to_dust).set_delay(_seconds)


func _turn_to_dust() -> void:
	remove_child(_throne)
	var remains := RemainsEffect.create(_throne, Vector2.ZERO, _color)
	add_sibling(remains)
	remains.global_transform = global_transform
	queue_free()
