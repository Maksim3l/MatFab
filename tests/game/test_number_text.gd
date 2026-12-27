extends GutTest


func test_ordinary_levels_keep_showing_digits() -> void:
	assert_eq(NumberText.format(0, 1), "0")
	assert_eq(NumberText.format(1, 1), "1")
	assert_eq(NumberText.format(25, 1), "25")
	assert_eq(NumberText.format(144, 1), "144")


func test_a_bits_level_shows_every_number_in_binary() -> void:
	assert_eq(NumberText.format(0b1100, 4), "1100")
	assert_eq(NumberText.format(0b0110, 4), "0110")
	assert_eq(NumberText.format(0b1010, 4), "1010")
	assert_eq(NumberText.format(0b1110, 4), "1110")
	assert_eq(NumberText.format(0b1011, 4), "1011")


func test_binary_is_padded_to_the_levels_width() -> void:
	assert_eq(NumberText.format(0, 4), "0000", "zero still shows all four bits")
	assert_eq(NumberText.format(1, 4), "0001")
	assert_eq(NumberText.format(0b11, 8), "00000011")


# The first bits level works on single bits, where binary and digits are the same thing anyway.
func test_single_bit_levels_read_the_same_either_way() -> void:
	for value in [0, 1]:
		assert_eq(NumberText.format(value, 1), str(value))


func test_levels_pick_the_writing_that_matches_their_gates() -> void:
	var bits: LevelDef = Registry.levels[&"bit_01"]
	var wide: LevelDef = Registry.levels[&"bit_02"]
	assert_eq(NumberText.format(1, bits.bit_width), "1")
	assert_eq(NumberText.format(0b1010, wide.bit_width), "1010")


func font() -> Font:
	return ThemeDB.fallback_font


func test_a_number_that_already_fits_keeps_the_full_font() -> void:
	assert_eq(NumberText.fitted_font_size(font(), "1", 30, 500.0), 30)
	assert_eq(NumberText.fitted_font_size(font(), "1100", 30, 500.0), 30)


# Four bits were being cut down to three on the ore tiles until the font shrank to fit the width.
func test_a_number_too_wide_for_its_space_gets_a_smaller_font() -> void:
	var narrow := 40.0
	var size := NumberText.fitted_font_size(font(), "1100", 72, narrow)
	assert_lt(size, 72, "the font must shrink")
	var fitted := font().get_string_size("1100", HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
	assert_lte(fitted, narrow, "and shrink far enough that the whole number fits")


func test_a_longer_number_shrinks_further_than_a_shorter_one() -> void:
	assert_lt(
		NumberText.fitted_font_size(font(), "00000011", 72, 40.0),
		NumberText.fitted_font_size(font(), "1100", 72, 40.0),
	)
