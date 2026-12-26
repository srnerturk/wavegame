class_name FrostShell
extends IceCrystals
## The ice that holds one enemy.

const CRYSTALS := 8


static func create(body_radius: float) -> FrostShell:
	var shell := FrostShell.new()
	var places: Array[Transform3D] = []
	var delays := PackedFloat32Array()
	for i in CRYSTALS:
		var at := Vector2.from_angle(TAU * (i + randf() * 0.5) / CRYSTALS) * body_radius * randf_range(0.8, 1.15)
		var size := body_radius / 0.4
		places.append(_leaning(at, randf_range(0.1, 0.4), size * randf_range(0.55, 1.05), size * randf_range(0.8, 1.2)))
		delays.append(randf() * 0.08)
	shell._stand_at(places, delays)
	return shell
