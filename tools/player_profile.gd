extends RefCounted
## How one kind of person plays. player_bot.gd acts by it, player_choices.gd buys by it.
## The numbers are guesses that were set against real runs; see career.sh for how far to trust them.

enum Taste { ANYTHING, STRONG, FITTING }

const NAMES: Array[StringName] = [&"beginner", &"average", &"expert"]

var id: StringName
## From the moment a warning shows until the hands move, and how much that varies.
var reaction_seconds: float
var reaction_spread: float
## How many of the warnings it does something about at all.
var dodge_share: float
## Every enemy close by takes away this share of its attention.
var crowd_blindness: float
## How often it uses the dash where a step to the side would do.
var dash_habit: float
## How often it waits with the dash for the very last moment.
var nerve: float
## How often it strikes once more before it gets out of the way.
var greed: float
var aim_error_degrees: float
## Pauses in which it neither moves nor aims anew: looking at the picture, the keys, the hearts.
var pauses_per_minute: float
var pause_seconds: float
## How far it keeps away, as a share of what its weapon reaches.
var distance_share: float
## How much it keeps out of a crowd, and away from hazards that sleep now.
var caution: float
## How likely it thinks of a move that is ready, by second.
var move_will: float
## How many enemies it wants to catch at once with a special attack.
var worthy_crowd: int
## Until it understands what a boss wants of it.
var riddle_seconds: float
var taste: Taste
## With fewer hearts than this it takes no needless danger, and buys hearts first.
var careful_below: int
var hard_door_share: float
var chest_share: float


static func of(wanted: StringName) -> RefCounted:
	var one = load("res://tools/player_profile.gd").new()
	one.id = wanted
	match wanted:
		&"beginner":
			one._see(0.37, 0.1, 0.76, 0.035)
			one._move(0.5, 0.03, 0.4, 22.0, 5.0, 0.6)
			one._stand(0.5, 0.6, 0.4, 2, 7.0)
			one._choose(Taste.ANYTHING, 2, 0.35, 0.5)
		&"average":
			one._see(0.3, 0.08, 0.86, 0.025)
			one._move(0.4, 0.2, 0.2, 12.0, 2.0, 0.5)
			one._stand(0.62, 1.1, 1.0, 3, 3.0)
			one._choose(Taste.STRONG, 3, 0.5, 0.6)
		&"expert":
			one._see(0.23, 0.05, 0.95, 0.012)
			one._move(0.25, 0.5, 0.1, 3.0, 0.5, 0.3)
			one._stand(0.75, 1.6, 3.0, 5, 0.6)
			one._choose(Taste.FITTING, 3, 0.95, 0.9)
		_:
			push_error("no such player: %s" % wanted)
	return one


func _see(p_reaction: float, spread: float, p_dodge_share: float, p_blindness: float) -> void:
	reaction_seconds = p_reaction
	reaction_spread = spread
	dodge_share = p_dodge_share
	crowd_blindness = p_blindness


func _move(p_dash: float, p_nerve: float, p_greed: float, aim: float, pauses: float, pause: float) -> void:
	dash_habit = p_dash
	nerve = p_nerve
	greed = p_greed
	aim_error_degrees = aim
	pauses_per_minute = pauses
	pause_seconds = pause


func _stand(distance: float, p_caution: float, will: float, crowd: int, riddle: float) -> void:
	distance_share = distance
	caution = p_caution
	move_will = will
	worthy_crowd = crowd
	riddle_seconds = riddle


func _choose(p_taste: Taste, careful: int, hard: float, chest: float) -> void:
	taste = p_taste
	careful_below = careful
	hard_door_share = hard
	chest_share = chest
