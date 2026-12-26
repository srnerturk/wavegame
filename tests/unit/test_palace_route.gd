extends GutTest
## In which order the rooms of the broken palace come.

const Hazard := LayoutCatalog.HazardKind
const LAST: Array[StringName] = [&"ring_terrace", &"throne_stairs"]

var palace := ChapterCatalog.find(ChapterCatalog.BROKEN_PALACE)


func _layouts(run_seed: int) -> Array[StringName]:
	var found: Array[StringName] = []
	for step in RunRoute.new(EngineRandomSource.new(run_seed), palace).steps:
		if step.kind == RunRoute.Kind.ROOM:
			found.append(step.layout)
	return found


func test_it_introduces_its_dangers_one_by_one() -> void:
	for run_seed in 20:
		var hazards := _layouts(run_seed).map(
			func(layout: StringName) -> int: return LayoutCatalog.HAZARDS[layout])
		assert_eq(hazards.slice(0, 2), [Hazard.NONE, Hazard.NONE])
		assert_eq(hazards[2], Hazard.WIND)
		assert_ne(hazards[3], Hazard.BALLS)
		assert_eq(hazards[4], Hazard.BALLS)


func test_nobody_crosses_the_bridge_before_the_ram_bearer_comes() -> void:
	for run_seed in 20:
		assert_gte(_layouts(run_seed).find(&"broken_bridge") + 1, 4)


func test_the_rooms_that_ask_for_everything_come_last() -> void:
	for run_seed in 20:
		var last := _layouts(run_seed).slice(6)
		for layout in LAST:
			assert_has(last, layout)


func test_a_run_shows_every_room_once() -> void:
	assert_eq(palace.layouts.size(), 8)
	for run_seed in 20:
		var seen := {}
		for layout in _layouts(run_seed):
			seen[layout] = true
		assert_eq(seen.size(), 8)
