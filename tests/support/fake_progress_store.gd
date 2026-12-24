class_name FakeProgressStore
extends ProgressStore
## Remembers what was saved, and how often.

var progress := Progress.new()
var saves := 0


func load_progress() -> Progress:
	return progress


func save_progress(p_progress: Progress) -> void:
	progress = p_progress
	saves += 1
