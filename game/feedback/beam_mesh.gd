class_name BeamMesh
## Builds a mesh with exactly the area a beam covers.
## UV.x runs along the sweep, UV.y from the faint inside to the bright rim.

const SEGMENTS := 48
const INNER_RADIUS := 0.5


static func build(beam: Beam, direction: Vector2, sweep_sign: float) -> ArrayMesh:
	if beam is LineBeam:
		return _build_line(beam as LineBeam, direction)
	if beam is ArcBeam:
		return _build_band((beam as ArcBeam).arc_degrees * sweep_sign, INNER_RADIUS, beam.reach, direction)
	if beam is RingBeam:
		return _build_band(360.0 * sweep_sign, (beam as RingBeam).inner_reach, beam.reach, direction)
	return _build_band(360.0 * sweep_sign, INNER_RADIUS, beam.reach, direction)


## How long the sweep and how deep the blade is, in metres.
static func size_of(beam: Beam) -> Vector2:
	if beam is LineBeam:
		return Vector2(beam.reach, (beam as LineBeam).width / 2.0)
	var degrees := (beam as ArcBeam).arc_degrees if beam is ArcBeam else 360.0
	var inner := (beam as RingBeam).inner_reach if beam is RingBeam else INNER_RADIUS
	return Vector2(deg_to_rad(degrees) * (inner + beam.reach) / 2.0, beam.reach - inner)


static func _build_band(degrees: float, inner: float, outer: float, direction: Vector2) -> ArrayMesh:
	var half := deg_to_rad(degrees) / 2.0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in SEGMENTS + 1:
		var along := float(i) / SEGMENTS
		var ray := direction.rotated(lerpf(-half, half, along))
		_add(surface, ray * inner, Vector2(along, 0.0))
		_add(surface, ray * outer, Vector2(along, 1.0))
	return surface.commit()


## Two strips that share the faint middle, so both edges shine.
static func _build_line(beam: LineBeam, direction: Vector2) -> ArrayMesh:
	var end := direction * beam.reach
	var side := direction.orthogonal() * beam.width / 2.0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for edge: Vector2 in [side, -side]:
		var corners := [
			[Vector2.ZERO, Vector2(0, 0)], [edge, Vector2(0, 1)], [end, Vector2(1, 0)],
			[end, Vector2(1, 0)], [edge, Vector2(0, 1)], [end + edge, Vector2(1, 1)],
		]
		for corner: Array in corners:
			_add(surface, corner[0], corner[1])
	return surface.commit()


static func _add(surface: SurfaceTool, place: Vector2, uv: Vector2) -> void:
	surface.set_uv(uv)
	surface.add_vertex(Ground.to_world(place))
