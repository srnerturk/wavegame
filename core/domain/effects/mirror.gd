class_name Mirror
extends ShapeEffect
## Bounces the sword's beam once off the wall it points at.


func order() -> Order:
	return Order.MIRROR


func apply(swing: Swing, walls: WallProbe) -> Swing:
	var main := swing.main
	var contact := walls.probe(main.origin, main.direction, main.beam.reach)
	if contact == null:
		return swing
	var reflected := main.direction.bounce(contact.normal)
	return swing.with_added([PlacedBeam.new(main.beam.halved(), contact.point, reflected)])
