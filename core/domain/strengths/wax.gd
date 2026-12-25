class_name Wax
## What a run leaves behind, won or lost. Whoever dares a higher level brings back more.

const PER_ROOM := 1
const PER_BOSS := 5


static func of_run(rooms: int, has_won: bool, level: int) -> int:
	return (rooms * PER_ROOM + (PER_BOSS if has_won else 0)) * level
