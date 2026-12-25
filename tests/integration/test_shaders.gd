extends GutTest
## A shader with a mistake draws nothing at all, and reports no uniforms.

const SHADERS := [
	"res://game/cinematics/ember_cracks.gdshader",
	"res://game/cinematics/creeping_frost.gdshader",
	"res://game/characters/toon.gdshader",
	"res://game/feedback/afterimage.gdshader",
	"res://game/feedback/dissolve.gdshader",
	"res://game/feedback/aim_arc.gdshader",
	"res://game/feedback/beam.gdshader",
	"res://game/feedback/danger_mark.gdshader",
	"res://game/feedback/star.gdshader",
	"res://game/feedback/boss_light.gdshader",
	"res://game/feedback/shockwave.gdshader",
	"res://game/feedback/strike_light.gdshader",
	"res://game/feedback/specials/ripple.gdshader",
	"res://game/feedback/specials/ground_scar.gdshader",
	"res://game/feedback/specials/pillar.gdshader",
	"res://game/feedback/specials/sigil.gdshader",
	"res://game/feedback/specials/sun.gdshader",
	"res://game/feedback/spells/frost_ground.gdshader",
	"res://game/feedback/spells/flame_fan.gdshader",
	"res://game/feedback/spells/ice.gdshader",
	"res://game/hud/edge_flash.gdshader",
	"res://game/hud/gilded_text.gdshader",
	"res://game/menu/title_picture.gdshader",
	"res://game/characters/contact_shadow.gdshader",
	"res://game/rooms/flame.gdshader",
	"res://game/rooms/fire_glow.gdshader",
	"res://game/rooms/ice_sheet.gdshader",
	"res://game/rooms/far_stone.gdshader",
	"res://game/rooms/low_mist.gdshader",
	"res://game/rooms/mist_sea.gdshader",
	"res://game/rooms/stained_glass.gdshader",
	"res://game/rooms/stained_light.gdshader",
	"res://game/feedback/light_flood.gdshader",
	"res://game/rooms/snow_cover.gdshader",
	"res://game/rooms/stone.gdshader",
	"res://game/rooms/window_shaft.gdshader",
]


func test_every_shader_compiles(path: String = use_parameters(SHADERS)) -> void:
	assert_gt((load(path) as Shader).get_shader_uniform_list().size(), 0, path)
