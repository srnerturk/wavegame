extends GutTest
## The game's own lettering can write everything the game says.

const TEXTS := "res://content/text/strings.csv"


func test_every_letter_of_every_text_is_in_the_font(
	params: Array = use_parameters([["Label", "Figtree"], ["Button", "Figtree"], ["CardName", "Grenze"], ["Title", "Grenze"]])
) -> void:
	var font := ThemeDB.get_project_theme().get_font("font", params[0])
	assert_string_contains(font.get_font_name(), params[1])
	var missing := ""
	for letter in FileAccess.get_file_as_string(TEXTS) + "0123456789x/+-%":
		if letter > " " and not font.has_char(letter.unicode_at(0)):
			missing += letter
	assert_eq(missing, "")


## The ornate capital I of the gothic font reads as a D, so "Işık" would become "Dşık".
func test_a_capital_i_reads_as_one() -> void:
	var font := ThemeDB.get_project_theme().get_font("font", "CardName")
	for letter: String in ["I", "İ"]:
		assert_ne(_glyph(font, letter, font.get_opentype_features()), _glyph(font, letter, {}), letter)


func _glyph(font: Font, letter: String, features: Dictionary) -> int:
	var server := TextServerManager.get_primary_interface()
	var text := server.create_shaped_text()
	server.shaped_text_add_string(text, letter, font.get_rids(), 32, features)
	var glyph: int = server.shaped_text_get_glyphs(text)[0].index
	server.free_rid(text)
	return glyph
