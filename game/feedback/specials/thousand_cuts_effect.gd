class_name ThousandCutsEffect
extends SpecialEffect
## The daggers' special: cut after cut flashes across the circle, from every side at once.

const CUTS := 22
const CUTTING_SECONDS := 0.5
const OPEN_SECONDS := 0.06
const CLOSE_SECONDS := 0.22
const THICKNESS := 0.07
const LOWEST := 0.35
const HIGHEST := 1.7
const MOST_TILT := 0.45
## How far from the middle a cut may pass, as a share of the reach.
const MOST_OFFSET := 0.55

var _sigil: ShaderMaterial


func _show_windup() -> void:
	_sigil = _add_sigil(CYAN)
	tween_parameter(_real_tween(), _sigil, &"grown", 0.0, 1.0, WINDUP_SECONDS).set_ease(Tween.EASE_OUT)


func _show_release() -> void:
	for i in CUTS:
		_add_cut(CUTTING_SECONDS * i / CUTS, GOLD if i % 3 == 0 else CYAN)
	var light := _add_light(CYAN, 2.4, 2.5)
	var tween := _real_tween()
	tween_parameter(tween, _sigil, &"fade", 0.0, 1.0, SECONDS * 0.8)
	tween.tween_property(light, "light_energy", 0.0, SECONDS * 0.8)
	add_child(LightDust.create_around(_beam.reach, CYAN))
	_burst(GOLD)


## A blade of light along a chord of the circle: it shoots open and closes to a hair.
func _add_cut(delay: float, color: Color) -> void:
	var offset := randf_range(-MOST_OFFSET, MOST_OFFSET) * _beam.reach
	var chord := 2.0 * sqrt(_beam.reach * _beam.reach - offset * offset)
	var blade := PrismMesh.new()
	blade.size = Vector3(THICKNESS, chord, THICKNESS)
	var cut := _add_mesh(blade, light_material(color))
	var along := randf() * TAU
	cut.basis = Basis(Vector3.UP, along) * Basis(Vector3.BACK, PI / 2.0 + randf_range(-MOST_TILT, MOST_TILT) * 0.3)
	cut.position = Basis(Vector3.UP, along) * Vector3(0.0, 0.0, offset) + Vector3.UP * randf_range(LOWEST, HIGHEST)
	var full := cut.scale
	cut.hide()
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_callback(cut.show).set_delay(delay)
	tween.tween_property(cut, "scale", full, OPEN_SECONDS).from(full * Vector3(1.0, 0.05, 1.0))
	tween.tween_property(cut, "scale", full * Vector3(0.02, 1.0, 0.02), CLOSE_SECONDS)
	tween.tween_callback(cut.hide)


func _light_color() -> Color:
	return CYAN
