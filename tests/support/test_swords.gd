class_name TestSwords
## Swords with the designed numbers, built without content files.


static func dawn() -> Sword:
	return arc(120.0)


static func arc(degrees: float) -> Sword:
	return Sword.new(ArcBeam.new(4.0, degrees, 10), 2.5, BurstBeam.new(7.0, 40), ThrownLight.new(8.0, 2.4, 15))


static func spear() -> Sword:
	return Sword.new(LineBeam.new(9.0, 1.0, 14), 1.8, LineBeam.new(24.0, 3.0, 60))


static func hammer() -> Sword:
	return Sword.new(BurstBeam.new(3.5, 24), 1.0, BurstBeam.new(5.0, 80))
