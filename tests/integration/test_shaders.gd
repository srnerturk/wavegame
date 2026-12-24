extends GutTest
## A shader with a mistake draws nothing at all, and reports no uniforms.

const SHADERS := [
	"res://game/characters/toon.gdshader",
	"res://game/feedback/dissolve.gdshader",
	"res://game/feedback/beam.gdshader",
	"res://game/feedback/danger_mark.gdshader",
	"res://game/feedback/star.gdshader",
	"res://game/feedback/specials/pillar.gdshader",
	"res://game/feedback/specials/sigil.gdshader",
	"res://game/feedback/specials/sun.gdshader",
	"res://game/hud/edge_flash.gdshader",
	"res://game/rooms/mist.gdshader",
	"res://game/rooms/window_light.gdshader",
]


func test_every_shader_compiles(path: String = use_parameters(SHADERS)) -> void:
	assert_gt((load(path) as Shader).get_shader_uniform_list().size(), 0, path)
