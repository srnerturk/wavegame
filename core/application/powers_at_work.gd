class_name PowersAtWork
## Which items show in what a swing and its strike have done, whether somebody owns them or not.
## What always works, like a longer reach, is not among them.


static func is_reflected(swing: Swing) -> bool:
	return swing.beams.any(func(placed: PlacedBeam) -> bool: return placed.origin != swing.main.origin)


static func in_report(report: StrikeReport, is_trap: bool) -> Array[StringName]:
	var ids: Array[StringName] = []
	if report.blasts.any(func(blast: StrikeReport.Blast) -> bool: return not (blast.is_critical or blast.is_from_boon)):
		ids.append(ItemCatalog.EMBER_SEED)
	if not report.chain_links.is_empty():
		ids.append(ItemCatalog.CHAIN_SPARK)
	if is_trap and _any(report, func(hit: StrikeReport.Hit) -> bool: return not hit.blocked):
		ids.append(ItemCatalog.TRAP_MASTER)
	if _any(report, func(hit: StrikeReport.Hit) -> bool: return hit.source == StrikeReport.Source.TRAIL):
		ids.append(ItemCatalog.LIGHT_TRAIL)
	if _any(report, func(hit: StrikeReport.Hit) -> bool: return hit.slow_seconds > 0.0):
		ids.append(ItemCatalog.ICE_CORE)
	if _any(report, func(hit: StrikeReport.Hit) -> bool: return hit.was_brittle):
		ids.append(ItemCatalog.BRITTLE_ICE)
	if report.is_critical:
		ids.append_array([
			ItemCatalog.SHARP_LIGHT, ItemCatalog.RISING_LIGHT, ItemCatalog.BLIND_SPOT, ItemCatalog.GLARE])
	return ids


static func _any(report: StrikeReport, does: Callable) -> bool:
	return report.hits.any(does)
