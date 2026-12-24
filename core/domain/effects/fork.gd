class_name Fork
extends ShapeEffect
## Adds a weaker arc on each side of the sword's beam.

const SIDE_ARC_DEGREES := 40.0


func order() -> Order:
	return Order.FORK


func apply(swing: Swing, _walls: WallProbe) -> Swing:
	var main := swing.main
	var side := main.beam.halved().with_arc(SIDE_ARC_DEGREES)
	var turn := deg_to_rad((main.beam.arc_degrees + SIDE_ARC_DEGREES) / 2.0)
	return swing.with_added([
		PlacedBeam.new(side, main.origin, main.direction.rotated(-turn)),
		PlacedBeam.new(side, main.origin, main.direction.rotated(turn)),
	])
