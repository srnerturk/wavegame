class_name StrikeReport
extends RefCounted
## Everything the outside world needs to show about one strike.

enum Source { BEAM, BLAST, CHAIN, TRAIL, HAZARD, BURN, BOON }


class Hit:
	extends RefCounted

	var enemy_id: int
	var damage: int
	var points_awarded: int
	var gold: int
	var multiplier: int
	var died: bool
	var was_elite := false
	## What the slain one took of its room's budget.
	var cost := 0.0
	var source: Source
	var blocked := false
	var broke_shield := false
	## It was frozen, and the blow broke it to pieces.
	var shattered := false
	## It stood as a statue that would have risen again.
	var broke_statue := false
	## It was slowed, and brittle ice made the blow harder.
	var was_brittle := false
	## It would have died, but turned to ice and will rise again.
	var became_statue := false
	## Down into the deep, with everything it had left.
	var fell := false
	## It never was there. Nobody was slain.
	var was_image := false
	## Zero unless the enemy was slowed.
	var slow_seconds := 0.0


## An explosion, and what it does to those who survive it.
class Blast:
	extends RefCounted

	var center: Vector2
	var element: EnemyKind.Element
	var radius := DeathBlast.RADIUS
	var damage := DeathBlast.DAMAGE
	## Whom a critical blow struck. It has had its share already.
	var spared_id := 0
	var is_critical := false
	## The burst of somebody who died burning. It sets nobody on fire.
	var is_from_boon := false

	func _init(p_center: Vector2, p_element := EnemyKind.Element.NONE) -> void:
		center = p_center
		element = p_element

	static func critical(p_center: Vector2, p_radius: float, struck_id: int) -> Blast:
		var blast := Blast.new(p_center)
		blast.radius = p_radius
		blast.damage = CriticalLight.BLAST_DAMAGE
		blast.spared_id = struck_id
		blast.is_critical = true
		return blast

	static func of_ember_heart(p_center: Vector2) -> Blast:
		var blast := Blast.new(p_center)
		blast.is_from_boon = true
		return blast

	func covers(target: Vector2, target_radius: float) -> bool:
		return center.distance_to(target) <= radius + target_radius


var hits: Array[Hit] = []
var blasts: Array[Blast] = []
var chain_links: Array[Chain.Link] = []
## The leaps of a boon's lightning.
var sparks: Array[Chain.Link] = []
## The boons that did something here, each once.
var boons_at_work: Array[StringName] = []
## Enemies that have just caught fire, and are still alive.
var caught_fire: Array[int] = []
## Images that fade because the blow found the truth, or because their caster is gone.
var vanished: Array[int] = []
## Casters that were struck among their images. They stagger.
var exposed: Array[int] = []
## Images that have become real, because one of them was struck instead of their caster.
var awakened: Array[int] = []
## Enemies that hold on to the edge they were thrown over.
var clung: Array[int] = []
## Enemies that a blast or a boon has just frozen, and are still alive.
var froze: Array[int] = []
## Enemies that a boon has just slowed, and are still alive.
var slowed: Array[int] = []
var is_finisher: bool
var throws_back := false
var pulls := false
## Whether a critical swing has struck somebody.
var is_critical := false

var points_awarded: int:
	get:
		return hits.reduce(func(sum: int, hit: Hit) -> int: return sum + hit.points_awarded, 0)

var gold: int:
	get:
		return hits.reduce(func(sum: int, hit: Hit) -> int: return sum + hit.gold, 0)

var slain_cost: float:
	get:
		return hits.reduce(func(sum: float, hit: Hit) -> float: return sum + hit.cost, 0.0)

## Slain by the light of the blade itself, and by nothing that followed from it.
var beam_kill_count: int:
	get:
		return hits.filter(func(hit: Hit) -> bool: return hit.died and hit.source == Source.BEAM).size()

var kill_count: int:
	get:
		return hits.filter(func(hit: Hit) -> bool: return hit.died).size()


func boon_worked(id: StringName) -> void:
	if not id in boons_at_work:
		boons_at_work.append(id)
