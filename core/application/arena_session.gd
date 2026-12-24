class_name ArenaSession
extends RefCounted
## One continuous fight: resolves swings and strikes into damage, combo and score.


class Combatant:
	extends RefCounted

	var kind: EnemyKind
	var health: int
	var shield: Shield

	func _init(p_kind: EnemyKind) -> void:
		kind = p_kind
		health = kind.health
		if kind.has_shield:
			shield = Shield.new()


## Where an enemy stands and looks on the ground plane at the moment of a strike.
class Target:
	extends RefCounted

	var id: int
	var position: Vector2
	var radius: float
	var facing: Vector2

	func _init(
		p_id: int, p_position: Vector2, p_radius: float, p_facing := Vector2.RIGHT
	) -> void:
		id = p_id
		position = p_position
		radius = p_radius
		facing = p_facing


var multiplier: int:
	get:
		return _combo.multiplier

var tier: int:
	get:
		return _combo.tier

var combo_time_left_ratio: float:
	get:
		return _combo.time_left_ratio

var total_score: int:
	get:
		return _score.total

var _series: SwingSeries
var _inventory: Inventory
var _walls: WallProbe
var _combo := Combo.new()
var _score := Score.new()
var _enemies: Dictionary[int, Combatant] = {}


func _init(sword: Sword, inventory: Inventory, walls: WallProbe) -> void:
	_series = SwingSeries.new(sword)
	_inventory = inventory
	_walls = walls


func add_enemy(id: int, kind: EnemyKind) -> void:
	_enemies[id] = Combatant.new(kind)


## For enemies that leave the fight without being slain.
func remove_enemy(id: int) -> bool:
	return _enemies.erase(id)


func count_alive() -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	for enemy: Combatant in _enemies.values():
		counts[enemy.kind.id] = counts.get(enemy.kind.id, 0) + 1
	return counts


## Returns null while the previous swing is still recovering.
func try_swing(origin: Vector2, direction: Vector2) -> Swing:
	var beam := _series.try_swing(_combo.tier)
	if beam == null:
		return null
	return _inventory.shape(Swing.single(beam, origin, direction), _walls)


func strike(swing: Swing, targets: Array[Target]) -> StrikeReport:
	var report := StrikeReport.new()
	report.is_finisher = swing.is_finisher
	for target in _nearest_first(targets, swing.main.origin):
		var beams := swing.beams_covering(target.position, target.radius)
		if beams.is_empty() or not _enemies.has(target.id):
			continue
		var hit := _hit_with_beams(target, beams, swing.is_finisher)
		report.hits.append(hit)
		if hit.died and _inventory.blast:
			report.blast_centers.append(target.position)
	for center in report.blast_centers:
		_explode(center, targets, report)
	return report


## Harm that does not come from the player's sword. It still counts as the player's doing.
func damage_enemies(ids: Array[int], amount: int) -> StrikeReport:
	var report := StrikeReport.new()
	for id in ids:
		if _enemies.has(id):
			report.hits.append(_hit(id, amount, StrikeReport.Source.HAZARD))
	return report


func break_combo() -> void:
	_combo.break_combo()


func tick(delta: float, is_combo_running: bool) -> void:
	_series.tick(delta)
	if is_combo_running:
		_combo.tick(delta)


func _hit_with_beams(
	target: Target, beams: Array[PlacedBeam], is_finisher: bool
) -> StrikeReport.Hit:
	var shield := _enemies[target.id].shield
	var unblocked := beams.filter(func(placed: PlacedBeam) -> bool:
		return shield == null or not shield.blocks(placed.origin - target.position, target.facing))
	if unblocked.is_empty() and not is_finisher:
		return _block(target.id)
	var broke_shield := unblocked.is_empty()
	if broke_shield:
		shield.shatter()
		unblocked = beams
	var hit := _hit(target.id, Swing.strongest(unblocked), StrikeReport.Source.BEAM)
	hit.broke_shield = broke_shield
	if _inventory.chill and not hit.died:
		hit.slow_seconds = Chill.SECONDS
	return hit


func _block(id: int) -> StrikeReport.Hit:
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = id
	hit.blocked = true
	hit.multiplier = _combo.multiplier
	_combo.register_hit()
	return hit


func _explode(center: Vector2, targets: Array[Target], report: StrikeReport) -> void:
	for target in _nearest_first(targets, center):
		if _enemies.has(target.id) and _inventory.blast.covers(center, target.position, target.radius):
			report.hits.append(_hit(target.id, DeathBlast.DAMAGE, StrikeReport.Source.BLAST))


func _nearest_first(targets: Array[Target], from: Vector2) -> Array[Target]:
	var sorted := targets.duplicate()
	sorted.sort_custom(func(a: Target, b: Target) -> bool:
		return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	return sorted


func _hit(id: int, damage: int, source: StrikeReport.Source) -> StrikeReport.Hit:
	var enemy := _enemies[id]
	enemy.health -= damage
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = id
	hit.damage = damage
	hit.source = source
	hit.multiplier = _combo.multiplier
	hit.died = enemy.health <= 0
	if hit.died:
		hit.points_awarded = _score.add(enemy.kind.points, _combo.multiplier)
		_enemies.erase(id)
		_combo.register_kill()
	else:
		_combo.register_hit()
	return hit
