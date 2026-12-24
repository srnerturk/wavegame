class_name FrostRing
extends IceCrystals
## Crystals that follow the wave of ice outwards, taller towards its edge.

## Share of the reach, how many crystals stand there, and how tall they are.
const RINGS := [[0.35, 9, 0.5], [0.65, 16, 0.75], [0.93, 26, 1.15]]
const STAY_SECONDS := 0.75


static func create(reach: float) -> FrostRing:
	var ring := FrostRing.new()
	var places: Array[Transform3D] = []
	var delays := PackedFloat32Array()
	for circle: Array in RINGS:
		var share: float = circle[0]
		var count: int = circle[1]
		var tall: float = circle[2]
		for i in count:
			var angle := TAU * (i + randf_range(-0.3, 0.3)) / count
			var at := Vector2.from_angle(angle) * reach * (share + randf_range(-0.05, 0.05))
			places.append(_leaning(at, randf_range(0.2, 0.55), tall * randf_range(0.6, 1.15), randf_range(0.8, 1.4)))
			delays.append(share * SpellEffect.SPREAD_SECONDS)
	ring._stand_at(places, delays)
	return ring


func _ready() -> void:
	super()
	create_tween().tween_callback(melt).set_delay(STAY_SECONDS)
