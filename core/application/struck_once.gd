class_name StruckOnce
extends RefCounted
## Remembers whom a light that stays for a while has struck, so that nobody feels it twice.

var _struck: Dictionary[int, bool] = {}


func unstruck(targets: Array[ArenaSession.Target]) -> Array[ArenaSession.Target]:
	return targets.filter(func(target: ArenaSession.Target) -> bool: return not _struck.has(target.id))


func remember(report: StrikeReport) -> void:
	for hit in report.hits:
		if hit.source == StrikeReport.Source.BEAM or hit.blocked:
			_struck[hit.enemy_id] = true


func forget() -> void:
	_struck.clear()
