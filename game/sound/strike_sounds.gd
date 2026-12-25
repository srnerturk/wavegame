class_name StrikeSounds
## Which sounds a swing and its strike make.

const SWING := "swing_%s"
const FINISHER_SWING := &"swing_finisher"
const HEAVY_SHOT := &"pistol_heavy"
const FAN := &"pistol_fan"
## Weapons whose last blow of a series is a sound of its own, and not the usual one with a surge.
const OWN_FINISHERS: Dictionary[StringName, StringName] = {&"antique_pistol": HEAVY_SHOT}
## Weapons whose second move does not sound like their swing.
const OWN_THROWS: Dictionary[StringName, StringName] = {&"antique_pistol": FAN}
const REFLECTION := &"mirror_flash"
const ECHO_BOOST_DB := -6.0
const HIT := &"hit_beam"
const FINISHER_HIT := &"hit_finisher"
const BLOCK := &"shield_block"
const BROKEN_SHIELD := &"shield_break"
const CHILL := &"ice_chill"
const FREEZE := &"soldier_freeze"
const SHATTER := &"statue_break"
const TRAIL := &"light_trail"
const CHAIN := &"chain_spark"
const BLAST := &"ember_seed_blast"
## The elements of the boons, as they reach an enemy. Heard often, so they are short and quiet.
const TOUCH_FIRE := &"touch_fire"
const TOUCH_ICE := &"touch_ice"
const TOUCH_SPARK := &"touch_spark"
## The glass of a reflection rings for a critical blow too.
const CRITICAL := &"mirror_flash"
const IMAGES_AWAKE := &"images_awake"
## Over a broken edge, into the deep.
const FALL := &"edge_fall"
const CLING := &"edge_cling"
const DEATH := &"enemy_death"
const CROWD_DEATH := &"enemy_death_crowd"
## From this many deaths on, one great shatter replaces the single ones.
const CROWD := 4
const MOST_CROWD_BOOST_DB := 4.0
const CROWD_BOOST_DB_PER_DEATH := 0.5
const MOST_SEMITONES := 3


static func swing(sword_id: StringName, released: Swing) -> Array[StringName]:
	var sounds: Array[StringName] = [StringName(SWING % sword_id)]
	if released.is_finisher and OWN_FINISHERS.has(sword_id):
		sounds = [OWN_FINISHERS[sword_id]]
	elif released.is_finisher or released.kind == Swing.Kind.DASH:
		sounds.append(FINISHER_SWING)
	if released.beams.any(
		func(placed: PlacedBeam) -> bool: return placed.origin != released.main.origin):
		sounds.append(REFLECTION)
	return sounds


## The light leaves the blade with a ring.
static func throw(sword_id: StringName) -> Array[StringName]:
	if OWN_THROWS.has(sword_id):
		return [OWN_THROWS[sword_id]]
	return [StringName(SWING % sword_id), REFLECTION]


## A weapon that comes back sings.
static func recall() -> Array[StringName]:
	return [REFLECTION]


static func landing(sword_id: StringName) -> Array[StringName]:
	return [StringName(SWING % sword_id), FINISHER_SWING]


## Against a wall or another enemy.
static func crash() -> Array[StringName]:
	return [BLOCK]


static func swing_boost_db(released: Swing) -> float:
	return ECHO_BOOST_DB if released.kind == Swing.Kind.ECHO else 0.0


static func is_hit_heard(report: StrikeReport) -> bool:
	return report.hits.any(func(blow: StrikeReport.Hit) -> bool: return not blow.blocked)


static func hit(report: StrikeReport) -> StringName:
	return FINISHER_HIT if report.is_finisher or report.is_critical else HIT


## What a strike does beyond wounding and killing, each heard once however many it touches.
static func aftermath(report: StrikeReport) -> Array[StringName]:
	var sounds: Array[StringName] = []
	if report.hits.any(func(blow: StrikeReport.Hit) -> bool: return blow.blocked):
		sounds.append(BLOCK)
	if report.hits.any(func(blow: StrikeReport.Hit) -> bool: return blow.broke_shield):
		sounds.append(BROKEN_SHIELD)
	if report.caught_fire:
		sounds.append(TOUCH_FIRE)
	if report.slowed:
		sounds.append(TOUCH_ICE)
	elif report.hits.any(func(blow: StrikeReport.Hit) -> bool:
		return blow.slow_seconds > 0.0 and not blow.died and not blow.became_statue):
		sounds.append(CHILL)
	if report.froze or report.hits.any(func(blow: StrikeReport.Hit) -> bool: return blow.became_statue):
		sounds.append(FREEZE)
	if report.hits.any(func(blow: StrikeReport.Hit) -> bool: return blow.shattered):
		sounds.append(SHATTER)
	if report.hits.any(
		func(blow: StrikeReport.Hit) -> bool: return blow.source == StrikeReport.Source.TRAIL):
		sounds.append(TRAIL)
	if not report.clung.is_empty():
		sounds.append(CLING)
	if report.chain_links:
		sounds.append(CHAIN)
	if report.sparks:
		sounds.append(TOUCH_SPARK)
	if report.exposed or report.hits.any(func(blow: StrikeReport.Hit) -> bool: return blow.was_image):
		sounds.append(REFLECTION)
	if not report.awakened.is_empty():
		sounds.append(IMAGES_AWAKE)
	if report.is_critical:
		sounds.append(CRITICAL)
	if report.blasts.any(func(blast: StrikeReport.Blast) -> bool: return not blast.is_critical):
		sounds.append(BLAST)
	return sounds


static func deaths(report: StrikeReport) -> Array[StringName]:
	var sounds: Array[StringName] = []
	if report.kill_count >= CROWD:
		sounds.append(CROWD_DEATH)
		return sounds
	for blow in report.hits:
		if blow.died:
			sounds.append(FALL if blow.fell else DEATH)
	return sounds


static func crowd_boost_db(kill_count: int) -> float:
	return clampf((kill_count - CROWD) * CROWD_BOOST_DB_PER_DEATH, 0.0, MOST_CROWD_BOOST_DB)


## Rises by a semitone with every combo tier.
static func hit_pitch(tier: int) -> float:
	return pow(2.0, mini(tier, MOST_SEMITONES) / 12.0)
