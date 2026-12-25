class_name AchievementTab
extends Button
## Leads to one page of the achievements and tells how much of it is won.

const SIZE := Vector2(128, 128)
const MEDAL_SIDE := 74.0
const MEDAL_TOP := 16.0
const COUNT_SIZE := 21
const FOCUS_SCALE := 1.1
const SECONDS := 0.15

var _medal: Medal


static func create(picture: Texture2D, light: Color, won: int, total: int) -> AchievementTab:
	var tab := AchievementTab.new()
	tab.theme_type_variation = &"Card"
	tab.custom_minimum_size = SIZE
	tab.pivot_offset = SIZE / 2.0
	tab._medal = Medal.create(picture, light, MEDAL_SIDE)
	tab.add_child(tab._medal)
	tab._medal.position = Vector2((SIZE.x - MEDAL_SIDE) / 2.0, MEDAL_TOP)
	var count := Label.new()
	count.text = "%d / %d" % [won, total]
	count.theme_type_variation = &"Number"
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count.add_theme_font_size_override("font_size", COUNT_SIZE)
	if won == total:
		count.add_theme_color_override("font_color", RewardPlate.WON_COLOR)
	tab.add_child(count)
	count.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return tab


## The page it leads to is the one that is seen.
func show_chosen(is_chosen: bool) -> void:
	if is_chosen:
		_medal.show_owned()
	else:
		_medal.show_next()
	if is_inside_tree():
		create_tween().tween_property(self, "scale", Vector2.ONE * (FOCUS_SCALE if is_chosen else 1.0), SECONDS)
