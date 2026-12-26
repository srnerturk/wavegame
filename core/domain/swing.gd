class_name Swing
extends RefCounted
## Every beam released by one swing. The first one is the sword's own.

enum Kind { SLASH, ECHO, SPECIAL, DASH, THROWN, LANDING, PULL, SCATTERED }

var beams: Array[PlacedBeam]:
	get:
		return _beams

var main: PlacedBeam:
	get:
		return _beams[0]

var is_finisher: bool:
	get:
		return main.beam.is_finisher

var kind: Kind:
	get:
		return _kind

var breaks_shields: bool:
	get:
		return is_finisher or _kind in [Kind.SPECIAL, Kind.SCATTERED]

## Whether those who survive it fly away from it.
var throws_back: bool:
	get:
		return _kind in [Kind.DASH, Kind.LANDING, Kind.SCATTERED] or (is_finisher and _kind == Kind.SLASH)

## Whether those who survive it are drawn to where it came from.
var pulls: bool:
	get:
		return _kind == Kind.PULL

## Whether somebody who cannot see hears it.
var is_loud: bool:
	get:
		return _kind in [Kind.SPECIAL, Kind.LANDING] or (is_finisher and _kind == Kind.SLASH)

var is_critical: bool:
	get:
		return _is_critical

var _beams: Array[PlacedBeam]
var _kind: Kind
var _is_critical: bool


func _init(p_beams: Array[PlacedBeam], p_kind := Kind.SLASH, p_is_critical := false) -> void:
	_beams = p_beams
	_kind = p_kind
	_is_critical = p_is_critical


static func single(beam: Beam, origin: Vector2, direction: Vector2) -> Swing:
	return Swing.new([PlacedBeam.new(beam, origin, direction)])


static func special(beam: Beam, origin: Vector2, direction: Vector2) -> Swing:
	return Swing.new([PlacedBeam.new(beam, origin, direction)], Kind.SPECIAL)


func as_critical() -> Swing:
	return Swing.new(_beams, _kind, true)


func echoed() -> Swing:
	return Swing.new(_beams, Kind.ECHO)


func with_added(extra: Array[PlacedBeam]) -> Swing:
	return Swing.new(_beams + extra, _kind, _is_critical)


## Overlapping beams do not add up: the strongest one counts. Zero means a miss.
func damage_to(target: Vector2, target_radius: float) -> int:
	return strongest(beams_covering(target, target_radius), target, target_radius)


func beams_covering(target: Vector2, target_radius: float) -> Array[PlacedBeam]:
	return _beams.filter(func(placed: PlacedBeam) -> bool: return placed.covers(target, target_radius))


static func strongest(candidates: Array[PlacedBeam], target: Vector2, target_radius: float) -> int:
	var highest := 0
	for placed in candidates:
		highest = maxi(highest, placed.damage_to(target, target_radius))
	return highest
