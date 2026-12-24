class_name Mirror
extends ShapeEffect
## Bounces the sword's beam once off a wall.


func order() -> Order:
	return Order.MIRROR


func apply(swing: Swing, walls: WallProbe) -> Swing:
	var main := swing.main
	var reflected := main.beam.reflected(main.origin, main.direction, walls)
	return swing.with_added([reflected]) if reflected else swing
