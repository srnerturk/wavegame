class_name GroundPlane
extends PlaneMesh
## A plane with enough corners to bend over stairs and edges.

const GRAIN := 0.25


## The grain is how far its corners lie apart, before the plane is scaled.
func cover(area: Vector2, grain := GRAIN) -> void:
	size = area
	subdivide_width = ceili(area.x / grain)
	subdivide_depth = ceili(area.y / grain)
