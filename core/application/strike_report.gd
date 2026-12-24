class_name StrikeReport
extends RefCounted
## Everything the outside world needs to show about one strike.

enum Source { BEAM, BLAST, CHAIN, TRAIL, HAZARD }


class Hit:
	extends RefCounted

	var enemy_id: int
	var damage: int
	var points_awarded: int
	var multiplier: int
	var died: bool
	var source: Source
	var blocked := false
	var broke_shield := false
	## Zero unless the enemy was slowed.
	var slow_seconds := 0.0


var hits: Array[Hit] = []
var blast_centers: Array[Vector2] = []
var chain_links: Array[Chain.Link] = []
var is_finisher: bool

var points_awarded: int:
	get:
		return hits.reduce(func(sum: int, hit: Hit) -> int: return sum + hit.points_awarded, 0)

var kill_count: int:
	get:
		return hits.filter(func(hit: Hit) -> bool: return hit.died).size()
