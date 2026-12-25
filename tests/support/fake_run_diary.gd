class_name FakeRunDiary
extends RunDiary
## Holds on to what was written.

var records: Array[RunRecord] = []


func write(record: RunRecord) -> void:
	records.append(record)
