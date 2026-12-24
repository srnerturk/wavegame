class_name WhipBeam
extends ArcBeam
## A long, slender arc that strikes hardest where its tip passes.

const TIP_LENGTH := 1.6
const TIP_FACTOR := 2


func damage_to(origin: Vector2, target: Vector2, target_radius: float) -> int:
	var is_at_tip := origin.distance_to(target) + target_radius >= _reach - TIP_LENGTH
	return _damage * TIP_FACTOR if is_at_tip else _damage


func _reshaped(new_reach: float, new_arc: float, new_damage: int, finishes: bool) -> ArcBeam:
	return WhipBeam.new(new_reach, new_arc, new_damage, finishes)
