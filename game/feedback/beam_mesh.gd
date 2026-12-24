class_name BeamMesh
## Builds a mesh with exactly the area a beam covers.
## UV.x runs along the sweep, UV.y from the faint inside to the bright rim.

const SEGMENTS := 48
const RINGS := 14
const INNER_RADIUS := 0.5


static func build(beam: Beam, direction: Vector2, sweep_sign: float) -> ArrayMesh:
	if beam is LineBeam:
		return _build_line(beam as LineBeam, direction)
	if beam is TwinBeam:
		var mesh := ArrayMesh.new()
		for blade in (beam as TwinBeam).blades(Vector2.ZERO, direction):
			_build_line(blade.beam as LineBeam, blade.direction, mesh)
		return mesh
	if beam is ArcBeam:
		return _build_band((beam as ArcBeam).arc_degrees * sweep_sign, INNER_RADIUS, beam.reach, direction)
	if beam is RingBeam:
		return _build_band(360.0 * sweep_sign, (beam as RingBeam).inner_reach, beam.reach, direction)
	return _build_band(360.0 * sweep_sign, INNER_RADIUS, beam.reach, direction)


## Only the part of a whip that strikes hardest.
static func build_tip(whip: WhipBeam, direction: Vector2, sweep_sign: float) -> ArrayMesh:
	return _build_band(
		whip.arc_degrees * sweep_sign, whip.reach - WhipBeam.TIP_LENGTH, whip.reach, direction)


## How long the sweep and how deep the blade is, in metres.
static func size_of(beam: Beam) -> Vector2:
	if beam is LineBeam:
		return Vector2(beam.reach, (beam as LineBeam).width / 2.0)
	if beam is TwinBeam:
		return Vector2(beam.reach, (beam as TwinBeam).width / 2.0)
	var degrees := (beam as ArcBeam).arc_degrees if beam is ArcBeam else 360.0
	var inner := (beam as RingBeam).inner_reach if beam is RingBeam else INNER_RADIUS
	return Vector2(deg_to_rad(degrees) * (inner + beam.reach) / 2.0, beam.reach - inner)


static func _build_band(degrees: float, inner: float, outer: float, direction: Vector2) -> ArrayMesh:
	var half := deg_to_rad(degrees) / 2.0
	return _build_grid(SEGMENTS, RINGS, func(along: float, out: float) -> Vector2:
		return direction.rotated(lerpf(-half, half, along)) * lerpf(inner, outer, out))


## Two halves that share the faint middle, so both edges shine.
static func _build_line(
	beam: LineBeam, direction: Vector2, mesh := ArrayMesh.new()
) -> ArrayMesh:
	var side := direction.orthogonal() * beam.width / 2.0
	for edge: Vector2 in [side, -side]:
		_build_grid(SEGMENTS, 2, func(along: float, out: float) -> Vector2:
			return direction * beam.reach * along + edge * out, mesh)
	return mesh


## Many small faces, so that a beam bends over stairs and edges.
static func _build_grid(
	segments: int, rings: int, place_at: Callable, mesh: ArrayMesh = null
) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments + 1:
		for j in rings + 1:
			var uv := Vector2(float(i) / segments, float(j) / rings)
			_add(surface, place_at.call(uv.x, uv.y), uv)
	for i in segments:
		for j in rings:
			var corner := i * (rings + 1) + j
			for index: int in [
				corner, corner + 1, corner + rings + 1,
				corner + 1, corner + rings + 2, corner + rings + 1,
			]:
				surface.add_index(index)
	return surface.commit(mesh)


static func _add(surface: SurfaceTool, place: Vector2, uv: Vector2) -> void:
	surface.set_uv(uv)
	surface.add_vertex(Ground.to_world(place))
