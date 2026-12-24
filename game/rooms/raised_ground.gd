class_name RaisedGround
extends Marker3D
## Marks a part of a room as a terrace, or as stairs when it climbs. Its place is the middle.

@export var size := Vector2(4.0, 4.0)
@export var height := 1.6
## The way that leads up. Zero for a terrace.
@export var climb := Vector2.ZERO


func to_rise() -> Relief.Rise:
	return Relief.Rise.new(Rect2(Ground.to_plane(global_position) - size / 2.0, size), height, climb)
