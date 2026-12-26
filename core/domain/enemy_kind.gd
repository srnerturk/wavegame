class_name EnemyKind
extends RefCounted
## What the rules know about one kind of enemy.

const UNLIMITED := 1000
## What the element it does not resist does to an enemy that resists the other one.
const WEAKNESS := 2
const ELITE_POINTS := 3
const ELITE_GOLD := 4

enum Element { NONE, ICE, FIRE }

var id: StringName
var health: int
var points: int
## Before the combo has its say.
var gold: int
## The kind whose body and behaviour it has. Its own, except for elites.
var body: StringName
## Leaves it cold, while the other element harms it all the more.
var resists := Element.NONE
## Share of a room's budget taken by one of them.
var cost := 1.0
var max_alive := UNLIMITED
var pack_size := 1
## Horde kinds make up the crowd, the others are spread among them.
var is_horde := false
var has_shield := false
## Its first death only turns it to ice for a while.
var rises_again := false
## Comes out on a terrace and stays there, if the room has one.
var holds_high_ground := false
## Thrown over a broken edge for the first time, it holds on and climbs back.
var clings := false
## How many images of itself it casts, and their kind.
var images := 0
var image: StringName
## Only looks like the one it is an image of.
var is_image := false
## What an image becomes when it is struck instead of the real one.
var wakes_as: StringName
## How many blows of the knight it writes down.
var pages := 0
## Is already there when the knight comes in, and looks like something else.
var lurks := false
var is_boss := false
## Only for a boss: the shares of its health at which its next stages begin.
var stage_thresholds: Array[float] = []
## Only for a boss: the stage in which light shields it. None by default.
var shielded_stage := 0
var is_elite := false


func _init(p_id: StringName, p_health: int, p_points: int) -> void:
	id = p_id
	health = p_health
	points = p_points
	gold = p_points
	body = p_id


func as_horde(p_cost: float, p_pack_size: int) -> EnemyKind:
	is_horde = true
	cost = p_cost
	pack_size = p_pack_size
	return self


func as_special(p_cost: float, p_max_alive: int) -> EnemyKind:
	cost = p_cost
	max_alive = p_max_alive
	return self


func as_boss(thresholds: Array[float] = BossStages.THRESHOLDS) -> EnemyKind:
	is_boss = true
	stage_thresholds = thresholds
	return self


func shielded_in(stage: int) -> EnemyKind:
	shielded_stage = stage
	return self


func resisting(element: Element) -> EnemyKind:
	resists = element
	return self


## One of its kind that lives longer and pays far better. Only one is alive at a time.
func to_elite(elite_id: StringName, elite_health: int, elite_cost: float) -> EnemyKind:
	var elite := EnemyKind.new(elite_id, elite_health, points * ELITE_POINTS)
	elite.gold = gold * ELITE_GOLD
	elite.body = id
	elite.has_shield = has_shield
	elite.rises_again = rises_again
	elite.holds_high_ground = holds_high_ground
	elite.pages = pages
	elite.is_elite = true
	elite.clings = true
	elite.cost = elite_cost
	elite.max_alive = 1
	return elite


## How much of an element's effect it feels: none, all, or twice as much.
func share_of(element: Element) -> int:
	if resists == Element.NONE:
		return 1
	return 0 if resists == element else WEAKNESS


func rising_again() -> EnemyKind:
	rises_again = true
	return self


func on_high_ground() -> EnemyKind:
	holds_high_ground = true
	return self


func clinging() -> EnemyKind:
	clings = true
	return self


func with_images(p_images: int, p_image: StringName) -> EnemyKind:
	images = p_images
	image = p_image
	return self


func with_body_of(other: StringName) -> EnemyKind:
	body = other
	return self


func as_image(p_wakes_as: StringName) -> EnemyKind:
	is_image = true
	wakes_as = p_wakes_as
	return self


func with_pages(p_pages: int) -> EnemyKind:
	pages = p_pages
	return self


func lurking() -> EnemyKind:
	lurks = true
	return self


func with_shield() -> EnemyKind:
	has_shield = true
	return self
