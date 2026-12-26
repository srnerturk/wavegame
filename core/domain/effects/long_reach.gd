class_name LongReach
extends ShapeEffect
## Stretches the sword's beam. Runs first, so later effects inherit the longer reach.

const REACH_FACTOR := 1.3


func order() -> Order:
	return Order.REACH


func apply(swing: Swing, _walls: WallProbe) -> Swing:
	var main := swing.main
	var longer := PlacedBeam.new(main.beam.lengthened(REACH_FACTOR), main.origin, main.direction)
	return Swing.new([longer], swing.kind, swing.is_critical)
