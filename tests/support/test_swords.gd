class_name TestSwords
## Swords with the designed numbers, built without content files.


static func dawn() -> Sword:
	return arc(120.0)


static func arc(degrees: float) -> Sword:
	return Sword.new(ArcBeam.new(4.0, degrees, 10), 2.5, BurstBeam.new(7.0, 40), SecondMove.new(SecondMove.Kind.THROW, 8.0, 2.4, 15, 2.5))


static func spear() -> Sword:
	return Sword.new(LineBeam.new(9.0, 1.0, 14), 1.8, LineBeam.new(24.0, 3.0, 60))


## Six shots of light, and then it has to be loaded.
static func pistol() -> Sword:
	return Sword.new(
		LineBeam.bullet(10.0, 0.7, 13), 3.2, LineBeam.new(24.0, 2.0, 50),
		SecondMove.new(SecondMove.Kind.SCATTER, 10.0, 0.7, 20, 1.4), 6, 1.4)


static func with_second_move(move: SecondMove) -> Sword:
	return Sword.new(ArcBeam.new(4.0, 120.0, 10), 2.5, BurstBeam.new(7.0, 40), move)


static func hammer() -> Sword:
	return Sword.new(BurstBeam.new(3.5, 24), 1.0, BurstBeam.new(5.0, 80))
