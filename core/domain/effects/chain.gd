class_name Chain
extends RefCounted
## A spark that leaps from struck enemies to the nearest ones left out.

const DAMAGE := 5
const REACH := 4.0
const LEAPS := 2
## Ice draws the spark: it goes there first, and from farther away.
const FROZEN_REACH := 6.0


class Link:
	extends RefCounted

	var target_id: int
	var from: Vector2
	var to: Vector2


## Takes positions by enemy id. Returns the leaps, those to the frozen first, then the shortest.
static func leaps(
	struck: Dictionary[int, Vector2], others: Dictionary[int, Vector2], frozen: Array[int] = [],
	most := LEAPS
) -> Array[Link]:
	var links: Array[Link] = []
	for id in others:
		var link := _shortest_link(id, others[id], struck)
		var reach := FROZEN_REACH if id in frozen else REACH
		if link and link.from.distance_to(link.to) <= reach:
			links.append(link)
	links.sort_custom(func(a: Link, b: Link) -> bool:
		if (a.target_id in frozen) != (b.target_id in frozen):
			return a.target_id in frozen
		return a.from.distance_squared_to(a.to) < b.from.distance_squared_to(b.to))
	return links.slice(0, most)


static func _shortest_link(id: int, to: Vector2, struck: Dictionary[int, Vector2]) -> Link:
	var shortest: Link = null
	for from: Vector2 in struck.values():
		if shortest == null or to.distance_squared_to(from) < to.distance_squared_to(shortest.from):
			shortest = Link.new()
			shortest.target_id = id
			shortest.from = from
			shortest.to = to
	return shortest
