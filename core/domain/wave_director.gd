class_name WaveDirector
extends RefCounted
## Decides when a room's enemies come out, wave by wave.

const SECONDS_BETWEEN_SPAWNS := 0.15
const SECONDS_BETWEEN_WAVES := 20.0
const DEAD_SHARE_FOR_NEXT_WAVE := 0.8
const MAX_ALIVE := 40
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var is_cleared: bool:
	get:
		return _next_wave == _waves.size() and _deaths >= _enemies_in_started_waves

## How much of everything that comes to this room is slain, from 0 to 1.
var cleared_share: float:
	get:
		var all: int = _waves.reduce(func(sum: int, wave: Array) -> int: return sum + wave.size(), 0)
		return minf(1.0, float(_deaths) / (all + _joined))

var _waves: Array[Array]
var _dead_share_for_next_wave: float
var _next_wave := 0
var _enemies_in_started_waves := 0
var _waiting: Array[StringName] = []
var _deaths := 0
## Came to life in the room, and belong to no wave.
var _joined := 0
var _deaths_for_next_wave := 0
var _wave_seconds := 0.0
var _seconds_until_spawn := SECONDS_BETWEEN_SPAWNS


func _init(waves: Array[Array], dead_share_for_next_wave := DEAD_SHARE_FOR_NEXT_WAVE) -> void:
	_waves = waves
	_dead_share_for_next_wave = dead_share_for_next_wave


func enemy_died() -> void:
	_deaths += 1


## They have to fall too before the room is cleared.
func enemies_joined(count: int) -> void:
	_joined += count
	_enemies_in_started_waves += count
	_deaths_for_next_wave += count


## Takes how many of each kind are alive, returns the kinds that come out now.
func tick(delta: float, alive: Dictionary[StringName, int]) -> Array[StringName]:
	_wave_seconds += delta
	if _is_next_wave_due():
		_start_wave()
	return _release(delta, alive.duplicate())


func _is_next_wave_due() -> bool:
	if _next_wave == _waves.size():
		return false
	return (
		_deaths >= _deaths_for_next_wave
		or _wave_seconds >= SECONDS_BETWEEN_WAVES - TIME_TOLERANCE
	)


func _start_wave() -> void:
	var wave := _waves[_next_wave]
	_next_wave += 1
	_waiting.append_array(wave)
	_deaths_for_next_wave = (
		_enemies_in_started_waves + ceili(wave.size() * _dead_share_for_next_wave)
	)
	_enemies_in_started_waves += wave.size()
	_wave_seconds = 0.0


func _release(delta: float, alive: Dictionary[StringName, int]) -> Array[StringName]:
	var released: Array[StringName] = []
	_seconds_until_spawn -= delta
	while _seconds_until_spawn <= TIME_TOLERANCE:
		var index := _find_next_allowed(alive)
		if index < 0:
			_seconds_until_spawn = SECONDS_BETWEEN_SPAWNS
			break
		var id := _waiting[index]
		_waiting.remove_at(index)
		alive[id] = alive.get(id, 0) + 1
		released.append(id)
		_seconds_until_spawn += SECONDS_BETWEEN_SPAWNS
	return released


## A kind at its limit waits without holding up the ones behind it.
func _find_next_allowed(alive: Dictionary[StringName, int]) -> int:
	var total: int = alive.values().reduce(func(sum: int, count: int) -> int: return sum + count, 0)
	if total >= MAX_ALIVE:
		return -1
	return _waiting.find_custom(func(id: StringName) -> bool:
		return alive.get(id, 0) < EnemyCatalog.find(id).max_alive)
