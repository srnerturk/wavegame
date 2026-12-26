class_name FrostSpines
extends IceCrystals
## Crystals of the knight's own frost, wherever a blow has passed.

## They grow in tufts: a tall one and those that lean on it, as shares of its height.
const TUFT: Array[float] = [1.0, 0.62, 0.4]
const TUFT_RADIUS := 0.13


## Each spot is a place on the ground plane, and in z when it grows, in seconds.
static func create(spots: Array[Vector3], tall: float, stay_seconds: float) -> FrostSpines:
	var spines := FrostSpines.new()
	var places: Array[Transform3D] = []
	var delays := PackedFloat32Array()
	for spot in spots:
		var size := tall * randf_range(0.6, 1.25)
		for share in TUFT:
			var aside := Vector2.from_angle(randf() * TAU) * TUFT_RADIUS * (1.0 - share)
			var place := Vector2(spot.x, spot.y) + aside * 2.0
			places.append(_leaning(place, randf_range(0.1, 0.5), size * share, randf_range(0.45, 0.75) * sqrt(tall)))
			delays.append(spot.z + (1.0 - share) * 0.08)
	spines._stand_at(places, delays)
	spines.create_tween().tween_callback(spines.melt).set_delay(stay_seconds)
	return spines
