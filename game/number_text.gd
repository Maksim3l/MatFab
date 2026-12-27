class_name NumberText extends RefCounted


# Levels that count whole numbers show them as digits, as they always did. A level whose gates
# work on several bits shows every number in binary instead, padded to that width, because the
# bits are what the level is about: 12 reads as 1100 and 0 reads as 0000.
static func format(value: int, bit_width: int) -> String:
	if bit_width <= 1:
		return str(value)
	return String.num_uint64(value, 2).lpad(bit_width, "0")


# Numbers are drawn inside a circle or an ore tile, which is only so wide. Guessing by how many
# characters there are is not enough, so the text is measured: the font shrinks only as far as it
# must to fit, which keeps 1100 whole instead of cutting it down to 110.
static func fitted_font_size(font: Font, text: String, base_size: int, available_width: float) -> int:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, base_size).x
	if width <= 0.0 or width <= available_width:
		return base_size
	return maxi(1, int(base_size * available_width / width))
