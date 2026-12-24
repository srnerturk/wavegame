class_name Swing
extends RefCounted
## Every beam released by one swing. The first one is the sword's own.

var beams: Array[PlacedBeam]:
	get:
		return _beams

var main: PlacedBeam:
	get:
		return _beams[0]

var is_finisher: bool:
	get:
		return main.beam.is_finisher

var _beams: Array[PlacedBeam]


func _init(p_beams: Array[PlacedBeam]) -> void:
	_beams = p_beams


static func single(beam: Beam, origin: Vector2, direction: Vector2) -> Swing:
	return Swing.new([PlacedBeam.new(beam, origin, direction)])


func with_added(extra: Array[PlacedBeam]) -> Swing:
	return Swing.new(_beams + extra)


## Overlapping beams do not add up: the strongest one counts. Zero means a miss.
func damage_to(target: Vector2, target_radius: float) -> int:
	return strongest(beams_covering(target, target_radius))


func beams_covering(target: Vector2, target_radius: float) -> Array[PlacedBeam]:
	return _beams.filter(func(placed: PlacedBeam) -> bool: return placed.covers(target, target_radius))


static func strongest(candidates: Array[PlacedBeam]) -> int:
	var highest := 0
	for placed in candidates:
		highest = maxi(highest, placed.beam.damage)
	return highest
