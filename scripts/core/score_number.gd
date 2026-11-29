class_name LexifoldScoreNumber
extends RefCounted
## Exact nonnegative integers. Small values stay native ints; larger values
## use canonical decimal strings so saves and reports preserve every digit.

const NATIVE_MAX := 9223372036854775807
const NATIVE_MAX_TEXT := "9223372036854775807"
const SUPERSCRIPTS := "⁰¹²³⁴⁵⁶⁷⁸⁹"


static func is_canonical(value: Variant) -> bool:
	if value is int:
		return value >= 0
	if not value is String or value.length() < 19 or value[0] == "0":
		return false
	for index in value.length():
		var digit: int = value.unicode_at(index)
		if digit < 48 or digit > 57:
			return false
	return value.length() > 19 or value > NATIVE_MAX_TEXT


static func compare(left: Variant, right: Variant) -> int:
	if left is int and right is int:
		return int(left > right) - int(left < right)
	return _compare_digits(str(left), str(right))


static func add(left: Variant, right: Variant) -> Variant:
	if left is int and right is int and left <= NATIVE_MAX - right:
		return left + right
	var a := str(left)
	var b := str(right)
	var carry := 0
	var digits := PackedByteArray()
	for offset in maxi(a.length(), b.length()):
		var sum := carry + _digit(a, offset) + _digit(b, offset)
		digits.append(48 + sum % 10)
		@warning_ignore("integer_division")
		carry = sum / 10
	if carry != 0:
		digits.append(48 + carry)
	digits.reverse()
	return _compact(digits.get_string_from_ascii())


static func subtract(left: Variant, right: Variant) -> Variant:
	assert(compare(left, right) >= 0, "Score subtraction requires a nonnegative result.")
	if left is int and right is int:
		return left - right
	return _compact(_subtract_digits(str(left), str(right)))


@warning_ignore("integer_division")
static func multiply(left: Variant, right: Variant) -> Variant:
	if (left is int and left == 0) or (right is int and right == 0):
		return 0
	if left is int and right is int and left <= NATIVE_MAX / right:
		return left * right
	var a := str(left)
	var b := str(right)
	var digits := PackedByteArray()
	digits.resize(a.length() + b.length())
	for ai in a.length():
		var carry := 0
		var factor := _digit(a, ai)
		for bi in b.length():
			var offset := ai + bi
			var sum := digits[offset] + factor * _digit(b, bi) + carry
			digits[offset] = sum % 10
			carry = sum / 10
		digits[ai + b.length()] = carry
	for index in digits.size():
		digits[index] += 48
	digits.reverse()
	return _compact(digits.get_string_from_ascii())


@warning_ignore("integer_division")
static func divide(left: Variant, right: Variant, round_up := false) -> Variant:
	assert(not right is int or right != 0, "Score division requires a positive divisor.")
	if left is int and right is int:
		return left / right + int(round_up and left % right != 0)
	var numerator := str(left)
	var divisor := str(right)
	var remainder := "0"
	var digits := PackedByteArray()
	for digit in numerator:
		remainder = _trim(remainder + digit)
		var quotient_digit := 0
		while _compare_digits(remainder, divisor) >= 0:
			remainder = _subtract_digits(remainder, divisor)
			quotient_digit += 1
		digits.append(48 + quotient_digit)
	var quotient: Variant = _compact(digits.get_string_from_ascii())
	return add(quotient, 1) if round_up and remainder != "0" else quotient


static func format(value: Variant, scientific_at_digits := 9) -> String:
	var digits := str(value)
	if digits.length() >= scientific_at_digits and digits.length() >= 4:
		var exponent := digits.length() - 1
		var leading := int(digits.left(3)) + int(digits.unicode_at(3) >= 53)
		if leading == 1000:
			exponent += 1
			leading = 100
		var mantissa := str(leading)
		var exponent_text := ""
		for digit in str(exponent):
			exponent_text += SUPERSCRIPTS[int(digit)]
		return "%s.%s × 10%s" % [mantissa[0], mantissa.substr(1), exponent_text]
	var grouped := ""
	for index in digits.length():
		if index > 0 and (digits.length() - index) % 3 == 0:
			grouped += ","
		grouped += digits[index]
	return grouped


static func _compact(digits: String) -> Variant:
	digits = _trim(digits)
	if digits.length() < 19 or (digits.length() == 19 and digits <= NATIVE_MAX_TEXT):
		return int(digits)
	return digits


static func _trim(digits: String) -> String:
	var start := 0
	while start + 1 < digits.length() and digits[start] == "0":
		start += 1
	return digits.substr(start)


static func _digit(digits: String, offset: int) -> int:
	var index := digits.length() - offset - 1
	return digits.unicode_at(index) - 48 if index >= 0 else 0


static func _compare_digits(left: String, right: String) -> int:
	if left.length() != right.length():
		return 1 if left.length() > right.length() else -1
	return int(left > right) - int(left < right)


static func _subtract_digits(left: String, right: String) -> String:
	var borrow := 0
	var digits := PackedByteArray()
	for offset in left.length():
		var difference := _digit(left, offset) - _digit(right, offset) - borrow
		borrow = int(difference < 0)
		digits.append(48 + difference + borrow * 10)
	digits.reverse()
	return _trim(digits.get_string_from_ascii())
