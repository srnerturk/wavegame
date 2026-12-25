class_name GemRow
extends Control
## An amount from nothing to full, as gems set in iron that light up one after the other.

const GEM := Vector2(26, 38)
const GAP := 8.0
const IRON := Color(0.3, 0.27, 0.26)
const SOCKET := Color(0.035, 0.03, 0.045)
const LIGHT_FACET := Color(1.0, 0.86, 0.5)
const LOCKED_ALPHA := 0.35
const DARK_FACET := Color(0.78, 0.5, 0.16)

var amount := 0:
	set(value):
		amount = value
		queue_redraw()

## Gems beyond it cannot be had yet, and only their faint sockets show.
var available := 0:
	set(value):
		available = value
		queue_redraw()

var _count: int


static func create(count: int) -> GemRow:
	var row := GemRow.new()
	row._count = count
	row.available = count
	row.custom_minimum_size = Vector2(count * (GEM.x + GAP) - GAP, GEM.y)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


## How many gems a click at this place asks for. The space before the first one means none.
func amount_at(x: float) -> int:
	return clampi(ceili(x / (GEM.x + GAP)), 0, _count)


func _draw() -> void:
	for i in _count:
		var middle := Vector2(i * (GEM.x + GAP) + GEM.x / 2.0, size.y / 2.0)
		var alpha := 1.0 if i < available else LOCKED_ALPHA
		draw_colored_polygon(_diamond(middle, 1.0), Color(IRON, alpha))
		draw_colored_polygon(_diamond(middle, 0.8), Color(SOCKET, alpha))
		if i < amount:
			_draw_gem(middle)


func _draw_gem(middle: Vector2) -> void:
	var corners := _diamond(middle, 0.72)
	draw_colored_polygon(corners, DARK_FACET)
	draw_colored_polygon([corners[0], corners[1], middle], LIGHT_FACET.lerp(DARK_FACET, 0.4))
	draw_colored_polygon([corners[3], corners[0], middle], LIGHT_FACET)


func _diamond(middle: Vector2, share: float) -> PackedVector2Array:
	var half := GEM / 2.0 * share
	return [
		middle + Vector2(0, -half.y), middle + Vector2(half.x, 0),
		middle + Vector2(0, half.y), middle + Vector2(-half.x, 0),
	]
