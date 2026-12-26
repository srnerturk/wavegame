extends GutTest
## Light that stays for a while strikes nobody twice.


func _target(id: int) -> ArenaSession.Target:
	return ArenaSession.Target.new(id, Vector2.ZERO, 0.4)


func _report(id: int, source: StrikeReport.Source, blocked := false) -> StrikeReport:
	var hit := StrikeReport.Hit.new()
	hit.enemy_id = id
	hit.source = source
	hit.blocked = blocked
	var report := StrikeReport.new()
	report.hits = [hit]
	return report


func test_whoever_was_struck_or_blocked_it_is_left_alone() -> void:
	var struck := StruckOnce.new()
	struck.remember(_report(1, StrikeReport.Source.BEAM))
	struck.remember(_report(2, StrikeReport.Source.HAZARD, true))
	struck.remember(_report(3, StrikeReport.Source.CHAIN))
	var left := struck.unstruck([_target(1), _target(2), _target(3)] as Array[ArenaSession.Target])
	assert_eq(left.map(func(target: ArenaSession.Target) -> int: return target.id), [3])


func test_it_can_begin_anew() -> void:
	var struck := StruckOnce.new()
	struck.remember(_report(1, StrikeReport.Source.BEAM))
	struck.forget()
	assert_eq(struck.unstruck([_target(1)] as Array[ArenaSession.Target]).size(), 1)
