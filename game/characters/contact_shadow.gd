class_name ContactShadow
extends MeshInstance3D
## The soft shade right under a body.

## Shared by every body.
const MATERIAL := preload("res://game/characters/contact_shadow.tres")
const HEIGHT := 0.02
## How far it reaches, compared to the body that throws it.
const SPREAD := 1.7


static func create(body_radius: float) -> ContactShadow:
	var shade := ContactShadow.new()
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * body_radius * 2.0 * SPREAD)
	shade.mesh = plane
	shade.material_override = MATERIAL
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.position.y = HEIGHT
	return shade
