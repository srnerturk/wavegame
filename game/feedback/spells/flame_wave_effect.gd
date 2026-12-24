class_name FlameWaveEffect
extends SpellEffect
## A fan of pale fire rushes ahead and throws flames into the air.

const GROUND := preload("res://game/feedback/spells/flame_fan.gdshader")
const FLAMES := 70


func _show() -> void:
	var half_angle := deg_to_rad((_area as ArcBeam).arc_degrees) / 2.0
	var material := _cover_floor(GROUND, SpecialEffect.GOLD)
	material.set_shader_parameter("half_angle", half_angle)
	var places := PackedVector3Array()
	for i in FLAMES:
		var at := Vector2.from_angle(randf_range(-half_angle, half_angle)) * _area.reach * randf_range(0.15, 0.95)
		places.append(Ground.to_world(at, 0.1))
	add_child(BurningFlames.create_burst(places))
	_flash(SpecialEffect.GOLD, Vector2.RIGHT * _area.reach * 0.5)
