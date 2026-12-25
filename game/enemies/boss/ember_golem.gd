class_name EmberGolem
extends Boss
## The boss of the cathedral: slow and heavy, and wreathed in fire at the end.

signal fire_bar_lit(bar: GolemFireBar)

@onready var _fire_bar: GolemFireBar = $FireBar


func _ready() -> void:
	super()
	_fire_bar.prey = prey
	_fire_bar.struck_prey.connect(struck_prey.emit)


func fall() -> void:
	super()
	_fire_bar.put_out()


func _change_stage() -> void:
	super()
	if stage == LAST_STAGE:
		_fire_bar.light_up()
		fire_bar_lit.emit(_fire_bar)
