class_name WeaponHand
## Where the weapon of the knight is now, for light that runs into it or falls out of it.

## From the fist to the part of the weapon that shines.
const ABOVE_FIST := 0.2


static func place_of(bearer: Player) -> Vector3:
	var body: CharacterModel = bearer.get_node("Body")
	return body.hand_place(CharacterModel.RIGHT_HAND) + Vector3.UP * ABOVE_FIST
