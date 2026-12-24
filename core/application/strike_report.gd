class_name StrikeReport
extends RefCounted
## Everything the outside world needs to show about one strike.

enum Source { BEAM, BLAST, CHAIN, TRAIL, HAZARD, BURN }


class Hit:
	extends RefCounted

	var enemy_id: int
	var damage: int
	var points_awarded: int
	var gold: int
	var multiplier: int
	var died: bool
	var source: Source
	var blocked := false
	var broke_shield := false
	## It was frozen, and the blow broke it to pieces.
	var shattered := false
	## It would have died, but turned to ice and will rise again.
	var became_statue := false
	## Zero unless the enemy was slowed.
	var slow_seconds := 0.0


## An explosion, and what it does to those who survive it.
class Blast:
	extends RefCounted

	var center: Vector2
	var element: EnemyKind.Element

	func _init(p_center: Vector2, p_element := EnemyKind.Element.NONE) -> void:
		center = p_center
		element = p_element


var hits: Array[Hit] = []
var blasts: Array[Blast] = []
var chain_links: Array[Chain.Link] = []
## Enemies that have just caught fire, and are still alive.
var caught_fire: Array[int] = []
## Enemies that a blast has just frozen, and are still alive.
var froze: Array[int] = []
var is_finisher: bool

var points_awarded: int:
	get:
		return hits.reduce(func(sum: int, hit: Hit) -> int: return sum + hit.points_awarded, 0)

var gold: int:
	get:
		return hits.reduce(func(sum: int, hit: Hit) -> int: return sum + hit.gold, 0)

var kill_count: int:
	get:
		return hits.filter(func(hit: Hit) -> bool: return hit.died).size()
