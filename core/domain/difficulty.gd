class_name Difficulty
extends RefCounted
## How much harder one level is than the first, which is the game as it was made.
## Warnings never get shorter: every blow can be escaped on every level.

const HIGHEST := 5
## How far a chapter has grown on each level. Fast at first, because the lasting candles are lit early, too.
const GROWTH: Array[float] = [0.0, 1.0, 2.9, 3.4, 4.4]
const SPEED_STEP := 0.06
const BOSS_HEALTH_STEP := 0.12
const OVERLAP_STEP := 0.08
const USUAL_HEARTS := 5
## Each level from here on also has a rule of its own.
const ELITES_COME_SOONER := 2
const HEARTS_ARE_DEARER := 3
const FEWER_HEARTS := 3
const ELITES_ARE_FREQUENT := 4

var level: int
var speed_factor: float
var boss_health_factor: float
## The next wave comes when so much of the last one is dead: the sooner, the more stand in the room.
var next_wave_share: float
var rooms_with_elites_sooner: int
## One in this many waves of a late room has an elite.
var elite_odds: int
var heart_price_factor: float
var hearts: int


static func at(p_level: int) -> Difficulty:
	var difficulty := Difficulty.new()
	var steps := p_level - 1
	difficulty.level = p_level
	difficulty.speed_factor = 1.0 + steps * SPEED_STEP
	difficulty.boss_health_factor = 1.0 + steps * BOSS_HEALTH_STEP
	difficulty.next_wave_share = WaveDirector.DEAD_SHARE_FOR_NEXT_WAVE - steps * OVERLAP_STEP
	difficulty.rooms_with_elites_sooner = 2 if p_level >= ELITES_COME_SOONER else 0
	difficulty.elite_odds = 2 if p_level >= ELITES_ARE_FREQUENT else WavePlanner.ELITE_ODDS
	difficulty.heart_price_factor = 1.5 if p_level >= HEARTS_ARE_DEARER else 1.0
	difficulty.hearts = USUAL_HEARTS - 1 if p_level >= FEWER_HEARTS else USUAL_HEARTS
	return difficulty


## More enemies come. They also pay more, so everything costs more by the same factor.
func budget_factor_in(chapter: Chapter) -> float:
	return 1.0 + GROWTH[level - 1] * chapter.growth
