class_name ArenaSession
extends RefCounted
## One continuous fight: resolves swings and strikes into damage, combo and score.

const BRITTLE_FACTOR := 1.5
const GREED_BONUS := 1.25
## A blow this many times stronger than what it strikes leaves nothing that could rise again.
const OVERKILL_FACTOR := 3
## Share of its health with which a boss gets up again.
const RISEN_BOSS_HEALTH := 0.35
## How deep a bullet goes into the last one it strikes.
const BULLET_DEPTH := 0.01
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001
## How long a heavy enemy hangs on an edge before it is back on its feet.
const CLINGING_SECONDS := 1.5
## How much more a boss feels while it is open.
const OPEN_FACTOR := 2


class Combatant:
	extends RefCounted

	var kind: EnemyKind
	var most_health: int
	var health: int
	var shield: Shield
	var slow_seconds := 0.0
	var frozen_seconds := 0.0
	## Null unless it is on fire.
	var burn: Burn
	var may_rise: bool
	var has_clung := false
	var clinging_seconds := 0.0
	## Slain once, and not yet back on its feet.
	var is_statue := false
	## Null for everyone but a boss.
	var stages: BossStages
	## Null unless it has drunk the light of the room.
	var swallowed: SwallowedLight
	## Null for everyone but a scribe.
	var book: BlowBook
	## Null for everyone but the king on foot.
	var light_shield: LightShield
	var open_seconds := 0.0

	var health_ratio: float:
		get:
			return maxf(0.0, float(health) / most_health)

	var is_untouchable: bool:
		get:
			return (
				(stages != null and stages.is_changing)
				or (swallowed != null and swallowed.protects)
			)

	var is_frozen: bool:
		get:
			return frozen_seconds > TIME_TOLERANCE

	var is_defenceless: bool:
		get:
			return is_frozen or clinging_seconds > TIME_TOLERANCE

	func _init(p_kind: EnemyKind, health_factor: float) -> void:
		kind = p_kind
		most_health = roundi(kind.health * health_factor)
		health = most_health
		may_rise = kind.rises_again
		if kind.has_shield:
			shield = Shield.new()
		if kind.is_boss:
			stages = BossStages.new(kind.stage_thresholds)
		if kind.pages > 0:
			book = BlowBook.new(kind.pages)

	func settle_shield() -> void:
		if stages.current != kind.shielded_stage:
			light_shield = null
		elif light_shield == null:
			light_shield = LightShield.new()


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

## Null until a boss has come out. Stays after its death.
var boss: Combatant:
	get:
		return _boss

var shots_left: int:
	get:
		return _series.shots_left

var is_reloading: bool:
	get:
		return _series.is_reloading

## How far the weapon is loaded.
var load_ratio: float:
	get:
		return _series.load_ratio

## Which blow of the series fell last, from 0.
var swing_step: int:
	get:
		return _series.last_step

var _series: SwingSeries
var _dash_blow := DashBlow.new()
var _inventory: Inventory
var _boons: BoonSet
var _walls: WallProbe
## Null when nothing is left to chance.
var _critical: CriticalLight
var _combo := Combo.new()
var _score := Score.new()
var _enemies: Dictionary[int, Combatant] = {}
var _boss: Combatant


func _init(
	sword: Sword, inventory: Inventory, walls: WallProbe, critical: CriticalLight = null,
	boons := BoonSet.new()
) -> void:
	_series = SwingSeries.new(sword)
	_inventory = inventory
	_boons = boons
	_walls = walls
	_critical = critical


func add_enemy(id: int, kind: EnemyKind, health_factor := 1.0) -> void:
	_enemies[id] = Combatant.new(kind, health_factor)
	if kind.is_boss:
		_boss = _enemies[id]


## For enemies that leave the fight without being slain.
func remove_enemy(id: int) -> bool:
	return _enemies.erase(id)


func count_alive() -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	for enemy: Combatant in _enemies.values():
		counts[enemy.kind.id] = counts.get(enemy.kind.id, 0) + 1
	return counts


## Everything out of the drum at once. Returns how many shots that were.
func empty_drum() -> int:
	return _series.empty()


func refill_drum() -> void:
	_series.refill()


## Returns null while the previous swing is still recovering, or while no shot is left.
func try_swing(origin: Vector2, direction: Vector2) -> Swing:
	var comes_from_dash := _dash_blow.try_spend()
	var beam := _series.swing_from_dash(_combo.tier) if comes_from_dash else _series.try_swing(_combo.tier)
	if beam == null:
		return null
	for enemy: Combatant in _enemies.values():
		if enemy.book:
			enemy.book.write(beam)
	var kind := Swing.Kind.DASH if comes_from_dash else Swing.Kind.SLASH
	var swing := Swing.new([PlacedBeam.new(beam, origin, direction)], kind)
	if _critical and _critical.strikes(_combo.multiplier):
		swing = swing.as_critical()
	return _inventory.shape(swing, _walls)


## Where the bullets of a swing really end: at a wall, or at the last one they strike. Everything else about
## it stays. One that comes back from a wall must have reached it first.
func let_fly(swing: Swing, targets: Array[Target]) -> Swing:
	var beams: Array[PlacedBeam] = []
	var reaches_wall := true
	for placed in swing.beams:
		var line := placed.beam as LineBeam
		if line == null or not line.is_bullet:
			beams.append(placed)
			continue
		if placed.origin != swing.main.origin and not reaches_wall:
			continue
		var last_front := _front_of_last_struck(placed, targets)
		var way := _way_to_wall(placed)
		if placed == swing.main:
			reaches_wall = way <= last_front
		beams.append(PlacedBeam.new(
			line.ending_at(minf(way, last_front)), placed.origin, placed.direction))
	return Swing.new(beams, swing.kind, swing.is_critical)


func _way_to_wall(placed: PlacedBeam) -> float:
	var wall := _walls.probe(placed.origin, placed.direction, placed.beam.reach)
	return placed.origin.distance_to(wall.point) if wall else placed.beam.reach


## How far a bullet flies until it has struck as many as it can. INF when there are fewer.
func _front_of_last_struck(placed: PlacedBeam, targets: Array[Target]) -> float:
	var fronts: Array[float] = []
	for target in targets:
		if placed.covers(target.position, target.radius):
			var along := (target.position - placed.origin).dot(placed.direction)
			fronts.append(maxf(0.0, along - target.radius))
	if fronts.size() < LineBeam.BULLET_STRIKES:
		return INF
	fronts.sort()
	return fronts[LineBeam.BULLET_STRIKES - 1] + BULLET_DEPTH


## Power multiplies the damage of beams only.
func strike(swing: Swing, targets: Array[Target], power: float = 1.0) -> StrikeReport:
	var report := StrikeReport.new()
	report.is_finisher = swing.is_finisher
	report.throws_back = swing.throws_back
	report.pulls = swing.pulls
	if swing.is_critical:
		power *= CriticalLight.POWER
	for target in _nearest_first(targets, swing.main.origin):
		var beams := swing.beams_covering(target.position, target.radius)
		if beams.is_empty() or not _enemies.has(target.id):
			continue
		var enemy := _enemies[target.id]
		var hit := _hit_with_beams(target, beams, swing.breaks_shields, power)
		report.hits.append(hit)
		if hit.was_image:
			continue
		if swing.is_critical and not report.is_critical and not hit.blocked:
			report.is_critical = true
			report.blasts.append(
				StrikeReport.Blast.critical(target.position, _critical.blast_radius, target.id))
		if hit.died and _inventory.blast and swing.kind != Swing.Kind.ECHO:
			report.blasts.append(StrikeReport.Blast.new(target.position, _element_on(enemy)))
		if hit.died and swing.kind != Swing.Kind.ECHO:
			_burst_if_burning(enemy, target.position, report)
	if _inventory.has(ItemCatalog.CHAIN_SPARK):
		_chain(targets, report)
	_explode_all(targets, report)
	# Last, so that no blow shatters what its own boon has frozen.
	_imbue(_boons.behind(swing), StrikeReport.Source.BEAM, targets, report)
	return report


## Harm that does not come from the player's sword. It still counts as the player's doing.
func damage_enemies(
	ids: Array[int], amount: int, source := StrikeReport.Source.HAZARD
) -> StrikeReport:
	var report := StrikeReport.new()
	for id in ids:
		if _enemies.has(id):
			report.hits.append(_hit(id, amount, source))
	return report


## The path of a dash: the light trail strikes everybody on it, and so does a boon on the dash.
func pass_through(ids: Array[int], targets: Array[Target], trail_damage: int) -> StrikeReport:
	var report := StrikeReport.new()
	if trail_damage > 0:
		report = damage_enemies(ids, trail_damage, StrikeReport.Source.TRAIL)
	var boon := _boons.on(Boon.Move.DASH)
	if boon:
		var harm := damage_enemies(ids, Boon.PATH_DAMAGE, StrikeReport.Source.BOON)
		if not harm.hits.is_empty():
			report.hits.append_array(harm.hits)
			report.boon_worked(boon.id)
			_imbue(boon, StrikeReport.Source.BOON, targets, report)
	return report


## Slows everybody whose body reaches into this circle.
func slow_around(center: Vector2, radius: float, targets: Array[Target]) -> StrikeReport:
	var report := StrikeReport.new()
	for target in targets:
		var is_near := center.distance_to(target.position) <= radius + target.radius
		if is_near and _enemies.has(target.id) and _slow(_enemies[target.id]):
			report.slowed.append(target.id)
	return report


## Over a broken edge. No health and no second life helps down there, but heavy ones hold on once.
func drop(id: int, may_cling := true) -> StrikeReport:
	var report := StrikeReport.new()
	if not _enemies.has(id):
		return report
	var enemy := _enemies[id]
	if may_cling and enemy.kind.clings and not enemy.has_clung:
		enemy.has_clung = true
		enemy.clinging_seconds = CLINGING_SECONDS
		report.clung.append(id)
		return report
	var hit := _hit_of(enemy, id, enemy.health, StrikeReport.Source.HAZARD)
	hit.fell = true
	_slay(enemy, hit)
	report.hits.append(hit)
	return report


## How long the ice still holds this enemy.
func frozen_seconds_of(id: int) -> float:
	return _enemies[id].frozen_seconds


## How long this enemy still walks slowly.
func slow_seconds_of(id: int) -> float:
	return _enemies[id].slow_seconds


## Whoever stands as a statue is back at once, and may rise once more. Returns who that was.
func wake_statues() -> Array[int]:
	var ids: Array[int] = []
	for id in _enemies:
		var enemy := _enemies[id]
		if enemy.is_statue:
			enemy.is_statue = false
			enemy.frozen_seconds = 0.0
			enemy.may_rise = true
			ids.append(id)
	return ids


## Lets every fire go on for this long.
func burn(delta: float, targets: Array[Target]) -> StrikeReport:
	var report := StrikeReport.new()
	for target in targets:
		var enemy: Combatant = _enemies.get(target.id)
		if enemy == null or enemy.burn == null or not enemy.burn.tick(delta):
			continue
		if enemy.burn.leaps:
			report.caught_fire.append_array(_spread_fire(target, targets))
		if enemy.burn.is_over:
			enemy.burn = null
		if not enemy.is_untouchable:
			var damage := Burn.DAMAGE * enemy.kind.share_of(EnemyKind.Element.FIRE)
			if enemy.kind.is_boss:
				damage *= Burn.BOSS_FACTOR
			var hit := _hit(target.id, damage, StrikeReport.Source.BURN)
			report.hits.append(hit)
			if hit.died and _inventory.blast:
				report.blasts.append(
					StrikeReport.Blast.new(target.position, EnemyKind.Element.FIRE))
			if hit.died:
				_burst(target.position, report)
	_explode_all(targets, report)
	return report


## The shapes it can give back, the oldest first.
func blows_written_by(id: int) -> Array[Beam]:
	var blows: Array[Beam] = []
	if _enemies[id].book:
		blows.assign(_enemies[id].book.blows)
	return blows


func kind_of(enemy_id: int) -> EnemyKind:
	return _enemies[enemy_id].kind


## Whoever strikes the real one among its images sees them vanish, as they do when it dies.
## Whoever strikes an image with the sword instead makes all of them real.
func settle_images(report: StrikeReport) -> void:
	var images: Dictionary[StringName, Array] = {}
	var casters: Dictionary[StringName, int] = {}
	for id in _enemies:
		var kind := _enemies[id].kind
		if kind.is_image:
			images.get_or_add(kind.id, []).append(id)
		elif kind.images > 0:
			casters[kind.image] = id
	for image in images:
		if not casters.has(image) or _is_seen_through(casters[image], report):
			report.vanished.append_array(images[image])
			for id: int in images[image]:
				_enemies.erase(id)
			if casters.has(image):
				report.exposed.append(casters[image])
		elif images[image].any(_is_struck_by_sword.bind(report)):
			report.awakened.append_array(images[image])
			for id: int in images[image]:
				_enemies[id] = Combatant.new(EnemyCatalog.find(EnemyCatalog.find(image).wakes_as), 1.0)


## Fire that burns on it since before it split betrays nobody.
func _is_seen_through(caster: int, report: StrikeReport) -> bool:
	return _enemies[caster].is_untouchable or report.hits.any(func(hit: StrikeReport.Hit) -> bool:
		return hit.enemy_id == caster and hit.source != StrikeReport.Source.BURN)


func _is_struck_by_sword(id: int, report: StrikeReport) -> bool:
	return report.hits.any(func(hit: StrikeReport.Hit) -> bool:
		return hit.enemy_id == id and hit.source == StrikeReport.Source.BEAM)


func dash_began() -> void:
	_dash_blow.dash_began()
	if _critical:
		_critical.dash_began()


func break_combo() -> void:
	_combo.break_combo()


func tick(delta: float, is_combo_running: bool, loading_speed := 1.0) -> void:
	_series.tick(delta, loading_speed)
	_dash_blow.tick(delta)
	if _critical:
		_critical.tick(delta)
	for enemy: Combatant in _enemies.values():
		enemy.slow_seconds = maxf(0.0, enemy.slow_seconds - delta)
		enemy.frozen_seconds = maxf(0.0, enemy.frozen_seconds - delta)
		enemy.is_statue = enemy.is_statue and enemy.is_frozen
		enemy.clinging_seconds = maxf(0.0, enemy.clinging_seconds - delta)
		if enemy.stages:
			enemy.stages.tick(delta)
		if enemy.swallowed:
			enemy.swallowed.tick(delta)
		if enemy.light_shield:
			enemy.light_shield.tick(delta)
		enemy.open_seconds = maxf(0.0, enemy.open_seconds - delta)
	if is_combo_running:
		_combo.tick(delta)


## Returns whether the ice took hold.
func _freeze(enemy: Combatant, seconds: float) -> bool:
	if enemy.kind.is_boss or enemy.kind.is_image:
		return false
	enemy.frozen_seconds = seconds * enemy.kind.share_of(EnemyKind.Element.ICE)
	return enemy.is_frozen


## Returns whether the cold took hold.
func _slow(enemy: Combatant) -> bool:
	var seconds := Chill.SECONDS * enemy.kind.share_of(EnemyKind.Element.ICE)
	if enemy.kind.is_image or seconds == 0.0:
		return false
	enemy.slow_seconds = maxf(enemy.slow_seconds, seconds)
	return true


## A fire that was passed on does not leap any further. Returns whether a new one began.
func _catch_fire(enemy: Combatant, leaps := false) -> bool:
	if enemy.burn or enemy.kind.is_image or enemy.kind.share_of(EnemyKind.Element.FIRE) == 0:
		return false
	enemy.burn = Burn.new(leaps)
	return true


func _element_on(enemy: Combatant) -> EnemyKind.Element:
	if enemy.is_frozen:
		return EnemyKind.Element.ICE
	return EnemyKind.Element.FIRE if enemy.burn else EnemyKind.Element.NONE


func _spread_fire(from: Target, targets: Array[Target]) -> Array[int]:
	var caught: Array[int] = []
	for target in targets:
		var gap := from.position.distance_to(target.position) - from.radius - target.radius
		if gap > Burn.LEAP_DISTANCE or not _enemies.has(target.id):
			continue
		if _catch_fire(_enemies[target.id]):
			caught.append(target.id)
	return caught


func _hit_with_beams(
	target: Target, beams: Array[PlacedBeam], breaks_shields: bool, power: float
) -> StrikeReport.Hit:
	var enemy := _enemies[target.id]
	var shield: Shield = null if enemy.is_defenceless else enemy.shield
	var unblocked := beams.filter(func(placed: PlacedBeam) -> bool:
		return shield == null or not shield.blocks(placed.origin - target.position, target.facing))
	if unblocked.is_empty() and not breaks_shields:
		return _block(target.id)
	var broke_shield := unblocked.is_empty()
	if broke_shield:
		shield.shatter()
		unblocked = beams
	var damage := roundi(Swing.strongest(unblocked, target.position, target.radius) * power)
	var hit := _hit(target.id, damage, StrikeReport.Source.BEAM)
	hit.broke_shield = broke_shield
	if _inventory.chill and not hit.died and not hit.blocked:
		hit.slow_seconds = Chill.SECONDS * enemy.kind.share_of(EnemyKind.Element.ICE)
		enemy.slow_seconds = hit.slow_seconds
	return hit


func _block(id: int) -> StrikeReport.Hit:
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = id
	hit.blocked = true
	hit.multiplier = _combo.multiplier
	_combo.register_hit()
	return hit


func _chain(targets: Array[Target], report: StrikeReport) -> void:
	var struck_ids := {}
	for hit in report.hits:
		struck_ids[hit.enemy_id] = not hit.blocked
	var struck: Dictionary[int, Vector2] = {}
	var others: Dictionary[int, Vector2] = {}
	for target in targets:
		if struck_ids.get(target.id, false):
			struck[target.id] = target.position
		elif not struck_ids.has(target.id) and _enemies.has(target.id):
			others[target.id] = target.position
	var frozen := others.keys().filter(func(id: int) -> bool: return _enemies[id].is_frozen)
	for link in Chain.leaps(struck, others, frozen):
		report.chain_links.append(link)
		report.hits.append(_hit(link.target_id, Chain.DAMAGE, StrikeReport.Source.CHAIN))


func _explode_all(targets: Array[Target], report: StrikeReport) -> void:
	for blast in report.blasts:
		_explode(blast, targets, report)
	_forget_the_fallen(report)


func _forget_the_fallen(report: StrikeReport) -> void:
	var is_alive := func(id: int) -> bool: return _enemies.has(id)
	report.froze = report.froze.filter(is_alive)
	report.caught_fire = report.caught_fire.filter(is_alive)


func _burst_if_burning(enemy: Combatant, place: Vector2, report: StrikeReport) -> void:
	if enemy.burn:
		_burst(place, report)


## The ember heart. Whoever falls to its burst does not burst in turn.
func _burst(place: Vector2, report: StrikeReport) -> void:
	if _boons.has(BoonCatalog.EMBER_HEART):
		report.blasts.append(StrikeReport.Blast.of_ember_heart(place))
		report.boon_worked(BoonCatalog.EMBER_HEART)


## Hands the element of a boon to everybody who survived a wound of this source.
## What it does itself sets off no other boon, blast or chain.
func _imbue(
	boon: Boon, source: StrikeReport.Source, targets: Array[Target], report: StrikeReport
) -> void:
	if boon == null:
		return
	var ids := _survivors_of(source, report)
	var is_paired := _boons.is_paired(boon.element)
	var took_hold := false
	match boon.element:
		Boon.Element.FIRE:
			var caught := ids.filter(func(id: int) -> bool: return _catch_fire(_enemies[id], is_paired))
			report.caught_fire.append_array(caught)
			took_hold = not caught.is_empty()
		Boon.Element.ICE:
			took_hold = _chill(ids, _frost_of(boon, is_paired), report)
		Boon.Element.SPARK:
			took_hold = _let_sparks_leap(
				ids, targets, Boon.PAIRED_SPARK_LEAPS if is_paired else Boon.SPARK_LEAPS, report)
			_forget_the_fallen(report)
	if took_hold:
		report.boon_worked(boon.id)


## Whoever has just turned to ice is not among them.
func _survivors_of(source: StrikeReport.Source, report: StrikeReport) -> Array[int]:
	var ids: Array[int] = []
	for hit in report.hits:
		var is_wounded := hit.source == source and not (hit.blocked or hit.was_image or hit.became_statue)
		if is_wounded and _enemies.has(hit.enemy_id):
			ids.append(hit.enemy_id)
	return ids


## How long this boon of ice freezes. Zero when it only slows.
func _frost_of(boon: Boon, is_paired: bool) -> float:
	if boon.move == Boon.Move.SPECIAL:
		return Frost.SECONDS
	return Boon.FROST_SECONDS if is_paired else 0.0


## Whoever does not freeze is slowed. Returns whether the ice took hold of anybody.
func _chill(ids: Array[int], frost_seconds: float, report: StrikeReport) -> bool:
	var took_hold := false
	for id in ids:
		if frost_seconds > 0.0 and _freeze(_enemies[id], frost_seconds):
			report.froze.append(id)
			took_hold = true
		elif _slow(_enemies[id]):
			report.slowed.append(id)
			took_hold = true
	return took_hold


## From each of these to those nearest to it. Nobody is struck by two sparks of one blow.
func _let_sparks_leap(
	ids: Array[int], targets: Array[Target], most: int, report: StrikeReport
) -> bool:
	var statues := {}
	for hit in report.hits:
		if hit.became_statue:
			statues[hit.enemy_id] = true
	var places: Dictionary[int, Vector2] = {}
	var others: Dictionary[int, Vector2] = {}
	for target in targets:
		places[target.id] = target.position
		if _enemies.has(target.id) and not statues.has(target.id):
			others[target.id] = target.position
	for id in ids:
		var in_reach := others.duplicate()
		in_reach.erase(id)
		var frozen := in_reach.keys().filter(func(other: int) -> bool: return _enemies[other].is_frozen)
		for link in Chain.leaps({id: places[id]}, in_reach, frozen, most):
			others.erase(link.target_id)
			report.sparks.append(link)
			report.hits.append(_hit(link.target_id, Boon.SPARK_DAMAGE, StrikeReport.Source.BOON))
	return not report.sparks.is_empty()


func _explode(blast: StrikeReport.Blast, targets: Array[Target], report: StrikeReport) -> void:
	for target in _nearest_first(targets, blast.center):
		if not (
			_enemies.has(target.id)
			and target.id != blast.spared_id
			and blast.covers(target.position, target.radius)
		):
			continue
		var hit := _hit(target.id, blast.damage, StrikeReport.Source.BLAST)
		report.hits.append(hit)
		if hit.died or hit.blocked:
			continue
		var enemy := _enemies[target.id]
		match blast.element:
			EnemyKind.Element.ICE:
				if not target.id in report.froze and _freeze(enemy, Frost.SECONDS):
					report.froze.append(target.id)
			EnemyKind.Element.FIRE:
				if _catch_fire(enemy):
					report.caught_fire.append(target.id)


func _nearest_first(targets: Array[Target], from: Vector2) -> Array[Target]:
	var sorted := targets.duplicate()
	sorted.sort_custom(func(a: Target, b: Target) -> bool:
		return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	return sorted


func _hit(id: int, damage: int, source: StrikeReport.Source) -> StrikeReport.Hit:
	var enemy := _enemies[id]
	if enemy.is_untouchable:
		return _block(id)
	if enemy.kind.is_image:
		return _pass_through(id, source)
	if enemy.light_shield and enemy.light_shield.is_up:
		if source == StrikeReport.Source.BEAM:
			enemy.light_shield.wear_down()
		return _block(id)
	if enemy.open_seconds > TIME_TOLERANCE:
		damage *= OPEN_FACTOR
	var is_brittle := enemy.slow_seconds > TIME_TOLERANCE and _inventory.has(ItemCatalog.BRITTLE_ICE)
	if is_brittle:
		damage = roundi(damage * BRITTLE_FACTOR)
	if enemy.is_frozen:
		damage = maxi(damage, enemy.health)
	var becomes_statue := _turns_to_ice(enemy, damage, source)
	if not becomes_statue:
		enemy.health -= damage
	if enemy.stages:
		enemy.stages.weakened_to(enemy.health_ratio)
		enemy.settle_shield()
	var hit := _hit_of(enemy, id, damage, source)
	hit.shattered = enemy.is_frozen
	hit.broke_statue = enemy.is_statue
	hit.was_brittle = is_brittle
	hit.became_statue = becomes_statue
	if becomes_statue:
		_become_statue(enemy)
	if enemy.health <= 0:
		_slay(enemy, hit)
	else:
		_combo.register_hit()
	return hit


func _hit_of(
	enemy: Combatant, id: int, damage: int, source: StrikeReport.Source
) -> StrikeReport.Hit:
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = id
	hit.damage = damage
	hit.source = source
	hit.multiplier = 1 if enemy.kind.is_boss else _combo.multiplier
	return hit


func _slay(enemy: Combatant, hit: StrikeReport.Hit) -> void:
	hit.died = true
	hit.was_elite = enemy.kind.is_elite
	hit.cost = enemy.kind.cost
	hit.points_awarded = _score.add(enemy.kind.points, hit.multiplier, _greed())
	hit.gold = roundi(enemy.kind.gold * _combo.gold_factor * _greed())
	_enemies.erase(hit.enemy_id)
	_combo.register_kill()


func _pass_through(id: int, source: StrikeReport.Source) -> StrikeReport.Hit:
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = id
	hit.source = source
	hit.multiplier = _combo.multiplier
	hit.was_image = true
	return hit


func _become_statue(enemy: Combatant) -> void:
	enemy.may_rise = false
	if enemy.stages:
		enemy.health = roundi(enemy.most_health * RISEN_BOSS_HEALTH)
		enemy.burn = null
		enemy.stages.rise()
		return
	enemy.is_statue = true
	enemy.health = enemy.most_health
	enemy.frozen_seconds = Frost.STATUE_SECONDS


## Whether this blow would slay somebody who rises again. Fire and ice prevent it, except for a boss.
func _turns_to_ice(enemy: Combatant, damage: int, source: StrikeReport.Source) -> bool:
	if enemy.kind.is_boss:
		return enemy.may_rise and damage >= enemy.health
	return (
		enemy.may_rise
		and damage >= enemy.health
		and damage < enemy.most_health * OVERKILL_FACTOR
		and not enemy.is_frozen
		and enemy.burn == null
		and source != StrikeReport.Source.BURN
	)


## Raises points and gold alike.
func _greed() -> float:
	return GREED_BONUS if _inventory.has(ItemCatalog.GREEDY_LIGHT) else 1.0
