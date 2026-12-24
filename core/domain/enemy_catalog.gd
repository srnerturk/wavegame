class_name EnemyCatalog
extends RefCounted
## Every enemy the game knows.

const RUNNER := &"runner"
const SWARMLING := &"swarmling"
const ARCHER := &"archer"
const BOMBER := &"bomber"
const SHIELDBEARER := &"shieldbearer"
const EMBER_MAGE := &"ember_mage"
const FROSTLING := &"frostling"
const EMBERLING := &"emberling"
const ELITE_RUNNER := &"elite_runner"
const ELITE_ARCHER := &"elite_archer"
const ELITE_SHIELDBEARER := &"elite_shieldbearer"
const FROZEN_SOLDIER := &"frozen_soldier"
const SNOW_WOLF := &"snow_wolf"
const RAMPART_ARCHER := &"rampart_archer"
const BELL_RINGER := &"bell_ringer"
const ELITE_RAMPART_ARCHER := &"elite_rampart_archer"
const ELITE_SOLDIER := &"elite_soldier"
const EMBER_GOLEM := &"ember_golem"
const DAWNLESS_COMMANDER := &"dawnless_commander"

static var _kinds: Dictionary[StringName, EnemyKind] = _index([
	EnemyKind.new(RUNNER, 10, 30).as_horde(1.0, 1),
	EnemyKind.new(SWARMLING, 5, 15).as_horde(0.5, 5),
	EnemyKind.new(ARCHER, 15, 60).as_special(2.0, 4),
	EnemyKind.new(BOMBER, 15, 60).as_special(2.0, 4),
	EnemyKind.new(SHIELDBEARER, 40, 100).as_special(3.0, 3).with_shield(),
	EnemyKind.new(EMBER_MAGE, 30, 120).as_special(3.0, 2),
	EnemyKind.new(FROSTLING, 20, 60).as_special(2.0, 4).resisting(EnemyKind.Element.ICE),
	EnemyKind.new(EMBERLING, 20, 60).as_special(2.0, 4).resisting(EnemyKind.Element.FIRE),
	EnemyKind.new(FROZEN_SOLDIER, 10, 45).as_horde(1.5, 1).rising_again(),
	EnemyKind.new(SNOW_WOLF, 10, 25).as_horde(1.0, 3),
	EnemyKind.new(RAMPART_ARCHER, 15, 70).as_special(2.5, 3).on_high_ground(),
	EnemyKind.new(BELL_RINGER, 25, 120).as_special(3.0, 1),
	EnemyKind.new(EMBER_GOLEM, 900, 5000).as_boss(),
	EnemyKind.new(DAWNLESS_COMMANDER, 1000, 8000).as_boss([0.5]).rising_again(),
])


static func find(id: StringName) -> EnemyKind:
	return _kinds[id]


static func _index(kinds: Array[EnemyKind]) -> Dictionary[StringName, EnemyKind]:
	var index: Dictionary[StringName, EnemyKind] = {}
	for kind in kinds:
		index[kind.id] = kind
	for elite: EnemyKind in [
		index[RUNNER].to_elite(ELITE_RUNNER, 50, 3.0),
		index[FROZEN_SOLDIER].to_elite(ELITE_SOLDIER, 50, 5.0),
		index[ARCHER].to_elite(ELITE_ARCHER, 45, 4.0),
		index[RAMPART_ARCHER].to_elite(ELITE_RAMPART_ARCHER, 45, 4.5),
		index[SHIELDBEARER].to_elite(ELITE_SHIELDBEARER, 120, 6.0),
	]:
		index[elite.id] = elite
	return index
