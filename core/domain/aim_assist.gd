class_name AimAssist
extends RefCounted
## Turns a blow a little towards the enemy it was meant for.

## Further off, somebody else was meant. A weapon can be more forgiving than this.
const MOST_BEND := deg_to_rad(25.0)


## How far away the enemy is that was meant, or the farthest point when there is none.
static func distance(aim: Vector2, enemies: Array[Vector2], farthest: float) -> float:
	var closest := farthest
	for enemy in enemies:
		if absf(aim.angle_to(enemy)) <= MOST_BEND:
			closest = minf(closest, enemy.length())
	return closest


## Where the enemies stand is told from the one who strikes.
static func bend(aim: Vector2, enemies: Array[Vector2], reach: float, most := MOST_BEND) -> Vector2:
	var bent := aim
	var least := most
	for enemy in enemies:
		if enemy.is_zero_approx() or enemy.length() > reach:
			continue
		var turn := absf(aim.angle_to(enemy))
		if turn <= least:
			least = turn
			bent = enemy.normalized()
	return bent
