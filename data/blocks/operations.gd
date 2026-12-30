class_name Operations extends RefCounted


func mine(ore: int) -> int:
	return ore


# How many numbers the miner that is digging now has dug before this one.
var mined := 0
var random := RandomNumberGenerator.new()


# random.randint(1, ore)
func mine_random(ore: int) -> Variant:
	return random.randi_range(1, ore) if ore >= 1 else null


# The next number of range(1, ore + 1), starting over at the end.
func mine_count(ore: int) -> Variant:
	return mined % ore + 1 if ore >= 1 else null


func sum(a: int, b: int) -> int:
	return a + b


func subtract(a: int, b: int) -> Variant:
	var difference := a - b
	return difference if difference > 0 else null


func multiply(a: int, b: int) -> int:
	return a * b


func divide(a: int, b: int) -> Variant:
	if b == 0 or a % b != 0:
		return null
	@warning_ignore("integer_division")
	return a / b


# The remainder of a : b, as % gives it in Python; there is none when b is 0.
func modulo(a: int, b: int) -> Variant:
	return a % b if b != 0 else null


# Comparisons give 1 for true and 0 for false.
func less(a: int, b: int) -> int:
	return 1 if a < b else 0


func increment(a: int) -> int:
	return a + 1


func greater(a: int, b: int) -> int:
	return 1 if a > b else 0


func copy(a: int) -> Array:
	return [a, a]


# Sends `value` out on the left when the condition holds and on the right when it does not. As in Python,
# every number but 0 counts as true.
func if_else(value: int, condition: int) -> Array:
	return [value, null] if condition != 0 else [null, value]


func square(a: int) -> int:
	return a * a


func cube(a: int) -> int:
	return a * a * a


# How many bits the logic gates work on. 1 is a single bit, as in the first bits level;
# a wider level sends whole numbers through the gates, and NOT flips every bit up to here.
var bit_width := 1


# The logic gates take numbers that fit in bit_width bits; anything wider is dropped,
# like a division that does not come out whole.
func bit_and(a: int, b: int) -> Variant:
	return a & b if fits_in_bits(a) and fits_in_bits(b) else null


func bit_or(a: int, b: int) -> Variant:
	return a | b if fits_in_bits(a) and fits_in_bits(b) else null


func bit_not(a: int) -> Variant:
	return ~a & bit_mask() if fits_in_bits(a) else null


# All ones up to bit_width: 1 bit gives 0b1, 4 bits give 0b1111.
func bit_mask() -> int:
	return (1 << bit_width) - 1


func fits_in_bits(number: int) -> bool:
	return number >= 0 and number <= bit_mask()
