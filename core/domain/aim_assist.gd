class_name AimAssist
extends RefCounted
## Turns a blow a little towards the enemy it was meant for.

## Further off, somebody else was meant.
const MOST_BEND := deg_to_rad(25.0)


## Where the enemies stand is told from the one who strikes.
static func bend(aim: Vector2, enemies: Array[Vector2], reach: float) -> Vector2:
	var bent := aim
	var least := MOST_BEND
	for enemy in enemies:
		if enemy.is_zero_approx() or enemy.length() > reach:
			continue
		var turn := absf(aim.angle_to(enemy))
		if turn <= least:
			least = turn
			bent = enemy.normalized()
	return bent
