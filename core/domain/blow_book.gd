class_name BlowBook
extends RefCounted
## The last blows of the knight, as a scribe writes them down. The oldest one gives way.

var blows: Array[Beam] = []

var _pages: int


func _init(pages: int) -> void:
	_pages = pages


func write(blow: Beam) -> void:
	blows.append(blow)
	if blows.size() > _pages:
		blows.pop_front()
