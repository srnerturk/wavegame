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
const MIRAGE := &"mirage"
const MIRAGE_IMAGE := &"mirage_image"
## What an image becomes when it is struck instead of the real one.
const MIRAGE_TWIN := &"mirage_twin"
const ELITE_MIRAGE := &"elite_mirage"
const ELITE_MIRAGE_IMAGE := &"elite_mirage_image"
const PAGE_CREATURE := &"page_creature"
const LOOSE_PAGE := &"loose_page"
const SCRIBE := &"scribe"
const ELITE_SCRIBE := &"elite_scribe"
const BLIND_LIBRARIAN := &"blind_librarian"
const ELITE_LIBRARIAN := &"elite_librarian"
const MIMIC := &"mimic"
## Puts out the candles while the Shadow Sage holds their light.
const SNUFFER := &"snuffer"
const SAGE_IMAGE := &"sage_image"
const SAGE_TWIN := &"sage_twin"
## An empty suit of armour that still stands guard in the broken palace.
const HOLLOW_ARMOUR := &"hollow_armour"
## A small gargoyle that leaps from the edge.
const STONE_WHELP := &"stone_whelp"
## Runs straight ahead and cannot stop, not even at the end of the floor.
const RAM_BEARER := &"ram_bearer"
## Pulls the knight in with an anchor.
const CHAIN_WARDEN := &"chain_warden"
const ELITE_HOLLOW_ARMOUR := &"elite_hollow_armour"
const ELITE_RAM_BEARER := &"elite_ram_bearer"
const ELITE_CHAIN_WARDEN := &"elite_chain_warden"
## Tired of burying the knight again and again.
const GRAVEDIGGER := &"gravedigger"
const EMBER_GOLEM := &"ember_golem"
const DAWNLESS_COMMANDER := &"dawnless_commander"
const SHADOW_SAGE := &"shadow_sage"
const CROWNED_KING := &"crowned_king"

static var _kinds: Dictionary[StringName, EnemyKind] = _index([
	EnemyKind.new(RUNNER, 10, 30).as_horde(1.0, 1),
	EnemyKind.new(SWARMLING, 5, 15).as_horde(0.5, 5),
	EnemyKind.new(ARCHER, 15, 60).as_special(2.0, 4),
	EnemyKind.new(BOMBER, 15, 60).as_special(2.0, 4),
	EnemyKind.new(SHIELDBEARER, 40, 100).as_special(3.0, 3).with_shield().clinging(),
	EnemyKind.new(EMBER_MAGE, 30, 120).as_special(3.0, 2),
	EnemyKind.new(FROSTLING, 20, 60).as_special(2.0, 4).resisting(EnemyKind.Element.ICE),
	EnemyKind.new(EMBERLING, 20, 60).as_special(2.0, 4).resisting(EnemyKind.Element.FIRE),
	EnemyKind.new(FROZEN_SOLDIER, 10, 45).as_horde(1.5, 1).rising_again(),
	EnemyKind.new(SNOW_WOLF, 10, 25).as_horde(1.0, 3),
	EnemyKind.new(RAMPART_ARCHER, 15, 70).as_special(2.5, 3).on_high_ground(),
	EnemyKind.new(BELL_RINGER, 25, 120).as_special(3.0, 1),
	EnemyKind.new(MIRAGE, 30, 170).as_special(6.0, 1).with_images(2, MIRAGE_IMAGE),
	EnemyKind.new(MIRAGE_IMAGE, 1, 0).with_body_of(MIRAGE).as_image(MIRAGE_TWIN),
	EnemyKind.new(ELITE_MIRAGE_IMAGE, 1, 0).with_body_of(MIRAGE).as_image(MIRAGE_TWIN),
	EnemyKind.new(MIRAGE_TWIN, 20, 10).with_body_of(MIRAGE),
	EnemyKind.new(PAGE_CREATURE, 10, 30).as_horde(1.0, 1),
	EnemyKind.new(LOOSE_PAGE, 5, 15).as_horde(0.5, 5).with_body_of(PAGE_CREATURE),
	EnemyKind.new(SCRIBE, 40, 120).as_special(4.0, 3).with_pages(1),
	EnemyKind.new(BLIND_LIBRARIAN, 70, 180).as_special(6.0, 1),
	EnemyKind.new(MIMIC, 60, 300).as_special(6.0, 1).lurking(),
	EnemyKind.new(SNUFFER, 5, 0),
	EnemyKind.new(SAGE_IMAGE, 1, 0).as_image(SAGE_TWIN),
	EnemyKind.new(SAGE_TWIN, 40, 0).with_body_of(SAGE_IMAGE),
	EnemyKind.new(HOLLOW_ARMOUR, 20, 45).as_horde(1.5, 1),
	EnemyKind.new(STONE_WHELP, 10, 25).as_horde(1.0, 3),
	EnemyKind.new(RAM_BEARER, 60, 150).as_special(5.0, 2).clinging(),
	EnemyKind.new(CHAIN_WARDEN, 60, 140).as_special(4.5, 2).clinging(),
	EnemyKind.new(GRAVEDIGGER, 350, 1000).as_boss([]),
	EnemyKind.new(EMBER_GOLEM, 900, 5000).as_boss(),
	EnemyKind.new(DAWNLESS_COMMANDER, 1000, 8000).as_boss([0.5]).rising_again(),
	EnemyKind.new(SHADOW_SAGE, 2000, 10000).as_boss([0.65, 0.3]).with_images(2, SAGE_IMAGE),
	EnemyKind.new(CROWNED_KING, 2500, 15000).as_boss([0.65, 0.3]).shielded_in(2),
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
		index[MIRAGE].to_elite(ELITE_MIRAGE, 70, 9.0).with_images(3, ELITE_MIRAGE_IMAGE),
		index[SCRIBE].to_elite(ELITE_SCRIBE, 80, 7.0).with_pages(2),
		index[BLIND_LIBRARIAN].to_elite(ELITE_LIBRARIAN, 150, 9.0),
		index[HOLLOW_ARMOUR].to_elite(ELITE_HOLLOW_ARMOUR, 70, 5.0),
		index[RAM_BEARER].to_elite(ELITE_RAM_BEARER, 150, 9.0),
		index[CHAIN_WARDEN].to_elite(ELITE_CHAIN_WARDEN, 120, 8.0),
	]:
		index[elite.id] = elite
	# It has to look like the one that cast it.
	index[ELITE_MIRAGE_IMAGE].is_elite = true
	return index
