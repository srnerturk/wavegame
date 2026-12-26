class_name CandleScreen
extends MenuScreen
## The candle maker's place. Wax from past runs lights candles that burn in every run to come.

## The progress has changed and has to be saved.
signal lit

const LEDGE := preload("res://content/interface/ledge.png")
const LEDGE_SIZE := Vector2(1320, 170)
## Where the top of the shelf runs in its picture.
const LEDGE_TOP := 100.0
const PER_SHELF := 3
const TALK_SECONDS := 1.6

var stands: Array[CandleStand] = []

var _progress: Progress

@onready var _maker: CandleMakerView = %Maker
@onready var _words: Label = %Words
@onready var _wax: Label = %Wax
@onready var _shelves: VBoxContainer = %Shelves
@onready var _back: Button = %Back


func _ready() -> void:
	super()
	_back.pressed.connect(close)
	var strengths := StrengthCatalog.all()
	for first in range(0, strengths.size(), PER_SHELF):
		_shelves.add_child(_create_shelf(strengths.slice(first, first + PER_SHELF)))
	_tie_stands()


func open_for(progress: Progress) -> void:
	_progress = progress
	_refresh()
	_words.text = _greeting()
	open()
	_maker.greet()


## How much is still needed for the cheapest step. Below 0 when every candle burns to the end.
static func missing_wax(progress: Progress) -> int:
	var prices := StrengthCatalog.all().map(
		func(strength: Strength) -> int: return progress.strengths.next_price_of(strength.id)
	).filter(func(price: int) -> bool: return price > 0)
	return -1 if prices.is_empty() else maxi(0, prices.min() - progress.wax)


## One that can be lit now, if there is one.
func _first_choice() -> Control:
	for stand in stands:
		if _progress.strengths.next_price_of(stand.strength.id) in range(1, _progress.wax + 1):
			return stand
	return stands[0]


func _greeting() -> String:
	match missing_wax(_progress):
		-1:
			return "CANDLES_ALL_LIT"
		0:
			return "CANDLES_WELCOME"
	return "CANDLES_WAIT"


func _light(stand: CandleStand) -> void:
	if _progress.light(stand.strength.id):
		lit.emit()
		_refresh()
		stand.flare_up()
		ScreenBoard.play(RunSounds.LASTING_CANDLE)
		_say("CANDLES_ALL_LIT" if missing_wax(_progress) < 0 else "CANDLES_LIT")
	elif _progress.strengths.next_price_of(stand.strength.id) == 0:
		_say("CANDLES_DONE")
	else:
		_say("CANDLES_TOO_DEAR")


func _say(key: String) -> void:
	_words.text = key
	_maker.talk(TALK_SECONDS)


func _refresh() -> void:
	_wax.text = tr("WAX_TOTAL") % _progress.wax
	for stand in stands:
		stand.show_state(_progress.strengths, _progress.wax)


func _create_shelf(strengths: Array[Strength]) -> Control:
	var shelf := Control.new()
	shelf.custom_minimum_size = Vector2(LEDGE_SIZE.x, CandleStand.SIZE.y)
	shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ledge := TextureRect.new()
	ledge.texture = LEDGE
	ledge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ledge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ledge.size = LEDGE_SIZE
	ledge.position.y = CandleStand.FOOT - LEDGE_TOP
	shelf.add_child(ledge)
	var gap := (LEDGE_SIZE.x - PER_SHELF * CandleStand.SIZE.x) / (PER_SHELF + 1)
	for i in strengths.size():
		var stand := CandleStand.create(strengths[i])
		stand.position.x = gap + i * (CandleStand.SIZE.x + gap)
		stand.pressed.connect(_light.bind(stand))
		shelf.add_child(stand)
		stands.append(stand)
	return shelf


## Along the shelves in every direction. Below the last one waits the way back.
func _tie_stands() -> void:
	for i in stands.size():
		var stand := stands[i]
		var shelf := i / PER_SHELF * PER_SHELF
		stand.focus_neighbor_left = stand.get_path_to(stands[shelf + posmod(i - 1, PER_SHELF)])
		stand.focus_neighbor_right = stand.get_path_to(stands[shelf + posmod(i + 1, PER_SHELF)])
		stand.focus_neighbor_top = stand.get_path_to(stands[i - PER_SHELF]) if i >= PER_SHELF else ^"."
		var is_last_shelf := i + PER_SHELF >= stands.size()
		stand.focus_neighbor_bottom = stand.get_path_to(_back if is_last_shelf else stands[i + PER_SHELF])
		stand.focus_next = stand.get_path_to(stands[i + 1] if i + 1 < stands.size() else _back)
		stand.focus_previous = stand.get_path_to(stands[i - 1] if i > 0 else _back)
		if is_last_shelf:
			stand.focus_entered.connect(func() -> void: _back.focus_neighbor_top = _back.get_path_to(stand))
	_back.focus_neighbor_top = _back.get_path_to(stands[-2])
	for side: String in ["left", "right", "bottom"]:
		_back.set("focus_neighbor_" + side, ^".")
	_back.focus_next = _back.get_path_to(stands[0])
	_back.focus_previous = _back.get_path_to(stands[-1])
