class_name DawnlessCommander
extends Boss
## The boss of the ramparts: a duellist. Slain once, he kneels as a statue and rises into a storm.

signal knelt
signal storm_rose(storm: Snowstorm)

const KNEEL := &"kneel"
const RISE := &"rise"
## Just before the end of the clip, so that the ice holds the last pose.
const KNEEL_SECONDS := 0.55
const STANDING_UP_SECONDS := 1.0

enum Fall { NONE, KNEELING, FROZEN }

var _fall := Fall.NONE
var _kneeling_seconds := 0.0


func fall() -> void:
	super()
	for storm: Snowstorm in find_children("*", "Snowstorm", false, false):
		storm.calm()


func _change_stage() -> void:
	if stage < LAST_STAGE:
		super()
		return
	_fall = Fall.KNEELING
	_kneeling_seconds = 0.0
	perform(KNEEL)
	knelt.emit()


func _act(delta: float) -> void:
	match _fall:
		Fall.KNEELING:
			_kneeling_seconds += delta
			if _kneeling_seconds >= KNEEL_SECONDS:
				_fall = Fall.FROZEN
				freeze(BossStages.RISE_SECONDS - KNEEL_SECONDS - STANDING_UP_SECONDS)
		# While the ice holds him he does not get this far.
		Fall.FROZEN:
			_fall = Fall.NONE
			_roar_seconds = STANDING_UP_SECONDS
			perform(RISE)
			roared.emit()
			var storm := Snowstorm.new()
			add_child(storm)
			storm_rose.emit(storm)
		_:
			super(delta)
