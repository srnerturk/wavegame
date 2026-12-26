class_name JsonProgressStore
extends ProgressStore
## Keeps progress in one JSON file. A file it cannot read is set aside, never overwritten.

const VERSION := 1

var _file: JsonFile


func _init(path: String) -> void:
	_file = JsonFile.new(path)


func load_progress() -> Progress:
	if not _file.exists():
		return Progress.new()
	var progress := _parse(_file.read(VERSION))
	if progress == null:
		_file.set_aside()
		return Progress.new()
	return progress


func save_progress(progress: Progress) -> void:
	_file.write({
		"version": VERSION, "best_score": progress.best_score, "tallies": progress.tallies,
		"seen_scenes": progress.seen_scenes, "open_levels": progress.open_levels,
		"look": progress.look, "wax": progress.wax, "strengths": progress.strengths.steps,
	})


## Returns null when the data is not progress.
func _parse(data: Dictionary) -> Progress:
	if not (data.get("best_score") is float and data.get("tallies") is Dictionary):
		return null
	var tallies: Dictionary[StringName, int] = {}
	for id: String in data["tallies"]:
		if not data["tallies"][id] is float:
			return null
		tallies[StringName(id)] = int(data["tallies"][id])
	# Files from before the story know nothing of its scenes.
	var seen: Variant = data.get("seen_scenes", [])
	if not (seen is Array and seen.all(func(scene: Variant) -> bool: return scene is String)):
		return null
	var seen_scenes: Array[StringName] = []
	for scene: String in seen:
		seen_scenes.append(StringName(scene))
	# Nor do older ones know of levels.
	var levels: Variant = data.get("open_levels", {})
	if not (levels is Dictionary and levels.values().all(func(level: Variant) -> bool: return level is float)):
		return null
	var open_levels: Dictionary[StringName, int] = {}
	for chapter: String in levels:
		open_levels[StringName(chapter)] = int(levels[chapter])
	var look: Variant = data.get("look", "")
	if not look is String:
		return null
	var wax: Variant = data.get("wax", 0.0)
	var lit: Variant = data.get("strengths", {})
	if not (wax is float and lit is Dictionary and lit.values().all(func(step: Variant) -> bool: return step is float)):
		return null
	var steps: Dictionary[StringName, int] = {}
	for id: String in lit:
		steps[StringName(id)] = int(lit[id])
	return Progress.new(
		int(data["best_score"]), tallies, seen_scenes, open_levels, StringName(look), int(wax),
		Strengths.new(steps))
