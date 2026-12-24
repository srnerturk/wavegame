class_name DeathBlast
extends RefCounted
## The explosion left behind by an enemy slain with a beam or burnt to death.

const RADIUS := 2.0
const DAMAGE := 10


func covers(center: Vector2, target: Vector2, target_radius: float) -> bool:
	return center.distance_to(target) <= RADIUS + target_radius
