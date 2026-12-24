class_name Fork
extends ShapeEffect
## Splits weaker beams off the sword's own.


func order() -> Order:
	return Order.FORK


func apply(swing: Swing, _walls: WallProbe) -> Swing:
	var main := swing.main
	return swing.with_added(main.beam.forked(main.origin, main.direction))
