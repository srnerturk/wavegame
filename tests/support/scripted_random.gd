class_name ScriptedRandom
extends RandomSource
## Replays given picks in a loop, so tests decide what chance does.

var _picks: Array[int]
var _next := 0


func _init(picks: Array[int] = [0]) -> void:
	_picks = picks


func pick_index(count: int) -> int:
	var pick := _picks[_next % _picks.size()] % count
	_next += 1
	return pick
