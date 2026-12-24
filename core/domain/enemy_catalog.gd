class_name EnemyCatalog
extends RefCounted
## Every enemy the game knows.

const RUNNER := &"runner"
const SWARMLING := &"swarmling"
const ARCHER := &"archer"
const BOMBER := &"bomber"
const SHIELDBEARER := &"shieldbearer"
const EMBER_MAGE := &"ember_mage"
const EMBER_GOLEM := &"ember_golem"

static var _kinds: Dictionary[StringName, EnemyKind] = _index([
	EnemyKind.new(RUNNER, 10, 30).as_horde(1.0, 1),
	EnemyKind.new(SWARMLING, 5, 15).as_horde(0.5, 5),
	EnemyKind.new(ARCHER, 15, 60).as_special(2.0, 3, 4),
	EnemyKind.new(BOMBER, 15, 60).as_special(2.0, 5, 4),
	EnemyKind.new(SHIELDBEARER, 40, 100).as_special(3.0, 6, 3).with_shield(),
	EnemyKind.new(EMBER_MAGE, 30, 120).as_special(3.0, 8, 2),
	EnemyKind.new(EMBER_GOLEM, 900, 5000).as_boss(),
])


static func find(id: StringName) -> EnemyKind:
	return _kinds[id]


static func specials_known_in(room_number: int) -> Array[EnemyKind]:
	return _kinds.values().filter(func(kind: EnemyKind) -> bool:
		return not kind.is_horde and not kind.is_boss and kind.first_room <= room_number)


static func _index(kinds: Array[EnemyKind]) -> Dictionary[StringName, EnemyKind]:
	var index: Dictionary[StringName, EnemyKind] = {}
	for kind in kinds:
		index[kind.id] = kind
	return index
