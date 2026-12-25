class_name CandleMakerVisits
extends RefCounted
## Where the candle maker waits, and how his story goes on from run to run.

## He welcomes the knight in the first and tells his story in the others.
const WELCOME_ROOM := 1
const STORY_ROOMS: Array[int] = [4, 6]


static func waits_in(room_number: int) -> bool:
	return room_number == WELCOME_ROOM or room_number in STORY_ROOMS


## The first talk that was not heard yet, or a few words when there is none.
static func next_talk(
	chapter: StringName, room_number: int, progress: Progress, random: RandomSource
) -> Talk:
	var talks := TalkCatalog.greetings(chapter) if room_number == WELCOME_ROOM else TalkCatalog.chats(chapter)
	for talk in talks:
		if not progress.has_seen(talk.id):
			return talk
	var words := TalkCatalog.small_talk()
	return words[random.pick_index(words.size())]
