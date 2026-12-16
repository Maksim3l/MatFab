class_name Operations extends RefCounted


func mine(ore: int) -> int:
	return ore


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


func square(a: int) -> int:
	return a * a


func cube(a: int) -> int:
	return a * a * a


# The logic gates take only bits; any other number is dropped, like a division that does not come out whole.
func bit_and(a: int, b: int) -> Variant:
	return a & b if is_bit(a) and is_bit(b) else null


func bit_or(a: int, b: int) -> Variant:
	return a | b if is_bit(a) and is_bit(b) else null


func bit_not(a: int) -> Variant:
	return 1 - a if is_bit(a) else null


func is_bit(number: int) -> bool:
	return number == 0 or number == 1
